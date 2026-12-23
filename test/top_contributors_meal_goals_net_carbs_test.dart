import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/calorie_and_macros_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/meal_section_card.dart';
import 'package:macrolab/features/progress/presentation/widgets/top_contributors_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

UserProfile _sampleProfile() {
  return UserProfile(
    id: 1,
    age: 30,
    sex: 'male',
    heightCm: 178.0,
    currentWeightKg: 78.0,
    targetWeightKg: 75.0,
    activityLevel: 'moderate',
    goal: 'recomp',
    dailyCalories: 2200.0,
    proteinGrams: 160.0,
    carbsGrams: 200.0,
    fatsGrams: 65.0,
    dailyWaterGoalMl: 2730,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 0.0,
    trainingDayCarbBonusGrams: 0.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime(2026, 12, 23),
  );
}

Food _oatsFood() {
  return const Food(
    id: 901,
    nameEn: 'Rolled Oats',
    nameEs: 'Avena en hojuelas',
    category: 'carb',
    caloriesPer100g: 389.0,
    proteinPer100g: 16.9,
    carbsPer100g: 66.3,
    fatsPer100g: 6.9,
    fiberPer100g: 10.6,
    sodiumMgPer100g: 2.0,
    sugarPer100g: 1.0,
    saturatedFatPer100g: 1.2,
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
}

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('es')}) {
  return ProviderScope(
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

  group('SQL Top Contributors by Nutrient (DailyLogDao)', () {
    test(
      'aggregates top 5 foods per nutrient with exact totals, percentages, and date window filtering',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        // Insert 6 distinct custom foods with known nutrient profiles.
        final List<int> foodIds = <int>[];
        final List<({String en, String es, double p, double na, double fib, double sug})>
            specs = <({
          String en,
          String es,
          double p,
          double na,
          double fib,
          double sug,
        })>[
          (en: 'Chicken Breast', es: 'Pechuga de pollo', p: 31.0, na: 74.0, fib: 0.0, sug: 0.0),
          (en: 'Tuna Can', es: 'Atún en lata', p: 25.0, na: 360.0, fib: 0.0, sug: 0.0),
          (en: 'Greek Yogurt', es: 'Yogur griego', p: 10.0, na: 45.0, fib: 0.0, sug: 4.0),
          (en: 'Black Beans', es: 'Frijoles negros', p: 9.0, na: 2.0, fib: 8.7, sug: 0.3),
          (en: 'Whole Eggs', es: 'Huevos enteros', p: 13.0, na: 140.0, fib: 0.0, sug: 0.4),
          (en: 'Ripe Banana', es: 'Banano maduro', p: 1.1, na: 1.0, fib: 2.6, sug: 12.2),
        ];

        for (final spec in specs) {
          final int id = await db.foodDao.insertCustomFood(
            food: FoodsCompanion.insert(
              nameEn: spec.en,
              nameEs: spec.es,
              category: 'protein',
              caloriesPer100g: 150.0,
              proteinPer100g: spec.p,
              carbsPer100g: 20.0,
              fatsPer100g: 3.0,
              fiberPer100g: Value<double>(spec.fib),
              sodiumMgPer100g: Value<double>(spec.na),
              sugarPer100g: Value<double>(spec.sug),
              isCustom: const Value<bool>(true),
            ),
          );
          foodIds.add(id);
        }

        // Log all 6 within 7-day window (2026-12-17..2026-12-23), 200 g Chicken (62g P), 100 g others.
        await db.dailyLogDao.addLog(
          DailyLogsCompanion.insert(
            logDate: '2026-12-23',
            mealType: 'lunch',
            foodId: Value<int?>(foodIds[0]),
            quantity: 2.0,
            unitLabelEn: '100 g',
            unitLabelEs: '100 g',
            totalGrams: 200.0,
          ),
        );
        for (int i = 1; i < foodIds.length; i++) {
          await db.dailyLogDao.addLog(
            DailyLogsCompanion.insert(
              logDate: '2026-12-22',
              mealType: 'dinner',
              foodId: Value<int?>(foodIds[i]),
              quantity: 1.0,
              unitLabelEn: '100 g',
              unitLabelEs: '100 g',
              totalGrams: 100.0,
            ),
          );
        }
        // Log an older entry outside 7d window (inside 30d window).
        await db.dailyLogDao.addLog(
          DailyLogsCompanion.insert(
            logDate: '2026-12-01',
            mealType: 'lunch',
            foodId: Value<int?>(foodIds[1]), // +25g protein, +360mg sodium
            quantity: 2.0,
            unitLabelEn: '100 g',
            unitLabelEs: '100 g',
            totalGrams: 200.0,
          ),
        );

        final TopNutrientContributorsReport protein7d =
            await db.dailyLogDao.getTopNutrientContributors(
          nutrient: ContributorNutrient.protein,
          startDateIso: '2026-12-17',
          endDateIso: '2026-12-23',
          windowDays: 7,
          limit: 5,
        );

        // Total 7d protein = 62 + 25 + 10 + 9 + 13 + 1.1 = 120.1 g
        expect(protein7d.items, hasLength(5));
        expect(protein7d.totalAmount, closeTo(120.1, 0.01));
        expect(protein7d.items.first.nameEn, 'Chicken Breast');
        expect(protein7d.items.first.amount, closeTo(62.0, 0.01));
        expect(
          protein7d.items.first.sharePercent,
          closeTo((62.0 / 120.1) * 100.0, 0.1),
        );
        expect(protein7d.items[1].nameEn, 'Tuna Can');
        expect(protein7d.items[2].nameEn, 'Whole Eggs');

        // 30d sodium should include the Dec 1 tuna log (720 + 360 = 1080 mg from Tuna).
        final TopNutrientContributorsReport sodium30d =
            await db.dailyLogDao.getTopNutrientContributors(
          nutrient: ContributorNutrient.sodium,
          startDateIso: '2026-11-24',
          endDateIso: '2026-12-23',
          windowDays: 30,
          limit: 5,
        );
        expect(sodium30d.items.first.nameEn, 'Tuna Can');
        expect(sodium30d.items.first.amount, closeTo(1080.0, 0.01));

        // Fiber & sugar queries work cleanly too.
        final TopNutrientContributorsReport fiber7d =
            await db.dailyLogDao.getTopNutrientContributors(
          nutrient: ContributorNutrient.fiber,
          startDateIso: '2026-12-17',
          endDateIso: '2026-12-23',
          windowDays: 7,
        );
        expect(fiber7d.items.first.nameEn, 'Black Beans');
        expect(fiber7d.items.first.amount, closeTo(8.7, 0.01));

        final TopNutrientContributorsReport sugar7d =
            await db.dailyLogDao.getTopNutrientContributors(
          nutrient: ContributorNutrient.sugar,
          startDateIso: '2026-12-17',
          endDateIso: '2026-12-23',
          windowDays: 7,
        );
        expect(sugar7d.items.first.nameEn, 'Ripe Banana');
        expect(sugar7d.items.first.amount, closeTo(12.2, 0.01));
      },
    );
  });

  group('Net Carbs calculation & AppPreferences persistence', () {
    test('calculates carbs - fiber floored at 0 and switches summary carbsProgress',
        () async {
      const MacroTotals normal = MacroTotals(
        calories: 389.0,
        proteinGrams: 16.9,
        carbsGrams: 66.3,
        fatsGrams: 6.9,
        fiberGrams: 10.6,
      );
      expect(normal.netCarbsGrams, closeTo(55.7, 0.01));
      expect(normal.displayedCarbsGrams(useNetCarbs: false), closeTo(66.3, 0.01));
      expect(normal.displayedCarbsGrams(useNetCarbs: true), closeTo(55.7, 0.01));

      // Floor at 0 when fiber exceeds carbs (e.g., pure fiber supplement).
      const MacroTotals highFiber = MacroTotals(
        calories: 20.0,
        proteinGrams: 0.0,
        carbsGrams: 4.0,
        fatsGrams: 0.0,
        fiberGrams: 7.5,
      );
      expect(highFiber.netCarbsGrams, 0.0);

      final DailyLogWithFood oatLog = DailyLogWithFood(
        log: DailyLog(
          id: 1,
          logDate: '2026-12-23',
          mealType: 'breakfast',
          foodId: 901,
          quantity: 1.0,
          unitLabelEn: '100 g',
          unitLabelEs: '100 g',
          totalGrams: 100.0,
          createdAt: DateTime(2026, 12, 23, 8),
        ),
        food: _oatsFood(),
      );

      final DailyDashboardSummary totalSummary = buildDailyDashboardSummary(
        dateIso: '2026-12-23',
        profile: _sampleProfile(),
        logs: <DailyLogWithFood>[oatLog],
        useNetCarbs: false,
      );
      final DailyDashboardSummary netSummary = buildDailyDashboardSummary(
        dateIso: '2026-12-23',
        profile: _sampleProfile(),
        logs: <DailyLogWithFood>[oatLog],
        useNetCarbs: true,
      );

      expect(totalSummary.displayedCarbsGrams, closeTo(66.3, 0.01));
      expect(netSummary.displayedCarbsGrams, closeTo(55.7, 0.01));
      expect(netSummary.carbsProgress, closeTo(55.7 / 200.0, 0.001));

      // Verify preference persistence round-trip.
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferencesStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(appPreferencesProvider).useNetCarbs, isFalse);
      await container.read(appPreferencesProvider.notifier).setUseNetCarbs(true);
      expect(container.read(appPreferencesProvider).useNetCarbs, isTrue);
      expect((await store.load()).useNetCarbs, isTrue);
    });
  });

  group('Drift v8 -> v9 migration & MealGoalDao', () {
    test(
      'creates meal_goals table without losing existing v8 data and supports upsert/clear',
      () async {
        final NativeDatabase executor = NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('PRAGMA user_version = 8;');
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
                trans_fat_grams REAL NOT NULL DEFAULT 0.0,
                cholesterol_mg REAL NOT NULL DEFAULT 0.0,
                added_sugar_grams REAL NOT NULL DEFAULT 0.0,
                vitamin_d_mcg REAL NOT NULL DEFAULT 0.0,
                calcium_mg REAL NOT NULL DEFAULT 0.0,
                iron_mg REAL NOT NULL DEFAULT 0.0,
                potassium_mg REAL NOT NULL DEFAULT 0.0,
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
              CREATE TABLE workout_logs (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                log_date TEXT NOT NULL,
                workout_type TEXT NOT NULL,
                duration_minutes INTEGER NOT NULL,
                volume_kg REAL NULL,
                estimated_calories REAL NOT NULL,
                readiness_score INTEGER NULL,
                fingerprint TEXT NOT NULL UNIQUE,
                source TEXT NOT NULL DEFAULT 'formlab',
                imported_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              INSERT INTO workout_logs (
                log_date, workout_type, duration_minutes, estimated_calories,
                fingerprint, source, imported_at
              ) VALUES (
                '2026-12-22', 'fuerza', 50, 320.0, 'v8-fp-1', 'formlab', 1766400000
              );
            ''');
          },
        );

        final AppDatabase db = AppDatabase(executor);
        addTearDown(db.close);

        // Existing v8 workout_logs row survives upgrade to v9.
        final workouts = await db.workoutLogDao.getWorkoutsForDate('2026-12-22');
        expect(workouts, hasLength(1));
        expect(workouts.first.caloriasEstimadas, closeTo(320.0, 0.01));

        // New meal_goals table works cleanly.
        await db.mealGoalDao.saveAllMealGoals(<MealType, MealGoalTarget>{
          MealType.breakfast: const MealGoalTarget(
            targetCalories: 550.0,
            minProteinGrams: 35.0,
          ),
          MealType.lunch: const MealGoalTarget(targetCalories: 750.0),
        });

        final Map<MealType, MealGoalTarget> stored =
            await db.mealGoalDao.getMealGoals();
        expect(stored.keys, containsAll(<MealType>[MealType.breakfast, MealType.lunch]));
        expect(stored[MealType.breakfast]!.targetCalories, closeTo(550.0, 0.01));
        expect(stored[MealType.breakfast]!.minProteinGrams, closeTo(35.0, 0.01));
        expect(stored[MealType.lunch]!.minProteinGrams, isNull);

        // Clearing a meal goal removes it cleanly.
        await db.mealGoalDao.upsertMealGoal(mealType: MealType.lunch);
        final Map<MealType, MealGoalTarget> afterClear =
            await db.mealGoalDao.getMealGoals();
        expect(afterClear.containsKey(MealType.lunch), isFalse);
        expect(afterClear.containsKey(MealType.breakfast), isTrue);
      },
    );
  });

  group('UI widgets for TopContributors, Meal Goals, and Net Carbs', () {
    testWidgets(
      'renders TopContributorsCard, Net Carbs in CalorieAndMacrosCard, and per-meal progress bars in MealSectionCard',
      (WidgetTester tester) async {
        final DailyLogWithFood oatLog = DailyLogWithFood(
          log: DailyLog(
            id: 1,
            logDate: '2026-12-23',
            mealType: 'breakfast',
            foodId: 901,
            quantity: 1.0,
            unitLabelEn: '100 g',
            unitLabelEs: '100 g',
            totalGrams: 100.0,
            createdAt: DateTime(2026, 12, 23, 8),
          ),
          food: _oatsFood(),
        );
        final DailyDashboardSummary summary = buildDailyDashboardSummary(
          dateIso: '2026-12-23',
          profile: _sampleProfile(),
          logs: <DailyLogWithFood>[oatLog],
          mealGoals: const <MealType, MealGoalTarget>{
            MealType.breakfast: MealGoalTarget(
              targetCalories: 500.0,
              minProteinGrams: 30.0,
            ),
          },
          useNetCarbs: true,
        );
        const TopNutrientContributorsReport report =
            TopNutrientContributorsReport(
          nutrient: ContributorNutrient.protein,
          windowDays: 7,
          totalAmount: 100.0,
          items: <NutrientContributorItem>[
            NutrientContributorItem(
              nameEn: 'Chicken Breast',
              nameEs: 'Pechuga de pollo',
              amount: 60.0,
              sharePercent: 60.0,
              logCount: 3,
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  CalorieAndMacrosCard(summary: summary),
                  MealSectionCard(
                    section: summary.meals[MealType.breakfast]!,
                    onAddFood: () {},
                    onUpdateQuantity: (_, __, ___) async {},
                    onDeleteLog: (_) async {},
                  ),
                  TopContributorsCard(
                    windowDays: 7,
                    selectedNutrient: ContributorNutrient.protein,
                    report: report,
                    onWindowChanged: (_) {},
                    onNutrientChanged: (_) {},
                  ),
                ],
              ),
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // Net carbs label & value (66.3 - 10.6 = 55.7 -> 56 g)
        expect(find.text('Carbos Netos'), findsOneWidget);
        expect(find.text('56 / 200 g'), findsOneWidget);

        // Per-meal calorie & min protein progress in Breakfast header
        expect(find.text('389 / 500 kcal'), findsOneWidget);
        expect(find.text('P mín.: 17 / 30g'), findsOneWidget);

        // Top contributors card
        expect(find.text('Top Contribuyentes por Nutriente'), findsOneWidget);
        expect(find.text('Pechuga de pollo'), findsOneWidget);
        expect(find.text('60 g'), findsOneWidget);
        expect(find.text('60%'), findsOneWidget);
      },
    );
  });
}
