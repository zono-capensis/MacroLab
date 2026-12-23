import 'package:drift/drift.dart';

/// Stores optional per-meal calorie and minimum protein goals keyed by
/// [mealType] (`breakfast`, `lunch`, `dinner`, `snack`).
class MealGoals extends Table {
  /// Meal slot identifier (`breakfast`, `lunch`, `dinner`, `snack`).
  TextColumn get mealType => text()();

  /// Optional calorie ceiling/target for this meal in kcal.
  RealColumn get targetCalories => real().nullable()();

  /// Optional minimum protein target for this meal in grams.
  RealColumn get minProteinGrams => real().nullable()();

  /// Last update timestamp.
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{mealType};
}
