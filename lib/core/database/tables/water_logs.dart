import 'package:drift/drift.dart';

/// Daily hydration entries keyed by local ISO-8601 date (`YYYY-MM-DD`).
class WaterLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local ISO-8601 date string (`YYYY-MM-DD`) to prevent timezone drift.
  TextColumn get logDate => text()();

  /// Logged water volume in milliliters.
  IntColumn get amountMl => integer()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
