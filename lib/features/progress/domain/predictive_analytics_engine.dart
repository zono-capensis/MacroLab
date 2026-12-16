import 'dart:math' as math;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

/// Single future projected body-weight point used to draw a dotted projection
/// curve on `fl_chart`.
class ProjectedWeightPoint {
  const ProjectedWeightPoint({
    required this.date,
    required this.weightKg,
  });

  final DateTime date;
  final double weightKg;
}

/// Status of the goal-date weight projection.
enum GoalProjectionStatus {
  /// Not enough weight logs (<2 spanning >=2 days) to fit a reliable trend.
  insufficientData,

  /// Current smoothed weight has already reached or crossed `targetWeightKg`.
  goalReached,

  /// Projected trend is moving away from `targetWeightKg` (or flat).
  movingAway,

  /// Valid projection toward `targetWeightKg`.
  onTrack,
}

/// Output of weighted linear regression + exponential smoothing weight projection.
class GoalProjectionResult {
  const GoalProjectionResult({
    required this.status,
    required this.smoothedCurrentWeightKg,
    required this.targetWeightKg,
    required this.weeklyRateKg,
    required this.simulatedCalorieDelta,
    this.estimatedGoalDate,
    this.daysToGoal,
    this.futurePoints = const <ProjectedWeightPoint>[],
  });

  final GoalProjectionStatus status;
  final double smoothedCurrentWeightKg;
  final double targetWeightKg;

  /// Projected weekly change in kg/week (negative = losing, positive = gaining).
  final double weeklyRateKg;

  /// Simulated daily calorie delta (`-200`, `0`, `+200`, etc.).
  final double simulatedCalorieDelta;

  final DateTime? estimatedGoalDate;
  final int? daysToGoal;
  final List<ProjectedWeightPoint> futurePoints;
}

/// Quality tier derived from [NutritionQualityScore.score].
enum NutritionQualityTier {
  excellent,
  good,
  fair,
  needsAttention,
}

/// Daily Nutrition Quality Index (`0–100`) summarizing protein density, fiber
/// adequacy, and sodium/sugar moderation.
class NutritionQualityScore {
  const NutritionQualityScore({
    required this.score,
    required this.tier,
    required this.proteinScore,
    required this.fiberScore,
    required this.sodiumSugarScore,
    required this.proteinPer100Kcal,
    required this.fiberGrams,
    required this.sodiumMg,
    required this.sugarGrams,
    required this.hasData,
  });

  final int score;
  final NutritionQualityTier tier;
  final int proteinScore;
  final int fiberScore;
  final int sodiumSugarScore;
  final double proteinPer100Kcal;
  final double fiberGrams;
  final double sodiumMg;
  final double sugarGrams;
  final bool hasData;
}

/// Typed local correlation insight discovered across the last 30 days.
enum PatternInsightType {
  highSodiumWeightSpike,
  lateDinnerWeightSpike,
  highProteinCalorieAdherence,
}

/// Actionable pattern insight with numeric evidence for localized rendering.
class LocalPatternInsight {
  const LocalPatternInsight({
    required this.type,
    required this.primaryMetric,
    required this.sampleCount,
  });

  final PatternInsightType type;

  /// Meaning depends on [type]:
  /// - `highSodiumWeightSpike`: average next-day weight delta difference (kg).
  /// - `lateDinnerWeightSpike`: average next-day weight delta difference (kg).
  /// - `highProteinCalorieAdherence`: adherence lift percentage points (`0..100`).
  final double primaryMetric;

  /// Number of matching days supporting this insight.
  final int sampleCount;
}

/// Pure Dart predictive analytics, nutrition quality scoring, and local
/// correlation engine (zero Flutter UI imports).
abstract final class PredictiveAnalyticsEngine {
  static const double _kcalPerKgBodyWeight = 7700.0;
  static const double _emaAlpha = 0.35;
  static const int _maxProjectionDays = 365;

