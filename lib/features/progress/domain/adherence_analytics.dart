import 'dart:math' as math;

import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/utils/date_formatter.dart';

/// Aggregated averages for a rolling window (e.g. 7 or 30 days).
class AnalyticsWindowStats {
  const AnalyticsWindowStats({
    required this.windowDays,
    required this.loggedDays,
    required this.avgCalories,
    required this.avgProteinGrams,
    required this.avgCarbsGrams,
    required this.avgFatsGrams,
    required this.avgSodiumMg,
    this.avgFiberGrams = 0.0,
  });

  final int windowDays;
  final int loggedDays;
  final double avgCalories;
  final double avgProteinGrams;
  final double avgCarbsGrams;
  final double avgFatsGrams;
  final double avgSodiumMg;
  final double avgFiberGrams;

  double get avgNetCarbsGrams => math.max(0.0, avgCarbsGrams - avgFiberGrams);

  double get adherenceRatio => windowDays > 0 ? loggedDays / windowDays : 0.0;
}

/// Top contributor item for frequency, calorie, or sodium rankings.
class FoodAnalyticsRankItem {
  const FoodAnalyticsRankItem({
    required this.nameEn,
    required this.nameEs,
    required this.logCount,
    required this.totalCalories,
    required this.totalSodiumMg,
  });

  final String nameEn;
  final String nameEs;
  final int logCount;
  final double totalCalories;
  final double totalSodiumMg;

  String localizedName(String languageCode) =>
      languageCode == 'es' ? nameEs : nameEn;
}

/// Complete 7-day and 30-day nutrition adherence analytics report.
class AdherenceAnalyticsReport {
  const AdherenceAnalyticsReport({
    required this.currentStreakDays,
    required this.last7Days,
    required this.last30Days,
    required this.topFrequentFoods,
    required this.topCalorieSources,
    required this.topSodiumSources,
  });

  final int currentStreakDays;
  final AnalyticsWindowStats last7Days;
  final AnalyticsWindowStats last30Days;
  final List<FoodAnalyticsRankItem> topFrequentFoods;
  final List<FoodAnalyticsRankItem> topCalorieSources;
  final List<FoodAnalyticsRankItem> topSodiumSources;

  bool get hasAnyData => last30Days.loggedDays > 0;
}

