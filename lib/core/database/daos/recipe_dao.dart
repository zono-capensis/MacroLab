import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/daily_logs.dart';
import 'package:macrolab/core/database/tables/foods.dart';
import 'package:macrolab/core/database/tables/recipe_items.dart';
import 'package:macrolab/core/database/tables/recipes.dart';

part 'recipe_dao.g.dart';

/// Single ingredient row joined with its [Food] metadata and scaled macros.
class RecipeItemWithFood {
  const RecipeItemWithFood({
    required this.item,
    required this.food,
  });

  final RecipeItem item;
  final Food food;

  double get _factor => item.totalGrams / 100.0;

  double get calories => food.caloriesPer100g * _factor;
  double get proteinGrams => food.proteinPer100g * _factor;
  double get carbsGrams => food.carbsPer100g * _factor;
  double get fatsGrams => food.fatsPer100g * _factor;
  double get fiberGrams => food.fiberPer100g * _factor;
  double get sodiumMg => food.sodiumMgPer100g * _factor;
}

/// Complete recipe with all joined ingredients plus total & per-serving macros.
class RecipeWithItems {
  const RecipeWithItems({
    required this.recipe,
    required this.items,
  });

  final Recipe recipe;
  final List<RecipeItemWithFood> items;

  double get _safeServings => recipe.servings > 0 ? recipe.servings : 1.0;

  double get totalGrams => items.fold<double>(
        0.0,
        (double sum, RecipeItemWithFood e) => sum + e.item.totalGrams,
      );

  double get totalCalories => items.fold<double>(
        0.0,
        (double sum, RecipeItemWithFood e) => sum + e.calories,
      );

  double get totalProteinGrams => items.fold<double>(
        0.0,
        (double sum, RecipeItemWithFood e) => sum + e.proteinGrams,
      );

  double get totalCarbsGrams => items.fold<double>(
        0.0,
        (double sum, RecipeItemWithFood e) => sum + e.carbsGrams,
      );

  double get totalFatsGrams => items.fold<double>(
        0.0,
        (double sum, RecipeItemWithFood e) => sum + e.fatsGrams,
      );

  double get caloriesPerServing => totalCalories / _safeServings;
  double get proteinPerServing => totalProteinGrams / _safeServings;
  double get carbsPerServing => totalCarbsGrams / _safeServings;
  double get fatsPerServing => totalFatsGrams / _safeServings;
  double get gramsPerServing => totalGrams / _safeServings;

  String localizedName(String languageCode) =>
      languageCode == 'es' ? recipe.nameEs : recipe.nameEn;
}

/// Data access object for user-created recipes ("My Meals") and logging them
/// into [DailyLogs].
@DriftAccessor(tables: <Type>[Recipes, RecipeItems, Foods, DailyLogs])
class RecipeDao extends DatabaseAccessor<AppDatabase> with _$RecipeDaoMixin {
  RecipeDao(super.db);

