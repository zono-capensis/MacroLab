import 'dart:math' as math;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';

/// Visual classification of a laboratory biomarker against its reference range.
enum BiomarkerRangeStatus {
  low,
  inRange,
  high,
  unclassified,
}

/// Selectable nutrition or body-weight metric overlaid against a biomarker
/// trend over the same date window.
enum CorrelationMetric {
  weightKg,
  saturatedFatGrams,
  carbsGrams,
  fiberGrams,
  sodiumMg,
  calories,
  vitaminDMcg,
  ironMg;

  String get unitLabel {
    return switch (this) {
      CorrelationMetric.weightKg => 'kg',
      CorrelationMetric.saturatedFatGrams => 'g',
      CorrelationMetric.carbsGrams => 'g',
      CorrelationMetric.fiberGrams => 'g',
      CorrelationMetric.sodiumMg => 'mg',
      CorrelationMetric.calories => 'kcal',
      CorrelationMetric.vitaminDMcg => 'mcg',
      CorrelationMetric.ironMg => 'mg',
    };
  }
}

/// Common clinical laboratory biomarker presets with adult standard reference
/// bounds (always user-editable to match individual lab reports).
enum BiomarkerPreset {
  fastingGlucose(
    typeKey: 'fasting_glucose',
    defaultUnit: 'mg/dL',
    defaultMin: 70.0,
    defaultMax: 99.0,
    suggestedMetric: CorrelationMetric.carbsGrams,
  ),
  hba1c(
    typeKey: 'hba1c',
    defaultUnit: '%',
    defaultMin: 4.0,
    defaultMax: 5.6,
    suggestedMetric: CorrelationMetric.carbsGrams,
  ),
  totalCholesterol(
    typeKey: 'total_cholesterol',
    defaultUnit: 'mg/dL',
    defaultMin: null,
    defaultMax: 200.0,
    suggestedMetric: CorrelationMetric.saturatedFatGrams,
  ),
  ldl(
    typeKey: 'ldl',
    defaultUnit: 'mg/dL',
    defaultMin: null,
    defaultMax: 100.0,
    suggestedMetric: CorrelationMetric.saturatedFatGrams,
  ),
  hdl(
    typeKey: 'hdl',
    defaultUnit: 'mg/dL',
    defaultMin: 40.0,
    defaultMax: null,
    suggestedMetric: CorrelationMetric.weightKg,
  ),
  triglycerides(
    typeKey: 'triglycerides',
    defaultUnit: 'mg/dL',
    defaultMin: null,
    defaultMax: 150.0,
    suggestedMetric: CorrelationMetric.carbsGrams,
  ),
  vitaminD(
    typeKey: 'vitamin_d',
    defaultUnit: 'ng/mL',
    defaultMin: 30.0,
    defaultMax: 100.0,
    suggestedMetric: CorrelationMetric.vitaminDMcg,
  ),
  ferritin(
    typeKey: 'ferritin',
    defaultUnit: 'ng/mL',
    defaultMin: 30.0,
    defaultMax: 300.0,
    suggestedMetric: CorrelationMetric.ironMg,
  ),
  custom(
    typeKey: 'custom',
    defaultUnit: 'mg/dL',
    defaultMin: null,
    defaultMax: null,
    suggestedMetric: CorrelationMetric.weightKg,
  );

  const BiomarkerPreset({
    required this.typeKey,
    required this.defaultUnit,
    required this.defaultMin,
    required this.defaultMax,
    required this.suggestedMetric,
  });

  final String typeKey;
  final String defaultUnit;
  final double? defaultMin;
  final double? defaultMax;
  final CorrelationMetric suggestedMetric;

  static BiomarkerPreset fromTypeKey(String key) {
    return BiomarkerPreset.values.firstWhere(
      (BiomarkerPreset preset) => preset.typeKey == key,
      orElse: () => BiomarkerPreset.custom,
    );
  }
}

