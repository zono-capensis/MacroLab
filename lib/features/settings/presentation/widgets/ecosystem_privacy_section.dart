import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/biometric_lock_service.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/workouts/data/formlab_import_service.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_import_sheet.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_profile_sync_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Settings card for FormLab workout/profile integrations, Health Connect,
/// biometric app lock, and clinical biomarkers navigation.
class EcosystemPrivacySection extends ConsumerWidget {
  const EcosystemPrivacySection({
    super.key,
    required this.profile,
  });

  final UserProfile? profile;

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
    UserProfile? activeProfile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (activeProfile == null) {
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
      profile: activeProfile,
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
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final AppPreferences preferences = ref.watch(appPreferencesProvider);

    return Card(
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
    );
  }
}
