import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/data/cheflab_handoff_service.dart';
import 'package:macrolab/features/food_log/domain/macro_gap_matcher.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Opens the reverse macro matcher ("What can I eat?") sheet for [gap],
/// returning `true` if the user logged one of the suggested foods/recipes.
Future<bool> showMacroGapMatcherSheet(
  BuildContext context, {
  required MacroGap gap,
  required MealType mealType,
  required String dateIso,
}) async {
  final bool? added = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (BuildContext context, ScrollController scrollController) {
          return MacroGapMatcherSheet(
            gap: gap,
            mealType: mealType,
            dateIso: dateIso,
            scrollController: scrollController,
          );
        },
      );
    },
  );
  return added ?? false;
}

/// Interactive reverse-matcher sheet ranking foods & saved recipes by how
/// cleanly they cover the remaining daily macros without overshooting calories.
class MacroGapMatcherSheet extends ConsumerStatefulWidget {
  const MacroGapMatcherSheet({
    super.key,
    required this.gap,
    required this.mealType,
    required this.dateIso,
    this.scrollController,
  });

  final MacroGap gap;
  final MealType mealType;
  final String dateIso;
  final ScrollController? scrollController;

  @override
  ConsumerState<MacroGapMatcherSheet> createState() =>
      _MacroGapMatcherSheetState();
}

class _MacroGapMatcherSheetState extends ConsumerState<MacroGapMatcherSheet> {
  bool _isLoading = true;
  List<MacroGapSuggestion> _suggestions = const <MacroGapSuggestion>[];

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    try {
      final List<Food> foods = await ref.read(foodDaoProvider).searchFoods('');
      final List<RecipeWithItems> recipes =
          await ref.read(recipeDaoProvider).watchRecipes().first;
      final List<MacroGapSuggestion> matches = MacroGapMatcher.findMatches(
        gap: widget.gap,
        foods: foods,
        recipes: recipes,
        limit: 15,
      );
      if (mounted) {
        setState(() {
          _suggestions = matches;
          _isLoading = false;
        });
      }
    } catch (e, st) {
      AppLogger.error(
        'MacroGapMatcherSheet',
        e,
        st,
        'Failed loading macro gap suggestions',
      );
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _logSuggestion(MacroGapSuggestion suggestion) async {
    if (suggestion.isRecipe && suggestion.recipe != null) {
      await ref.read(recipeDaoProvider).logRecipeToMeal(
            recipeId: suggestion.recipe!.recipe.id,
            dateIso: widget.dateIso,
            mealType: widget.mealType.storageValue,
            servingsMultiplier: suggestion.suggestedServings,
          );
    } else if (suggestion.food != null) {
      await ref.read(dailyLogDaoProvider).addLog(
            DailyLogsCompanion.insert(
              logDate: widget.dateIso,
              mealType: widget.mealType.storageValue,
              foodId: Value<int?>(suggestion.food!.id),
              quantity: suggestion.suggestedGrams,
              unitLabelEn: '1 g',
              unitLabelEs: '1 g',
              totalGrams: suggestion.suggestedGrams,
            ),
          );
    }
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _openChefLab() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ChefLabLaunchStatus status =
        await ChefLabHandoffService.openChefLabRecipes(
      gap: widget.gap,
      mealType: widget.mealType,
    );
    if (!mounted || status == ChefLabLaunchStatus.launched) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.chefLabNotInstalledMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.whatCanIEatTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.remainingMacrosBanner(
                    widget.gap.remainingCalories.round(),
                    widget.gap.remainingProteinGrams.round(),
                    widget.gap.remainingCarbsGrams.round(),
                    widget.gap.remainingFatsGrams.round(),
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w700,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 42),
                  ),
                  onPressed: _openChefLab,
                  icon: const Icon(Icons.restaurant_rounded, size: 18),
                  label: Text(l10n.chefLabFindRecipeButton),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.chefLabHandoffSubtitle,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _suggestions.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.noMacroGapSuggestions,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: widget.scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: _suggestions.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final MacroGapSuggestion item = _suggestions[index];
                          final String portionText = item.isRecipe
                              ? '${item.suggestedServings}× ${l10n.servingsShort} · '
                                  '${item.suggestedGrams.round()} ${l10n.gramsShort}'
                              : '${item.suggestedGrams.round()} ${l10n.gramsShort}';

                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _logSuggestion(item),
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 12, 12, 12),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            children: <Widget>[
                                              Expanded(
                                                child: Text(
                                                  item.localizedName(
                                                    languageCode,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: macroColors.calories
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  l10n.fitScoreBadge(
                                                    item.fitScore,
                                                  ),
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: macroColors.calories,
                                                    fontWeight: FontWeight.w800,
                                                    fontFeatures:
                                                        kTabularFigures,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '$portionText · ${item.calories.round()} ${l10n.kcalUnit}',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                              fontFeatures: kTabularFigures,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${l10n.macroProteinShort} ${item.proteinGrams.toStringAsFixed(1)}${l10n.gramsShort} · '
                                            '${l10n.macroCarbsShort} ${item.carbsGrams.toStringAsFixed(1)}${l10n.gramsShort} · '
                                            '${l10n.macroFatsShort} ${item.fatsGrams.toStringAsFixed(1)}${l10n.gramsShort}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                              fontFeatures: kTabularFigures,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton.filledTonal(
                                      tooltip: l10n.addToMeal,
                                      onPressed: () => _logSuggestion(item),
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(38, 38),
                                        padding: EdgeInsets.zero,
                                      ),
                                      icon: const Icon(Icons.add_rounded),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
