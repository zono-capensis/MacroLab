import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/backup_service.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/fasting_timer_card.dart';
import 'package:macrolab/features/progress/domain/adherence_analytics.dart';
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

const Food _tunaFood = Food(
  id: 2,
  nameEn: 'Canned Tuna in Water',
  nameEs: 'Atún en agua',
  category: 'protein',
  caloriesPer100g: 116.0,
  proteinPer100g: 25.5,
  carbsPer100g: 0.0,
  fatsPer100g: 0.8,
  fiberPer100g: 0.0,
  sodiumMgPer100g: 360.0,
  sugarPer100g: 0.0,
  saturatedFatPer100g: 0.2,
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
  id: 3,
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
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Intermittent Fasting preferences & FastingTimerCard', () {
    test('AppPreferencesNotifier persists fasting protocol and start/end times',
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

      await notifier.setFastingProtocol(FastingProtocol.h16_8);
      final DateTime start = DateTime(2026, 12, 15, 20, 0);
      await notifier.startFast(start);

      final AppPreferences loaded = await store.load();
      expect(loaded.fasting.protocol, equals(FastingProtocol.h16_8));
      expect(loaded.fasting.isFasting, isTrue);
      expect(loaded.fasting.fastingStartTime, equals(start));

      await notifier.endFast();
      expect((await store.load()).fasting.isFasting, isFalse);
    });

    testWidgets(
      'FastingTimerCard renders elapsed/remaining time and window-open state',
      (WidgetTester tester) async {
        final DateTime start = DateTime(2026, 12, 15, 20, 0);
        final FastingPreferences prefs = FastingPreferences(
          protocol: FastingProtocol.h16_8,
          fastingStartTimeIso: start.toIso8601String(),
        );

        // 10h 30m into a 16h fast -> 05h 30m remaining.
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FastingTimerCard(
                fasting: prefs,
                nowOverride: DateTime(2026, 12, 16, 6, 30),
                onStartFast: () {},
                onBreakFast: () {},
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('16:8'), findsOneWidget);
        expect(find.text('10h 30m'), findsOneWidget);
        expect(find.text('05h 30m'), findsOneWidget);
        expect(find.text('Romper ayuno'), findsOneWidget);

        // 17h into a 16h fast -> Eating window open!
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FastingTimerCard(
                fasting: prefs,
                nowOverride: DateTime(2026, 12, 16, 13, 0),
                onStartFast: () {},
                onBreakFast: () {},
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('¡Ventana de alimentación abierta!'), findsOneWidget);
      },
    );
  });

  group('AdherenceAnalyticsEngine', () {
    test(
      'calculates streak, 7d/30d averages, top frequent foods, and top calorie/sodium sources',
      () {
        final DateTime today = DateTime(2026, 12, 15);
        final List<DailyLogWithFood> logs = <DailyLogWithFood>[
          // 3-day consecutive streak ending today: Dec 13, 14, 15 + 1 older day Dec 1
          DailyLogWithFood(
            log: DailyLog(
              id: 1,
              logDate: '2026-12-15',
              mealType: 'breakfast',
              foodId: _eggFood.id,
              quantity: 2.0,
              unitLabelEn: '1 large egg',
              unitLabelEs: '1 huevo grande',
              totalGrams: 120.0,
              createdAt: DateTime(2026, 12, 15, 8, 0),
            ),
            food: _eggFood,
          ),
          DailyLogWithFood(
            log: DailyLog(
              id: 2,
              logDate: '2026-12-15',
              mealType: 'lunch',
              foodId: _tunaFood.id,
              quantity: 200.0,
              unitLabelEn: '1 g',
              unitLabelEs: '1 g',
              totalGrams: 200.0,
              createdAt: DateTime(2026, 12, 15, 13, 0),
            ),
            food: _tunaFood,
          ),
          DailyLogWithFood(
            log: DailyLog(
              id: 3,
              logDate: '2026-12-14',
              mealType: 'breakfast',
              foodId: _eggFood.id,
              quantity: 2.0,
              unitLabelEn: '1 large egg',
              unitLabelEs: '1 huevo grande',
              totalGrams: 120.0,
              createdAt: DateTime(2026, 12, 14, 8, 0),
            ),
            food: _eggFood,
          ),
          DailyLogWithFood(
            log: DailyLog(
              id: 4,
              logDate: '2026-12-14',
              mealType: 'lunch',
              foodId: _riceFood.id,
              quantity: 400.0,
              unitLabelEn: '1 g',
              unitLabelEs: '1 g',
              totalGrams: 400.0,
              createdAt: DateTime(2026, 12, 14, 13, 0),
            ),
            food: _riceFood,
          ),
          DailyLogWithFood(
            log: DailyLog(
              id: 5,
              logDate: '2026-12-13',
              mealType: 'breakfast',
              foodId: _eggFood.id,
              quantity: 2.0,
              unitLabelEn: '1 large egg',
              unitLabelEs: '1 huevo grande',
              totalGrams: 120.0,
              createdAt: DateTime(2026, 12, 13, 8, 0),
            ),
            food: _eggFood,
          ),
          DailyLogWithFood(
            log: DailyLog(
              id: 6,
              logDate: '2026-12-01',
              mealType: 'lunch',
              foodId: _riceFood.id,
              quantity: 300.0,
              unitLabelEn: '1 g',
              unitLabelEs: '1 g',
              totalGrams: 300.0,
              createdAt: DateTime(2026, 12, 1, 13, 0),
            ),
            food: _riceFood,
          ),
        ];

        final AdherenceAnalyticsReport report =
            AdherenceAnalyticsEngine.compute(
          logs: logs,
          referenceToday: today,
        );

        expect(report.currentStreakDays, equals(3));
        expect(report.last7Days.loggedDays, equals(3));
        expect(report.last30Days.loggedDays, equals(4));

        // Most frequent food: Whole Egg (logged 3 times)
        expect(report.topFrequentFoods.first.nameEn, equals('Whole Egg'));
        expect(report.topFrequentFoods.first.logCount, equals(3));

        // Top calorie source: White Rice (700g * 1.3 = 910 kcal)
        expect(
          report.topCalorieSources.first.nameEn,
          equals('White Rice (cooked)'),
        );
        expect(report.topCalorieSources.first.totalCalories, closeTo(910.0, 0.1));

        // Top sodium source: Canned Tuna (200g * 3.6 = 720 mg)
        expect(
          report.topSodiumSources.first.nameEn,
          equals('Canned Tuna in Water'),
        );
        expect(report.topSodiumSources.first.totalSodiumMg, closeTo(720.0, 0.1));
      },
    );
  });

  group('Expanded BackupService (Recipes, BodyMeasurements, Supplements)', () {
    test(
      'preserves recipes, body measurements, supplements, and cycling fields across export/import',
      () async {
        final AppDatabase sourceDb = AppDatabase(NativeDatabase.memory());
        final AppDatabase targetDb = AppDatabase(NativeDatabase.memory());
        addTearDown(sourceDb.close);
        addTearDown(targetDb.close);

        await sourceDb.userProfileDao.upsertProfile(
          UserProfilesCompanion.insert(
            age: 30,
            sex: 'male',
            heightCm: 180.0,
            currentWeightKg: 80.0,
            targetWeightKg: 76.0,
            activityLevel: 'moderate',
            goal: 'recomp',
            dailyCalories: 2300.0,
            proteinGrams: 176.0,
            carbsGrams: 250.0,
            fatsGrams: 64.0,
            trainingDaysMask: const Value<String>('1,2,4,5'),
            trainingDayCalorieBonus: const Value<double>(200.0),
            trainingDayCarbBonusGrams: const Value<double>(50.0),
            adaptiveCalorieAdjustment: const Value<double>(-100.0),
          ),
        );

        final Food egg = (await sourceDb.foodDao.searchFoods('whole egg')).first;
        await sourceDb.recipeDao.saveRecipeWithItems(
          nameEn: 'Morning Omelette',
          nameEs: 'Tortilla matutina',
          servings: 1.0,
          items: <RecipeItemsCompanion>[
            RecipeItemsCompanion.insert(
              recipeId: 0,
              foodId: egg.id,
              quantity: 3.0,
              unitLabelEn: '1 large egg',
              unitLabelEs: '1 huevo grande',
              totalGrams: 180.0,
            ),
          ],
        );

        await sourceDb.bodyMeasurementDao.addMeasurement(
          BodyMeasurementsCompanion.insert(
            logDate: '2026-12-15',
            waistCm: const Value<double?>(84.0),
            neckCm: const Value<double?>(39.0),
            estimatedBodyFatPct: const Value<double?>(15.2),
          ),
        );

        final int supId = await sourceDb.supplementDao.addSupplement(
          name: 'Creatine',
          doseLabel: '5 g',
        );
        await sourceDb.supplementDao.toggleSupplementForDate(
          supplementId: supId,
          dateIso: '2026-12-15',
        );

        final String exported = await BackupService(sourceDb).exportToJson();
        await BackupService(targetDb).importFromJson(exported);

        final UserProfile? restoredProfile =
            await targetDb.userProfileDao.getProfile();
        expect(restoredProfile, isNotNull);
        expect(restoredProfile!.trainingDaysMask, equals('1,2,4,5'));
        expect(restoredProfile.trainingDayCalorieBonus, equals(200.0));
        expect(restoredProfile.adaptiveCalorieAdjustment, equals(-100.0));

        final List<RecipeWithItems> restoredRecipes =
            await targetDb.recipeDao.watchRecipes().first;
        expect(restoredRecipes, hasLength(1));
        expect(restoredRecipes.first.recipe.nameEs, equals('Tortilla matutina'));
        expect(restoredRecipes.first.items, hasLength(1));
        expect(restoredRecipes.first.items.first.item.totalGrams, equals(180.0));

        final List<BodyMeasurement> restoredMeasurements =
            await targetDb.bodyMeasurementDao.watchMeasurements().first;
        expect(restoredMeasurements, hasLength(1));
        expect(restoredMeasurements.first.waistCm, equals(84.0));
        expect(restoredMeasurements.first.estimatedBodyFatPct, equals(15.2));

        final List<SupplementDailyStatus> restoredSupplements = await targetDb
            .supplementDao
            .watchActiveSupplementsForDate('2026-12-15')
            .first;
        expect(restoredSupplements, hasLength(1));
        expect(restoredSupplements.first.supplement.name, equals('Creatine'));
        expect(restoredSupplements.first.taken, isTrue);
      },
    );
  });
}
