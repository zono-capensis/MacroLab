import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/utils/app_logger.dart';

/// Parsed household unit entry from `assets/data/colombia_foods.json`.
class CatalogFoodUnit {
  const CatalogFoodUnit({
    required this.unitNameEn,
    required this.unitNameEs,
    required this.gramsEquivalent,
  });

  factory CatalogFoodUnit.fromJson(Map<String, dynamic> json) {
    final Object? unitEn = json['unitNameEn'];
    final Object? unitEs = json['unitNameEs'];
    final Object? grams = json['gramsEquivalent'];

    if (unitEn is! String || unitEn.trim().isEmpty) {
      throw const FormatException('Catalog unit missing valid unitNameEn.');
    }
    if (unitEs is! String || unitEs.trim().isEmpty) {
      throw const FormatException('Catalog unit missing valid unitNameEs.');
    }
    if (grams is! num || grams <= 0) {
      throw const FormatException(
        'Catalog unit missing positive gramsEquivalent.',
      );
    }

    return CatalogFoodUnit(
      unitNameEn: unitEn.trim(),
      unitNameEs: unitEs.trim(),
      gramsEquivalent: grams.toDouble(),
    );
  }

  final String unitNameEn;
  final String unitNameEs;
  final double gramsEquivalent;
}

/// Parsed food catalog entry from `assets/data/colombia_foods.json`.
class CatalogFoodItem {
  const CatalogFoodItem({
    required this.nameEn,
    required this.nameEs,
    this.brand,
    this.barcode,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    this.fiberPer100g = 0.0,
    this.sodiumMgPer100g = 0.0,
    this.sugarPer100g = 0.0,
    this.saturatedFatPer100g = 0.0,
    this.rawToCookedRatio = 1.0,
    required this.units,
  });

  factory CatalogFoodItem.fromJson(Map<String, dynamic> json) {
    final Object? nameEn = json['nameEn'];
    final Object? nameEs = json['nameEs'];
    final Object? category = json['category'];
    if (nameEn is! String || nameEn.trim().isEmpty) {
      throw const FormatException('Catalog food missing valid nameEn.');
    }
    if (nameEs is! String || nameEs.trim().isEmpty) {
      throw const FormatException('Catalog food missing valid nameEs.');
    }
    if (category is! String || category.trim().isEmpty) {
      throw const FormatException('Catalog food missing valid category.');
    }

    final Object? rawUnits = json['units'] ?? const <dynamic>[];
    if (rawUnits is! List<dynamic>) {
      throw const FormatException('Catalog food units must be a JSON list.');
    }

    final List<CatalogFoodUnit> parsedUnits = rawUnits.map((Object? item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Catalog unit entry must be a JSON object.');
      }
      return CatalogFoodUnit.fromJson(item);
    }).toList();

    final String? brand =
        json['brand'] is String && (json['brand'] as String).trim().isNotEmpty
            ? (json['brand'] as String).trim()
            : null;
    final String? barcode = json['barcode'] is String &&
            (json['barcode'] as String).trim().isNotEmpty
        ? (json['barcode'] as String).trim()
        : null;

    return CatalogFoodItem(
      nameEn: nameEn.trim(),
      nameEs: nameEs.trim(),
      brand: brand,
      barcode: barcode,
      category: category.trim(),
      caloriesPer100g: _requireNonNegative(json, 'caloriesPer100g'),
      proteinPer100g: _requireNonNegative(json, 'proteinPer100g'),
      carbsPer100g: _requireNonNegative(json, 'carbsPer100g'),
      fatsPer100g: _requireNonNegative(json, 'fatsPer100g'),
      fiberPer100g: _optionalNonNegative(json, 'fiberPer100g'),
      sodiumMgPer100g: _optionalNonNegative(json, 'sodiumMgPer100g'),
      sugarPer100g: _optionalNonNegative(json, 'sugarPer100g'),
      saturatedFatPer100g: _optionalNonNegative(json, 'saturatedFatPer100g'),
      rawToCookedRatio: _optionalPositive(json, 'rawToCookedRatio', 1.0),
      units: parsedUnits,
    );
  }

  static double _optionalPositive(
    Map<String, dynamic> map,
    String key,
    double fallback,
  ) {
    final Object? value = map[key];
    if (value == null) {
      return fallback;
    }
    if (value is! num || value <= 0) {
      throw FormatException('Invalid non-positive numeric field "$key".');
    }
    return value.toDouble();
  }

  static double _requireNonNegative(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is! num || value < 0) {
      throw FormatException('Invalid or negative numeric field "$key".');
    }
    return value.toDouble();
  }

  static double _optionalNonNegative(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value == null) {
      return 0.0;
    }
    if (value is! num || value < 0) {
      throw FormatException('Invalid or negative numeric field "$key".');
    }
    return value.toDouble();
  }

  final String nameEn;
  final String nameEs;
  final String? brand;
  final String? barcode;
  final String category;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;
  final double sodiumMgPer100g;
  final double sugarPer100g;
  final double saturatedFatPer100g;
  final double rawToCookedRatio;
  final List<CatalogFoodUnit> units;
}

/// Loads and idempotently seeds the offline Colombia food catalog from
/// `assets/data/colombia_foods.json` into Drift `Foods` and `FoodUnits`.
class DatabaseSeeder {
  const DatabaseSeeder(this.db);

  static const String catalogAssetPath = 'assets/data/colombia_foods.json';

  final AppDatabase db;

  /// Parses and validates the JSON array from [jsonContent].
  static List<CatalogFoodItem> parseCatalogJson(String jsonContent) {
    final Object? decoded = jsonDecode(jsonContent);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Colombia catalog root must be a JSON array.');
    }