/// Single chronological point for charting a biomarker or nutrition/weight series.
class DatedMetricPoint {
  const DatedMetricPoint({
    required this.dateIso,
    required this.date,
    required this.value,
  });

  final String dateIso;
  final DateTime date;
  final double value;
}

/// Dual-series overlay dataset aligning a biomarker trend with a daily
/// nutrition or weight metric over the same date span.
class BiomarkerCrossChartData {
  const BiomarkerCrossChartData({
    required this.seriesKey,
    required this.seriesLabel,
    required this.biomarkerUnit,
    required this.metric,
    required this.startDate,
    required this.endDate,
    required this.biomarkerPoints,
    required this.metricPoints,
    required this.biomarkerMin,
    required this.biomarkerMax,
    required this.metricMin,
    required this.metricMax,
    required this.referenceMin,
    required this.referenceMax,
  });

  final String seriesKey;
  final String seriesLabel;
  final String biomarkerUnit;
  final CorrelationMetric metric;
  final DateTime startDate;
  final DateTime endDate;
  final List<DatedMetricPoint> biomarkerPoints;
  final List<DatedMetricPoint> metricPoints;
  final double biomarkerMin;
  final double biomarkerMax;
  final double metricMin;
  final double metricMax;
  final double? referenceMin;
  final double? referenceMax;

  double get totalSpanDays =>
      math.max(1.0, endDate.difference(startDate).inDays.toDouble());

  double dayOffset(DateTime date) =>
      date.difference(startDate).inDays.toDouble();

  double normalizeBiomarker(double value) =>
      _normalize(value, biomarkerMin, biomarkerMax);

  double normalizeMetric(double value) =>
      _normalize(value, metricMin, metricMax);

  DatedMetricPoint? get latestBiomarker =>
      biomarkerPoints.isEmpty ? null : biomarkerPoints.last;

  double? get biomarkerDelta {
    if (biomarkerPoints.length < 2) {
      return null;
    }
    return biomarkerPoints.last.value -
        biomarkerPoints[biomarkerPoints.length - 2].value;
  }

  double? get averageMetricInPeriod {
    if (metricPoints.isEmpty) {
      return null;
    }
    final double sum = metricPoints.fold<double>(
      0.0,
      (double acc, DatedMetricPoint p) => acc + p.value,
    );
    return sum / metricPoints.length;
  }

  static double _normalize(double value, double minVal, double maxVal) {
    final double span = maxVal - minVal;
    if (span.abs() < 1e-6) {
      return 50.0;
    }
    return (((value - minVal) / span) * 80.0 + 10.0).clamp(0.0, 100.0);
  }
}

/// Pure Dart analytical helpers for clinical biomarker classification and
/// dual-series nutrition/weight correlation charting.
abstract final class BiomarkerAnalytics {
  /// Classifies [value] against optional inclusive bounds
  /// `[referenceMin, referenceMax]`.
  static BiomarkerRangeStatus classifyValue({
    required double value,
    double? referenceMin,
    double? referenceMax,
  }) {
    if (referenceMin == null && referenceMax == null) {
      return BiomarkerRangeStatus.unclassified;
    }
    if (referenceMin != null && value < referenceMin) {
      return BiomarkerRangeStatus.low;
    }
    if (referenceMax != null && value > referenceMax) {
      return BiomarkerRangeStatus.high;
    }
    return BiomarkerRangeStatus.inRange;
  }

  /// Convenience wrapper classifying a [Biomarker] row directly.
  static BiomarkerRangeStatus classifyBiomarker(Biomarker biomarker) {
    return classifyValue(
      value: biomarker.value,
      referenceMin: biomarker.referenceMin,
      referenceMax: biomarker.referenceMax,
    );
  }

