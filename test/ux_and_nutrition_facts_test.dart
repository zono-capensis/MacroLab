import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/widgets/nutrition_facts_table.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/presentation/food_log_providers.dart';
import 'package:macrolab/features/food_log/presentation/food_search_screen.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/features/progress/presentation/widgets/goal_projection_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

const Food _richNutrientFood = Food(
  id: 501,
  nameEn: 'Greek Yogurt Plain',
  nameEs: 'Yogur Griego Natural',
  brand: 'Alpina',
  category: 'protein',
  caloriesPer100g: 100.0,
  proteinPer100g: 10.0,
  carbsPer100g: 4.0,
  fatsPer100g: 5.0,
  fiberPer100g: 0.5,
  sodiumMgPer100g: 46.0,
  sugarPer100g: 3.5,
  saturatedFatPer100g: 3.0,
  transFatGrams: 0.2,
  cholesterolMg: 15.0,
  addedSugarGrams: 1.0,
  vitaminDMcg: 2.0,
  calciumMg: 130.0,
  ironMg: 0.9,
  potassiumMg: 235.0,
  rawToCookedRatio: 1.0,
  isCustom: true,
);

Widget _wrapWithApp(
  Widget child, {
  Locale locale = const Locale('es'),
  List<Override> overrides = const <Override>[],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Drift v6 -> v7 Nutrition Facts migration', () {
    test('adds 7 new nutrition columns preserving existing foods & persisting custom values',
        () async {
      final NativeDatabase executor = NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('PRAGMA user_version = 6;');
          rawDb.execute('''
            CREATE TABLE user_profiles (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              age INTEGER NOT NULL,
              sex TEXT NOT NULL,
              height_cm REAL NOT NULL,
              current_weight_kg REAL NOT NULL,
              target_weight_kg REAL NOT NULL,
              activity_level TEXT NOT NULL,
              goal TEXT NOT NULL,
              daily_calories REAL NOT NULL,
              protein_grams REAL NOT NULL,
              carbs_grams REAL NOT NULL,
              fats_grams REAL NOT NULL,
              daily_water_goal_ml INTEGER NOT NULL DEFAULT 2500,
              daily_sodium_limit_mg REAL NOT NULL DEFAULT 2300.0,
              training_days_mask TEXT NOT NULL DEFAULT '1,3,5',
              training_day_calorie_bonus REAL NOT NULL DEFAULT 0.0,
              training_day_carb_bonus_grams REAL NOT NULL DEFAULT 0.0,
              last_coaching_check_date TEXT NULL,
              adaptive_calorie_adjustment REAL NOT NULL DEFAULT 0.0,
              updated_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE foods (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name_en TEXT NOT NULL,
              name_es TEXT NOT NULL,
              brand TEXT NULL,
              barcode TEXT NULL,
              category TEXT NOT NULL,
              calories_per100g REAL NOT NULL,
              protein_per100g REAL NOT NULL,
              carbs_per100g REAL NOT NULL,
              fats_per100g REAL NOT NULL,
              fiber_per100g REAL NOT NULL DEFAULT 0.0,
              sodium_mg_per100g REAL NOT NULL DEFAULT 0.0,
              sugar_per100g REAL NOT NULL DEFAULT 0.0,
              saturated_fat_per100g REAL NOT NULL DEFAULT 0.0,
              raw_to_cooked_ratio REAL NOT NULL DEFAULT 1.0,
              is_custom INTEGER NOT NULL DEFAULT 0
            );
          ''');
          rawDb.execute('''
            CREATE TABLE food_units (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              food_id INTEGER NOT NULL REFERENCES foods (id) ON DELETE CASCADE,
              unit_name_en TEXT NOT NULL,
              unit_name_es TEXT NOT NULL,
              grams_equivalent REAL NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE daily_logs (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              log_date TEXT NOT NULL,
              meal_type TEXT NOT NULL,
              food_id INTEGER NULL REFERENCES foods (id) ON DELETE CASCADE,
              custom_title_en TEXT NULL,
              custom_title_es TEXT NULL,
              quick_calories REAL NULL,
              quick_protein REAL NULL,
              quick_carbs REAL NULL,
              quick_fats REAL NULL,
              quick_sodium_mg REAL NULL,
              quantity REAL NOT NULL,
              unit_label_en TEXT NOT NULL,
              unit_label_es TEXT NOT NULL,
              total_grams REAL NOT NULL,
              created_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE weight_logs (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              log_date TEXT NOT NULL,
              weight_kg REAL NOT NULL,
              note TEXT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE water_logs (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              log_date TEXT NOT NULL,
              amount_ml INTEGER NOT NULL,
              created_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE recipes (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name_en TEXT NOT NULL,
              name_es TEXT NOT NULL,
              servings REAL NOT NULL DEFAULT 1.0,
              total_cooked_weight_grams REAL NULL,
              created_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE recipe_items (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              recipe_id INTEGER NOT NULL REFERENCES recipes (id) ON DELETE CASCADE,
              food_id INTEGER NOT NULL REFERENCES foods (id) ON DELETE CASCADE,
              quantity REAL NOT NULL,
              unit_label_en TEXT NOT NULL,
              unit_label_es TEXT NOT NULL,
              total_grams REAL NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE body_measurements (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              log_date TEXT NOT NULL,
              waist_cm REAL NULL,
              neck_cm REAL NULL,
              hip_cm REAL NULL,
              estimated_body_fat_pct REAL NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE supplements (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              dose_label TEXT NOT NULL,
              is_active INTEGER NOT NULL DEFAULT 1
            );
          ''');
          rawDb.execute('''
            CREATE TABLE supplement_logs (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              supplement_id INTEGER NOT NULL REFERENCES supplements (id) ON DELETE CASCADE,
              log_date TEXT NOT NULL
            );
          ''');
          rawDb.execute('''
            INSERT INTO foods (
              name_en, name_es, brand, category,
              calories_per100g, protein_per100g, carbs_per100g, fats_per100g
            ) VALUES (
              'Legacy Arepa', 'Arepa Clásica', 'Don Maíz', 'carb',
              210.0, 5.0, 42.0, 2.5
            );
          ''');
        },
      );

      final AppDatabase db = AppDatabase(executor);
      addTearDown(db.close);

      final List<Food> legacyFoods =
          await db.foodDao.searchFoods('Legacy Arepa');
      expect(legacyFoods, hasLength(1));
      expect(legacyFoods.first.transFatGrams, isNull);
      expect(legacyFoods.first.cholesterolMg, isNull);
      expect(legacyFoods.first.addedSugarGrams, isNull);
      expect(legacyFoods.first.vitaminDMcg, isNull);
      expect(legacyFoods.first.calciumMg, isNull);
      expect(legacyFoods.first.ironMg, isNull);
      expect(legacyFoods.first.potassiumMg, isNull);

      final int insertedId = await db.foodDao.insertCustomFood(
        food: FoodsCompanion.insert(
          nameEn: 'Fortified Shake',
          nameEs: 'Batido Fortificado',
          category: 'protein',
          caloriesPer100g: 380.0,
          proteinPer100g: 75.0,
          carbsPer100g: 10.0,
          fatsPer100g: 4.0,
          transFatGrams: const Value<double>(0.3),
          cholesterolMg: const Value<double>(45.0),
          addedSugarGrams: const Value<double>(2.0),
          vitaminDMcg: const Value<double>(5.0),
          calciumMg: const Value<double>(390.0),
          ironMg: const Value<double>(3.6),
          potassiumMg: const Value<double>(470.0),
          isCustom: const Value<bool>(true),
        ),
      );

      final Food? fetched = await (db.select(db.foods)
            ..where(($FoodsTable tbl) => tbl.id.equals(insertedId)))
          .getSingleOrNull();
      expect(fetched, isNotNull);
      expect(fetched!.transFatGrams, closeTo(0.3, 0.001));
      expect(fetched.cholesterolMg, closeTo(45.0, 0.001));
      expect(fetched.addedSugarGrams, closeTo(2.0, 0.001));
      expect(fetched.vitaminDMcg, closeTo(5.0, 0.001));
      expect(fetched.calciumMg, closeTo(390.0, 0.001));
      expect(fetched.ironMg, closeTo(3.6, 0.001));
      expect(fetched.potassiumMg, closeTo(470.0, 0.001));

      // Verify JSON backup round-trip preserves all 7 v7 nutrition columns.
      final String jsonBackup = await BackupService(db).exportToJson();
      final AppDatabase restoredDb = AppDatabase(
        NativeDatabase.memory(),
      );
      addTearDown(restoredDb.close);

      await BackupService(restoredDb).importFromJson(jsonBackup);
      final List<Food> restored =
          await restoredDb.foodDao.searchFoods('Fortified Shake');
      expect(restored, hasLength(1));
      expect(restored.first.cholesterolMg, closeTo(45.0, 0.001));
      expect(restored.first.calciumMg, closeTo(390.0, 0.001));
      expect(restored.first.potassiumMg, closeTo(470.0, 0.001));
    });
  });

  group('ScaledNutritionFacts & NutritionFactsTable', () {
    test('scales all per-100g nutrients and % Daily Values accurately', () {
      final ScaledNutritionFacts facts = ScaledNutritionFacts.fromFood(
        _richNutrientFood,
        200.0,
      );

      expect(facts.calories, closeTo(200.0, 0.01));
      expect(facts.totalFatGrams, closeTo(10.0, 0.01));
      expect(facts.saturatedFatGrams, closeTo(6.0, 0.01));
      expect(facts.transFatGrams, closeTo(0.4, 0.01));
      expect(facts.cholesterolMg, closeTo(30.0, 0.01));
      expect(facts.sodiumMg, closeTo(92.0, 0.01));
      expect(facts.totalCarbsGrams, closeTo(8.0, 0.01));
      expect(facts.fiberGrams, closeTo(1.0, 0.01));
      expect(facts.totalSugarsGrams, closeTo(7.0, 0.01));
      expect(facts.addedSugarsGrams, closeTo(2.0, 0.01));
      expect(facts.proteinGrams, closeTo(20.0, 0.01));
      expect(facts.vitaminDMcg, closeTo(4.0, 0.01));
      expect(facts.calciumMg, closeTo(260.0, 0.01));
      expect(facts.ironMg, closeTo(1.8, 0.01));
      expect(facts.potassiumMg, closeTo(470.0, 0.01));

      // Check % Daily Value math (200 g -> 2x per-100g)
      expect(facts.saturatedFatDv, 30); // 6 / 20 = 30%
      expect(facts.cholesterolDv, 10); // 30 / 300 = 10%
      expect(facts.proteinDv, 40); // 20 / 50 = 40%
      expect(facts.vitaminDDv, 20); // 4 / 20 = 20%
      expect(facts.calciumDv, 20); // 260 / 1300 = 20%
      expect(facts.ironDv, 10); // 1.8 / 18 = 10%
      expect(facts.potassiumDv, 10); // 470 / 4700 = 10%
    });

    test('FoodPortionCalculator.normalizeTo100g normalizes v7 fields from per-serving',
        () {
      final NormalizedNutrition normalized =
          FoodPortionCalculator.normalizeTo100g(
        servingGrams: 25.0,
        calories: 100.0,
        proteinGrams: 15.0,
        carbsGrams: 5.0,
        fatsGrams: 2.0,
        transFatGrams: 0.1,
        cholesterolMg: 12.5,
        addedSugarGrams: 1.5,
        vitaminDMcg: 1.0,
        calciumMg: 65.0,
        ironMg: 0.9,
        potassiumMg: 120.0,
      );

      expect(normalized.transFatPer100g, closeTo(0.4, 0.001));
      expect(normalized.cholesterolMgPer100g, closeTo(50.0, 0.001));
      expect(normalized.addedSugarPer100g, closeTo(6.0, 0.001));
      expect(normalized.vitaminDMcgPer100g, closeTo(4.0, 0.001));
      expect(normalized.calciumMgPer100g, closeTo(260.0, 0.001));
      expect(normalized.ironMgPer100g, closeTo(3.6, 0.001));
      expect(normalized.potassiumMgPer100g, closeTo(480.0, 0.001));
    });

    testWidgets(
      'NutritionFactsTable renders localized official label in ES and updates live inside PortionSelectorSheet',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrapWithApp(
            PortionSelectorSheet(
              food: _richNutrientFood,
              mealType: MealType.breakfast,
              dateIso: '2026-12-16',
              initialUnits: const <FoodUnit>[],
              onConfirmLog: (_) async {},
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        // Expand "Ver tabla nutricional completa"
        final Finder expandTile = find.text('Ver tabla nutricional completa');
        expect(expandTile, findsOneWidget);
        await tester.ensureVisible(expandTile);
        await tester.tap(expandTile);
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(NutritionFactsTable), findsOneWidget);
        expect(find.text('Información Nutricional'), findsOneWidget);
        expect(find.text('Cantidad por 100 g'), findsOneWidget);

        // Tap quick preset "2" (2 x 100 g = 200 g) and confirm live update
        final Finder preset2 = find.widgetWithText(ActionChip, '2');
        await tester.ensureVisible(preset2);
        await tester.tap(preset2);
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Cantidad por 200 g'), findsOneWidget);
      },
    );
  });

  group('Target Weight Projection & GoalProjectionCard', () {
    test(
      'falls back to calorie balance vs TDEE when fewer than 2 weigh-ins exist and reaches targetWeightKg',
      () {
        final UserProfile profile = UserProfile(
          id: 1,
          age: 28,
          sex: 'male',
          heightCm: 178.0,
          currentWeightKg: 80.0,
          targetWeightKg: 75.0,
          activityLevel: 'moderate',
          goal: 'lose',
          dailyCalories: 2100.0,
          proteinGrams: 160.0,
          carbsGrams: 220.0,
          fatsGrams: 60.0,
          dailyWaterGoalMl: 2800,
          dailySodiumLimitMg: 2300.0,
          trainingDaysMask: '1,3,5',
          trainingDayCalorieBonus: 0.0,
          trainingDayCarbBonusGrams: 0.0,
          adaptiveCalorieAdjustment: 0.0,
          updatedAt: DateTime(2026, 12, 16),
        );

        // Logged 4 days at ~2000 kcal (TDEE for this profile is ~2756 kcal -> ~756 kcal/day deficit).
        final List<DailyLogWithFood> logs = <DailyLogWithFood>[
          for (int d = 12; d <= 15; d++)
            DailyLogWithFood(
              log: DailyLog(
                id: d,
                logDate: '2026-12-$d',
                mealType: 'lunch',
                foodId: null,
                customTitleEn: 'Meal',
                customTitleEs: 'Comida',
                quickCalories: 2000.0,
                quickProtein: 150.0,
                quickCarbs: 200.0,
                quickFats: 60.0,
                quickSodiumMg: 1200.0,
                quantity: 1.0,
                unitLabelEn: 'meal',
                unitLabelEs: 'comida',
                totalGrams: 100.0,
                createdAt: DateTime(2026, 12, d, 13),
              ),
              food: null,
            ),
        ];

        final GoalProjectionResult result =
            PredictiveAnalyticsEngine.projectGoalDate(
          weightHistory: const <WeightLog>[],
          profile: profile,
          recentLogs: logs,
          referenceToday: DateTime(2026, 12, 16),
        );

        expect(result.status, GoalProjectionStatus.onTrack);
        expect(result.weeklyRateKg, lessThan(-0.3));
        expect(result.estimatedGoalDate, isNotNull);
        expect(result.daysToGoal, greaterThan(0));
        expect(result.futurePoints, isNotEmpty);
        expect(result.futurePoints.last.weightKg, closeTo(75.0, 0.01));
      },
    );

    testWidgets(
      'GoalProjectionCard renders dedicated fl_chart projection curve, metrics, and weeks remaining',
      (WidgetTester tester) async {
        final List<WeightLog> history = <WeightLog>[
          const WeightLog(id: 1, logDate: '2026-12-01', weightKg: 82.0),
          const WeightLog(id: 2, logDate: '2026-12-08', weightKg: 81.2),
          const WeightLog(id: 3, logDate: '2026-12-15', weightKg: 80.4),
        ];
        final GoalProjectionResult projection = GoalProjectionResult(
          status: GoalProjectionStatus.onTrack,
          smoothedCurrentWeightKg: 80.4,
          targetWeightKg: 75.0,
          weeklyRateKg: -0.80,
          simulatedCalorieDelta: 0.0,
          estimatedGoalDate: DateTime(2027, 1, 31),
          daysToGoal: 47,
          futurePoints: <ProjectedWeightPoint>[
            ProjectedWeightPoint(date: DateTime(2026, 12, 22), weightKg: 79.6),
            ProjectedWeightPoint(date: DateTime(2027, 1, 5), weightKg: 78.0),
            ProjectedWeightPoint(date: DateTime(2027, 1, 31), weightKg: 75.0),
          ],
        );

        int selectedDelta = 0;
        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              child: GoalProjectionCard(
                projection: projection,
                history: history,
                simulatedDelta: selectedDelta,
                onSimulatedDeltaChanged: (int v) => selectedDelta = v,
              ),
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Proyección de Peso Objetivo'), findsOneWidget);
        expect(find.text('80.4 kg'), findsOneWidget);
        expect(find.text('75.0 kg'), findsOneWidget);
        expect(find.text('-0.80 kg/sem'), findsOneWidget);
        expect(find.text('6.7 semanas restantes'), findsOneWidget);
        expect(find.byType(LineChart), findsOneWidget);
        expect(find.text('Proyectado'), findsOneWidget);
      },
    );
  });

  group('FoodSearchScreen single-language names & online card layout', () {
    testWidgets(
      'shows only active language name (no translation subtitle) and renders online result without overflow at 360px',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final AppDatabase unusedDb = AppDatabase(
          NativeDatabase.memory(),
        );
        addTearDown(unusedDb.close);
        final _FakeOnlineLookupService fakeOnline = _FakeOnlineLookupService(
          foodDao: unusedDb.foodDao,
          results: const <OnlineFoodCandidate>[
            OnlineFoodCandidate(
              nameEn: 'Chocoramo Brownie Mini Pack',
              nameEs: 'Ponqué Chocoramo Tradicional con Cobertura de Chocolate',
              brand: 'Productos Ramo S.A.',
              barcode: '7702914578102',
              caloriesPer100g: 450.0,
              proteinPer100g: 5.5,
              carbsPer100g: 58.0,
              fatsPer100g: 21.0,
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            const FoodSearchScreen(
              initialMealType: 'snack',
              initialDateIso: '2026-12-16',
            ),
            locale: const Locale('es'),
            overrides: <Override>[
              recentFoodsProvider.overrideWith(
                (Ref ref) => Stream<List<Food>>.value(<Food>[_richNutrientFood]),
              ),
              frequentFoodsProvider.overrideWith(
                (Ref ref) => Stream<List<Food>>.value(<Food>[_richNutrientFood]),
              ),
              customFoodsProvider.overrideWith(
                (Ref ref) => Stream<List<Food>>.value(<Food>[_richNutrientFood]),
              ),
              recipesProvider.overrideWith(
                (Ref ref) =>
                    Stream<List<RecipeWithItems>>.value(const <RecipeWithItems>[]),
              ),
              foodSearchResultsProvider.overrideWith(
                (Ref ref, FoodSearchFilter filter) =>
                    Stream<List<Food>>.value(<Food>[_richNutrientFood]),
              ),
              barcodeLookupServiceProvider.overrideWithValue(fakeOnline),
            ],
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // Single-language check: Spanish name & brand appear, English name MUST NOT appear.
        expect(find.text('Yogur Griego Natural'), findsOneWidget);
        expect(find.text('Alpina'), findsOneWidget);
        expect(find.text('Greek Yogurt Plain'), findsNothing);

        // Trigger online search on narrow 360px screen and verify clean layout without overflow.
        await tester.enterText(find.byType(TextField).first, 'Chocoramo');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final Finder onlineBtn = find.text('Buscar en catálogo online');
        expect(onlineBtn, findsOneWidget);
        await tester.ensureVisible(onlineBtn);
        await tester.tap(onlineBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        expect(
          find.text(
            'Ponqué Chocoramo Tradicional con Cobertura de Chocolate',
          ),
          findsOneWidget,
        );
        expect(find.text('Productos Ramo S.A.'), findsOneWidget);
        expect(find.text('450 kcal'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _FakeOnlineLookupService extends BarcodeLookupService {
  _FakeOnlineLookupService({
    required super.foodDao,
    required this.results,
  }) : super(
          httpClient: MockClient(
            (_) async => http.Response('{}', 200),
          ),
        );

  final List<OnlineFoodCandidate> results;

  @override
  Future<List<OnlineFoodCandidate>> searchOnlineByName(
    String query, {
    int limit = 20,
  }) async {
    return results;
  }
}
