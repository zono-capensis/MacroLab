import 'package:url_launcher/url_launcher.dart';

import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/domain/macro_gap_matcher.dart';

/// Outcome of attempting to open the sister app **ChefLab**.
enum ChefLabLaunchStatus {
  launched,
  notInstalled,
}

/// Coordinates handoff from **MacroLab** meal recommendation surfaces to the
/// sister app **ChefLab** (`cheflab://recipes`).
///
/// ### Ecosystem Scope Boundaries
/// - **MacroLab**: Offline-first nutrition logging, macro targets, body
///   recomposition analytics, hydration, and clinical biomarkers.
/// - **ChefLab**: Recipe discovery, pantry inventory management, and cooking
///   workflows. Once a recipe is selected or cooked in ChefLab, it sends the
///   nutrition breakdown back into MacroLab via `macrolab://add-food`.
/// - **FormLab**: Strength/cardio training, workout load, readiness, and sleep
///   tracking (exchanged via `macrolab://sync` and `formlab://profile`).
class ChefLabHandoffService {
  const ChefLabHandoffService._();

  static const String scheme = 'cheflab';
  static const String recipesHost = 'recipes';

  /// Builds a `cheflab://recipes` deep link pre-populated with optional
  /// remaining calorie/macro targets so ChefLab can tailor recipe suggestions
  /// and return the chosen dish via `macrolab://add-food`.
  static Uri buildRecipesUri({
    MacroGap? gap,
    double? targetCalories,
    double? targetProteinGrams,
    double? targetCarbsGrams,
    double? targetFatsGrams,
    MealType? mealType,
  }) {
    final Map<String, String> params = <String, String>{
      'source': 'macrolab',
      'returnScheme': 'macrolab',
    };

    final double? kcal = gap?.remainingCalories ?? targetCalories;
    final double? protein = gap?.remainingProteinGrams ?? targetProteinGrams;
    final double? carbs = gap?.remainingCarbsGrams ?? targetCarbsGrams;
    final double? fats = gap?.remainingFatsGrams ?? targetFatsGrams;

    if (kcal != null && kcal > 0) {
      params['calories'] = kcal.round().toString();
    }
    if (protein != null && protein > 0) {
      params['protein'] = protein.round().toString();
    }
    if (carbs != null && carbs > 0) {
      params['carbs'] = carbs.round().toString();
    }
    if (fats != null && fats > 0) {
      params['fat'] = fats.round().toString();
    }
    if (mealType != null) {
      params['meal'] = mealType.storageValue;
    }

    return Uri(
      scheme: scheme,
      host: recipesHost,
      queryParameters: params,
    );
  }

  /// Attempts to open ChefLab via [buildRecipesUri]. Returns
  /// [ChefLabLaunchStatus.notInstalled] cleanly when no handler is available.
  static Future<ChefLabLaunchStatus> openChefLabRecipes({
    MacroGap? gap,
    double? targetCalories,
    double? targetProteinGrams,
    double? targetCarbsGrams,
    double? targetFatsGrams,
    MealType? mealType,
  }) async {
    final Uri uri = buildRecipesUri(
      gap: gap,
      targetCalories: targetCalories,
      targetProteinGrams: targetProteinGrams,
      targetCarbsGrams: targetCarbsGrams,
      targetFatsGrams: targetFatsGrams,
      mealType: mealType,
    );

    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      return launched
          ? ChefLabLaunchStatus.launched
          : ChefLabLaunchStatus.notInstalled;
    } catch (e, st) {
      AppLogger.warning(
        'ChefLabHandoffService',
        'Unable to launch ChefLab deep link ($uri)',
        error: e,
      );
      AppLogger.error('ChefLabHandoffService', e, st);
      return ChefLabLaunchStatus.notInstalled;
    }
  }
}
