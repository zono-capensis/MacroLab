import 'dart:math' as math;

/// Biological sex used in the Mifflin-St Jeor BMR equation and safe calorie floors.
enum Sex {
  male('male'),
  female('female');

  const Sex(this.storageValue);

  final String storageValue;

  static Sex fromStorage(String value) {
    return Sex.values.firstWhere(
      (Sex sex) => sex.storageValue == value,
      orElse: () => Sex.male,
    );
  }
}

/// Physical activity multipliers applied to BMR to estimate TDEE.
enum ActivityLevel {
  sedentary(multiplier: 1.2, storageValue: 'sedentary'),
  light(multiplier: 1.375, storageValue: 'light'),
  moderate(multiplier: 1.55, storageValue: 'moderate'),
  active(multiplier: 1.725, storageValue: 'active'),
  veryActive(multiplier: 1.9, storageValue: 'veryActive');

  const ActivityLevel({
    required this.multiplier,
    required this.storageValue,
  });

  final double multiplier;
  final String storageValue;

  static ActivityLevel fromStorage(String value) {
    return ActivityLevel.values.firstWhere(
      (ActivityLevel level) => level.storageValue == value,
      orElse: () => ActivityLevel.moderate,
    );
  }
}

/// High-level nutrition objective determining daily calorie offset and protein ratio.
enum FitnessGoal {
  lose('lose'),
  recomp('recomp'),
  maintain('maintain'),
  gain('gain');

  const FitnessGoal(this.storageValue);

  final String storageValue;

  static FitnessGoal fromStorage(String value) {
    return FitnessGoal.values.firstWhere(
      (FitnessGoal goal) => goal.storageValue == value,
      orElse: () => FitnessGoal.maintain,
    );
  }
}

/// Immutable daily nutritional targets calculated from user biometrics.
class MacroTargets {
  const MacroTargets({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.bmr,
    required this.tdee,
    required this.waterGoalMl,
  });

  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double bmr;
  final double tdee;
  final int waterGoalMl;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is MacroTargets &&
        other.calories == calories &&
        other.proteinGrams == proteinGrams &&
        other.carbsGrams == carbsGrams &&
        other.fatsGrams == fatsGrams &&
        other.bmr == bmr &&
        other.tdee == tdee &&
        other.waterGoalMl == waterGoalMl;
  }

  @override
  int get hashCode => Object.hash(
        calories,
        proteinGrams,
        carbsGrams,
        fatsGrams,
        bmr,
        tdee,
        waterGoalMl,
      );

  @override
  String toString() {
    return 'MacroTargets(calories: $calories, proteinGrams: $proteinGrams, '
        'carbsGrams: $carbsGrams, fatsGrams: $fatsGrams, bmr: $bmr, '
        'tdee: $tdee, waterGoalMl: $waterGoalMl)';
  }
}

/// Pure Dart nutrition calculation engine using Mifflin-St Jeor BMR and
/// goal-oriented macronutrient splits.
abstract final class NutritionCalculator {
  static const double _loseDeficitKcal = 500.0;
  static const double _recompMultiplier = 0.88;
  static const double _gainSurplusKcal = 300.0;
  static const double _femaleMinCalories = 1200.0;
  static const double _maleMinCalories = 1500.0;
  static const double _fatCalorieShare = 0.25;
  static const double _kcalPerProteinGram = 4.0;
  static const double _kcalPerCarbGram = 4.0;
  static const double _kcalPerFatGram = 9.0;
  static const double _minCarbsGrams = 50.0;
  static const double _waterMlPerKg = 35.0;

  /// Calculates Basal Metabolic Rate (BMR) via the Mifflin-St Jeor equation.
  static double calculateBmr({
    required Sex sex,
    required int age,
    required double heightCm,
    required double weightKg,
  }) {
    final double base = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * age);
    return switch (sex) {
      Sex.male => base + 5.0,
      Sex.female => base - 161.0,
    };
  }

  /// Calculates Total Daily Energy Expenditure (TDEE) from BMR and activity level.
  static double calculateTdee({
    required double bmr,
    required ActivityLevel activityLevel,
  }) {
    return bmr * activityLevel.multiplier;
  }

  /// Calculates recommended daily hydration goal in milliliters (`35 ml/kg`).
  static int calculateWaterGoalMl(double weightKg) {
    return (weightKg * _waterMlPerKg).round();
  }

  /// Calculates BMR, TDEE, daily target calories, macronutrients, and hydration.
  static MacroTargets calculateTargets({
    required Sex sex,
    required int age,
    required double heightCm,
    required double weightKg,
    required ActivityLevel activityLevel,
    required FitnessGoal goal,
  }) {
    final double bmr = calculateBmr(
      sex: sex,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
    );
    final double tdee = calculateTdee(
      bmr: bmr,
      activityLevel: activityLevel,
    );

    final double minCalories = switch (sex) {
      Sex.female => _femaleMinCalories,
      Sex.male => _maleMinCalories,
    };

    final double calories = switch (goal) {
      FitnessGoal.lose => math.max(tdee - _loseDeficitKcal, minCalories),
      FitnessGoal.recomp => math.max(tdee * _recompMultiplier, minCalories),
      FitnessGoal.maintain => tdee,
      FitnessGoal.gain => tdee + _gainSurplusKcal,
    };

    final double proteinPerKg = switch (goal) {
      FitnessGoal.lose => 2.0,
      FitnessGoal.recomp => 2.2,
      FitnessGoal.maintain => 1.8,
      FitnessGoal.gain => 1.8,
    };

    final double proteinGrams = weightKg * proteinPerKg;
    final double proteinCalories = proteinGrams * _kcalPerProteinGram;

    final double fatCalories = calories * _fatCalorieShare;
    final double fatsGrams = fatCalories / _kcalPerFatGram;

    final double remainingCalories = calories - proteinCalories - fatCalories;
    final double carbsGrams = math.max(
      remainingCalories / _kcalPerCarbGram,
      _minCarbsGrams,
    );

    return MacroTargets(
      calories: calories,
      proteinGrams: proteinGrams,
      carbsGrams: carbsGrams,
      fatsGrams: fatsGrams,
      bmr: bmr,
      tdee: tdee,
      waterGoalMl: calculateWaterGoalMl(weightKg),
    );
  }
}
