import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/features/food_log/domain/macro_gap_matcher.dart';
import 'package:macrolab/features/food_log/domain/voice_meal_parser.dart';

void main() {
  group('Phase 13 — Batch Meal Prep by Cooked Weight', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'logs exact raw-ingredient fraction when serving grams from a cooked batch weight',
      () async {
        final Food chicken = (await db.foodDao.searchFoods('chicken breast')).first;
        final Food rice = (await db.foodDao.searchFoods('white rice')).first;

        // Batch recipe: 600 g chicken + 400 g rice -> cooked final weight 1000 g.
        final int recipeId = await db.recipeDao.saveRecipeWithItems(
          nameEn: 'Chicken Rice Meal Prep',
          nameEs: 'Meal Prep Pollo y Arroz',
          servings: 4.0,
          totalCookedWeightGrams: 1000.0,
          items: <RecipeItemsCompanion>[
            RecipeItemsCompanion.insert(
              recipeId: 0,
              foodId: chicken.id,
              quantity: 600.0,
              unitLabelEn: '1 g',
              unitLabelEs: '1 g',
              totalGrams: 600.0,
            ),
            RecipeItemsCompanion.insert(
              recipeId: 0,
              foodId: rice.id,
              quantity: 400.0,
              unitLabelEn: '1 g',
              unitLabelEs: '1 g',
              totalGrams: 400.0,
            ),
          ],
        );

        final List<RecipeWithItems> saved =
            await db.recipeDao.watchRecipes().first;
        expect(saved.first.supportsCookedWeightLogging, isTrue);
        expect(saved.first.fractionForCookedGrams(250.0), closeTo(0.25, 0.001));

        // Serve 250 g from the 1000 g cooked batch -> 25% of every ingredient:
        // 150 g chicken + 100 g rice.
        final List<int> ids = await db.recipeDao.logRecipeByCookedGrams(
          recipeId: recipeId,
          dateIso: '2026-12-15',
          mealType: 'lunch',
          servedCookedGrams: 250.0,
        );
        expect(ids, hasLength(2));

        final List<DailyLogWithFood> logged =
            await db.dailyLogDao.watchLogsForDate('2026-12-15').first;
        expect(logged, hasLength(2));
        final DailyLogWithFood loggedChicken = logged.firstWhere(
          (DailyLogWithFood e) => e.food!.id == chicken.id,
        );
        final DailyLogWithFood loggedRice = logged.firstWhere(
          (DailyLogWithFood e) => e.food!.id == rice.id,
        );
        expect(loggedChicken.log.totalGrams, closeTo(150.0, 0.01));
        expect(loggedRice.log.totalGrams, closeTo(100.0, 0.01));
      },
    );
  });

  group('Phase 13 — Reverse Macro Gap Matcher', () {
    test(
      'ranks lean high-protein foods highest for a protein-heavy remaining gap without exceeding calories',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final List<Food> catalog = await db.foodDao.searchFoods('');

        // Deficit: 260 kcal, 45 g protein, 10 g carbs, 5 g fat
        const MacroGap proteinHeavyGap = MacroGap(
          remainingCalories: 260.0,
          remainingProteinGrams: 45.0,
          remainingCarbsGrams: 10.0,
          remainingFatsGrams: 5.0,
        );

        final List<MacroGapSuggestion> suggestions =
            MacroGapMatcher.findMatches(
          gap: proteinHeavyGap,
          foods: catalog,
          limit: 10,
        );

        expect(suggestions, isNotEmpty);
        for (final MacroGapSuggestion item in suggestions) {
          expect(item.calories, lessThanOrEqualTo(260.0 * 1.05 + 0.1));
          expect(item.suggestedGrams, greaterThanOrEqualTo(20.0));
        }

        // Top suggestion should be high-protein category with strong protein contribution.
        expect(suggestions.first.food!.category, equals('protein'));
        expect(suggestions.first.proteinGrams, greaterThan(25.0));
        expect(suggestions.first.fitScore, greaterThanOrEqualTo(70));
      },
    );
  });

  group('Phase 13 — Offline VoiceMealParser (ES/EN)', () {
    test('parses Spanish natural phrase into structured clauses', () {
      final List<ParsedVoiceClause> clauses = VoiceMealParser.parseTranscript(
        '2 huevos, 1 arepa y 150 gramos de pollo',
      );

      expect(clauses, hasLength(3));
      expect(clauses[0].quantity, equals(2.0));
      expect(clauses[0].isGramUnit, isFalse);
      expect(clauses[0].foodQuery, equals('huevos'));

      expect(clauses[1].quantity, equals(1.0));
      expect(clauses[1].foodQuery, equals('arepa'));

      expect(clauses[2].quantity, equals(150.0));
      expect(clauses[2].isGramUnit, isTrue);
      expect(clauses[2].foodQuery, equals('pollo'));
    });

    test('resolves Spanish and English spoken phrases against Drift FoodDao',
        () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final List<VoiceMealMatch> esMatches =
          await VoiceMealParser.resolveTranscript(
        transcript: '2 huevos, 1 arepa y 150 gramos de pollo',
        foodDao: db.foodDao,
      );

      expect(esMatches, hasLength(3));
      expect(esMatches[0].food.nameEs.toLowerCase(), contains('huevo'));
      expect(esMatches[0].quantity, equals(2.0));
      expect(esMatches[0].totalGrams, closeTo(120.0, 0.1));

      expect(esMatches[1].food.nameEs.toLowerCase(), contains('arepa'));
      expect(esMatches[1].quantity, equals(1.0));

      expect(esMatches[2].food.nameEs.toLowerCase(), contains('pollo'));
      expect(esMatches[2].totalGrams, closeTo(150.0, 0.1));

      final List<VoiceMealMatch> enMatches =
          await VoiceMealParser.resolveTranscript(
        transcript: 'two eggs, 1 banana and 200g of white rice',
        foodDao: db.foodDao,
      );
      expect(enMatches, hasLength(3));
      expect(enMatches[2].totalGrams, closeTo(200.0, 0.1));
    });
  });
}
