/// Origin / reliability classification for a food or meal nutrition entry.
///
/// Stored as a nullable string column (`Foods.source`) so legacy SQLite rows
/// migrate cleanly without breaking existing records or JSON backups.
enum FoodNutritionSource {
  /// Official Colombian Food Composition Table (ICBF TCAC 2018).
  icbfOfficial('icbf_official'),

  /// ICBF TCAC 2018 entry whose values were estimated/adjusted due to a
  /// verified source erratum (e.g. A011 cooked brown rice 1:3 hydration yield).
  icbfEstimated('icbf_estimated'),

  /// Curated local catalog (`colombia_foods.json`) or OCR nutrition label.
  official('official'),

  /// USDA FoodData Central Branded Foods API.
  usda('usda'),

  /// Open Food Facts community database (Colombia / World).
  openFoodFacts('open_food_facts'),

  /// Manually entered custom food by the user.
  user('user'),

  /// BYOK Gemini AI estimation from photo or natural-language description.
  aiEstimate('ai_estimate'),

  /// Imported recipe nutrition from the sister app ChefLab (`macrolab://add-food`).
  chefLab('cheflab');

  const FoodNutritionSource(this.storageValue);

  final String storageValue;

  /// Resolves the canonical [FoodNutritionSource] from an optional stored
  /// string plus fallback metadata for legacy rows where `source` is `null`.
  static FoodNutritionSource resolve({
    String? rawSource,
    bool isCustom = false,
    String? unitLabelEn,
    String? unitLabelEs,
  }) {
    final String normalized = (rawSource ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'icbf_official':
      case 'icbf':
      case 'icbf_tcac':
      case 'icbf (oficial)':
      case 'icbf (official)':
        return FoodNutritionSource.icbfOfficial;
      case 'icbf_estimated':
      case 'icbf (estimado)':
      case 'icbf (estimated)':
        return FoodNutritionSource.icbfEstimated;
      case 'official':
      case 'ocr':
      case 'label':
      case 'catalog':
        return FoodNutritionSource.official;
      case 'usda':
      case 'usda_fdc':
        return FoodNutritionSource.usda;
      case 'open_food_facts':
      case 'openfoodfacts':
      case 'off':
        return FoodNutritionSource.openFoodFacts;
      case 'cheflab':
      case 'chefia':
        return FoodNutritionSource.chefLab;
      case 'ai_estimate':
      case 'ai':
      case 'ai_photo':
      case 'ai_text':
        return FoodNutritionSource.aiEstimate;
      case 'user':
      case 'custom':
      case 'manual':
        return FoodNutritionSource.user;
    }

    // Legacy quick-add AI logs embed "(AI Photo)" / "(AI Text)" / "(Foto IA)"
    // / "(Texto IA)" in their unit labels.
    final String combinedUnit =
        '${unitLabelEn ?? ''} ${unitLabelEs ?? ''}'.toLowerCase();
    if (combinedUnit.contains('ai photo') ||
        combinedUnit.contains('ai text') ||
        combinedUnit.contains('foto ia') ||
        combinedUnit.contains('texto ia')) {
      return FoodNutritionSource.aiEstimate;
    }

    return isCustom ? FoodNutritionSource.user : FoodNutritionSource.official;
  }
}
