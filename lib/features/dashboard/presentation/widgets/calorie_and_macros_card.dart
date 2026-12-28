import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_import_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Fitia-inspired hero summary card with a large animated calorie ring,
/// Consumed | Goal bar, three compact horizontal macro cards with percentages,
/// and an expandable daily micronutrients breakdown.
class CalorieAndMacrosCard extends StatelessWidget {
  const CalorieAndMacrosCard({
    super.key,
    required this.summary,
  });

  final DailyDashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final Color ringColor =
        summary.isOverCalories ? macroColors.excess : macroColors.calories;
    final int ringDisplayCalories = summary.isOverCalories
        ? summary.overCalories.round()
        : summary.remainingCalories.round();
    final String ringSubtitle =
        summary.isOverCalories ? l10n.kcalOver : l10n.kcalRemaining;

    final String calorieRingSemantics = summary.isOverCalories
        ? l10n.semanticsCalorieRingOver(
            summary.consumed.calories.round(),
            summary.effectiveTargetCalories.round(),
            summary.overCalories.round(),
          )
        : l10n.semanticsCalorieRingRemaining(
            summary.consumed.calories.round(),
            summary.effectiveTargetCalories.round(),
            summary.remainingCalories.round(),
          );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Semantics(
                container: true,
                label: calorieRingSemantics,
                child: SizedBox(
                  width: 186,
                  height: 186,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: summary.calorieProgress),
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double value, _) {
                      return CustomPaint(
                        painter: _CalorieRingPainter(
                          progress: value,
                          trackColor: colorScheme.surfaceContainerHighest,
                          progressColor: ringColor,
                          strokeWidth: 16,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '$ringDisplayCalories',
                                    style:
                                        theme.textTheme.displaySmall?.copyWith(
                                      color: ringColor,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.0,
                                      fontFeatures: kTabularFigures,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  ringSubtitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: summary.isOverCalories
                                        ? macroColors.excess
                                        : colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.65,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _CalorieStatColumn(
                        label: l10n.consumed,
                        value:
                            '${summary.consumed.calories.round()} ${l10n.kcalUnit}',
                        valueColor: summary.isOverCalories
                            ? macroColors.excess
                            : macroColors.calories,
                      ),
                    ),
                    VerticalDivider(
                      width: 24,
                      thickness: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    Expanded(
                      child: _CalorieStatColumn(
                        label: summary.workoutBurnedCalories > 0
                            ? l10n.adjustedBudgetLabel
                            : l10n.goal,
                        value:
                            '${summary.effectiveTargetCalories.round()} ${l10n.kcalUnit}',
                        valueColor: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (summary.workoutBurnedCalories > 0 &&
                summary.workoutBudgetImpact != null) ...<Widget>[
              const SizedBox(height: 10),
              _WorkoutBudgetBanner(
                impact: summary.workoutBudgetImpact!,
                readinessScore: summary.latestReadinessScore,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: _CompactMacroTile(
                    label: l10n.protein,
                    consumedGrams: summary.consumed.proteinGrams,
                    targetGrams: summary.target.proteinGrams,
                    progress: summary.proteinProgress,
                    color: macroColors.protein,
                    gramsShort: l10n.gramsShort,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CompactMacroTile(
                    label: summary.useNetCarbs ? l10n.netCarbs : l10n.carbs,
                    consumedGrams: summary.displayedCarbsGrams,
                    targetGrams: summary.target.carbsGrams,
                    progress: summary.carbsProgress,
                    color: macroColors.carbs,
                    gramsShort: l10n.gramsShort,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CompactMacroTile(
                    label: l10n.fats,
                    consumedGrams: summary.consumed.fatsGrams,
                    targetGrams: summary.target.fatsGrams,
                    progress: summary.fatsProgress,
                    color: macroColors.fats,
                    gramsShort: l10n.gramsShort,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(top: 4, bottom: 4),
                title: Text(
                  l10n.micronutrients,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: <Widget>[
                  _SodiumBarRow(
                    label: l10n.sodium,
                    consumedMg: summary.consumed.sodiumMg,
                    limitMg: summary.sodiumLimitMg,
                    progress: summary.sodiumProgress,
                    isOver: summary.isOverSodium,
                    excessColor: macroColors.excess,
                    mgUnit: l10n.mgUnit,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _MicroStatCell(
                          label: l10n.fiber,
                          value:
                              '${summary.consumed.fiberGrams.toStringAsFixed(1)} ${l10n.gramsShort}',
                        ),
                      ),
                      Expanded(
                        child: _MicroStatCell(
                          label: l10n.sugar,
                          value:
                              '${summary.consumed.sugarGrams.toStringAsFixed(1)} ${l10n.gramsShort}',
                        ),
                      ),
                      Expanded(
                        child: _MicroStatCell(
                          label: l10n.saturatedFat,
                          value:
                              '${summary.consumed.saturatedFatGrams.toStringAsFixed(1)} ${l10n.gramsShort}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalorieStatColumn extends StatelessWidget {
  const _CalorieStatColumn({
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
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontFeatures: kTabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactMacroTile extends StatelessWidget {
  const _CompactMacroTile({
    required this.label,
    required this.consumedGrams,
    required this.targetGrams,
    required this.progress,
    required this.color,
    required this.gramsShort,
  });

  final String label;
  final double consumedGrams;
  final double targetGrams;
  final double progress;
  final Color color;
  final String gramsShort;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final int percent = targetGrams > 0
        ? ((consumedGrams / targetGrams) * 100).round()
        : 0;

    return Semantics(
      container: true,
      label: l10n.semanticsMacroProgress(
        label,
        consumedGrams.round(),
        targetGrams.round(),
        percent,
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: 0.22),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '$percent%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double animatedValue, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: animatedValue,
                    minHeight: 7,
                    backgroundColor: color.withValues(alpha: 0.16),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${consumedGrams.round()} / ${targetGrams.round()} $gramsShort',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SodiumBarRow extends StatelessWidget {
  const _SodiumBarRow({
    required this.label,
    required this.consumedMg,
    required this.limitMg,
    required this.progress,
    required this.isOver,
    required this.excessColor,
    required this.mgUnit,
  });

  final String label;
  final double consumedMg;
  final double limitMg;
  final double progress;
  final bool isOver;
  final Color excessColor;
  final String mgUnit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color barColor = isOver ? excessColor : colorScheme.tertiary;

    return Semantics(
      container: true,
      label: l10n.semanticsSodiumProgress(
        label,
        consumedMg.round(),
        limitMg.round(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${consumedMg.round()} / ${limitMg.round()} $mgUnit',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isOver ? excessColor : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: barColor.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _MicroStatCell extends StatelessWidget {
  const _MicroStatCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: kTabularFigures,
          ),
        ),
      ],
    );
  }
}

class _CalorieRingPainter extends CustomPainter {
  const _CalorieRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) {
      return;
    }

    final Paint progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _WorkoutBudgetBanner extends StatelessWidget {
  const _WorkoutBudgetBanner({
    required this.impact,
    required this.readinessScore,
  });

  final WorkoutBudgetImpact impact;
  final int? readinessScore;

  String _goalExplanation(AppLocalizations l10n) {
    final int bonus = impact.budgetBonusCalories.round();
    final int burned = impact.burnedCalories.round();
    final int pct = impact.eatBackPercent;
    return switch (impact.goal) {
      FitnessGoal.lose || FitnessGoal.recomp =>
        l10n.workoutBudgetImpactDeficit(bonus, pct, burned),
      FitnessGoal.maintain =>
        l10n.workoutBudgetImpactMaintain(bonus, pct, burned),
      FitnessGoal.gain => l10n.workoutBudgetImpactGain(bonus, pct, burned),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: macroColors.carbs.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: macroColors.carbs.withValues(alpha: 0.30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: macroColors.carbs,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${l10n.workoutBurnLabel}: '
                  '-${impact.burnedCalories.round()} ${l10n.kcalUnit}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: macroColors.carbs,
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ),
              if (readinessScore != null)
                ReadinessBadge(score: readinessScore!),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _goalExplanation(l10n),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.3,
              fontFeatures: kTabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
