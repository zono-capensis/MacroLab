import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/daily_logs.dart';
import 'package:macrolab/core/database/tables/foods.dart';

part 'daily_log_dao.g.dart';

/// Combined projection of a [DailyLog] entry and its referenced [Food].
class DailyLogWithFood {
  const DailyLogWithFood({
    required this.log,
    required this.food,
  });

  final DailyLog log;
  final Food food;

  double get calories => food.caloriesPer100g * (log.totalGrams / 100.0);
  double get protein => food.proteinPer100g * (log.totalGrams / 100.0);
  double get carbs => food.carbsPer100g * (log.totalGrams / 100.0);
  double get fats => food.fatsPer100g * (log.totalGrams / 100.0);
}

/// Data access object for querying and mutating daily food log entries.
@DriftAccessor(tables: <Type>[DailyLogs, Foods])
class DailyLogDao extends DatabaseAccessor<AppDatabase>
    with _$DailyLogDaoMixin {
  DailyLogDao(super.db);

  /// Reactively observes all food logs for an ISO date (`YYYY-MM-DD`) joined
  /// with their corresponding [Food] metadata.
  Stream<List<DailyLogWithFood>> watchLogsForDate(String date) {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(dailyLogs).join(<Join<HasResultSet, dynamic>>[
      innerJoin(foods, foods.id.equalsExp(dailyLogs.foodId)),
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
              food: row.readTable(foods),
            ),
          )
          .toList();
    });
  }

  /// Reactively observes all food logs within an inclusive ISO date range
  /// (`[startDateIso, endDateIso]`) joined with [Food] metadata.
  Stream<List<DailyLogWithFood>> watchLogsForDateRange(
    String startDateIso,
    String endDateIso,
  ) {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(dailyLogs).join(<Join<HasResultSet, dynamic>>[
      innerJoin(foods, foods.id.equalsExp(dailyLogs.foodId)),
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
              food: row.readTable(foods),
            ),
          )
          .toList();
    });
  }

  /// Inserts a new daily food log entry and returns its row ID.
  Future<int> addLog(DailyLogsCompanion entry) {
    return into(dailyLogs).insert(entry);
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
