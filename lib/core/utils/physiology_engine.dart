import 'dart:math' as math;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';

/// Effective daily nutrition targets after applying weekly training-day
/// cycling and any accepted adaptive coaching calorie adjustment.
class EffectiveDailyTargets {
  const EffectiveDailyTargets({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.isTrainingDay,
    required this.appliedCalorieDelta,
  });

  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final bool isTrainingDay;
  final double appliedCalorieDelta;
}

/// Anthropometric body composition estimated using the U.S. Navy circumference
/// method.
class BodyCompositionEstimate {
  const BodyCompositionEstimate({
    required this.bodyFatPercent,
    required this.fatMassKg,
    required this.leanBodyMassKg,
  });

  final double bodyFatPercent;
  final double fatMassKg;
  final double leanBodyMassKg;
}

/// Semantic reason behind an [AdaptiveCoachingRecommendation].
enum CoachingReason {
  loseTooSlow,
  loseTooFast,
  recompGainingWeight,
  recompLosingTooFast,
  gainTooSlow,
  gainTooFast,
  maintainDriftingUp,
  maintainDriftingDown,
}

/// Weekly adaptive coaching suggestion based on 14-day smoothed weight trend
/// and real calorie logging adherence.
class AdaptiveCoachingRecommendation {
  const AdaptiveCoachingRecommendation({
    required this.suggestedDeltaCalories,
    required this.reason,
    required this.weeklyWeightDeltaKg,
    required this.adherenceRatio,
    required this.loggedDaysCount,
    required this.averageLoggedCalories,
  });

  /// Safe adjustment clamped between `-150` and `+150` kcal/day.
  final double suggestedDeltaCalories;
  final CoachingReason reason;
  final double weeklyWeightDeltaKg;
  final double adherenceRatio;
  final int loggedDaysCount;
  final double averageLoggedCalories;
}

/// Pure Dart physiology & adaptive coaching calculations (no Flutter imports).
abstract final class PhysiologyEngine {
  static const double _ln10 = math.ln10;
  static const double _minFemaleCalories = 1200.0;
  static const double _minMaleCalories = 1500.0;
  static const double _minCarbsGrams = 50.0;

  static double _log10(double value) => math.log(value) / _ln10;

  /// Parses a comma-separated ISO weekday mask (e.g. `'1,3,5'` for Mon/Wed/Fri)
  /// into a normalized set of valid weekdays (`1..7`).
  static Set<int> parseTrainingDaysMask(String mask) {
    final Set<int> result = <int>{};
    for (final String token in mask.split(',')) {
      final int? parsed = int.tryParse(token.trim());
      if (parsed != null && parsed >= 1 && parsed <= 7) {
        result.add(parsed);
      }
    }
    return result;
  }

  /// Formats a set of ISO weekdays (`1..7`) into a sorted comma-separated mask.
  static String formatTrainingDaysMask(Set<int> weekdays) {
    final List<int> sorted = weekdays
        .where((int d) => d >= 1 && d <= 7)
        .toList()
      ..sort();
    return sorted.join(',');
  }

  /// Returns `true` when [date]'s weekday is enabled in [trainingDaysMask].
  static bool isTrainingDay({
    required DateTime date,
    required String trainingDaysMask,
  }) {
    return parseTrainingDaysMask(trainingDaysMask).contains(date.weekday);
  }

  /// Calculates effective daily calories and macros for [date] by applying
  /// `profile.adaptiveCalorieAdjustment` plus training-day calorie/carb bonuses
  /// whenever [date] falls on a configured training weekday.
  static EffectiveDailyTargets calculateEffectiveTargetsForDate({
    required UserProfile profile,
    required DateTime date,
  }) {
    final bool trainingDay = isTrainingDay(
      date: date,
      trainingDaysMask: profile.trainingDaysMask,
    );
    final double trainingCalBonus =
        trainingDay ? profile.trainingDayCalorieBonus : 0.0;
    final double trainingCarbBonus =
        trainingDay ? profile.trainingDayCarbBonusGrams : 0.0;

    final double minSafeCalories = profile.sex == 'female'
        ? _minFemaleCalories
        : _minMaleCalories;

    final double rawDelta =
        profile.adaptiveCalorieAdjustment + trainingCalBonus;
    final double effectiveCalories = rawDelta < 0
        ? math.max(minSafeCalories, profile.dailyCalories + rawDelta)
        : math.max(0.0, profile.dailyCalories + rawDelta);
    final double appliedDelta = effectiveCalories - profile.dailyCalories;

    // Keep protein and fats stable; allocate adaptive + training deltas to carbs
    // (preferring explicit trainingDayCarbBonusGrams when configured).
    final double effectiveTrainingCarbs = trainingCarbBonus > 0
        ? trainingCarbBonus
        : (trainingCalBonus / 4.0);
    final double adaptiveCarbs = profile.adaptiveCalorieAdjustment / 4.0;
    final double carbDelta = effectiveTrainingCarbs + adaptiveCarbs;
    final double effectiveCarbs = carbDelta == 0.0
        ? profile.carbsGrams
        : math.max(_minCarbsGrams, profile.carbsGrams + carbDelta);

    return EffectiveDailyTargets(
      calories: effectiveCalories,
      proteinGrams: profile.proteinGrams,
      carbsGrams: effectiveCarbs,
      fatsGrams: profile.fatsGrams,
      isTrainingDay: trainingDay,
      appliedCalorieDelta: appliedDelta,
    );
  }

