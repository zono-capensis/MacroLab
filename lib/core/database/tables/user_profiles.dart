import 'package:drift/drift.dart';

/// Stores the active user's biometrics, goals, and calculated daily targets.
class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get age => integer()();

  /// Expected values: `'male'` or `'female'`.
  TextColumn get sex => text()();

  RealColumn get heightCm => real()();

  RealColumn get currentWeightKg => real()();

  RealColumn get targetWeightKg => real()();

  TextColumn get activityLevel => text()();

  /// Expected values: `'lose'`, `'maintain'`, or `'gain'`.
  TextColumn get goal => text()();

  RealColumn get dailyCalories => real()();

  RealColumn get proteinGrams => real()();

  RealColumn get carbsGrams => real()();

  RealColumn get fatsGrams => real()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
