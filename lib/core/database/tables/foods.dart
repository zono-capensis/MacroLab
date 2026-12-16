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

  BoolColumn get isCustom =>
      boolean().withDefault(const Constant<bool>(false))();
}
