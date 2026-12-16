import 'dart:math' as math;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

/// Remaining daily calorie and macronutrient deficits to fill.
class MacroGap {
  const MacroGap({
    required this.remainingCalories,
    required this.remainingProteinGrams,
    required this.remainingCarbsGrams,
    required this.remainingFatsGrams,
  });

  factory MacroGap.fromDashboardSummary(DailyDashboardSummary summary) {
    return MacroGap(
      remainingCalories: math.max(0.0, summary.target.calories - summary.consumed.calories),
      remainingProteinGrams: math.max(0.0, summary.target.proteinGrams - summary.consumed.proteinGrams),
      remainingCarbsGrams: math.max(0.0, summary.target.carbsGrams - summary.consumed.carbsGrams),
      remainingFatsGrams: math.max(0.0, summary.target.fatsGrams - summary.consumed.fatsGrams),
    );
  }

  final double remainingCalories;
  final double remainingProteinGrams;
  final double remainingCarbsGrams;
  final double remainingFatsGrams;

  bool get hasMeaningfulGap => remainingCalories >= 40.0;
}

/// Ranked food or saved recipe suggestion with calculated optimal portion to
/// cover the user's remaining macros without blowing their calorie budget.
class MacroGapSuggestion {
  const MacroGapSuggestion({
    this.food,
    this.recipe,
    required this.suggestedGrams,
    required this.suggestedServings,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.fitScore,
  }) : assert(food != null || recipe != null);

  final Food? food;
  final RecipeWithItems? recipe;

  /// Suggested grams (for foods or cooked-weight recipes).
  final double suggestedGrams;

  /// Suggested servings multiplier (for saved recipes).
  final double suggestedServings;

  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;

  /// Composite fit score (`0..100`) — higher means closer alignment to the
  /// remaining macro ratio without exceeding remaining calories.
  final int fitScore;

  bool get isRecipe => recipe != null;

  String localizedName(String languageCode) {
    if (recipe != null) {
      return recipe!.localizedName(languageCode);
    }
    return languageCode == 'es' ? food!.nameEs : food!.nameEn;
  }
}

/// Pure Dart reverse macro-matcher ("What can I eat?") that ranks foods and
/// saved recipes by how well an automatically calculated portion fills the
/// remaining macro deficits without exceeding remaining calories.
abstract final class MacroGapMatcher {
  static double _roundTo5Grams(double grams) {
    final double rounded = (grams / 5.0).round() * 5.0;
    return rounded.clamp(20.0, 400.0);
  }