  /// Groups biomarkers by logical series key (preset `type`, or custom marker
  /// name normalized lowercase so different custom labs stay separate).
  static String seriesKeyFor(Biomarker biomarker) {
    if (biomarker.type != BiomarkerPreset.custom.typeKey) {
      return biomarker.type;
    }
    return 'custom:${biomarker.name.trim().toLowerCase()}';
  }

  /// Formats an optional `[referenceMin, referenceMax]` range concisely
  /// (e.g. `70–99 mg/dL`, `≤ 100 mg/dL`, `≥ 40 mg/dL`).
  static String formatReferenceRange({
    double? referenceMin,
    double? referenceMax,
    required String unit,
  }) {
    String fmt(double v) =>
        v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

    if (referenceMin != null && referenceMax != null) {
      return '${fmt(referenceMin)}–${fmt(referenceMax)} $unit';
    }
    if (referenceMax != null) {
      return '≤ ${fmt(referenceMax)} $unit';
    }
    if (referenceMin != null) {
      return '≥ ${fmt(referenceMin)} $unit';
    }
    return '';
  }

  /// Builds an aligned dual-series dataset overlaying a chronological
  /// biomarker series with daily nutrition or weight logs over the same window
  /// (extending 14 days prior to the first reading so single-point labs still
  /// display recent nutritional context).
  static BiomarkerCrossChartData? buildCrossMetricSeries({
    required List<Biomarker> biomarkerSeries,
    required CorrelationMetric metric,
    required List<DailyLogWithFood> dailyLogs,
    required List<WeightLog> weightLogs,
  }) {
    if (biomarkerSeries.isEmpty) {
      return null;
    }

    final List<Biomarker> sorted = List<Biomarker>.from(biomarkerSeries)
      ..sort((Biomarker a, Biomarker b) {
        final int dateCmp = a.measuredAt.compareTo(b.measuredAt);
        return dateCmp != 0 ? dateCmp : a.id.compareTo(b.id);
      });

    final List<DatedMetricPoint> biomarkerPoints = <DatedMetricPoint>[];
    for (final Biomarker entry in sorted) {
      final DateTime? parsed = _parseIsoDate(entry.measuredAt);
      if (parsed != null) {
        biomarkerPoints.add(
          DatedMetricPoint(
            dateIso: entry.measuredAt,
            date: parsed,
            value: entry.value,
          ),
        );
      }
    }

    if (biomarkerPoints.isEmpty) {
      return null;
    }

    final DateTime firstBioDate = biomarkerPoints.first.date;
    final DateTime lastBioDate = biomarkerPoints.last.date;

    // Include up to 14 days of lead-in context before the first lab draw when
    // plotting a single lab result or short window.
    final DateTime windowStart = biomarkerPoints.length == 1
        ? DateTime(firstBioDate.year, firstBioDate.month, firstBioDate.day - 14)
        : DateTime(firstBioDate.year, firstBioDate.month, firstBioDate.day - 7);
    final DateTime windowEnd = lastBioDate;

    final List<DatedMetricPoint> metricPoints = _extractMetricPoints(
      metric: metric,
      windowStart: windowStart,
      windowEnd: windowEnd,
      dailyLogs: dailyLogs,
      weightLogs: weightLogs,
    );

    DateTime startDate = firstBioDate;
    DateTime endDate = lastBioDate;
    if (metricPoints.isNotEmpty) {
      if (metricPoints.first.date.isBefore(startDate)) {
        startDate = metricPoints.first.date;
      }
      if (metricPoints.last.date.isAfter(endDate)) {
        endDate = metricPoints.last.date;
      }
    }

    double bioMin = biomarkerPoints.first.value;
    double bioMax = biomarkerPoints.first.value;
    for (final DatedMetricPoint p in biomarkerPoints) {
      if (p.value < bioMin) bioMin = p.value;
      if (p.value > bioMax) bioMax = p.value;
    }

    double metricMin = 0.0;
    double metricMax = 0.0;
    if (metricPoints.isNotEmpty) {
      metricMin = metricPoints.first.value;
      metricMax = metricPoints.first.value;
      for (final DatedMetricPoint p in metricPoints) {
        if (p.value < metricMin) metricMin = p.value;
        if (p.value > metricMax) metricMax = p.value;
      }
    }

    final Biomarker latest = sorted.last;
    return BiomarkerCrossChartData(
      seriesKey: seriesKeyFor(latest),
      seriesLabel: latest.name,
      biomarkerUnit: latest.unit,
      metric: metric,
      startDate: startDate,
      endDate: endDate,
      biomarkerPoints: List<DatedMetricPoint>.unmodifiable(biomarkerPoints),
      metricPoints: List<DatedMetricPoint>.unmodifiable(metricPoints),
      biomarkerMin: bioMin,
      biomarkerMax: bioMax,
      metricMin: metricMin,
      metricMax: metricMax,
      referenceMin: latest.referenceMin,
      referenceMax: latest.referenceMax,
    );
  }

