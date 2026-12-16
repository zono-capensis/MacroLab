import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/presentation/create_food_screen.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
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
  isCustom: false,
);

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('en')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  group('FoodPortionCalculator', () {
    test('normalizes per-serving label nutrients accurately to 100 g', () {
      // Example: 1 scoop = 30 g with 120 kcal, 24 g P, 3 g C, 1.5 g F, 0.9 g fiber
      final NormalizedNutrition normalized =
          FoodPortionCalculator.normalizeTo100g(
        servingGrams: 30.0,
        calories: 120.0,
        proteinGrams: 24.0,
        carbsGrams: 3.0,
        fatsGrams: 1.5,
        fiberGrams: 0.9,
      );

      expect(normalized.caloriesPer100g, closeTo(400.0, 0.001));
      expect(normalized.proteinPer100g, closeTo(80.0, 0.001));
      expect(normalized.carbsPer100g, closeTo(10.0, 0.001));
      expect(normalized.fatsPer100g, closeTo(5.0, 0.001));
      expect(normalized.fiberPer100g, closeTo(3.0, 0.001));
    });

    test('computes totalGrams and scaled macros for portion quantity and unit',
        () {
      // 2.5 large eggs (60 g each) = 150 g
      final PortionNutritionPreview preview =
          FoodPortionCalculator.calculatePortion(
        food: _eggFood,
        quantity: 2.5,
        gramsEquivalent: 60.0,
      );

      expect(preview.totalGrams, closeTo(150.0, 0.001));
      expect(preview.calories, closeTo(214.5, 0.001));
      expect(preview.proteinGrams, closeTo(18.9, 0.001));
      expect(preview.carbsGrams, closeTo(1.05, 0.001));
      expect(preview.fatsGrams, closeTo(14.25, 0.001));
    });
  });

  group('FoodDao diacritic search and recent foods', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('finds accented Spanish foods without diacritics and matches brand',
        () async {
      final List<Food> tuna = await db.foodDao.searchFoods('atun');
      expect(tuna.any((Food f) => f.nameEs == 'Atún en agua'), isTrue);

      final List<Food> plantain = await db.foodDao.searchFoods('platano');
      expect(
        plantain.any((Food f) => f.nameEs == 'Plátano maduro (cocido)'),
        isTrue,
      );

      await db.foodDao.insertCustomFood(
        food: FoodsCompanion.insert(
          nameEn: 'Oat Bar',
          nameEs: 'Barra de avena',
          brand: const Value<String>('MacroLab Artisan'),
          category: 'grains',
          caloriesPer100g: 380.0,
          proteinPer100g: 12.0,
          carbsPer100g: 58.0,
          fatsPer100g: 10.0,
        ),
      );

      final List<Food> brandMatches =
          await db.foodDao.searchFoods('artisan', customOnly: true);
      expect(brandMatches, hasLength(1));
      expect(brandMatches.first.nameEn, equals('Oat Bar'));
    });

    test('watchRecentFoods prioritizes recently logged foods and backfills',
        () async {
      final List<Food> riceMatches = await db.foodDao.searchFoods('white rice');
      final Food rice = riceMatches.first;
      final List<Food> eggMatches = await db.foodDao.searchFoods('whole egg');
      final Food egg = eggMatches.first;

      await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-15',
          mealType: 'breakfast',
          foodId: egg.id,
          quantity: 2.0,
          unitLabelEn: '1 large egg',
          unitLabelEs: '1 huevo grande',
          totalGrams: 120.0,
          createdAt: Value<DateTime>(DateTime(2026, 12, 15, 8, 0)),
        ),
      );
      await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-15',
          mealType: 'lunch',
          foodId: rice.id,
          quantity: 1.0,
          unitLabelEn: '1 cup',
          unitLabelEs: '1 taza',
          totalGrams: 158.0,
          createdAt: Value<DateTime>(DateTime(2026, 12, 15, 13, 0)),
        ),
      );

      final List<Food> recents =
          await db.foodDao.watchRecentFoods(limit: 10).first;
      expect(recents, hasLength(10));
      expect(recents[0].id, equals(rice.id));
      expect(recents[1].id, equals(egg.id));
    });
  });

  group('Food log widgets', () {
    testWidgets(
      'PortionSelectorSheet recalculates totalGrams and logs selected portion',
      (WidgetTester tester) async {
        DailyLogsCompanion? savedEntry;

        await tester.pumpWidget(
          _wrapWithApp(
            Scaffold(
              body: PortionSelectorSheet(
                food: _eggFood,
                mealType: MealType.breakfast,
                dateIso: '2026-12-15',
                initialUnits: const <FoodUnit>[
                  FoodUnit(
                    id: 1,
                    foodId: 1,
                    unitNameEn: '1 large egg',
                    unitNameEs: '1 huevo grande',
                    gramsEquivalent: 60.0,
                  ),
                ],
                onConfirmLog: (DailyLogsCompanion entry) async {
                  savedEntry = entry;
                },
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        // Default: 1 large egg = 60 g -> 86 kcal
        expect(find.text('Total weight: 60 g'), findsOneWidget);
        expect(find.text('86 kcal'), findsOneWidget);

        // Tap quick preset "2" -> 120 g -> 172 kcal
        await tester.tap(find.text('2'));
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Total weight: 120 g'), findsOneWidget);
        expect(find.text('172 kcal'), findsOneWidget);

        // Switch to 1 g unit -> defaults quantity to 100 -> 100 g -> 143 kcal
        await tester.tap(find.text('1 g'));
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Total weight: 100 g'), findsOneWidget);
        expect(find.text('143 kcal'), findsOneWidget);

        await tester.tap(find.text('Add to meal'));
        await tester.pump(const Duration(milliseconds: 50));

        expect(savedEntry, isNotNull);
        expect(savedEntry!.totalGrams.value, equals(100.0));
        expect(savedEntry!.quantity.value, equals(100.0));
        expect(savedEntry!.mealType.value, equals('breakfast'));
        expect(savedEntry!.logDate.value, equals('2026-12-15'));
      },
    );

    testWidgets(
      'CreateFoodScreen normalizes per-serving values to 100 g and mirrors single language name',
      (WidgetTester tester) async {
        FoodsCompanion? createdFood;
        List<FoodUnitsCompanion>? createdUnits;

        await tester.pumpWidget(
          _wrapWithApp(
            CreateFoodScreen(
              onCreateFood: ({
                required FoodsCompanion food,
                required List<FoodUnitsCompanion> units,
              }) async {
                createdFood = food;
                createdUnits = units;
                return 99;
              },
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        // Fill only English name; Spanish should mirror it automatically.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Name (English)'),
          'Isolate Whey',
        );

        // Switch to Per serving (30 g)
        await tester.ensureVisible(find.text('Per serving'));
        await tester.tap(find.text('Per serving'));
        await tester.pump(const Duration(milliseconds: 50));

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Serving size (g)'),
          '30',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Calories (kcal)'),
          '120',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Protein (g)'),
          '24',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Carbs (g)'),
          '3',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Fats (g)'),
          '1.5',
        );

        await tester.ensureVisible(
          find.widgetWithText(TextFormField, 'Unit name (English)'),
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Unit name (English)'),
          '1 scoop',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Unit weight (g)'),
          '30',
        );

        final Finder saveButton = find.text('Save');
        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);
        await tester.pump(const Duration(milliseconds: 100));

        expect(createdFood, isNotNull);
        expect(createdFood!.nameEn.value, equals('Isolate Whey'));
        expect(createdFood!.nameEs.value, equals('Isolate Whey'));
        expect(createdFood!.isCustom.value, isTrue);
        expect(createdFood!.caloriesPer100g.value, closeTo(400.0, 0.001));
        expect(createdFood!.proteinPer100g.value, closeTo(80.0, 0.001));
        expect(createdFood!.carbsPer100g.value, closeTo(10.0, 0.001));
        expect(createdFood!.fatsPer100g.value, closeTo(5.0, 0.001));

        expect(createdUnits, hasLength(1));
        expect(createdUnits!.first.unitNameEn.value, equals('1 scoop'));
        expect(createdUnits!.first.unitNameEs.value, equals('1 scoop'));
        expect(createdUnits!.first.gramsEquivalent.value, equals(30.0));
      },
    );
  });
}
