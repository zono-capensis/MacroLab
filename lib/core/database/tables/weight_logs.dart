import 'package:drift/drift.dart';

/// Body weight history entries keyed by local ISO-8601 date (`YYYY-MM-DD`).
class WeightLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local ISO-8601 date string (`YYYY-MM-DD`) to prevent timezone drift.
  TextColumn get logDate => text()();

  RealColumn get weightKg => real()();

  TextColumn get note => text().nullable()();
}
