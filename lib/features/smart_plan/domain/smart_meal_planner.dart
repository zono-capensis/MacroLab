import 'dart:math' as math;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

/// Nutritional role used by [SmartMealPlanner] to build balanced meals.
enum FoodRole {
  protein('protein'),
  carb('carb'),
  fat('fat'),
  veggieFruit('veggie_fruit'),
  completeMeals('complete_meals'),
  dairyOther('dairy_other');

  const FoodRole(this.storageValue);

  final String storageValue;

  static FoodRole fromCategory(String category) {
    final String normalized = category.trim().toLowerCase();
    return switch (normalized) {
      'protein' => FoodRole.protein,
      'carb' || 'grains' || 'legumes' => FoodRole.carb,
      'fat' || 'fats' => FoodRole.fat,
      'veggie_fruit' || 'vegetables' || 'fruits' => FoodRole.veggieFruit,
      'complete_meals' || 'complete_meal' => FoodRole.completeMeals,
      _ => FoodRole.dairyOther,
    };
  }
}

/// Single food item inside a generated [PlannedMeal] with practical portioning
/// and lock state.
class PlannedMealItem {
  const PlannedMealItem({
    required this.mealType,
    required this.role,
    required this.food,
    required this.grams,
    required this.quantity,
    required this.unitLabelEn,
    required this.unitLabelEs,
    this.isLocked = false,
  });

  final MealType mealType;
  final FoodRole role;
  final Food food;
  final double grams;
  final double quantity;
  final String unitLabelEn;
  final String unitLabelEs;
  final bool isLocked;

  double get _factor => grams / 100.0;

  double get calories => food.caloriesPer100g * _factor;
  double get proteinGrams => food.proteinPer100g * _factor;
  double get carbsGrams => food.carbsPer100g * _factor;
  double get fatsGrams => food.fatsPer100g * _factor;
  double get fiberGrams => (food.fiberPer100g ?? 0.0) * _factor;
  double get sodiumMg => (food.sodiumMgPer100g ?? 0.0) * _factor;

  MacroTotals get totals => MacroTotals(
        calories: calories,
        proteinGrams: proteinGrams,
        carbsGrams: carbsGrams,
        fatsGrams: fatsGrams,
        fiberGrams: fiberGrams,
        sodiumMg: sodiumMg,
      );

  String localizedName(String languageCode) {
    if (languageCode == 'es') {
      return food.nameEs.trim().isNotEmpty ? food.nameEs : food.nameEn;
    }
    return food.nameEn.trim().isNotEmpty ? food.nameEn : food.nameEs;
  }

  String localizedUnit(String languageCode) =>
      languageCode == 'es' ? unitLabelEs : unitLabelEn;

