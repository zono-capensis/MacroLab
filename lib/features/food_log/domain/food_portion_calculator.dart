import 'package:macrolab/core/database/app_database.dart';

/// Represents a selectable portion unit in the live portion selector.
class PortionOption {
  const PortionOption({
    required this.labelEn,
    required this.labelEs,
    required this.gramsEquivalent,
    this.isGramUnit = false,
  });

  static const PortionOption standard100g = PortionOption(
    labelEn: '100 g',
    labelEs: '100 g',
    gramsEquivalent: 100.0,
  );

  static const PortionOption standard1g = PortionOption(
    labelEn: '1 g',
    labelEs: '1 g',
    gramsEquivalent: 1.0,
    isGramUnit: true,
  );

  final String labelEn;
  final String labelEs;
  final double gramsEquivalent;
  final bool isGramUnit;

  String localizedLabel(String languageCode) =>
      languageCode == 'es' ? labelEs : labelEn;

  /// Builds the full list of portion options for a food: its custom/household
  /// units first, always followed by standard `100 g` and `1 g` options.
  static List<PortionOption> fromFoodUnits(List<FoodUnit> dbUnits) {
    return <PortionOption>[
      for (final FoodUnit unit in dbUnits)
        PortionOption(
          labelEn: unit.unitNameEn,
          labelEs: unit.unitNameEs,
          gramsEquivalent: unit.gramsEquivalent,
        ),
      standard100g,
      standard1g,
    ];
  }
}

/// Calculated nutritional preview for a specific food portion.
class PortionNutritionPreview {
  const PortionNutritionPreview({
    required this.totalGrams,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.fiberGrams,
    this.sodiumMg = 0.0,
    this.sugarGrams = 0.0,
    this.saturatedFatGrams = 0.0,
  });

  final double totalGrams;
  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double fiberGrams;
  final double sodiumMg;
  final double sugarGrams;
  final double saturatedFatGrams;
}

/// Nutritional values normalized strictly per 100 g for Drift storage.
class NormalizedNutrition {
  const NormalizedNutrition({
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    required this.fiberPer100g,
    this.sodiumMgPer100g = 0.0,
    this.sugarPer100g = 0.0,
    this.saturatedFatPer100g = 0.0,
  });

  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;
  final double sodiumMgPer100g;
  final double sugarPer100g;
  final double saturatedFatPer100g;
}

/// Pure Dart helpers for portion scaling and serving-to-100g normalization.
abstract final class FoodPortionCalculator {
  /// Calculates total grams and scaled macros/micronutrients for [quantity]
  /// units of [gramsEquivalent] grams each.
  static PortionNutritionPreview calculatePortion({
    required Food food,
    required double quantity,
    required double gramsEquivalent,
  }) {
    final double totalGrams = quantity * gramsEquivalent;
    final double factor = totalGrams / 100.0;

    return PortionNutritionPreview(
      totalGrams: totalGrams,
      calories: food.caloriesPer100g * factor,
      proteinGrams: food.proteinPer100g * factor,
      carbsGrams: food.carbsPer100g * factor,
      fatsGrams: food.fatsPer100g * factor,
      fiberGrams: food.fiberPer100g * factor,
      sodiumMg: food.sodiumMgPer100g * factor,
      sugarGrams: food.sugarPer100g * factor,
      saturatedFatGrams: food.saturatedFatPer100g * factor,
    );
  }

  /// Normalizes nutrition label values reported for [servingGrams] into
  /// values per 100 g. Throws [ArgumentError] if [servingGrams] <= 0.
  static NormalizedNutrition normalizeTo100g({
    required double servingGrams,
    required double calories,
    required double proteinGrams,
    required double carbsGrams,
    required double fatsGrams,
    double fiberGrams = 0.0,
    double sodiumMg = 0.0,
    double sugarGrams = 0.0,
    double saturatedFatGrams = 0.0,
  }) {
    if (servingGrams <= 0) {
      throw ArgumentError.value(
        servingGrams,
        'servingGrams',
        'Serving size in grams must be strictly positive.',
      );
    }

    final double factor = 100.0 / servingGrams;
    return NormalizedNutrition(
      caloriesPer100g: calories * factor,
      proteinPer100g: proteinGrams * factor,
      carbsPer100g: carbsGrams * factor,
      fatsPer100g: fatsGrams * factor,
      fiberPer100g: fiberGrams * factor,
      sodiumMgPer100g: sodiumMg * factor,
      sugarPer100g: sugarGrams * factor,
      saturatedFatPer100g: saturatedFatGrams * factor,
    );
  }
}
