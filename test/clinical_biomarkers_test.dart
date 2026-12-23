import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/widgets/nutrition_facts_table.dart';
import 'package:macrolab/features/progress/domain/biomarker_analytics.dart';
import 'package:macrolab/features/progress/presentation/biomarkers_screen.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/progress/presentation/widgets/biomarkers_summary_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

void main() {
  group('BiomarkerAnalytics reference range classification', () {
    test('classifies two-sided ranges inclusively (low, inRange, high)', () {
      expect(
        BiomarkerAnalytics.classifyValue(
          value: 69.9,
          referenceMin: 70,
          referenceMax: 99,
        ),
        equals(BiomarkerRangeStatus.low),
      );
      expect(
        BiomarkerAnalytics.classifyValue(
          value: 70.0,
          referenceMin: 70,
          referenceMax: 99,
        ),
        equals(BiomarkerRangeStatus.inRange),
      );
      expect(
        BiomarkerAnalytics.classifyValue(
          value: 99.0,
          referenceMin: 70,
          referenceMax: 99,
        ),
        equals(BiomarkerRangeStatus.inRange),
      );
      expect(
        BiomarkerAnalytics.classifyValue(
          value: 105.0,
          referenceMin: 70,
          referenceMax: 99,
        ),
        equals(BiomarkerRangeStatus.high),
      );
    });

    test('supports one-sided upper/lower clinical bounds and unclassified markers', () {
      // LDL: <= 100 mg/dL (upper bound only)
      expect(
        BiomarkerAnalytics.classifyValue(value: 85, referenceMax: 100),
        equals(BiomarkerRangeStatus.inRange),
      );
      expect(
        BiomarkerAnalytics.classifyValue(value: 128, referenceMax: 100),
        equals(BiomarkerRangeStatus.high),
      );

      // HDL: >= 40 mg/dL (lower bound only)
      expect(
        BiomarkerAnalytics.classifyValue(value: 35, referenceMin: 40),
        equals(BiomarkerRangeStatus.low),
      );
      expect(
        BiomarkerAnalytics.classifyValue(value: 58, referenceMin: 40),
        equals(BiomarkerRangeStatus.inRange),
      );

      // Custom without bounds
      expect(
        BiomarkerAnalytics.classifyValue(value: 12.3),
        equals(BiomarkerRangeStatus.unclassified),
      );

      expect(
        BiomarkerAnalytics.formatReferenceRange(
          referenceMin: 70,
          referenceMax: 99,
          unit: 'mg/dL',
        ),
        equals('70–99 mg/dL'),
      );
      expect(
        BiomarkerAnalytics.formatReferenceRange(
          referenceMax: 100,
          unit: 'mg/dL',
        ),
        equals('≤ 100 mg/dL'),
      );
      expect(
        BiomarkerAnalytics.formatReferenceRange(
          referenceMin: 40,
          unit: 'mg/dL',
        ),
        equals('≥ 40 mg/dL'),
      );
    });

    test('builds aligned dual-series cross-chart data for LDL vs saturated fat and glucose vs carbs', () {
      final List<Biomarker> ldlSeries = <Biomarker>[
        Biomarker(
          id: 1,
          type: 'ldl',
          name: 'LDL Cholesterol',
          value: 132.0,
          unit: 'mg/dL',
          referenceMin: null,
          referenceMax: 100.0,
          measuredAt: '2026-10-01',
          notes: null,
          createdAt: DateTime(2026, 10, 1),
        ),
        Biomarker(
          id: 2,
          type: 'ldl',
          name: 'LDL Cholesterol',
          value: 96.0,
          unit: 'mg/dL',
          referenceMin: null,
          referenceMax: 100.0,
          measuredAt: '2026-12-01',
          notes: null,
          createdAt: DateTime(2026, 12, 1),
        ),
      ];

      final Food butter = const Food(
        id: 10,
        nameEn: 'Butter',
        nameEs: 'Mantequilla',
        brand: null,
        category: 'fat',
        barcode: null,
        caloriesPer100g: 717,
        proteinPer100g: 0.9,
        carbsPer100g: 0.1,
        fatsPer100g: 81,
        fiberPer100g: 0,
        sodiumMgPer100g: 11,
        sugarPer100g: 0.1,
        saturatedFatPer100g: 50.0,
        transFatGrams: 0,
        cholesterolMg: 215,
        addedSugarGrams: 0,
        vitaminDMcg: 0,
        calciumMg: 24,
        ironMg: 0,
        potassiumMg: 24,
        vitaminB12Mcg: null,
        magnesiumMg: null,
        zincMg: null,
        omega3Grams: null,
        rawToCookedRatio: 1.0,
        isCustom: false,
      );

      final List<DailyLogWithFood> logs = <DailyLogWithFood>[
        DailyLogWithFood(
          food: butter,
          log: DailyLog(
            id: 1,
            logDate: '2026-10-10',
            mealType: 'breakfast',
            foodId: 10,
            quantity: 1,
            unitLabelEn: '40 g',
            unitLabelEs: '40 g',
            totalGrams: 40, // 20 g sat fat
            createdAt: DateTime(2026, 10, 10),
          ),
        ),
        DailyLogWithFood(
          food: butter,
          log: DailyLog(
            id: 2,
            logDate: '2026-11-20',
            mealType: 'breakfast',
            foodId: 10,
            quantity: 1,
            unitLabelEn: '20 g',
            unitLabelEs: '20 g',
            totalGrams: 20, // 10 g sat fat
            createdAt: DateTime(2026, 11, 20),
          ),
        ),
      ];

      final BiomarkerCrossChartData? chartData =
          BiomarkerAnalytics.buildCrossMetricSeries(
        biomarkerSeries: ldlSeries,
        metric: CorrelationMetric.saturatedFatGrams,
        dailyLogs: logs,
        weightLogs: const <WeightLog>[],
      );

      expect(chartData, isNotNull);
      expect(chartData!.biomarkerPoints, hasLength(2));
      expect(chartData.metricPoints, hasLength(2));
      expect(chartData.biomarkerDelta, closeTo(-36.0, 0.01));
      expect(chartData.averageMetricInPeriod, closeTo(15.0, 0.01));
      expect(chartData.normalizeBiomarker(96.0), closeTo(10.0, 0.01));
      expect(chartData.normalizeBiomarker(132.0), closeTo(90.0, 0.01));
    });
  });

  group('BiomarkerDao CRUD & Drift v10 -> v11 migration', () {
    test('BiomarkerDao inserts, queries newest-first & chronological, updates, and deletes', () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final int id1 = await db.biomarkerDao.addBiomarker(
        BiomarkersCompanion.insert(
          type: 'fasting_glucose',
          name: 'Fasting Glucose',
          value: 104.0,
          unit: 'mg/dL',
          referenceMin: const Value<double?>(70.0),
          referenceMax: const Value<double?>(99.0),
          measuredAt: '2026-10-15',
          notes: const Value<String?>('Annual lab'),
        ),
      );
      final int id2 = await db.biomarkerDao.addBiomarker(
        BiomarkersCompanion.insert(
          type: 'fasting_glucose',
          name: 'Fasting Glucose',
          value: 88.0,
          unit: 'mg/dL',
          referenceMin: const Value<double?>(70.0),
          referenceMax: const Value<double?>(99.0),
          measuredAt: '2026-12-15',
        ),
      );

      final List<Biomarker> newestFirst =
          await db.biomarkerDao.watchAllBiomarkers().first;
      expect(newestFirst, hasLength(2));
      expect(newestFirst.first.id, equals(id2));
      expect(newestFirst.last.id, equals(id1));

      final List<Biomarker> byTypeAsc =
          await db.biomarkerDao.watchBiomarkersByType('fasting_glucose').first;
      expect(byTypeAsc.first.measuredAt, equals('2026-10-15'));
      expect(byTypeAsc.last.measuredAt, equals('2026-12-15'));

      final bool updated = await db.biomarkerDao.updateBiomarker(
        id2,
        const BiomarkersCompanion(value: Value<double>(85.5)),
      );
      expect(updated, isTrue);

      final List<Biomarker> afterUpdate =
          await db.biomarkerDao.watchAllBiomarkers().first;
      expect(afterUpdate.first.value, equals(85.5));

      final int deleted = await db.biomarkerDao.deleteBiomarker(id1);
      expect(deleted, equals(1));

      final List<Biomarker> remaining =
          await db.biomarkerDao.getAllBiomarkers();
      expect(remaining, hasLength(1));
      expect(remaining.first.id, equals(id2));
    });

    test('migrates existing v10 database to v11 preserving foods/logs and enabling Biomarkers + nullable micronutrients', () async {
      final AppDatabase db = AppDatabase(
        NativeDatabase.memory(
          setup: (dynamic rawDb) {
            rawDb.execute('PRAGMA user_version = 10;');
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
                food_id INTEGER NOT NULL,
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
                food_id INTEGER NULL,
                quantity REAL NOT NULL,
                unit_label_en TEXT NOT NULL,
                unit_label_es TEXT NOT NULL,
                total_grams REAL NOT NULL,
                custom_title_en TEXT NULL,
                custom_title_es TEXT NULL,
                quick_calories REAL NULL,
                quick_protein REAL NULL,
                quick_carbs REAL NULL,
                quick_fats REAL NULL,
                quick_fiber REAL NULL,
                quick_sodium_mg REAL NULL,
                created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
              );
            ''');
            rawDb.execute('''
              INSERT INTO foods (
                name_en, name_es, category, calories_per100g,
                protein_per100g, carbs_per100g, fats_per100g, is_custom
              ) VALUES (
                'Legacy Oats', 'Avena Antigua', 'carb', 389, 16.9, 66.3, 6.9, 1
              );
            ''');
          },
        ),
      );
      addTearDown(db.close);

      // Existing v10 food row preserved with null advanced micronutrients.
      final List<Food> legacyMatches =
          await db.foodDao.searchFoods('Legacy Oats', customOnly: true);
      expect(legacyMatches, hasLength(1));
      expect(legacyMatches.first.vitaminB12Mcg, isNull);
      expect(legacyMatches.first.magnesiumMg, isNull);
      expect(legacyMatches.first.zincMg, isNull);
      expect(legacyMatches.first.omega3Grams, isNull);

      // Insert a new custom food populated with advanced micronutrients.
      final int salmonId = await db.foodDao.insertCustomFood(
        food: FoodsCompanion.insert(
          nameEn: 'Wild Salmon',
          nameEs: 'Salmón silvestre',
          category: 'protein',
          caloriesPer100g: 208,
          proteinPer100g: 20.4,
          carbsPer100g: 0,
          fatsPer100g: 13.4,
          vitaminDMcg: const Value<double>(13.1),
          vitaminB12Mcg: const Value<double?>(3.2),
          magnesiumMg: const Value<double?>(29.0),
          zincMg: const Value<double?>(0.6),
          omega3Grams: const Value<double?>(2.3),
          isCustom: const Value<bool>(true),
        ),
      );

      final Food salmon = await (db.select(db.foods)
            ..where(($FoodsTable tbl) => tbl.id.equals(salmonId)))
          .getSingle();
      expect(salmon.vitaminB12Mcg, equals(3.2));
      expect(salmon.magnesiumMg, equals(29.0));
      expect(salmon.zincMg, equals(0.6));
      expect(salmon.omega3Grams, equals(2.3));

      // Verify Biomarkers table was created cleanly by v10 -> v11 migration.
      await db.biomarkerDao.addBiomarker(
        BiomarkersCompanion.insert(
          type: 'vitamin_d',
          name: 'Vitamin D (25-OH)',
          value: 44.0,
          unit: 'ng/mL',
          referenceMin: const Value<double?>(30.0),
          referenceMax: const Value<double?>(100.0),
          measuredAt: '2026-12-20',
        ),
      );

      final List<Biomarker> labs = await db.biomarkerDao.getAllBiomarkers();
      expect(labs, hasLength(1));
      expect(labs.first.type, equals('vitamin_d'));
      expect(labs.first.value, equals(44.0));
    });

    test('BackupService preserves biomarkers and nullable micronutrients with backwards compatibility', () async {
      final AppDatabase sourceDb = AppDatabase(NativeDatabase.memory());
      final AppDatabase targetDb = AppDatabase(NativeDatabase.memory());
      addTearDown(sourceDb.close);
      addTearDown(targetDb.close);

      await sourceDb.foodDao.insertCustomFood(
        food: FoodsCompanion.insert(
          nameEn: 'Chia Seeds Lab',
          nameEs: 'Semillas de Chía',
          category: 'fat',
          caloriesPer100g: 486,
          proteinPer100g: 16.5,
          carbsPer100g: 42.1,
          fatsPer100g: 30.7,
          magnesiumMg: const Value<double?>(335.0),
          zincMg: const Value<double?>(4.6),
          omega3Grams: const Value<double?>(17.8),
          isCustom: const Value<bool>(true),
        ),
      );
      await sourceDb.biomarkerDao.addBiomarker(
        BiomarkersCompanion.insert(
          type: 'ferritin',
          name: 'Ferritin',
          value: 68.0,
          unit: 'ng/mL',
          referenceMin: const Value<double?>(30.0),
          referenceMax: const Value<double?>(300.0),
          measuredAt: '2026-12-18',
          notes: const Value<String?>('Fasting draw'),
        ),
      );

      final String exported = await BackupService(sourceDb).exportToJson();
      await BackupService(targetDb).importFromJson(exported);

      final List<Biomarker> restoredLabs =
          await targetDb.biomarkerDao.getAllBiomarkers();
      expect(restoredLabs, hasLength(1));
      expect(restoredLabs.first.name, equals('Ferritin'));
      expect(restoredLabs.first.value, equals(68.0));
      expect(restoredLabs.first.notes, equals('Fasting draw'));

      final List<Food> restoredChia =
          await targetDb.foodDao.searchFoods('Chia Seeds Lab', customOnly: true);
      expect(restoredChia, hasLength(1));
      expect(restoredChia.first.magnesiumMg, equals(335.0));
      expect(restoredChia.first.omega3Grams, equals(17.8));

      // Verify legacy backup JSON without "biomarkers" still imports cleanly.
      final Map<String, dynamic> legacyMap =
          jsonDecode(exported) as Map<String, dynamic>;
      legacyMap.remove('biomarkers');
      await BackupService(targetDb).importFromJson(jsonEncode(legacyMap));
      expect(await targetDb.biomarkerDao.getAllBiomarkers(), isEmpty);
    });
  });

  group('Advanced micronutrients scaling & Biomarkers UI', () {
    test('ScaledNutritionFacts scales nullable Vitamin B12, Magnesium, Zinc, and Omega-3', () {
      const Food salmon = Food(
        id: 1,
        nameEn: 'Salmon',
        nameEs: 'Salmón',
        brand: null,
        category: 'protein',
        barcode: null,
        caloriesPer100g: 208,
        proteinPer100g: 20.4,
        carbsPer100g: 0,
        fatsPer100g: 13.4,
        fiberPer100g: 0,
        sodiumMgPer100g: 59,
        sugarPer100g: 0,
        saturatedFatPer100g: 3.1,
        transFatGrams: 0,
        cholesterolMg: 55,
        addedSugarGrams: 0,
        vitaminDMcg: 13.1,
        calciumMg: 9,
        ironMg: 0.3,
        potassiumMg: 363,
        vitaminB12Mcg: 3.2,
        magnesiumMg: 29.0,
        zincMg: 0.6,
        omega3Grams: 2.3,
        rawToCookedRatio: 1.0,
        isCustom: false,
      );

      final ScaledNutritionFacts scaled =
          ScaledNutritionFacts.fromFood(salmon, 150.0);
      expect(scaled.hasAdvancedMicronutrients, isTrue);
      expect(scaled.vitaminB12Mcg, closeTo(4.8, 0.01));
      expect(scaled.vitaminB12Dv, equals(200));
      expect(scaled.magnesiumMg, closeTo(43.5, 0.01));
      expect(scaled.zincMg, closeTo(0.9, 0.01));
      expect(scaled.omega3Grams, closeTo(3.45, 0.01));
    });

    testWidgets('BiomarkersSummaryCard renders latest status badges (Low / In range / High)', (WidgetTester tester) async {
      final List<Biomarker> items = <Biomarker>[
        Biomarker(
          id: 1,
          type: 'vitamin_d',
          name: 'Vitamin D (25-OH)',
          value: 22.0,
          unit: 'ng/mL',
          referenceMin: 30,
          referenceMax: 100,
          measuredAt: '2026-12-20',
          notes: null,
          createdAt: DateTime(2026, 12, 20),
        ),
        Biomarker(
          id: 2,
          type: 'fasting_glucose',
          name: 'Fasting Glucose',
          value: 86.0,
          unit: 'mg/dL',
          referenceMin: 70,
          referenceMax: 99,
          measuredAt: '2026-12-20',
          notes: null,
          createdAt: DateTime(2026, 12, 20),
        ),
        Biomarker(
          id: 3,
          type: 'ldl',
          name: 'LDL Cholesterol',
          value: 135.0,
          unit: 'mg/dL',
          referenceMin: null,
          referenceMax: 100,
          measuredAt: '2026-12-20',
          notes: null,
          createdAt: DateTime(2026, 12, 20),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BiomarkersSummaryCard(
              biomarkers: items,
              onOpenBiomarkers: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Clinical Biomarkers'), findsOneWidget);
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('In range'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);
      expect(find.text('Manage & compare'), findsOneWidget);
    });

    testWidgets('BiomarkersScreen displays chart, adds a lab result, and persists to Drift', (WidgetTester tester) async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await db.customSelect('SELECT 1').get();
      });
      addTearDown(() async {
        await tester.runAsync(db.close);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            biomarkerNutritionLogsProvider.overrideWith(
              (Ref ref) => Stream<List<DailyLogWithFood>>.value(
                const <DailyLogWithFood>[],
              ),
            ),
            weightHistoryProvider.overrideWith(
              (Ref ref) => Stream<List<WeightLog>>.value(const <WeightLog>[]),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const BiomarkersScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Open Add Lab Result bottom sheet.
      await tester.tap(find.text('Add lab result'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 100));

      // Default preset is Fasting Glucose (70-99 mg/dL). Enter 112 -> High.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Result value'),
        '112',
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.ensureVisible(find.text('Save'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Save'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final List<Biomarker> saved = await tester.runAsync(
            () => db.biomarkerDao.getAllBiomarkers(),
          ) ??
          <Biomarker>[];
      expect(saved, hasLength(1));
      expect(saved.first.type, equals('fasting_glucose'));
      expect(saved.first.value, equals(112.0));
      expect(find.text('Biomarker vs. Nutrition / Weight'), findsOneWidget);
      expect(find.text('112 mg/dL'), findsOneWidget);
      expect(find.text('High'), findsAtLeastNWidgets(1));

      // Unmount ProviderScope so Drift stream subscriptions cancel before db.close().
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
