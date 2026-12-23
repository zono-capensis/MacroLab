import 'package:drift/drift.dart';

import 'package:macrolab/core/database/tables/foods.dart';

/// Logged meal entries keyed by local ISO-8601 date (`YYYY-MM-DD`).
///
/// Supports both catalog-backed food logs (`foodId != null`) and standalone
/// Quick Add macro entries (`foodId == null` with `quick*` fields populated).
class DailyLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local ISO-8601 date string (`YYYY-MM-DD`) to prevent timezone drift.
  TextColumn get logDate => text()();

  /// Expected values: `'breakfast'`, `'lunch'`, `'dinner'`, or `'snack'`.
  TextColumn get mealType => text()();

  /// References [Foods.id] with `ON DELETE CASCADE`; `null` for Quick Add entries.
  IntColumn get foodId => integer().nullable()();

  RealColumn get quantity => real()();

  TextColumn get unitLabelEn => text()();

  TextColumn get unitLabelEs => text()();

  RealColumn get totalGrams => real()();

  /// Optional localized titles for Quick Add entries (`foodId == null`).
  TextColumn get customTitleEn => text().nullable()();

  TextColumn get customTitleEs => text().nullable()();

  /// Direct nutritional fields for Quick Add entries (`foodId == null`).
  RealColumn get quickCalories => real().nullable()();

  RealColumn get quickProtein => real().nullable()();

  RealColumn get quickCarbs => real().nullable()();

  RealColumn get quickFats => real().nullable()();

  RealColumn get quickFiber => real().nullable()();

  RealColumn get quickSodiumMg => real().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const <String>[
        'FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE',
      ];
}
