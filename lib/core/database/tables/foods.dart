import 'package:drift/drift.dart';

/// Offline bilingual food catalog with all nutritional values normalized per 100g.
class Foods extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nameEn => text()();

  TextColumn get nameEs => text()();

  TextColumn get brand => text().nullable()();

  TextColumn get category => text()();

  RealColumn get caloriesPer100g => real()();

  RealColumn get proteinPer100g => real()();

  RealColumn get carbsPer100g => real()();

  RealColumn get fatsPer100g => real()();

  RealColumn get fiberPer100g => real().withDefault(const Constant<double>(0.0))();

  BoolColumn get isCustom => boolean().withDefault(const Constant<bool>(false))();
}
