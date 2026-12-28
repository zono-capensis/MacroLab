import 'package:drift/drift.dart';

/// Offline bilingual food catalog with all nutritional values normalized per 100g.
class Foods extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nameEn => text()();

  TextColumn get nameEs => text()();

  TextColumn get brand => text().nullable()();

  TextColumn get category => text()();

  /// Optional EAN/UPC barcode indexed for instant offline lookups.
  TextColumn get barcode => text().nullable()();

  RealColumn get caloriesPer100g => real()();

  RealColumn get proteinPer100g => real()();

  RealColumn get carbsPer100g => real()();

  RealColumn get fatsPer100g => real()();

  RealColumn get fiberPer100g =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get sodiumMgPer100g =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get sugarPer100g =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get saturatedFatPer100g =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get transFatGrams =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get cholesterolMg =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get addedSugarGrams =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get vitaminDMcg =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get calciumMg =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get ironMg =>
      real().withDefault(const Constant<double>(0.0))();

  RealColumn get potassiumMg =>
      real().withDefault(const Constant<double>(0.0))();

  /// Optional advanced micronutrients per 100g (nullable for full backwards
  /// compatibility with existing rows and JSON imports).
  RealColumn get vitaminB12Mcg => real().nullable()();

  RealColumn get magnesiumMg => real().nullable()();

  RealColumn get zincMg => real().nullable()();

  RealColumn get omega3Grams => real().nullable()();

  /// Yield ratio `cookedWeight / rawWeight` (e.g., `2.5` for rice, `2.2` for
  /// pasta, `0.75` for chicken breast, `2.4` for lentils; `1.0` when unchanged).
  RealColumn get rawToCookedRatio =>
      real().withDefault(const Constant<double>(1.0))();

  /// Optional provenance tag for the nutritional values (e.g. `'official'`,
  /// `'usda'`, `'open_food_facts'`, `'user'`, `'ai_estimate'`, `'cheflab'`).
  /// Nullable for seamless migration of legacy rows.
  TextColumn get source => text().nullable()();

  BoolColumn get isCustom =>
      boolean().withDefault(const Constant<bool>(false))();
}
