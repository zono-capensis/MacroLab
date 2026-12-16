import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/food_units.dart';
import 'package:macrolab/core/database/tables/foods.dart';

part 'food_dao.g.dart';

/// Data access object for offline bilingual food search, units, and custom foods.
@DriftAccessor(tables: <Type>[Foods, FoodUnits])
class FoodDao extends DatabaseAccessor<AppDatabase> with _$FoodDaoMixin {
  FoodDao(super.db);

  SimpleSelectStatement<$FoodsTable, Food> _buildSearchQuery(String query) {
    final String normalized = query.trim().toLowerCase();
    final SimpleSelectStatement<$FoodsTable, Food> statement = select(foods);

    if (normalized.isNotEmpty) {
      final String pattern = '%$normalized%';
      statement.where(
        ($FoodsTable tbl) =>
            tbl.nameEn.lower().like(pattern) |
            tbl.nameEs.lower().like(pattern),
      );
    }

    statement.orderBy(<OrderingTerm Function($FoodsTable)>[
      ($FoodsTable tbl) => OrderingTerm.asc(tbl.nameEn),
    ]);

    return statement;
  }

  /// Searches foods case-insensitively across both English (`nameEn`) and
  /// Spanish (`nameEs`) names. Returns all foods when [query] is blank.
  Future<List<Food>> searchFoods(String query) {
    return _buildSearchQuery(query).get();
  }

  /// Reactively observes foods matching [query] across both languages.
  Stream<List<Food>> watchSearchFoods(String query) {
    return _buildSearchQuery(query).watch();
  }

  /// Retrieves all household measurement units associated with [foodId].
  Future<List<FoodUnit>> getUnitsForFood(int foodId) {
    return (select(foodUnits)
          ..where(($FoodUnitsTable tbl) => tbl.foodId.equals(foodId))
          ..orderBy(<OrderingTerm Function($FoodUnitsTable)>[
            ($FoodUnitsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();
  }

  /// Reactively observes all household measurement units for [foodId].
  Stream<List<FoodUnit>> watchUnitsForFood(int foodId) {
    return (select(foodUnits)
          ..where(($FoodUnitsTable tbl) => tbl.foodId.equals(foodId))
          ..orderBy(<OrderingTerm Function($FoodUnitsTable)>[
            ($FoodUnitsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .watch();
  }

  /// Creates a user-defined custom food along with its optional household units
  /// inside a single database transaction and returns the new food ID.
  Future<int> insertCustomFood({
    required FoodsCompanion food,
    List<FoodUnitsCompanion> units = const <FoodUnitsCompanion>[],
  }) {
    return transaction(() async {
      final int foodId = await into(foods).insert(
        food.copyWith(isCustom: const Value<bool>(true)),
      );

      for (final FoodUnitsCompanion unit in units) {
        await into(foodUnits).insert(
          unit.copyWith(foodId: Value<int>(foodId)),
        );
      }

      return foodId;
    });
  }
}
