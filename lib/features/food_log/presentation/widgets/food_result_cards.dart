import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/presentation/widgets/nutrition_source_badge.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Card displaying a local catalog food item with macro breakdown per 100 g
/// and a 1-tap quick-add button.
class FoodResultCard extends StatelessWidget {
  const FoodResultCard({
    super.key,
    required this.food,
    required this.onTap,
    required this.onQuickAdd,
  });

  final Food food;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final String primaryName = languageCode == 'es'
        ? (food.nameEs.trim().isNotEmpty ? food.nameEs : food.nameEn)
        : (food.nameEn.trim().isNotEmpty ? food.nameEn : food.nameEs);
    final String? brandLabel =
        (food.brand != null && food.brand!.trim().isNotEmpty)
            ? food.brand!.trim()
            : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      primaryName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (brandLabel != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        brandLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    NutritionSourceBadge(
                      source: FoodNutritionSource.resolve(
                        rawSource: food.source,
                        isCustom: food.isCustom,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: <Widget>[
                        Text(
                          '${food.caloriesPer100g.round()} ${l10n.kcalUnit}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: macroColors.calories,
                            fontWeight: FontWeight.w800,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                        CompactMacroTag(
                          prefix: l10n.macroProteinShort,
                          grams: food.proteinPer100g,
                          unit: l10n.gramsShort,
                          color: macroColors.protein,
                        ),
                        CompactMacroTag(
                          prefix: l10n.macroCarbsShort,
                          grams: food.carbsPer100g,
                          unit: l10n.gramsShort,
                          color: macroColors.carbs,
                        ),
                        CompactMacroTag(
                          prefix: l10n.macroFatsShort,
                          grams: food.fatsPer100g,
                          unit: l10n.gramsShort,
                          color: macroColors.fats,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: '${l10n.quickAddTooltip}: $primaryName',
                child: IconButton.filledTonal(
                  tooltip: l10n.quickAddTooltip,
                  onPressed: onQuickAdd,
                  style: IconButton.styleFrom(
                    backgroundColor:
                        macroColors.calories.withValues(alpha: 0.16),
                    foregroundColor: macroColors.calories,
                    minimumSize: const Size(38, 38),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card displaying a saved composite recipe / meal with per-serving macros and
/// a 1-tap quick-add button.
class RecipeResultCard extends StatelessWidget {
  const RecipeResultCard({
    super.key,
    required this.recipeWithItems,
    required this.onTap,
    required this.onQuickAdd,
  });

  final RecipeWithItems recipeWithItems;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final String recipeName = recipeWithItems.localizedName(languageCode);

    final String servingsText = recipeWithItems.recipe.servings ==
            recipeWithItems.recipe.servings.roundToDouble()
        ? recipeWithItems.recipe.servings.round().toString()
        : recipeWithItems.recipe.servings.toStringAsFixed(1);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      recipeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.ingredientsCountLabel(recipeWithItems.items.length)} · '
                      '$servingsText ${l10n.servingsShort}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: <Widget>[
                        Text(
                          '${recipeWithItems.caloriesPerServing.round()} ${l10n.kcalUnit}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: macroColors.calories,
                            fontWeight: FontWeight.w800,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                        CompactMacroTag(
                          prefix: l10n.macroProteinShort,
                          grams: recipeWithItems.proteinPerServing,
                          unit: l10n.gramsShort,
                          color: macroColors.protein,
                        ),
                        CompactMacroTag(
                          prefix: l10n.macroCarbsShort,
                          grams: recipeWithItems.carbsPerServing,
                          unit: l10n.gramsShort,
                          color: macroColors.carbs,
                        ),
                        CompactMacroTag(
                          prefix: l10n.macroFatsShort,
                          grams: recipeWithItems.fatsPerServing,
                          unit: l10n.gramsShort,
                          color: macroColors.fats,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: '${l10n.quickAddTooltip}: $recipeName',
                child: IconButton.filledTonal(
                  tooltip: l10n.quickAddTooltip,
                  onPressed: onQuickAdd,
                  style: IconButton.styleFrom(
                    backgroundColor:
                        macroColors.calories.withValues(alpha: 0.16),
                    foregroundColor: macroColors.calories,
                    minimumSize: const Size(38, 38),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card displaying an Open Food Facts online search candidate with an
/// Import & Log action.
class OnlineFoodResultCard extends StatelessWidget {
  const OnlineFoodResultCard({
    super.key,
    required this.candidate,
    required this.onImportAndLog,
  });

  final OnlineFoodCandidate candidate;
  final VoidCallback onImportAndLog;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final String? brandLabel =
        (candidate.brand != null && candidate.brand!.trim().isNotEmpty)
            ? candidate.brand!.trim()
            : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              candidate.localizedName(languageCode),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (brandLabel != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                brandLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: NutritionSourceBadge(source: candidate.source),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: <Widget>[
                Text(
                  '${candidate.caloriesPer100g.round()} ${l10n.kcalUnit}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                CompactMacroTag(
                  prefix: l10n.macroProteinShort,
                  grams: candidate.proteinPer100g,
                  unit: l10n.gramsShort,
                  color: macroColors.protein,
                ),
                CompactMacroTag(
                  prefix: l10n.macroCarbsShort,
                  grams: candidate.carbsPer100g,
                  unit: l10n.gramsShort,
                  color: macroColors.carbs,
                ),
                CompactMacroTag(
                  prefix: l10n.macroFatsShort,
                  grams: candidate.fatsPer100g,
                  unit: l10n.gramsShort,
                  color: macroColors.fats,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                onPressed: onImportAndLog,
                icon: const Icon(Icons.download_done_rounded, size: 16),
                label: Text(l10n.importAndLog),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact inline label rendering a single macronutrient value (e.g. `P 31.0g`).
class CompactMacroTag extends StatelessWidget {
  const CompactMacroTag({
    super.key,
    required this.prefix,
    required this.grams,
    required this.unit,
    required this.color,
  });

  final String prefix;
  final double grams;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$prefix ${grams.toStringAsFixed(1)}$unit',
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: kTabularFigures,
          ),
    );
  }
}
