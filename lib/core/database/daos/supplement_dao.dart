import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/supplement_logs.dart';
import 'package:macrolab/core/database/tables/supplements.dart';

part 'supplement_dao.g.dart';

/// Active supplement paired with its check-off state for a specific date.
class SupplementDailyStatus {
  const SupplementDailyStatus({
    required this.supplement,
    required this.taken,
    this.logId,
  });

  final Supplement supplement;
  final bool taken;
  final int? logId;
}

/// Data access object for managing daily [Supplements] and [SupplementLogs].
@DriftAccessor(tables: <Type>[Supplements, SupplementLogs])
class SupplementDao extends DatabaseAccessor<AppDatabase>
    with _$SupplementDaoMixin {
  SupplementDao(super.db);

  /// Reactively observes all active supplements and whether each was taken on
  /// [dateIso] (`YYYY-MM-DD`).
  Stream<List<SupplementDailyStatus>> watchActiveSupplementsForDate(
    String dateIso,
  ) {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(supplements).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(
        supplementLogs,
        supplementLogs.supplementId.equalsExp(supplements.id) &
            supplementLogs.logDate.equals(dateIso),
      ),
    ])
          ..where(supplements.isActive.equals(true))
          ..orderBy(<OrderingTerm>[
            OrderingTerm.asc(supplements.id),
          ]);

    return query.watch().map((List<TypedResult> rows) {
      return rows.map((TypedResult row) {
        final Supplement supplement = row.readTable(supplements);
        final SupplementLog? log = row.readTableOrNull(supplementLogs);
        return SupplementDailyStatus(
          supplement: supplement,
          taken: log != null,
          logId: log?.id,
        );
      }).toList();
    });
  }

  /// Inserts a new active supplement and returns its row ID.
  Future<int> addSupplement({
    required String name,
    required String doseLabel,
  }) {
    return into(supplements).insert(
      SupplementsCompanion.insert(
        name: name.trim(),
        doseLabel: doseLabel.trim(),
      ),
    );
  }

  /// Toggles whether [supplementId] is marked taken on [dateIso].
  /// Returns `true` if now taken, `false` if unchecked.
  Future<bool> toggleSupplementForDate({
    required int supplementId,
    required String dateIso,
  }) {
    return transaction(() async {
      final List<SupplementLog> existing = await (select(supplementLogs)
            ..where(
              ($SupplementLogsTable tbl) =>
                  tbl.supplementId.equals(supplementId) &
                  tbl.logDate.equals(dateIso),
            ))
          .get();

      if (existing.isNotEmpty) {
        await (delete(supplementLogs)
              ..where(
                ($SupplementLogsTable tbl) =>
                    tbl.supplementId.equals(supplementId) &
                    tbl.logDate.equals(dateIso),
              ))
            .go();
        return false;
      }

      await into(supplementLogs).insert(
        SupplementLogsCompanion.insert(
          supplementId: supplementId,
          logDate: dateIso,
        ),
      );
      return true;
    });
  }

  /// Permanently deletes a supplement (cascading its [SupplementLogs]).
  Future<int> deleteSupplement(int id) {
    return (delete(supplements)
          ..where(($SupplementsTable tbl) => tbl.id.equals(id)))
        .go();
  }
}
