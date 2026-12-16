import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';

UserProfile _profile({
  double currentWeightKg = 80.0,
  double targetWeightKg = 74.0,
  double dailyCalories = 2100.0,
  double proteinGrams = 160.0,
}) {
  return UserProfile(
    id: 1,
    age: 30,
    sex: 'male',
    heightCm: 178.0,
    currentWeightKg: currentWeightKg,
    targetWeightKg: targetWeightKg,
    activityLevel: 'moderate',
    goal: 'lose',
    dailyCalories: dailyCalories,
    proteinGrams: proteinGrams,
    carbsGrams: 220.0,
    fatsGrams: 60.0,
    dailyWaterGoalMl: 2800,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 0.0,
    trainingDayCarbBonusGrams: 0.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime(2026, 12, 15),
  );
}

void main() {
  group('PredictiveAnalyticsEngine — Goal Date Projection & What-if', () {
    test(
      'projects goal date via smoothed weighted regression and accelerates when simulating -200 kcal',
      () {
        final DateTime today = DateTime(2026, 12, 15);
        final List<WeightLog> history = <WeightLog>[
          const WeightLog(id: 1, logDate: '2026-11-24', weightKg: 81.5),
          const WeightLog(id: 2, logDate: '2026-12-01', weightKg: 81.0),
          const WeightLog(id: 3, logDate: '2026-12-08', weightKg: 80.5),
          const WeightLog(id: 4, logDate: '2026-12-15', weightKg: 80.0),
        ];

        final GoalProjectionResult baseline =
            PredictiveAnalyticsEngine.projectGoalDate(
          profile: _profile(currentWeightKg: 80.0, targetWeightKg: 75.0),
          weightHistory: history,
          simulatedCalorieDelta: 0.0,
          referenceToday: today,
        );

        expect(baseline.status, equals(GoalProjectionStatus.onTrack));
        expect(baseline.weeklyRateKg, lessThan(-0.15));
        expect(baseline.daysToGoal, isNotNull);
        expect(baseline.estimatedGoalDate, isNotNull);
        expect(baseline.futurePoints, hasLength(4));

        // Simulating -200 kcal/day increases weekly deficit by ~0.18 kg/week
        // and reaches the goal sooner than baseline.
        final GoalProjectionResult faster =
            PredictiveAnalyticsEngine.projectGoalDate(
          profile: _profile(currentWeightKg: 80.0, targetWeightKg: 75.0),
          weightHistory: history,
          simulatedCalorieDelta: -200.0,
          referenceToday: today,
        );
        expect(faster.status, equals(GoalProjectionStatus.onTrack));
        expect(faster.weeklyRateKg, lessThan(baseline.weeklyRateKg));
        expect(faster.daysToGoal!, lessThan(baseline.daysToGoal!));
      },
    );

    test('detects goalReached and insufficientData cleanly', () {
      final GoalProjectionResult insufficient =
          PredictiveAnalyticsEngine.projectGoalDate(
        profile: _profile(currentWeightKg: 80.0, targetWeightKg: 75.0),
        weightHistory: const <WeightLog>[
          WeightLog(id: 1, logDate: '2026-12-15', weightKg: 80.0),
        ],
        referenceToday: DateTime(2026, 12, 15),
      );
      expect(insufficient.status, equals(GoalProjectionStatus.insufficientData));

      final GoalProjectionResult reached =
          PredictiveAnalyticsEngine.projectGoalDate(
        profile: _profile(currentWeightKg: 75.1, targetWeightKg: 75.0),
        weightHistory: const <WeightLog>[
          WeightLog(id: 1, logDate: '2026-12-10', weightKg: 75.2),
          WeightLog(id: 2, logDate: '2026-12-15', weightKg: 75.0),
        ],
        referenceToday: DateTime(2026, 12, 15),
      );
      expect(reached.status, equals(GoalProjectionStatus.goalReached));
      expect(reached.daysToGoal, equals(0));
    });
  });

  group('PredictiveAnalyticsEngine — Nutrition Quality Score (0–100)', () {
    test('awards excellent score for high-protein, high-fiber, moderate-sodium day',
        () {
      final NutritionQualityScore quality =
          PredictiveAnalyticsEngine.calculateDailyQualityScore(
        consumed: const MacroTotals(
          calories: 2000.0,
          proteinGrams: 165.0, // 8.25 g / 100 kcal -> 40/40
          carbsGrams: 210.0,
          fatsGrams: 55.0,
          fiberGrams: 30.0, // >= 28 g -> 30/30
          sodiumMg: 1900.0, // <= 2300 mg -> 15/15
          sugarGrams: 28.0, // <= 50 g -> 15/15
        ),
        sodiumLimitMg: 2300.0,
      );

      expect(quality.hasData, isTrue);
      expect(quality.score, equals(100));
      expect(quality.tier, equals(NutritionQualityTier.excellent));
    });

    test('penalizes low protein, low fiber, excessive sodium & sugar', () {
      final NutritionQualityScore poor =
          PredictiveAnalyticsEngine.calculateDailyQualityScore(
        consumed: const MacroTotals(
          calories: 2200.0,
          proteinGrams: 40.0, // low density
          carbsGrams: 320.0,
          fatsGrams: 85.0,
          fiberGrams: 5.0,
          sodiumMg: 4200.0,
          sugarGrams: 110.0,
        ),
        sodiumLimitMg: 2300.0,
      );

      expect(poor.hasData, isTrue);
      expect(poor.score, lessThan(35));
      expect(poor.tier, equals(NutritionQualityTier.needsAttention));
    });
  });

  group('PredictiveAnalyticsEngine — 30-day Local Pattern Detection', () {
    test('detects high-sodium next-day weight spike and late-dinner correlation',
        () {
      final DateTime today = DateTime(2026, 12, 15);
      // Days 10 & 12: high sodium (3200 mg) + late dinner (22:30) -> next-day +0.7 kg
      // Days 11 & 13: normal sodium (1500 mg) + early dinner (19:00) -> next-day -0.2 kg
      final List<WeightLog> weights = <WeightLog>[
        const WeightLog(id: 1, logDate: '2026-12-10', weightKg: 80.0),
        const WeightLog(id: 2, logDate: '2026-12-11', weightKg: 80.7),
        const WeightLog(id: 3, logDate: '2026-12-12', weightKg: 80.5),
        const WeightLog(id: 4, logDate: '2026-12-13', weightKg: 81.2),
        const WeightLog(id: 5, logDate: '2026-12-14', weightKg: 81.0),
      ];

      DailyLogWithFood quick(
        int id,
        String date,
        double sodiumMg,
        int hour,
      ) {
        return DailyLogWithFood(
          log: DailyLog(
            id: id,
            logDate: date,
            mealType: 'dinner',
            foodId: null,
            quantity: 1.0,
            unitLabelEn: 'Quick Add',
            unitLabelEs: 'Entrada rápida',
            totalGrams: 0.0,
            customTitleEn: 'Meal',
            customTitleEs: 'Comida',
            quickCalories: 1900.0,
            quickProtein: 140.0,
            quickCarbs: 200.0,
            quickFats: 55.0,
            quickSodiumMg: sodiumMg,
            createdAt: DateTime(2026, 12, int.parse(date.split('-')[2]), hour),
          ),
          food: null,
        );
      }

      final List<DailyLogWithFood> logs = <DailyLogWithFood>[
        quick(1, '2026-12-10', 3200.0, 22),
        quick(2, '2026-12-11', 1500.0, 19),
        quick(3, '2026-12-12', 3100.0, 22),
        quick(4, '2026-12-13', 1400.0, 19),
      ];

      final List<LocalPatternInsight> insights =
          PredictiveAnalyticsEngine.detectPatterns(
        logs: logs,
        weightLogs: weights,
        profile: _profile(),
        referenceToday: today,
      );

      expect(
        insights.any(
          (LocalPatternInsight i) =>
              i.type == PatternInsightType.highSodiumWeightSpike &&
              i.primaryMetric > 0.5,
        ),
        isTrue,
      );
      expect(
        insights.any(
          (LocalPatternInsight i) =>
              i.type == PatternInsightType.lateDinnerWeightSpike &&
              i.primaryMetric > 0.5,
        ),
        isTrue,
      );
    });
  });
}
