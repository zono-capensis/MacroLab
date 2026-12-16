import 'package:drift/drift.dart';

import 'package:macrolab/core/database/tables/foods.dart';
import 'package:macrolab/core/database/tables/recipes.dart';

/// Ingredient lines belonging to a [Recipes] entry with portion metadata.
class RecipeItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// References [Recipes.id] with `ON DELETE CASCADE`.
  IntColumn get recipeId => integer()();

  /// References [Foods.id] with `ON DELETE CASCADE`.
  IntColumn get foodId => integer()();

  RealColumn get quantity => real()();

  TextColumn get unitLabelEn => text()();

  TextColumn get unitLabelEs => text()();

  RealColumn get totalGrams => real()();

  @override
  List<String> get customConstraints => const <String>[
        'FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE',
        'FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE',
      ];
}
