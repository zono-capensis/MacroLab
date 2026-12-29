import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/features/food_log/domain/serving_size_presets.dart';

/// Preparation state toggled in [PortionSelectorSheet] for foods whose weight
/// changes significantly during cooking (e.g. rice, pasta, legumes, meats).
enum PreparationState {
  raw,
  cooked,
}

/// Represents a selectable portion unit in the live portion selector.
class PortionOption {
  const PortionOption({
    required this.labelEn,
    required this.labelEs,
    required this.gramsEquivalent,
    this.isGramUnit = false,
    this.isEstimated = false,
    this.isLiquidMl = false,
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

  factory PortionOption.fromHouseholdPreset(HouseholdServingPreset preset) {
    return PortionOption(
      labelEn: preset.labelEn,
      labelEs: preset.labelEs,
      gramsEquivalent: preset.grams,
      isEstimated: true,
      isLiquidMl: preset.isLiquidMl,
    );
  }

  final String labelEn;
  final String labelEs;
  final double gramsEquivalent;
  final bool isGramUnit;
  final bool isEstimated;
  final bool isLiquidMl;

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
    this.fiberGrams,
    double? enteredGrams,
    this.sodiumMg,
    this.sugarGrams,
    this.saturatedFatGrams,
  }) : enteredGrams = enteredGrams ?? totalGrams;

  /// Nutritional equivalent grams matching the food's stored 100 g reference.
  final double totalGrams;

  /// Raw/cooked weight actually weighed by the user before ratio conversion.
  final double enteredGrams;

  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double? fiberGrams;
  final double? sodiumMg;
  final double? sugarGrams;
  final double? saturatedFatGrams;

  bool get wasConverted => (enteredGrams - totalGrams).abs() > 0.05;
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
    this.transFatPer100g = 0.0,
    this.cholesterolMgPer100g = 0.0,
    this.addedSugarPer100g = 0.0,
    this.vitaminDMcgPer100g = 0.0,
    this.calciumMgPer100g = 0.0,
    this.ironMgPer100g = 0.0,
    this.potassiumMgPer100g = 0.0,
  });

  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;
  final double sodiumMgPer100g;
  final double sugarPer100g;
  final double saturatedFatPer100g;
  final double transFatPer100g;
  final double cholesterolMgPer100g;
  final double addedSugarPer100g;
  final double vitaminDMcgPer100g;
  final double calciumMgPer100g;
  final double ironMgPer100g;
  final double potassiumMgPer100g;
}

/// Pure Dart helpers for portion scaling, Raw vs. Cooked conversion, and
/// serving-to-100g normalization.
abstract final class FoodPortionCalculator {
  /// Returns `true` when [food] defines a meaningful `rawToCookedRatio != 1.0`.
  static bool supportsPreparationToggle(Food food) {
    return food.rawToCookedRatio > 0 &&
        (food.rawToCookedRatio - 1.0).abs() > 0.001;
  }

  /// Infers whether [food]'s stored per-100 g nutrition represents the cooked
  /// (`true`) or raw/uncooked (`false`) state based on its bilingual names.
  static bool isFoodStoredCooked(Food food) {
    final String combined = '${food.nameEn} ${food.nameEs}'.toLowerCase();
    const List<String> rawKeywords = <String>[
      'uncooked',
      'raw',
      'crudo',
      'cruda',
      'dry',
    ];
    for (final String keyword in rawKeywords) {
      if (combined.contains(keyword)) {
        return false;
      }
    }

    const List<String> cookedKeywords = <String>[
      'cooked',
      'boiled',
      'baked',
      'steamed',
      'grilled',
      'roasted',
      'cocid',
      'hervid',
      'hornead',
      'al vapor',
      'asad',
    ];
    for (final String keyword in cookedKeywords) {
      if (combined.contains(keyword)) {
        return true;
      }
    }
    return false;
  }

  /// Returns the default [PreparationState] matching [food]'s stored values.
  static PreparationState defaultPreparationState(Food food) {
    return isFoodStoredCooked(food)
        ? PreparationState.cooked
        : PreparationState.raw;
  }

  /// Converts [enteredGrams] weighed in [selectedState] into the equivalent
  /// grams in [food]'s stored reference state using `food.rawToCookedRatio`
  /// (`cookedWeight / rawWeight`).
  static double convertToStoredGrams({
    required Food food,
    required double enteredGrams,
    required PreparationState selectedState,
  }) {
    if (!supportsPreparationToggle(food) || enteredGrams <= 0) {
      return enteredGrams;
    }

    final PreparationState storedState = defaultPreparationState(food);
    if (selectedState == storedState) {
      return enteredGrams;
    }

    // Stored as cooked, user weighed raw -> cooked equivalent = raw * ratio.
    if (storedState == PreparationState.cooked &&
        selectedState == PreparationState.raw) {
      return enteredGrams * food.rawToCookedRatio;
    }

    // Stored as raw, user weighed cooked -> raw equivalent = cooked / ratio.
    return enteredGrams / food.rawToCookedRatio;
  }

  /// Calculates total grams (converted to the food's stored reference state
  /// when [preparationState] is provided) and scaled macros/micronutrients for
  /// [quantity] units of [gramsEquivalent] grams each.
  static PortionNutritionPreview calculatePortion({
    required Food food,
    required double quantity,
    required double gramsEquivalent,
    PreparationState? preparationState,
  }) {
    final double enteredGrams = quantity * gramsEquivalent;
    final double totalGrams = preparationState == null
        ? enteredGrams
        : convertToStoredGrams(
            food: food,
            enteredGrams: enteredGrams,
            selectedState: preparationState,
          );
    final double factor = totalGrams / 100.0;

    return PortionNutritionPreview(
      totalGrams: totalGrams,
      enteredGrams: enteredGrams,
      calories: food.caloriesPer100g * factor,
      proteinGrams: food.proteinPer100g * factor,
      carbsGrams: food.carbsPer100g * factor,
      fatsGrams: food.fatsPer100g * factor,
      fiberGrams:
          food.fiberPer100g != null ? food.fiberPer100g! * factor : null,
      sodiumMg:
          food.sodiumMgPer100g != null ? food.sodiumMgPer100g! * factor : null,
      sugarGrams:
          food.sugarPer100g != null ? food.sugarPer100g! * factor : null,
      saturatedFatGrams: food.saturatedFatPer100g != null
          ? food.saturatedFatPer100g! * factor
          : null,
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
    double transFatGrams = 0.0,
    double cholesterolMg = 0.0,
    double addedSugarGrams = 0.0,
    double vitaminDMcg = 0.0,
    double calciumMg = 0.0,
    double ironMg = 0.0,
    double potassiumMg = 0.0,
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
      transFatPer100g: transFatGrams * factor,
      cholesterolMgPer100g: cholesterolMg * factor,
      addedSugarPer100g: addedSugarGrams * factor,
      vitaminDMcgPer100g: vitaminDMcg * factor,
      calciumMgPer100g: calciumMg * factor,
      ironMgPer100g: ironMg * factor,
      potassiumMgPer100g: potassiumMg * factor,
    );
  }
}
