import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/daily_logs.dart';
import 'package:macrolab/core/database/tables/foods.dart';

part 'daily_log_dao.g.dart';

/// Selectable nutrient for the SQL-backed Top Contributors analytics view.
enum ContributorNutrient {
  protein,
  carbs,
  fats,
  sodium,
  fiber,
  sugar;

  bool get isMilligrams => this == ContributorNutrient.sodium;
}

/// Single food row ranked by its aggregate contribution to a nutrient over a
/// date window.
class NutrientContributorItem {
  const NutrientContributorItem({
    required this.nameEn,
    required this.nameEs,
    required this.amount,
    required this.sharePercent,
    required this.logCount,
  });

  final String nameEn;
  final String nameEs;
  final double amount;
  final double sharePercent;
  final int logCount;

  String localizedName(String languageCode) {
    if (languageCode == 'es') {
      return nameEs.trim().isNotEmpty ? nameEs : nameEn;
    }
    return nameEn.trim().isNotEmpty ? nameEn : nameEs;
  }
}

/// Top-N contributors report computed directly via SQL aggregation in Drift.
class TopNutrientContributorsReport {
  const TopNutrientContributorsReport({
    required this.nutrient,
    required this.windowDays,
    required this.totalAmount,
    required this.items,
  });

  final ContributorNutrient nutrient;
  final int windowDays;
  final double totalAmount;
  final List<NutrientContributorItem> items;

  bool get hasData => totalAmount > 0 && items.isNotEmpty;
}

/// Combined projection of a [DailyLog] entry and its optional [Food].
///
/// When `log.foodId != null`, nutritional values are scaled from `food` by
/// `log.totalGrams / 100.0`. When `log.foodId == null` (Quick Add), nutritional
/// values come directly from `log.quick*` columns.
class DailyLogWithFood {
  const DailyLogWithFood({
    required this.log,
    this.food,
  });

  final DailyLog log;
  final Food? food;

  bool get isQuickAdd => log.foodId == null || food == null;

  double get calories => food != null
      ? food!.caloriesPer100g * (log.totalGrams / 100.0)
      : (log.quickCalories ?? 0.0);

  double get protein => food != null
      ? food!.proteinPer100g * (log.totalGrams / 100.0)
      : (log.quickProtein ?? 0.0);

  double get carbs => food != null
      ? food!.carbsPer100g * (log.totalGrams / 100.0)
      : (log.quickCarbs ?? 0.0);

  double get fats => food != null
      ? food!.fatsPer100g * (log.totalGrams / 100.0)
      : (log.quickFats ?? 0.0);

  double get fiber => food != null
      ? (food!.fiberPer100g ?? 0.0) * (log.totalGrams / 100.0)
      : (log.quickFiber ?? 0.0);

  double get sodiumMg => food != null
      ? (food!.sodiumMgPer100g ?? 0.0) * (log.totalGrams / 100.0)
      : (log.quickSodiumMg ?? 0.0);

  double get sugar => food != null
      ? (food!.sugarPer100g ?? 0.0) * (log.totalGrams / 100.0)
      : 0.0;

  double get saturatedFat => food != null
      ? (food!.saturatedFatPer100g ?? 0.0) * (log.totalGrams / 100.0)
      : 0.0;
}

