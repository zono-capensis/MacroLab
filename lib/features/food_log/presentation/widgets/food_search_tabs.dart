import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';
import 'package:macrolab/features/food_log/presentation/widgets/food_result_cards.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Tab list displaying recent, frequent, or custom foods with consistent
/// loading, error, and empty states.
class FoodListTab extends StatelessWidget {
  const FoodListTab({
    super.key,
    required this.foodsAsync,
    required this.emptyMessage,
    required this.onTapFood,
    required this.onQuickAddFood,
  });

  final AsyncValue<List<Food>> foodsAsync;
  final String emptyMessage;
  final ValueChanged<Food> onTapFood;
  final ValueChanged<Food> onQuickAddFood;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return foodsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(emptyMessage, textAlign: TextAlign.center),
        ),
      ),
      data: (List<Food> foods) {
        if (foods.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: foods.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int index) {
            final Food food = foods[index];
            return FoodResultCard(
              food: food,
              onTap: () => onTapFood(food),
              onQuickAdd: () => onQuickAddFood(food),
            );
          },
        );
      },
    );
  }
}

/// Tab list displaying saved composite recipes / My Meals with a quick CTA
/// empty state.
class RecipesTab extends StatelessWidget {
  const RecipesTab({
    super.key,
    required this.recipesAsync,
    required this.onCreateRecipe,
    required this.onTapRecipe,
    required this.onQuickAddRecipe,
  });

  final AsyncValue<List<RecipeWithItems>> recipesAsync;
  final VoidCallback onCreateRecipe;
  final ValueChanged<RecipeWithItems> onTapRecipe;
  final ValueChanged<RecipeWithItems> onQuickAddRecipe;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return recipesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.noRecipesYet, textAlign: TextAlign.center),
        ),
      ),
      data: (List<RecipeWithItems> recipes) {
        if (recipes.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.restaurant_menu_rounded,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noRecipesYet,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: onCreateRecipe,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.createRecipe),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: recipes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int index) {
            final RecipeWithItems recipe = recipes[index];
            return RecipeResultCard(
              recipeWithItems: recipe,
              onTap: () => onTapRecipe(recipe),
              onQuickAdd: () => onQuickAddRecipe(recipe),
            );
          },
        );
      },
    );
  }
}

/// Instant search view rendering local SQLite hits, empty/error states, and
/// the optional Open Food Facts online catalog fallback section.
class InstantSearchResultsView extends StatelessWidget {
  const InstantSearchResultsView({
    super.key,
    required this.foodsAsync,
    required this.canSearchOnline,
    required this.isSearchingOnline,
    required this.hasSearchedOnline,
    this.onlineSearchError,
    required this.onlineResults,
    required this.onTapFood,
    required this.onQuickAddFood,
    required this.onSearchOnline,
    required this.onImportOnlineCandidate,
  });

  final AsyncValue<List<Food>> foodsAsync;
  final bool canSearchOnline;
  final bool isSearchingOnline;
  final bool hasSearchedOnline;
  final OnlineSearchException? onlineSearchError;
  final List<OnlineFoodCandidate> onlineResults;

  String _localizedOnlineError(
    AppLocalizations l10n,
    OnlineSearchException error,
  ) {
    return switch (error.type) {
      OnlineSearchErrorType.noConnection => l10n.onlineSearchNoConnectionError,
      OnlineSearchErrorType.timeout => l10n.onlineSearchTimeoutError,
      OnlineSearchErrorType.rateLimited => error.isUsdaDemoKeyRateLimit
          ? l10n.usdaDemoKeyRateLimitedError
          : l10n.onlineSearchRateLimitedError,
      OnlineSearchErrorType.notFound => l10n.noOnlineResults,
      OnlineSearchErrorType.serverError => l10n.onlineSearchServerError(
          error.statusCode ?? 500,
        ),
      OnlineSearchErrorType.parseError => l10n.onlineSearchParseError,
    };
  }
  final ValueChanged<Food> onTapFood;
  final ValueChanged<Food> onQuickAddFood;
  final VoidCallback onSearchOnline;
  final ValueChanged<OnlineFoodCandidate> onImportOnlineCandidate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return foodsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.noResultsFound, textAlign: TextAlign.center),
        ),
      ),
      data: (List<Food> foods) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: <Widget>[
            if (foods.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 28,
                ),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.search_off_rounded,
                      size: 44,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.noResultsFound,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final Food food in foods) ...<Widget>[
                FoodResultCard(
                  food: food,
                  onTap: () => onTapFood(food),
                  onQuickAdd: () => onQuickAddFood(food),
                ),
                const SizedBox(height: 8),
              ],
            if (canSearchOnline) ...<Widget>[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: isSearchingOnline ? null : onSearchOnline,
                icon: isSearchingOnline
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.travel_explore_rounded),
                label: Text(
                  isSearchingOnline
                      ? l10n.searchingOnline
                      : l10n.searchOnlineCatalog,
                ),
              ),
            ],
            if (hasSearchedOnline && !isSearchingOnline) ...<Widget>[
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.public_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.onlineResults,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (onlineSearchError != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _localizedOnlineError(l10n, onlineSearchError!),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                )
              else if (onlineResults.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.noOnlineResults,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (final OnlineFoodCandidate candidate
                    in onlineResults) ...<Widget>[
                  OnlineFoodResultCard(
                    candidate: candidate,
                    onImportAndLog: () => onImportOnlineCandidate(candidate),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ],
        );
      },
    );
  }
}
