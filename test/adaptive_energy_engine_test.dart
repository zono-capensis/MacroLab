import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/domain/adaptive_energy_engine.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/features/progress/presentation/widgets/adaptive_energy_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

String _isoOffset(DateTime start, int dayOffset) {
  return formatIsoDate(DateTime(start.year, start.month, start.day + dayOffset));
}

void main() {
  final DateTime baseStart = DateTime(2026, 11, 1);

  group('AdaptiveEnergyEngine longitudinal TDEE estimation', () {
    test('estimates stable maintenance TDEE accurately with high confidence',
        () {
      const int days = 22;
      final List<DailyWeightSample> weights = List<DailyWeightSample>.generate(
        days,
        (int i) => DailyWeightSample(
          dateIso: _isoOffset(baseStart, i),
          weightKg: 80.0 + (i.isEven ? 0.05 : -0.05),
        ),
      );
      final List<DailyCalorieSample> calories =
          List<DailyCalorieSample>.generate(
        days,
        (int i) => DailyCalorieSample(
          dateIso: _isoOffset(baseStart, i),
          calories: 2450.0,
        ),
      );

      final AdaptiveEnergyEstimate estimate = AdaptiveEnergyEngine.estimate(
        sex: Sex.male,
        age: 30,
        heightCm: 180.0,
        currentWeightKg: 80.0,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.maintain,
        currentDailyCalorieTarget: 2450.0,
        weightSamples: weights,
        calorieSamples: calories,
        referenceDate: DateTime(2026, 11, 22),
      );

      expect(estimate.status, equals(AdaptiveEnergyStatus.ready));
      expect(estimate.confidence, equals(AdaptiveEnergyConfidence.high));
      expect(estimate.estimatedTdeeKcal, isNotNull);
      expect(estimate.estimatedTdeeKcal!, closeTo(2450.0, 20.0));
      expect(estimate.weeklyWeightChangeKg!, closeTo(0.0, 0.05));
      expect(estimate.hasActionableAdjustment, isFalse);
      expect(estimate.smoothedSeries, hasLength(days));
    });

    test('estimates real deficit TDEE from observed intake and weight loss',
        () {
      // Eating 2000 kcal/day while losing 0.50 kg/week (~550 kcal/day deficit)
      // implies true TDEE ≈ 2550 kcal/day.
      const int days = 24;
      const double dailyLossKg = 0.50 / 7.0;
      final List<DailyWeightSample> weights = List<DailyWeightSample>.generate(
        days,
        (int i) => DailyWeightSample(
          dateIso: _isoOffset(baseStart, i),
          weightKg: 82.0 - (dailyLossKg * i),
        ),
      );
      final List<DailyCalorieSample> calories =
          List<DailyCalorieSample>.generate(
        days,
        (int i) => DailyCalorieSample(
          dateIso: _isoOffset(baseStart, i),
          calories: 2000.0,
        ),
      );

      final AdaptiveEnergyEstimate estimate = AdaptiveEnergyEngine.estimate(
        sex: Sex.male,
        age: 30,
        heightCm: 180.0,
        currentWeightKg: 80.5,
        activityLevel: ActivityLevel.light, // Mifflin ~2460 vs observed ~2550
        goal: FitnessGoal.lose,
        currentDailyCalorieTarget: 1960.0,
        weightSamples: weights,
        calorieSamples: calories,
        referenceDate: DateTime(2026, 11, 24),
      );

      expect(estimate.status, equals(AdaptiveEnergyStatus.ready));
      expect(estimate.confidence, equals(AdaptiveEnergyConfidence.high));
      expect(estimate.estimatedTdeeKcal, isNotNull);
      expect(estimate.estimatedTdeeKcal!, closeTo(2550.0, 45.0));
      expect(estimate.weeklyWeightChangeKg!, closeTo(-0.50, 0.06));
      expect(estimate.averageDailyCalories!, closeTo(2000.0, 1.0));
    });

    test('returns calibrating state when fewer than 14 consistent days exist',
        () {
      const int days = 9;
      final List<DailyWeightSample> weights = List<DailyWeightSample>.generate(
        days,
        (int i) => DailyWeightSample(
          dateIso: _isoOffset(baseStart, i),
          weightKg: 78.0 - (0.05 * i),
        ),
      );
      final List<DailyCalorieSample> calories =
          List<DailyCalorieSample>.generate(
        days,
        (int i) => DailyCalorieSample(
          dateIso: _isoOffset(baseStart, i),
          calories: 2100.0,
        ),
      );

      final AdaptiveEnergyEstimate estimate = AdaptiveEnergyEngine.estimate(
        sex: Sex.male,
        age: 28,
        heightCm: 178.0,
        currentWeightKg: 77.5,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.lose,
        currentDailyCalorieTarget: 2150.0,
        weightSamples: weights,
        calorieSamples: calories,
        referenceDate: DateTime(2026, 11, 9),
      );

      expect(estimate.status, equals(AdaptiveEnergyStatus.calibrating));
      expect(
        estimate.confidence,
        equals(AdaptiveEnergyConfidence.insufficient),
      );
      expect(estimate.deltaReason, equals(AdaptiveEnergyDeltaReason.calibrating));
      expect(estimate.estimatedTdeeKcal, isNull);
      expect(estimate.suggestedCalorieTarget, isNull);
      expect(estimate.hasActionableAdjustment, isFalse);
      expect(estimate.validCalorieDays, equals(9));
      expect(estimate.validWeightDays, equals(9));
      expect(estimate.requiredDays, equals(14));
    });

    test(
      'filters high daily water/sodium scale noise with EWMA and lowers confidence',
      () {
        const int days = 24;
        // Heavy ±1.4 kg daily water/sodium noise around flat 75.0 kg baseline.
        final List<double> noise = <double>[
          1.4, -1.3, 1.2, -1.4, 1.5, -1.2, 1.1, -1.5,
          1.3, -1.4, 1.4, -1.2, 1.2, -1.3, 1.5, -1.4,
          1.3, -1.1, 1.4, -1.5, 1.2, -1.3, 1.3, -1.4,
        ];
        final List<DailyWeightSample> weights =
            List<DailyWeightSample>.generate(
          days,
          (int i) => DailyWeightSample(
            dateIso: _isoOffset(baseStart, i),
            weightKg: 75.0 + noise[i],
          ),
        );
        final List<DailyCalorieSample> calories =
            List<DailyCalorieSample>.generate(
          days,
          (int i) => DailyCalorieSample(
            dateIso: _isoOffset(baseStart, i),
            calories: 2350.0,
          ),
        );

        final AdaptiveEnergyEstimate estimate = AdaptiveEnergyEngine.estimate(
          sex: Sex.male,
          age: 32,
          heightCm: 176.0,
          currentWeightKg: 75.0,
          activityLevel: ActivityLevel.moderate,
          goal: FitnessGoal.maintain,
          currentDailyCalorieTarget: 2350.0,
          weightSamples: weights,
          calorieSamples: calories,
          referenceDate: DateTime(2026, 11, 24),
        );

        expect(estimate.status, equals(AdaptiveEnergyStatus.ready));
        // EWMA filters alternating water swings so estimated TDEE stays near
        // true 2350 kcal rather than exploding from end-point noise.
        expect(estimate.estimatedTdeeKcal!, closeTo(2350.0, 95.0));
        expect(estimate.weightNoiseStdDevKg, greaterThan(0.8));
        expect(
          estimate.confidence,
          isNot(equals(AdaptiveEnergyConfidence.high)),
        );
      },
    );

    test(
      'enforces max ±200 kcal single-cycle step cap and safe sex calorie floors',
      () {
        const int days = 21;
        // 1. Extreme mismatch: eating 2600 kcal/day and gaining 0.4 kg/week
        // implies observed TDEE ≈ 2160 kcal, so lose target (~1660) is ~540 kcal
        // below current target 2200 -> step MUST be clamped to -200 kcal.
        final List<DailyWeightSample> gainWeights =
            List<DailyWeightSample>.generate(
          days,
          (int i) => DailyWeightSample(
            dateIso: _isoOffset(baseStart, i),
            weightKg: 80.0 + ((0.40 / 7.0) * i),
          ),
        );
        final List<DailyCalorieSample> highCalories =
            List<DailyCalorieSample>.generate(
          days,
          (int i) => DailyCalorieSample(
            dateIso: _isoOffset(baseStart, i),
            calories: 2600.0,
          ),
        );

        final AdaptiveEnergyEstimate cappedEstimate =
            AdaptiveEnergyEngine.estimate(
          sex: Sex.male,
          age: 30,
          heightCm: 180.0,
          currentWeightKg: 81.2,
          activityLevel: ActivityLevel.active,
          goal: FitnessGoal.lose,
          currentDailyCalorieTarget: 2200.0,
          weightSamples: gainWeights,
          calorieSamples: highCalories,
          referenceDate: DateTime(2026, 11, 21),
        );

        expect(cappedEstimate.status, equals(AdaptiveEnergyStatus.ready));
        expect(cappedEstimate.wasAdjustmentClamped, isTrue);
        expect(
          cappedEstimate.suggestedAdjustmentKcal,
          equals(-AdaptiveEnergyEngine.maxAdjustmentStepKcal),
        );
        expect(cappedEstimate.suggestedCalorieTarget, equals(2000.0));

        // 2. Female floor check: never recommends below 1200 kcal.
        final List<DailyWeightSample> smallFemaleWeights =
            List<DailyWeightSample>.generate(
          days,
          (int i) => DailyWeightSample(
            dateIso: _isoOffset(baseStart, i),
            weightKg: 52.0,
          ),
        );
        final List<DailyCalorieSample> lowCalories =
            List<DailyCalorieSample>.generate(
          days,
          (int i) => DailyCalorieSample(
            dateIso: _isoOffset(baseStart, i),
            calories: 1450.0,
          ),
        );

        final AdaptiveEnergyEstimate femaleFloor =
            AdaptiveEnergyEngine.estimate(
          sex: Sex.female,
          age: 35,
          heightCm: 158.0,
          currentWeightKg: 52.0,
          activityLevel: ActivityLevel.sedentary,
          goal: FitnessGoal.lose,
          currentDailyCalorieTarget: 1250.0,
          weightSamples: smallFemaleWeights,
          calorieSamples: lowCalories,
          referenceDate: DateTime(2026, 11, 21),
        );

        expect(femaleFloor.status, equals(AdaptiveEnergyStatus.ready));
        expect(femaleFloor.suggestedCalorieTarget!, greaterThanOrEqualTo(1200.0));
      },
    );
  });

  group('AdaptiveEnergyCard UI & confirmed goal application', () {
    testWidgets(
      'displays calibrating state, then ready comparison and applies confirmed adjustment to Drift',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await db.customSelect('SELECT 1').get();
          await db.userProfileDao.upsertProfile(
            UserProfilesCompanion.insert(
              age: 30,
              sex: 'male',
              heightCm: 180.0,
              currentWeightKg: 80.0,
              targetWeightKg: 75.0,
              activityLevel: 'moderate',
              goal: 'lose',
              dailyCalories: 2200.0,
              proteinGrams: 160.0,
              carbsGrams: 230.0,
              fatsGrams: 61.0,
            ),
          );
        });
        addTearDown(() async {
          await tester.runAsync(db.close);
        });

        final UserProfile profile = (await tester.runAsync<UserProfile?>(
          () => db.userProfileDao.getProfile(),
        ))!;

        // 1. Calibrating state renders clearly in Spanish.
        final AdaptiveEnergyEstimate calibrating =
            AdaptiveEnergyEngine.estimate(
          sex: Sex.male,
          age: profile.age,
          heightCm: profile.heightCm,
          currentWeightKg: profile.currentWeightKg,
          activityLevel: ActivityLevel.moderate,
          goal: FitnessGoal.lose,
          currentDailyCalorieTarget: profile.dailyCalories,
          weightSamples: const <DailyWeightSample>[
            DailyWeightSample(dateIso: '2026-11-01', weightKg: 80.0),
          ],
          calorieSamples: const <DailyCalorieSample>[
            DailyCalorieSample(dateIso: '2026-11-01', calories: 2200.0),
          ],
          referenceDate: DateTime(2026, 11, 5),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              locale: const Locale('es'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: AdaptiveEnergyCard(
                    profile: profile,
                    estimate: calibrating,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Gasto Energético Adaptativo'), findsOneWidget);
        expect(find.text('Calibrando · Datos insuficientes'), findsOneWidget);

        // 2. Ready state compares Estimated TDEE vs Mifflin-St Jeor and updates
        // profile only after explicit user confirmation.
        final List<DailyWeightSample> readyWeights =
            List<DailyWeightSample>.generate(
          21,
          (int i) => DailyWeightSample(
            dateIso: _isoOffset(baseStart, i),
            weightKg: 80.0 + ((0.35 / 7.0) * i),
          ),
        );
        final List<DailyCalorieSample> readyCalories =
            List<DailyCalorieSample>.generate(
          21,
          (int i) => DailyCalorieSample(
            dateIso: _isoOffset(baseStart, i),
            calories: 2550.0,
          ),
        );
        final AdaptiveEnergyEstimate ready = AdaptiveEnergyEngine.estimate(
          sex: Sex.male,
          age: profile.age,
          heightCm: profile.heightCm,
          currentWeightKg: profile.currentWeightKg,
          activityLevel: ActivityLevel.moderate,
          goal: FitnessGoal.lose,
          currentDailyCalorieTarget: profile.dailyCalories,
          weightSamples: readyWeights,
          calorieSamples: readyCalories,
          referenceDate: DateTime(2026, 11, 21),
        );
        expect(ready.hasActionableAdjustment, isTrue);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              locale: const Locale('es'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: AdaptiveEnergyCard(
                    profile: profile,
                    estimate: ready,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('TDEE estimado'), findsOneWidget);
        expect(find.text('Mifflin-St Jeor'), findsOneWidget);
        expect(
          find.textContaining('Aplicar ajuste sugerido'),
          findsOneWidget,
        );

        await tester.tap(find.textContaining('Aplicar ajuste sugerido'));
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('¿Aplicar meta calórica adaptativa?'), findsOneWidget);
        await tester.tap(find.text('Confirmar'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 200));

        final UserProfile updated = (await tester.runAsync<UserProfile?>(
          () => db.userProfileDao.getProfile(),
        ))!;
        expect(
          updated.dailyCalories,
          closeTo(ready.suggestedCalorieTarget!, 0.1),
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );

    testWidgets(
      'merges weekly AdaptiveCoachingRecommendation inside AdaptiveEnergyCard with accept/dismiss actions',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await db.customSelect('SELECT 1').get();
          await db.userProfileDao.upsertProfile(
            UserProfilesCompanion.insert(
              age: 30,
              sex: 'male',
              heightCm: 180.0,
              currentWeightKg: 80.0,
              targetWeightKg: 75.0,
              activityLevel: 'moderate',
              goal: 'lose',
              dailyCalories: 2200.0,
              proteinGrams: 160.0,
              carbsGrams: 230.0,
              fatsGrams: 61.0,
            ),
          );
        });
        addTearDown(() async {
          await tester.runAsync(db.close);
        });

        final UserProfile profile = (await tester.runAsync<UserProfile?>(
          () => db.userProfileDao.getProfile(),
        ))!;

        final AdaptiveEnergyEstimate calibrating =
            AdaptiveEnergyEngine.estimate(
          sex: Sex.male,
          age: profile.age,
          heightCm: profile.heightCm,
          currentWeightKg: profile.currentWeightKg,
          activityLevel: ActivityLevel.moderate,
          goal: FitnessGoal.lose,
          currentDailyCalorieTarget: profile.dailyCalories,
          weightSamples: const <DailyWeightSample>[
            DailyWeightSample(dateIso: '2026-11-01', weightKg: 80.0),
          ],
          calorieSamples: const <DailyCalorieSample>[
            DailyCalorieSample(dateIso: '2026-11-01', calories: 2200.0),
          ],
          referenceDate: DateTime(2026, 11, 5),
        );

        const AdaptiveCoachingRecommendation coaching =
            AdaptiveCoachingRecommendation(
          suggestedDeltaCalories: -150.0,
          weeklyWeightDeltaKg: 0.05,
          averageLoggedCalories: 2180.0,
          loggedDaysCount: 13,
          adherenceRatio: 0.92,
          reason: CoachingReason.loseTooSlow,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              locale: const Locale('es'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: AdaptiveEnergyCard(
                    profile: profile,
                    estimate: calibrating,
                    coachingRecommendation: coaching,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Gasto Energético Adaptativo'), findsOneWidget);
        expect(find.text('Coach Adaptativo Semanal'), findsOneWidget);
        expect(find.textContaining('92%'), findsOneWidget);
        expect(find.text('Aplicar -150 kcal'), findsOneWidget);

        await tester.ensureVisible(find.text('Aplicar -150 kcal'));
        await tester.pump();
        await tester.tap(find.text('Aplicar -150 kcal'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 150));

        final UserProfile updated = (await tester.runAsync<UserProfile?>(
          () => db.userProfileDao.getProfile(),
        ))!;
        expect(updated.adaptiveCalorieAdjustment, closeTo(-150.0, 0.01));
        expect(updated.lastCoachingCheckDate, isNotNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  });
}
