import 'package:drift/drift.dart';

import 'package:macrolab/core/database/tables/foods.dart';

/// Logged meal entries keyed by local ISO-8601 date (`YYYY-MM-DD`).
class DailyLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local ISO-8601 date string (`YYYY-MM-DD`) to prevent timezone drift.
  TextColumn get logDate => text()();

  /// Expected values: `'breakfast'`, `'lunch'`, `'dinner'`, or `'snack'`.
  TextColumn get mealType => text()();

  /// References [Foods.id] with `ON DELETE CASCADE`.
  IntColumn get foodId => integer()();

  RealColumn get quantity => real()();

  TextColumn get unitLabelEn => text()();

  TextColumn get unitLabelEs => text()();

  RealColumn get totalGrams => real()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const <String>[
        'FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE',
      ];
}
