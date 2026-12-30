import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

void main() {
  group('Drift full schema migration chain -> v12', () {
    test(
      'migrates legacy v1 database through manual daily_logs v4 rebuild all the way to v11 with zero data loss',
      () async {
        final AppDatabase db = AppDatabase(
          NativeDatabase.memory(
            setup: (dynamic rawDb) {
              rawDb.execute('PRAGMA user_version = 1;');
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
                  updated_at INTEGER NOT NULL
                );
              ''');
              rawDb.execute('''
                CREATE TABLE foods (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  name_en TEXT NOT NULL,
                  name_es TEXT NOT NULL,
                  brand TEXT NULL,
                  category TEXT NOT NULL,
                  calories_per100g REAL NOT NULL,
                  protein_per100g REAL NOT NULL,
                  carbs_per100g REAL NOT NULL,
                  fats_per100g REAL NOT NULL,
                  fiber_per100g REAL NOT NULL DEFAULT 0.0,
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
                  created_at INTEGER NOT NULL,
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

              // Seed real v1 user records across all 5 legacy tables.
              rawDb.execute('''
                INSERT INTO user_profiles (
                  age, sex, height_cm, current_weight_kg, target_weight_kg,
                  activity_level, goal, daily_calories, protein_grams,
                  carbs_grams, fats_grams, updated_at
                ) VALUES (
                  29, 'male', 180.0, 80.0, 74.0, 'moderate', 'lose',
                  2200.0, 160.0, 240.0, 65.0, 1700000000
                );
              ''');
              rawDb.execute('''
                INSERT INTO foods (
                  id, name_en, name_es, brand, category,
                  calories_per100g, protein_per100g, carbs_per100g,
                  fats_per100g, fiber_per100g, is_custom
                ) VALUES (
                  1, 'Legacy Chicken Breast', 'Pechuga Antigua', NULL, 'protein',
                  165.0, 31.0, 0.0, 3.6, 0.0, 1
                );
              ''');
              rawDb.execute('''
                INSERT INTO food_units (
                  food_id, unit_name_en, unit_name_es, grams_equivalent
                ) VALUES (1, '1 fillet', '1 filete', 150.0);
              ''');
              rawDb.execute('''
                INSERT INTO daily_logs (
                  log_date, meal_type, food_id, quantity,
                  unit_label_en, unit_label_es, total_grams, created_at
                ) VALUES (
                  '2026-01-15', 'lunch', 1, 1.0,
                  '1 fillet', '1 filete', 150.0, 1700000500
                );
              ''');
              rawDb.execute('''
                INSERT INTO weight_logs (log_date, weight_kg, note)
                VALUES ('2026-01-15', 80.0, 'Starting weight');
              ''');
            },
          ),
        );
        addTearDown(db.close);

        // 1. Legacy UserProfile preserved and v2 water goal computed (80 * 35 = 2800 ml).
        final UserProfile? profile = await db.userProfileDao.getProfile();
        expect(profile, isNotNull);
        expect(profile!.age, equals(29));
        expect(profile.dailyWaterGoalMl, equals(2800));
        expect(profile.dailySodiumLimitMg, equals(2300.0));
        expect(profile.trainingDaysMask, equals('1,3,5'));

        // 2. Legacy Food preserved with nullable v11 micronutrients defaulting to null.
        final List<Food> legacyFoods =
            await db.foodDao.searchFoods('Legacy Chicken Breast', customOnly: true);
        expect(legacyFoods, hasLength(1));
        expect(legacyFoods.first.rawToCookedRatio, equals(1.0));
        expect(legacyFoods.first.vitaminB12Mcg, isNull);
        expect(legacyFoods.first.omega3Grams, isNull);

        // 3. Legacy DailyLog survived v4 manual table rebuild & v10 quick_fiber column.
        final List<DailyLogWithFood> legacyLogs =
            await db.dailyLogDao.watchLogsForDate('2026-01-15').first;
        expect(legacyLogs, hasLength(1));
        expect(legacyLogs.first.food!.nameEn, equals('Legacy Chicken Breast'));
        expect(legacyLogs.first.log.totalGrams, equals(150.0));
        expect(legacyLogs.first.calories, closeTo(247.5, 0.1));

        // 4. Verify new v4/v8/v9/v10/v11 tables & columns work immediately post-upgrade.
        await db.dailyLogDao.addQuickMacroLog(
          logDate: '2026-01-15',
          mealType: 'dinner',
          titleEn: 'Post-Migration Quick Log',
          titleEs: 'Entrada Rápida',
          calories: 320,
          proteinGrams: 25,
          carbsGrams: 30,
          fatsGrams: 11,
          fiberGrams: 5.5,
        );
        final List<DailyLogWithFood> allLogs =
            await db.dailyLogDao.watchLogsForDate('2026-01-15').first;
        expect(allLogs, hasLength(2));
        expect(allLogs[1].isQuickAdd, isTrue);
        expect(allLogs[1].fiber, closeTo(5.5, 0.01));

        await db.waterLogDao.addWater(date: '2026-01-15', amountMl: 500);
        await db.mealGoalDao.upsertMealGoal(
          mealType: MealType.lunch,
          targetCalories: 700,
          minProteinGrams: 45,
        );
        await db.biomarkerDao.addBiomarker(
          BiomarkersCompanion.insert(
            type: 'fasting_glucose',
            name: 'Fasting Glucose',
            value: 89.0,
            unit: 'mg/dL',
            referenceMin: const Value<double?>(70.0),
            referenceMax: const Value<double?>(99.0),
            measuredAt: '2026-01-15',
          ),
        );

        expect(await db.biomarkerDao.getAllBiomarkers(), hasLength(1));
        expect(await db.weightLogDao.watchWeightHistory().first, hasLength(1));

        // 5. SQLite schema & foreign key integrity checks must pass cleanly.
        final List<QueryRow> integrity =
            await db.customSelect('PRAGMA integrity_check').get();
        expect(integrity.first.data.values.first, equals('ok'));

        final List<QueryRow> fkViolations =
            await db.customSelect('PRAGMA foreign_key_check').get();
        expect(fkViolations, isEmpty);
      },
    );

    test(
      'migrates v3 database (with recipes & non-nullable daily_logs.food_id) to v11 cleanly',
      () async {
        final AppDatabase db = AppDatabase(
          NativeDatabase.memory(
            setup: (dynamic rawDb) {
              rawDb.execute('PRAGMA user_version = 3;');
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
                  food_id INTEGER NOT NULL,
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
                  created_at INTEGER NOT NULL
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
                  total_grams REAL NOT NULL
                );
              ''');

              rawDb.execute('''
                INSERT INTO foods (
                  id, name_en, name_es, category,
                  calories_per100g, protein_per100g, carbs_per100g, fats_per100g, is_custom
                ) VALUES (1, 'V3 Oats', 'Avena V3', 'carb', 380, 13, 66, 7, 1);
              ''');
              rawDb.execute('''
                INSERT INTO recipes (id, name_en, name_es, servings, created_at)
                VALUES (1, 'Protein Bowl', 'Bowl Proteico', 2.0, 1700001000);
              ''');
              rawDb.execute('''
                INSERT INTO recipe_items (
                  recipe_id, food_id, quantity, unit_label_en, unit_label_es, total_grams
                ) VALUES (1, 1, 1.0, '100 g', '100 g', 100.0);
              ''');
              rawDb.execute('''
                INSERT INTO daily_logs (
                  log_date, meal_type, food_id, quantity,
                  unit_label_en, unit_label_es, total_grams, created_at
                ) VALUES ('2026-02-01', 'breakfast', 1, 1.0, '100 g', '100 g', 100.0, 1700002000);
              ''');
            },
          ),
        );
        addTearDown(db.close);

        // Existing v3 recipe gained total_cooked_weight_grams (nullable) in v6.
        final List<Recipe> recipes = await db.select(db.recipes).get();
        expect(recipes, hasLength(1));
        expect(recipes.first.nameEn, equals('Protein Bowl'));
        expect(recipes.first.totalCookedWeightGrams, isNull);

        // Existing v3 daily_logs entry preserved across v4 rebuild + v10 quick_fiber.
        final List<DailyLogWithFood> logs =
            await db.dailyLogDao.watchLogsForDate('2026-02-01').first;
        expect(logs, hasLength(1));
        expect(logs.first.food!.nameEn, equals('V3 Oats'));

        final List<QueryRow> integrity =
            await db.customSelect('PRAGMA integrity_check').get();
        expect(integrity.first.data.values.first, equals('ok'));
      },
    );

    test(
      'migrates v11 database to v12 adding nullable Foods.source without data loss',
      () async {
        final AppDatabase db = AppDatabase(
          NativeDatabase.memory(
            setup: (dynamic rawDb) {
              rawDb.execute('PRAGMA user_version = 11;');
              rawDb.execute('''
                CREATE TABLE foods (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  name_en TEXT NOT NULL,
                  name_es TEXT NOT NULL,
                  brand TEXT NULL,
                  category TEXT NOT NULL,
                  barcode TEXT NULL,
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
                  vitamin_b12_mcg REAL NULL,
                  magnesium_mg REAL NULL,
                  zinc_mg REAL NULL,
                  omega3_grams REAL NULL,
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
                  grams_equivalent REAL NOT NULL,
                  FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE
                );
              ''');
              rawDb.execute('''
                INSERT INTO foods (
                  id, name_en, name_es, category,
                  calories_per100g, protein_per100g, carbs_per100g, fats_per100g, is_custom
                ) VALUES (1, 'Legacy V11 Yogurt', 'Yogur V11', 'protein', 95, 10, 4, 3.5, 1);
              ''');
            },
          ),
        );
        addTearDown(db.close);

        final Food legacyFood = await (db.select(db.foods)
              ..where(($FoodsTable t) => t.id.equals(1)))
            .getSingle();
        expect(legacyFood.nameEn, equals('Legacy V11 Yogurt'));
        expect(legacyFood.source, isNull);

        final int newFoodId = await db.into(db.foods).insert(
              FoodsCompanion.insert(
                nameEn: 'ChefLab Ajiaco',
                nameEs: 'Ajiaco ChefLab',
                category: 'complete_meals',
                caloriesPer100g: 120.0,
                proteinPer100g: 8.5,
                carbsPer100g: 14.0,
                fatsPer100g: 3.2,
                source: const Value<String?>('cheflab'),
                isCustom: const Value<bool>(true),
              ),
            );
        final Food inserted = await (db.select(db.foods)
              ..where(($FoodsTable t) => t.id.equals(newFoodId)))
            .getSingle();
        expect(inserted.source, equals('cheflab'));

        final List<QueryRow> integrity =
            await db.customSelect('PRAGMA integrity_check').get();
        expect(integrity.first.data.values.first, equals('ok'));
      },
    );

    test(
      'migrates v12 database to v13 making optional nutrients nullable and repairing seeded ICBF rows including A011',
      () async {
        final AppDatabase db = AppDatabase(
          NativeDatabase.memory(
            setup: (dynamic rawDb) {
              rawDb.execute('PRAGMA user_version = 12;');
              rawDb.execute('''
                CREATE TABLE foods (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  name_en TEXT NOT NULL,
                  name_es TEXT NOT NULL,
                  brand TEXT NULL,
                  category TEXT NOT NULL,
                  barcode TEXT NULL,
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
                  vitamin_b12_mcg REAL NULL,
                  magnesium_mg REAL NULL,
                  zinc_mg REAL NULL,
                  omega3_grams REAL NULL,
                  raw_to_cooked_ratio REAL NOT NULL DEFAULT 1.0,
                  source TEXT NULL,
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
                  created_at INTEGER NOT NULL,
                  FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE
                );
              ''');

              // Seed pre-v13 ICBF rows with false 0.0s (A002) and A011 dry-grain erratum (370 kcal).
              rawDb.execute('''
                INSERT INTO foods (
                  id, name_en, name_es, category,
                  calories_per100g, protein_per100g, carbs_per100g, fats_per100g,
                  fiber_per100g, sodium_mg_per100g, saturated_fat_per100g,
                  cholesterol_mg, calcium_mg, iron_mg, potassium_mg,
                  source, is_custom
                ) VALUES (
                  10,
                  'Almojábana, bogotana, horneada',
                  'Almojábana, bogotana, horneada',
                  'carb',
                  285.0, 13.0, 30.6, 12.3,
                  0.0, 0.0, 0.0,
                  0.0, 320.0, 2.2, 0.0,
                  'icbf_official', 0
                );
              ''');
              rawDb.execute('''
                INSERT INTO foods (
                  id, name_en, name_es, category,
                  calories_per100g, protein_per100g, carbs_per100g, fats_per100g,
                  fiber_per100g, sodium_mg_per100g, saturated_fat_per100g,
                  cholesterol_mg, calcium_mg, iron_mg, potassium_mg,
                  source, is_custom
                ) VALUES (
                  11,
                  'Arroz integral, cocido, sin sal',
                  'Arroz integral, cocido, sin sal',
                  'carb',
                  370.0, 7.5, 77.3, 2.6,
                  3.6, 4.0, 0.5,
                  0.0, 28.0, 1.8, 268.0,
                  'icbf_official', 0
                );
              ''');
              rawDb.execute('''
                INSERT INTO foods (
                  id, name_en, name_es, category,
                  calories_per100g, protein_per100g, carbs_per100g, fats_per100g,
                  fiber_per100g, sodium_mg_per100g, source, is_custom
                ) VALUES (
                  12, 'Custom Shake', 'Batido Custom', 'protein',
                  150.0, 25.0, 5.0, 3.0, 2.0, 80.0, 'user', 1
                );
              ''');
              rawDb.execute('''
                INSERT INTO daily_logs (
                  log_date, meal_type, food_id, quantity,
                  unit_label_en, unit_label_es, total_grams, created_at
                ) VALUES ('2026-12-20', 'breakfast', 10, 1.0, '100 g', '100 g', 100.0, 1700003000);
              ''');
            },
          ),
        );
        addTearDown(db.close);

        // 1. Pre-existing A002 row kept its exact ID (no duplicate) and false
        // 0.0 values were repaired to true SQL NULLs while calcium/iron stayed intact.
        final List<Food> almojabanas = await (db.select(db.foods)
              ..where(
                ($FoodsTable t) =>
                    t.nameEs.equals('Almojábana, bogotana, horneada'),
              ))
            .get();
        expect(almojabanas, hasLength(1));
        final Food a002 = almojabanas.first;
        expect(a002.id, equals(10));
        expect(a002.fiberPer100g, isNull);
        expect(a002.sodiumMgPer100g, isNull);
        expect(a002.saturatedFatPer100g, isNull);
        expect(a002.cholesterolMg, isNull);
        expect(a002.potassiumMg, isNull);
        expect(a002.calciumMg, closeTo(320.0, 0.01));
        expect(a002.ironMg, closeTo(2.2, 0.01));

        // 2. Pre-existing A011 row repaired in place from 370 kcal -> 123 kcal
        // and marked as icbf_estimated rather than unaltered icbf_official.
        final List<Food> brownRiceRows = await (db.select(db.foods)
              ..where(
                ($FoodsTable t) =>
                    t.nameEs.equals('Arroz integral, cocido, sin sal'),
              ))
            .get();
        expect(brownRiceRows, hasLength(1));
        final Food a011 = brownRiceRows.first;
        expect(a011.id, equals(11));
        expect(a011.source, equals('icbf_estimated'));
        expect(a011.caloriesPer100g, closeTo(123.0, 0.01));
        expect(a011.proteinPer100g, closeTo(2.5, 0.01));
        expect(a011.carbsPer100g, closeTo(25.8, 0.01));
        expect(a011.fatsPer100g, closeTo(0.9, 0.01));
        expect(a011.fiberPer100g, closeTo(1.2, 0.01));

        // 3. Custom food & DailyLog referencing A002 are preserved cleanly, and
        // summing daily totals with null optional nutrients never throws or yields NaN.
        final Food custom = await (db.select(db.foods)
              ..where(($FoodsTable t) => t.id.equals(12)))
            .getSingle();
        expect(custom.nameEn, equals('Custom Shake'));
        expect(custom.fiberPer100g, closeTo(2.0, 0.01));

        final List<DailyLogWithFood> logs =
            await db.dailyLogDao.watchLogsForDate('2026-12-20').first;
        expect(logs, hasLength(1));
        expect(logs.first.fiber, equals(0.0));
        expect(logs.first.sodiumMg, equals(0.0));
        expect(logs.first.saturatedFat, equals(0.0));
        expect(logs.first.calories, closeTo(285.0, 0.01));

        final List<QueryRow> integrity =
            await db.customSelect('PRAGMA integrity_check').get();
        expect(integrity.first.data.values.first, equals('ok'));
        final List<QueryRow> fkCheck =
            await db.customSelect('PRAGMA foreign_key_check').get();
        expect(fkCheck, isEmpty);
      },
    );
  });
}
