import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/features/smart_plan/domain/smart_meal_planner.dart';

/// Aggregated grocery item compiled from one or more days of a [SmartMealPlan].
class ShoppingListItem {
  const ShoppingListItem({
    required this.food,
    required this.totalGrams,
    this.unitCount,
    this.unitLabelEn,
    this.unitLabelEs,
  });

  final Food food;
  final double totalGrams;
  final double? unitCount;
  final String? unitLabelEn;
  final String? unitLabelEs;

  String localizedName(String languageCode) =>
      languageCode == 'es' ? food.nameEs : food.nameEn;

  String? localizedUnit(String languageCode) =>
      languageCode == 'es' ? unitLabelEs : unitLabelEn;

  /// Formats [totalGrams] as `g` (< 1000 g) or `kg` (>= 1000 g).
  String formattedWeight() {
    if (totalGrams >= 1000.0) {
      final double kg = totalGrams / 1000.0;
      final String formatted =
          kg == kg.roundToDouble() ? kg.round().toString() : kg.toStringAsFixed(2);
      return '$formatted kg';
    }
    return '${totalGrams.round()} g';
  }

  /// Formats household unit equivalent when available (e.g. `14 × 1 huevo grande`).
  String? formattedHouseholdSummary(String languageCode) {
    final String? unit = localizedUnit(languageCode);
    if (unitCount == null || unit == null || unit.isEmpty) {
      return null;
    }
    final String countText = unitCount == unitCount!.roundToDouble()
        ? unitCount!.round().toString()
        : unitCount!.toStringAsFixed(1);
    return '$countText × $unit';
  }
}

/// Pure Dart generator that aggregates a [SmartMealPlan] across 1–7 days into
/// a consolidated grocery checklist grouped by `food.id`.
abstract final class ShoppingListGenerator {
  static const Map<String, int> _categoryOrder = <String, int>{
    'protein': 0,
    'carb': 1,
    'veggie_fruit': 2,
    'fat': 3,
    'complete_meals': 4,
    'dairy_other': 5,
  };

  /// Aggregates all items in [plan] multiplied by [days] (clamped to `1..7`),
  /// summing total grams and household quantities per unique `food.id`.
  static List<ShoppingListItem> generate({
    required SmartMealPlan plan,
    required int days,
    Map<int, FoodUnit> preferredUnits = const <int, FoodUnit>{},
  }) {
    final int safeDays = days.clamp(1, 7);
    final Map<int, Food> foodsById = <int, Food>{};
    final Map<int, double> gramsById = <int, double>{};
    final Map<int, double> nonGramQtyById = <int, double>{};
    final Map<int, ({String en, String es})> unitLabelsById =
        <int, ({String en, String es})>{};

    for (final PlannedMealItem item in plan.allItems) {
      final int foodId = item.food.id;
      foodsById[foodId] = item.food;
      gramsById[foodId] = (gramsById[foodId] ?? 0.0) + (item.grams * safeDays);

      if (item.unitLabelEn != '1 g') {
        nonGramQtyById[foodId] =
            (nonGramQtyById[foodId] ?? 0.0) + (item.quantity * safeDays);
        unitLabelsById.putIfAbsent(
          foodId,
          () => (en: item.unitLabelEn, es: item.unitLabelEs),
        );
      }
    }

    final List<ShoppingListItem> result = <ShoppingListItem>[];
    for (final MapEntry<int, double> entry in gramsById.entries) {
      final int foodId = entry.key;
      final Food food = foodsById[foodId]!;
      final double totalGrams = entry.value;

      double? unitCount;
      String? unitLabelEn;
      String? unitLabelEs;

      if (unitLabelsById.containsKey(foodId)) {
        unitCount = nonGramQtyById[foodId];
        unitLabelEn = unitLabelsById[foodId]!.en;
        unitLabelEs = unitLabelsById[foodId]!.es;
      } else if (preferredUnits.containsKey(foodId)) {
        final FoodUnit unit = preferredUnits[foodId]!;
        if (unit.gramsEquivalent > 0) {
          unitCount = totalGrams / unit.gramsEquivalent;
          unitLabelEn = unit.unitNameEn;
          unitLabelEs = unit.unitNameEs;
        }
      }

      result.add(
        ShoppingListItem(
          food: food,
          totalGrams: totalGrams,
          unitCount: unitCount,
          unitLabelEn: unitLabelEn,
          unitLabelEs: unitLabelEs,
        ),
      );
    }

    result.sort((ShoppingListItem a, ShoppingListItem b) {
      final int catA = _categoryOrder[a.food.category] ?? 99;
      final int catB = _categoryOrder[b.food.category] ?? 99;
      if (catA != catB) {
        return catA.compareTo(catB);
      }
      return a.food.nameEn.toLowerCase().compareTo(b.food.nameEn.toLowerCase());
    });

    return List<ShoppingListItem>.unmodifiable(result);
  }

  /// Formats [items] into a clean plain-text checklist suitable for clipboard copy.
  static String formatAsPlainText({
    required List<ShoppingListItem> items,
    required String header,
    required String languageCode,
    Set<int> checkedFoodIds = const <int>{},
  }) {
    final StringBuffer buffer = StringBuffer()
      ..writeln(header)
      ..writeln();

    for (final ShoppingListItem item in items) {
      final String box = checkedFoodIds.contains(item.food.id) ? '[x]' : '[ ]';
      final String name = item.localizedName(languageCode);
      final String weight = item.formattedWeight();
      final String? household = item.formattedHouseholdSummary(languageCode);
      if (household != null) {
        buffer.writeln('$box $name — $weight ($household)');
      } else {
        buffer.writeln('$box $name — $weight');
      }
    }

    return buffer.toString().trimRight();
  }
}