  static List<DatedMetricPoint> _extractMetricPoints({
    required CorrelationMetric metric,
    required DateTime windowStart,
    required DateTime windowEnd,
    required List<DailyLogWithFood> dailyLogs,
    required List<WeightLog> weightLogs,
  }) {
    if (metric == CorrelationMetric.weightKg) {
      final Map<String, double> byDate = <String, double>{};
      for (final WeightLog entry in weightLogs) {
        final DateTime? parsed = _parseIsoDate(entry.logDate);
        if (parsed == null ||
            parsed.isBefore(windowStart) ||
            parsed.isAfter(windowEnd)) {
          continue;
        }
        byDate[entry.logDate] = entry.weightKg;
      }
      final List<String> sortedDates = byDate.keys.toList()..sort();
      return sortedDates
          .map(
            (String d) => DatedMetricPoint(
              dateIso: d,
              date: _parseIsoDate(d)!,
              value: byDate[d]!,
            ),
          )
          .toList();
    }

    final Map<String, double> dailySums = <String, double>{};
    for (final DailyLogWithFood entry in dailyLogs) {
      final DateTime? parsed = _parseIsoDate(entry.log.logDate);
      if (parsed == null ||
          parsed.isBefore(windowStart) ||
          parsed.isAfter(windowEnd)) {
        continue;
      }
      final double contribution = switch (metric) {
        CorrelationMetric.weightKg => 0.0,
        CorrelationMetric.saturatedFatGrams => entry.saturatedFat,
        CorrelationMetric.carbsGrams => entry.carbs,
        CorrelationMetric.fiberGrams => entry.fiber,
        CorrelationMetric.sodiumMg => entry.sodiumMg,
        CorrelationMetric.calories => entry.calories,
        CorrelationMetric.vitaminDMcg => entry.food != null
            ? (entry.food!.vitaminDMcg ?? 0.0) * (entry.log.totalGrams / 100.0)
            : 0.0,
        CorrelationMetric.ironMg => entry.food != null
            ? (entry.food!.ironMg ?? 0.0) * (entry.log.totalGrams / 100.0)
            : 0.0,
      };
      dailySums[entry.log.logDate] =
          (dailySums[entry.log.logDate] ?? 0.0) + contribution;
    }

    final List<String> sortedDates = dailySums.keys.toList()..sort();
    return sortedDates
        .map(
          (String d) => DatedMetricPoint(
            dateIso: d,
            date: _parseIsoDate(d)!,
            value: dailySums[d]!,
          ),
        )
        .toList();
  }

  static DateTime? _parseIsoDate(String iso) {
    final List<String> parts = iso.split('-');
    if (parts.length != 3) {
      return null;
    }
    final int? y = int.tryParse(parts[0]);
    final int? m = int.tryParse(parts[1]);
    final int? d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) {
      return null;
    }
    return DateTime(y, m, d);
  }
}