  /// Applies exponential moving average smoothing to chronologically sorted
  /// weights to attenuate daily water-weight noise.
  static List<({DateTime date, double rawKg, double smoothedKg})>
      smoothWeights(List<WeightLog> history) {
    final List<({DateTime date, double kg})> parsed =
        <({DateTime date, double kg})>[];
    for (final WeightLog entry in history) {
      final DateTime? date = DateTime.tryParse(entry.logDate);
      if (date != null) {
        parsed.add((date: normalizeLocalDate(date), kg: entry.weightKg));
      }
    }
    parsed.sort((a, b) => a.date.compareTo(b.date));

    if (parsed.isEmpty) {
      return const <({DateTime date, double rawKg, double smoothedKg})>[];
    }

    final List<({DateTime date, double rawKg, double smoothedKg})> smoothed =
        <({DateTime date, double rawKg, double smoothedKg})>[];
    double ema = parsed.first.kg;
    for (final ({DateTime date, double kg}) point in parsed) {
      ema = (_emaAlpha * point.kg) + ((1.0 - _emaAlpha) * ema);
      smoothed.add((date: point.date, rawKg: point.kg, smoothedKg: ema));
    }
    return smoothed;
  }

  /// Projects the estimated date to reach `profile.targetWeightKg` using
  /// exponential smoothing + recency-weighted linear regression blended with
  /// recent real calorie balance, plus a "what-if" [simulatedCalorieDelta]
  /// (`±200 kcal/day`, etc.).
  static GoalProjectionResult projectGoalDate({
    required UserProfile profile,
    required List<WeightLog> weightHistory,
    List<DailyLogWithFood> recentLogs = const <DailyLogWithFood>[],
    double simulatedCalorieDelta = 0.0,
    DateTime? referenceToday,
  }) {
    final DateTime today = normalizeLocalDate(referenceToday ?? DateTime.now());
    final List<({DateTime date, double rawKg, double smoothedKg})> smoothed =
        smoothWeights(weightHistory);

    final double currentSmoothed = smoothed.isNotEmpty
        ? smoothed.last.smoothedKg
        : profile.currentWeightKg;
    final double targetKg = profile.targetWeightKg;
    final double remainingKg = targetKg - currentSmoothed;

    if (remainingKg.abs() <= 0.25) {
      return GoalProjectionResult(
        status: GoalProjectionStatus.goalReached,
        smoothedCurrentWeightKg: currentSmoothed,
        targetWeightKg: targetKg,
        weeklyRateKg: 0.0,
        simulatedCalorieDelta: simulatedCalorieDelta,
        estimatedGoalDate: today,
        daysToGoal: 0,
      );
    }

    final DateTime firstDate = smoothed.isNotEmpty ? smoothed.first.date : today;
    final DateTime lastDate = smoothed.isNotEmpty ? smoothed.last.date : today;
    final int spanDays =
        smoothed.length >= 2 ? lastDate.difference(firstDate).inDays : 0;

    double? dailySlopeKg;
    if (smoothed.length >= 2 && spanDays >= 2) {
      // Recency-weighted linear regression over smoothed weights.
      double sumW = 0.0;
      double sumWX = 0.0;
      double sumWY = 0.0;
      for (final ({DateTime date, double rawKg, double smoothedKg}) pt
          in smoothed) {
        final double x = pt.date.difference(firstDate).inDays.toDouble();
        final double daysAgo = math.max(
          0.0,
          lastDate.difference(pt.date).inDays.toDouble(),
        );
        final double w = math.exp(-0.08 * daysAgo);
        sumW += w;
        sumWX += w * x;
        sumWY += w * pt.smoothedKg;
      }

      final double meanX = sumWX / sumW;
      final double meanY = sumWY / sumW;

      double num = 0.0;
      double den = 0.0;
      for (final ({DateTime date, double rawKg, double smoothedKg}) pt
          in smoothed) {
        final double x = pt.date.difference(firstDate).inDays.toDouble();
        final double daysAgo = math.max(
          0.0,
          lastDate.difference(pt.date).inDays.toDouble(),
        );
        final double w = math.exp(-0.08 * daysAgo);
        final double dx = x - meanX;
        num += w * dx * (pt.smoothedKg - meanY);
        den += w * dx * dx;
      }

      double slope = den > 1e-6 ? (num / den) : 0.0;

      // Gently blend with real logged calorie deviation vs daily target (20% weight)
      // when at least 5 recent logged days exist.
      final double? calorieImpliedDeltaPerDay = _calorieDeviationRateKgPerDay(
        profile: profile,
        recentLogs: recentLogs,
        today: today,
      );
      if (calorieImpliedDeltaPerDay != null) {
        slope = (slope * 0.80) + ((slope + calorieImpliedDeltaPerDay) * 0.20);
      }
      dailySlopeKg = slope;
    } else {
      // Fallback: derive daily slope from real logged calorie balance vs TDEE
      // when fewer than 2 weigh-ins exist but at least 3 days were logged.
      dailySlopeKg = _calorieBalanceRateVsTdeeKgPerDay(
        profile: profile,
        recentLogs: recentLogs,
        today: today,
      );
    }

    if (dailySlopeKg == null) {
      return GoalProjectionResult(
        status: GoalProjectionStatus.insufficientData,
        smoothedCurrentWeightKg: currentSmoothed,
        targetWeightKg: targetKg,
        weeklyRateKg: 0.0,
        simulatedCalorieDelta: simulatedCalorieDelta,
      );
    }

    // Apply "what-if" calorie simulation (`kcal / 7700` kg/day).
    final double simulatedDailySlopeKg =
        dailySlopeKg + (simulatedCalorieDelta / _kcalPerKgBodyWeight);
    final double weeklyRateKg = simulatedDailySlopeKg * 7.0;

    // Check whether the trend moves in the direction of `targetKg`.
    final bool movingTowardGoal =
        (remainingKg < 0 && simulatedDailySlopeKg < -0.005) ||
            (remainingKg > 0 && simulatedDailySlopeKg > 0.005);

    if (!movingTowardGoal) {
      final List<ProjectedWeightPoint> flatPoints = _buildFuturePoints(
        startDate: lastDate,
        startWeightKg: currentSmoothed,
        dailySlopeKg: simulatedDailySlopeKg,
        horizonDays: 28,
        targetKg: null,
      );
      return GoalProjectionResult(
        status: GoalProjectionStatus.movingAway,
        smoothedCurrentWeightKg: currentSmoothed,
        targetWeightKg: targetKg,
        weeklyRateKg: weeklyRateKg,
        simulatedCalorieDelta: simulatedCalorieDelta,
        futurePoints: flatPoints,
      );
    }

    final int rawDaysToGoal = (remainingKg / simulatedDailySlopeKg).ceil();
    final int clampedDays = rawDaysToGoal.clamp(1, _maxProjectionDays);
    final DateTime estimatedDate = DateTime(
      today.year,
      today.month,
      today.day + clampedDays,
    );

    final List<ProjectedWeightPoint> futurePoints = _buildFuturePoints(
      startDate: today,
      startWeightKg: currentSmoothed,
      dailySlopeKg: simulatedDailySlopeKg,
      horizonDays: clampedDays,
      targetKg: targetKg,
    );

    return GoalProjectionResult(
      status: GoalProjectionStatus.onTrack,
      smoothedCurrentWeightKg: currentSmoothed,
      targetWeightKg: targetKg,
      weeklyRateKg: weeklyRateKg,
      simulatedCalorieDelta: simulatedCalorieDelta,
      estimatedGoalDate: estimatedDate,
      daysToGoal: clampedDays,
      futurePoints: futurePoints,
    );
  }

