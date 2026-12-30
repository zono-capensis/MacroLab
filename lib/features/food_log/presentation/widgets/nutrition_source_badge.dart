import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Subtle, localized pill badge indicating the provenance / reliability of a
/// food's nutritional values (Official / Label, USDA, Open Food Facts, User,
/// AI Estimate, or ChefLab).
class NutritionSourceBadge extends StatelessWidget {
  const NutritionSourceBadge({
    super.key,
    required this.source,
    this.compact = true,
  });

  final FoodNutritionSource source;
  final bool compact;

  static String localizedLabel(
    FoodNutritionSource source,
    AppLocalizations l10n,
  ) {
    return switch (source) {
      FoodNutritionSource.icbfOfficial => l10n.foodSourceIcbfOfficial,
      FoodNutritionSource.icbfEstimated => l10n.foodSourceIcbfEstimated,
      FoodNutritionSource.official => l10n.foodSourceOfficial,
      FoodNutritionSource.usda => l10n.foodSourceUsda,
      FoodNutritionSource.openFoodFacts => l10n.foodSourceOpenFoodFacts,
      FoodNutritionSource.user => l10n.foodSourceUser,
      FoodNutritionSource.aiEstimate => l10n.foodSourceAiEstimate,
      FoodNutritionSource.chefLab => l10n.foodSourceChefLab,
    };
  }

  static IconData iconFor(FoodNutritionSource source) {
    return switch (source) {
      FoodNutritionSource.icbfOfficial => Icons.verified_rounded,
      FoodNutritionSource.icbfEstimated => Icons.info_outline_rounded,
      FoodNutritionSource.official => Icons.verified_outlined,
      FoodNutritionSource.usda => Icons.account_balance_outlined,
      FoodNutritionSource.openFoodFacts => Icons.public_rounded,
      FoodNutritionSource.user => Icons.person_outline_rounded,
      FoodNutritionSource.aiEstimate => Icons.auto_awesome_rounded,
      FoodNutritionSource.chefLab => Icons.restaurant_rounded,
    };
  }

  Color _accentColor(ColorScheme colorScheme, MacroColors macroColors) {
    return switch (source) {
      FoodNutritionSource.icbfOfficial => macroColors.calories,
      FoodNutritionSource.icbfEstimated => macroColors.carbs,
      FoodNutritionSource.official => macroColors.calories,
      FoodNutritionSource.usda => macroColors.protein,
      FoodNutritionSource.openFoodFacts => colorScheme.tertiary,
      FoodNutritionSource.user => colorScheme.onSurfaceVariant,
      FoodNutritionSource.aiEstimate => macroColors.carbs,
      FoodNutritionSource.chefLab => macroColors.fats,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String label = localizedLabel(source, l10n);
    final Color accent = _accentColor(colorScheme, macroColors);

    return Semantics(
      label: l10n.foodSourceLabel(label),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 9,
          vertical: compact ? 2 : 4,
        ),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: accent.withValues(alpha: 0.28),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              iconFor(source),
              size: compact ? 12 : 14,
              color: accent,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: (compact
                      ? theme.textTheme.labelSmall
                      : theme.textTheme.labelMedium)
                  ?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 10.5 : 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
