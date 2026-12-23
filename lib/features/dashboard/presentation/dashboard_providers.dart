import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/home_widget_service.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';

/// Currently selected local calendar date on the dashboard.
final StateProvider<DateTime> selectedDateProvider = StateProvider<DateTime>(
  (Ref ref) => normalizeLocalDate(DateTime.now()),
);

/// Local ISO-8601 (`YYYY-MM-DD`) string for [selectedDateProvider].
final Provider<String> selectedDateIsoProvider = Provider<String>(
  (Ref ref) => formatIsoDate(ref.watch(selectedDateProvider)),
);

/// Local Monday of the week currently containing [selectedDateProvider].
final Provider<DateTime> selectedWeekStartProvider = Provider<DateTime>(
  (Ref ref) => startOfWeekMonday(ref.watch(selectedDateProvider)),
);

/// Reactively streams 7-day calorie adherence (Monday–Sunday) for the active
/// week compared against the user's `dailyCalories` target.
final StreamProvider<List<DayAdherenceSummary>> weeklyAdherenceProvider =
    StreamProvider<List<DayAdherenceSummary>>((Ref ref) {
  final DateTime monday = ref.watch(selectedWeekStartProvider);
  final DateTime sunday = DateTime(monday.year, monday.month, monday.day + 6);
  final String startIso = formatIsoDate(monday);
  final String endIso = formatIsoDate(sunday);

  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  final DailyLogDao logDao = ref.watch(dailyLogDaoProvider);

  return logDao
      .watchLogsForDateRange(startIso, endIso)
      .map((List<DailyLogWithFood> logs) {
    return buildWeeklyAdherence(
      weekStartMonday: monday,
      profile: profile,
      logs: logs,
    );
  });
});

/// Reactively observes hydration entries for [selectedDateIsoProvider].
final StreamProvider<List<WaterLog>> waterLogsForDateProvider =
    StreamProvider<List<WaterLog>>((Ref ref) {
  final String dateIso = ref.watch(selectedDateIsoProvider);
  return ref.watch(waterLogDaoProvider).watchWaterForDate(dateIso);
});

/// Reactively observes daily active supplements and completion status for
/// [selectedDateIsoProvider].
final StreamProvider<List<SupplementDailyStatus>> supplementsForDateProvider =
    StreamProvider<List<SupplementDailyStatus>>((Ref ref) {
  final String dateIso = ref.watch(selectedDateIsoProvider);
  return ref.watch(supplementDaoProvider).watchActiveSupplementsForDate(dateIso);
});

/// Reactively observes daily FormLab workout summaries for
/// [selectedDateIsoProvider].
final StreamProvider<List<FormLabWorkoutSummary>> workoutsForDateProvider =
    StreamProvider<List<FormLabWorkoutSummary>>((Ref ref) {
  final String dateIso = ref.watch(selectedDateIsoProvider);
  return ref.watch(workoutLogDaoProvider).watchWorkoutsForDate(dateIso);
});

/// Reactively observes optional per-meal calorie and minimum protein goals.
final StreamProvider<Map<MealType, MealGoalTarget>> mealGoalsProvider =
    StreamProvider<Map<MealType, MealGoalTarget>>((Ref ref) {
  return ref.watch(mealGoalDaoProvider).watchMealGoals();
});

/// Reactively combines [userProfileProvider], [waterLogsForDateProvider],
/// [workoutsForDateProvider], [mealGoalsProvider], [appPreferencesProvider],
/// and [DailyLogDao.watchLogsForDate] to emit a [DailyDashboardSummary].
final StreamProvider<DailyDashboardSummary> dailyDashboardProvider =
    StreamProvider<DailyDashboardSummary>((Ref ref) {
  final String dateIso = ref.watch(selectedDateIsoProvider);
  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  final List<WaterLog> waterLogs =
      ref.watch(waterLogsForDateProvider).valueOrNull ?? const <WaterLog>[];
  final List<FormLabWorkoutSummary> workouts =
      ref.watch(workoutsForDateProvider).valueOrNull ??
          const <FormLabWorkoutSummary>[];
  final Map<MealType, MealGoalTarget> mealGoals =
      ref.watch(mealGoalsProvider).valueOrNull ??
          const <MealType, MealGoalTarget>{};
  final bool useNetCarbs = ref.watch(
    appPreferencesProvider.select((AppPreferences prefs) => prefs.useNetCarbs),
  );
  final DailyLogDao logDao = ref.watch(dailyLogDaoProvider);

  return logDao.watchLogsForDate(dateIso).map((List<DailyLogWithFood> logs) {
    final DailyDashboardSummary summary = buildDailyDashboardSummary(
      dateIso: dateIso,
      profile: profile,
      logs: logs,
      waterLogs: waterLogs,
      workouts: workouts,
      mealGoals: mealGoals,
      useNetCarbs: useNetCarbs,
    );
    if (dateIso == formatIsoDate(DateTime.now())) {
      unawaited(
        HomeWidgetService.syncDashboardSummary(
          summary,
          waterConsumedMl: summary.waterConsumedMl,
          waterGoalMl: summary.waterGoalMl,
        ),
      );
    }
    return summary;
  });
});