  /// Estimates body fat percentage and lean body mass using the U.S. Navy
  /// circumference formula (all lengths in centimeters, weight in kg).
  ///
  /// Returns `null` if required inputs are missing or geometrically invalid
  /// (e.g. `waistCm <= neckCm` for men, or missing `hipCm` for women).
  static BodyCompositionEstimate? estimateBodyComposition({
    required Sex sex,
    required double heightCm,
    required double weightKg,
    required double waistCm,
    required double neckCm,
    double? hipCm,
  }) {
    if (heightCm <= 0 || weightKg <= 0 || waistCm <= 0 || neckCm <= 0) {
      return null;
    }

    late final double rawBodyFatPct;
    switch (sex) {
      case Sex.male:
        final double diff = waistCm - neckCm;
        if (diff <= 0) {
          return null;
        }
        final double denominator =
            1.0324 - (0.19077 * _log10(diff)) + (0.15456 * _log10(heightCm));
        if (denominator <= 0) {
          return null;
        }
        rawBodyFatPct = (495.0 / denominator) - 450.0;
      case Sex.female:
        if (hipCm == null || hipCm <= 0) {
          return null;
        }
        final double diff = waistCm + hipCm - neckCm;
        if (diff <= 0) {
          return null;
        }
        final double denominator =
            1.29579 - (0.35004 * _log10(diff)) + (0.22100 * _log10(heightCm));
        if (denominator <= 0) {
          return null;
        }
        rawBodyFatPct = (495.0 / denominator) - 450.0;
    }

    if (rawBodyFatPct.isNaN || rawBodyFatPct.isInfinite) {
      return null;
    }

    final double clampedPct = rawBodyFatPct.clamp(3.0, 60.0);
    final double fatMassKg = weightKg * (clampedPct / 100.0);
    final double leanBodyMassKg = weightKg - fatMassKg;

    return BodyCompositionEstimate(
      bodyFatPercent: clampedPct,
      fatMassKg: fatMassKg,
      leanBodyMassKg: leanBodyMassKg,
    );
  }

