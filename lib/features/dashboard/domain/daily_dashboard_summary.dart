import 'dart:math' as math;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';

/// Meal sections displayed in fixed chronological order on the daily dashboard.
enum MealType {
  breakfast('breakfast'),
  lunch('lunch'),
  dinner('dinner'),
  snack('snack');

  const MealType(this.storageValue);

  final String storageValue;

  static MealType fromStorage(String value) {
    return MealType.values.firstWhere(
      (MealType meal) => meal.storageValue == value,
      orElse: () => MealType.snack,
    );
  }
}

/// Immutable aggregate of energy, macronutrients, and key micronutrients.
class MacroTotals {
  const MacroTotals({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    this.fiberGrams = 0.0,
    this.sodiumMg = 0.0,
    this.sugarGrams = 0.0,
    this.saturatedFatGrams = 0.0,
  });

  static const MacroTotals zero = MacroTotals(
    calories: 0.0,
    proteinGrams: 0.0,
    carbsGrams: 0.0,
    fatsGrams: 0.0,
  );

  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double fiberGrams;
  final double sodiumMg;
  final double sugarGrams;
  final double saturatedFatGrams;

  /// Net carbohydrates calculated as `max(0, carbsGrams - fiberGrams)`.
  double get netCarbsGrams => math.max(0.0, carbsGrams - fiberGrams);

  /// Returns either net carbs or total carbs according to [useNetCarbs].
  double displayedCarbsGrams({required bool useNetCarbs}) =>
      useNetCarbs ? netCarbsGrams : carbsGrams;

  MacroTotals operator +(MacroTotals other) {
    return MacroTotals(
      calories: calories + other.calories,
      proteinGrams: proteinGrams + other.proteinGrams,
      carbsGrams: carbsGrams + other.carbsGrams,
      fatsGrams: fatsGrams + other.fatsGrams,
      fiberGrams: fiberGrams + other.fiberGrams,
      sodiumMg: sodiumMg + other.sodiumMg,
      sugarGrams: sugarGrams + other.sugarGrams,
      saturatedFatGrams: saturatedFatGrams + other.saturatedFatGrams,
    );
  }
}

/// A single logged food entry with its portion-scaled nutritional breakdown.
class LoggedFoodItem {
  const LoggedFoodItem({
    required this.log,
    this.food,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    this.fiberGrams = 0.0,
    this.sodiumMg = 0.0,
    this.sugarGrams = 0.0,
    this.saturatedFatGrams = 0.0,
  });

  factory LoggedFoodItem.fromJoin(DailyLogWithFood entry) {
    return LoggedFoodItem(
      log: entry.log,
      food: entry.food,
      calories: entry.calories,
      proteinGrams: entry.protein,
      carbsGrams: entry.carbs,
      fatsGrams: entry.fats,
      fiberGrams: entry.fiber,
      sodiumMg: entry.sodiumMg,
      sugarGrams: entry.sugar,
      saturatedFatGrams: entry.saturatedFat,
    );
  }

  final DailyLog log;
  final Food? food;
  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double fiberGrams;
  final double sodiumMg;
  final double sugarGrams;
  final double saturatedFatGrams;

  /// Net carbohydrates calculated as `max(0, carbsGrams - fiberGrams)`.
  double get netCarbsGrams => math.max(0.0, carbsGrams - fiberGrams);

  /// Returns either net carbs or total carbs according to [useNetCarbs].
  double displayedCarbsGrams({required bool useNetCarbs}) =>
      useNetCarbs ? netCarbsGrams : carbsGrams;

  bool get isQuickAdd => log.foodId == null || food == null;

  MacroTotals get totals => MacroTotals(
        calories: calories,
        proteinGrams: proteinGrams,
        carbsGrams: carbsGrams,
        fatsGrams: fatsGrams,
        fiberGrams: fiberGrams,
        sodiumMg: sodiumMg,
        sugarGrams: sugarGrams,
        saturatedFatGrams: saturatedFatGrams,
      );

  /// Grams represented by a single logged unit (`1.0` quantity).
  double get gramsPerUnit =>
      log.quantity > 0 ? log.totalGrams / log.quantity : log.totalGrams;

