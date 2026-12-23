import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/progress/domain/adherence_analytics.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// 7-day and 30-day nutrition adherence analytics card for `ProgressScreen`
/// displaying current logging streak, macro/sodium averages vs goal, and top
/// food/calorie/sodium contributors.
class AdherenceAnalyticsSection extends StatefulWidget {
  const AdherenceAnalyticsSection({
    super.key,
    required this.report,
    required this.profile,
    this.useNetCarbs = false,
  });

  final AdherenceAnalyticsReport report;
  final UserProfile? profile;
  final bool useNetCarbs;

  @override
  State<AdherenceAnalyticsSection> createState() =>
      _AdherenceAnalyticsSectionState();
}

class _AdherenceAnalyticsSectionState extends State<AdherenceAnalyticsSection> {
  int _selectedWindow = 7;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final AnalyticsWindowStats stats = _selectedWindow == 7
        ? widget.report.last7Days
        : widget.report.last30Days;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.adherenceAnalyticsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: macroColors.carbs.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: macroColors.carbs,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${l10n.currentStreakLabel}: '
                        '${l10n.daysCountLabel(widget.report.currentStreakDays)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: macroColors.carbs,
                          fontWeight: FontWeight.w800,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!widget.report.hasAnyData)
              Text(
                l10n.noAnalyticsDataYet,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else ...<Widget>[
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: <ButtonSegment<int>>[
                  ButtonSegment<int>(value: 7, label: Text(l10n.window7Days)),
                  ButtonSegment<int>(value: 30, label: Text(l10n.window30Days)),
                ],
                selected: <int>{_selectedWindow},
                onSelectionChanged: (Set<int> selection) {
                  setState(() => _selectedWindow = selection.first);
                },
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    l10n.dailyAverages,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.loggedDaysLabel(stats.loggedDays, stats.windowDays),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _AverageRow(
                label: l10n.calories,
                actual: stats.avgCalories,
                target: widget.profile?.dailyCalories ?? 0.0,
                unit: l10n.kcalUnit,
                color: macroColors.calories,
              ),
              _AverageRow(
                label: l10n.protein,
                actual: stats.avgProteinGrams,
                target: widget.profile?.proteinGrams ?? 0.0,
                unit: l10n.gramsShort,
                color: macroColors.protein,
              ),
              _AverageRow(
                label: widget.useNetCarbs ? l10n.netCarbs : l10n.carbs,
                actual: widget.useNetCarbs
                    ? stats.avgNetCarbsGrams
                    : stats.avgCarbsGrams,
                target: widget.profile?.carbsGrams ?? 0.0,
                unit: l10n.gramsShort,
                color: macroColors.carbs,
              ),
              _AverageRow(
                label: l10n.fats,
                actual: stats.avgFatsGrams,
                target: widget.profile?.fatsGrams ?? 0.0,
                unit: l10n.gramsShort,
                color: macroColors.fats,
              ),
              _AverageRow(
                label: l10n.sodium,
                actual: stats.avgSodiumMg,
                target: widget.profile?.dailySodiumLimitMg ?? 2300.0,
                unit: l10n.mgUnit,
                color: colorScheme.onSurfaceVariant,
              ),
              if (widget.report.topFrequentFoods.isNotEmpty) ...<Widget>[
                const SizedBox(height: 14),
                Divider(height: 1, color: colorScheme.outlineVariant),
                const SizedBox(height: 12),
                Text(
                  l10n.topFoodsTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                for (final FoodAnalyticsRankItem item
                    in widget.report.topFrequentFoods)
                  _RankLine(
                    name: item.localizedName(languageCode),
                    metric: l10n.timesLoggedLabel(item.logCount),
                  ),
              ],
              if (widget.report.topCalorieSources.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  l10n.topCalorieSourcesTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                for (final FoodAnalyticsRankItem item
                    in widget.report.topCalorieSources)
                  _RankLine(
                    name: item.localizedName(languageCode),
                    metric: '${item.totalCalories.round()} ${l10n.kcalUnit}',
                    valueColor: macroColors.calories,
                  ),
              ],
              if (widget.report.topSodiumSources.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  l10n.topSodiumSourcesTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                for (final FoodAnalyticsRankItem item
                    in widget.report.topSodiumSources)
                  _RankLine(
                    name: item.localizedName(languageCode),
                    metric: '${item.totalSodiumMg.round()} ${l10n.mgUnit}',
                    valueColor: macroColors.carbs,
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _AverageRow extends StatelessWidget {
  const _AverageRow({
    required this.label,
    required this.actual,
    required this.target,
    required this.unit,
    required this.color,
  });

  final String label;
  final double actual;
  final double target;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double progress = target > 0 ? (actual / target).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                target > 0
                    ? '${actual.round()} / ${target.round()} $unit'
                    : '${actual.round()} $unit',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: theme.colorScheme.outlineVariant,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankLine extends StatelessWidget {
  const _RankLine({
    required this.name,
    required this.metric,
    this.valueColor,
  });

  final String name;
  final String metric;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            metric,
            style: theme.textTheme.labelSmall?.copyWith(
              color: valueColor ?? theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontFeatures: kTabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