/// Data access object for querying, mutating, quick-adding, and copying daily
/// food log entries.
@DriftAccessor(tables: <Type>[DailyLogs, Foods])
class DailyLogDao extends DatabaseAccessor<AppDatabase>
    with _$DailyLogDaoMixin {
  DailyLogDao(super.db);

  /// Reactively observes all food & Quick Add logs for an ISO date (`YYYY-MM-DD`).
  Stream<List<DailyLogWithFood>> watchLogsForDate(String date) {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(dailyLogs).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(foods, foods.id.equalsExp(dailyLogs.foodId)),
    ])
          ..where(dailyLogs.logDate.equals(date))
          ..orderBy(<OrderingTerm>[
            OrderingTerm.asc(dailyLogs.createdAt),
            OrderingTerm.asc(dailyLogs.id),
          ]);

    return query.watch().map((List<TypedResult> rows) {
      return rows
          .map(
            (TypedResult row) => DailyLogWithFood(
              log: row.readTable(dailyLogs),
              food: row.readTableOrNull(foods),
            ),
          )
          .toList();
    });
  }

  /// Reactively observes all food & Quick Add logs within an inclusive ISO date
  /// range (`[startDateIso, endDateIso]`).
  Stream<List<DailyLogWithFood>> watchLogsForDateRange(
    String startDateIso,
    String endDateIso,
  ) {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(dailyLogs).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(foods, foods.id.equalsExp(dailyLogs.foodId)),
    ])
          ..where(
            dailyLogs.logDate.isBiggerOrEqualValue(startDateIso) &
                dailyLogs.logDate.isSmallerOrEqualValue(endDateIso),
          )
          ..orderBy(<OrderingTerm>[
            OrderingTerm.asc(dailyLogs.logDate),
            OrderingTerm.asc(dailyLogs.id),
          ]);

    return query.watch().map((List<TypedResult> rows) {
      return rows
          .map(
            (TypedResult row) => DailyLogWithFood(
              log: row.readTable(dailyLogs),
              food: row.readTableOrNull(foods),
            ),
          )
          .toList();
    });
  }

  /// Inserts a new daily food log entry and returns its row ID.
  Future<int> addLog(DailyLogsCompanion entry) {
    return into(dailyLogs).insert(entry);
  }

  /// Returns the most recently logged [DailyLog] entry for [foodId], if any.
  Future<DailyLog?> getLatestLogForFood(int foodId) {
    return (select(dailyLogs)
          ..where(($DailyLogsTable tbl) => tbl.foodId.equals(foodId))
          ..orderBy(<OrderingTerm Function($DailyLogsTable)>[
            ($DailyLogsTable tbl) => OrderingTerm.desc(tbl.createdAt),
            ($DailyLogsTable tbl) => OrderingTerm.desc(tbl.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Inserts a standalone Quick Add or AI-detected macro log (`foodId = null`)
  /// without polluting the main [Foods] catalog. If [calories] is omitted,
  /// calculates `protein * 4 + carbs * 4 + fats * 9`.
  Future<int> addQuickMacroLog({
    required String logDate,
    required String mealType,
    required String titleEn,
    required String titleEs,
    double? calories,
    double proteinGrams = 0.0,
    double carbsGrams = 0.0,
    double fatsGrams = 0.0,
    double fiberGrams = 0.0,
    double sodiumMg = 0.0,
    double totalGrams = 0.0,
    String unitLabelEn = 'Quick Add',
    String unitLabelEs = 'Entrada rápida',
  }) {
    final double resolvedCalories = calories ??
        (proteinGrams * 4.0) + (carbsGrams * 4.0) + (fatsGrams * 9.0);

    return into(dailyLogs).insert(
      DailyLogsCompanion.insert(
        logDate: logDate,
        mealType: mealType,
        foodId: const Value<int?>(null),
        quantity: 1.0,
        unitLabelEn: unitLabelEn,
        unitLabelEs: unitLabelEs,
        totalGrams: totalGrams,
        customTitleEn: Value<String?>(titleEn.trim()),
        customTitleEs: Value<String?>(titleEs.trim()),
        quickCalories: Value<double?>(resolvedCalories),
        quickProtein: Value<double?>(proteinGrams),
        quickCarbs: Value<double?>(carbsGrams),
        quickFats: Value<double?>(fatsGrams),
        quickFiber: Value<double?>(fiberGrams > 0 ? fiberGrams : null),
        quickSodiumMg: Value<double?>(sodiumMg),
      ),
    );
  }

  /// Copies all entries of [mealType] from [sourceDateIso] to [targetDateIso]
  /// inside a single transaction and returns the number of copied logs.
  Future<int> copyMealFromDate(
    String sourceDateIso,
    String targetDateIso,
    String mealType,
  ) {
    return transaction(() async {
      final List<DailyLog> sourceLogs = await (select(dailyLogs)
            ..where(
              ($DailyLogsTable tbl) =>
                  tbl.logDate.equals(sourceDateIso) &
                  tbl.mealType.equals(mealType),
            )
            ..orderBy(<OrderingTerm Function($DailyLogsTable)>[
              ($DailyLogsTable tbl) => OrderingTerm.asc(tbl.id),
            ]))
          .get();

      for (final DailyLog entry in sourceLogs) {
        await into(dailyLogs).insert(_cloneLogToDate(entry, targetDateIso));
      }
      return sourceLogs.length;
    });
  }

  /// Copies all meals from [sourceDateIso] to [targetDateIso] inside a single
  /// transaction and returns the number of copied logs.
  Future<int> copyFullDayFromDate(
    String sourceDateIso,
    String targetDateIso,
  ) {
    return transaction(() async {
      final List<DailyLog> sourceLogs = await (select(dailyLogs)
            ..where(($DailyLogsTable tbl) => tbl.logDate.equals(sourceDateIso))
            ..orderBy(<OrderingTerm Function($DailyLogsTable)>[
              ($DailyLogsTable tbl) => OrderingTerm.asc(tbl.id),
            ]))
          .get();

      for (final DailyLog entry in sourceLogs) {
        await into(dailyLogs).insert(_cloneLogToDate(entry, targetDateIso));
      }
      return sourceLogs.length;
    });
  }

  DailyLogsCompanion _cloneLogToDate(DailyLog source, String targetDateIso) {
    return DailyLogsCompanion.insert(
      logDate: targetDateIso,
      mealType: source.mealType,
      foodId: Value<int?>(source.foodId),
      quantity: source.quantity,
      unitLabelEn: source.unitLabelEn,
      unitLabelEs: source.unitLabelEs,
      totalGrams: source.totalGrams,
      customTitleEn: Value<String?>(source.customTitleEn),
      customTitleEs: Value<String?>(source.customTitleEs),
      quickCalories: Value<double?>(source.quickCalories),
      quickProtein: Value<double?>(source.quickProtein),
      quickCarbs: Value<double?>(source.quickCarbs),
      quickFats: Value<double?>(source.quickFats),
      quickFiber: Value<double?>(source.quickFiber),
      quickSodiumMg: Value<double?>(source.quickSodiumMg),
    );
  }

  /// Updates the logged quantity, total grams, and optional unit/meal fields
  /// for the log identified by [id]. Returns `true` if a row was updated.
  Future<bool> updateLog({
    required int id,
    required double quantity,
    required double totalGrams,
    String? unitLabelEn,
    String? unitLabelEs,
    String? mealType,
  }) async {
    final int updatedRows = await (update(dailyLogs)
          ..where(($DailyLogsTable tbl) => tbl.id.equals(id)))
        .write(
      DailyLogsCompanion(
        quantity: Value<double>(quantity),
        totalGrams: Value<double>(totalGrams),
        unitLabelEn: unitLabelEn != null
            ? Value<String>(unitLabelEn)
            : const Value<String>.absent(),
        unitLabelEs: unitLabelEs != null
            ? Value<String>(unitLabelEs)
            : const Value<String>.absent(),
        mealType: mealType != null
            ? Value<String>(mealType)
            : const Value<String>.absent(),
      ),
    );
    return updatedRows > 0;
  }

  /// Updates portion size (`quantity` and/or `totalGrams`) for a standalone
  /// Quick Add or AI-estimated entry (`foodId == null`), proportionally
  /// rescaling calories, protein, carbs, fats, fiber, sodium, and refreshing
  /// any gram-prefixed unit label (e.g. `150 g (AI Photo)` → `220 g (AI Photo)`).
  Future<bool> updateQuickLogPortion({
    required int id,
    required double newQuantity,
    required double newTotalGrams,
  }) async {
    final DailyLog? existing = await (select(dailyLogs)
          ..where(($DailyLogsTable tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      return false;
    }

    final double factor;
    if (existing.totalGrams > 0 && newTotalGrams > 0) {
      factor = newTotalGrams / existing.totalGrams;
    } else if (existing.quantity > 0 && newQuantity > 0) {
      factor = newQuantity / existing.quantity;
    } else {
      factor = 1.0;
    }

    double? scaleOptional(double? value) =>
        value == null ? null : ((value * factor) * 10.0).round() / 10.0;

    String rewriteGramPrefix(String label) {
      if (newTotalGrams <= 0) {
        return label;
      }
      final RegExp gramPrefix = RegExp(r'^\d+(?:\.\d+)?\s*g\b');
      if (gramPrefix.hasMatch(label)) {
        return label.replaceFirst(gramPrefix, '${newTotalGrams.round()} g');
      }
      return label;
    }

    final int updatedRows = await (update(dailyLogs)
          ..where(($DailyLogsTable tbl) => tbl.id.equals(id)))
        .write(
      DailyLogsCompanion(
        quantity: Value<double>(newQuantity),
        totalGrams: Value<double>(newTotalGrams),
        unitLabelEn: Value<String>(rewriteGramPrefix(existing.unitLabelEn)),
        unitLabelEs: Value<String>(rewriteGramPrefix(existing.unitLabelEs)),
        quickCalories: Value<double?>(scaleOptional(existing.quickCalories)),
        quickProtein: Value<double?>(scaleOptional(existing.quickProtein)),
        quickCarbs: Value<double?>(scaleOptional(existing.quickCarbs)),
        quickFats: Value<double?>(scaleOptional(existing.quickFats)),
        quickFiber: Value<double?>(scaleOptional(existing.quickFiber)),
        quickSodiumMg: Value<double?>(scaleOptional(existing.quickSodiumMg)),
      ),
    );
    return updatedRows > 0;
  }

  /// Deletes the log entry with the given [id].
  Future<int> deleteLog(int id) {
    return (delete(dailyLogs)
          ..where(($DailyLogsTable tbl) => tbl.id.equals(id)))
        .go();
  }

  String _nutrientSqlExpression(ContributorNutrient nutrient) {
    return switch (nutrient) {
      ContributorNutrient.protein =>
        'CASE WHEN f.id IS NOT NULL THEN f.protein_per100g * (dl.total_grams / 100.0) '
            'ELSE COALESCE(dl.quick_protein, 0.0) END',
      ContributorNutrient.carbs =>
        'CASE WHEN f.id IS NOT NULL THEN f.carbs_per100g * (dl.total_grams / 100.0) '
            'ELSE COALESCE(dl.quick_carbs, 0.0) END',
      ContributorNutrient.fats =>
        'CASE WHEN f.id IS NOT NULL THEN f.fats_per100g * (dl.total_grams / 100.0) '
            'ELSE COALESCE(dl.quick_fats, 0.0) END',
      ContributorNutrient.sodium =>
        'CASE WHEN f.id IS NOT NULL THEN COALESCE(f.sodium_mg_per100g, 0.0) * (dl.total_grams / 100.0) '
            'ELSE COALESCE(dl.quick_sodium_mg, 0.0) END',
      ContributorNutrient.fiber =>
        'CASE WHEN f.id IS NOT NULL THEN COALESCE(f.fiber_per100g, 0.0) * (dl.total_grams / 100.0) '
            'ELSE COALESCE(dl.quick_fiber, 0.0) END',
      ContributorNutrient.sugar =>
        'CASE WHEN f.id IS NOT NULL THEN COALESCE(f.sugar_per100g, 0.0) * (dl.total_grams / 100.0) '
            'ELSE 0.0 END',
    };
  }

  Selectable<QueryRow> _topContributorsQuery({
    required ContributorNutrient nutrient,
    required String startDateIso,
    required String endDateIso,
  }) {
    final String expr = _nutrientSqlExpression(nutrient);
    return customSelect(
      '''
      SELECT
        CASE
          WHEN f.id IS NOT NULL THEN 'food:' || CAST(f.id AS TEXT)
          ELSE 'quick:' || LOWER(COALESCE(NULLIF(TRIM(dl.custom_title_en), ''), dl.unit_label_en))
        END AS group_key,
        CASE
          WHEN f.id IS NOT NULL THEN f.name_en
          ELSE COALESCE(NULLIF(TRIM(dl.custom_title_en), ''), dl.unit_label_en)
        END AS name_en,
        CASE
          WHEN f.id IS NOT NULL THEN f.name_es
          ELSE COALESCE(NULLIF(TRIM(dl.custom_title_es), ''), dl.unit_label_es)
        END AS name_es,
        SUM($expr) AS total_amount,
        COUNT(dl.id) AS log_count
      FROM daily_logs dl
      LEFT OUTER JOIN foods f ON f.id = dl.food_id
      WHERE dl.log_date >= ? AND dl.log_date <= ?
      GROUP BY group_key
      HAVING total_amount > 0
      ORDER BY total_amount DESC, log_count DESC, name_en ASC
      ''',
      variables: <Variable<Object>>[
        Variable.withString(startDateIso),
        Variable.withString(endDateIso),
      ],
      readsFrom: <TableInfo<Table, Object?>>{dailyLogs, foods},
    );
  }

  TopNutrientContributorsReport _mapTopContributorsRows({
    required List<QueryRow> rows,
    required ContributorNutrient nutrient,
    required int windowDays,
    required int limit,
  }) {
    double grandTotal = 0.0;
    for (final QueryRow row in rows) {
      grandTotal += row.read<double>('total_amount');
    }

    final List<NutrientContributorItem> topItems = <NutrientContributorItem>[];
    for (final QueryRow row in rows.take(limit)) {
      final double amount = row.read<double>('total_amount');
      final double share =
          grandTotal > 0 ? ((amount / grandTotal) * 100.0).clamp(0.0, 100.0) : 0.0;
      topItems.add(
        NutrientContributorItem(
          nameEn: row.read<String>('name_en'),
          nameEs: row.read<String>('name_es'),
          amount: amount,
          sharePercent: share,
          logCount: row.read<int>('log_count'),
        ),
      );
    }

    return TopNutrientContributorsReport(
      nutrient: nutrient,
      windowDays: windowDays,
      totalAmount: grandTotal,
      items: List<NutrientContributorItem>.unmodifiable(topItems),
    );
  }

  /// Queries the top [limit] foods contributing to [nutrient] across the
  /// inclusive date window `[startDateIso, endDateIso]` via SQL aggregation.
  Future<TopNutrientContributorsReport> getTopNutrientContributors({
    required ContributorNutrient nutrient,
    required String startDateIso,
    required String endDateIso,
    int windowDays = 7,
    int limit = 5,
  }) async {
    final List<QueryRow> rows = await _topContributorsQuery(
      nutrient: nutrient,
      startDateIso: startDateIso,
      endDateIso: endDateIso,
    ).get();
    return _mapTopContributorsRows(
      rows: rows,
      nutrient: nutrient,
      windowDays: windowDays,
      limit: limit,
    );
  }

  /// Reactively observes the top [limit] foods contributing to [nutrient]
  /// across `[startDateIso, endDateIso]` using SQL aggregation in SQLite.
  Stream<TopNutrientContributorsReport> watchTopNutrientContributors({
    required ContributorNutrient nutrient,
    required String startDateIso,
    required String endDateIso,
    int windowDays = 7,
    int limit = 5,
  }) {
    return _topContributorsQuery(
      nutrient: nutrient,
      startDateIso: startDateIso,
      endDateIso: endDateIso,
    ).watch().map(
          (List<QueryRow> rows) => _mapTopContributorsRows(
            rows: rows,
            nutrient: nutrient,
            windowDays: windowDays,
            limit: limit,
          ),
        );
  }
}
