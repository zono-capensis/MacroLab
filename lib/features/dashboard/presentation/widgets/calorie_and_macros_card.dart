import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Hero Material 3 summary card displaying the animated calorie progress ring
/// and linear progress bars for protein, carbs, and fats.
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
        summary.isOverCalories ? colorScheme.error : macroColors.calories;
    final int ringDisplayCalories = summary.isOverCalories
        ? summary.overCalories.round()
        : summary.remainingCalories.round();
    final String ringSubtitle =
        summary.isOverCalories ? l10n.kcalOver : l10n.kcalRemaining;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                SizedBox(
                  width: 152,
                  height: 152,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: summary.calorieProgress),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double value, _) {
                      return CustomPaint(
                        painter: _CalorieRingPainter(
                          progress: value,
                          trackColor: colorScheme.surfaceContainerHighest,
                          progressColor: ringColor,
                          strokeWidth: 14,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '$ringDisplayCalories',
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      color: ringColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ringSubtitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: summary.isOverCalories
                                        ? colorScheme.error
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
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _CalorieStatRow(
                        label: l10n.consumed,
                        value:
                            '${summary.consumed.calories.round()} ${l10n.kcalUnit}',
                        accentColor: macroColors.calories,
                      ),
                      const SizedBox(height: 16),
                      _CalorieStatRow(
                        label: l10n.goal,
                        value:
                            '${summary.target.calories.round()} ${l10n.kcalUnit}',
                        accentColor: colorScheme.onSurface,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(height: 1, color: colorScheme.outlineVariant),
            const SizedBox(height: 16),
            _MacroProgressBar(
              label: l10n.protein,
              consumedGrams: summary.consumed.proteinGrams,
              targetGrams: summary.target.proteinGrams,
              progress: summary.proteinProgress,
              color: macroColors.protein,
              gramsShort: l10n.gramsShort,
            ),
            const SizedBox(height: 12),
            _MacroProgressBar(
              label: l10n.carbs,
              consumedGrams: summary.consumed.carbsGrams,
              targetGrams: summary.target.carbsGrams,
              progress: summary.carbsProgress,
              color: macroColors.carbs,
              gramsShort: l10n.gramsShort,
            ),
            const SizedBox(height: 12),
            _MacroProgressBar(
              label: l10n.fats,
              consumedGrams: summary.consumed.fatsGrams,
              targetGrams: summary.target.fatsGrams,
              progress: summary.fatsProgress,
              color: macroColors.fats,
              gramsShort: l10n.gramsShort,
            ),
            const SizedBox(height: 8),
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(top: 4),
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

class _SodiumBarRow extends StatelessWidget {
  const _SodiumBarRow({
    required this.label,
    required this.consumedMg,
    required this.limitMg,
    required this.progress,
    required this.isOver,
    required this.mgUnit,
  });

  final String label;
  final double consumedMg;
  final double limitMg;
  final double progress;
  final bool isOver;
  final String mgUnit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color barColor =
        isOver ? colorScheme.error : colorScheme.tertiary;

    return Column(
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
                color: isOver ? colorScheme.error : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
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
          ),
        ),
      ],
    );
  }
}

class _CalorieStatRow extends StatelessWidget {
  const _CalorieStatRow({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: accentColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MacroProgressBar extends StatelessWidget {
  const _MacroProgressBar({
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
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${consumedGrams.round()} / ${targetGrams.round()} $gramsShort',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: progress),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double animatedValue, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: animatedValue,
                minHeight: 8,
                backgroundColor: color.withValues(alpha: 0.16),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            );
          },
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