  String localizedName(String languageCode) {
    if (food != null) {
      if (languageCode == 'es') {
        return food!.nameEs.trim().isNotEmpty ? food!.nameEs : food!.nameEn;
      }
      return food!.nameEn.trim().isNotEmpty ? food!.nameEn : food!.nameEs;
    }
    final String? title =
        languageCode == 'es' ? log.customTitleEs : log.customTitleEn;
    if (title != null && title.trim().isNotEmpty) {
      return title.trim();
    }
    return languageCode == 'es' ? log.unitLabelEs : log.unitLabelEn;
  }

  String localizedUnit(String languageCode) =>
      languageCode == 'es' ? log.unitLabelEs : log.unitLabelEn;
}

/// All logged food items, nutritional subtotals, and optional per-meal goals
/// for one [MealType].
class MealSectionSummary {
  const MealSectionSummary({
    required this.mealType,
    required this.items,
    required this.totals,
    this.targetCalories,
    this.minProteinGrams,
  });

  final MealType mealType;
  final List<LoggedFoodItem> items;
  final MacroTotals totals;
  final double? targetCalories;
  final double? minProteinGrams;

  bool get hasCalorieGoal => targetCalories != null && targetCalories! > 0;

  bool get hasMinProteinGoal => minProteinGrams != null && minProteinGrams! > 0;

  bool get hasGoal => hasCalorieGoal || hasMinProteinGoal;

  double get calorieGoalProgress => hasCalorieGoal
      ? (totals.calories / targetCalories!).clamp(0.0, 1.0)
      : 0.0;

  bool get isOverCalorieGoal =>
      hasCalorieGoal && totals.calories > targetCalories!;

  double get proteinGoalProgress => hasMinProteinGoal
      ? (totals.proteinGrams / minProteinGrams!).clamp(0.0, 1.0)
      : 0.0;

  bool get metMinProteinGoal =>
      hasMinProteinGoal && totals.proteinGrams >= minProteinGrams!;
}

/// Complete daily nutrition, hydration, and FormLab workout snapshot combining
/// logs and user goals.
class DailyDashboardSummary {
  const DailyDashboardSummary({
    required this.dateIso,
    required this.consumed,
    required this.target,
    required this.meals,
    this.waterConsumedMl = 0,
    this.waterGoalMl = 2500,
    this.sodiumLimitMg = 2300.0,
    this.isTrainingDay = false,
    this.workouts = const <FormLabWorkoutSummary>[],
    this.workoutBudgetImpact,
    this.useNetCarbs = false,
  });

  final String dateIso;
  final MacroTotals consumed;
  final MacroTotals target;
  final Map<MealType, MealSectionSummary> meals;
  final int waterConsumedMl;
  final int waterGoalMl;
  final double sodiumLimitMg;
  final bool isTrainingDay;
  final List<FormLabWorkoutSummary> workouts;
  final WorkoutBudgetImpact? workoutBudgetImpact;
  final bool useNetCarbs;

  /// Total estimated calories burned across imported FormLab workouts on this day.
  double get workoutBurnedCalories =>
      workoutBudgetImpact?.burnedCalories ??
      workouts.fold<double>(
        0.0,
        (double sum, FormLabWorkoutSummary w) => sum + w.caloriasEstimadas,
      );

  /// Goal-adjusted calories added back to the daily budget from imported workouts.
  double get workoutBudgetBonusCalories =>
      workoutBudgetImpact?.budgetBonusCalories ?? 0.0;

  /// Effective daily calorie budget combining base target + workout adjustment.
  double get effectiveTargetCalories =>
      target.calories + workoutBudgetBonusCalories;

  /// Most recent non-null FormLab readiness score (`0–100`) recorded for this day.
  int? get latestReadinessScore {
    for (int i = workouts.length - 1; i >= 0; i--) {
      if (workouts[i].readinessScore != null) {
        return workouts[i].readinessScore;
      }
    }
    return null;
  }

  double get remainingCalories => effectiveTargetCalories - consumed.calories;

  bool get isOverCalories => consumed.calories > effectiveTargetCalories;