  static double? _calorieBalanceRateVsTdeeKgPerDay({
    required UserProfile profile,
    required List<DailyLogWithFood> recentLogs,
    required DateTime today,
  }) {
    if (recentLogs.isEmpty) {
      return null;
    }
    final DateTime windowStart = DateTime(today.year, today.month, today.day - 13);
    final Map<String, double> kcalByDate = <String, double>{};
    for (final DailyLogWithFood entry in recentLogs) {
      final DateTime? parsed = DateTime.tryParse(entry.log.logDate);
      if (parsed == null) continue;
      final DateTime norm = normalizeLocalDate(parsed);
      if (!norm.isBefore(windowStart) && !norm.isAfter(today)) {
        kcalByDate[entry.log.logDate] =
            (kcalByDate[entry.log.logDate] ?? 0.0) + entry.calories;
      }
    }
    if (kcalByDate.length < 3) {
      return null;
    }
    final double avgConsumed = kcalByDate.values.fold<double>(
          0.0,
          (double sum, double v) => sum + v,
        ) /
        kcalByDate.length;
    final MacroTargets baseline = NutritionCalculator.calculateTargets(
      sex: Sex.fromStorage(profile.sex),
      age: profile.age,
      heightCm: profile.heightCm,
      weightKg: profile.currentWeightKg,
      activityLevel: ActivityLevel.fromStorage(profile.activityLevel),
      goal: FitnessGoal.fromStorage(profile.goal),
    );
    return (avgConsumed - baseline.tdee) / _kcalPerKgBodyWeight;
  }

