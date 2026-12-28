import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/domain/adaptive_energy_engine.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/features/progress/domain/adherence_analytics.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';

/// Reactively streams chronological body weight logs from Drift.
final StreamProvider<List<WeightLog>> weightHistoryProvider =
    StreamProvider<List<WeightLog>>((Ref ref) {
  return ref.watch(weightLogDaoProvider).watchWeightHistory();
});

/// Reactively streams chronological anthropometric body measurements from Drift.
final StreamProvider<List<BodyMeasurement>> bodyMeasurementsProvider =
    StreamProvider<List<BodyMeasurement>>((Ref ref) {
  return ref.watch(bodyMeasurementDaoProvider).watchMeasurements();
});

/// Reactively streams local clinical laboratory biomarkers (newest first).
final StreamProvider<List<Biomarker>> biomarkersProvider =
    StreamProvider<List<Biomarker>>((Ref ref) {
  return ref.watch(biomarkerDaoProvider).watchAllBiomarkers();
});

/// Reactively streams up to 365 days of daily food logs for cross-charting
/// against multi-month clinical biomarker lab trends.
final StreamProvider<List<DailyLogWithFood>> biomarkerNutritionLogsProvider =
    StreamProvider<List<DailyLogWithFood>>((Ref ref) {
  final DateTime today = normalizeLocalDate(DateTime.now());
  final DateTime start = DateTime(today.year, today.month, today.day - 365);
  return ref
      .watch(dailyLogDaoProvider)
      .watchLogsForDateRange(formatIsoDate(start), formatIsoDate(today));
});

/// Reactively streams the last 30 days of food logs for adaptive coaching and
/// adherence analytics.
final StreamProvider<List<DailyLogWithFood>> last30DaysLogsProvider =
    StreamProvider<List<DailyLogWithFood>>((Ref ref) {
  final DateTime today = normalizeLocalDate(DateTime.now());
  final DateTime start = DateTime(today.year, today.month, today.day - 29);
  return ref
      .watch(dailyLogDaoProvider)
      .watchLogsForDateRange(formatIsoDate(start), formatIsoDate(today));
});

/// Evaluates weekly adaptive coaching recommendation from the active profile,
/// weight history, and last 14 days of calorie logs.
final Provider<AdaptiveCoachingRecommendation?> adaptiveCoachingProvider =
    Provider<AdaptiveCoachingRecommendation?>((Ref ref) {
  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  if (profile == null) {
    return null;
  }

  final List<WeightLog> weights =
      ref.watch(weightHistoryProvider).valueOrNull ?? const <WeightLog>[];
  final List<DailyLogWithFood> logs =
      ref.watch(last30DaysLogsProvider).valueOrNull ??
          const <DailyLogWithFood>[];

  final Map<String, double> caloriesByDate = <String, double>{};
  for (final DailyLogWithFood entry in logs) {
    caloriesByDate[entry.log.logDate] =
        (caloriesByDate[entry.log.logDate] ?? 0.0) + entry.calories;
  }

  return PhysiologyEngine.evaluateAdaptiveCoaching(
    profile: profile,
    weightLogs: weights,
    dailyCaloriesByDate: caloriesByDate,
    referenceToday: DateTime.now(),
  );
});

/// Estimates longitudinal real-world TDEE via [AdaptiveEnergyEngine] from the
/// user's EWMA-smoothed weight trend and last 30 days of logged calorie intake.
final Provider<AdaptiveEnergyEstimate?> adaptiveEnergyProvider =
    Provider<AdaptiveEnergyEstimate?>((Ref ref) {
  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  if (profile == null) {
    return null;
  }

  final List<WeightLog> weights =
      ref.watch(weightHistoryProvider).valueOrNull ?? const <WeightLog>[];
  final List<DailyLogWithFood> logs =
      ref.watch(last30DaysLogsProvider).valueOrNull ??
          const <DailyLogWithFood>[];

  final Map<String, double> caloriesByDate = <String, double>{};
  for (final DailyLogWithFood entry in logs) {
    caloriesByDate[entry.log.logDate] =
        (caloriesByDate[entry.log.logDate] ?? 0.0) + entry.calories;
  }

  final List<DailyWeightSample> weightSamples = weights
      .map(
        (WeightLog w) => DailyWeightSample(
          dateIso: w.logDate,
          weightKg: w.weightKg,
        ),
      )
      .toList();

  final List<DailyCalorieSample> calorieSamples = caloriesByDate.entries
      .map(
        (MapEntry<String, double> e) => DailyCalorieSample(
          dateIso: e.key,
          calories: e.value,
        ),
      )
      .toList();

  return AdaptiveEnergyEngine.estimate(
    sex: Sex.fromStorage(profile.sex),
    age: profile.age,
    heightCm: profile.heightCm,
    currentWeightKg: profile.currentWeightKg,
    activityLevel: ActivityLevel.fromStorage(profile.activityLevel),
    goal: FitnessGoal.fromStorage(profile.goal),
    currentDailyCalorieTarget: profile.dailyCalories,
    weightSamples: weightSamples,
    calorieSamples: calorieSamples,
    referenceDate: DateTime.now(),
  );
});

