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

  /// Expected values: `'lose'`, `'recomp'`, `'maintain'`, or `'gain'`.
  TextColumn get goal => text()();

  RealColumn get dailyCalories => real()();

  RealColumn get proteinGrams => real()();

  RealColumn get carbsGrams => real()();

  RealColumn get fatsGrams => real()();

  /// Daily hydration goal in milliliters (default: `(currentWeightKg * 35).round()`).
  IntColumn get dailyWaterGoalMl =>
      integer().withDefault(const Constant<int>(2500))();

  /// Daily sodium ceiling in milligrams (WHO/FDA guideline default: 2300 mg).
  RealColumn get dailySodiumLimitMg =>
      real().withDefault(const Constant<double>(2300.0))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
