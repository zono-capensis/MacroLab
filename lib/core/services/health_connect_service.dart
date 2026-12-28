import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart' as hc;

import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';

/// Daily physical activity snapshot read from Android Health Connect.
class DailyActivityMetrics {
  const DailyActivityMetrics({
    required this.steps,
    required this.activeCaloriesKcal,
  });

  final int steps;
  final double activeCaloriesKcal;
}

/// Normalized nutrition record payload ready to write to Health Connect.
class HealthNutritionPayload {
  const HealthNutritionPayload({
    required this.name,
    required this.mealType,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    this.fiberGrams = 0.0,
    this.sugarGrams = 0.0,
    this.saturatedFatGrams = 0.0,
    this.sodiumMg = 0.0,
  });

  final String name;
  final hc.MealType mealType;
  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double fiberGrams;
  final double sugarGrams;
  final double saturatedFatGrams;
  final double sodiumMg;

  /// Sodium converted from mg to grams as expected by Health Connect APIs.
  double get sodiumGrams => sodiumMg / 1000.0;
}

/// Pure Dart mappers between MacroLab models and Android Health Connect units.
abstract final class HealthConnectMapper {
  static hc.MealType toHealthMealType(MealType mealType) {
    return switch (mealType) {
      MealType.breakfast => hc.MealType.BREAKFAST,
      MealType.lunch => hc.MealType.LUNCH,
      MealType.dinner => hc.MealType.DINNER,
      MealType.snack => hc.MealType.SNACK,
    };
  }

  /// Converts milliliters (`ml`) to liters (`L`) for Health Connect `WATER`.
  static double mlToLiters(int amountMl) => amountMl <= 0 ? 0.0 : amountMl / 1000.0;

  /// Maps a FormLab workout modality string to a Health Connect activity type.
  static hc.HealthWorkoutActivityType toHealthWorkoutActivityType(
    String tipoEntreno,
  ) {
    final String normalized = tipoEntreno.trim().toLowerCase();
    if (normalized.contains('cardio') || normalized.contains('run') || normalized.contains('corr')) {
      return hc.HealthWorkoutActivityType.RUNNING;
    }
    if (normalized.contains('bici') || normalized.contains('cycl')) {
      return hc.HealthWorkoutActivityType.BIKING;
    }
    if (normalized.contains('hiit') || normalized.contains('cross')) {
      return hc.HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING;
    }
    if (normalized.contains('yoga') || normalized.contains('movil')) {
      return hc.HealthWorkoutActivityType.YOGA;
    }
    return hc.HealthWorkoutActivityType.STRENGTH_TRAINING;
  }

  static HealthNutritionPayload buildNutritionPayload({
    required String name,
    required MealType mealType,
    required MacroTotals totals,
  }) {
    return HealthNutritionPayload(
      name: name,
      mealType: toHealthMealType(mealType),
      calories: totals.calories,
      proteinGrams: totals.proteinGrams,
      carbsGrams: totals.carbsGrams,
      fatsGrams: totals.fatsGrams,
      fiberGrams: totals.fiberGrams,
      sugarGrams: totals.sugarGrams,
      saturatedFatGrams: totals.saturatedFatGrams,
      sodiumMg: totals.sodiumMg,
    );
  }
}

/// Optional Android Health Connect integration reading daily steps & active
/// calories and writing weight, hydration, and nutrition entries. Safely
/// degrades to a no-op on Linux/Desktop and web.
class HealthConnectService {
  HealthConnectService({hc.Health? healthClient})
      : _health = healthClient ?? hc.Health();

  final hc.Health _health;
  bool _configured = false;

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  static const List<hc.HealthDataType> _types = <hc.HealthDataType>[
    hc.HealthDataType.STEPS,
    hc.HealthDataType.ACTIVE_ENERGY_BURNED,
    hc.HealthDataType.WEIGHT,
    hc.HealthDataType.WATER,
    hc.HealthDataType.NUTRITION,
    hc.HealthDataType.WORKOUT,
  ];

  static const List<hc.HealthDataAccess> _permissions = <hc.HealthDataAccess>[
    hc.HealthDataAccess.READ,
    hc.HealthDataAccess.READ,
    hc.HealthDataAccess.READ_WRITE,
    hc.HealthDataAccess.READ_WRITE,
    hc.HealthDataAccess.READ_WRITE,
    hc.HealthDataAccess.READ_WRITE,
  ];

  Future<void> _ensureConfigured() async {
    if (!_configured && isSupported) {
      await _health.configure();
      _configured = true;
    }
  }

  Future<bool> requestAuthorization() async {
    if (!isSupported) {
      return false;
    }
    try {
      await _ensureConfigured();
      return await _health.requestAuthorization(
        _types,
        permissions: _permissions,
      );
    } catch (e, st) {
      AppLogger.error(
        'HealthConnectService',
        e,
        st,
        'Failed requesting Health Connect permissions',
      );
      return false;
    }
  }