/// Computes 7-day and 30-day adherence analytics from the last 30 days of logs.
final Provider<AdherenceAnalyticsReport> adherenceAnalyticsProvider =
    Provider<AdherenceAnalyticsReport>((Ref ref) {
  final List<DailyLogWithFood> logs =
      ref.watch(last30DaysLogsProvider).valueOrNull ??
          const <DailyLogWithFood>[];
  return AdherenceAnalyticsEngine.compute(
    logs: logs,
    referenceToday: DateTime.now(),
  );
});

/// Selected daily calorie delta (`-200`, `0`, `+200`) for "what-if" goal
/// projection simulation in `ProgressScreen`.
final StateProvider<int> simulatedCalorieDeltaProvider = StateProvider<int>(
  (Ref ref) => 0,
);

/// Computes the weighted regression + exponential smoothing goal date
/// projection for the active profile.
final Provider<GoalProjectionResult?> goalProjectionProvider =
    Provider<GoalProjectionResult?>((Ref ref) {
  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  if (profile == null) {
    return null;
  }
  final List<WeightLog> history =
      ref.watch(weightHistoryProvider).valueOrNull ?? const <WeightLog>[];
  final List<DailyLogWithFood> logs =
      ref.watch(last30DaysLogsProvider).valueOrNull ??
          const <DailyLogWithFood>[];
  final int delta = ref.watch(simulatedCalorieDeltaProvider);

  return PredictiveAnalyticsEngine.projectGoalDate(
    profile: profile,
    weightHistory: history,
    recentLogs: logs,
    simulatedCalorieDelta: delta.toDouble(),
    referenceToday: DateTime.now(),
  );
});

/// Detects actionable 30-day local nutrition/weight correlations.
final Provider<List<LocalPatternInsight>> localPatternInsightsProvider =
    Provider<List<LocalPatternInsight>>((Ref ref) {
  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  final List<WeightLog> history =
      ref.watch(weightHistoryProvider).valueOrNull ?? const <WeightLog>[];
  final List<DailyLogWithFood> logs =
      ref.watch(last30DaysLogsProvider).valueOrNull ??
          const <DailyLogWithFood>[];

  return PredictiveAnalyticsEngine.detectPatterns(
    logs: logs,
    weightLogs: history,
    profile: profile,
    referenceToday: DateTime.now(),
  );
});

/// Selected rolling window (`7` or `30` days) for Top Contributors by Nutrient.
final StateProvider<int> topContributorsWindowProvider = StateProvider<int>(
  (Ref ref) => 7,
);

/// Selected nutrient for Top Contributors by Nutrient in `ProgressScreen`.
final StateProvider<ContributorNutrient> topContributorsNutrientProvider =
    StateProvider<ContributorNutrient>(
  (Ref ref) => ContributorNutrient.protein,
);

/// Reactively queries the Top 5 food contributors for the active nutrient and
/// date window directly via SQL aggregation in [DailyLogDao].
final StreamProvider<TopNutrientContributorsReport> topContributorsProvider =
    StreamProvider<TopNutrientContributorsReport>((Ref ref) {
  final int windowDays = ref.watch(topContributorsWindowProvider);
  final ContributorNutrient nutrient =
      ref.watch(topContributorsNutrientProvider);
  final DateTime today = normalizeLocalDate(DateTime.now());
  final DateTime start =
      DateTime(today.year, today.month, today.day - (windowDays - 1));

  return ref.watch(dailyLogDaoProvider).watchTopNutrientContributors(
        nutrient: nutrient,
        startDateIso: formatIsoDate(start),
        endDateIso: formatIsoDate(today),
        windowDays: windowDays,
        limit: 5,
      );
});
