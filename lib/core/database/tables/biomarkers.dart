import 'package:drift/drift.dart';

/// Local offline table storing optional clinical lab biomarker measurements.
///
/// Dates are stored as local ISO-8601 strings (`YYYY-MM-DD`) to prevent
/// timezone drift across days.
class Biomarkers extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Canonical preset key (e.g. `'fasting_glucose'`, `'hba1c'`, `'ldl'`,
  /// `'hdl'`, `'total_cholesterol'`, `'triglycerides'`, `'vitamin_d'`,
  /// `'ferritin'`, or `'custom'`).
  TextColumn get type => text()();

  /// Human-readable display label (preset label or custom lab marker name).
  TextColumn get name => text()();

  RealColumn get value => real()();

  TextColumn get unit => text()();

  /// Optional lower bound of the reference range (inclusive).
  RealColumn get referenceMin => real().nullable()();

  /// Optional upper bound of the reference range (inclusive).
  RealColumn get referenceMax => real().nullable()();

  /// Local ISO-8601 date (`YYYY-MM-DD`) when the lab test was taken.
  TextColumn get measuredAt => text()();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
