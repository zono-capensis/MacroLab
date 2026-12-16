import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_seeder.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/smart_plan/domain/smart_meal_planner.dart';

void main() {
  group('Nutritional role categorization', () {
    test('every item in colombia_foods.json uses one of the 5 nutritional roles',
        () async {
      const Set<String> allowedRoles = <String>{
        'protein',
        'carb',
        'fat',
        'veggie_fruit',
        'dairy_other',
      };

      final String raw =
          await File(DatabaseSeeder.catalogAssetPath).readAsString();
      final List<CatalogFoodItem> items = DatabaseSeeder.parseCatalogJson(raw);

      for (final CatalogFoodItem item in items) {
        expect(
          allowedRoles.contains(item.category),
          isTrue,
          reason: '${item.nameEs} has unexpected category "${item.category}"',
        );
      }
    });
  });

  group('SmartMealPlanner offline optimization', () {
    late AppDatabase db;
    late List<Food> catalog;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      catalog = await db.foodDao.searchFoods('');
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'meets daily calories and macros within ±5% across all goals and uses practical portions',
      () {
        final List<MacroTargets> scenarios = <MacroTargets>[
          NutritionCalculator.calculateTargets(
            sex: Sex.male,
            age: 28,
            heightCm: 178.0,
            weightKg: 76.0,
            activityLevel: ActivityLevel.moderate,
            goal: FitnessGoal.lose,
          ),
          NutritionCalculator.calculateTargets(
            sex: Sex.male,
            age: 30,
            heightCm: 180.0,
            weightKg: 80.0,
            activityLevel: ActivityLevel.moderate,
            goal: FitnessGoal.recomp,
          ),
          NutritionCalculator.calculateTargets(
            sex: Sex.female,
            age: 26,
            heightCm: 165.0,
            weightKg: 60.0,
            activityLevel: ActivityLevel.moderate,
            goal: FitnessGoal.maintain,
          ),
          NutritionCalculator.calculateTargets(
            sex: Sex.male,
            age: 24,
            heightCm: 176.0,
            weightKg: 70.0,
            activityLevel: ActivityLevel.active,
            goal: FitnessGoal.gain,
          ),
        ];

        for (int i = 0; i < scenarios.length; i++) {
          final MacroTargets targets = scenarios[i];
          final SmartMealPlan plan = SmartMealPlanner.generatePlan(
            targets: targets,
            availableFoods: catalog,
            seed: 42 + i,
          );

          for (final MealType meal in MealType.values) {
            expect(plan.meals[meal]!.items, isNotEmpty);
          }

          expect(
            plan.calorieErrorRatio,
            lessThanOrEqualTo(0.05),
            reason: 'Scenario $i calories off: '
                '${plan.totals.calories} vs ${targets.calories}',
          );
          expect(
            plan.proteinErrorRatio,
            lessThanOrEqualTo(0.05),
            reason: 'Scenario $i protein off: '
                '${plan.totals.proteinGrams} vs ${targets.proteinGrams}',
          );
          expect(
            plan.carbsErrorRatio,
            lessThanOrEqualTo(0.05),
            reason: 'Scenario $i carbs off: '
                '${plan.totals.carbsGrams} vs ${targets.carbsGrams}',
          );
          expect(
            plan.fatsErrorRatio,
            lessThanOrEqualTo(0.05),
            reason: 'Scenario $i fats off: '
                '${plan.totals.fatsGrams} vs ${targets.fatsGrams}',
          );

          // Verify practical portions (multiples of 5 g, whole eggs multiples of 60 g).
          for (final PlannedMealItem item in plan.allItems) {
            expect(item.grams % 5.0, equals(0.0));
            if (item.food.nameEn == 'Whole Egg') {
              expect(item.grams % 60.0, equals(0.0));
              expect(item.unitLabelEn, equals('1 large egg'));
            }
          }
        }
      },
    );

    test(
      'preserves locked foods across regeneration and rebalances remaining items within ±5%',
      () {
        final MacroTargets targets = NutritionCalculator.calculateTargets(
          sex: Sex.male,
          age: 29,
          heightCm: 178.0,
          weightKg: 78.0,
          activityLevel: ActivityLevel.moderate,
          goal: FitnessGoal.recomp,
        );

        final Food egg = catalog.firstWhere(
          (Food f) => f.nameEn == 'Whole Egg',
        );
        final Food chicken = catalog.firstWhere(
          (Food f) => f.nameEn == 'Chicken Breast (cooked)',
        );

        final List<PlannedMealItem> lockedItems = <PlannedMealItem>[
          PlannedMealItem(
            mealType: MealType.breakfast,
            role: FoodRole.protein,
            food: egg,
            grams: 120.0,
            quantity: 2.0,
            unitLabelEn: '1 large egg',
            unitLabelEs: '1 huevo grande',
            isLocked: true,
          ),
          PlannedMealItem(
            mealType: MealType.lunch,
            role: FoodRole.protein,
            food: chicken,
            grams: 150.0,
            quantity: 150.0,
            unitLabelEn: '1 g',
            unitLabelEs: '1 g',
            isLocked: true,
          ),
        ];

        final SmartMealPlan plan = SmartMealPlanner.generatePlan(
          targets: targets,
          availableFoods: catalog,
          lockedItems: lockedItems,
          seed: 99,
        );

        final List<PlannedMealItem> breakfastItems =
            plan.meals[MealType.breakfast]!.items;
        final List<PlannedMealItem> lunchItems =
            plan.meals[MealType.lunch]!.items;

        expect(
          breakfastItems.any(
            (PlannedMealItem i) =>
                i.food.id == egg.id && i.grams == 120.0 && i.isLocked,
          ),
          isTrue,
        );
        expect(
          lunchItems.any(
            (PlannedMealItem i) =>
                i.food.id == chicken.id && i.grams == 150.0 && i.isLocked,
          ),
          isTrue,
        );

        expect(plan.calorieErrorRatio, lessThanOrEqualTo(0.05));
        expect(plan.proteinErrorRatio, lessThanOrEqualTo(0.05));
        expect(plan.carbsErrorRatio, lessThanOrEqualTo(0.05));
        expect(plan.fatsErrorRatio, lessThanOrEqualTo(0.05));
      },
    );

    test(
      'swapItem replaces only the chosen food with same-role alternative and keeps targets within ±5%',
      () {
        final MacroTargets targets = NutritionCalculator.calculateTargets(
          sex: Sex.female,
          age: 27,
          heightCm: 164.0,
          weightKg: 62.0,
          activityLevel: ActivityLevel.moderate,
          goal: FitnessGoal.lose,
        );

        final SmartMealPlan initial = SmartMealPlanner.generatePlan(
          targets: targets,
          availableFoods: catalog,
          seed: 7,
        );

        final PlannedMealItem originalLunchFirst =
            initial.meals[MealType.lunch]!.items.first;

        final SmartMealPlan swapped = SmartMealPlanner.swapItem(
          currentPlan: initial,
          mealType: MealType.lunch,
          itemIndex: 0,
          availableFoods: catalog,
          seed: 19,
        );

        final PlannedMealItem swappedLunchFirst =
            swapped.meals[MealType.lunch]!.items.first;

        expect(swappedLunchFirst.food.id, isNot(equals(originalLunchFirst.food.id)));
        expect(swappedLunchFirst.role, equals(originalLunchFirst.role));
        expect(swapped.calorieErrorRatio, lessThanOrEqualTo(0.05));
        expect(swapped.proteinErrorRatio, lessThanOrEqualTo(0.05));
        expect(swapped.carbsErrorRatio, lessThanOrEqualTo(0.05));
        expect(swapped.fatsErrorRatio, lessThanOrEqualTo(0.05));
      },
    );
  });
}
