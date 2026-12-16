import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/weight_logs.dart';

part 'weight_log_dao.g.dart';

/// Data access object for body weight tracking entries.
@DriftAccessor(tables: <Type>[WeightLogs])
class WeightLogDao extends DatabaseAccessor<AppDatabase>
    with _$WeightLogDaoMixin {
  WeightLogDao(super.db);

  /// Reactively observes the weight log history ordered chronologically by
  /// `logDate` (`YYYY-MM-DD`).
  Stream<List<WeightLog>> watchWeightHistory() {
    return (select(weightLogs)
          ..orderBy(<OrderingTerm Function($WeightLogsTable)>[
            ($WeightLogsTable tbl) => OrderingTerm.asc(tbl.logDate),
            ($WeightLogsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .watch();
  }

  /// Inserts a new weight entry and returns its row ID.
  Future<int> addWeightLog(WeightLogsCompanion entry) {
    return into(weightLogs).insert(entry);
  }

  /// Deletes the weight entry with the given [id].
  Future<int> deleteWeightLog(int id) {
    return (delete(weightLogs)
          ..where(($WeightLogsTable tbl) => tbl.id.equals(id)))
        .go();
  }
}
