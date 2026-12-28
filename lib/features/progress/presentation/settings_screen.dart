import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/biometric_lock_service.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/utils/notification_service.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/onboarding/onboarding_controller.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/progress/presentation/widgets/ai_gemini_settings_card.dart';
import 'package:macrolab/features/progress/presentation/widgets/calorie_cycling_sheet.dart';
import 'package:macrolab/features/progress/presentation/widgets/meal_goals_sheet.dart';
import 'package:macrolab/features/workouts/data/formlab_import_service.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_import_sheet.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_profile_sync_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Settings screen providing profile/goal recalculation, manual macro editing,
/// instant theme & language switching, and offline JSON backup/restore.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _openRecalculateSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfilesCompanion? updated =
        await showModalBottomSheet<UserProfilesCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return _RecalculateProfileSheet(profile: profile);
      },
    );

    if (updated == null) {
      return;
    }

    await ref.read(userProfileDaoProvider).upsertProfile(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.goalsUpdatedMessage)));
    }
  }

  Future<void> _openEditGoalsSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfilesCompanion? updated =
        await showModalBottomSheet<UserProfilesCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return _EditManualGoalsSheet(profile: profile);
      },
    );

    if (updated == null) {
      return;
    }

    await ref.read(userProfileDaoProvider).upsertProfile(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.goalsUpdatedMessage)));
    }
  }

  Future<void> _openCalorieCyclingSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfilesCompanion? updated =
        await showModalBottomSheet<UserProfilesCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return CalorieCyclingSheet(profile: profile);
      },
    );

    if (updated == null) {
      return;
    }

    await ref.read(userProfileDaoProvider).upsertProfile(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.cyclingSavedMessage)));
    }
  }

  Future<void> _resetAdaptiveAdjustment(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    await ref.read(userProfileDaoProvider).upsertProfile(
          UserProfilesCompanion(
            id: Value<int>(profile.id),
            adaptiveCalorieAdjustment: const Value<double>(0.0),
          ),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.goalsUpdatedMessage)));
    }
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final BackupService backupService = ref.read(backupServiceProvider);
    try {
      final String? savedDestination =
          await backupService.exportWithSystemPicker(
        dialogTitle: l10n.exportBackupJson,
      );
      if (!context.mounted) {
        return;
      }
      if (savedDestination == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.backupCancelledMessage)));
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.backupSavedSafSuccess)));
    } catch (e, st) {
      AppLogger.error(
        'SettingsScreen',
        e,
        st,
        'System picker backup export failed; falling back to direct file export',
      );
      try {
        final File file = await backupService.exportToFile();
        if (!context.mounted) {
          return;
        }
        await showDialog<void>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: Text(l10n.backupExportedSuccess),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.backupSavedPathLabel,
                    style: Theme.of(dialogContext).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    file.path,
                    style: Theme.of(dialogContext).textTheme.bodySmall,
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: file.path));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(l10n.pathCopiedMessage)),
                        );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(l10n.copyPath),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.close),
                ),
              ],
            );
          },
        );
      } catch (fallbackErr, fallbackSt) {
        AppLogger.error(
          'SettingsScreen',
          fallbackErr,
          fallbackSt,
          'Backup export fallback failed',
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
        }
      }
    }
  }

  Future<void> _shareBackup(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    try {
      await ref.read(backupServiceProvider).shareBackupJson(
            subject: l10n.exportBackupJson,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.backupSharedSuccess)));
      }
    } catch (e, st) {
      AppLogger.error(
        'SettingsScreen',
        e,
        st,
        'Sharing JSON backup failed',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
      }
    }
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final BackupService backupService = ref.read(backupServiceProvider);

    String? jsonContent;
    try {
      jsonContent = await backupService.pickJsonContentWithSystemPicker(
        dialogTitle: l10n.importBackupJson,
      );
    } catch (e, st) {
      AppLogger.error(
        'SettingsScreen',
        e,
        st,
        'System picker unavailable for restore; falling back to manual dialog',
      );
      if (!context.mounted) {
        return;
      }
      final List<File> discoveredFiles = await backupService.listBackupFiles();
      if (!context.mounted) {
        return;
      }
      final String? selectedPath = await showDialog<String>(
        context: context,
        builder: (BuildContext dialogContext) {
          return _SelectBackupDialog(discoveredFiles: discoveredFiles);
        },
      );
      if (selectedPath == null ||
          selectedPath.trim().isEmpty ||
          !context.mounted) {
        return;
      }
      final File file = File(selectedPath.trim());
      if (!await file.exists()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.fileNotFound)));
        }
        return;
      }
      jsonContent = await file.readAsString();
    }

    if (jsonContent == null || jsonContent.trim().isEmpty || !context.mounted) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.confirmRestoreTitle),
          content: Text(l10n.confirmRestoreMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.restore),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await backupService.importFromJson(jsonContent);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.backupImportedSuccess)));
      }
    } on BackupFormatException catch (e, st) {
      AppLogger.error('SettingsScreen', e, st, 'Invalid backup JSON format');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
      }
    } catch (e, st) {
      AppLogger.error('SettingsScreen', e, st, 'Failed restoring JSON backup');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
      }
    }
  }

  Future<void> _openSyncPathDialog(
    BuildContext context,
    WidgetRef ref,
    String? currentPath,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextEditingController controller =
        TextEditingController(text: currentPath ?? '');

    final String? picked = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.syncPathDialogTitle),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: l10n.syncPathDialogHint,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );

    controller.dispose();
    if (picked == null) {
      return;
    }

    await ref.read(appPreferencesProvider.notifier).setSyncFilePath(picked);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.syncPathSavedMessage)));
    }
  }

  Future<void> _runLocalFileSync(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    try {
      final BackupService backupService = ref.read(backupServiceProvider);
      final String? customPath = ref.read(appPreferencesProvider).syncFilePath;
      final File syncFile =
          await backupService.resolveSyncFile(customPath: customPath);
      final LocalFileSyncResult result =
          await backupService.syncWithFile(syncFile);

      await ref
          .read(appPreferencesProvider.notifier)
          .recordLocalFileSync(result.syncedAt);

      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                l10n.syncCompletedSummary(
                  result.mergeReport.totalChanges,
                  result.mergeReport.conflictsResolvedByNewer,
                ),
              ),
            ),
          );
      }
    } catch (e, st) {
      AppLogger.error('SettingsScreen', e, st, 'Local file sync failed');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
      }
    }
  }

  Future<void> _mergeJsonBackup(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final BackupService backupService = ref.read(backupServiceProvider);

    String? raw;
    try {
      raw = await backupService.pickJsonContentWithSystemPicker(
        dialogTitle: l10n.mergeJsonFileButton,
      );
    } catch (e, st) {
      AppLogger.error(
        'SettingsScreen',
        e,
        st,
        'System picker unavailable for merge; falling back to manual dialog',
      );
      if (!context.mounted) {
        return;
      }
      final List<File> discoveredFiles = await backupService.listBackupFiles();
      if (!context.mounted) {
        return;
      }
      final String? selectedPath = await showDialog<String>(
        context: context,
        builder: (BuildContext dialogContext) {
          return _SelectBackupDialog(discoveredFiles: discoveredFiles);
        },
      );
      if (selectedPath == null ||
          selectedPath.trim().isEmpty ||
          !context.mounted) {
        return;
      }
      final File file = File(selectedPath.trim());
      if (!await file.exists()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
        }
        return;
      }
      raw = await file.readAsString();
    }

    if (raw == null || raw.trim().isEmpty || !context.mounted) {
      return;
    }

    try {
      final SyncMergeReport report = await backupService.mergeFromJson(raw);
      await ref.read(appPreferencesProvider.notifier).recordLocalFileSync();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                l10n.syncCompletedSummary(
                  report.totalChanges,
                  report.conflictsResolvedByNewer,
                ),
              ),
            ),
          );
      }
    } catch (e, st) {
      AppLogger.error('SettingsScreen', e, st, 'Incremental JSON merge failed');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
      }
    }
  }

  NotificationCopy _buildNotificationCopy(AppLocalizations l10n) {
    return NotificationCopy(
      channelName: l10n.notifications,
      channelDescription: l10n.notificationsDesc,
      breakfastTitle: l10n.breakfast,
      breakfastBody: l10n.breakfastReminderBody,
      lunchTitle: l10n.lunch,
      lunchBody: l10n.lunchReminderBody,
      dinnerTitle: l10n.dinner,
      dinnerBody: l10n.dinnerReminderBody,
      waterTitle: l10n.waterIntake,
      waterBody: l10n.waterReminderBody,
      weighInTitle: l10n.weeklyWeighInReminder,
      weighInBody: l10n.weighInReminderBody,
    );
  }

  Future<void> _updateNotifications(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences nextPrefs,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final NotificationService service = ref.read(notificationServiceProvider);

    final bool anyEnabled = nextPrefs.mealRemindersEnabled ||
        nextPrefs.waterRemindersEnabled ||
        nextPrefs.weeklyWeighInEnabled;
    if (anyEnabled) {
      await service.requestPermissions();
    }

    await ref.read(appPreferencesProvider.notifier).setNotifications(nextPrefs);
    await service.syncSchedules(
      prefs: nextPrefs,
      copy: _buildNotificationCopy(l10n),
    );
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    WidgetRef ref, {
    required TimeOfDay initialTime,
    required NotificationPreferences Function(TimeOfDay picked) onPicked,
  }) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await _updateNotifications(context, ref, onPicked(picked));
  }

  Future<void> _openUsdaApiKeyDialog(
    BuildContext context,
    WidgetRef ref,
    String? currentKey,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextEditingController controller =
        TextEditingController(text: currentKey ?? '');

    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.usdaApiKeyLabel),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: l10n.usdaApiKeyHint,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );

    controller.dispose();
    if (result == null) {
      return;
    }

    await ref.read(appPreferencesProvider.notifier).setUsdaApiKey(result);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.usdaApiKeySaved)));
    }
  }

  Future<void> _openMealGoalsSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Map<MealType, MealGoalTarget> current =
        ref.read(mealGoalsProvider).valueOrNull ??
            await ref.read(mealGoalDaoProvider).getMealGoals();
    if (!context.mounted) {
      return;
    }

    final bool saved = await showMealGoalsSheet(
      context,
      initialGoals: current,
    );
    if (saved && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.mealGoalsSavedMessage)));
    }
  }

  Future<void> _openFormLabImportSheet(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final FormLabImportResult? result = await showFormLabImportSheet(context);
    if (result == null || !context.mounted) {
      return;
    }

    final String message;
    if (result.hasImported) {
      final int totalKcal = result.imported
          .fold<double>(0.0, (double s, w) => s + w.caloriasEstimadas)
          .round();
      message = l10n.formLabImportedSuccess(totalKcal);
    } else {
      message = l10n.formLabDuplicateWarning;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openFormLabProfileSyncSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile? profile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (profile == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.profileRequiredForSync)));
      return;
    }

    final List<WeightLog> history =
        ref.read(weightHistoryProvider).valueOrNull ?? const <WeightLog>[];
    final List<BodyMeasurement> measurements =
        ref.read(bodyMeasurementsProvider).valueOrNull ??
            const <BodyMeasurement>[];

    await showFormLabProfileSyncSheet(
      context,
      profile: profile,
      weightHistory: history,
      measurements: measurements,
    );
  }

  Future<void> _toggleHealthConnect(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final HealthConnectService service = ref.read(healthConnectServiceProvider);

    if (enabled) {
      if (!service.isSupported) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.healthConnectDesktopNote)));
        return;
      }
      final bool authorized = await service.requestAuthorization();
      if (!authorized) {
        return;
      }
    }

    await ref
        .read(appPreferencesProvider.notifier)
        .setHealthConnectEnabled(enabled);
  }

  Future<void> _toggleBiometricLock(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final BiometricLockService service = ref.read(biometricLockServiceProvider);

    if (enabled) {
      final bool available = await service.canAuthenticate();
      if (!available) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.biometricUnavailable)));
        }
        return;
      }
      final bool verified = await service.authenticate(
        localizedReason: l10n.biometricPromptReason,
      );
      if (!verified) {
        return;
      }
    }

    await ref
        .read(appPreferencesProvider.notifier)
        .setBiometricLockEnabled(enabled);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
    final AppPreferences preferences = ref.watch(appPreferencesProvider);
    final AppPreferencesNotifier prefsNotifier =
        ref.read(appPreferencesProvider.notifier);
    final NotificationService notificationService =
        ref.watch(notificationServiceProvider);
    final NotificationPreferences notifPrefs = preferences.notifications;

    final String localeKey = preferences.locale?.languageCode ?? 'system';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          _SettingsSectionTitle(title: l10n.profileAndGoals),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                if (profile != null) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: <Widget>[
                        _GoalChip(
                          label:
                              '${profile.dailyCalories.round()} ${l10n.kcalUnit}',
                          color: macroColors.calories,
                        ),
                        _GoalChip(
                          label:
                              '${l10n.macroProteinShort} ${profile.proteinGrams.round()}${l10n.gramsShort}',
                          color: macroColors.protein,
                        ),
                        _GoalChip(
                          label:
                              '${l10n.macroCarbsShort} ${profile.carbsGrams.round()}${l10n.gramsShort}',
                          color: macroColors.carbs,
                        ),
                        _GoalChip(
                          label:
                              '${l10n.macroFatsShort} ${profile.fatsGrams.round()}${l10n.gramsShort}',
                          color: macroColors.fats,
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: colorScheme.outlineVariant),
                ],
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: Text(l10n.recalculateTargets),
                  subtitle: Text(l10n.recalculateTargetsDesc),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: profile == null
                      ? null
                      : () => _openRecalculateSheet(context, ref, profile),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: Text(l10n.editGoals),
                  subtitle: Text(l10n.editGoalsDesc),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: profile == null
                      ? null
                      : () => _openEditGoalsSheet(context, ref, profile),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                ListTile(
                  leading: const Icon(Icons.fitness_center_rounded),
                  title: Text(l10n.calorieCycling),
                  subtitle: Text(l10n.calorieCyclingDesc),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: profile == null
                      ? null
                      : () => _openCalorieCyclingSheet(context, ref, profile),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                ListTile(
                  leading: const Icon(Icons.restaurant_menu_rounded),
                  title: Text(l10n.perMealGoals),
                  subtitle: Text(l10n.perMealGoalsDesc),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openMealGoalsSheet(context, ref),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.grain_rounded),
                  title: Text(
                    '${l10n.carbsDisplayMode}: '
                    '${preferences.useNetCarbs ? l10n.netCarbs : l10n.totalCarbs}',
                  ),
                  subtitle: Text(l10n.netCarbsDesc),
                  value: preferences.useNetCarbs,
                  onChanged: (bool enabled) {
                    prefsNotifier.setUseNetCarbs(enabled);
                  },
                ),
                if (profile != null &&
                    profile.adaptiveCalorieAdjustment.abs() >= 1.0) ...<Widget>[
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: colorScheme.outlineVariant,
                  ),
                  ListTile(
                    leading: const Icon(Icons.insights_rounded),
                    title: Text(
                      l10n.adaptiveAdjustmentActive(
                        profile.adaptiveCalorieAdjustment > 0
                            ? '+${profile.adaptiveCalorieAdjustment.round()}'
                            : '${profile.adaptiveCalorieAdjustment.round()}',
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: () =>
                          _resetAdaptiveAdjustment(context, ref, profile),
                      child: Text(l10n.resetAdaptiveAdjustment),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionTitle(title: l10n.intermittentFasting),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.intermittentFastingDesc,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<FastingProtocol>(
                    showSelectedIcon: false,
                    segments: <ButtonSegment<FastingProtocol>>[
                      ButtonSegment<FastingProtocol>(
                        value: FastingProtocol.off,
                        label: Text(l10n.fastingOff),
                      ),
                      const ButtonSegment<FastingProtocol>(
                        value: FastingProtocol.h14_10,
                        label: Text('14:10'),
                      ),
                      const ButtonSegment<FastingProtocol>(
                        value: FastingProtocol.h16_8,
                        label: Text('16:8'),
                      ),
                      const ButtonSegment<FastingProtocol>(
                        value: FastingProtocol.h18_6,
                        label: Text('18:6'),
                      ),
                    ],
                    selected: <FastingProtocol>{preferences.fasting.protocol},
                    onSelectionChanged: (Set<FastingProtocol> selection) {
                      prefsNotifier.setFastingProtocol(selection.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionTitle(title: l10n.appearanceAndLanguage),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.theme,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: <ButtonSegment<ThemeMode>>[
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        label: Text(l10n.systemDefault),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        label: Text(l10n.lightMode),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        label: Text(l10n.darkMode),
                      ),
                    ],
                    selected: <ThemeMode>{preferences.themeMode},
                    onSelectionChanged: (Set<ThemeMode> selection) {
                      prefsNotifier.setThemeMode(selection.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.language,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: <ButtonSegment<String>>[
                      ButtonSegment<String>(
                        value: 'system',
                        label: Text(l10n.systemDefault),
                      ),
                      ButtonSegment<String>(
                        value: 'es',
                        label: Text(l10n.spanish),
                      ),
                      ButtonSegment<String>(
                        value: 'en',
                        label: Text(l10n.english),
                      ),
                    ],
                    selected: <String>{localeKey},
                    onSelectionChanged: (Set<String> selection) {
                      final String selected = selection.first;
                      prefsNotifier.setLocale(
                        selected == 'system' ? null : Locale(selected),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionTitle(title: l10n.notifications),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SwitchListTile(
                  secondary: const Icon(Icons.restaurant_outlined),
                  title: Text(l10n.mealReminders),
                  subtitle: Text(l10n.mealRemindersDesc),
                  value: notifPrefs.mealRemindersEnabled,
                  onChanged: (bool enabled) => _updateNotifications(
                    context,
                    ref,
                    notifPrefs.copyWith(mealRemindersEnabled: enabled),
                  ),
                ),
                if (notifPrefs.mealRemindersEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        ActionChip(
                          avatar: const Icon(Icons.schedule_rounded, size: 16),
                          label: Text(
                            '${l10n.breakfast}: ${notifPrefs.breakfastTime.format(context)}',
                          ),
                          onPressed: () => _pickReminderTime(
                            context,
                            ref,
                            initialTime: notifPrefs.breakfastTime,
                            onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                              breakfastHour: t.hour,
                              breakfastMinute: t.minute,
                            ),
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.schedule_rounded, size: 16),
                          label: Text(
                            '${l10n.lunch}: ${notifPrefs.lunchTime.format(context)}',
                          ),
                          onPressed: () => _pickReminderTime(
                            context,
                            ref,
                            initialTime: notifPrefs.lunchTime,
                            onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                              lunchHour: t.hour,
                              lunchMinute: t.minute,
                            ),
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.schedule_rounded, size: 16),
                          label: Text(
                            '${l10n.dinner}: ${notifPrefs.dinnerTime.format(context)}',
                          ),
                          onPressed: () => _pickReminderTime(
                            context,
                            ref,
                            initialTime: notifPrefs.dinnerTime,
                            onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                              dinnerHour: t.hour,
                              dinnerMinute: t.minute,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                SwitchListTile(
                  secondary: const Icon(Icons.water_drop_outlined),
                  title: Text(l10n.waterReminders),
                  subtitle: Text(l10n.waterRemindersDesc),
                  value: notifPrefs.waterRemindersEnabled,
                  onChanged: (bool enabled) => _updateNotifications(
                    context,
                    ref,
                    notifPrefs.copyWith(waterRemindersEnabled: enabled),
                  ),
                ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                SwitchListTile(
                  secondary: const Icon(Icons.monitor_weight_outlined),
                  title: Text(l10n.weeklyWeighInReminder),
                  subtitle: Text(l10n.weeklyWeighInDesc),
                  value: notifPrefs.weeklyWeighInEnabled,
                  onChanged: (bool enabled) => _updateNotifications(
                    context,
                    ref,
                    notifPrefs.copyWith(weeklyWeighInEnabled: enabled),
                  ),
                ),
                if (notifPrefs.weeklyWeighInEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ActionChip(
                        avatar: const Icon(Icons.schedule_rounded, size: 16),
                        label: Text(notifPrefs.weighInTime.format(context)),
                        onPressed: () => _pickReminderTime(
                          context,
                          ref,
                          initialTime: notifPrefs.weighInTime,
                          onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                            weighInHour: t.hour,
                            weighInMinute: t.minute,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (!notificationService.isSupportedPlatform)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Text(
                      l10n.desktopNotificationsNote,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionTitle(title: l10n.ecosystemAndPrivacy),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.fitness_center_rounded),
                  title: Text(l10n.importFormLabWorkout),
                  subtitle: Text(l10n.importFormLabDesc),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openFormLabImportSheet(context),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                ListTile(
                  leading: const Icon(Icons.sync_alt_rounded),
                  title: Text(l10n.sendProfileToFormLab),
                  subtitle: Text(
                    preferences.lastFormLabProfileSyncAt != null
                        ? l10n.lastFormLabSyncLabel(
                            formatFormLabSyncTimestamp(
                              preferences.lastFormLabProfileSyncAt!,
                              Localizations.localeOf(context).toLanguageTag(),
                            ),
                          )
                        : l10n.sendProfileToFormLabDesc,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openFormLabProfileSyncSheet(
                    context,
                    ref,
                    profile,
                  ),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.favorite_border_rounded),
                  title: Text(l10n.healthConnectSync),
                  subtitle: Text(l10n.healthConnectDesc),
                  value: preferences.healthConnectEnabled,
                  onChanged: (bool enabled) =>
                      _toggleHealthConnect(context, ref, enabled),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint_rounded),
                  title: Text(l10n.biometricLock),
                  subtitle: Text(l10n.biometricLockDesc),
                  value: preferences.biometricLockEnabled,
                  onChanged: (bool enabled) =>
                      _toggleBiometricLock(context, ref, enabled),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.outlineVariant,
                ),
                ListTile(
                  leading: const Icon(Icons.biotech_rounded),
                  title: Text(l10n.clinicalBiomarkersTitle),
                  subtitle: Text(l10n.clinicalBiomarkersSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.biomarkers),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionTitle(title: l10n.aiGeminiSectionTitle),
          const SizedBox(height: 8),
          const AiGeminiSettingsCard(),
          const SizedBox(height: 20),
          _SettingsSectionTitle(title: l10n.backupAndRestore),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.deviceFileSyncTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.deviceFileSyncDesc,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(l10n.configureSyncPath),
                    subtitle: Text(
                      preferences.syncFilePath ?? l10n.syncPathDefaultHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _openSyncPathDialog(
                      context,
                      ref,
                      preferences.syncFilePath,
                    ),
                  ),
                  if (preferences.lastLocalSyncAt != null) ...<Widget>[
                    Text(
                      l10n.lastLocalSyncLabel(
                        formatFormLabSyncTimestamp(
                          preferences.lastLocalSyncAt!,
                          Localizations.localeOf(context).toLanguageTag(),
                        ),
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _runLocalFileSync(context, ref),
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label: Text(l10n.syncNowButton),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                    ),
                    onPressed: () => _mergeJsonBackup(context, ref),
                    icon: const Icon(Icons.merge_type_rounded, size: 18),
                    label: Text(l10n.mergeJsonFileButton),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.watch_outlined,
                        size: 15,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.wearOsCompanionNote,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: colorScheme.outlineVariant),
                  const SizedBox(height: 14),
                  Text(
                    l10n.backupSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _exportBackup(context, ref),
                    icon: const Icon(Icons.save_alt_rounded),
                    label: Text(l10n.saveBackupToDeviceButton),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    onPressed: () => _shareBackup(context, ref),
                    icon: const Icon(Icons.share_rounded),
                    label: Text(l10n.shareBackupButton),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    onPressed: () => _importBackup(context, ref),
                    icon: const Icon(Icons.download_rounded),
                    label: Text(l10n.importBackupJson),
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: colorScheme.outlineVariant),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.key_outlined),
                    title: Text(l10n.usdaApiKeyLabel),
                    subtitle: Text(
                      preferences.usdaApiKey ?? l10n.usdaApiKeyHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _openUsdaApiKeyDialog(
                      context,
                      ref,
                      preferences.usdaApiKey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  const _GoalChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _RecalculateProfileSheet extends StatefulWidget {
  const _RecalculateProfileSheet({required this.profile});

  final UserProfile profile;

  @override
  State<_RecalculateProfileSheet> createState() =>
      _RecalculateProfileSheetState();
}

class _RecalculateProfileSheetState extends State<_RecalculateProfileSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late Sex _sex;
  late ActivityLevel _activityLevel;
  late FitnessGoal _goal;
  late final TextEditingController _ageController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _targetWeightController;

  @override
  void initState() {
    super.initState();
    _sex = Sex.fromStorage(widget.profile.sex);
    _activityLevel = ActivityLevel.fromStorage(widget.profile.activityLevel);
    _goal = FitnessGoal.fromStorage(widget.profile.goal);
    _ageController = TextEditingController(text: '${widget.profile.age}');
    _heightController = TextEditingController(
      text: widget.profile.heightCm.toStringAsFixed(0),
    );
    _weightController = TextEditingController(
      text: widget.profile.currentWeightKg.toStringAsFixed(1),
    );
    _targetWeightController = TextEditingController(
      text: widget.profile.targetWeightKg.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  double? _parseDecimal(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  MacroTargets? _computeLiveTargets() {
    final int? age = int.tryParse(_ageController.text.trim());
    final double? height = _parseDecimal(_heightController.text);
    final double? weight = _parseDecimal(_weightController.text);

    if (!OnboardingState.isValidAge(age) ||
        !OnboardingState.isValidHeight(height) ||
        !OnboardingState.isValidWeight(weight)) {
      return null;
    }

    return NutritionCalculator.calculateTargets(
      sex: _sex,
      age: age!,
      heightCm: height!,
      weightKg: weight!,
      activityLevel: _activityLevel,
      goal: _goal,
    );
  }

  String _activityLabel(ActivityLevel level, AppLocalizations l10n) {
    return switch (level) {
      ActivityLevel.sedentary => l10n.sedentary,
      ActivityLevel.light => l10n.lightActivity,
      ActivityLevel.moderate => l10n.moderateActivity,
      ActivityLevel.active => l10n.active,
      ActivityLevel.veryActive => l10n.veryActive,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final MacroTargets? preview = _computeLiveTargets();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.recalculateTargets,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<Sex>(
                showSelectedIcon: false,
                segments: <ButtonSegment<Sex>>[
                  ButtonSegment<Sex>(value: Sex.male, label: Text(l10n.male)),
                  ButtonSegment<Sex>(
                    value: Sex.female,
                    label: Text(l10n.female),
                  ),
                ],
                selected: <Sex>{_sex},
                onSelectionChanged: (Set<Sex> selection) {
                  setState(() => _sex = selection.first);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.age),
                      onChanged: (_) => setState(() {}),
                      validator: (String? v) {
                        final int? parsed = int.tryParse((v ?? '').trim());
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidAge(parsed)) {
                          return l10n.validationAgeRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.heightCm),
                      onChanged: (_) => setState(() {}),
                      validator: (String? v) {
                        final double? parsed = _parseDecimal(v ?? '');
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidHeight(parsed)) {
                          return l10n.validationHeightRange;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.currentWeightKg,
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (String? v) {
                        final double? parsed = _parseDecimal(v ?? '');
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidWeight(parsed)) {
                          return l10n.validationWeightRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _targetWeightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.targetWeightKg,
                      ),
                      validator: (String? v) {
                        final double? parsed = _parseDecimal(v ?? '');
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidWeight(parsed)) {
                          return l10n.validationWeightRange;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ActivityLevel>(
                initialValue: _activityLevel,
                decoration: InputDecoration(labelText: l10n.activityLevel),
                items: ActivityLevel.values.map((ActivityLevel level) {
                  return DropdownMenuItem<ActivityLevel>(
                    value: level,
                    child: Text(_activityLabel(level, l10n)),
                  );
                }).toList(),
                onChanged: (ActivityLevel? value) {
                  if (value != null) {
                    setState(() => _activityLevel = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: Text(l10n.loseWeight),
                    selected: _goal == FitnessGoal.lose,
                    onSelected: (_) => setState(() => _goal = FitnessGoal.lose),
                  ),
                  ChoiceChip(
                    label: Text(l10n.bodyRecomposition),
                    selected: _goal == FitnessGoal.recomp,
                    onSelected: (_) =>
                        setState(() => _goal = FitnessGoal.recomp),
                  ),
                  ChoiceChip(
                    label: Text(l10n.maintainWeight),
                    selected: _goal == FitnessGoal.maintain,
                    onSelected: (_) =>
                        setState(() => _goal = FitnessGoal.maintain),
                  ),
                  ChoiceChip(
                    label: Text(l10n.gainMuscle),
                    selected: _goal == FitnessGoal.gain,
                    onSelected: (_) => setState(() => _goal = FitnessGoal.gain),
                  ),
                ],
              ),
              if (preview != null) ...<Widget>[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _GoalChip(
                      label: '${preview.calories.round()} ${l10n.kcalUnit}',
                      color: macroColors.calories,
                    ),
                    _GoalChip(
                      label:
                          '${l10n.macroProteinShort} ${preview.proteinGrams.round()}${l10n.gramsShort}',
                      color: macroColors.protein,
                    ),
                    _GoalChip(
                      label:
                          '${l10n.macroCarbsShort} ${preview.carbsGrams.round()}${l10n.gramsShort}',
                      color: macroColors.carbs,
                    ),
                    _GoalChip(
                      label:
                          '${l10n.macroFatsShort} ${preview.fatsGrams.round()}${l10n.gramsShort}',
                      color: macroColors.fats,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) {
                    return;
                  }
                  final MacroTargets? computed = _computeLiveTargets();
                  if (computed == null) {
                    return;
                  }
                  Navigator.of(context).pop(
                    UserProfilesCompanion(
                      id: Value<int>(widget.profile.id),
                      age: Value<int>(int.parse(_ageController.text.trim())),
                      sex: Value<String>(_sex.storageValue),
                      heightCm:
                          Value<double>(_parseDecimal(_heightController.text)!),
                      currentWeightKg:
                          Value<double>(_parseDecimal(_weightController.text)!),
                      targetWeightKg: Value<double>(
                        _parseDecimal(_targetWeightController.text)!,
                      ),
                      activityLevel: Value<String>(_activityLevel.storageValue),
                      goal: Value<String>(_goal.storageValue),
                      dailyCalories: Value<double>(computed.calories),
                      proteinGrams: Value<double>(computed.proteinGrams),
                      carbsGrams: Value<double>(computed.carbsGrams),
                      fatsGrams: Value<double>(computed.fatsGrams),
                      dailyWaterGoalMl: Value<int>(computed.waterGoalMl),
                    ),
                  );
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditManualGoalsSheet extends StatefulWidget {
  const _EditManualGoalsSheet({required this.profile});

  final UserProfile profile;

  @override
  State<_EditManualGoalsSheet> createState() => _EditManualGoalsSheetState();
}

class _EditManualGoalsSheetState extends State<_EditManualGoalsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatsController;

  @override
  void initState() {
    super.initState();
    _caloriesController = TextEditingController(
      text: widget.profile.dailyCalories.round().toString(),
    );
    _proteinController = TextEditingController(
      text: widget.profile.proteinGrams.round().toString(),
    );
    _carbsController = TextEditingController(
      text: widget.profile.carbsGrams.round().toString(),
    );
    _fatsController = TextEditingController(
      text: widget.profile.fatsGrams.round().toString(),
    );
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  double? _parseDecimal(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  String? _validatePositive(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return l10n.validationRequired;
    }
    final double? parsed = _parseDecimal(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (parsed <= 0) {
      return l10n.validationPositiveNumber;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.editGoals,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _caloriesController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: '${l10n.calories} (${l10n.kcalUnit})',
              ),
              validator: (String? v) => _validatePositive(v, l10n),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _proteinController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.protein} (${l10n.gramsShort})',
                    ),
                    validator: (String? v) => _validatePositive(v, l10n),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _carbsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.carbs} (${l10n.gramsShort})',
                    ),
                    validator: (String? v) => _validatePositive(v, l10n),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _fatsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.fats} (${l10n.gramsShort})',
                    ),
                    validator: (String? v) => _validatePositive(v, l10n),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (!(_formKey.currentState?.validate() ?? false)) {
                  return;
                }
                Navigator.of(context).pop(
                  UserProfilesCompanion(
                    id: Value<int>(widget.profile.id),
                    dailyCalories: Value<double>(
                      _parseDecimal(_caloriesController.text)!,
                    ),
                    proteinGrams: Value<double>(
                      _parseDecimal(_proteinController.text)!,
                    ),
                    carbsGrams: Value<double>(
                      _parseDecimal(_carbsController.text)!,
                    ),
                    fatsGrams: Value<double>(
                      _parseDecimal(_fatsController.text)!,
                    ),
                  ),
                );
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectBackupDialog extends StatefulWidget {
  const _SelectBackupDialog({required this.discoveredFiles});

  final List<File> discoveredFiles;

  @override
  State<_SelectBackupDialog> createState() => _SelectBackupDialogState();
}

class _SelectBackupDialogState extends State<_SelectBackupDialog> {
  late final TextEditingController _pathController;

  @override
  void initState() {
    super.initState();
    _pathController = TextEditingController(
      text: widget.discoveredFiles.isNotEmpty
          ? widget.discoveredFiles.first.path
          : '',
    );
  }

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.selectBackupFile),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.discoveredFiles.isEmpty)
                Text(
                  l10n.noBackupsFound,
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                Column(
                  children: widget.discoveredFiles.take(5).map((File file) {
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.description_outlined),
                      title: Text(
                        p.basename(file.path),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        setState(() => _pathController.text = file.path);
                      },
                    );
                  }).toList(),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _pathController,
                decoration: InputDecoration(
                  labelText: l10n.backupFilePath,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          onPressed: () => Navigator.of(context).pop(_pathController.text),
          child: Text(l10n.restore),
        ),
      ],
    );
  }
}
