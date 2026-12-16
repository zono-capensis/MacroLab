import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/data/nutrition_label_ocr_parser.dart';
import 'package:macrolab/features/smart_plan/domain/shopping_list_generator.dart';
import 'package:macrolab/features/smart_plan/domain/smart_meal_planner.dart';
import 'package:macrolab/features/smart_plan/presentation/shopping_list_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

const Food _eggFood = Food(
  id: 1,
  nameEn: 'Whole Egg',
  nameEs: 'Huevo entero',
  category: 'protein',
  caloriesPer100g: 143.0,
  proteinPer100g: 12.6,
  carbsPer100g: 0.7,
  fatsPer100g: 9.5,
  fiberPer100g: 0.0,
  sodiumMgPer100g: 142.0,
  sugarPer100g: 0.4,
  saturatedFatPer100g: 3.1,
  transFatGrams: 0.0,
  cholesterolMg: 0.0,
  addedSugarGrams: 0.0,
  vitaminDMcg: 0.0,
  calciumMg: 0.0,
  ironMg: 0.0,
  potassiumMg: 0.0,
  rawToCookedRatio: 1.0,
  isCustom: false,
);

const Food _riceFood = Food(
  id: 2,
  nameEn: 'White Rice (cooked)',
  nameEs: 'Arroz blanco (cocido)',
  category: 'carb',
  caloriesPer100g: 130.0,
  proteinPer100g: 2.7,
  carbsPer100g: 28.2,
  fatsPer100g: 0.3,
  fiberPer100g: 0.4,
  sodiumMgPer100g: 1.0,
  sugarPer100g: 0.1,
  saturatedFatPer100g: 0.1,
  transFatGrams: 0.0,
  cholesterolMg: 0.0,
  addedSugarGrams: 0.0,
  vitaminDMcg: 0.0,
  calciumMg: 0.0,
  ironMg: 0.0,
  potassiumMg: 0.0,
  rawToCookedRatio: 2.5,
  isCustom: false,
);

