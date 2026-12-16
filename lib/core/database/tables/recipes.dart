import 'package:drift/drift.dart';

/// Saved user-created composite meals / recipes with serving yield.
class Recipes extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nameEn => text()();

  TextColumn get nameEs => text()();

  RealColumn get servings =>
      real().withDefault(const Constant<double>(1.0))();

  /// Optional total final cooked weight of the entire batch in grams for
  /// Meal Prep logging by served grams (`servedGrams / totalCookedWeightGrams`).
  RealColumn get totalCookedWeightGrams => real().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
