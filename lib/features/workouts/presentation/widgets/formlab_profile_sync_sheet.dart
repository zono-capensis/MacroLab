import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/workouts/data/formlab_profile_sync_service.dart';
import 'package:macrolab/features/workouts/domain/formlab_profile_sync.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Action completed inside [FormLabProfileSyncSheet].
enum FormLabProfileSyncAction {
  openedDeepLink,
  copiedJson,
}

/// Formats an optional FormLab profile sync timestamp cleanly for the active locale.
String formatFormLabSyncTimestamp(DateTime syncedAt, String localeTag) {
  final DateTime local = syncedAt.toLocal();
  return DateFormat.yMMMd(localeTag).add_Hm().format(local);
}

/// Opens the outbound FormLab biometric profile sync sheet and displays
/// localized confirmation feedback on the calling [context].
Future<FormLabProfileSyncAction?> showFormLabProfileSyncSheet(
  BuildContext context, {
  required UserProfile profile,
  List<WeightLog> weightHistory = const <WeightLog>[],
  List<BodyMeasurement> measurements = const <BodyMeasurement>[],
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context)!;
  final FormLabProfileSyncAction? action =
      await showModalBottomSheet<FormLabProfileSyncAction>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return FormLabProfileSyncSheet(
        profile: profile,
        weightHistory: weightHistory,
        measurements: measurements,
      );
    },
  );

  if (action != null && context.mounted) {
    final String message = switch (action) {
      FormLabProfileSyncAction.openedDeepLink => l10n.formLabProfileSentSuccess,
      FormLabProfileSyncAction.copiedJson => l10n.formLabProfileJsonCopied,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  return action;
}

/// Compact card rendered on `ProgressScreen` allowing one-tap biometric profile
/// export to FormLab while displaying the discrete last-sync timestamp.
class FormLabProfileSyncCard extends StatelessWidget {
  const FormLabProfileSyncCard({
    super.key,
    required this.lastSyncedAt,
    required this.onSendTap,
  });

  final DateTime? lastSyncedAt;
  final VoidCallback onSendTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String localeTag = Localizations.localeOf(context).toLanguageTag();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: macroColors.protein.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.sync_alt_rounded,
                    size: 20,
                    color: macroColors.protein,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.sendProfileToFormLab,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.sendProfileToFormLabDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (lastSyncedAt != null) ...<Widget>[
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 14,
                    color: macroColors.calories,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.lastFormLabSyncLabel(
                        formatFormLabSyncTimestamp(lastSyncedAt!, localeTag),
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: onSendTap,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(l10n.sendProfileToFormLab),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet offering two clean outbound actions to send MacroLab biometrics
/// to FormLab: **Open in FormLab (`formlab://profile?...`)** and **Copy JSON**.
class FormLabProfileSyncSheet extends ConsumerStatefulWidget {
  const FormLabProfileSyncSheet({
    super.key,
    required this.profile,
    this.weightHistory = const <WeightLog>[],
    this.measurements = const <BodyMeasurement>[],
  });

  final UserProfile profile;
  final List<WeightLog> weightHistory;
  final List<BodyMeasurement> measurements;

  @override
  ConsumerState<FormLabProfileSyncSheet> createState() =>
      _FormLabProfileSyncSheetState();
}

class _FormLabProfileSyncSheetState
    extends ConsumerState<FormLabProfileSyncSheet> {
  bool _isBusy = false;
  String? _fallbackNotice;

  String _goalLabel(FormLabGoal goal, AppLocalizations l10n) {
    return switch (goal) {
      FormLabGoal.fatLoss => l10n.loseWeight,
      FormLabGoal.recomposition => l10n.bodyRecomposition,
      FormLabGoal.muscleGain => l10n.gainMuscle,
      FormLabGoal.maintenance => l10n.maintainWeight,
    };
  }

  String _muscleLevelLabel(FormLabMuscleLevel? level, AppLocalizations l10n) {
    return switch (level) {
      null => l10n.muscleLevelUnset,
      FormLabMuscleLevel.beginner => l10n.muscleLevelBeginner,
      FormLabMuscleLevel.intermediate => l10n.muscleLevelIntermediate,
      FormLabMuscleLevel.advanced => l10n.muscleLevelAdvanced,
    };
  }

  FormLabProfileSync _buildPayload(FormLabMuscleLevel? muscleLevel) {
    return FormLabProfileSync.fromUserData(
      profile: widget.profile,
      weightHistory: widget.weightHistory,
      measurements: widget.measurements,
      muscleLevel: muscleLevel,
    );
  }

  Future<void> _onOpenInFormLab(FormLabProfileSync payload) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    setState(() {
      _isBusy = true;
      _fallbackNotice = null;
    });

    try {
      final bool opened =
          await ref.read(formLabProfileSyncServiceProvider).openInFormLab(payload);
      if (!mounted) {
        return;
      }

      if (opened) {
        await ref
            .read(appPreferencesProvider.notifier)
            .recordFormLabProfileSync();
        if (mounted) {
          Navigator.of(context).pop(FormLabProfileSyncAction.openedDeepLink);
        }
      } else {
        setState(() => _fallbackNotice = l10n.formLabNotInstalledFallback);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.formLabNotInstalledFallback),
              action: SnackBarAction(
                label: l10n.copyProfileJson,
                onPressed: () {
                  _onCopyJson(payload);
                },
              ),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _onCopyJson(FormLabProfileSync payload) async {
    setState(() {
      _isBusy = true;
      _fallbackNotice = null;
    });

    try {
      await ref
          .read(formLabProfileSyncServiceProvider)
          .copyProfileJson(payload);
      await ref
          .read(appPreferencesProvider.notifier)
          .recordFormLabProfileSync();
      if (mounted) {
        Navigator.of(context).pop(FormLabProfileSyncAction.copiedJson);
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String localeTag = Localizations.localeOf(context).toLanguageTag();

    final AppPreferences prefs = ref.watch(appPreferencesProvider);
    final FormLabMuscleLevel? selectedLevel =
        FormLabMuscleLevel.fromStorage(prefs.formLabMuscleLevel);
    final FormLabProfileSync payload = _buildPayload(selectedLevel);
    final DateTime? lastSyncedAt = prefs.lastFormLabProfileSyncAt;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: macroColors.protein.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.sync_alt_rounded,
                    color: macroColors.protein,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.sendProfileToFormLab,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.sendProfileToFormLabDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:
                    colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 10,
                children: <Widget>[
                  _BiometricChip(
                    label: l10n.currentWeight,
                    value:
                        '${payload.bodyWeightKg.toStringAsFixed(1)} ${l10n.kgUnit}',
                    valueColor: colorScheme.primary,
                  ),
                  _BiometricChip(
                    label: l10n.heightCm,
                    value: '${payload.heightCm.toStringAsFixed(0)} cm',
                    valueColor: colorScheme.onSurface,
                  ),
                  if (payload.bodyFatPercent != null)
                    _BiometricChip(
                      label: l10n.estimatedBodyFat,
                      value: '${payload.bodyFatPercent!.toStringAsFixed(1)}%',
                      valueColor: macroColors.carbs,
                    ),
                  _BiometricChip(
                    label: l10n.goal,
                    value: _goalLabel(payload.goal, l10n),
                    valueColor: macroColors.calories,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.muscleLevelOptional,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <FormLabMuscleLevel?>[
                null,
                ...FormLabMuscleLevel.values,
              ].map((FormLabMuscleLevel? level) {
                return ChoiceChip(
                  label: Text(_muscleLevelLabel(level, l10n)),
                  selected: selectedLevel == level,
                  onSelected: _isBusy
                      ? null
                      : (_) {
                          ref
                              .read(appPreferencesProvider.notifier)
                              .setFormLabMuscleLevel(level?.wireValue);
                        },
                );
              }).toList(),
            ),
            if (lastSyncedAt != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                l10n.lastFormLabSyncLabel(
                  formatFormLabSyncTimestamp(lastSyncedAt, localeTag),
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ],
            if (_fallbackNotice != null) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: macroColors.carbs.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _fallbackNotice!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _isBusy ? null : () => _onOpenInFormLab(payload),
              icon: _isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l10n.openInFormLab),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _isBusy ? null : () => _onCopyJson(payload),
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l10n.copyProfileJson),
            ),
          ],
        ),
      ),
    );
  }
}

class _BiometricChip extends StatelessWidget {
  const _BiometricChip({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w700,
            fontFeatures: kTabularFigures,
          ),
        ),
      ],
    );
  }
}