  /// Evaluates the last 14 days of smoothed body-weight trend and daily
  /// calorie adherence to determine whether a safe adaptive calorie adjustment
  /// (`-150`..`+150` kcal) should be suggested.
  ///
  /// Returns `null` when:
  /// - Coaching was already checked within the last 7 days (unless
  ///   [ignoreCooldown] is `true`).
  /// - Calorie logging adherence over the 14-day window is `< 80%`.
  /// - There are fewer than 2 weight logs spanning at least 6 days in the
  ///   14-day window.
  /// - Progress is already on track for `profile.goal`.
  static AdaptiveCoachingRecommendation? evaluateAdaptiveCoaching({
    required UserProfile profile,
    required List<WeightLog> weightLogs,
    required Map<String, double> dailyCaloriesByDate,
    required DateTime referenceToday,
    bool ignoreCooldown = false,
  }) {
    final DateTime today = normalizeLocalDate(referenceToday);

    // 1. Respect 7-day cooldown since the last accepted/dismissed check.
    if (!ignoreCooldown && profile.lastCoachingCheckDate != null) {
      final DateTime? lastCheck = DateTime.tryParse(
        profile.lastCoachingCheckDate!,
      );
      if (lastCheck != null) {
        final int daysSinceCheck = today
            .difference(normalizeLocalDate(lastCheck))
            .inDays;
        if (daysSinceCheck < 7) {
          return null;
        }
      }
    }

    // 2. Evaluate 14-day calorie logging adherence (>80% required -> >= 12 days).
    const int windowDays = 14;
    final DateTime windowStart = DateTime(
      today.year,
      today.month,
      today.day - (windowDays - 1),
    );

    int loggedDays = 0;
    double totalLoggedCalories = 0.0;
    for (int i = 0; i < windowDays; i++) {
      final DateTime day = DateTime(
        windowStart.year,
        windowStart.month,
        windowStart.day + i,
      );
      final double kcal = dailyCaloriesByDate[formatIsoDate(day)] ?? 0.0;
      if (kcal > 0) {
        loggedDays++;
        totalLoggedCalories += kcal;
      }
    }

    final double adherenceRatio = loggedDays / windowDays;
    if (adherenceRatio < 0.80 || loggedDays == 0) {
      return null;
    }

    // 3. Filter weight logs inside the 14-day window and compute smoothed trend.
    final List<({DateTime date, double weightKg})> windowWeights =
        <({DateTime date, double weightKg})>[];
    for (final WeightLog entry in weightLogs) {
      final DateTime? parsed = DateTime.tryParse(entry.logDate);
      if (parsed == null) {
        continue;
      }
      final DateTime normalized = normalizeLocalDate(parsed);
      if (!normalized.isBefore(windowStart) && !normalized.isAfter(today)) {
        windowWeights.add((date: normalized, weightKg: entry.weightKg));
      }
    }

    if (windowWeights.length < 2) {
      return null;
    }
    windowWeights.sort((a, b) => a.date.compareTo(b.date));

    final int spanDays =
        windowWeights.last.date.difference(windowWeights.first.date).inDays;
    if (spanDays < 6) {
      return null;
    }

    // Smooth trend by comparing average of first half vs second half of logs.
    final int splitIdx = windowWeights.length ~/ 2;
    final List<({DateTime date, double weightKg})> firstHalf =
        windowWeights.sublist(0, splitIdx);
    final List<({DateTime date, double weightKg})> secondHalf =
        windowWeights.sublist(splitIdx);

    final double avgFirstWeight = firstHalf.fold<double>(
          0.0,
          (double s, e) => s + e.weightKg,
        ) /
        firstHalf.length;
    final double avgSecondWeight = secondHalf.fold<double>(
          0.0,
          (double s, e) => s + e.weightKg,
        ) /
        secondHalf.length;

    final double avgFirstDay = firstHalf.fold<double>(
          0.0,
          (double s, e) => s + e.date.difference(windowStart).inDays,
        ) /
        firstHalf.length;
    final double avgSecondDay = secondHalf.fold<double>(
          0.0,
          (double s, e) => s + e.date.difference(windowStart).inDays,
        ) /
        secondHalf.length;

    final double effectiveSpanDays = math.max(1.0, avgSecondDay - avgFirstDay);
    final double weeklyWeightDeltaKg =
        ((avgSecondWeight - avgFirstWeight) / effectiveSpanDays) * 7.0;
    final double avgCalories = totalLoggedCalories / loggedDays;

    // 4. Compare actual smoothed trend against the user's goal.
    final FitnessGoal goal = FitnessGoal.fromStorage(profile.goal);
    double? delta;
    CoachingReason? reason;

    switch (goal) {
      case FitnessGoal.lose:
        if (weeklyWeightDeltaKg > -0.20) {
          delta = -150.0;
          reason = CoachingReason.loseTooSlow;
        } else if (weeklyWeightDeltaKg < -1.00) {
          delta = 100.0;
          reason = CoachingReason.loseTooFast;
        }
      case FitnessGoal.recomp:
        if (weeklyWeightDeltaKg > 0.15) {
          delta = -100.0;
          reason = CoachingReason.recompGainingWeight;
        } else if (weeklyWeightDeltaKg < -0.50) {
          delta = 100.0;
          reason = CoachingReason.recompLosingTooFast;
        }
      case FitnessGoal.gain:
        if (weeklyWeightDeltaKg < 0.10) {
          delta = 150.0;
          reason = CoachingReason.gainTooSlow;
        } else if (weeklyWeightDeltaKg > 0.60) {
          delta = -100.0;
          reason = CoachingReason.gainTooFast;
        }
      case FitnessGoal.maintain:
        if (weeklyWeightDeltaKg > 0.25) {
          delta = -100.0;
          reason = CoachingReason.maintainDriftingUp;
        } else if (weeklyWeightDeltaKg < -0.25) {
          delta = 100.0;
          reason = CoachingReason.maintainDriftingDown;
        }
    }

    if (delta == null || reason == null) {
      return null;
    }

    // Never suggest dropping below safe calorie floor.
    final double minSafeCalories = profile.sex == 'female'
        ? _minFemaleCalories
        : _minMaleCalories;
    final double currentBaseline =
        profile.dailyCalories + profile.adaptiveCalorieAdjustment;
    if (delta < 0 && (currentBaseline + delta) < minSafeCalories) {
      final double safeRoom = minSafeCalories - currentBaseline;
      if (safeRoom >= -25.0) {
        return null;
      }
      delta = safeRoom.clamp(-150.0, 0.0);
    }

    return AdaptiveCoachingRecommendation(
      suggestedDeltaCalories: delta.clamp(-150.0, 150.0),
      reason: reason,
      weeklyWeightDeltaKg: weeklyWeightDeltaKg,
      adherenceRatio: adherenceRatio,
      loggedDaysCount: loggedDays,
      averageLoggedCalories: avgCalories,
    );
  }
}