  /// Reactively observes all saved recipes with their joined ingredients and
  /// calculated total/per-serving macros.
  Stream<List<RecipeWithItems>> watchRecipes() {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(recipes).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(recipeItems, recipeItems.recipeId.equalsExp(recipes.id)),
      leftOuterJoin(foods, foods.id.equalsExp(recipeItems.foodId)),
    ])
          ..orderBy(<OrderingTerm>[
            OrderingTerm.desc(recipes.createdAt),
            OrderingTerm.desc(recipes.id),
            OrderingTerm.asc(recipeItems.id),
          ]);

    return query.watch().map((List<TypedResult> rows) {
      final Map<int, Recipe> recipeMap = <int, Recipe>{};
      final Map<int, List<RecipeItemWithFood>> itemsMap =
          <int, List<RecipeItemWithFood>>{};

      for (final TypedResult row in rows) {
        final Recipe recipe = row.readTable(recipes);
        recipeMap.putIfAbsent(recipe.id, () => recipe);
        itemsMap.putIfAbsent(recipe.id, () => <RecipeItemWithFood>[]);

        final RecipeItem? item = row.readTableOrNull(recipeItems);
        final Food? food = row.readTableOrNull(foods);
        if (item != null && food != null) {
          itemsMap[recipe.id]!.add(RecipeItemWithFood(item: item, food: food));
        }
      }

      return recipeMap.values
          .map(
            (Recipe recipe) => RecipeWithItems(
              recipe: recipe,
              items: List<RecipeItemWithFood>.unmodifiable(
                itemsMap[recipe.id] ?? const <RecipeItemWithFood>[],
              ),
            ),
          )
          .toList();
    });
  }

  /// Creates a new recipe (when [recipeId] is `null`) or updates an existing
  /// recipe and replaces all of its [items] inside a single transaction.
  Future<int> saveRecipeWithItems({
    int? recipeId,
    required String nameEn,
    required String nameEs,
    required double servings,
    required List<RecipeItemsCompanion> items,
  }) {
    return transaction(() async {
      final double safeServings = servings > 0 ? servings : 1.0;
      late final int targetId;

      if (recipeId == null) {
        targetId = await into(recipes).insert(
          RecipesCompanion.insert(
            nameEn: nameEn.trim(),
            nameEs: nameEs.trim(),
            servings: Value<double>(safeServings),
          ),
        );
      } else {
        targetId = recipeId;
        await (update(recipes)
              ..where(($RecipesTable tbl) => tbl.id.equals(targetId)))
            .write(
          RecipesCompanion(
            nameEn: Value<String>(nameEn.trim()),
            nameEs: Value<String>(nameEs.trim()),
            servings: Value<double>(safeServings),
          ),
        );
        await (delete(recipeItems)
              ..where(($RecipeItemsTable tbl) => tbl.recipeId.equals(targetId)))
            .go();
      }

      for (final RecipeItemsCompanion item in items) {
        await into(recipeItems).insert(
          item.copyWith(recipeId: Value<int>(targetId)),
        );
      }

      return targetId;
    });
  }

  /// Deletes the recipe with [id] (cascading its [RecipeItems]).
  Future<int> deleteRecipe(int id) {
    return (delete(recipes)..where(($RecipesTable tbl) => tbl.id.equals(id)))
        .go();
  }

  /// Logs [servingsMultiplier] servings of the recipe identified by [recipeId]
  /// into [DailyLogs] for [dateIso] and [mealType] inside a single transaction.
  ///
  /// Each ingredient's `quantity` and `totalGrams` is scaled by
  /// `servingsMultiplier / recipe.servings`. Returns the inserted `DailyLogs`
  /// row IDs so the caller can support instant undo.
  Future<List<int>> logRecipeToMeal({
    required int recipeId,
    required String dateIso,
    required String mealType,
    double servingsMultiplier = 1.0,
  }) {
    return transaction(() async {
      final Recipe? recipe = await (select(recipes)
            ..where(($RecipesTable tbl) => tbl.id.equals(recipeId))
            ..limit(1))
          .getSingleOrNull();
      if (recipe == null) {
        return const <int>[];
      }

      final List<RecipeItem> ingredients = await (select(recipeItems)
            ..where(($RecipeItemsTable tbl) => tbl.recipeId.equals(recipeId))
            ..orderBy(<OrderingTerm Function($RecipeItemsTable)>[
              ($RecipeItemsTable tbl) => OrderingTerm.asc(tbl.id),
            ]))
          .get();

      final double baseServings = recipe.servings > 0 ? recipe.servings : 1.0;
      final double scale = servingsMultiplier / baseServings;
      final List<int> insertedIds = <int>[];

      for (final RecipeItem ingredient in ingredients) {
        final int logId = await into(dailyLogs).insert(
          DailyLogsCompanion.insert(
            logDate: dateIso,
            mealType: mealType,
            foodId: Value<int?>(ingredient.foodId),
            quantity: ingredient.quantity * scale,
            unitLabelEn: ingredient.unitLabelEn,
            unitLabelEs: ingredient.unitLabelEs,
            totalGrams: ingredient.totalGrams * scale,
          ),
        );
        insertedIds.add(logId);
      }

      return insertedIds;
    });
  }
}