  Future<DailyActivityMetrics?> readDailyActivity(DateTime date) async {
    if (!isSupported) {
      return null;
    }
    try {
      await _ensureConfigured();
      final DateTime start = DateTime(date.year, date.month, date.day);
      final DateTime end = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final int steps = await _health.getTotalStepsInInterval(start, end) ?? 0;
      final List<hc.HealthDataPoint> energyPoints =
          await _health.getHealthDataFromTypes(
        types: const <hc.HealthDataType>[
          hc.HealthDataType.ACTIVE_ENERGY_BURNED,
        ],
        startTime: start,
        endTime: end,
      );

      double activeKcal = 0.0;
      for (final hc.HealthDataPoint pt in energyPoints) {
        final hc.HealthValue value = pt.value;
        if (value is hc.NumericHealthValue) {
          activeKcal += value.numericValue.toDouble();
        }
      }

      return DailyActivityMetrics(
        steps: steps,
        activeCaloriesKcal: activeKcal,
      );
    } catch (e, st) {
      AppLogger.error(
        'HealthConnectService',
        e,
        st,
        'Failed reading daily activity from Health Connect',
      );
      return null;
    }
  }

  Future<bool> writeWeightKg(double weightKg, DateTime at) async {
    if (!isSupported || weightKg <= 0) {
      return false;
    }
    try {
      await _ensureConfigured();
      return await _health.writeHealthData(
        value: weightKg,
        type: hc.HealthDataType.WEIGHT,
        startTime: at,
        endTime: at,
      );
    } catch (e, st) {
      AppLogger.error(
        'HealthConnectService',
        e,
        st,
        'Failed writing weight to Health Connect',
      );
      return false;
    }
  }

  Future<bool> writeWaterMl(int amountMl, DateTime at) async {
    if (!isSupported || amountMl <= 0) {
      return false;
    }
    try {
      await _ensureConfigured();
      return await _health.writeHealthData(
        value: HealthConnectMapper.mlToLiters(amountMl),
        type: hc.HealthDataType.WATER,
        startTime: at,
        endTime: at,
      );
    } catch (e, st) {
      AppLogger.error(
        'HealthConnectService',
        e,
        st,
        'Failed writing water intake to Health Connect',
      );
      return false;
    }
  }

  Future<bool> writeNutrition(
    HealthNutritionPayload payload,
    DateTime at,
  ) async {
    if (!isSupported || payload.calories <= 0) {
      return false;
    }
    try {
      await _ensureConfigured();
      return await _health.writeMeal(
        mealType: payload.mealType,
        startTime: at,
        endTime: at.add(const Duration(minutes: 1)),
        caloriesConsumed: payload.calories,
        protein: payload.proteinGrams,
        carbohydrates: payload.carbsGrams,
        fatTotal: payload.fatsGrams,
        fiber: payload.fiberGrams,
        sugar: payload.sugarGrams,
        fatSaturated: payload.saturatedFatGrams,
        sodium: payload.sodiumGrams,
        name: payload.name,
      );
    } catch (e, st) {
      AppLogger.error(
        'HealthConnectService',
        e,
        st,
        'Failed writing nutrition meal to Health Connect',
      );
      return false;
    }
  }

  /// Optionally writes an imported FormLab workout session to Android Health
  /// Connect (`WORKOUT` with estimated burned calories).
  Future<bool> writeFormLabWorkout(FormLabWorkoutSummary summary) async {
    if (!isSupported || summary.caloriasEstimadas <= 0) {
      return false;
    }
    try {
      await _ensureConfigured();
      final DateTime baseDay = DateTime.tryParse(summary.fecha) ?? DateTime.now();
      final DateTime start = DateTime(baseDay.year, baseDay.month, baseDay.day, 12);
      final int safeDuration =
          summary.duracionMinutos > 0 ? summary.duracionMinutos : 30;
      final DateTime end = start.add(Duration(minutes: safeDuration));

      return await _health.writeWorkoutData(
        activityType: HealthConnectMapper.toHealthWorkoutActivityType(
          summary.tipoEntreno,
        ),
        start: start,
        end: end,
        totalEnergyBurned: summary.caloriasEstimadas.round(),
        title: 'FormLab · ${summary.tipoEntreno}',
      );
    } catch (e, st) {
      AppLogger.error(
        'HealthConnectService',
        e,
        st,
        'Failed writing FormLab workout to Health Connect',
      );
      return false;
    }
  }
}

final Provider<HealthConnectService> healthConnectServiceProvider =
    Provider<HealthConnectService>((Ref ref) => HealthConnectService());

/// Reads daily steps and active calories from Health Connect only when the user
/// has opted in on Android.
final FutureProvider<DailyActivityMetrics?> dailyActivityMetricsProvider =
    FutureProvider<DailyActivityMetrics?>((Ref ref) async {
  final bool enabled = ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.healthConnectEnabled),
  );
  final HealthConnectService service = ref.watch(healthConnectServiceProvider);
  if (!enabled || !service.isSupported) {
    return null;
  }
  final DateTime selectedDate = ref.watch(selectedDateProvider);
  return service.readDailyActivity(selectedDate);
});
