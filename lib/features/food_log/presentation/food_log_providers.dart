import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';

/// Filter parameters for reactive offline food search.
typedef FoodSearchFilter = ({String query, bool customOnly});

/// Reactively provides the 15 most recently logged foods (backfilled with
/// catalog staples when fewer logs exist).
final StreamProvider<List<Food>> recentFoodsProvider =
    StreamProvider<List<Food>>((Ref ref) {
  return ref.watch(foodDaoProvider).watchRecentFoods(limit: 15);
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
