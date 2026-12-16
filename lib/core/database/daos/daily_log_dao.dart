import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/daily_logs.dart';
import 'package:macrolab/core/database/tables/foods.dart';

part 'daily_log_dao.g.dart';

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

  double get fiber =>
      food != null ? food!.fiberPer100g * (log.totalGrams / 100.0) : 0.0;

  double get sodiumMg => food != null
      ? food!.sodiumMgPer100g * (log.totalGrams / 100.0)
      : (log.quickSodiumMg ?? 0.0);

  double get sugar =>
      food != null ? food!.sugarPer100g * (log.totalGrams / 100.0) : 0.0;

  double get saturatedFat =>
      food != null ? food!.saturatedFatPer100g * (log.totalGrams / 100.0) : 0.0;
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

  /// Inserts a standalone Quick Add macro log (`foodId = null`) without
  /// polluting the main [Foods] catalog. If [calories] is omitted, calculates
  /// `protein * 4 + carbs * 4 + fats * 9`.
  Future<int> addQuickMacroLog({
    required String logDate,
    required String mealType,
    required String titleEn,
    required String titleEs,
    double? calories,
    double proteinGrams = 0.0,
    double carbsGrams = 0.0,
    double fatsGrams = 0.0,
    double sodiumMg = 0.0,
  }) {
    final double resolvedCalories = calories ??
        (proteinGrams * 4.0) + (carbsGrams * 4.0) + (fatsGrams * 9.0);

    return into(dailyLogs).insert(
      DailyLogsCompanion.insert(
        logDate: logDate,
        mealType: mealType,
        foodId: const Value<int?>(null),
        quantity: 1.0,
        unitLabelEn: 'Quick Add',
        unitLabelEs: 'Entrada rápida',
        totalGrams: 0.0,
        customTitleEn: Value<String?>(titleEn.trim()),
        customTitleEs: Value<String?>(titleEs.trim()),
        quickCalories: Value<double?>(resolvedCalories),
        quickProtein: Value<double?>(proteinGrams),
        quickCarbs: Value<double?>(carbsGrams),
        quickFats: Value<double?>(fatsGrams),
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

  /// Deletes the log entry with the given [id].
  Future<int> deleteLog(int id) {
    return (delete(dailyLogs)
          ..where(($DailyLogsTable tbl) => tbl.id.equals(id)))
        .go();
  }
}
