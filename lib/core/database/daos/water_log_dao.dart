import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/water_logs.dart';

part 'water_log_dao.g.dart';

/// Data access object for daily hydration tracking entries.
@DriftAccessor(tables: <Type>[WaterLogs])
class WaterLogDao extends DatabaseAccessor<AppDatabase>
    with _$WaterLogDaoMixin {
  WaterLogDao(super.db);

  /// Reactively observes all water entries logged for an ISO date (`YYYY-MM-DD`).
  Stream<List<WaterLog>> watchWaterForDate(String date) {
    return (select(waterLogs)
          ..where(($WaterLogsTable tbl) => tbl.logDate.equals(date))
          ..orderBy(<OrderingTerm Function($WaterLogsTable)>[
            ($WaterLogsTable tbl) => OrderingTerm.asc(tbl.createdAt),
            ($WaterLogsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .watch();
  }

  /// Inserts a new water entry for [date] in milliliters and returns its ID.
  Future<int> addWater({
    required String date,
    required int amountMl,
  }) {
    return into(waterLogs).insert(
      WaterLogsCompanion.insert(
        logDate: date,
        amountMl: amountMl,
      ),
    );
  }

  /// Deletes the water entry with the given [id].
  Future<int> deleteWaterLog(int id) {
    return (delete(waterLogs)
          ..where(($WaterLogsTable tbl) => tbl.id.equals(id)))
        .go();
  }
}
