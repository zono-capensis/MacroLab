import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Dedicated **Target Weight Projection** card in `ProgressScreen` showing:
/// - Current weight, target weight, weekly pace (`kg/wk`), and estimated
///   arrival date + weeks remaining.
/// - A dedicated `fl_chart` line graph plotting recent weight history (solid),
///   a horizontal dotted target weight line, and a dotted projected curve from
///   today to the estimated target date intercepting `targetWeightKg`.
/// - Interactive `±200 kcal/day` what-if simulation controls.
class GoalProjectionCard extends StatelessWidget {
  const GoalProjectionCard({
    super.key,
    required this.projection,
    required this.simulatedDelta,
    required this.onSimulatedDeltaChanged,
    this.history = const <WeightLog>[],
  });

  final GoalProjectionResult projection;
  final int simulatedDelta;
  final ValueChanged<int> onSimulatedDeltaChanged;

  /// Chronologically ordered weight history (`oldest -> newest`).
  final List<WeightLog> history;

  String _signedRate(double rate) {
    final String formatted = rate.toStringAsFixed(2);
    return rate > 0 ? '+$formatted' : formatted;
  }

  String _shortDate(DateTime date, String localeTag) {
    return DateFormat.MMMd(localeTag).format(date);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String localeTag = Localizations.localeOf(context).toLanguageTag();

    final List<WeightLog> recentHistory = history.length > 14
        ? history.sublist(history.length - 14)
        : history;

    final bool hasChartData =
        recentHistory.isNotEmpty || projection.futurePoints.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.auto_graph_rounded,
                  size: 20,
                  color: macroColors.calories,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.targetWeightProjectionTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _ProjectionMetricTile(
                    label: l10n.currentWeight,
                    value:
                        '${projection.smoothedCurrentWeightKg.toStringAsFixed(1)} ${l10n.kgUnit}',
                    valueColor: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ProjectionMetricTile(
                    label: l10n.targetWeight,
                    value:
                        '${projection.targetWeightKg.toStringAsFixed(1)} ${l10n.kgUnit}',
                    valueColor: macroColors.calories,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ProjectionMetricTile(
                    label: l10n.weeklyRateLabel,
                    value: projection.status ==
                            GoalProjectionStatus.insufficientData
                        ? '—'
                        : '${_signedRate(projection.weeklyRateKg)} ${l10n.kgPerWeekUnit}',
                    valueColor: projection.status ==
                            GoalProjectionStatus.movingAway
                        ? colorScheme.error
                        : colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            switch (projection.status) {
              GoalProjectionStatus.insufficientData => Text(
                  l10n.projectionNeedMoreData,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              GoalProjectionStatus.goalReached => Row(
                  children: <Widget>[
                    Icon(
                      Icons.emoji_events_rounded,
                      color: macroColors.calories,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.projectionGoalReached,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: macroColors.calories,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              GoalProjectionStatus.movingAway => Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: macroColors.carbs.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.trending_flat_rounded,
                        size: 20,
                        color: macroColors.carbs,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.projectionMovingAway,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              GoalProjectionStatus.onTrack => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: macroColors.calories.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.estimatedGoalDateLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              projection.estimatedGoalDate != null
                                  ? DateFormat.yMMMd(localeTag)
                                      .format(projection.estimatedGoalDate!)
                                  : '--',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: macroColors.calories,
                                fontWeight: FontWeight.w800,
                                fontFeatures: kTabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (projection.daysToGoal != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              l10n.weeksRemainingLabel(
                                (projection.daysToGoal! / 7.0)
                                    .toStringAsFixed(1),
                              ),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
                                fontFeatures: kTabularFigures,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.daysCountLabel(projection.daysToGoal!),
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
            },
            if (hasChartData) ...<Widget>[
              const SizedBox(height: 16),
              _ProjectionCurveChart(
                recentHistory: recentHistory,
                projection: projection,
                localeTag: localeTag,
                shortDate: _shortDate,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: <Widget>[
                  _ChartLegendItem(
                    color: colorScheme.primary,
                    label: l10n.weightHistory,
                    dashed: false,
                  ),
                  if (projection.futurePoints.isNotEmpty)
                    _ChartLegendItem(
                      color: macroColors.carbs,
                      label: l10n.projectedCurveLegend,
                      dashed: true,
                    ),
                  _ChartLegendItem(
                    color: macroColors.calories,
                    label: l10n.targetWeight,
                    dashed: true,
                  ),
                ],
              ),
            ],
            if (projection.status != GoalProjectionStatus.insufficientData &&
                projection.status != GoalProjectionStatus.goalReached) ...<Widget>[
              const SizedBox(height: 14),
              Text(
                l10n.whatIfSimulationLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const <ButtonSegment<int>>[
                  ButtonSegment<int>(value: -200, label: Text('-200')),
                  ButtonSegment<int>(value: 0, label: Text('0')),
                  ButtonSegment<int>(value: 200, label: Text('+200')),
                ],
                selected: <int>{simulatedDelta},
                onSelectionChanged: (Set<int> selection) {
                  onSimulatedDeltaChanged(selection.first);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProjectionMetricTile extends StatelessWidget {
  const _ProjectionMetricTile({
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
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
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w700,
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectionCurveChart extends StatelessWidget {
  const _ProjectionCurveChart({
    required this.recentHistory,
    required this.projection,
    required this.localeTag,
    required this.shortDate,
  });

  final List<WeightLog> recentHistory;
  final GoalProjectionResult projection;
  final String localeTag;
  final String Function(DateTime date, String localeTag) shortDate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final List<({DateTime date, double weightKg})> historicalPoints =
        <({DateTime date, double weightKg})>[];
    for (final WeightLog entry in recentHistory) {
      final DateTime? parsed = DateTime.tryParse(entry.logDate);
      if (parsed != null) {
        historicalPoints.add((date: parsed, weightKg: entry.weightKg));
      }
    }
    if (historicalPoints.isEmpty) {
      final DateTime now = DateTime.now();
      historicalPoints.add((
        date: DateTime(now.year, now.month, now.day),
        weightKg: projection.smoothedCurrentWeightKg,
      ));
    }

    final DateTime anchorDate = historicalPoints.first.date;
    double daysFromAnchor(DateTime d) =>
        d.difference(anchorDate).inHours / 24.0;

    final List<FlSpot> historySpots = historicalPoints
        .map((({DateTime date, double weightKg}) pt) =>
            FlSpot(daysFromAnchor(pt.date), pt.weightKg))
        .toList();

    final List<FlSpot> projectedSpots = <FlSpot>[];
    if (projection.futurePoints.isNotEmpty) {
      projectedSpots.add(historySpots.last);
      for (final ProjectedWeightPoint pt in projection.futurePoints) {
        final double x = daysFromAnchor(pt.date);
        if (x > projectedSpots.last.x) {
          projectedSpots.add(FlSpot(x, pt.weightKg));
        }
      }
    }

    double minWeight = projection.targetWeightKg;
    double maxWeight = projection.targetWeightKg;
    for (final FlSpot s in historySpots) {
      minWeight = math.min(minWeight, s.y);
      maxWeight = math.max(maxWeight, s.y);
    }
    for (final FlSpot s in projectedSpots) {
      minWeight = math.min(minWeight, s.y);
      maxWeight = math.max(maxWeight, s.y);
    }

    final double spanY = math.max(maxWeight - minWeight, 2.0);
    final double padY = math.max(spanY * 0.2, 0.8);
    final double minY = (minWeight - padY).floorToDouble();
    final double maxY = (maxWeight + padY).ceilToDouble();
    final double yInterval = math.max(((maxY - minY) / 4).ceilToDouble(), 1.0);

    final double minX = historySpots.first.x;
    final double rawMaxX = projectedSpots.isNotEmpty
        ? projectedSpots.last.x
        : historySpots.last.x;
    final double maxX = rawMaxX <= minX ? minX + 1.0 : rawMaxX;
    final double xSpan = maxX - minX;
    final double xInterval = math.max((xSpan / 3).ceilToDouble(), 1.0);

    return Semantics(
      label: l10n.semanticsGoalProjectionChart(
        projection.smoothedCurrentWeightKg.toStringAsFixed(1),
        projection.targetWeightKg.toStringAsFixed(1),
      ),
      child: SizedBox(
        height: 196,
        child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: yInterval,
            getDrawingHorizontalLine: (_) => FlLine(
              color: colorScheme.outlineVariant.withValues(alpha: 0.45),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: yInterval,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      value.toStringAsFixed(0),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: xInterval,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value < minX - 0.1 || value > maxX + 0.1) {
                    return const SizedBox.shrink();
                  }
                  final DateTime labelDate = anchorDate.add(
                    Duration(days: value.round()),
                  );
                  final bool isProjected = value > historySpots.last.x + 0.1;
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      shortDate(labelDate, localeTag),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isProjected
                            ? macroColors.carbs
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: <HorizontalLine>[
              HorizontalLine(
                y: projection.targetWeightKg,
                color: macroColors.calories,
                strokeWidth: 1.6,
                dashArray: <int>[6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  padding: const EdgeInsets.only(bottom: 2),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w700,
                    fontFeatures: kTabularFigures,
                  ),
                  labelResolver: (_) =>
                      '${l10n.targetWeight}: '
                      '${projection.targetWeightKg.toStringAsFixed(1)} ${l10n.kgUnit}',
                ),
              ),
            ],
          ),
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => colorScheme.inverseSurface,
              getTooltipItems: (List<LineBarSpot> touchedSpots) {
                return touchedSpots.map((LineBarSpot spot) {
                  final DateTime pointDate = anchorDate.add(
                    Duration(days: spot.x.round()),
                  );
                  return LineTooltipItem(
                    '${spot.y.toStringAsFixed(1)} ${l10n.kgUnit}\n'
                    '${shortDate(pointDate, localeTag)}',
                    theme.textTheme.labelSmall!.copyWith(
                      color: colorScheme.onInverseSurface,
                      fontWeight: FontWeight.w600,
                      fontFeatures: kTabularFigures,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: <LineChartBarData>[
            LineChartBarData(
              spots: historySpots,
              isCurved: true,
              curveSmoothness: 0.25,
              color: colorScheme.primary,
              barWidth: 2.8,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: historySpots.length <= 14,
                getDotPainter: (
                  FlSpot spot,
                  double percent,
                  LineChartBarData bar,
                  int index,
                ) =>
                    FlDotCirclePainter(
                  radius: 3.2,
                  color: colorScheme.primary,
                  strokeWidth: 1.5,
                  strokeColor: colorScheme.surface,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: colorScheme.primary.withValues(alpha: 0.10),
              ),
            ),
            if (projectedSpots.length >= 2)
              LineChartBarData(
                spots: projectedSpots,
                isCurved: false,
                color: macroColors.carbs,
                barWidth: 2.5,
                dashArray: <int>[6, 4],
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  checkToShowDot: (FlSpot spot, LineChartBarData barData) =>
                      spot == projectedSpots.last,
                  getDotPainter: (
                    FlSpot spot,
                    double percent,
                    LineChartBarData bar,
                    int index,
                  ) =>
                      FlDotCirclePainter(
                    radius: 4.5,
                    color: macroColors.calories,
                    strokeWidth: 2,
                    strokeColor: colorScheme.surface,
                  ),
                ),
                belowBarData: BarAreaData(show: false),
              ),
          ],
        ),
      ),
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  const _ChartLegendItem({
    required this.color,
    required this.label,
    required this.dashed,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (dashed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(width: 6, height: 2.5, color: color),
              const SizedBox(width: 2),
              Container(width: 6, height: 2.5, color: color),
            ],
          )
        else
          Container(
            width: 14,
            height: 2.5,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
