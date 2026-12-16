import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Compact daily Nutrition Quality Index (0–100) card shown on DashboardScreen
/// once the user has logged calories for the selected day.
class NutritionQualityCard extends StatelessWidget {
  const NutritionQualityCard({
    super.key,
    required this.quality,
  });

  final NutritionQualityScore quality;

  Color _tierColor(MacroColors macroColors) {
    return switch (quality.tier) {
      NutritionQualityTier.excellent => macroColors.calories,
      NutritionQualityTier.good => macroColors.protein,
      NutritionQualityTier.fair => macroColors.carbs,
      NutritionQualityTier.needsAttention => macroColors.excess,
    };
  }

  String _tierLabel(AppLocalizations l10n) {
    return switch (quality.tier) {
      NutritionQualityTier.excellent => l10n.qualityExcellent,
      NutritionQualityTier.good => l10n.qualityGood,
      NutritionQualityTier.fair => l10n.qualityFair,
      NutritionQualityTier.needsAttention => l10n.qualityNeedsAttention,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!quality.hasData) {
      return const SizedBox.shrink();
    }

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final Color accent = _tierColor(macroColors);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${quality.score}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.nutritionQualityTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${_tierLabel(l10n)} · ${quality.score}/100',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _SubScoreBadge(
                    label: l10n.proteinDensityLabel,
                    value: '${quality.proteinPer100Kcal.toStringAsFixed(1)}g',
                    points: '${quality.proteinScore}/40',
                    color: macroColors.protein,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SubScoreBadge(
                    label: l10n.fiber,
                    value: '${quality.fiberGrams.round()}${l10n.gramsShort}',
                    points: '${quality.fiberScore}/30',
                    color: macroColors.calories,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SubScoreBadge(
                    label: l10n.sodiumAndSugarLabel,
                    value: '${quality.sodiumMg.round()}${l10n.mgUnit}',
                    points: '${quality.sodiumSugarScore}/30',
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubScoreBadge extends StatelessWidget {
  const _SubScoreBadge({
    required this.label,
    required this.value,
    required this.points,
    required this.color,
  });

  final String label;
  final String value;
  final String points;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            points,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontFeatures: kTabularFigures,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: kTabularFigures,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
