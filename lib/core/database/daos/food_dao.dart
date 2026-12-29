import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/daily_logs.dart';
import 'package:macrolab/core/database/tables/food_units.dart';
import 'package:macrolab/core/database/tables/foods.dart';
import 'package:macrolab/core/utils/string_normalizer.dart';

part 'food_dao.g.dart';

/// Data access object for offline bilingual food search, units, recent foods,
/// and custom food creation.
@DriftAccessor(tables: <Type>[Foods, FoodUnits, DailyLogs])
class FoodDao extends DatabaseAccessor<AppDatabase> with _$FoodDaoMixin {
  FoodDao(super.db);

  SimpleSelectStatement<$FoodsTable, Food> _baseFoodsQuery({
    bool customOnly = false,
  }) {
    final SimpleSelectStatement<$FoodsTable, Food> statement = select(foods);
    if (customOnly) {
      statement.where(($FoodsTable tbl) => tbl.isCustom.equals(true));
    }
    statement.orderBy(<OrderingTerm Function($FoodsTable)>[
      ($FoodsTable tbl) => OrderingTerm.asc(tbl.nameEn),
    ]);
    return statement;
  }

  List<Food> _filterAndRankFoods(List<Food> candidates, String query) {
    final String normalizedQuery = normalizeSearchText(query);
    if (normalizedQuery.isEmpty) {
      return candidates;
    }

    final List<({Food food, int rank, bool isBranded, int matchedLength})>
        scored = <({Food food, int rank, bool isBranded, int matchedLength})>[];
    for (final Food food in candidates) {
      final ({int rank, int matchedLength})? match = _matchScore(
        food,
        normalizedQuery,
      );
      if (match != null) {
        final bool isBranded =
            food.brand != null && food.brand!.trim().isNotEmpty;
        scored.add((
          food: food,
          rank: match.rank,
          isBranded: isBranded,
          matchedLength: match.matchedLength,
        ));
      }
    }

    scored.sort((
      ({Food food, int rank, bool isBranded, int matchedLength}) a,
      ({Food food, int rank, bool isBranded, int matchedLength}) b,
    ) {
      final int rankCmp = a.rank.compareTo(b.rank);
      if (rankCmp != 0) {
        return rankCmp;
      }
      // For name matches, prefer generic unbranded base staples over branded
      // supermarket variants unless the user explicitly matched a brand.
      if (a.rank <= 2 && a.isBranded != b.isBranded) {
        return a.isBranded ? 1 : -1;
      }
      final int lengthCmp = a.matchedLength.compareTo(b.matchedLength);
      if (lengthCmp != 0) {
        return lengthCmp;
      }
      return a.food.nameEn.toLowerCase().compareTo(b.food.nameEn.toLowerCase());
    });

    return scored
        .map(
          (({Food food, int rank, bool isBranded, int matchedLength}) entry) =>
              entry.food,
        )
        .toList();
  }

  ({int rank, int matchedLength})? _matchScore(
    Food food,
    String normalizedQuery,
  ) {
    final String nameEn = normalizeSearchText(food.nameEn);
    final String nameEs = normalizeSearchText(food.nameEs);
    final String brand = normalizeSearchText(food.brand ?? '');

    if (nameEn == normalizedQuery || nameEs == normalizedQuery) {
      final int len = nameEn == normalizedQuery ? nameEn.length : nameEs.length;
      return (rank: 0, matchedLength: len);
    }
    final bool enPrefix = nameEn.startsWith(normalizedQuery);
    final bool esPrefix = nameEs.startsWith(normalizedQuery);
    if (enPrefix || esPrefix) {
      final int len = enPrefix && esPrefix
          ? (nameEn.length < nameEs.length ? nameEn.length : nameEs.length)
          : (enPrefix ? nameEn.length : nameEs.length);
      return (rank: 1, matchedLength: len);
    }
    final bool enContains = nameEn.contains(normalizedQuery);
    final bool esContains = nameEs.contains(normalizedQuery);
    if (enContains || esContains) {
      final int len = enContains && esContains
          ? (nameEn.length < nameEs.length ? nameEn.length : nameEs.length)
          : (enContains ? nameEn.length : nameEs.length);
      return (rank: 2, matchedLength: len);
    }
    if (brand.isNotEmpty && brand.contains(normalizedQuery)) {
      return (rank: 3, matchedLength: brand.length);
    }
    return null;
  }

