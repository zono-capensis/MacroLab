import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/workout_logs.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';

part 'workout_log_dao.g.dart';

/// Outcome of importing a single [FormLabWorkoutSummary] into Drift.
enum WorkoutImportStatus {
  imported,
  duplicate,
}

/// Data Access Object for reading, deduplicating, and storing FormLab workout
/// summaries in local SQLite.
@DriftAccessor(tables: <Type>[WorkoutLogs])
class WorkoutLogDao extends DatabaseAccessor<AppDatabase>
    with _$WorkoutLogDaoMixin {
  WorkoutLogDao(super.attachedDatabase);

  static FormLabWorkoutSummary toSummary(WorkoutLog row) {
    return FormLabWorkoutSummary(
      id: row.id,
      fecha: row.logDate,
      tipoEntreno: row.workoutType,
      duracionMinutos: row.durationMinutes,
      volumenKg: row.volumeKg,
      caloriasEstimadas: row.estimatedCalories,
      readinessScore: row.readinessScore,
      source: row.source,
    );
  }

  /// Reactively observes all workouts logged on [dateIso] (`YYYY-MM-DD`).
  Stream<List<FormLabWorkoutSummary>> watchWorkoutsForDate(String dateIso) {
    return (select(workoutLogs)
          ..where(($WorkoutLogsTable tbl) => tbl.logDate.equals(dateIso))
          ..orderBy(<OrderingTerm Function($WorkoutLogsTable)>[
            ($WorkoutLogsTable tbl) => OrderingTerm.asc(tbl.importedAt),
          ]))
        .watch()
        .map((List<WorkoutLog> rows) => rows.map(toSummary).toList());
  }

  /// Fetches all workouts logged on [dateIso] (`YYYY-MM-DD`).
  Future<List<FormLabWorkoutSummary>> getWorkoutsForDate(String dateIso) async {
    final List<WorkoutLog> rows = await (select(workoutLogs)
          ..where(($WorkoutLogsTable tbl) => tbl.logDate.equals(dateIso))
          ..orderBy(<OrderingTerm Function($WorkoutLogsTable)>[
            ($WorkoutLogsTable tbl) => OrderingTerm.asc(tbl.importedAt),
          ]))
        .get();
    return rows.map(toSummary).toList();
  }

  /// Reactively observes all workouts in an inclusive ISO date range.
  Stream<List<FormLabWorkoutSummary>> watchWorkoutsForDateRange(
    String startDateIso,
    String endDateIso,
  ) {
    return (select(workoutLogs)
          ..where(
            ($WorkoutLogsTable tbl) =>
                tbl.logDate.isBiggerOrEqualValue(startDateIso) &
                tbl.logDate.isSmallerOrEqualValue(endDateIso),
          )
          ..orderBy(<OrderingTerm Function($WorkoutLogsTable)>[
            ($WorkoutLogsTable tbl) => OrderingTerm.asc(tbl.logDate),
          ]))
        .watch()
        .map((List<WorkoutLog> rows) => rows.map(toSummary).toList());
  }

  /// Inserts [summary] if no workout with the same deterministic `fingerprint`
  /// already exists; returns [WorkoutImportStatus.duplicate] otherwise.
  Future<({WorkoutImportStatus status, int? id})> importWorkout(
    FormLabWorkoutSummary summary,
  ) async {
    final WorkoutLog? existing = await (select(workoutLogs)
          ..where(
            ($WorkoutLogsTable tbl) =>
                tbl.fingerprint.equals(summary.fingerprint),
          ))
        .getSingleOrNull();

    if (existing != null) {
      return (status: WorkoutImportStatus.duplicate, id: existing.id);
    }

    final int insertedId = await into(workoutLogs).insert(
      WorkoutLogsCompanion.insert(
        logDate: summary.fecha,
        workoutType: summary.tipoEntreno,
        durationMinutes: summary.duracionMinutos,
        volumeKg: Value<double?>(summary.volumenKg),
        estimatedCalories: summary.caloriasEstimadas,
        readinessScore: Value<int?>(summary.readinessScore),
        fingerprint: summary.fingerprint,
        source: Value<String>(summary.source),
      ),
    );
    return (status: WorkoutImportStatus.imported, id: insertedId);
  }

  /// Deletes an imported workout log by [id].
  Future<int> deleteWorkout(int id) {
    return (delete(workoutLogs)
          ..where(($WorkoutLogsTable tbl) => tbl.id.equals(id)))
        .go();
  }
}
