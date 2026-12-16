import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/utils/nutrition_calculator.dart';

void main() {
  group('NutritionCalculator BMR & TDEE', () {
    test('calculates exact Mifflin-St Jeor BMR for male and female', () {
      final double maleBmr = NutritionCalculator.calculateBmr(
        sex: Sex.male,
        age: 30,
        heightCm: 180.0,
        weightKg: 80.0,
      );
      expect(maleBmr, closeTo(1780.0, 0.001));

      final double femaleBmr = NutritionCalculator.calculateBmr(
        sex: Sex.female,
        age: 25,
        heightCm: 165.0,
        weightKg: 60.0,
      );
      expect(femaleBmr, closeTo(1345.25, 0.001));
    });

    test('applies all five activity multipliers accurately', () {
      const double bmr = 1600.0;
      expect(
        NutritionCalculator.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.sedentary,
        ),
        closeTo(1920.0, 0.001),
      );
      expect(
        NutritionCalculator.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.light,
        ),
        closeTo(2200.0, 0.001),
      );
      expect(
        NutritionCalculator.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.moderate,
        ),
        closeTo(2480.0, 0.001),
      );
      expect(
        NutritionCalculator.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.active,
        ),
        closeTo(2760.0, 0.001),
      );
      expect(
        NutritionCalculator.calculateTdee(
          bmr: bmr,
          activityLevel: ActivityLevel.veryActive,
        ),
        closeTo(3040.0, 0.001),
      );
    });
  });

  group('NutritionCalculator targets for male across all goals', () {
    test('lose goal applies -500 kcal deficit and 2.0 g/kg protein', () {
      final MacroTargets targets = NutritionCalculator.calculateTargets(
        sex: Sex.male,
        age: 30,
        heightCm: 180.0,
        weightKg: 80.0,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.lose,
      );

      expect(targets.bmr, closeTo(1780.0, 0.001));
      expect(targets.tdee, closeTo(2759.0, 0.001));
      expect(targets.calories, closeTo(2259.0, 0.001));
      expect(targets.proteinGrams, closeTo(160.0, 0.001));
      expect(targets.fatsGrams, closeTo(62.75, 0.001));
      expect(targets.carbsGrams, closeTo(263.5625, 0.001));
    });

    test('maintain goal matches TDEE and uses 1.8 g/kg protein', () {
      final MacroTargets targets = NutritionCalculator.calculateTargets(
        sex: Sex.male,
        age: 30,
        heightCm: 180.0,
        weightKg: 80.0,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.maintain,
      );

      expect(targets.calories, closeTo(2759.0, 0.001));
      expect(targets.proteinGrams, closeTo(144.0, 0.001));
      expect(targets.fatsGrams, closeTo(76.6389, 0.001));
      expect(targets.carbsGrams, closeTo(373.3125, 0.001));
    });

    test('gain goal applies +300 kcal surplus and 1.8 g/kg protein', () {
      final MacroTargets targets = NutritionCalculator.calculateTargets(
        sex: Sex.male,
        age: 30,
        heightCm: 180.0,
        weightKg: 80.0,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.gain,
      );

      expect(targets.calories, closeTo(3059.0, 0.001));
      expect(targets.proteinGrams, closeTo(144.0, 0.001));
      expect(targets.fatsGrams, closeTo(84.9722, 0.001));
      expect(targets.carbsGrams, closeTo(429.5625, 0.001));
    });
  });

  group('NutritionCalculator targets for female across all goals', () {
    test('lose, maintain, and gain targets compute accurately', () {
      final MacroTargets lose = NutritionCalculator.calculateTargets(
        sex: Sex.female,
        age: 25,
        heightCm: 165.0,
        weightKg: 60.0,
        activityLevel: ActivityLevel.light,
        goal: FitnessGoal.lose,
      );
      expect(lose.bmr, closeTo(1345.25, 0.001));
      expect(lose.tdee, closeTo(1849.71875, 0.001));
      expect(lose.calories, closeTo(1349.71875, 0.001));
      expect(lose.proteinGrams, closeTo(120.0, 0.001));
      expect(lose.fatsGrams, closeTo(37.4922, 0.001));
      expect(lose.carbsGrams, closeTo(133.0723, 0.001));

      final MacroTargets maintain = NutritionCalculator.calculateTargets(
        sex: Sex.female,
        age: 25,
        heightCm: 165.0,
        weightKg: 60.0,
        activityLevel: ActivityLevel.light,
        goal: FitnessGoal.maintain,
      );
      expect(maintain.calories, closeTo(1849.71875, 0.001));
      expect(maintain.proteinGrams, closeTo(108.0, 0.001));
      expect(maintain.fatsGrams, closeTo(51.3811, 0.001));
      expect(maintain.carbsGrams, closeTo(238.8223, 0.001));

      final MacroTargets gain = NutritionCalculator.calculateTargets(
        sex: Sex.female,
        age: 25,
        heightCm: 165.0,
        weightKg: 60.0,
        activityLevel: ActivityLevel.light,
        goal: FitnessGoal.gain,
      );
      expect(gain.calories, closeTo(2149.71875, 0.001));
      expect(gain.proteinGrams, closeTo(108.0, 0.001));
      expect(gain.fatsGrams, closeTo(59.7144, 0.001));
      expect(gain.carbsGrams, closeTo(295.0723, 0.001));
    });
  });

  group('NutritionCalculator safety floors', () {
    test('enforces 1200 kcal floor for women in deficit', () {
      final MacroTargets targets = NutritionCalculator.calculateTargets(
        sex: Sex.female,
        age: 50,
        heightCm: 150.0,
        weightKg: 48.0,
        activityLevel: ActivityLevel.sedentary,
        goal: FitnessGoal.lose,
      );

      expect(targets.tdee, lessThan(1700.0));
      expect(targets.calories, equals(1200.0));
    });

    test('enforces 1500 kcal floor for men in deficit', () {
      final MacroTargets targets = NutritionCalculator.calculateTargets(
        sex: Sex.male,
        age: 55,
        heightCm: 165.0,
        weightKg: 58.0,
        activityLevel: ActivityLevel.sedentary,
        goal: FitnessGoal.lose,
      );

      expect(targets.tdee, lessThan(2000.0));
      expect(targets.calories, equals(1500.0));
    });

    test('enforces 50g carbohydrate floor on very tight deficits', () {
      final MacroTargets targets = NutritionCalculator.calculateTargets(
        sex: Sex.female,
        age: 65,
        heightCm: 150.0,
        weightKg: 115.0,
        activityLevel: ActivityLevel.sedentary,
        goal: FitnessGoal.lose,
      );

      expect(targets.carbsGrams, equals(50.0));
    });
  });

  group('NutritionCalculator body recomposition and hydration', () {
    test('recomp applies 12% deficit, 2.2 g/kg protein, 25% fats, and 35 ml/kg water',
        () {
      // Male 30y, 180cm, 80kg, moderate -> BMR 1780, TDEE 2759
      // Recomp calories: 2759 * 0.88 = 2427.92
      // Protein: 80 * 2.2 = 176 g (704 kcal)
      // Fats: 2427.92 * 0.25 / 9 = 67.4422 g (606.98 kcal)
      // Carbs: (2427.92 - 704 - 606.98) / 4 = 279.235 g
      // Water: 80 * 35 = 2800 ml
      final MacroTargets maleRecomp = NutritionCalculator.calculateTargets(
        sex: Sex.male,
        age: 30,
        heightCm: 180.0,
        weightKg: 80.0,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.recomp,
      );

      expect(maleRecomp.calories, closeTo(2427.92, 0.01));
      expect(maleRecomp.proteinGrams, closeTo(176.0, 0.001));
      expect(maleRecomp.fatsGrams, closeTo(67.4422, 0.001));
      expect(maleRecomp.carbsGrams, closeTo(279.235, 0.001));
      expect(maleRecomp.waterGoalMl, equals(2800));

      // Female petite recomp respects 1200 kcal safe floor.
      final MacroTargets femaleFloor = NutritionCalculator.calculateTargets(
        sex: Sex.female,
        age: 50,
        heightCm: 150.0,
        weightKg: 48.0,
        activityLevel: ActivityLevel.sedentary,
        goal: FitnessGoal.recomp,
      );
      expect(femaleFloor.calories, equals(1200.0));
      expect(femaleFloor.proteinGrams, closeTo(105.6, 0.001));
      expect(femaleFloor.waterGoalMl, equals(1680));
    });
  });
}
