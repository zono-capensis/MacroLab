import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('RecipeDao & FoodDao.watchFrequentFoods', () {
    test('calculates total and per-serving recipe macros accurately', () async {
      final Food egg = (await db.foodDao.searchFoods('whole egg')).first;
      final Food oats = (await db.foodDao.searchFoods('rolled oats')).first;

      // 4 large eggs (240 g) + 80 g rolled oats, yields 2 servings
      final int recipeId = await db.recipeDao.saveRecipeWithItems(
        nameEn: 'High-Protein Breakfast',
        nameEs: 'Desayuno proteico',
        servings: 2.0,
        items: <RecipeItemsCompanion>[
          RecipeItemsCompanion.insert(
            recipeId: 0,
            foodId: egg.id,
            quantity: 4.0,
            unitLabelEn: '1 large egg',
            unitLabelEs: '1 huevo grande',
            totalGrams: 240.0,
          ),
          RecipeItemsCompanion.insert(
            recipeId: 0,
            foodId: oats.id,
            quantity: 80.0,
            unitLabelEn: '1 g',
            unitLabelEs: '1 g',
            totalGrams: 80.0,
          ),
        ],
      );

      final List<RecipeWithItems> recipes =
          await db.recipeDao.watchRecipes().first;
      expect(recipes, hasLength(1));

      final RecipeWithItems saved = recipes.first;
      expect(saved.recipe.id, equals(recipeId));
      expect(saved.items, hasLength(2));

      // Eggs 240g: 343.2 kcal, P 30.24, C 1.68, F 22.8
      // Oats 80g: 311.2 kcal, P 13.52, C 53.04, F 5.52
      // Total: 654.4 kcal, P 43.76, C 54.72, F 28.32
      expect(saved.totalCalories, closeTo(654.4, 0.01));
      expect(saved.totalProteinGrams, closeTo(43.76, 0.01));
      expect(saved.totalCarbsGrams, closeTo(54.72, 0.01));
      expect(saved.totalFatsGrams, closeTo(28.32, 0.01));

      // Per serving (/ 2): 327.2 kcal, P 21.88, C 27.36, F 14.16
      expect(saved.caloriesPerServing, closeTo(327.2, 0.01));
      expect(saved.proteinPerServing, closeTo(21.88, 0.01));
      expect(saved.carbsPerServing, closeTo(27.36, 0.01));
      expect(saved.fatsPerServing, closeTo(14.16, 0.01));
    });

    test(
      'logs recipe servings into DailyLogs transactionally and scales by servingsMultiplier',
      () async {
        final Food egg = (await db.foodDao.searchFoods('whole egg')).first;
        final Food oats = (await db.foodDao.searchFoods('rolled oats')).first;

        final int recipeId = await db.recipeDao.saveRecipeWithItems(
          nameEn: 'Protein Bowl',
          nameEs: 'Bowl proteico',
          servings: 2.0,
          items: <RecipeItemsCompanion>[
            RecipeItemsCompanion.insert(
              recipeId: 0,
              foodId: egg.id,
              quantity: 4.0,
              unitLabelEn: '1 large egg',
              unitLabelEs: '1 huevo grande',
              totalGrams: 240.0,
            ),
            RecipeItemsCompanion.insert(
              recipeId: 0,
              foodId: oats.id,
              quantity: 100.0,
              unitLabelEn: '1 g',
              unitLabelEs: '1 g',
              totalGrams: 100.0,
            ),
          ],
        );

        // Logging 1 serving of a 2-serving recipe inserts 0.5x of each ingredient.
        final List<int> insertedIds = await db.recipeDao.logRecipeToMeal(
          recipeId: recipeId,
          dateIso: '2026-12-16',
          mealType: 'breakfast',
          servingsMultiplier: 1.0,
        );
        expect(insertedIds, hasLength(2));

        final List<DailyLogWithFood> dec16Logs =
            await db.dailyLogDao.watchLogsForDate('2026-12-16').first;
        expect(dec16Logs, hasLength(2));
        expect(dec16Logs[0].log.quantity, closeTo(2.0, 0.001));
        expect(dec16Logs[0].log.totalGrams, closeTo(120.0, 0.001));
        expect(dec16Logs[1].log.quantity, closeTo(50.0, 0.001));
        expect(dec16Logs[1].log.totalGrams, closeTo(50.0, 0.001));

        // Logging 1.5 servings scales by 1.5 / 2.0 = 0.75.
        await db.recipeDao.logRecipeToMeal(
          recipeId: recipeId,
          dateIso: '2026-12-17',
          mealType: 'lunch',
          servingsMultiplier: 1.5,
        );
        final List<DailyLogWithFood> dec17Logs =
            await db.dailyLogDao.watchLogsForDate('2026-12-17').first;
        expect(dec17Logs, hasLength(2));
        expect(dec17Logs[0].log.totalGrams, closeTo(180.0, 0.001));
        expect(dec17Logs[1].log.totalGrams, closeTo(75.0, 0.001));

        // Deleting recipe cascades RecipeItems without removing already-logged DailyLogs.
        await db.recipeDao.deleteRecipe(recipeId);
        expect(await db.recipeDao.watchRecipes().first, isEmpty);
        expect(
          await db.dailyLogDao.watchLogsForDate('2026-12-16').first,
          hasLength(2),
        );
      },
    );

    test('updates existing recipe ingredients in place', () async {
      final Food egg = (await db.foodDao.searchFoods('whole egg')).first;
      final Food banana = (await db.foodDao.searchFoods('banana')).first;

      final int id = await db.recipeDao.saveRecipeWithItems(
        nameEn: 'Quick Meal',
        nameEs: 'Comida rápida',
        servings: 1.0,
        items: <RecipeItemsCompanion>[
          RecipeItemsCompanion.insert(
            recipeId: 0,
            foodId: egg.id,
            quantity: 2.0,
            unitLabelEn: '1 large egg',
            unitLabelEs: '1 huevo grande',
            totalGrams: 120.0,
          ),
        ],
      );

      await db.recipeDao.saveRecipeWithItems(
        recipeId: id,
        nameEn: 'Updated Meal',
        nameEs: 'Comida actualizada',
        servings: 1.0,
        items: <RecipeItemsCompanion>[
          RecipeItemsCompanion.insert(
            recipeId: 0,
            foodId: banana.id,
            quantity: 1.0,
            unitLabelEn: '1 medium banana',
            unitLabelEs: '1 banano mediano',
            totalGrams: 118.0,
          ),
        ],
      );

      final List<RecipeWithItems> recipes =
          await db.recipeDao.watchRecipes().first;
      expect(recipes, hasLength(1));
      expect(recipes.first.recipe.nameEs, equals('Comida actualizada'));
      expect(recipes.first.items, hasLength(1));
      expect(recipes.first.items.first.food.id, equals(banana.id));
    });

    test('watchFrequentFoods orders foods by logging frequency descending',
        () async {
      final Food egg = (await db.foodDao.searchFoods('whole egg')).first;
      final Food rice = (await db.foodDao.searchFoods('white rice')).first;

      // Log rice 3 times and egg 1 time.
      for (int i = 0; i < 3; i++) {
        await db.dailyLogDao.addLog(
          DailyLogsCompanion.insert(
            logDate: '2026-12-1${i + 1}',
            mealType: 'lunch',
            foodId: Value<int?>(rice.id),
            quantity: 1.0,
            unitLabelEn: '1 cup',
            unitLabelEs: '1 taza',
            totalGrams: 158.0,
          ),
        );
      }
      await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-16',
          mealType: 'breakfast',
          foodId: Value<int?>(egg.id),
          quantity: 2.0,
          unitLabelEn: '1 large egg',
          unitLabelEs: '1 huevo grande',
          totalGrams: 120.0,
        ),
      );

      final List<Food> frequent =
          await db.foodDao.watchFrequentFoods(limit: 10).first;
      expect(frequent, hasLength(10));
      expect(frequent[0].id, equals(rice.id));
      expect(frequent[1].id, equals(egg.id));
    });
  });
}
