import 'package:drift/drift.dart';

import 'package:macrolab/core/database/tables/foods.dart';

/// Household measurement units (e.g., cup, tbsp, egg) mapped to grams for a food.
class FoodUnits extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// References [Foods.id] with `ON DELETE CASCADE`.
  IntColumn get foodId => integer()();

  TextColumn get unitNameEn => text()();

  TextColumn get unitNameEs => text()();

  RealColumn get gramsEquivalent => real()();

  @override
  List<String> get customConstraints => const <String>[
        'FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE',
      ];
}