  PlannedMealItem copyWith({
    Food? food,
    double? grams,
    double? quantity,
    String? unitLabelEn,
    String? unitLabelEs,
    bool? isLocked,
  }) {
    return PlannedMealItem(
      mealType: mealType,
      role: role,
      food: food ?? this.food,
      grams: grams ?? this.grams,
      quantity: quantity ?? this.quantity,
      unitLabelEn: unitLabelEn ?? this.unitLabelEn,
      unitLabelEs: unitLabelEs ?? this.unitLabelEs,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

/// One meal block (`breakfast`, `lunch`, `dinner`, or `snack`) in a [SmartMealPlan].
class PlannedMeal {
  const PlannedMeal({
    required this.mealType,
    required this.items,
    required this.totals,
  });

  final MealType mealType;
  final List<PlannedMealItem> items;
  final MacroTotals totals;
}

/// Full 4-meal daily plan optimized offline against [MacroTargets].
class SmartMealPlan {
  const SmartMealPlan({
    required this.meals,
    required this.targets,
    required this.totals,
  });

  final Map<MealType, PlannedMeal> meals;
  final MacroTargets targets;
  final MacroTotals totals;

  List<PlannedMealItem> get allItems => <PlannedMealItem>[
        for (final MealType meal in MealType.values)
          ...(meals[meal]?.items ?? const <PlannedMealItem>[]),
      ];

  double get calorieErrorRatio => targets.calories > 0
      ? (totals.calories - targets.calories).abs() / targets.calories
      : 0.0;

  double get proteinErrorRatio => targets.proteinGrams > 0
      ? (totals.proteinGrams - targets.proteinGrams).abs() /
          targets.proteinGrams
      : 0.0;

  double get carbsErrorRatio => targets.carbsGrams > 0
      ? (totals.carbsGrams - targets.carbsGrams).abs() / targets.carbsGrams
      : 0.0;

  double get fatsErrorRatio => targets.fatsGrams > 0
      ? (totals.fatsGrams - targets.fatsGrams).abs() / targets.fatsGrams
      : 0.0;
}

/// Pure Dart offline meal plan optimizer inspired by Fitia Smart.
///
/// Distributes daily targets across Breakfast (25%), Lunch (35%), Dinner (25%),
/// and Snacks (15%), solves per-meal 3×3 macro linear systems, rounds to
/// practical portions (5 g steps or whole eggs), and applies a fast global
/// coordinate-polish pass so daily calories and macros land within ±5% while
/// strictly preserving any user-locked foods.
abstract final class SmartMealPlanner {
  static const Map<MealType, double> mealShares = <MealType, double>{
    MealType.breakfast: 0.25,
    MealType.lunch: 0.35,
    MealType.dinner: 0.25,
    MealType.snack: 0.15,
  };

  static const Set<String> _breakfastProteins = <String>{
    'whole egg',
    'egg white',
    'plain greek yogurt',
    'fresh white cheese',
    'whey protein powder',
    'alpina plain greek yogurt',
    'alpina zero sugar greek yogurt',
    'colanta plain greek yogurt',
    'pietrán turkey ham',
    'pietrán turkey breast slices',
  };

  static const Set<String> _breakfastCarbs = <String>{
    'rolled oats',
    'whole wheat bread',
    'white corn arepa',
    'yellow corn arepa',
    'banana',
    'bimbo whole wheat sliced bread',
    'bimbo cero cero whole wheat bread',
    'quaker rolled oats',
  };

  static const Set<String> _breakfastFats = <String>{
    'avocado (hass)',
    'peanut butter',
    'almonds',
    'olive oil',
    'chia seeds',
  };

  static const Set<String> _breakfastVeggieFruits = <String>{
    'strawberries',
    'apple',
    'papaya',
    'spinach (raw)',
    'tomato (chonto)',
    'orange',
  };

  static const Set<String> _mainMealProteins = <String>{
    'chicken breast (cooked)',
    'lean beef sirloin (cooked)',
    'tilapia / mojarra fillet (cooked)',
    'rainbow trout (cooked)',
    'salmon fillet (cooked)',
    'canned tuna in water',
    'pork tenderloin (cooked)',
    'turkey breast (cooked)',
    'lean ground beef (cooked)',
    "van camp's tuna in water",
    'zenú tuna in water',
  };

  static const Set<String> _mainMealCarbs = <String>{
    'white rice (cooked)',
    'brown rice (cooked)',
    'boiled potato (sabanera)',
    'sweet potato (baked)',
    'pasta (cooked)',
    'quinoa (cooked)',
    'boiled cassava / yuca',
    'ripe plantain (cooked)',
    'lentils (cooked)',
    'black beans (cooked)',
    'red kidney / cargamanto beans (cooked)',
  };

  static const Set<String> _mainMealFats = <String>{
    'olive oil',
    'avocado (hass)',
    'almonds',
    'sunflower oil',
  };

  static const Set<String> _mainMealVeggies = <String>{
    'broccoli (steamed)',
    'tomato (chonto)',
    'spinach (raw)',
    'carrot',
    'cucumber',
    'zucchini',
    'cauliflower (cooked)',
    'green beans (habichuela)',
    'batavia lettuce',
  };

  static const Set<String> _snackProteins = <String>{
    'plain greek yogurt',
    'whey protein powder',
    'alpina zero sugar greek yogurt',
    'alpina plain greek yogurt',
    'colanta plain greek yogurt',
    'canned tuna in water',
    'whole egg',
    'fresh white cheese',
  };

  static const Set<String> _snackCarbs = <String>{
    'banana',
    'rolled oats',
    'whole wheat bread',
    'tosh honey & oats crackers',
    'tosh fiber & honey crackers',
  };

  static const Set<String> _snackFats = <String>{
    'almonds',
    'peanut butter',
    'walnuts',
    'roasted unsalted peanuts',
  };

  /// Generates a complete 4-meal plan matching [targets] using [availableFoods]
  /// while keeping every item in [lockedItems] unchanged.
  static SmartMealPlan generatePlan({
    required MacroTargets targets,
    required List<Food> availableFoods,
    List<PlannedMealItem> lockedItems = const <PlannedMealItem>[],
    int? seed,
  }) {
    final math.Random rng = math.Random(seed);
    final List<Food> usableFoods = _filterReadyToEat(availableFoods);

    final Map<MealType, List<PlannedMealItem>> lockedByMeal =
        <MealType, List<PlannedMealItem>>{
      for (final MealType meal in MealType.values) meal: <PlannedMealItem>[],
    };
    for (final PlannedMealItem item in lockedItems) {
      lockedByMeal[item.mealType]!.add(item.copyWith(isLocked: true));
    }

    final Set<int> usedMainProteins = <int>{};
    final Set<int> usedMainCarbs = <int>{};
    final List<_MutablePlanItem> workingItems = <_MutablePlanItem>[];

    for (final MealType meal in MealType.values) {
      final double share = mealShares[meal]!;
      final List<PlannedMealItem> mealLocked = lockedByMeal[meal]!;

      for (final PlannedMealItem locked in mealLocked) {
        workingItems.add(_MutablePlanItem.fromPlanned(locked));
      }

      final Set<FoodRole> lockedRoles =
          mealLocked.map((PlannedMealItem e) => e.role).toSet();
      final Set<int> mealFoodIds =
          mealLocked.map((PlannedMealItem e) => e.food.id).toSet();

      final Food? veggieFood =
          meal != MealType.snack && !lockedRoles.contains(FoodRole.veggieFruit)
              ? _pickCandidate(
                  foods: usableFoods,
                  mealType: meal,
                  role: FoodRole.veggieFruit,
                  rng: rng,
                  excludeIds: mealFoodIds,
                )
              : null;

      _MutablePlanItem? veggieDraft;
      if (veggieFood != null) {
        final double defaultVeggieGrams =
            meal == MealType.breakfast ? 80.0 : 100.0;
        veggieDraft = _MutablePlanItem(
          mealType: meal,
          role: FoodRole.veggieFruit,
          food: veggieFood,
          grams: defaultVeggieGrams,
          isLocked: false,
        );
        mealFoodIds.add(veggieFood.id);
      }

      final Food? proteinFood = !lockedRoles.contains(FoodRole.protein)
          ? _pickCandidate(
              foods: usableFoods,
              mealType: meal,
              role: FoodRole.protein,
              rng: rng,
              excludeIds: <int>{
                ...mealFoodIds,
                if (meal == MealType.lunch || meal == MealType.dinner)
                  ...usedMainProteins,
              },
            )
          : null;
      if (proteinFood != null) {
        mealFoodIds.add(proteinFood.id);
        if (meal == MealType.lunch || meal == MealType.dinner) {
          usedMainProteins.add(proteinFood.id);
        }
      }

      final Food? carbFood = !lockedRoles.contains(FoodRole.carb)
          ? _pickCandidate(
              foods: usableFoods,
              mealType: meal,
              role: FoodRole.carb,
              rng: rng,
              excludeIds: <int>{
                ...mealFoodIds,
                if (meal == MealType.lunch || meal == MealType.dinner)
                  ...usedMainCarbs,
              },
            )
          : null;
      if (carbFood != null) {
        mealFoodIds.add(carbFood.id);
        if (meal == MealType.lunch || meal == MealType.dinner) {
          usedMainCarbs.add(carbFood.id);
        }
      }

      final Food? fatFood = !lockedRoles.contains(FoodRole.fat)
          ? _pickCandidate(
              foods: usableFoods,
              mealType: meal,
              role: FoodRole.fat,
              rng: rng,
              excludeIds: mealFoodIds,
            )
          : null;

      // Subtract locked + veggie baseline macros from this meal's target.
      double reqP = targets.proteinGrams * share;
      double reqC = targets.carbsGrams * share;
      double reqF = targets.fatsGrams * share;

      for (final PlannedMealItem locked in mealLocked) {
        reqP -= locked.proteinGrams;
        reqC -= locked.carbsGrams;
        reqF -= locked.fatsGrams;
      }
      if (veggieDraft != null) {
        reqP -= veggieDraft.proteinGrams;
        reqC -= veggieDraft.carbsGrams;
        reqF -= veggieDraft.fatsGrams;
      }

      final List<_MutablePlanItem> solvedMealItems = _solveMealMacroLinearSystem(
        mealType: meal,
        proteinFood: proteinFood,
        carbFood: carbFood,
        fatFood: fatFood,
        reqProtein: math.max(reqP, 0.0),
        reqCarbs: math.max(reqC, 0.0),
        reqFats: math.max(reqF, 0.0),
      );

      workingItems.addAll(solvedMealItems);
      if (veggieDraft != null) {
        workingItems.add(veggieDraft);
      }
    }

    _polishDailyTotals(workingItems, targets);
    return _assemblePlan(workingItems, targets);
  }

  /// Replaces only the food at ([mealType], [itemIndex]) in [currentPlan] with
  /// an alternative from the same [FoodRole] category, keeping all other food
  /// choices and locked items intact while rebalancing unlocked portions.
  static SmartMealPlan swapItem({
    required SmartMealPlan currentPlan,
    required MealType mealType,
    required int itemIndex,
    required List<Food> availableFoods,
    int? seed,
  }) {
    final PlannedMeal? targetMeal = currentPlan.meals[mealType];
    if (targetMeal == null ||
        itemIndex < 0 ||
        itemIndex >= targetMeal.items.length) {
      return currentPlan;
    }

    final PlannedMealItem original = targetMeal.items[itemIndex];
    final math.Random rng = math.Random(seed);
    final List<Food> usableFoods = _filterReadyToEat(availableFoods);

    final Set<int> mealFoodIds =
        targetMeal.items.map((PlannedMealItem e) => e.food.id).toSet();
    final Food? replacement = _pickCandidate(
      foods: usableFoods,
      mealType: mealType,
      role: original.role,
      rng: rng,
      excludeIds: mealFoodIds,
      mustExcludeId: original.food.id,
    );

    if (replacement == null || replacement.id == original.food.id) {
      return currentPlan;
    }

    final List<_MutablePlanItem> workingItems = <_MutablePlanItem>[];
    for (final MealType meal in MealType.values) {
      final List<PlannedMealItem> items =
          currentPlan.meals[meal]?.items ?? const <PlannedMealItem>[];
      for (int i = 0; i < items.length; i++) {
        final PlannedMealItem item = items[i];
        if (meal == mealType && i == itemIndex) {
          // Initialize replacement grams proportionally by its primary macro density.
          final double initialGrams = _estimateEquivalentGrams(
            oldItem: item,
            newFood: replacement,
          );
          workingItems.add(
            _MutablePlanItem(
              mealType: meal,
              role: item.role,
              food: replacement,
              grams: _roundPracticalGrams(replacement, initialGrams),
              isLocked: false,
            ),
          );
        } else {
          workingItems.add(_MutablePlanItem.fromPlanned(item));
        }
      }
    }

    _polishDailyTotals(workingItems, currentPlan.targets);
    return _assemblePlan(workingItems, currentPlan.targets);
  }

  static double _estimateEquivalentGrams({
    required PlannedMealItem oldItem,
    required Food newFood,
  }) {
    final double oldGrams = oldItem.grams;
    double? ratio;
    switch (oldItem.role) {
      case FoodRole.protein:
        if (newFood.proteinPer100g > 1.0 && oldItem.food.proteinPer100g > 1.0) {
          ratio = oldItem.food.proteinPer100g / newFood.proteinPer100g;
        }
      case FoodRole.carb:
        if (newFood.carbsPer100g > 1.0 && oldItem.food.carbsPer100g > 1.0) {
          ratio = oldItem.food.carbsPer100g / newFood.carbsPer100g;
        }
      case FoodRole.fat:
        if (newFood.fatsPer100g > 1.0 && oldItem.food.fatsPer100g > 1.0) {
          ratio = oldItem.food.fatsPer100g / newFood.fatsPer100g;
        }
      case FoodRole.veggieFruit:
      case FoodRole.completeMeals:
      case FoodRole.dairyOther:
        ratio = 1.0;
    }
    final double raw = oldGrams * (ratio ?? 1.0);
    return raw.clamp(_minGramsFor(newFood, oldItem.role), _maxGramsFor(newFood, oldItem.role));
  }

  static List<Food> _filterReadyToEat(List<Food> foods) {
    final List<Food> ready = foods.where((Food f) {
      final String combined = '${f.nameEn} ${f.nameEs}'.toLowerCase();
      return !combined.contains('uncooked') &&
          !combined.contains('(crudo)') &&
          !combined.contains('(cruda)') &&
          !combined.contains('corn flour') &&
          !combined.contains('harina de maíz');
    }).toList();
    return ready.isNotEmpty ? ready : foods;
  }

  static Set<String> _preferredNamesFor(MealType meal, FoodRole role) {
    return switch ((meal, role)) {
      (MealType.breakfast, FoodRole.protein) => _breakfastProteins,
      (MealType.breakfast, FoodRole.carb) => _breakfastCarbs,
      (MealType.breakfast, FoodRole.fat) => _breakfastFats,
      (MealType.breakfast, FoodRole.veggieFruit) => _breakfastVeggieFruits,
      (MealType.snack, FoodRole.protein) => _snackProteins,
      (MealType.snack, FoodRole.carb) => _snackCarbs,
      (MealType.snack, FoodRole.fat) => _snackFats,
      (_, FoodRole.protein) => _mainMealProteins,
      (_, FoodRole.carb) => _mainMealCarbs,
      (_, FoodRole.fat) => _mainMealFats,
      (_, FoodRole.veggieFruit) => _mainMealVeggies,
      _ => const <String>{},
    };
  }

  static Food? _pickCandidate({
    required List<Food> foods,
    required MealType mealType,
    required FoodRole role,
    required math.Random rng,
    Set<int> excludeIds = const <int>{},
    int? mustExcludeId,
  }) {
    final List<Food> byRole = foods
        .where((Food f) => FoodRole.fromCategory(f.category) == role)
        .toList();
    if (byRole.isEmpty) {
      return null;
    }

    final Set<String> preferredNames = _preferredNamesFor(mealType, role);

    List<Food> pool = byRole
        .where(
          (Food f) =>
              preferredNames.contains(f.nameEn.toLowerCase()) &&
              !excludeIds.contains(f.id),
        )
        .toList();

    if (pool.isEmpty) {
      pool = byRole
          .where(
            (Food f) =>
                preferredNames.contains(f.nameEn.toLowerCase()) &&
                f.id != mustExcludeId,
          )
          .toList();
    }

    if (pool.isEmpty) {
      pool = byRole.where((Food f) => !excludeIds.contains(f.id)).toList();
    }

    if (pool.isEmpty) {
      pool = byRole.where((Food f) => f.id != mustExcludeId).toList();
    }

    if (pool.isEmpty) {
      pool = byRole;
    }

    return pool[rng.nextInt(pool.length)];
  }

  /// Solves the per-meal linear macro system `[P, C, F]` for up to 3 unlocked
  /// macro-anchor foods and clamps/rounds each to practical gram portions.
  static List<_MutablePlanItem> _solveMealMacroLinearSystem({
    required MealType mealType,
    required Food? proteinFood,
    required Food? carbFood,
    required Food? fatFood,
    required double reqProtein,
    required double reqCarbs,
    required double reqFats,
  }) {
    final List<({FoodRole role, Food food})> slots =
        <({FoodRole role, Food food})>[
      if (proteinFood != null) (role: FoodRole.protein, food: proteinFood),
      if (carbFood != null) (role: FoodRole.carb, food: carbFood),
      if (fatFood != null) (role: FoodRole.fat, food: fatFood),
    ];

    if (slots.isEmpty) {
      return const <_MutablePlanItem>[];
    }

    List<double> grams = List<double>.filled(slots.length, 0.0);

    if (slots.length == 3) {
      final List<double>? solved3 = _solve3x3(
        <List<double>>[
          <double>[
            slots[0].food.proteinPer100g,
            slots[1].food.proteinPer100g,
            slots[2].food.proteinPer100g,
          ],
          <double>[
            slots[0].food.carbsPer100g,
            slots[1].food.carbsPer100g,
            slots[2].food.carbsPer100g,
          ],
          <double>[
            slots[0].food.fatsPer100g,
            slots[1].food.fatsPer100g,
            slots[2].food.fatsPer100g,
          ],
        ],
        <double>[reqProtein, reqCarbs, reqFats],
      );

      if (solved3 != null &&
          solved3[0] >= 0 &&
          solved3[1] >= 0 &&
          solved3[2] >= 0) {
        grams = <double>[
          solved3[0] * 100.0,
          solved3[1] * 100.0,
          solved3[2] * 100.0,
        ];
      } else {
        // Fallback when one macro is already satisfied (e.g., salmon/eggs cover fats):
        // solve 2×2 for protein + carb, then add fat only for any remaining fat deficit.
        final List<double>? solved2 = _solve2x2(
          slots[0].food.proteinPer100g,
          slots[1].food.proteinPer100g,
          slots[0].food.carbsPer100g,
          slots[1].food.carbsPer100g,
          reqProtein,
          reqCarbs,
        );
        final double xP = solved2 != null
            ? math.max(solved2[0], 0.0)
            : (slots[0].food.proteinPer100g > 0
                ? reqProtein / slots[0].food.proteinPer100g
                : 0.0);
        final double xC = solved2 != null
            ? math.max(solved2[1], 0.0)
            : (slots[1].food.carbsPer100g > 0
                ? reqCarbs / slots[1].food.carbsPer100g
                : 0.0);
        final double remF = reqFats -
            (xP * slots[0].food.fatsPer100g) -
            (xC * slots[1].food.fatsPer100g);
        final double xF = remF > 0 && slots[2].food.fatsPer100g > 0
            ? remF / slots[2].food.fatsPer100g
            : 0.0;
        grams = <double>[xP * 100.0, xC * 100.0, xF * 100.0];
      }
    } else {
      // 1 or 2 unlocked slots (because user locked the other role(s) in this meal).
      double remP = reqProtein;
      double remC = reqCarbs;
      double remF = reqFats;

      for (int i = 0; i < slots.length; i++) {
        final Food f = slots[i].food;
        final double x = switch (slots[i].role) {
          FoodRole.protein =>
            f.proteinPer100g > 0 ? math.max(remP, 0.0) / f.proteinPer100g : 0.0,
          FoodRole.carb =>
            f.carbsPer100g > 0 ? math.max(remC, 0.0) / f.carbsPer100g : 0.0,
          FoodRole.fat =>
            f.fatsPer100g > 0 ? math.max(remF, 0.0) / f.fatsPer100g : 0.0,
          _ => 0.5,
        };
        grams[i] = x * 100.0;
        remP -= x * f.proteinPer100g;
        remC -= x * f.carbsPer100g;
        remF -= x * f.fatsPer100g;
      }
    }

    final List<_MutablePlanItem> items = <_MutablePlanItem>[];
    for (int i = 0; i < slots.length; i++) {
      final Food food = slots[i].food;
      final FoodRole role = slots[i].role;
      final double clamped = grams[i].clamp(0.0, _maxGramsFor(food, role));
      final double rounded = _roundPracticalGrams(food, clamped);
      items.add(
        _MutablePlanItem(
          mealType: mealType,
          role: role,
          food: food,
          grams: rounded,
          isLocked: false,
        ),
      );
    }
    return items;
  }

  /// Fast deterministic coordinate-descent polish over unlocked items using
  /// practical step sizes (`5 g` or `60 g` for whole eggs) to tighten daily
  /// calorie and macro convergence well within ±5%.
  static void _polishDailyTotals(
    List<_MutablePlanItem> items,
    MacroTargets targets,
  ) {
    final List<_MutablePlanItem> unlocked =
        items.where((_MutablePlanItem item) => !item.isLocked).toList();
    if (unlocked.isEmpty) {
      return;
    }

    double currentError = _dailyObjectiveError(items, targets);

    // Coarse-then-fine coordinate passes (20g -> 10g -> 5g; eggs always 60g).
    for (final double passStep in <double>[20.0, 10.0, 5.0]) {
      for (int iter = 0; iter < 50; iter++) {
        _MutablePlanItem? bestItem;
        double bestGrams = 0.0;
        double bestError = currentError;

        for (final _MutablePlanItem item in unlocked) {
          final double step = _isWholeEgg(item.food) ? 60.0 : passStep;
          final double minG = _minGramsFor(item.food, item.role);
          final double maxG = _maxGramsFor(item.food, item.role);
          final double original = item.grams;

          for (final double candidate in <double>[
            original + step,
            original - step,
          ]) {
            if (candidate < minG || candidate > maxG) {
              continue;
            }
            item.grams = candidate;
            final double err = _dailyObjectiveError(items, targets);
            if (err + 1e-9 < bestError) {
              bestError = err;
              bestItem = item;
              bestGrams = candidate;
            }
          }
          item.grams = original;
        }

        if (bestItem == null) {
          break;
        }
        bestItem.grams = bestGrams;
        currentError = bestError;
      }
    }
  }

  static double _dailyObjectiveError(
    List<_MutablePlanItem> items,
    MacroTargets targets,
  ) {
    double kcal = 0.0;
    double protein = 0.0;
    double carbs = 0.0;
    double fats = 0.0;

    for (final _MutablePlanItem item in items) {
      kcal += item.calories;
      protein += item.proteinGrams;
      carbs += item.carbsGrams;
      fats += item.fatsGrams;
    }

    final double eKcal =
        targets.calories > 0 ? (kcal - targets.calories) / targets.calories : 0.0;
    final double ePro = targets.proteinGrams > 0
        ? (protein - targets.proteinGrams) / targets.proteinGrams
        : 0.0;
    final double eCarb = targets.carbsGrams > 0
        ? (carbs - targets.carbsGrams) / targets.carbsGrams
        : 0.0;
    final double eFat = targets.fatsGrams > 0
        ? (fats - targets.fatsGrams) / targets.fatsGrams
        : 0.0;

    return (2.0 * eKcal * eKcal) +
        (1.6 * ePro * ePro) +
        (1.3 * eCarb * eCarb) +
        (1.6 * eFat * eFat);
  }

  static SmartMealPlan _assemblePlan(
    List<_MutablePlanItem> workingItems,
    MacroTargets targets,
  ) {
    final Map<MealType, List<PlannedMealItem>> grouped =
        <MealType, List<PlannedMealItem>>{
      for (final MealType meal in MealType.values) meal: <PlannedMealItem>[],
    };

    for (final _MutablePlanItem item in workingItems) {
      if (!item.isLocked && item.grams <= 0) {
        continue;
      }
      grouped[item.mealType]!.add(item.toPlanned());
    }

    final Map<MealType, PlannedMeal> meals = <MealType, PlannedMeal>{};
    MacroTotals dailyTotals = MacroTotals.zero;

    for (final MealType meal in MealType.values) {
      final List<PlannedMealItem> list =
          List<PlannedMealItem>.unmodifiable(grouped[meal]!);
      MacroTotals mealTotals = MacroTotals.zero;
      for (final PlannedMealItem item in list) {
        mealTotals = mealTotals + item.totals;
      }
      meals[meal] = PlannedMeal(
        mealType: meal,
        items: list,
        totals: mealTotals,
      );
      dailyTotals = dailyTotals + mealTotals;
    }

    return SmartMealPlan(
      meals: Map<MealType, PlannedMeal>.unmodifiable(meals),
      targets: targets,
      totals: dailyTotals,
    );
  }

  static bool _isWholeEgg(Food food) =>
      food.nameEn.trim().toLowerCase() == 'whole egg';

  static bool _isPureOil(Food food) {
    final String lower = food.nameEn.toLowerCase();
    return lower.contains('oil') || food.fatsPer100g >= 80.0;
  }

  static double _minGramsFor(Food food, FoodRole role) {
    if (_isWholeEgg(food)) {
      return 60.0; // at least 1 large egg when selected
    }
    if (role == FoodRole.fat) {
      return 0.0; // fat slot may drop to 0g if protein already supplies enough fat
    }
    if (role == FoodRole.veggieFruit) {
      return 40.0;
    }
    return 15.0;
  }

  static double _maxGramsFor(Food food, FoodRole role) {
    if (_isWholeEgg(food)) {
      return 240.0; // up to 4 eggs per meal
    }
    if (_isPureOil(food)) {
      return 35.0;
    }
    return switch (role) {
      FoodRole.fat => 120.0,
      FoodRole.veggieFruit => 200.0,
      FoodRole.protein => 350.0,
      FoodRole.carb => 450.0,
      FoodRole.completeMeals => 600.0,
      FoodRole.dairyOther => 350.0,
    };
  }

  static double _roundPracticalGrams(Food food, double rawGrams) {
    if (_isWholeEgg(food)) {
      final int eggs = (rawGrams / 60.0).round().clamp(1, 4);
      return eggs * 60.0;
    }
    if (rawGrams < 2.5) {
      return 0.0;
    }
    return (rawGrams / 5.0).round() * 5.0;
  }

  /// Solves a 3×3 linear system via Gaussian elimination with partial pivoting.
  static List<double>? _solve3x3(List<List<double>> a, List<double> b) {
    final List<List<double>> m = <List<double>>[
      <double>[a[0][0], a[0][1], a[0][2], b[0]],
      <double>[a[1][0], a[1][1], a[1][2], b[1]],
      <double>[a[2][0], a[2][1], a[2][2], b[2]],
    ];

    for (int col = 0; col < 3; col++) {
      int pivotRow = col;
      double maxVal = m[col][col].abs();
      for (int r = col + 1; r < 3; r++) {
        if (m[r][col].abs() > maxVal) {
          maxVal = m[r][col].abs();
          pivotRow = r;
        }
      }
      if (maxVal < 1e-6) {
        return null;
      }
      if (pivotRow != col) {
        final List<double> tmp = m[col];
        m[col] = m[pivotRow];
        m[pivotRow] = tmp;
      }
      for (int r = col + 1; r < 3; r++) {
        final double factor = m[r][col] / m[col][col];
        for (int c = col; c < 4; c++) {
          m[r][c] -= factor * m[col][c];
        }
      }
    }

    final List<double> x = List<double>.filled(3, 0.0);
    for (int r = 2; r >= 0; r--) {
      double sum = m[r][3];
      for (int c = r + 1; c < 3; c++) {
        sum -= m[r][c] * x[c];
      }
      x[r] = sum / m[r][r];
    }
    return x;
  }

  /// Solves a 2×2 linear system via Cramer's rule.
  static List<double>? _solve2x2(
    double a11,
    double a12,
    double a21,
    double a22,
    double b1,
    double b2,
  ) {
    final double det = (a11 * a22) - (a12 * a21);
    if (det.abs() < 1e-6) {
      return null;
    }
    return <double>[
      ((b1 * a22) - (a12 * b2)) / det,
      ((a11 * b2) - (b1 * a21)) / det,
    ];
  }
}

class _MutablePlanItem {
  _MutablePlanItem({
    required this.mealType,
    required this.role,
    required this.food,
    required this.grams,
    required this.isLocked,
    this.lockedQuantity,
    this.lockedUnitEn,
    this.lockedUnitEs,
  });

  factory _MutablePlanItem.fromPlanned(PlannedMealItem item) {
    return _MutablePlanItem(
      mealType: item.mealType,
      role: item.role,
      food: item.food,
      grams: item.grams,
      isLocked: item.isLocked,
      lockedQuantity: item.isLocked ? item.quantity : null,
      lockedUnitEn: item.isLocked ? item.unitLabelEn : null,
      lockedUnitEs: item.isLocked ? item.unitLabelEs : null,
    );
  }

  final MealType mealType;
  final FoodRole role;
  final Food food;
  double grams;
  final bool isLocked;
  final double? lockedQuantity;
  final String? lockedUnitEn;
  final String? lockedUnitEs;

  double get _factor => grams / 100.0;
  double get calories => food.caloriesPer100g * _factor;
  double get proteinGrams => food.proteinPer100g * _factor;
  double get carbsGrams => food.carbsPer100g * _factor;
  double get fatsGrams => food.fatsPer100g * _factor;

  PlannedMealItem toPlanned() {
    if (isLocked &&
        lockedQuantity != null &&
        lockedUnitEn != null &&
        lockedUnitEs != null) {
      return PlannedMealItem(
        mealType: mealType,
        role: role,
        food: food,
        grams: grams,
        quantity: lockedQuantity!,
        unitLabelEn: lockedUnitEn!,
        unitLabelEs: lockedUnitEs!,
        isLocked: true,
      );
    }

    if (SmartMealPlanner._isWholeEgg(food)) {
      final double eggs = (grams / 60.0).roundToDouble();
      return PlannedMealItem(
        mealType: mealType,
        role: role,
        food: food,
        grams: eggs * 60.0,
        quantity: eggs,
        unitLabelEn: '1 large egg',
        unitLabelEs: '1 huevo grande',
        isLocked: isLocked,
      );
    }

    return PlannedMealItem(
      mealType: mealType,
      role: role,
      food: food,
      grams: grams,
      quantity: grams,
      unitLabelEn: '1 g',
      unitLabelEs: '1 g',
      isLocked: isLocked,
    );
  }
}