  static double? _calorieDeviationRateKgPerDay({
    required UserProfile profile,
    required List<DailyLogWithFood> recentLogs,
    required DateTime today,
  }) {
    if (recentLogs.isEmpty || profile.dailyCalories <= 0) {
      return null;
    }
    final DateTime windowStart = DateTime(today.year, today.month, today.day - 13);
    final Map<String, double> kcalByDate = <String, double>{};
    for (final DailyLogWithFood entry in recentLogs) {
      final DateTime? parsed = DateTime.tryParse(entry.log.logDate);
      if (parsed == null) continue;
      final DateTime norm = normalizeLocalDate(parsed);
      if (!norm.isBefore(windowStart) && !norm.isAfter(today)) {
        kcalByDate[entry.log.logDate] =
            (kcalByDate[entry.log.logDate] ?? 0.0) + entry.calories;
      }
    }
    if (kcalByDate.length < 5) {
      return null;
    }
    final double avgConsumed = kcalByDate.values.fold<double>(
          0.0,
          (double sum, double v) => sum + v,
        ) /
        kcalByDate.length;
    final double avgDeviation = avgConsumed - profile.dailyCalories;
    return avgDeviation / _kcalPerKgBodyWeight;
  }

  static List<ProjectedWeightPoint> _buildFuturePoints({
    required DateTime startDate,
    required double startWeightKg,
    required double dailySlopeKg,
    required int horizonDays,
    required double? targetKg,
  }) {
    const int steps = 4;
    final List<ProjectedWeightPoint> points = <ProjectedWeightPoint>[];
    for (int i = 1; i <= steps; i++) {
      final int dayOffset = math.max(1, ((horizonDays * i) / steps).round());
      double projected = startWeightKg + (dailySlopeKg * dayOffset);
      if (targetKg != null) {
        if (dailySlopeKg < 0 && projected < targetKg) {
          projected = targetKg;
        } else if (dailySlopeKg > 0 && projected > targetKg) {
          projected = targetKg;
        }
      }
      points.add(
        ProjectedWeightPoint(
          date: DateTime(
            startDate.year,
            startDate.month,
            startDate.day + dayOffset,
          ),
          weightKg: projected,
        ),
      );
    }
    return List<ProjectedWeightPoint>.unmodifiable(points);
  }

