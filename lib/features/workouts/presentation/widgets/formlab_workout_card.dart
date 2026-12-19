import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_import_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Compact dashboard card showing FormLab workout summaries imported for the
/// selected day, including duration, lifted volume, estimated calories burned,
/// discrete readiness score badge, and quick import/delete actions.
class FormLabWorkoutCard extends StatelessWidget {
  const FormLabWorkoutCard({
    super.key,
    required this.workouts,
    required this.onImportTap,
    required this.onDeleteWorkout,
  });

  final List<FormLabWorkoutSummary> workouts;
  final VoidCallback onImportTap;
  final Future<void> Function(int workoutId) onDeleteWorkout;

  Future<void> _confirmDelete(
    BuildContext context,
    FormLabWorkoutSummary workout,
  ) async {
    final int? id = workout.id;
    if (id == null) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.formLabWorkoutSectionTitle),
          content: Text(l10n.deleteWorkoutConfirm),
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
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await onDeleteWorkout(id);
    }
  }

  String _capitalize(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return trimmed;
    }
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final double totalKcal = workouts.fold<double>(
      0.0,
      (double sum, FormLabWorkoutSummary w) => sum + w.caloriasEstimadas,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: macroColors.carbs.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.fitness_center_rounded,
                    size: 18,
                    color: macroColors.carbs,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.formLabWorkoutSectionTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${l10n.workoutBurnLabel}: -${totalKcal.round()} ${l10n.kcalUnit}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: macroColors.carbs,
                          fontWeight: FontWeight.w700,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.importFormLabWorkout,
                  onPressed: onImportTap,
                  style: IconButton.styleFrom(
                    backgroundColor: macroColors.carbs.withValues(alpha: 0.16),
                    foregroundColor: macroColors.carbs,
                    minimumSize: const Size(34, 34),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < workouts.length; i++) ...<Widget>[
              if (i > 0)
                Divider(height: 12, color: colorScheme.outlineVariant),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(
                              _capitalize(workouts[i].tipoEntreno),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (workouts[i].readinessScore != null)
                              ReadinessBadge(score: workouts[i].readinessScore!),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 10,
                          runSpacing: 2,
                          children: <Widget>[
                            Text(
                              '${workouts[i].caloriasEstimadas.round()} ${l10n.kcalUnit}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: macroColors.carbs,
                                fontWeight: FontWeight.w700,
                                fontFeatures: kTabularFigures,
                              ),
                            ),
                            if (workouts[i].duracionMinutos > 0)
                              Text(
                                '${workouts[i].duracionMinutos} ${l10n.minutesShort}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontFeatures: kTabularFigures,
                                ),
                              ),
                            if (workouts[i].volumenKg != null)
                              Text(
                                '${l10n.volumeLabel} ${workouts[i].volumenKg!.round()} ${l10n.kgUnit}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontFeatures: kTabularFigures,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (workouts[i].id != null)
                    IconButton(
                      tooltip: l10n.delete,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      onPressed: () => _confirmDelete(context, workouts[i]),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
