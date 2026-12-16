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

  /// Comma-separated ISO weekdays (`1`=Mon..`7`=Sun) marked as training days.
  TextColumn get trainingDaysMask =>
      text().withDefault(const Constant<String>('1,3,5'))();

  /// Extra calorie allowance applied automatically on training days.
  RealColumn get trainingDayCalorieBonus =>
      real().withDefault(const Constant<double>(0.0))();

  /// Extra carbohydrate grams applied automatically on training days.
  RealColumn get trainingDayCarbBonusGrams =>
      real().withDefault(const Constant<double>(0.0))();

  /// Local ISO date (`YYYY-MM-DD`) when weekly adaptive coaching was last
  /// accepted or dismissed.
  TextColumn get lastCoachingCheckDate => text().nullable()();

  /// Cumulative adaptive calorie adjustment applied by weekly coaching.
  RealColumn get adaptiveCalorieAdjustment =>
      real().withDefault(const Constant<double>(0.0))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