  /// Computes the daily **Nutrition Quality Index (0–100)** from:
  /// - Protein density (`g protein / 100 kcal`, up to 40 pts)
  /// - Fiber adequacy (`14 g / 1000 kcal` clamped `20..35 g`, up to 30 pts)
  /// - Sodium & sugar moderation (15 pts sodium + 15 pts sugar, up to 30 pts)
  static NutritionQualityScore calculateDailyQualityScore({
    required MacroTotals consumed,
    double sodiumLimitMg = 2300.0,
  }) {
    if (consumed.calories <= 0) {
      return const NutritionQualityScore(
        score: 0,
        tier: NutritionQualityTier.needsAttention,
        proteinScore: 0,
        fiberScore: 0,
        sodiumSugarScore: 0,
        proteinPer100Kcal: 0.0,
        fiberGrams: 0.0,
        sodiumMg: 0.0,
        sugarGrams: 0.0,
        hasData: false,
      );
    }

    // 1. Protein density (0..40 pts): 8 g protein per 100 kcal = 40/40.
    final double proteinPer100Kcal =
        (consumed.proteinGrams / consumed.calories) * 100.0;
    final int proteinScore =
        ((proteinPer100Kcal / 8.0).clamp(0.0, 1.0) * 40.0).round();

    // 2. Fiber adequacy (0..30 pts): 14 g per 1000 kcal clamped [20g, 35g].
    final double fiberGoal =
        ((consumed.calories / 1000.0) * 14.0).clamp(20.0, 35.0);
    final int fiberScore =
        ((consumed.fiberGrams / fiberGoal).clamp(0.0, 1.0) * 30.0).round();

    // 3. Sodium control (0..15 pts) + Sugar control (0..15 pts).
    final double safeSodiumLimit = sodiumLimitMg > 0 ? sodiumLimitMg : 2300.0;
    final double sodiumRatio = consumed.sodiumMg <= safeSodiumLimit
        ? 1.0
        : (1.0 -
                ((consumed.sodiumMg - safeSodiumLimit) /
                    (safeSodiumLimit * 0.6)))
            .clamp(0.0, 1.0);
    final int sodiumPts = (sodiumRatio * 15.0).round();

    const double sugarCeiling = 50.0;
    final double sugarRatio = consumed.sugarGrams <= sugarCeiling
        ? 1.0
        : (1.0 - ((consumed.sugarGrams - sugarCeiling) / sugarCeiling))
            .clamp(0.0, 1.0);
    final int sugarPts = (sugarRatio * 15.0).round();

    final int sodiumSugarScore = sodiumPts + sugarPts;
    final int total = (proteinScore + fiberScore + sodiumSugarScore).clamp(0, 100);

    final NutritionQualityTier tier;
    if (total >= 80) {
      tier = NutritionQualityTier.excellent;
    } else if (total >= 60) {
      tier = NutritionQualityTier.good;
    } else if (total >= 40) {
      tier = NutritionQualityTier.fair;
    } else {
      tier = NutritionQualityTier.needsAttention;
    }

    return NutritionQualityScore(
      score: total,
      tier: tier,
      proteinScore: proteinScore,
      fiberScore: fiberScore,
      sodiumSugarScore: sodiumSugarScore,
      proteinPer100Kcal: proteinPer100Kcal,
      fiberGrams: consumed.fiberGrams,
      sodiumMg: consumed.sodiumMg,
      sugarGrams: consumed.sugarGrams,
      hasData: true,
    );
  }

