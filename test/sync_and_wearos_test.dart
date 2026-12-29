import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/services/wear_os_bridge_service.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

void main() {
  group('Incremental JSON Merge & Local File Sync (Desktop <-> Mobile)', () {
    test('resolves profile, meal goal, and biomarker conflicts by newest updatedAt without duplicating records', () async {
      final AppDatabase desktopDb = AppDatabase(NativeDatabase.memory());
      final AppDatabase phoneDb = AppDatabase(NativeDatabase.memory());
      addTearDown(desktopDb.close);
      addTearDown(phoneDb.close);

      final DateTime olderTs = DateTime(2026, 12, 20, 9, 0);
      final DateTime newerTs = DateTime(2026, 12, 22, 18, 30);

      // Desktop has an older profile (2200 kcal), a breakfast log, a weight entry, and an older LDL reading.
      await desktopDb.userProfileDao.upsertProfile(
        UserProfilesCompanion.insert(
          age: 30,
          sex: 'male',
          heightCm: 178,
          currentWeightKg: 80.0,
          targetWeightKg: 74.0,
          activityLevel: 'moderate',
          goal: 'recomp',
          dailyCalories: 2200,
          proteinGrams: 176,
          carbsGrams: 220,
          fatsGrams: 61,
          updatedAt: Value<DateTime>(olderTs),
        ),
      );
      await desktopDb.mealGoalDao.upsertMealGoal(
        mealType: MealType.breakfast,
        targetCalories: 500,
        minProteinGrams: 35,
      );
      await (desktopDb.update(desktopDb.mealGoals)
            ..where(($MealGoalsTable t) => t.mealType.equals('breakfast')))
          .write(MealGoalsCompanion(updatedAt: Value<DateTime>(olderTs)));

      await desktopDb.dailyLogDao.addQuickMacroLog(
        logDate: '2026-12-22',
        mealType: 'breakfast',
        titleEn: 'Desktop Omelette',
        titleEs: 'Omelette Escritorio',
        calories: 380,
        proteinGrams: 28,
        carbsGrams: 4,
        fatsGrams: 26,
      );
      await desktopDb.weightLogDao.addWeightLog(
        WeightLogsCompanion.insert(
          logDate: '2026-12-20',
          weightKg: 80.0,
        ),
      );
      await desktopDb.biomarkerDao.addBiomarker(
        BiomarkersCompanion.insert(
          type: 'ldl',
          name: 'LDL Cholesterol',
          value: 120.0,
          unit: 'mg/dL',
          referenceMax: const Value<double?>(100.0),
          measuredAt: '2026-12-20',
          createdAt: Value<DateTime>(olderTs),
        ),
      );

      // Phone has a NEWER profile (2100 kcal), NEWER breakfast goal (550 kcal),
      // a dinner log, water intake, and an updated LDL value (115 mg/dL, newer timestamp).
      await phoneDb.userProfileDao.upsertProfile(
        UserProfilesCompanion.insert(
          age: 30,
          sex: 'male',
          heightCm: 178,
          currentWeightKg: 79.2,
          targetWeightKg: 74.0,
          activityLevel: 'moderate',
          goal: 'recomp',
          dailyCalories: 2100,
          proteinGrams: 175,
          carbsGrams: 205,
          fatsGrams: 58,
          updatedAt: Value<DateTime>(newerTs),
        ),
      );
      await phoneDb.mealGoalDao.upsertMealGoal(
        mealType: MealType.breakfast,
        targetCalories: 550,
        minProteinGrams: 40,
      );
      await (phoneDb.update(phoneDb.mealGoals)
            ..where(($MealGoalsTable t) => t.mealType.equals('breakfast')))
          .write(MealGoalsCompanion(updatedAt: Value<DateTime>(newerTs)));

      await phoneDb.dailyLogDao.addQuickMacroLog(
        logDate: '2026-12-22',
        mealType: 'dinner',
        titleEn: 'Phone Chicken Bowl',
        titleEs: 'Bowl Pollo Móvil',
        calories: 540,
        proteinGrams: 48,
        carbsGrams: 55,
        fatsGrams: 12,
      );
      await phoneDb.waterLogDao.addWater(date: '2026-12-22', amountMl: 500);
      await phoneDb.biomarkerDao.addBiomarker(
        BiomarkersCompanion.insert(
          type: 'ldl',
          name: 'LDL Cholesterol',
          value: 115.0,
          unit: 'mg/dL',
          referenceMax: const Value<double?>(100.0),
          measuredAt: '2026-12-20',
          createdAt: Value<DateTime>(newerTs),
        ),
      );

      // Merge phone snapshot INTO desktop.
      final String phoneJson = await BackupService(phoneDb).exportToJson();
      final SyncMergeReport report1 =
          await BackupService(desktopDb).mergeFromJson(phoneJson);

      expect(report1.profileUpdated, isTrue);
      expect(report1.mealGoalsUpdated, equals(1));
      expect(report1.dailyLogsAdded, equals(1));
      expect(report1.waterLogsAdded, equals(1));
      expect(report1.biomarkersUpdated, equals(1));
      expect(report1.conflictsResolvedByNewer, equals(3));

      // Verify desktop kept its own breakfast AND gained phone's dinner + newer profile/goal/LDL.
      final UserProfile? mergedProfile =
          await desktopDb.userProfileDao.getProfile();
      expect(mergedProfile!.dailyCalories, equals(2100.0));
      expect(mergedProfile.currentWeightKg, equals(79.2));

      final List<DailyLog> desktopLogs =
          await desktopDb.select(desktopDb.dailyLogs).get();
      expect(desktopLogs, hasLength(2));

      final List<Biomarker> desktopLabs =
          await desktopDb.biomarkerDao.getAllBiomarkers();
      expect(desktopLabs, hasLength(1));
      expect(desktopLabs.first.value, equals(115.0));

      // Re-merging the exact same phone JSON is 100% idempotent (zero duplicates, zero changes).
      final SyncMergeReport secondRun =
          await BackupService(desktopDb).mergeFromJson(phoneJson);
      expect(secondRun.totalChanges, equals(0));
      expect(await desktopDb.select(desktopDb.dailyLogs).get(), hasLength(2));

      // Merging an OLDER snapshot onto phone must NOT overwrite phone's newer profile/goal/LDL.
      final Map<String, dynamic> olderDesktopMap =
          jsonDecode(phoneJson) as Map<String, dynamic>;
      (olderDesktopMap['userProfile'] as Map<String, dynamic>)['dailyCalories'] =
          9999.0;
      (olderDesktopMap['userProfile'] as Map<String, dynamic>)['updatedAt'] =
          olderTs.toIso8601String();
      final SyncMergeReport staleAttempt = await BackupService(phoneDb)
          .mergeFromJson(jsonEncode(olderDesktopMap));
      expect(staleAttempt.profileUpdated, isFalse);
      expect((await phoneDb.userProfileDao.getProfile())!.dailyCalories,
          equals(2100.0));
    });

    test('syncWithFile performs bidirectional ThinkPad <-> Redmi sync via a shared JSON file', () async {
      final Directory tempDir =
          await Directory.systemTemp.createTemp('macrolab_sync_test_');
      final File sharedSyncFile = File('${tempDir.path}/macrolab_sync.json');
      final AppDatabase thinkpadDb = AppDatabase(NativeDatabase.memory());
      final AppDatabase redmiDb = AppDatabase(NativeDatabase.memory());
      addTearDown(() async {
        await thinkpadDb.close();
        await redmiDb.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      await thinkpadDb.waterLogDao.addWater(date: '2026-12-23', amountMl: 250);
      await redmiDb.waterLogDao.addWater(date: '2026-12-23', amountMl: 500);

      // 1. ThinkPad syncs first (creates shared file with 250 ml).
      final LocalFileSyncResult r1 =
          await BackupService(thinkpadDb).syncWithFile(sharedSyncFile);
      expect(r1.mergedRemoteFile, isFalse);
      expect(await sharedSyncFile.exists(), isTrue);

      // 2. Redmi syncs against the same file (receives 250 ml and writes 250 + 500 ml).
      final LocalFileSyncResult r2 =
          await BackupService(redmiDb).syncWithFile(sharedSyncFile);
      expect(r2.mergedRemoteFile, isTrue);
      expect(r2.mergeReport.waterLogsAdded, equals(1));
      expect(await redmiDb.select(redmiDb.waterLogs).get(), hasLength(2));

      // 3. ThinkPad syncs again (receives Redmi's 500 ml; both devices now converge identically).
      final LocalFileSyncResult r3 =
          await BackupService(thinkpadDb).syncWithFile(sharedSyncFile);
      expect(r3.mergeReport.waterLogsAdded, equals(1));
      expect(await thinkpadDb.select(thinkpadDb.waterLogs).get(), hasLength(2));
    });
  });

  group('Quick-Log Deep Links (macrolab://quick-log) & Wear OS Bridge', () {
    test('parses +250 ml and +500 ml water deep links safely', () {
      final DeepLinkQuickLogPayload? w250 = DeepLinkService.parseQuickLogUri(
        Uri.parse('macrolab://quick-log?action=water&ml=250&source=widget'),
      );
      expect(w250, isNotNull);
      expect(w250!.type, equals(QuickLogActionType.addWater));
      expect(w250.waterMl, equals(250));
      expect(w250.source, equals('widget'));

      final DeepLinkQuickLogPayload? w500 = DeepLinkService.parseQuickLogUri(
        Uri.parse('macrolab://quick-log?water=500&source=shortcut'),
      );
      expect(w500, isNotNull);
      expect(w500!.type, equals(QuickLogActionType.addWater));
      expect(w500.waterMl, equals(500));
      expect(w500.source, equals('shortcut'));
    });

    test('parses quick calories deep link (bare, prefilled, and autoSave) and rejects unrelated URIs', () {
      final DeepLinkQuickLogPayload? bare = DeepLinkService.parseQuickLogUri(
        Uri.parse('macrolab://quick-log'),
      );
      expect(bare, isNotNull);
      expect(bare!.type, equals(QuickLogActionType.quickCalories));
      expect(bare.calories, isNull);
      expect(bare.autoSave, isFalse);

      final DeepLinkQuickLogPayload? prefilled =
          DeepLinkService.parseQuickLogUri(
        Uri.parse(
          'macrolab://quick-log?action=calories&meal=snack&calories=220,5&protein=24&carbs=18&fat=4&title=Post%20Workout&autoSave=true&source=wearos',
        ),
      );
      expect(prefilled, isNotNull);
      expect(prefilled!.type, equals(QuickLogActionType.quickCalories));
      expect(prefilled.mealType, equals('snack'));
      expect(prefilled.calories, closeTo(220.5, 0.01));
      expect(prefilled.protein, equals(24.0));
      expect(prefilled.carbs, equals(18.0));
      expect(prefilled.fats, equals(4.0));
      expect(prefilled.title, equals('Post Workout'));
      expect(prefilled.autoSave, isTrue);
      expect(prefilled.source, equals('wearos'));
      expect(prefilled.isTrustedLocalSource, isFalse);
      expect(prefilled.allowImmediateAutoSave, isFalse);

      expect(
        DeepLinkService.parseQuickLogUri(
          Uri.parse('https://example.com/quick-log'),
        ),
        isNull,
      );
      expect(
        DeepLinkService.parseQuickLogUri(
          Uri.parse('macrolab://add-food?name=Ajiaco'),
        ),
        isNull,
      );
    });

    test('WearOsBridgeService serializes daily summary and parses inbound watch actions', () {
      const WearDailySummaryPayload summary = WearDailySummaryPayload(
        dateIso: '2026-12-23',
        caloriesRemaining: 640,
        caloriesConsumed: 1560,
        caloriesGoal: 2200,
        proteinConsumedGrams: 124,
        proteinGoalGrams: 160,
        waterConsumedMl: 1750,
        waterGoalMl: 2800,
        updatedAtIso: '2026-12-23T15:00:00.000',
      );

      final Map<String, Object> serialized = summary.toMap();
      expect(serialized['caloriesRemaining'], equals(640));
      expect(serialized['proteinConsumedGrams'], equals(124));
      expect(serialized['waterConsumedMl'], equals(1750));

      final DeepLinkQuickLogPayload? watchWater =
          WearOsBridgeService.parseWearActionMap(<String, Object>{
        'action': 'water',
        'amountMl': 500,
      });
      expect(watchWater, isNotNull);
      expect(watchWater!.type, equals(QuickLogActionType.addWater));
      expect(watchWater.waterMl, equals(500));
      expect(watchWater.source, equals('wearos'));

      final DeepLinkQuickLogPayload? watchCalories =
          WearOsBridgeService.parseWearActionMap(<String, Object>{
        'action': 'quick_calories',
        'calories': 250,
        'protein': 25,
        'mealType': 'snack',
        'title': 'Whey Shake',
      });
      expect(watchCalories, isNotNull);
      expect(watchCalories!.type, equals(QuickLogActionType.quickCalories));
      expect(watchCalories.calories, equals(250.0));
      expect(watchCalories.protein, equals(25.0));
      expect(watchCalories.autoSave, isTrue);
      expect(watchCalories.source, equals('wearos'));
      expect(watchCalories.isTrustedLocalSource, isTrue);
      expect(watchCalories.allowImmediateAutoSave, isTrue);
    });
  });
}