    return decoded.map((Object? raw) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Each catalog entry must be a JSON object.');
      }
      return CatalogFoodItem.fromJson(raw);
    }).toList();
  }

  Future<String?> _loadCatalogAssetString() async {
    try {
      return await rootBundle.loadString(catalogAssetPath);
    } catch (e, st) {
      AppLogger.warning(
        'DatabaseSeeder',
        'Asset bundle unavailable, trying local disk fallback',
        error: e,
      );
      // Pure Dart unit tests (without Flutter ServicesBinding) can read
      // the repository asset file directly from disk.
      try {
        final File localFile = File(catalogAssetPath);
        if (await localFile.exists()) {
          return await localFile.readAsString();
        }
      } catch (diskErr, diskSt) {
        AppLogger.error(
          'DatabaseSeeder',
          diskErr,
          diskSt,
          'Failed reading catalog JSON from disk fallback',
        );
      }
      AppLogger.error(
        'DatabaseSeeder',
        e,
        st,
        'Failed loading initial food catalog asset',
      );
      return null;
    }
  }

  /// Idempotently inserts all foods from `assets/data/colombia_foods.json`
  /// that do not yet exist in Drift (checked by `barcode` or lowercase `nameEs`).
  /// Returns the number of newly inserted foods.
  Future<int> seedInitialCatalogIfNeeded({String? overrideJson}) async {
    final String? jsonContent =
        overrideJson ?? await _loadCatalogAssetString();
    if (jsonContent == null || jsonContent.trim().isEmpty) {
      return 0;
    }

    final List<CatalogFoodItem> catalogItems = parseCatalogJson(jsonContent);
    int insertedCount = 0;

    await db.transaction(() async {
      final List<Food> existingFoods = await db.select(db.foods).get();
      final Map<String, Food> existingByBarcode = <String, Food>{
        for (final Food food in existingFoods)
          if (food.barcode != null && food.barcode!.trim().isNotEmpty)
            food.barcode!.trim(): food,
      };
      final Map<String, Food> existingByNameEs = <String, Food>{
        for (final Food food in existingFoods)
          food.nameEs.trim().toLowerCase(): food,
      };

      for (final CatalogFoodItem item in catalogItems) {
        final String normalizedNameEs = item.nameEs.trim().toLowerCase();
        final Food? matched = (item.barcode != null
                ? existingByBarcode[item.barcode!]
                : null) ??
            existingByNameEs[normalizedNameEs];

        if (matched != null) {
          // Sync nutritional-role category, rawToCookedRatio, and official
          // provenance tag for existing non-custom catalog items.
          if (!matched.isCustom &&
              (matched.category != item.category ||
                  matched.rawToCookedRatio != item.rawToCookedRatio ||
                  matched.source == null)) {
            await (db.update(db.foods)
                  ..where(($FoodsTable tbl) => tbl.id.equals(matched.id)))
                .write(
              FoodsCompanion(
                category: Value<String>(item.category),
                rawToCookedRatio: Value<double>(item.rawToCookedRatio),
                source: const Value<String?>('official'),
              ),
            );
          }
          continue;
        }

        final int foodId = await db.into(db.foods).insert(
              FoodsCompanion.insert(
                nameEn: item.nameEn,
                nameEs: item.nameEs,
                brand: item.brand != null
                    ? Value<String>(item.brand!)
                    : const Value<String>.absent(),
                barcode: item.barcode != null
                    ? Value<String>(item.barcode!)
                    : const Value<String>.absent(),
                category: item.category,
                caloriesPer100g: item.caloriesPer100g,
                proteinPer100g: item.proteinPer100g,
                carbsPer100g: item.carbsPer100g,
                fatsPer100g: item.fatsPer100g,
                fiberPer100g: Value<double>(item.fiberPer100g),
                sodiumMgPer100g: Value<double>(item.sodiumMgPer100g),
                sugarPer100g: Value<double>(item.sugarPer100g),
                saturatedFatPer100g: Value<double>(item.saturatedFatPer100g),
                rawToCookedRatio: Value<double>(item.rawToCookedRatio),
                source: const Value<String?>('official'),
              ),
            );

        for (final CatalogFoodUnit unit in item.units) {
          await db.into(db.foodUnits).insert(
                FoodUnitsCompanion.insert(
                  foodId: foodId,
                  unitNameEn: unit.unitNameEn,
                  unitNameEs: unit.unitNameEs,
                  gramsEquivalent: unit.gramsEquivalent,
                ),
              );
        }

        final Food insertedPlaceholder = Food(
          id: foodId,
          nameEn: item.nameEn,
          nameEs: item.nameEs,
          brand: item.brand,
          barcode: item.barcode,
          category: item.category,
          caloriesPer100g: item.caloriesPer100g,
          proteinPer100g: item.proteinPer100g,
          carbsPer100g: item.carbsPer100g,
          fatsPer100g: item.fatsPer100g,
          fiberPer100g: item.fiberPer100g,
          sodiumMgPer100g: item.sodiumMgPer100g,
          sugarPer100g: item.sugarPer100g,
          saturatedFatPer100g: item.saturatedFatPer100g,
          transFatGrams: 0.0,
          cholesterolMg: 0.0,
          addedSugarGrams: 0.0,
          vitaminDMcg: 0.0,
          calciumMg: 0.0,
          ironMg: 0.0,
          potassiumMg: 0.0,
          rawToCookedRatio: item.rawToCookedRatio,
          isCustom: false,
        );
        if (item.barcode != null) {
          existingByBarcode[item.barcode!] = insertedPlaceholder;
        }
        existingByNameEs[normalizedNameEs] = insertedPlaceholder;
        insertedCount++;
      }
    });

    return insertedCount;
  }

  /// Convenience alias for first-launch creation hooks.
  Future<void> seed() async {
    await seedInitialCatalogIfNeeded();
  }
}