  /// Analyzes the last 30 days of local food & weight logs to detect actionable
  /// correlations (sodium → water retention, late dinners → next-day spike,
  /// high-protein days → calorie adherence).
  static List<LocalPatternInsight> detectPatterns({
    required List<DailyLogWithFood> logs,
    required List<WeightLog> weightLogs,
    required UserProfile? profile,
    required DateTime referenceToday,
  }) {
    final DateTime today = normalizeLocalDate(referenceToday);
    final DateTime windowStart = DateTime(today.year, today.month, today.day - 29);
    final double sodiumLimit = profile?.dailySodiumLimitMg ?? 2300.0;

    final Map<String, _DayNutritionFacts> dayFacts =
        <String, _DayNutritionFacts>{};
    for (final DailyLogWithFood entry in logs) {
      final DateTime? parsed = DateTime.tryParse(entry.log.logDate);
      if (parsed == null) continue;
      final DateTime norm = normalizeLocalDate(parsed);
      if (norm.isBefore(windowStart) || norm.isAfter(today)) continue;

      final _DayNutritionFacts facts =
          dayFacts.putIfAbsent(entry.log.logDate, _DayNutritionFacts.new);
      facts.calories += entry.calories;
      facts.protein += entry.protein;
      facts.sodiumMg += entry.sodiumMg;
      if ((entry.log.mealType == 'dinner' || entry.log.mealType == 'snack') &&
          entry.log.createdAt.hour >= 21) {
        facts.hasLateMeal = true;
      }
    }

    final Map<String, double> weightByDate = <String, double>{};
    for (final WeightLog w in weightLogs) {
      weightByDate[w.logDate] = w.weightKg;
    }

    final List<double> highSodiumDeltas = <double>[];
    final List<double> normalSodiumDeltas = <double>[];
    final List<double> lateDinnerDeltas = <double>[];
    final List<double> earlyDinnerDeltas = <double>[];

    int highProteinDays = 0;
    int highProteinOnTarget = 0;
    int lowProteinDays = 0;
    int lowProteinOnTarget = 0;

    for (final MapEntry<String, _DayNutritionFacts> entry in dayFacts.entries) {
      final DateTime? day = DateTime.tryParse(entry.key);
      if (day == null) continue;
      final DateTime nextDay = DateTime(day.year, day.month, day.day + 1);
      final double? wToday = weightByDate[entry.key];
      final double? wNext = weightByDate[formatIsoDate(nextDay)];

      if (wToday != null && wNext != null) {
        final double deltaKg = wNext - wToday;
        if (entry.value.sodiumMg > sodiumLimit) {
          highSodiumDeltas.add(deltaKg);
        } else {
          normalSodiumDeltas.add(deltaKg);
        }

        if (entry.value.hasLateMeal) {
          lateDinnerDeltas.add(deltaKg);
        } else {
          earlyDinnerDeltas.add(deltaKg);
        }
      }

      if (profile != null &&
          profile.dailyCalories > 0 &&
          profile.proteinGrams > 0 &&
          entry.value.calories > 0) {
        final bool onCalTarget =
            entry.value.calories <= profile.dailyCalories * 1.10;
        if (entry.value.protein >= profile.proteinGrams * 0.90) {
          highProteinDays++;
          if (onCalTarget) highProteinOnTarget++;
        } else {
          lowProteinDays++;
          if (onCalTarget) lowProteinOnTarget++;
        }
      }
    }

    final List<LocalPatternInsight> insights = <LocalPatternInsight>[];

    if (highSodiumDeltas.length >= 2 && normalSodiumDeltas.length >= 2) {
      final double avgHigh = _average(highSodiumDeltas);
      final double avgNormal = _average(normalSodiumDeltas);
      final double diff = avgHigh - avgNormal;
      if (diff >= 0.25) {
        insights.add(
          LocalPatternInsight(
            type: PatternInsightType.highSodiumWeightSpike,
            primaryMetric: diff,
            sampleCount: highSodiumDeltas.length,
          ),
        );
      }
    }

    if (lateDinnerDeltas.length >= 2 && earlyDinnerDeltas.length >= 2) {
      final double avgLate = _average(lateDinnerDeltas);
      final double avgEarly = _average(earlyDinnerDeltas);
      final double diff = avgLate - avgEarly;
      if (diff >= 0.20) {
        insights.add(
          LocalPatternInsight(
            type: PatternInsightType.lateDinnerWeightSpike,
            primaryMetric: diff,
            sampleCount: lateDinnerDeltas.length,
          ),
        );
      }
    }

    if (highProteinDays >= 3 && lowProteinDays >= 3) {
      final double highRate = (highProteinOnTarget / highProteinDays) * 100.0;
      final double lowRate = (lowProteinOnTarget / lowProteinDays) * 100.0;
      final double lift = highRate - lowRate;
      if (lift >= 15.0) {
        insights.add(
          LocalPatternInsight(
            type: PatternInsightType.highProteinCalorieAdherence,
            primaryMetric: lift,
            sampleCount: highProteinDays,
          ),
        );
      }
    }

    return List<LocalPatternInsight>.unmodifiable(insights);
  }

  static double _average(List<double> values) {
    if (values.isEmpty) return 0.0;
    return values.fold<double>(0.0, (double s, double v) => s + v) /
        values.length;
  }
}

class _DayNutritionFacts {
  double calories = 0.0;
  double protein = 0.0;
  double sodiumMg = 0.0;
  bool hasLateMeal = false;
}
