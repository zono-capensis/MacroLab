import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_profile_sync_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Settings card for local bidirectional file sync, SAF/Share JSON backups,
/// restore/merge flows, Wear OS companion info, and optional USDA API key.
class BackupAndSyncSection extends ConsumerWidget {
  const BackupAndSyncSection({super.key});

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
        'BackupAndSyncSection',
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
          'BackupAndSyncSection',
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
        'BackupAndSyncSection',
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
        'BackupAndSyncSection',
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
          return SelectBackupDialog(discoveredFiles: discoveredFiles);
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
      AppLogger.error(
        'BackupAndSyncSection',
        e,
        st,
        'Invalid backup JSON format',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
      }
    } catch (e, st) {
      AppLogger.error(
        'BackupAndSyncSection',
        e,
        st,
        'Failed restoring JSON backup',
      );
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
      AppLogger.error('BackupAndSyncSection', e, st, 'Local file sync failed');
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
        'BackupAndSyncSection',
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
          return SelectBackupDialog(discoveredFiles: discoveredFiles);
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
      AppLogger.error(
        'BackupAndSyncSection',
        e,
        st,
        'Incremental JSON merge failed',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.invalidBackupFile)));
      }
    }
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppPreferences preferences = ref.watch(appPreferencesProvider);

    return Card(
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
    );
  }
}

/// Fallback dialog shown when the OS file picker is unavailable (e.g. headless
/// test environments or restricted desktop setups).
class SelectBackupDialog extends StatefulWidget {
  const SelectBackupDialog({super.key, required this.discoveredFiles});

  final List<File> discoveredFiles;

  @override
  State<SelectBackupDialog> createState() => _SelectBackupDialogState();
}

class _SelectBackupDialogState extends State<SelectBackupDialog> {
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
