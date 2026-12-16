import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';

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
    required this.food,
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
    final double factor = entry.log.totalGrams / 100.0;
    return LoggedFoodItem(
      log: entry.log,
      food: entry.food,
      calories: entry.food.caloriesPer100g * factor,
      proteinGrams: entry.food.proteinPer100g * factor,
      carbsGrams: entry.food.carbsPer100g * factor,
      fatsGrams: entry.food.fatsPer100g * factor,
      fiberGrams: entry.food.fiberPer100g * factor,
      sodiumMg: entry.food.sodiumMgPer100g * factor,
      sugarGrams: entry.food.sugarPer100g * factor,
      saturatedFatGrams: entry.food.saturatedFatPer100g * factor,
    );
  }

  final DailyLog log;
  final Food food;
  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double fiberGrams;
  final double sodiumMg;
  final double sugarGrams;
  final double saturatedFatGrams;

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

  String localizedName(String languageCode) =>
      languageCode == 'es' ? food.nameEs : food.nameEn;

  String localizedUnit(String languageCode) =>
      languageCode == 'es' ? log.unitLabelEs : log.unitLabelEn;
}

/// All logged food items and nutritional subtotals for one [MealType].
class MealSectionSummary {
  const MealSectionSummary({
    required this.mealType,
    required this.items,
    required this.totals,
  });

  final MealType mealType;
  final List<LoggedFoodItem> items;
  final MacroTotals totals;
}

/// Complete daily nutrition & hydration snapshot combining logs and user goals.
class DailyDashboardSummary {
  const DailyDashboardSummary({
    required this.dateIso,
    required this.consumed,
    required this.target,
    required this.meals,
    this.waterConsumedMl = 0,
    this.waterGoalMl = 2500,
    this.sodiumLimitMg = 2300.0,
  });

  final String dateIso;
  final MacroTotals consumed;
  final MacroTotals target;
  final Map<MealType, MealSectionSummary> meals;
  final int waterConsumedMl;
  final int waterGoalMl;
  final double sodiumLimitMg;

  double get remainingCalories => target.calories - consumed.calories;

  bool get isOverCalories => consumed.calories > target.calories;

  double get overCalories =>
      isOverCalories ? consumed.calories - target.calories : 0.0;

  double get calorieProgress => target.calories > 0
      ? (consumed.calories / target.calories).clamp(0.0, 1.0)
      : 0.0;

  double get proteinProgress => target.proteinGrams > 0
      ? (consumed.proteinGrams / target.proteinGrams).clamp(0.0, 1.0)
      : 0.0;

  double get carbsProgress => target.carbsGrams > 0
      ? (consumed.carbsGrams / target.carbsGrams).clamp(0.0, 1.0)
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
    meals[meal] = MealSectionSummary(
      mealType: meal,
      items: items,
      totals: mealTotals,
    );
    dailyConsumed = dailyConsumed + mealTotals;
  }

  final int waterConsumedMl = waterLogs.fold<int>(
    0,
    (int sum, WaterLog entry) => sum + entry.amountMl,
  );

  final MacroTotals target = profile == null
      ? MacroTotals.zero
      : MacroTotals(
          calories: profile.dailyCalories,
          proteinGrams: profile.proteinGrams,
          carbsGrams: profile.carbsGrams,
          fatsGrams: profile.fatsGrams,
        );

  return DailyDashboardSummary(
    dateIso: dateIso,
    consumed: dailyConsumed,
    target: target,
    meals: Map<MealType, MealSectionSummary>.unmodifiable(meals),
    waterConsumedMl: waterConsumedMl,
    waterGoalMl: profile?.dailyWaterGoalMl ?? 2500,
    sodiumLimitMg: profile?.dailySodiumLimitMg ?? 2300.0,
  );
}
