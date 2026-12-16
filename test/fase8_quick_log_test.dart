import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/quick_add_macros_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

const Food _cookedWhiteRice = Food(
  id: 101,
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

const Food _cookedChickenBreast = Food(
  id: 102,
  nameEn: 'Chicken Breast (cooked)',
  nameEs: 'Pechuga de pollo (cocida)',
  category: 'protein',
  caloriesPer100g: 165.0,
  proteinPer100g: 31.0,
  carbsPer100g: 0.0,
  fatsPer100g: 3.6,
  fiberPer100g: 0.0,
  sodiumMgPer100g: 74.0,
  sugarPer100g: 0.0,
  saturatedFatPer100g: 1.0,
  transFatGrams: 0.0,
  cholesterolMg: 0.0,
  addedSugarGrams: 0.0,
  vitaminDMcg: 0.0,
  calciumMg: 0.0,
  ironMg: 0.0,
  potassiumMg: 0.0,
  rawToCookedRatio: 0.75,
  isCustom: false,
);

const Food _uncookedPasta = Food(
  id: 103,
  nameEn: 'Doria Spaghetti Pasta (uncooked)',
  nameEs: 'Pasta Espagueti Doria (cruda)',
  brand: 'Doria',
  category: 'carb',
  caloriesPer100g: 355.0,
  proteinPer100g: 12.0,
  carbsPer100g: 73.0,
  fatsPer100g: 1.5,
  fiberPer100g: 3.0,
  sodiumMgPer100g: 5.0,
  sugarPer100g: 2.0,
  saturatedFatPer100g: 0.3,
  transFatGrams: 0.0,
  cholesterolMg: 0.0,
  addedSugarGrams: 0.0,
  vitaminDMcg: 0.0,
  calciumMg: 0.0,
  ironMg: 0.0,
  potassiumMg: 0.0,
  rawToCookedRatio: 2.2,
  isCustom: false,
);

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('en')}) {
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

  group('Quick Add macros & transactional copy in DailyLogDao', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'addQuickMacroLog auto-calculates calories from P*4 + C*4 + F*9, respects explicit override, and does not pollute Foods',
      () async {
        final int initialFoodsCount = (await db.foodDao.searchFoods('')).length;

        // Auto-calculated: 30*4 + 45*4 + 12*9 = 120 + 180 + 108 = 408 kcal
        final int autoId = await db.dailyLogDao.addQuickMacroLog(
          logDate: '2026-12-15',
          mealType: 'lunch',
          titleEn: 'Restaurant lunch',
          titleEs: 'Almuerzo restaurante',
          proteinGrams: 30.0,
          carbsGrams: 45.0,
          fatsGrams: 12.0,
          sodiumMg: 620.0,
        );

        // Explicit calories override
        final int explicitId = await db.dailyLogDao.addQuickMacroLog(
          logDate: '2026-12-15',
          mealType: 'snack',
          titleEn: 'Protein cookie',
          titleEs: 'Galleta proteica',
          calories: 250.0,
          proteinGrams: 16.0,
          carbsGrams: 24.0,
          fatsGrams: 9.0,
        );

        expect(
          (await db.foodDao.searchFoods('')).length,
          equals(initialFoodsCount),
        );

        final List<DailyLogWithFood> logs =
            await db.dailyLogDao.watchLogsForDate('2026-12-15').first;
        expect(logs, hasLength(2));

        final DailyLogWithFood autoEntry =
            logs.firstWhere((DailyLogWithFood e) => e.log.id == autoId);
        expect(autoEntry.isQuickAdd, isTrue);
        expect(autoEntry.food, isNull);
        expect(autoEntry.log.foodId, isNull);
        expect(autoEntry.calories, closeTo(408.0, 0.001));
        expect(autoEntry.protein, closeTo(30.0, 0.001));
        expect(autoEntry.carbs, closeTo(45.0, 0.001));
        expect(autoEntry.fats, closeTo(12.0, 0.001));
        expect(autoEntry.sodiumMg, closeTo(620.0, 0.001));

        final DailyLogWithFood explicitEntry =
            logs.firstWhere((DailyLogWithFood e) => e.log.id == explicitId);
        expect(explicitEntry.isQuickAdd, isTrue);
        expect(explicitEntry.calories, closeTo(250.0, 0.001));

        // Verify dashboard summary aggregates Quick Add entries accurately.
        final DailyDashboardSummary summary = buildDailyDashboardSummary(
          dateIso: '2026-12-15',
          profile: null,
          logs: logs,
        );
        expect(summary.consumed.calories, closeTo(658.0, 0.001));
        expect(summary.consumed.proteinGrams, closeTo(46.0, 0.001));
        expect(summary.consumed.sodiumMg, closeTo(620.0, 0.001));
        expect(
          summary.meals[MealType.lunch]!.items.first.localizedName('es'),
          equals('Almuerzo restaurante'),
        );
      },
    );

    test(
      'copyMealFromDate and copyFullDayFromDate copy both catalog and Quick Add logs transactionally',
      () async {
        final Food egg = (await db.foodDao.searchFoods('whole egg')).first;

        // Seed source date 2026-12-14 with breakfast (catalog) + lunch (quick add).
        await db.dailyLogDao.addLog(
          DailyLogsCompanion.insert(
            logDate: '2026-12-14',
            mealType: 'breakfast',
            foodId: Value<int?>(egg.id),
            quantity: 2.0,
            unitLabelEn: '1 large egg',
            unitLabelEs: '1 huevo grande',
            totalGrams: 120.0,
          ),
        );
        await db.dailyLogDao.addQuickMacroLog(
          logDate: '2026-12-14',
          mealType: 'lunch',
          titleEn: 'Corrientazo',
          titleEs: 'Almuerzo ejecutivo',
          proteinGrams: 35.0,
          carbsGrams: 60.0,
          fatsGrams: 15.0,
        );

        // 1. Copy only breakfast to 2026-12-15.
        final int mealCopied = await db.dailyLogDao.copyMealFromDate(
          '2026-12-14',
          '2026-12-15',
          'breakfast',
        );
        expect(mealCopied, equals(1));

        final List<DailyLogWithFood> dec15 =
            await db.dailyLogDao.watchLogsForDate('2026-12-15').first;
        expect(dec15, hasLength(1));
        expect(dec15.first.log.mealType, equals('breakfast'));
        expect(dec15.first.food!.id, equals(egg.id));
        expect(dec15.first.log.totalGrams, equals(120.0));

        // 2. Copy full day from 2026-12-14 to 2026-12-16.
        final int dayCopied = await db.dailyLogDao.copyFullDayFromDate(
          '2026-12-14',
          '2026-12-16',
        );
        expect(dayCopied, equals(2));

        final List<DailyLogWithFood> dec16 =
            await db.dailyLogDao.watchLogsForDate('2026-12-16').first;
        expect(dec16, hasLength(2));
        expect(
          dec16.any((DailyLogWithFood e) => !e.isQuickAdd && e.food!.id == egg.id),
          isTrue,
        );
        expect(
          dec16.any(
            (DailyLogWithFood e) =>
                e.isQuickAdd &&
                e.log.customTitleEs == 'Almuerzo ejecutivo' &&
                e.calories == 515.0,
          ),
          isTrue,
        );

        // 3. Copying from an empty date returns 0 cleanly.
        expect(
          await db.dailyLogDao.copyFullDayFromDate('2026-12-01', '2026-12-17'),
          equals(0),
        );

        // 4. Source date remains intact.
        expect(
          await db.dailyLogDao.watchLogsForDate('2026-12-14').first,
          hasLength(2),
        );
      },
    );

    test('BackupService preserves Quick Add logs across JSON export/import',
        () async {
      await db.dailyLogDao.addQuickMacroLog(
        logDate: '2026-12-15',
        mealType: 'dinner',
        titleEn: 'Sushi platter',
        titleEs: 'Bandeja de sushi',
        proteinGrams: 28.0,
        carbsGrams: 75.0,
        fatsGrams: 10.0,
        sodiumMg: 950.0,
      );

      final String exported = await BackupService(db).exportToJson();
      final AppDatabase targetDb = AppDatabase(NativeDatabase.memory());
      addTearDown(targetDb.close);

      await BackupService(targetDb).importFromJson(exported);
      final List<DailyLogWithFood> restored =
          await targetDb.dailyLogDao.watchLogsForDate('2026-12-15').first;
      expect(restored, hasLength(1));
      expect(restored.first.isQuickAdd, isTrue);
      expect(restored.first.log.customTitleEs, equals('Bandeja de sushi'));
      expect(restored.first.calories, closeTo(502.0, 0.001));
      expect(restored.first.sodiumMg, closeTo(950.0, 0.001));
    });
  });

  group('Raw vs. Cooked converter (FoodPortionCalculator)', () {
    test('converts raw weighed grams to cooked nutritional equivalent for cooked-stored foods',
        () {
      expect(
        FoodPortionCalculator.supportsPreparationToggle(_cookedWhiteRice),
        isTrue,
      );
      expect(
        FoodPortionCalculator.defaultPreparationState(_cookedWhiteRice),
        equals(PreparationState.cooked),
      );

      // 100 g raw rice -> 250 g cooked rice (ratio 2.5) -> 325 kcal, 70.5 g carbs
      final PortionNutritionPreview rawRice =
          FoodPortionCalculator.calculatePortion(
        food: _cookedWhiteRice,
        quantity: 100.0,
        gramsEquivalent: 1.0,
        preparationState: PreparationState.raw,
      );
      expect(rawRice.enteredGrams, closeTo(100.0, 0.001));
      expect(rawRice.totalGrams, closeTo(250.0, 0.001));
      expect(rawRice.wasConverted, isTrue);
      expect(rawRice.calories, closeTo(325.0, 0.001));
      expect(rawRice.carbsGrams, closeTo(70.5, 0.001));

      // 100 g raw chicken breast -> 75 g cooked chicken (ratio 0.75) -> 123.75 kcal, 23.25 g protein
      final PortionNutritionPreview rawChicken =
          FoodPortionCalculator.calculatePortion(
        food: _cookedChickenBreast,
        quantity: 100.0,
        gramsEquivalent: 1.0,
        preparationState: PreparationState.raw,
      );
      expect(rawChicken.totalGrams, closeTo(75.0, 0.001));
      expect(rawChicken.calories, closeTo(123.75, 0.001));
      expect(rawChicken.proteinGrams, closeTo(23.25, 0.001));
    });

    test('converts cooked weighed grams to raw nutritional equivalent for uncooked-stored foods',
        () {
      expect(
        FoodPortionCalculator.defaultPreparationState(_uncookedPasta),
        equals(PreparationState.raw),
      );

      // 220 g cooked pasta -> 100 g uncooked pasta (ratio 2.2) -> 355 kcal
      final PortionNutritionPreview cookedPasta =
          FoodPortionCalculator.calculatePortion(
        food: _uncookedPasta,
        quantity: 220.0,
        gramsEquivalent: 1.0,
        preparationState: PreparationState.cooked,
      );
      expect(cookedPasta.enteredGrams, closeTo(220.0, 0.001));
      expect(cookedPasta.totalGrams, closeTo(100.0, 0.001));
      expect(cookedPasta.wasConverted, isTrue);
      expect(cookedPasta.calories, closeTo(355.0, 0.001));
      expect(cookedPasta.carbsGrams, closeTo(73.0, 0.001));
    });
  });

  group('Phase 8 widgets', () {
    testWidgets(
      'PortionSelectorSheet shows Raw/Cooked SegmentedButton and logs converted nutritional grams',
      (WidgetTester tester) async {
        DailyLogsCompanion? savedEntry;

        await tester.pumpWidget(
          _wrapWithApp(
            PortionSelectorSheet(
              food: _cookedWhiteRice,
              mealType: MealType.lunch,
              dateIso: '2026-12-15',
              initialUnits: const <FoodUnit>[],
              onConfirmLog: (DailyLogsCompanion entry) async {
                savedEntry = entry;
              },
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        // Default: 1 x 100 g Cooked -> 130 kcal
        expect(find.text('Crudo'), findsOneWidget);
        expect(find.text('Cocido'), findsOneWidget);
        expect(find.text('130 kcal'), findsOneWidget);

        // Toggle to Crudo -> 100 g raw = 250 g cooked equivalent = 325 kcal
        await tester.tap(find.text('Crudo'));
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Equivalente nutricional: 250 g'), findsOneWidget);
        expect(find.text('325 kcal'), findsOneWidget);

        final Finder addButton = find.text('Agregar a comida');
        await tester.ensureVisible(addButton);
        await tester.tap(addButton);
        await tester.pump(const Duration(milliseconds: 50));

        expect(savedEntry, isNotNull);
        expect(savedEntry!.totalGrams.value, closeTo(250.0, 0.001));
        expect(savedEntry!.unitLabelEs.value, contains('Crudo'));
      },
    );

    testWidgets(
      'QuickAddMacrosSheet auto-calculates calories from P/C/F and emits payload',
      (WidgetTester tester) async {
        QuickAddMacroPayload? captured;

        await tester.pumpWidget(
          _wrapWithApp(
            QuickAddMacrosSheet(
              mealType: MealType.dinner,
              dateIso: '2026-12-15',
              onSaveQuickAdd: (QuickAddMacroPayload payload) async {
                captured = payload;
              },
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Nombre o descripción (opcional)',
          ),
          'Cena fuera',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Proteína (g)'),
          '40',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Carbohidratos (g)'),
          '50',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Grasas (g)'),
          '10',
        );
        await tester.pump(const Duration(milliseconds: 50));

        // 40*4 + 50*4 + 10*9 = 160 + 200 + 90 = 450 kcal
        expect(find.text('450 kcal'), findsOneWidget);

        final Finder addButton = find.text('Agregar a comida');
        await tester.ensureVisible(addButton);
        await tester.tap(addButton);
        await tester.pump(const Duration(milliseconds: 50));

        expect(captured, isNotNull);
        expect(captured!.titleEs, equals('Cena fuera'));
        expect(captured!.calories, closeTo(450.0, 0.001));
        expect(captured!.proteinGrams, closeTo(40.0, 0.001));
        expect(captured!.carbsGrams, closeTo(50.0, 0.001));
        expect(captured!.fatsGrams, closeTo(10.0, 0.001));
      },
    );
  });

  group('Schema v3 -> v4 migration', () {
    test(
      'upgrades v3 database preserving existing daily_logs, adding raw_to_cooked_ratio, and enabling nullable food_id Quick Add',
      () async {
        final AppDatabase migratedDb = AppDatabase(
          NativeDatabase.memory(
            setup: (rawDb) {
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
                  updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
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
                  is_custom INTEGER NOT NULL DEFAULT 0
                );
              ''');
              rawDb.execute('''
                CREATE TABLE food_units (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  food_id INTEGER NOT NULL,
                  unit_name_en TEXT NOT NULL,
                  unit_name_es TEXT NOT NULL,
                  grams_equivalent REAL NOT NULL,
                  FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE
                );
              ''');
              rawDb.execute('''
                CREATE TABLE daily_logs (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  log_date TEXT NOT NULL,
                  meal_type TEXT NOT NULL,
                  food_id INTEGER NOT NULL,
                  quantity REAL NOT NULL,
                  unit_label_en TEXT NOT NULL,
                  unit_label_es TEXT NOT NULL,
                  total_grams REAL NOT NULL,
                  created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
                  FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE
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
                  created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
                );
              ''');
              rawDb.execute('''
                CREATE TABLE recipes (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  name_en TEXT NOT NULL,
                  name_es TEXT NOT NULL,
                  servings REAL NOT NULL DEFAULT 1.0,
                  created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
                );
              ''');
              rawDb.execute('''
                CREATE TABLE recipe_items (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  recipe_id INTEGER NOT NULL,
                  food_id INTEGER NOT NULL,
                  quantity REAL NOT NULL,
                  unit_label_en TEXT NOT NULL,
                  unit_label_es TEXT NOT NULL,
                  total_grams REAL NOT NULL,
                  FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE,
                  FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE
                );
              ''');
              rawDb.execute('''
                INSERT INTO foods (
                  id, name_en, name_es, category, calories_per100g,
                  protein_per100g, carbs_per100g, fats_per100g, is_custom
                ) VALUES (
                  1, 'Legacy Chicken', 'Pollo legado', 'protein',
                  165.0, 31.0, 0.0, 3.6, 1
                );
              ''');
              rawDb.execute('''
                INSERT INTO daily_logs (
                  log_date, meal_type, food_id, quantity,
                  unit_label_en, unit_label_es, total_grams
                ) VALUES (
                  '2026-12-10', 'lunch', 1, 150.0, '1 g', '1 g', 150.0
                );
              ''');
              rawDb.execute('PRAGMA user_version = 3;');
            },
          ),
        );
        addTearDown(migratedDb.close);

        // Existing v3 food survived with default rawToCookedRatio = 1.0.
        final List<Food> legacy =
            await migratedDb.foodDao.searchFoods('legacy chicken');
        expect(legacy, hasLength(1));
        expect(legacy.first.rawToCookedRatio, equals(1.0));

        // Existing v3 daily_log survived intact.
        final List<DailyLogWithFood> existingLogs =
            await migratedDb.dailyLogDao.watchLogsForDate('2026-12-10').first;
        expect(existingLogs, hasLength(1));
        expect(existingLogs.first.food!.nameEn, equals('Legacy Chicken'));
        expect(existingLogs.first.calories, closeTo(247.5, 0.01));

        // New Quick Add log (food_id = NULL) works seamlessly after v3 -> v4 upgrade.
        await migratedDb.dailyLogDao.addQuickMacroLog(
          logDate: '2026-12-10',
          mealType: 'snack',
          titleEn: 'Post-workout shake',
          titleEs: 'Batido post-entreno',
          proteinGrams: 25.0,
          carbsGrams: 10.0,
          fatsGrams: 2.0,
        );
        final List<DailyLogWithFood> updatedLogs =
            await migratedDb.dailyLogDao.watchLogsForDate('2026-12-10').first;
        expect(updatedLogs, hasLength(2));
        expect(
          updatedLogs.any(
            (DailyLogWithFood e) =>
                e.isQuickAdd && e.calories == 158.0,
          ),
          isTrue,
        );
      },
    );
  });
}