/// Pure Dart adherence analytics calculator (zero Flutter imports).
abstract final class AdherenceAnalyticsEngine {
  /// Computes streak, 7-day & 30-day macro/sodium averages, Top 5 most
  /// consumed foods, and Top 3 calorie & sodium contributors from [logs].
  static AdherenceAnalyticsReport compute({
    required List<DailyLogWithFood> logs,
    required DateTime referenceToday,
  }) {
    final DateTime today = normalizeLocalDate(referenceToday);
    final Map<String, _DayBucket> byDate = <String, _DayBucket>{};
    final Map<String, _FoodRankAccumulator> byFoodKey =
        <String, _FoodRankAccumulator>{};

    final DateTime start30 = DateTime(today.year, today.month, today.day - 29);

    for (final DailyLogWithFood entry in logs) {
      final DateTime? parsed = DateTime.tryParse(entry.log.logDate);
      if (parsed == null) {
        continue;
      }
      final DateTime normalized = normalizeLocalDate(parsed);
      if (normalized.isBefore(start30) || normalized.isAfter(today)) {
        continue;
      }

      final _DayBucket bucket =
          byDate.putIfAbsent(entry.log.logDate, _DayBucket.new);
      bucket.calories += entry.calories;
      bucket.protein += entry.protein;
      bucket.carbs += entry.carbs;
      bucket.fats += entry.fats;
      bucket.fiber += entry.fiber;
      bucket.sodiumMg += entry.sodiumMg;

      final String key;
      final String nameEn;
      final String nameEs;
      if (entry.food != null) {
        key = 'food:${entry.food!.id}';
        nameEn = entry.food!.nameEn;
        nameEs = entry.food!.nameEs;
      } else {
        final String titleEn = (entry.log.customTitleEn ?? '').trim();
        final String titleEs = (entry.log.customTitleEs ?? '').trim();
        nameEn = titleEn.isNotEmpty ? titleEn : entry.log.unitLabelEn;
        nameEs = titleEs.isNotEmpty ? titleEs : entry.log.unitLabelEs;
        key = 'quick:${nameEn.toLowerCase()}';
      }

      final _FoodRankAccumulator acc = byFoodKey.putIfAbsent(
        key,
        () => _FoodRankAccumulator(nameEn: nameEn, nameEs: nameEs),
      );
      acc.logCount++;
      acc.totalCalories += entry.calories;
      acc.totalSodiumMg += entry.sodiumMg;
    }

    // Current streak: start at today if logged, otherwise yesterday (so a user
    // who hasn't logged breakfast yet today keeps their active streak).
    int streak = 0;
    final String todayIso = formatIsoDate(today);
    final int startOffset =
        (byDate[todayIso]?.calories ?? 0.0) > 0 ? 0 : 1;
    for (int offset = startOffset; offset < 30; offset++) {
      final DateTime day = DateTime(today.year, today.month, today.day - offset);
      final double kcal = byDate[formatIsoDate(day)]?.calories ?? 0.0;
      if (kcal > 0) {
        streak++;
      } else {
        break;
      }
    }

    final AnalyticsWindowStats last7 = _computeWindow(
      byDate: byDate,
      today: today,
      windowDays: 7,
    );
    final AnalyticsWindowStats last30 = _computeWindow(
      byDate: byDate,
      today: today,
      windowDays: 30,
    );

    final List<FoodAnalyticsRankItem> allRanked = byFoodKey.values
        .map(
          (_FoodRankAccumulator acc) => FoodAnalyticsRankItem(
            nameEn: acc.nameEn,
            nameEs: acc.nameEs,
            logCount: acc.logCount,
            totalCalories: acc.totalCalories,
            totalSodiumMg: acc.totalSodiumMg,
          ),
        )
        .toList();

    final List<FoodAnalyticsRankItem> topFrequent =
        List<FoodAnalyticsRankItem>.of(allRanked)
          ..sort((FoodAnalyticsRankItem a, FoodAnalyticsRankItem b) {
            final int byCount = b.logCount.compareTo(a.logCount);
            if (byCount != 0) return byCount;
            return b.totalCalories.compareTo(a.totalCalories);
          });

    final List<FoodAnalyticsRankItem> topCalories =
        List<FoodAnalyticsRankItem>.of(allRanked)
          ..sort(
            (FoodAnalyticsRankItem a, FoodAnalyticsRankItem b) =>
                b.totalCalories.compareTo(a.totalCalories),
          );

    final List<FoodAnalyticsRankItem> topSodium = allRanked
        .where((FoodAnalyticsRankItem e) => e.totalSodiumMg > 0)
        .toList()
      ..sort(
        (FoodAnalyticsRankItem a, FoodAnalyticsRankItem b) =>
            b.totalSodiumMg.compareTo(a.totalSodiumMg),
      );

    return AdherenceAnalyticsReport(
      currentStreakDays: streak,
      last7Days: last7,
      last30Days: last30,
      topFrequentFoods:
          List<FoodAnalyticsRankItem>.unmodifiable(topFrequent.take(5)),
      topCalorieSources:
          List<FoodAnalyticsRankItem>.unmodifiable(topCalories.take(3)),
      topSodiumSources:
          List<FoodAnalyticsRankItem>.unmodifiable(topSodium.take(3)),
    );
  }

  static AnalyticsWindowStats _computeWindow({
    required Map<String, _DayBucket> byDate,
    required DateTime today,
    required int windowDays,
  }) {
    int loggedDays = 0;
    double cal = 0.0;
    double pro = 0.0;
    double carb = 0.0;
    double fat = 0.0;
    double fiber = 0.0;
    double sodium = 0.0;

    for (int i = 0; i < windowDays; i++) {
      final DateTime day = DateTime(today.year, today.month, today.day - i);
      final _DayBucket? bucket = byDate[formatIsoDate(day)];
      if (bucket != null && bucket.calories > 0) {
        loggedDays++;
        cal += bucket.calories;
        pro += bucket.protein;
        carb += bucket.carbs;
        fat += bucket.fats;
        fiber += bucket.fiber;
        sodium += bucket.sodiumMg;
      }
    }

    if (loggedDays == 0) {
      return AnalyticsWindowStats(
        windowDays: windowDays,
        loggedDays: 0,
        avgCalories: 0.0,
        avgProteinGrams: 0.0,
        avgCarbsGrams: 0.0,
        avgFatsGrams: 0.0,
        avgSodiumMg: 0.0,
        avgFiberGrams: 0.0,
      );
    }

    return AnalyticsWindowStats(
      windowDays: windowDays,
      loggedDays: loggedDays,
      avgCalories: cal / loggedDays,
      avgProteinGrams: pro / loggedDays,
      avgCarbsGrams: carb / loggedDays,
      avgFatsGrams: fat / loggedDays,
      avgSodiumMg: sodium / loggedDays,
      avgFiberGrams: fiber / loggedDays,
    );
  }
}

class _DayBucket {
  double calories = 0.0;
  double protein = 0.0;
  double carbs = 0.0;
  double fats = 0.0;
  double fiber = 0.0;
  double sodiumMg = 0.0;
}

class _FoodRankAccumulator {
  _FoodRankAccumulator({required this.nameEn, required this.nameEs});

  final String nameEn;
  final String nameEs;
  int logCount = 0;
  double totalCalories = 0.0;
  double totalSodiumMg = 0.0;
}