void main() {
  group('NutritionLabelOcrParser (bilingual ES/EN)', () {
    test('parses single-line Colombian nutrition label text accurately', () {
      const String sample =
          'Tamaño por porción 30g, Calorías 120, Grasa Total 2g, '
          'Sodio 140mg, Carbohidratos 22g, Proteína 4g';

      final ParsedNutritionLabel parsed = NutritionLabelOcrParser.parse(sample);

      expect(parsed.hasAnyValue, isTrue);
      expect(parsed.servingSizeGrams, closeTo(30.0, 0.01));
      expect(parsed.calories, closeTo(120.0, 0.01));
      expect(parsed.fatsGrams, closeTo(2.0, 0.01));
      expect(parsed.sodiumMg, closeTo(140.0, 0.01));
      expect(parsed.carbsGrams, closeTo(22.0, 0.01));
      expect(parsed.proteinGrams, closeTo(4.0, 0.01));
    });

    test(
      'parses multi-line Colombian INVIMA table with decimal commas, saturated fat, sugars, and fiber',
      () {
        const String invimaLabel = '''
INFORMACIÓN NUTRICIONAL
Tamaño de la porción: 1 vaso (200 ml)
Calorías: 130 kcal
Calorías de grasa: 35
Grasa Total: 3,5 g
  Grasa Saturada: 2,1 g
Sodio: 95 mg
Carbohidratos Totales: 14,5 g
  Fibra dietaria: 1,2 g
  Azúcares totales: 11 g
  Azúcares añadidos: 0 g
Proteína: 9,8 g
''';

        final ParsedNutritionLabel parsed =
            NutritionLabelOcrParser.parse(invimaLabel);

        expect(parsed.servingSizeGrams, closeTo(200.0, 0.01));
        expect(parsed.calories, closeTo(130.0, 0.01));
        expect(parsed.fatsGrams, closeTo(3.5, 0.01));
        expect(parsed.saturatedFatGrams, closeTo(2.1, 0.01));
        expect(parsed.sodiumMg, closeTo(95.0, 0.01));
        expect(parsed.carbsGrams, closeTo(14.5, 0.01));
        expect(parsed.fiberGrams, closeTo(1.2, 0.01));
        expect(parsed.sugarGrams, closeTo(11.0, 0.01));
        expect(parsed.proteinGrams, closeTo(9.8, 0.01));
      },
    );

    test('parses English US Nutrition Facts label and converts kJ or g sodium',
        () {
      const String usLabel = '''
Nutrition Facts
Serving size 2 slices (56g)
Energy 628 kJ
Total Fat 2.5g
Saturated Fat 0.5g
Sodium 0.32 g
Total Carbohydrate 26g
Dietary Fiber 4g
Total Sugars 3g
Protein 7g
''';

      final ParsedNutritionLabel parsed =
          NutritionLabelOcrParser.parse(usLabel);

      expect(parsed.servingSizeGrams, closeTo(56.0, 0.01));
      expect(parsed.calories, closeTo(150.1, 0.2));
      expect(parsed.fatsGrams, closeTo(2.5, 0.01));
      expect(parsed.saturatedFatGrams, closeTo(0.5, 0.01));
      expect(parsed.sodiumMg, closeTo(320.0, 0.01));
      expect(parsed.carbsGrams, closeTo(26.0, 0.01));
      expect(parsed.fiberGrams, closeTo(4.0, 0.01));
      expect(parsed.sugarGrams, closeTo(3.0, 0.01));
      expect(parsed.proteinGrams, closeTo(7.0, 0.01));
    });

    test('returns empty parsed object when OCR text has no nutrition values',
        () {
      final ParsedNutritionLabel parsed =
          NutritionLabelOcrParser.parse('Ingredientes: agua, harina de maíz.');
      expect(parsed.hasAnyValue, isFalse);
      expect(parsed.matchedFieldCount, equals(0));
    });
  });

  group('ShoppingListGenerator', () {
    test(
      'groups duplicate foodIds across meals, multiplies by days, and formats plain text',
      () {
        const MacroTargets targets = MacroTargets(
          calories: 2000.0,
          proteinGrams: 150.0,
          carbsGrams: 220.0,
          fatsGrams: 55.0,
          bmr: 1700.0,
          tdee: 2200.0,
          waterGoalMl: 2600,
        );

        final SmartMealPlan plan = SmartMealPlan(
          targets: targets,
          totals: MacroTotals.zero,
          meals: <MealType, PlannedMeal>{
            MealType.breakfast: const PlannedMeal(
              mealType: MealType.breakfast,
              items: <PlannedMealItem>[
                PlannedMealItem(
                  mealType: MealType.breakfast,
                  role: FoodRole.protein,
                  food: _eggFood,
                  grams: 120.0,
                  quantity: 2.0,
                  unitLabelEn: '1 large egg',
                  unitLabelEs: '1 huevo grande',
                ),
              ],
              totals: MacroTotals.zero,
            ),
            MealType.lunch: const PlannedMeal(
              mealType: MealType.lunch,
              items: <PlannedMealItem>[
                PlannedMealItem(
                  mealType: MealType.lunch,
                  role: FoodRole.carb,
                  food: _riceFood,
                  grams: 200.0,
                  quantity: 200.0,
                  unitLabelEn: '1 g',
                  unitLabelEs: '1 g',
                ),
              ],
              totals: MacroTotals.zero,
            ),
            MealType.dinner: const PlannedMeal(
              mealType: MealType.dinner,
              items: <PlannedMealItem>[
                PlannedMealItem(
                  mealType: MealType.dinner,
                  role: FoodRole.carb,
                  food: _riceFood,
                  grams: 150.0,
                  quantity: 150.0,
                  unitLabelEn: '1 g',
                  unitLabelEs: '1 g',
                ),
                PlannedMealItem(
                  mealType: MealType.dinner,
                  role: FoodRole.protein,
                  food: _eggFood,
                  grams: 60.0,
                  quantity: 1.0,
                  unitLabelEn: '1 large egg',
                  unitLabelEs: '1 huevo grande',
                ),
              ],
              totals: MacroTotals.zero,
            ),
            MealType.snack: const PlannedMeal(
              mealType: MealType.snack,
              items: <PlannedMealItem>[],
              totals: MacroTotals.zero,
            ),
          },
        );

        // 5 days:
        // Eggs: (120 + 60) * 5 = 900 g, (2 + 1) * 5 = 15 eggs
        // Rice: (200 + 150) * 5 = 1750 g (1.75 kg)
        final List<ShoppingListItem> list = ShoppingListGenerator.generate(
          plan: plan,
          days: 5,
        );

        expect(list, hasLength(2));
        expect(list[0].food.id, equals(_eggFood.id));
        expect(list[0].totalGrams, closeTo(900.0, 0.01));
        expect(list[0].unitCount, closeTo(15.0, 0.01));
        expect(list[0].formattedWeight(), equals('900 g'));
        expect(
          list[0].formattedHouseholdSummary('es'),
          equals('15 × 1 huevo grande'),
        );

        expect(list[1].food.id, equals(_riceFood.id));
        expect(list[1].totalGrams, closeTo(1750.0, 0.01));
        expect(list[1].formattedWeight(), equals('1.75 kg'));

        final String exported = ShoppingListGenerator.formatAsPlainText(
          items: list,
          header: 'Lista de mercado (5 días)',
          languageCode: 'es',
          checkedFoodIds: <int>{_eggFood.id},
        );
        expect(exported, contains('[x] Huevo entero — 900 g (15 × 1 huevo grande)'));
        expect(exported, contains('[ ] Arroz blanco (cocido) — 1.75 kg'));
      },
    );

    testWidgets(
      'ShoppingListSheet updates weights when changing days and checks off items',
      (WidgetTester tester) async {
        final SmartMealPlan plan = SmartMealPlan(
          targets: NutritionCalculator.calculateTargets(
            sex: Sex.male,
            age: 28,
            heightCm: 178.0,
            weightKg: 76.0,
            activityLevel: ActivityLevel.moderate,
            goal: FitnessGoal.recomp,
          ),
          totals: MacroTotals.zero,
          meals: <MealType, PlannedMeal>{
            MealType.breakfast: const PlannedMeal(
              mealType: MealType.breakfast,
              items: <PlannedMealItem>[
                PlannedMealItem(
                  mealType: MealType.breakfast,
                  role: FoodRole.protein,
                  food: _eggFood,
                  grams: 120.0,
                  quantity: 2.0,
                  unitLabelEn: '1 large egg',
                  unitLabelEs: '1 huevo grande',
                ),
              ],
              totals: MacroTotals.zero,
            ),
            MealType.lunch: const PlannedMeal(
              mealType: MealType.lunch,
              items: <PlannedMealItem>[
                PlannedMealItem(
                  mealType: MealType.lunch,
                  role: FoodRole.carb,
                  food: _riceFood,
                  grams: 200.0,
                  quantity: 200.0,
                  unitLabelEn: '1 g',
                  unitLabelEs: '1 g',
                ),
              ],
              totals: MacroTotals.zero,
            ),
            MealType.dinner: const PlannedMeal(
              mealType: MealType.dinner,
              items: <PlannedMealItem>[],
              totals: MacroTotals.zero,
            ),
            MealType.snack: const PlannedMeal(
              mealType: MealType.snack,
              items: <PlannedMealItem>[],
              totals: MacroTotals.zero,
            ),
          },
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: const Locale('es'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: ShoppingListSheet(
                  plan: plan,
                  initialPreferredUnits: const <int, FoodUnit>{},
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Lista de mercado'), findsOneWidget);
        expect(find.text('5 días'), findsOneWidget);
        expect(find.text('7 días'), findsOneWidget);

        // Switch to 7 days and verify rice updates from 1 kg (5d) to 1.40 kg (7d).
        expect(find.text('1 kg'), findsOneWidget);
        await tester.ensureVisible(find.text('7 días'));
        await tester.tap(find.text('7 días'));
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('1.40 kg'), findsOneWidget);
        await tester.tap(find.byType(CheckboxListTile).first);
        await tester.pump(const Duration(milliseconds: 50));

        final CheckboxListTile firstTile = tester.widget<CheckboxListTile>(
          find.byType(CheckboxListTile).first,
        );
        expect(firstTile.value, isTrue);
      },
    );
  });
}
