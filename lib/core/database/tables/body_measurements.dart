import 'package:drift/drift.dart';

/// Stores anthropometric tape measurements and U.S. Navy body fat estimates.
class BodyMeasurements extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local ISO-8601 date string (`YYYY-MM-DD`).
  TextColumn get logDate => text()();

  RealColumn get waistCm => real().nullable()();

  RealColumn get neckCm => real().nullable()();

  RealColumn get hipCm => real().nullable()();

  RealColumn get estimatedBodyFatPct => real().nullable()();
}
