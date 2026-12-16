import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';

/// Filter parameters for reactive offline food search.
typedef FoodSearchFilter = ({String query, bool customOnly});

/// Reactively provides the 15 most recently logged foods (backfilled with
/// catalog staples when fewer logs exist).
final StreamProvider<List<Food>> recentFoodsProvider =
    StreamProvider<List<Food>>((Ref ref) {
  return ref.watch(foodDaoProvider).watchRecentFoods(limit: 15);
});

/// Reactively provides the 20 most frequently logged foods ordered by usage count.
final StreamProvider<List<Food>> frequentFoodsProvider =
    StreamProvider<List<Food>>((Ref ref) {
  return ref.watch(foodDaoProvider).watchFrequentFoods(limit: 20);
});

/// Reactively provides all user-created custom foods.
final StreamProvider<List<Food>> customFoodsProvider =
    StreamProvider<List<Food>>((Ref ref) {
  return ref.watch(foodDaoProvider).watchSearchFoods('', customOnly: true);
});

/// Reactively provides all saved recipes / meals with their ingredients and macros.
final StreamProvider<List<RecipeWithItems>> recipesProvider =
    StreamProvider<List<RecipeWithItems>>((Ref ref) {
  return ref.watch(recipeDaoProvider).watchRecipes();
});

/// Reactively searches foods matching [filter.query] and [filter.customOnly].
final AutoDisposeStreamProviderFamily<List<Food>, FoodSearchFilter>
    foodSearchResultsProvider =
    StreamProvider.autoDispose.family<List<Food>, FoodSearchFilter>(
  (Ref ref, FoodSearchFilter filter) {
    return ref.watch(foodDaoProvider).watchSearchFoods(
          filter.query,
          customOnly: filter.customOnly,
        );
  },
);
