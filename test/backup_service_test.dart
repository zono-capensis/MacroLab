import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('BackupService offline JSON export/import', () {
    late AppDatabase sourceDb;
    late AppDatabase targetDb;

    setUp(() {
      sourceDb = AppDatabase(NativeDatabase.memory());
      targetDb = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await sourceDb.close();
      await targetDb.close();
    });

    test(
      'exports and imports profile, custom foods with units, daily logs, and weight history intact',
      () async {
        // 1. Seed user profile.
        await sourceDb.userProfileDao.upsertProfile(
          UserProfilesCompanion.insert(
            age: 29,
            sex: 'female',
            heightCm: 166.0,
            currentWeightKg: 61.5,
            targetWeightKg: 58.0,
            activityLevel: 'moderate',
            goal: 'lose',
            dailyCalories: 1620.0,
            proteinGrams: 123.0,
            carbsGrams: 180.0,
            fatsGrams: 45.0,
          ),
        );

        // 2. Insert a custom food with two household units.
        final int customFoodId = await sourceDb.foodDao.insertCustomFood(
          food: FoodsCompanion.insert(
            nameEn: 'Artisan Protein Pancake',
            nameEs: 'Panqueque proteico artesanal',
            brand: const Value<String>('Home Kitchen'),
            category: 'protein',
            caloriesPer100g: 210.0,
            proteinPer100g: 18.0,
            carbsPer100g: 22.0,
            fatsPer100g: 5.5,
            fiberPer100g: const Value<double>(3.2),
          ),
          units: <FoodUnitsCompanion>[
            FoodUnitsCompanion.insert(
              foodId: 0,
              unitNameEn: '1 pancake',
              unitNameEs: '1 panqueque',
              gramsEquivalent: 75.0,
            ),
            FoodUnitsCompanion.insert(
              foodId: 0,
              unitNameEn: '1 stack (3)',
              unitNameEs: '1 torre (3)',
              gramsEquivalent: 225.0,
            ),
          ],
        );

        // 3. Log both a seeded food and the custom food.
        final List<Food> eggs = await sourceDb.foodDao.searchFoods('whole egg');
        final Food egg = eggs.first;

        await sourceDb.dailyLogDao.addLog(
          DailyLogsCompanion.insert(
            logDate: '2026-12-15',
            mealType: 'breakfast',
            foodId: Value<int?>(egg.id),
            quantity: 2.0,
            unitLabelEn: '1 large egg',
            unitLabelEs: '1 huevo grande',
            totalGrams: 120.0,
          ),
        );
        await sourceDb.dailyLogDao.addLog(
          DailyLogsCompanion.insert(
            logDate: '2026-12-15',
            mealType: 'snack',
            foodId: Value<int?>(customFoodId),
            quantity: 2.0,
            unitLabelEn: '1 pancake',
            unitLabelEs: '1 panqueque',
            totalGrams: 150.0,
          ),
        );

        // 4. Add weight history logs.
        await sourceDb.weightLogDao.addWeightLog(
          WeightLogsCompanion.insert(
            logDate: '2026-12-01',
            weightKg: 62.4,
            note: const Value<String>('Baseline'),
          ),
        );
        await sourceDb.weightLogDao.addWeightLog(
          WeightLogsCompanion.insert(
            logDate: '2026-12-15',
            weightKg: 61.5,
          ),
        );

        // Export JSON and verify versioned structure.
        final BackupService exporter = BackupService(sourceDb);
        final String exportedJson = await exporter.exportToJson();
        final Map<String, dynamic> decoded =
            jsonDecode(exportedJson) as Map<String, dynamic>;
        expect(decoded['version'], equals(BackupService.currentVersion));
        expect(decoded['userProfile'], isA<Map<String, dynamic>>());
        expect((decoded['customFoods'] as List<dynamic>), hasLength(1));
        expect((decoded['dailyLogs'] as List<dynamic>), hasLength(2));
        expect((decoded['weightLogs'] as List<dynamic>), hasLength(2));

        // Import into a brand-new database.
        final BackupService importer = BackupService(targetDb);
        await importer.importFromJson(exportedJson);

        // Verify UserProfile restored intact.
        final UserProfile? restoredProfile =
            await targetDb.userProfileDao.getProfile();
        expect(restoredProfile, isNotNull);
        expect(restoredProfile!.age, equals(29));
        expect(restoredProfile.sex, equals('female'));
        expect(restoredProfile.dailyCalories, equals(1620.0));
        expect(restoredProfile.targetWeightKg, equals(58.0));

        // Verify custom food and its units restored intact.
        final List<Food> customFoods =
            await targetDb.foodDao.searchFoods('pancake', customOnly: true);
        expect(customFoods, hasLength(1));
        expect(customFoods.first.brand, equals('Home Kitchen'));
        expect(customFoods.first.caloriesPer100g, equals(210.0));
        expect(customFoods.first.fiberPer100g, equals(3.2));

        final List<FoodUnit> restoredUnits =
            await targetDb.foodDao.getUnitsForFood(customFoods.first.id);
        expect(restoredUnits, hasLength(2));
        expect(
          restoredUnits.map((FoodUnit u) => u.gramsEquivalent),
          containsAll(<double>[75.0, 225.0]),
        );

        // Verify daily logs joined cleanly with both seeded and custom foods.
        final List<DailyLogWithFood> restoredLogs =
            await targetDb.dailyLogDao.watchLogsForDate('2026-12-15').first;
        expect(restoredLogs, hasLength(2));
        expect(
          restoredLogs.any(
            (DailyLogWithFood e) =>
                e.food?.nameEn == 'Whole Egg' && e.log.totalGrams == 120.0,
          ),
          isTrue,
        );
        expect(
          restoredLogs.any(
            (DailyLogWithFood e) =>
                e.food?.nameEn == 'Artisan Protein Pancake' &&
                e.log.totalGrams == 150.0,
          ),
          isTrue,
        );

        // Verify weight history restored chronologically with notes intact.
        final List<WeightLog> restoredWeights =
            await targetDb.weightLogDao.watchWeightHistory().first;
        expect(restoredWeights, hasLength(2));
        expect(restoredWeights.first.logDate, equals('2026-12-01'));
        expect(restoredWeights.first.weightKg, equals(62.4));
        expect(restoredWeights.first.note, equals('Baseline'));
        expect(restoredWeights.last.logDate, equals('2026-12-15'));
        expect(restoredWeights.last.weightKg, equals(61.5));
      },
    );

    test(
      'rejects invalid backup JSON without corrupting existing database records',
      () async {
        await targetDb.weightLogDao.addWeightLog(
          WeightLogsCompanion.insert(
            logDate: '2026-12-15',
            weightKg: 70.0,
          ),
        );

        final BackupService service = BackupService(targetDb);

        await expectLater(
          service.importFromJson('not valid json'),
          throwsA(isA<BackupFormatException>()),
        );
        await expectLater(
          service.importFromJson('{"version": 99}'),
          throwsA(isA<BackupFormatException>()),
        );

        final List<WeightLog> weights =
            await targetDb.weightLogDao.watchWeightHistory().first;
        expect(weights, hasLength(1));
        expect(weights.first.weightKg, equals(70.0));
      },
    );

    test('exports to a JSON file, discovers it, and imports from file',
        () async {
      final Directory tempDir = await Directory.systemTemp.createTemp(
        'macrolab_backup_test_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      await sourceDb.weightLogDao.addWeightLog(
        WeightLogsCompanion.insert(logDate: '2026-12-15', weightKg: 74.2),
      );

      final BackupService exporter = BackupService(sourceDb);
      final File exportedFile = await exporter.exportToFile(directory: tempDir);
      expect(await exportedFile.exists(), isTrue);

      final List<File> listed =
          await exporter.listBackupFiles(directory: tempDir);
      expect(listed, hasLength(1));
      expect(listed.first.path, equals(exportedFile.path));

      final BackupService importer = BackupService(targetDb);
      await importer.importFromFile(exportedFile);

      final List<WeightLog> weights =
          await targetDb.weightLogDao.watchWeightHistory().first;
      expect(weights, hasLength(1));
      expect(weights.first.weightKg, equals(74.2));
    });
  });

  group('AppPreferencesNotifier', () {
    test('updates themeMode and locale immediately and persists to store',
        () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferencesStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      final AppPreferencesNotifier notifier =
          container.read(appPreferencesProvider.notifier);

      await notifier.setThemeMode(ThemeMode.dark);
      await notifier.setLocale(const Locale('es'));

      final AppPreferences current = container.read(appPreferencesProvider);
      expect(current.themeMode, equals(ThemeMode.dark));
      expect(current.locale, equals(const Locale('es')));

      final AppPreferences persisted = await store.load();
      expect(persisted.themeMode, equals(ThemeMode.dark));
      expect(persisted.locale, equals(const Locale('es')));

      await notifier.setLocale(null);
      expect(container.read(appPreferencesProvider).locale, isNull);
    });
  });
}
