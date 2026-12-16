import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Displays locally detected 30-day nutrition/weight correlations on
/// `ProgressScreen`.
class PatternInsightsCard extends StatelessWidget {
  const PatternInsightsCard({
    super.key,
    required this.insights,
  });

  final List<LocalPatternInsight> insights;

  String _insightMessage(LocalPatternInsight insight, AppLocalizations l10n) {
    return switch (insight.type) {
      PatternInsightType.highSodiumWeightSpike => l10n.patternHighSodiumInsight(
          insight.primaryMetric.toStringAsFixed(2),
          insight.sampleCount,
        ),
      PatternInsightType.lateDinnerWeightSpike => l10n.patternLateDinnerInsight(
          insight.primaryMetric.toStringAsFixed(2),
          insight.sampleCount,
        ),
      PatternInsightType.highProteinCalorieAdherence =>
        l10n.patternHighProteinAdherence(
          insight.primaryMetric.round(),
          insight.sampleCount,
        ),
    };
  }

  IconData _insightIcon(PatternInsightType type) {
    return switch (type) {
      PatternInsightType.highSodiumWeightSpike => Icons.water_drop_outlined,
      PatternInsightType.lateDinnerWeightSpike => Icons.bedtime_outlined,
      PatternInsightType.highProteinCalorieAdherence =>
        Icons.verified_outlined,
    };
  }

  Color _insightColor(PatternInsightType type, MacroColors macroColors) {
    return switch (type) {
      PatternInsightType.highSodiumWeightSpike => macroColors.carbs,
      PatternInsightType.lateDinnerWeightSpike => macroColors.fats,
      PatternInsightType.highProteinCalorieAdherence => macroColors.calories,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.psychology_alt_outlined,
                  size: 20,
                  color: macroColors.protein,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.patternInsightsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (insights.isEmpty)
              Text(
                l10n.noPatternsDetectedYet,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (int i = 0; i < insights.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _insightColor(insights[i].type, macroColors)
                        .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        _insightIcon(insights[i].type),
                        size: 18,
                        color: _insightColor(insights[i].type, macroColors),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _insightMessage(insights[i], l10n),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}