  double get overCalories =>
      isOverCalories ? consumed.calories - effectiveTargetCalories : 0.0;

  double get calorieProgress => effectiveTargetCalories > 0
      ? (consumed.calories / effectiveTargetCalories).clamp(0.0, 1.0)
      : 0.0;

  double get proteinProgress => target.proteinGrams > 0
      ? (consumed.proteinGrams / target.proteinGrams).clamp(0.0, 1.0)
      : 0.0;

  /// Displayed carbohydrate grams (`net` when [useNetCarbs] is enabled, else `total`).
  double get displayedCarbsGrams =>
      consumed.displayedCarbsGrams(useNetCarbs: useNetCarbs);

  double get carbsProgress => target.carbsGrams > 0
      ? (displayedCarbsGrams / target.carbsGrams).clamp(0.0, 1.0)
      : 0.0;

  double get fatsProgress => target.fatsGrams > 0
      ? (consumed.fatsGrams / target.fatsGrams).clamp(0.0, 1.0)
      : 0.0;

  double get waterProgress =>
      waterGoalMl > 0 ? (waterConsumedMl / waterGoalMl).clamp(0.0, 1.0) : 0.0;

  bool get isOverSodium => consumed.sodiumMg > sodiumLimitMg;

  double get sodiumProgress => sodiumLimitMg > 0
      ? (consumed.sodiumMg / sodiumLimitMg).clamp(0.0, 1.0)
      : 0.0;
}

/// Pure function grouping joined [DailyLogWithFood] rows by [MealType] and
/// computing per-meal subtotals, micronutrients, and hydration totals.
DailyDashboardSummary buildDailyDashboardSummary({
  required String dateIso,
  required UserProfile? profile,
  required List<DailyLogWithFood> logs,
  List<WaterLog> waterLogs = const <WaterLog>[],
  List<FormLabWorkoutSummary> workouts = const <FormLabWorkoutSummary>[],
  Map<MealType, MealGoalTarget> mealGoals = const <MealType, MealGoalTarget>{},
  bool useNetCarbs = false,
}) {
  final Map<MealType, List<LoggedFoodItem>> grouped =
      <MealType, List<LoggedFoodItem>>{
    for (final MealType meal in MealType.values) meal: <LoggedFoodItem>[],
  };

  for (final DailyLogWithFood entry in logs) {
    final MealType meal = MealType.fromStorage(entry.log.mealType);
    grouped[meal]!.add(LoggedFoodItem.fromJoin(entry));
  }

  final Map<MealType, MealSectionSummary> meals =
      <MealType, MealSectionSummary>{};
  MacroTotals dailyConsumed = MacroTotals.zero;

  for (final MealType meal in MealType.values) {
    final List<LoggedFoodItem> items =
        List<LoggedFoodItem>.unmodifiable(grouped[meal]!);
    MacroTotals mealTotals = MacroTotals.zero;
    for (final LoggedFoodItem item in items) {
      mealTotals = mealTotals + item.totals;
    }
    final MealGoalTarget? mealGoal = mealGoals[meal];
    meals[meal] = MealSectionSummary(
      mealType: meal,
      items: items,
      totals: mealTotals,
      targetCalories: mealGoal?.targetCalories,
      minProteinGrams: mealGoal?.minProteinGrams,
    );
    dailyConsumed = dailyConsumed + mealTotals;
  }

  final int waterConsumedMl = waterLogs.fold<int>(
    0,
    (int sum, WaterLog entry) => sum + entry.amountMl,
  );

  final DateTime parsedDate =
      DateTime.tryParse(dateIso) ?? normalizeLocalDate(DateTime.now());
  final EffectiveDailyTargets? effective = profile == null
      ? null
      : PhysiologyEngine.calculateEffectiveTargetsForDate(
          profile: profile,
          date: parsedDate,
        );

  final MacroTotals target = effective == null
      ? MacroTotals.zero
      : MacroTotals(
          calories: effective.calories,
          proteinGrams: effective.proteinGrams,
          carbsGrams: effective.carbsGrams,
          fatsGrams: effective.fatsGrams,
        );

  final double totalWorkoutBurn = workouts.fold<double>(
    0.0,
    (double sum, FormLabWorkoutSummary w) => sum + w.caloriasEstimadas,
  );
  final WorkoutBudgetImpact? budgetImpact = totalWorkoutBurn > 0
      ? WorkoutBudgetImpact.calculate(
          burnedCalories: totalWorkoutBurn,
          goalStorageValue: profile?.goal,
        )
      : null;

  return DailyDashboardSummary(
    dateIso: dateIso,
    consumed: dailyConsumed,
    target: target,
    meals: Map<MealType, MealSectionSummary>.unmodifiable(meals),
    waterConsumedMl: waterConsumedMl,
    waterGoalMl: profile?.dailyWaterGoalMl ?? 2500,
    sodiumLimitMg: profile?.dailySodiumLimitMg ?? 2300.0,
    isTrainingDay: (effective?.isTrainingDay ?? false) || workouts.isNotEmpty,
    workouts: List<FormLabWorkoutSummary>.unmodifiable(workouts),
    workoutBudgetImpact: budgetImpact,
    useNetCarbs: useNetCarbs,
  );
}

