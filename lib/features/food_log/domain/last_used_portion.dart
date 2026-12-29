import 'package:macrolab/core/database/app_database.dart';

/// Persisted snapshot of the last portion logged or edited by the user for a
/// specific catalog or custom [Food] (`foodId`).
class LastUsedPortion {
  const LastUsedPortion({
    required this.foodId,
    required this.quantity,
    required this.gramsEquivalent,
    required this.totalGrams,
    required this.unitLabelEn,
    required this.unitLabelEs,
    this.isGramUnit = false,
    this.isEstimated = false,
    this.preparationState,
    this.updatedAtIso,
  });

  final int foodId;
  final double quantity;
  final double gramsEquivalent;

  /// Total weighed/entered grams (`quantity * gramsEquivalent`).
  final double totalGrams;
  final String unitLabelEn;
  final String unitLabelEs;
  final bool isGramUnit;
  final bool isEstimated;

  /// Optional `'raw'` or `'cooked'` preparation state when applicable.
  final String? preparationState;
  final String? updatedAtIso;

  bool get isValid =>
      foodId > 0 && quantity > 0 && gramsEquivalent > 0 && totalGrams > 0;

  String localizedUnit(String languageCode) {
    if (languageCode == 'es') {
      return unitLabelEs.trim().isNotEmpty ? unitLabelEs : unitLabelEn;
    }
    return unitLabelEn.trim().isNotEmpty ? unitLabelEn : unitLabelEs;
  }

  /// Concise localized summary for quick-apply chips (e.g. `135 g` or
  /// `2 × 1 medium egg (100 g)`).
  String formattedSummary(String languageCode, String gramsShort) {
    final String unit = localizedUnit(languageCode).trim();
    final bool showsSimpleGrams = isGramUnit ||
        unit == '1 g' ||
        unit == 'g' ||
        unit == '100 g' ||
        (gramsEquivalent - 1.0).abs() < 0.01;
    if (showsSimpleGrams) {
      return '${_formatNumber(totalGrams)} $gramsShort';
    }
    return '${_formatNumber(quantity)} × $unit (${totalGrams.round()} $gramsShort)';
  }

  static String _formatNumber(double value) {
    if ((value - value.roundToDouble()).abs() < 0.001) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'foodId': foodId,
      'quantity': quantity,
      'gramsEquivalent': gramsEquivalent,
      'totalGrams': totalGrams,
      'unitLabelEn': unitLabelEn,
      'unitLabelEs': unitLabelEs,
      'isGramUnit': isGramUnit,
      'isEstimated': isEstimated,
      if (preparationState != null) 'preparationState': preparationState,
      if (updatedAtIso != null) 'updatedAtIso': updatedAtIso,
    };
  }

  /// Parses a persisted JSON map; returns `null` if invalid or malformed.
  static LastUsedPortion? fromJson(Map<String, dynamic> json) {
    final Object? rawFoodId = json['foodId'];
    final Object? rawQuantity = json['quantity'];
    final Object? rawGramsEq = json['gramsEquivalent'];
    final Object? rawTotalGrams = json['totalGrams'];
    final Object? rawLabelEn = json['unitLabelEn'];
    final Object? rawLabelEs = json['unitLabelEs'];

    if (rawFoodId is! int || rawFoodId <= 0) {
      return null;
    }
    if (rawQuantity is! num || rawQuantity <= 0 || rawQuantity.isNaN) {
      return null;
    }
    if (rawGramsEq is! num || rawGramsEq <= 0 || rawGramsEq.isNaN) {
      return null;
    }
    if (rawTotalGrams is! num || rawTotalGrams <= 0 || rawTotalGrams.isNaN) {
      return null;
    }
    if (rawLabelEn is! String || rawLabelEs is! String) {
      return null;
    }

    final String? rawPrep = json['preparationState'] as String?;
    final String? prepState =
        (rawPrep == 'raw' || rawPrep == 'cooked') ? rawPrep : null;

    return LastUsedPortion(
      foodId: rawFoodId,
      quantity: rawQuantity.toDouble(),
      gramsEquivalent: rawGramsEq.toDouble(),
      totalGrams: rawTotalGrams.toDouble(),
      unitLabelEn: rawLabelEn,
      unitLabelEs: rawLabelEs,
      isGramUnit: json['isGramUnit'] == true,
      isEstimated: json['isEstimated'] == true,
      preparationState: prepState,
      updatedAtIso: json['updatedAtIso'] as String?,
    );
  }

  /// Builds a [LastUsedPortion] fallback from a historical [DailyLog] row.
  static LastUsedPortion? fromDailyLog(DailyLog log) {
    final int? foodId = log.foodId;
    if (foodId == null || log.quantity <= 0 || log.totalGrams <= 0) {
      return null;
    }

    String cleanEn = log.unitLabelEn.trim();
    String cleanEs = log.unitLabelEs.trim();
    String? prepState;

    if (cleanEn.endsWith(' (Raw)') || cleanEs.endsWith(' (Crudo)')) {
      prepState = 'raw';
      cleanEn = cleanEn.replaceFirst(RegExp(r'\s*\(Raw\)$'), '');
      cleanEs = cleanEs.replaceFirst(RegExp(r'\s*\(Crudo\)$'), '');
    } else if (cleanEn.endsWith(' (Cooked)') || cleanEs.endsWith(' (Cocido)')) {
      prepState = 'cooked';
      cleanEn = cleanEn.replaceFirst(RegExp(r'\s*\(Cooked\)$'), '');
      cleanEs = cleanEs.replaceFirst(RegExp(r'\s*\(Cocido\)$'), '');
    }

    final double gramsEq = log.totalGrams / log.quantity;
    final bool isGramUnit =
        cleanEn == '1 g' || cleanEn == 'g' || (gramsEq - 1.0).abs() < 0.01;

    return LastUsedPortion(
      foodId: foodId,
      quantity: log.quantity,
      gramsEquivalent: isGramUnit ? 1.0 : gramsEq,
      totalGrams: log.totalGrams,
      unitLabelEn: cleanEn.isNotEmpty ? cleanEn : '1 g',
      unitLabelEs: cleanEs.isNotEmpty ? cleanEs : '1 g',
      isGramUnit: isGramUnit,
      preparationState: prepState,
      updatedAtIso: log.createdAt.toIso8601String(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is LastUsedPortion &&
        other.foodId == foodId &&
        (other.quantity - quantity).abs() < 0.001 &&
        (other.gramsEquivalent - gramsEquivalent).abs() < 0.001 &&
        (other.totalGrams - totalGrams).abs() < 0.001 &&
        other.unitLabelEn == unitLabelEn &&
        other.unitLabelEs == unitLabelEs &&
        other.isGramUnit == isGramUnit &&
        other.isEstimated == isEstimated &&
        other.preparationState == preparationState;
  }

  @override
  int get hashCode => Object.hash(
        foodId,
        quantity,
        gramsEquivalent,
        totalGrams,
        unitLabelEn,
        unitLabelEs,
        isGramUnit,
        isEstimated,
        preparationState,
      );
}
