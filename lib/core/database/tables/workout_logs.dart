import 'package:drift/drift.dart';

/// Stores daily workout summaries imported from FormLab (or compatible sources),
/// keyed by local ISO-8601 `logDate` (`YYYY-MM-DD`) with a unique `fingerprint`
/// to prevent duplicate imports of the same session.
class WorkoutLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local ISO-8601 date string (`YYYY-MM-DD`).
  TextColumn get logDate => text()();

  /// Training modality (e.g. `fuerza`, `cardio`, `hipertrofia`).
  TextColumn get workoutType => text()();

  /// Session duration in minutes.
  IntColumn get durationMinutes => integer()();

  /// Optional total lifted volume in kilograms.
  RealColumn get volumeKg => real().nullable()();

  /// Estimated energy expenditure in kilocalories.
  RealColumn get estimatedCalories => real()();

  /// Optional readiness score (`0–100`).
  IntColumn get readinessScore => integer().nullable()();

  /// Deterministic deduplication fingerprint preventing duplicate imports.
  TextColumn get fingerprint => text().unique()();

  /// Origin source identifier (`formlab`, `health_connect`, etc.).
  TextColumn get source => text().withDefault(const Constant<String>('formlab'))();

  /// Timestamp when the summary was imported locally.
  DateTimeColumn get importedAt => dateTime().withDefault(currentDateAndTime)();
}