/// Calorie adherence bucket for a single day in the 7-day weekly strip.
enum DayAdherenceStatus {
  /// No calories logged yet on that day.
  empty,

  /// Logged calories are below 90% of daily goal.
  under,

  /// Logged calories are within ±10% of daily goal (`[90%, 110%]`).
  onTarget,

  /// Logged calories exceed 110% of daily goal.
  over,
}

/// Adherence snapshot for one calendar day in the active Monday–Sunday week.
class DayAdherenceSummary {
  const DayAdherenceSummary({
    required this.date,
    required this.dateIso,
    required this.consumedCalories,
    required this.targetCalories,
  });

  final DateTime date;
  final String dateIso;
  final double consumedCalories;
  final double targetCalories;

  double get progress => targetCalories > 0
      ? (consumedCalories / targetCalories).clamp(0.0, 1.0)
      : 0.0;

  DayAdherenceStatus get status {
    if (consumedCalories <= 0) {
      return DayAdherenceStatus.empty;
    }
    if (targetCalories <= 0) {
      return DayAdherenceStatus.under;
    }
    final double ratio = consumedCalories / targetCalories;
    if (ratio > 1.10) {
      return DayAdherenceStatus.over;
    }
    if (ratio >= 0.90) {
      return DayAdherenceStatus.onTarget;
    }
    return DayAdherenceStatus.under;
  }
}

/// Returns the local Monday (`00:00`) of the ISO week containing [date].
DateTime startOfWeekMonday(DateTime date) {
  final DateTime normalized = normalizeLocalDate(date);
  return DateTime(
    normalized.year,
    normalized.month,
    normalized.day - (normalized.weekday - DateTime.monday),
  );
}

/// Pure function producing 7 chronological [DayAdherenceSummary] entries
/// (Monday through Sunday) from a week's joined logs and active [UserProfile].
List<DayAdherenceSummary> buildWeeklyAdherence({
  required DateTime weekStartMonday,
  required UserProfile? profile,
  required List<DailyLogWithFood> logs,
}) {
  final DateTime monday = startOfWeekMonday(weekStartMonday);

  final Map<String, double> caloriesByDate = <String, double>{};
  for (final DailyLogWithFood entry in logs) {
    caloriesByDate[entry.log.logDate] =
        (caloriesByDate[entry.log.logDate] ?? 0.0) + entry.calories;
  }

  return List<DayAdherenceSummary>.unmodifiable(
    List<DayAdherenceSummary>.generate(7, (int index) {
      final DateTime day = DateTime(monday.year, monday.month, monday.day + index);
      final String iso = formatIsoDate(day);
      final double dayTarget = profile == null
          ? 0.0
          : PhysiologyEngine.calculateEffectiveTargetsForDate(
              profile: profile,
              date: day,
            ).calories;
      return DayAdherenceSummary(
        date: day,
        dateIso: iso,
        consumedCalories: caloriesByDate[iso] ?? 0.0,
        targetCalories: dayTarget,
      );
    }),
  );
}