  /// Searches foods case- and diacritic-insensitively across `nameEn`, `nameEs`,
  /// and `brand`, prioritizing exact and prefix matches.
  Future<List<Food>> searchFoods(
    String query, {
    bool customOnly = false,
  }) async {
    final List<Food> all = await _baseFoodsQuery(customOnly: customOnly).get();
    return _filterAndRankFoods(all, query);
  }

  /// Reactively observes foods matching [query] across `nameEn`, `nameEs`, and
  /// `brand`, ranked with exact/prefix matches first.
  Stream<List<Food>> watchSearchFoods(
    String query, {
    bool customOnly = false,
  }) {
    return _baseFoodsQuery(customOnly: customOnly).watch().map(
          (List<Food> all) => _filterAndRankFoods(all, query),
        );
  }

  /// Reactively observes the most recently logged distinct foods from
  /// [DailyLogs], backfilling with base catalog foods up to [limit].
  Stream<List<Food>> watchRecentFoods({int limit = 15}) {
    return customSelect(
      '''
      SELECT f.*
      FROM foods f
      LEFT JOIN (
        SELECT food_id, MAX(created_at) AS last_used, MAX(id) AS last_id
        FROM daily_logs
        GROUP BY food_id
      ) recent ON recent.food_id = f.id
      ORDER BY
        CASE WHEN recent.last_used IS NOT NULL THEN 0 ELSE 1 END ASC,
        recent.last_used DESC,
        recent.last_id DESC,
        f.name_en ASC
      LIMIT ?
      ''',
      variables: <Variable<Object>>[Variable.withInt(limit)],
      readsFrom: <ResultSetImplementation<dynamic, dynamic>>{
        foods,
        dailyLogs,
      },
    ).watch().map((List<QueryRow> rows) {
      return rows.map((QueryRow row) => foods.map(row.data)).toList();
    });
  }

  /// Reactively observes foods ordered by logging frequency in [DailyLogs]
  /// (most frequently logged first, with recency and name tie-breakers).
  Stream<List<Food>> watchFrequentFoods({int limit = 20}) {
    return customSelect(
      '''
      SELECT f.*
      FROM foods f
      LEFT JOIN (
        SELECT food_id, COUNT(*) AS use_count, MAX(created_at) AS last_used
        FROM daily_logs
        GROUP BY food_id
      ) freq ON freq.food_id = f.id
      ORDER BY
        CASE WHEN freq.use_count IS NOT NULL THEN 0 ELSE 1 END ASC,
        freq.use_count DESC,
        freq.last_used DESC,
        f.name_en ASC
      LIMIT ?
      ''',
      variables: <Variable<Object>>[Variable.withInt(limit)],
      readsFrom: <ResultSetImplementation<dynamic, dynamic>>{
        foods,
        dailyLogs,
      },
    ).watch().map((List<QueryRow> rows) {
      return rows.map((QueryRow row) => foods.map(row.data)).toList();
    });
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

  /// Finds a food by exact EAN/UPC [barcode] for instant offline lookup.
  Future<Food?> findFoodByBarcode(String barcode) {
    final String cleaned = barcode.trim();
    if (cleaned.isEmpty) {
      return Future<Food?>.value(null);
    }
    return (select(foods)
          ..where(($FoodsTable tbl) => tbl.barcode.equals(cleaned))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Inserts a food discovered via barcode lookup (e.g., Open Food Facts) along
  /// with optional household/serving units and returns the persisted [Food].
  Future<Food> insertBarcodeFood({
    required FoodsCompanion food,
    List<FoodUnitsCompanion> units = const <FoodUnitsCompanion>[],
  }) {
    return transaction(() async {
      final int foodId = await into(foods).insert(food);
      for (final FoodUnitsCompanion unit in units) {
        await into(foodUnits).insert(
          unit.copyWith(foodId: Value<int>(foodId)),
        );
      }
      return (select(foods)..where(($FoodsTable tbl) => tbl.id.equals(foodId)))
          .getSingle();
    });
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
