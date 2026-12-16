import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/onboarding/onboarding_controller.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('DatabaseSeeder & FoodDao', () {
    test('seeds at least 25 bilingual foods with household units', () async {
      final List<Food> allFoods = await db.foodDao.searchFoods('');

      expect(allFoods.length, greaterThanOrEqualTo(25));

      for (final Food food in allFoods) {
        expect(food.nameEn.trim(), isNotEmpty);
        expect(food.nameEs.trim(), isNotEmpty);
        expect(food.isCustom, isFalse);

        final List<FoodUnit> units = await db.foodDao.getUnitsForFood(food.id);
        expect(units, isNotEmpty, reason: '${food.nameEn} must have units');
        for (final FoodUnit unit in units) {
          expect(unit.gramsEquivalent, greaterThan(0));
        }
      }

      // Verify specific bilingual staples and unit gram equivalents.
      final List<Food> eggMatches = await db.foodDao.searchFoods('HUEVO');
      expect(eggMatches, isNotEmpty);
      final List<FoodUnit> eggUnits =
          await db.foodDao.getUnitsForFood(eggMatches.first.id);
      expect(
        eggUnits.any((FoodUnit unit) => unit.gramsEquivalent == 60.0),
        isTrue,
      );

      final List<Food> riceMatches = await db.foodDao.searchFoods('white rice');
      expect(riceMatches, isNotEmpty);
      final List<FoodUnit> riceUnits =
          await db.foodDao.getUnitsForFood(riceMatches.first.id);
      expect(
        riceUnits.any((FoodUnit unit) => unit.gramsEquivalent == 158.0),
        isTrue,
      );
    });

    test('inserts a custom food along with its household units', () async {
      final int customId = await db.foodDao.insertCustomFood(
        food: FoodsCompanion.insert(
          nameEn: 'Homemade Protein Shake',
          nameEs: 'Batido casero de proteína',
          brand: const Value<String>('MacroLab Kitchen'),
          category: 'protein',
          caloriesPer100g: 120.0,
          proteinPer100g: 15.0,
          carbsPer100g: 10.0,
          fatsPer100g: 2.0,
        ),
        units: <FoodUnitsCompanion>[
          FoodUnitsCompanion.insert(
            foodId: 0,
            unitNameEn: '1 glass',
            unitNameEs: '1 vaso',
            gramsEquivalent: 300.0,
          ),
        ],
      );

      final List<Food> matches = await db.foodDao.searchFoods('batido casero');
      expect(matches, hasLength(1));
      expect(matches.first.id, equals(customId));
      expect(matches.first.isCustom, isTrue);

      final List<FoodUnit> units = await db.foodDao.getUnitsForFood(customId);
      expect(units, hasLength(1));
      expect(units.first.gramsEquivalent, equals(300.0));

      // Verify ON DELETE CASCADE removes child units and logs when food is deleted.
      await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-15',
          mealType: 'snack',
          foodId: Value<int?>(customId),
          quantity: 1.0,
          unitLabelEn: '1 glass',
          unitLabelEs: '1 vaso',
          totalGrams: 300.0,
        ),
      );
      await (db.delete(db.foods)
            ..where(($FoodsTable tbl) => tbl.id.equals(customId)))
          .go();

      expect(await db.foodDao.getUnitsForFood(customId), isEmpty);
      expect(
        await db.dailyLogDao.watchLogsForDate('2026-12-15').first,
        isEmpty,
      );
    });
  });

  group('DailyLogDao', () {
    test('adds, watches by ISO date, updates, and deletes logs', () async {
      final List<Food> eggs = await db.foodDao.searchFoods('whole egg');
      final Food egg = eggs.first;
      final List<FoodUnit> units = await db.foodDao.getUnitsForFood(egg.id);
      final FoodUnit largeEgg = units.firstWhere(
        (FoodUnit u) => u.gramsEquivalent == 60.0,
      );

      final int logId = await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-15',
          mealType: 'breakfast',
          foodId: Value<int?>(egg.id),
          quantity: 2.0,
          unitLabelEn: largeEgg.unitNameEn,
          unitLabelEs: largeEgg.unitNameEs,
          totalGrams: 120.0,
        ),
      );

      // Log on another date should not appear in 2026-12-15 results.
      await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-16',
          mealType: 'lunch',
          foodId: Value<int?>(egg.id),
          quantity: 1.0,
          unitLabelEn: largeEgg.unitNameEn,
          unitLabelEs: largeEgg.unitNameEs,
          totalGrams: 60.0,
        ),
      );

      final List<DailyLogWithFood> dec15Logs =
          await db.dailyLogDao.watchLogsForDate('2026-12-15').first;
      expect(dec15Logs, hasLength(1));
      expect(dec15Logs.first.log.id, equals(logId));
      expect(dec15Logs.first.food!.nameEn, equals('Whole Egg'));
      expect(dec15Logs.first.log.totalGrams, equals(120.0));
      expect(
        dec15Logs.first.calories,
        closeTo(egg.caloriesPer100g * 1.2, 0.01),
      );

      final bool updated = await db.dailyLogDao.updateLog(
        id: logId,
        quantity: 3.0,
        totalGrams: 180.0,
      );
      expect(updated, isTrue);

      final List<DailyLogWithFood> updatedLogs =
          await db.dailyLogDao.watchLogsForDate('2026-12-15').first;
      expect(updatedLogs.first.log.quantity, equals(3.0));
      expect(updatedLogs.first.log.totalGrams, equals(180.0));

      final int deletedCount = await db.dailyLogDao.deleteLog(logId);
      expect(deletedCount, equals(1));

      final List<DailyLogWithFood> afterDelete =
          await db.dailyLogDao.watchLogsForDate('2026-12-15').first;
      expect(afterDelete, isEmpty);
    });
  });

  group('UserProfileDao & WeightLogDao', () {
    test('upserts and watches the active user profile without duplicates',
        () async {
      expect(await db.userProfileDao.getProfile(), isNull);

      final int firstId = await db.userProfileDao.upsertProfile(
        UserProfilesCompanion.insert(
          age: 28,
          sex: 'male',
          heightCm: 178.0,
          currentWeightKg: 76.0,
          targetWeightKg: 72.0,
          activityLevel: 'moderate',
          goal: 'lose',
          dailyCalories: 2150.0,
          proteinGrams: 160.0,
          carbsGrams: 220.0,
          fatsGrams: 70.0,
        ),
      );

      final UserProfile? inserted = await db.userProfileDao.watchProfile().first;
      expect(inserted, isNotNull);
      expect(inserted!.id, equals(firstId));
      expect(inserted.dailyCalories, equals(2150.0));

      final int updatedId = await db.userProfileDao.upsertProfile(
        UserProfilesCompanion.insert(
          age: 29,
          sex: 'male',
          heightCm: 178.0,
          currentWeightKg: 74.5,
          targetWeightKg: 72.0,
          activityLevel: 'moderate',
          goal: 'lose',
          dailyCalories: 2100.0,
          proteinGrams: 160.0,
          carbsGrams: 210.0,
          fatsGrams: 68.0,
        ),
      );

      expect(updatedId, equals(firstId));
      final UserProfile? updated = await db.userProfileDao.getProfile();
      expect(updated!.age, equals(29));
      expect(updated.currentWeightKg, equals(74.5));
    });

    test('watches weight history sorted chronologically by logDate', () async {
      await db.weightLogDao.addWeightLog(
        WeightLogsCompanion.insert(
          logDate: '2026-12-15',
          weightKg: 75.2,
          note: const Value<String>('Morning weigh-in'),
        ),
      );
      await db.weightLogDao.addWeightLog(
        WeightLogsCompanion.insert(
          logDate: '2026-12-10',
          weightKg: 76.0,
        ),
      );

      final List<WeightLog> history =
          await db.weightLogDao.watchWeightHistory().first;
      expect(history, hasLength(2));
      expect(history.first.logDate, equals('2026-12-10'));
      expect(history.last.logDate, equals('2026-12-15'));
      expect(history.last.note, equals('Morning weigh-in'));
    });

    test('OnboardingController saves calculated profile and initial weight log',
        () async {
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final OnboardingController controller =
          container.read(onboardingControllerProvider.notifier);
      controller
        ..setSex(Sex.female)
        ..setAge(25)
        ..setHeightCm(165.0)
        ..setCurrentWeightKg(60.0)
        ..setTargetWeightKg(56.0)
        ..setActivityLevel(ActivityLevel.light)
        ..setGoal(FitnessGoal.lose);

      final bool saved = await controller.saveProfile();
      expect(saved, isTrue);

      final UserProfile? profile = await db.userProfileDao.getProfile();
      expect(profile, isNotNull);
      expect(profile!.sex, equals('female'));
      expect(profile.goal, equals('lose'));
      expect(profile.dailyCalories, closeTo(1349.71875, 0.01));

      final List<WeightLog> weights =
          await db.weightLogDao.watchWeightHistory().first;
      expect(weights, hasLength(1));
      expect(weights.first.logDate, equals(formatIsoDate(DateTime.now())));
      expect(weights.first.weightKg, equals(60.0));
    });
  });

  group('Phase 7: Colombian barcodes, WaterLogDao, and v1->v2 migration', () {
    test('finds seeded Colombian commercial products by EAN-13 barcode',
        () async {
      final Food? milk = await db.foodDao.findFoodByBarcode('7702177000018');
      expect(milk, isNotNull);
      expect(milk!.brand, equals('Alquería'));
      expect(milk.sodiumMgPer100g, equals(45.0));

      final Food? tuna = await db.foodDao.findFoodByBarcode('7702024010012');
      expect(tuna, isNotNull);
      expect(tuna!.brand, equals("Van Camp's"));
      expect(tuna.sodiumMgPer100g, equals(360.0));

      expect(await db.foodDao.findFoodByBarcode('0000000000000'), isNull);
    });

    test('WaterLogDao adds, watches by date, and deletes hydration logs',
        () async {
      final int id1 = await db.waterLogDao.addWater(
        date: '2026-12-15',
        amountMl: 250,
      );
      await db.waterLogDao.addWater(
        date: '2026-12-15',
        amountMl: 500,
      );
      await db.waterLogDao.addWater(
        date: '2026-12-16',
        amountMl: 300,
      );

      final List<WaterLog> dec15 =
          await db.waterLogDao.watchWaterForDate('2026-12-15').first;
      expect(dec15, hasLength(2));
      expect(
        dec15.fold<int>(0, (int s, WaterLog e) => s + e.amountMl),
        equals(750),
      );

      await db.waterLogDao.deleteWaterLog(id1);
      final List<WaterLog> afterDelete =
          await db.waterLogDao.watchWaterForDate('2026-12-15').first;
      expect(afterDelete, hasLength(1));
      expect(afterDelete.first.amountMl, equals(500));
    });

    test('migrates schema v1 database to v2 without losing existing user data',
        () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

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
                updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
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
              INSERT INTO user_profiles (
                age, sex, height_cm, current_weight_kg, target_weight_kg,
                activity_level, goal, daily_calories, protein_grams,
                carbs_grams, fats_grams
              ) VALUES (
                30, 'male', 180.0, 80.0, 75.0,
                'moderate', 'lose', 2259.0, 160.0, 263.5, 62.75
              );
            ''');
            rawDb.execute('''
              INSERT INTO foods (
                name_en, name_es, category, calories_per100g,
                protein_per100g, carbs_per100g, fats_per100g, is_custom
              ) VALUES (
                'Legacy Oats', 'Avena antigua', 'grains', 389.0,
                16.9, 66.3, 6.9, 1
              );
            ''');
            rawDb.execute('PRAGMA user_version = 1;');
          },
        ),
      );
      addTearDown(migratedDb.close);

      final UserProfile? profile = await migratedDb.userProfileDao.getProfile();
      expect(profile, isNotNull);
      expect(profile!.age, equals(30));
      expect(profile.dailyWaterGoalMl, equals(2800));
      expect(profile.dailySodiumLimitMg, equals(2300.0));

      final List<Food> legacyFoods =
          await migratedDb.foodDao.searchFoods('legacy oats');
      expect(legacyFoods, hasLength(1));
      expect(legacyFoods.first.barcode, isNull);
      expect(legacyFoods.first.sodiumMgPer100g, equals(0.0));

      // Verify newly created WaterLogs table works seamlessly after upgrade.
      await migratedDb.waterLogDao.addWater(
        date: '2026-12-15',
        amountMl: 400,
      );
      final List<WaterLog> water =
          await migratedDb.waterLogDao.watchWaterForDate('2026-12-15').first;
      expect(water, hasLength(1));
      expect(water.first.amountMl, equals(400));
    });
  });
}