  /// Returns up to [limit] ranked [MacroGapSuggestion]s tailored to [gap].
  static List<MacroGapSuggestion> findMatches({
    required MacroGap gap,
    required List<Food> foods,
    List<RecipeWithItems> recipes = const <RecipeWithItems>[],
    int limit = 15,
  }) {
    if (!gap.hasMeaningfulGap) {
      return const <MacroGapSuggestion>[];
    }

    final List<MacroGapSuggestion> candidates = <MacroGapSuggestion>[];
    final double maxCalories = gap.remainingCalories * 1.05;

    for (final Food food in foods) {
      if (food.caloriesPer100g <= 5.0) {
        continue;
      }

      // Compute optimal gram scale minimizing weighted squared error on P, C, F
      // subject to not exceeding `maxCalories`.
      final double maxGramsByCal =
          (maxCalories / food.caloriesPer100g) * 100.0;
      if (maxGramsByCal < 20.0) {
        continue;
      }

      final double pPerG = food.proteinPer100g / 100.0;
      final double cPerG = food.carbsPer100g / 100.0;
      final double fPerG = food.fatsPer100g / 100.0;

      // Weighted least-squares scalar projection in calorie-equivalent space
      // (protein weighted 1.4x to prioritize protein deficits cleanly).
      const double wp = 1.4;
      const double wc = 1.0;
      const double wf = 1.0;

      final double pK = pPerG * 4.0;
      final double cK = cPerG * 4.0;
      final double fK = fPerG * 9.0;

      final double gP = gap.remainingProteinGrams * 4.0;
      final double gC = gap.remainingCarbsGrams * 4.0;
      final double gF = gap.remainingFatsGrams * 9.0;

      final double num = (wp * pK * gP) + (wc * cK * gC) + (wf * fK * gF);
      final double den =
          (wp * pK * pK) + (wc * cK * cK) + (wf * fK * fK);
      if (den <= 1e-6 || num <= 0) {
        continue;
      }

      double optimalGrams = num / den;
      optimalGrams = math.min(optimalGrams, maxGramsByCal);
      optimalGrams = _roundTo5Grams(optimalGrams);

      // Re-verify rounded grams stay within calorie ceiling.
      if ((food.caloriesPer100g * (optimalGrams / 100.0)) > maxCalories) {
        optimalGrams = math.max(
          20.0,
          ((maxGramsByCal / 5.0).floor() * 5.0),
        );
      }

      final double factor = optimalGrams / 100.0;
      final double cal = food.caloriesPer100g * factor;
      if (cal > maxCalories || cal < 25.0) {
        continue;
      }

      final double p = food.proteinPer100g * factor;
      final double c = food.carbsPer100g * factor;
      final double f = food.fatsPer100g * factor;

      final int score = _scoreCandidate(
        gap: gap,
        calories: cal,
        protein: p,
        carbs: c,
        fats: f,
      );

      candidates.add(
        MacroGapSuggestion(
          food: food,
          suggestedGrams: optimalGrams,
          suggestedServings: 1.0,
          calories: cal,
          proteinGrams: p,
          carbsGrams: c,
          fatsGrams: f,
          fitScore: score,
        ),
      );
    }

    for (final RecipeWithItems recipe in recipes) {
      if (recipe.caloriesPerServing <= 10.0) {
        continue;
      }
      // Try practical serving multipliers (0.5, 1.0, 1.5, 2.0) and pick best.
      MacroGapSuggestion? bestForRecipe;
      for (final double mult in const <double>[0.5, 1.0, 1.5, 2.0]) {
        final double cal = recipe.caloriesPerServing * mult;
        if (cal > maxCalories || cal < 25.0) {
          continue;
        }
        final double p = recipe.proteinPerServing * mult;
        final double c = recipe.carbsPerServing * mult;
        final double f = recipe.fatsPerServing * mult;
        final int score = _scoreCandidate(
          gap: gap,
          calories: cal,
          protein: p,
          carbs: c,
          fats: f,
        );
        final double grams = recipe.supportsCookedWeightLogging
            ? (recipe.recipe.totalCookedWeightGrams! *
                (mult / (recipe.recipe.servings > 0 ? recipe.recipe.servings : 1.0)))
            : (recipe.gramsPerServing * mult);

        if (bestForRecipe == null || score > bestForRecipe.fitScore) {
          bestForRecipe = MacroGapSuggestion(
            recipe: recipe,
            suggestedGrams: grams,
            suggestedServings: mult,
            calories: cal,
            proteinGrams: p,
            carbsGrams: c,
            fatsGrams: f,
            fitScore: score,
          );
        }
      }
      if (bestForRecipe != null) {
        candidates.add(bestForRecipe);
      }
    }

    candidates.sort((MacroGapSuggestion a, MacroGapSuggestion b) {
      final int byScore = b.fitScore.compareTo(a.fitScore);
      if (byScore != 0) return byScore;
      return b.proteinGrams.compareTo(a.proteinGrams);
    });

    return List<MacroGapSuggestion>.unmodifiable(candidates.take(limit));
  }

  static int _scoreCandidate({
    required MacroGap gap,
    required double calories,
    required double protein,
    required double carbs,
    required double fats,
  }) {
    final double gapKcalSum = (gap.remainingProteinGrams * 4.0) +
        (gap.remainingCarbsGrams * 4.0) +
        (gap.remainingFatsGrams * 9.0);
    if (gapKcalSum <= 1.0) {
      return 0;
    }

    // Cosine similarity between candidate macro vector and remaining gap vector
    // rewards foods whose macro profile matches what is actually missing.
    final double aP = protein * 4.0;
    final double aC = carbs * 4.0;
    final double aF = fats * 9.0;
    final double bP = gap.remainingProteinGrams * 4.0;
    final double bC = gap.remainingCarbsGrams * 4.0;
    final double bF = gap.remainingFatsGrams * 9.0;

    final double dot = (aP * bP) + (aC * bC) + (aF * bF);
    final double magA = math.sqrt((aP * aP) + (aC * aC) + (aF * aF));
    final double magB = math.sqrt((bP * bP) + (bC * bC) + (bF * bF));
    final double alignment =
        (magA > 1e-6 && magB > 1e-6) ? (dot / (magA * magB)).clamp(0.0, 1.0) : 0.0;

    // Useful gap coverage capped at 100% per macro (overshooting adds zero gain).
    final double usefulKcal = math.min(aP, bP) +
        math.min(aC, bC) +
        math.min(aF, bF);
    final double coverage = (usefulKcal / gapKcalSum).clamp(0.0, 1.0);

    // Penalty for overshooting any individual macro past the remaining gap.
    final double overshootKcal = math.max(0.0, aP - bP) * 0.4 +
        math.max(0.0, aC - bC) * 0.8 +
        math.max(0.0, aF - bF) * 1.1;
    final double overshootPenalty =
        (overshootKcal / math.max(gap.remainingCalories, 100.0)).clamp(0.0, 1.0);

    final double rawScore =
        (alignment * 55.0) + (coverage * 45.0) - (overshootPenalty * 35.0);
    return rawScore.round().clamp(0, 100);
  }
}
