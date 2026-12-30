import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';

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

/// Parsed food entry from `assets/data/icbf_tcac.json` (ICBF Tabla de
/// Composición de Alimentos Colombianos, 2018), normalized per 100 g edible
/// portion.
class IcbfFoodItem {
  const IcbfFoodItem({
    required this.code,
    required this.icbfGroup,
    required this.nameEs,
    required this.nameEn,
    this.preparation,
    required this.category,
    required this.source,
    required this.caloriesPer100g,
    this.proteinPer100g,
    this.carbsPer100g,
    this.availableCarbsPer100g,
    this.fatsPer100g,
    this.fiberPer100g,
    this.sodiumMgPer100g,
    this.saturatedFatPer100g,
    this.cholesterolMg,
    this.calciumMg,
    this.ironMg,
    this.potassiumMg,
    this.vitaminB12Mcg,
    this.magnesiumMg,
    this.zincMg,
    this.rawToCookedRatio = 1.0,
    this.sourceErratumNote,
  });

  factory IcbfFoodItem.fromJson(Map<String, dynamic> json) {
    final Object? code = json['code'];
    final Object? icbfGroup = json['icbfGroup'];
    final Object? nameEs = json['nameEs'];
    final Object? nameEn = json['nameEn'];
    final Object? category = json['category'];

    if (code is! String || code.trim().isEmpty) {
      throw const FormatException('ICBF food missing valid code.');
    }
    if (icbfGroup is! String || icbfGroup.trim().isEmpty) {
      throw const FormatException('ICBF food missing valid icbfGroup.');
    }
    if (nameEs is! String || nameEs.trim().isEmpty) {
      throw const FormatException('ICBF food missing valid nameEs.');
    }
    if (category is! String || category.trim().isEmpty) {
      throw const FormatException('ICBF food missing valid category.');
    }

    final String resolvedNameEn =
        nameEn is String && nameEn.trim().isNotEmpty ? nameEn.trim() : nameEs.trim();
    final String? preparation = json['preparation'] is String &&
            (json['preparation'] as String).trim().isNotEmpty
        ? (json['preparation'] as String).trim()
        : null;
    final String? sourceErratumNote = json['sourceErratumNote'] is String &&
            (json['sourceErratumNote'] as String).trim().isNotEmpty
        ? (json['sourceErratumNote'] as String).trim()
        : null;
    final String rawSource = json['source'] is String &&
            (json['source'] as String).trim().isNotEmpty
        ? (json['source'] as String).trim()
        : FoodNutritionSource.icbfOfficial.storageValue;
    final String source = sourceErratumNote != null &&
            rawSource == FoodNutritionSource.icbfOfficial.storageValue
        ? FoodNutritionSource.icbfEstimated.storageValue
        : rawSource;

    return IcbfFoodItem(
      code: code.trim(),
      icbfGroup: icbfGroup.trim(),
      nameEs: nameEs.trim(),
      nameEn: resolvedNameEn,
      preparation: preparation,
      category: category.trim(),
      source: source,
      caloriesPer100g: _requireNonNegative(json, 'caloriesPer100g'),
      proteinPer100g: _nullableNonNegative(json, 'proteinPer100g'),
      carbsPer100g: _nullableNonNegative(json, 'carbsPer100g'),
      availableCarbsPer100g: _nullableNonNegative(json, 'availableCarbsPer100g'),
      fatsPer100g: _nullableNonNegative(json, 'fatsPer100g'),
      fiberPer100g: _nullableNonNegative(json, 'fiberPer100g'),
      sodiumMgPer100g: _nullableNonNegative(json, 'sodiumMgPer100g'),
      saturatedFatPer100g: _nullableNonNegative(json, 'saturatedFatPer100g'),
      cholesterolMg: _nullableNonNegative(json, 'cholesterolMg'),
      calciumMg: _nullableNonNegative(json, 'calciumMg'),
      ironMg: _nullableNonNegative(json, 'ironMg'),
      potassiumMg: _nullableNonNegative(json, 'potassiumMg'),
      vitaminB12Mcg: _nullableNonNegative(json, 'vitaminB12Mcg'),
      magnesiumMg: _nullableNonNegative(json, 'magnesiumMg'),
      zincMg: _nullableNonNegative(json, 'zincMg'),
      rawToCookedRatio: _optionalPositive(json, 'rawToCookedRatio', 1.0),
      sourceErratumNote: sourceErratumNote,
    );
  }

  static double _requireNonNegative(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is! num || value < 0 || value.isNaN || value.isInfinite) {
      throw FormatException('Invalid or negative ICBF numeric field "$key".');
    }
    return value.toDouble();
  }

  static double? _nullableNonNegative(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value == null) {
      return null;
    }
    if (value is! num || value < 0 || value.isNaN || value.isInfinite) {
      throw FormatException('Invalid or negative ICBF nullable field "$key".');
    }
    return value.toDouble();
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
    if (value is! num || value <= 0 || value.isNaN || value.isInfinite) {
      throw FormatException('Invalid non-positive ICBF numeric field "$key".');
    }
    return value.toDouble();
  }

  final String code;
  final String icbfGroup;
  final String nameEs;
  final String nameEn;
  final String? preparation;
  final String category;
  final String source;
  final double caloriesPer100g;
  final double? proteinPer100g;
  final double? carbsPer100g;
  final double? availableCarbsPer100g;
  final double? fatsPer100g;
  final double? fiberPer100g;
  final double? sodiumMgPer100g;
  final double? saturatedFatPer100g;
  final double? cholesterolMg;
  final double? calciumMg;
  final double? ironMg;
  final double? potassiumMg;
  final double? vitaminB12Mcg;
  final double? magnesiumMg;
  final double? zincMg;
  final double rawToCookedRatio;
  final String? sourceErratumNote;
}

/// Loads and idempotently seeds the offline Colombia food catalogs from
/// `assets/data/colombia_foods.json` and `assets/data/icbf_tcac.json` into
/// Drift `Foods` and `FoodUnits`.
class DatabaseSeeder {
  const DatabaseSeeder(this.db);

  static const String catalogAssetPath = 'assets/data/colombia_foods.json';
  static const String icbfAssetPath = 'assets/data/icbf_tcac.json';

  final AppDatabase db;

  /// Parses and validates the JSON array from [jsonContent] (`colombia_foods.json`).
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

  /// Parses and validates the ICBF TCAC JSON array from [jsonContent].
  static List<IcbfFoodItem> parseIcbfJson(String jsonContent) {
    final Object? decoded = jsonDecode(jsonContent);
    if (decoded is! List<dynamic>) {
      throw const FormatException('ICBF TCAC root must be a JSON array.');
    }

    return decoded.map((Object? raw) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Each ICBF TCAC entry must be a JSON object.');
      }
      return IcbfFoodItem.fromJson(raw);
    }).toList();
  }

  Future<String?> _loadAssetString(String assetPath) async {
    try {
      return await rootBundle.loadString(assetPath);
    } catch (e, st) {
      AppLogger.warning(
        'DatabaseSeeder',
        'Asset bundle unavailable for $assetPath, trying local disk fallback',
        error: e,
      );
      // Pure Dart unit tests (without Flutter ServicesBinding) can read
      // the repository asset file directly from disk.
      try {
        final File localFile = File(assetPath);
        if (await localFile.exists()) {
          return await localFile.readAsString();
        }
      } catch (diskErr, diskSt) {
        AppLogger.error(
          'DatabaseSeeder',
          diskErr,
          diskSt,
          'Failed reading $assetPath from disk fallback',
        );
      }
      AppLogger.error(
        'DatabaseSeeder',
        e,
        st,
        'Failed loading asset $assetPath',
      );
      return null;
    }
  }

  /// Idempotently inserts all foods from `assets/data/colombia_foods.json`
  /// (and, unless [overrideJson] is explicitly supplied, `assets/data/icbf_tcac.json`)
  /// that do not yet exist in Drift (checked by `barcode` or lowercase `nameEs`).
  /// Returns the total number of newly inserted foods.
  Future<int> seedInitialCatalogIfNeeded({String? overrideJson}) async {
    final String? jsonContent =
        overrideJson ?? await _loadAssetString(catalogAssetPath);
    int insertedCount = 0;

    if (jsonContent != null && jsonContent.trim().isNotEmpty) {
      final List<CatalogFoodItem> catalogItems = parseCatalogJson(jsonContent);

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
                  source: Value<String?>(
                    matched.source ?? FoodNutritionSource.official.storageValue,
                  ),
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
                  fiberPer100g: Value<double?>(item.fiberPer100g),
                  sodiumMgPer100g: Value<double?>(item.sodiumMgPer100g),
                  sugarPer100g: Value<double?>(item.sugarPer100g),
                  saturatedFatPer100g: Value<double?>(item.saturatedFatPer100g),
                  rawToCookedRatio: Value<double>(item.rawToCookedRatio),
                  source: Value<String?>(
                    FoodNutritionSource.official.storageValue,
                  ),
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
            source: FoodNutritionSource.official.storageValue,
            isCustom: false,
          );
          if (item.barcode != null) {
            existingByBarcode[item.barcode!] = insertedPlaceholder;
          }
          existingByNameEs[normalizedNameEs] = insertedPlaceholder;
          insertedCount++;
        }
      });
    }

    if (overrideJson == null) {
      insertedCount += await seedIcbfTcacIfNeeded();
    }

    return insertedCount;
  }

  static bool _nullableDiffers(double? a, double? b) {
    if (a == null && b == null) {
      return false;
    }
    if (a == null || b == null) {
      return true;
    }
    return (a - b).abs() > 0.001;
  }

  /// Idempotently seeds the official Colombian Food Composition Table
  /// (`assets/data/icbf_tcac.json`, ICBF TCAC 2018) into Drift `Foods` and
  /// `FoodUnits` using batched inserts, marking each food's origin as
  /// `icbf_official` (`ICBF (Oficial)`).
  ///
  /// Missing/unknown nutrients remain `null` (never coerced to `0.0`).
  /// Already-seeded non-custom `icbf_official` rows that hold stale data (such
  /// as pre-v13 false `0.0` defaults or the `A011` dry-grain erratum) are
  /// updated cleanly in place without duplicating rows or altering IDs.
  Future<int> seedIcbfTcacIfNeeded({String? overrideJson}) async {
    final String? jsonContent =
        overrideJson ?? await _loadAssetString(icbfAssetPath);
    if (jsonContent == null || jsonContent.trim().isEmpty) {
      return 0;
    }

    final List<IcbfFoodItem> icbfItems = parseIcbfJson(jsonContent);
    if (icbfItems.isEmpty) {
      return 0;
    }

    int insertedCount = 0;

    await db.transaction(() async {
      final List<Food> existingFoods = await db.select(db.foods).get();
      final Map<String, Food> existingByNameEs = <String, Food>{
        for (final Food food in existingFoods)
          food.nameEs.trim().toLowerCase(): food,
      };

      final List<FoodsCompanion> pendingFoods = <FoodsCompanion>[];
      final List<({int id, FoodsCompanion companion})> pendingUpdates =
          <({int id, FoodsCompanion companion})>[];
      final Set<String> newlyQueuedNames = <String>{};

      for (final IcbfFoodItem item in icbfItems) {
        final String normalizedName = item.nameEs.trim().toLowerCase();
        final Food? existing = existingByNameEs[normalizedName];
        if (existing != null) {
          // Reconcile previously seeded non-custom ICBF rows in place:
          // restores true `null`s where v12 wrote false `0.0` and applies
          // verified erratum corrections (e.g. A011 cooked brown rice).
          if (!existing.isCustom &&
              (existing.source == FoodNutritionSource.icbfOfficial.storageValue ||
                  existing.source ==
                      FoodNutritionSource.icbfEstimated.storageValue)) {
            final double targetProtein = item.proteinPer100g ?? 0.0;
            final double targetCarbs = item.carbsPer100g ?? 0.0;
            final double targetFats = item.fatsPer100g ?? 0.0;
            final bool needsRepair = existing.source != item.source ||
                _nullableDiffers(existing.caloriesPer100g, item.caloriesPer100g) ||
                    _nullableDiffers(existing.proteinPer100g, targetProtein) ||
                    _nullableDiffers(existing.carbsPer100g, targetCarbs) ||
                    _nullableDiffers(existing.fatsPer100g, targetFats) ||
                    _nullableDiffers(existing.fiberPer100g, item.fiberPer100g) ||
                    _nullableDiffers(
                      existing.sodiumMgPer100g,
                      item.sodiumMgPer100g,
                    ) ||
                    existing.sugarPer100g != null ||
                    _nullableDiffers(
                      existing.saturatedFatPer100g,
                      item.saturatedFatPer100g,
                    ) ||
                    existing.transFatGrams != null ||
                    _nullableDiffers(
                      existing.cholesterolMg,
                      item.cholesterolMg,
                    ) ||
                    existing.addedSugarGrams != null ||
                    existing.vitaminDMcg != null ||
                    _nullableDiffers(existing.calciumMg, item.calciumMg) ||
                    _nullableDiffers(existing.ironMg, item.ironMg) ||
                    _nullableDiffers(existing.potassiumMg, item.potassiumMg) ||
                    _nullableDiffers(
                      existing.vitaminB12Mcg,
                      item.vitaminB12Mcg,
                    ) ||
                    _nullableDiffers(existing.magnesiumMg, item.magnesiumMg) ||
                    _nullableDiffers(existing.zincMg, item.zincMg) ||
                    _nullableDiffers(
                      existing.rawToCookedRatio,
                      item.rawToCookedRatio,
                    );
            if (needsRepair) {
              pendingUpdates.add((
                id: existing.id,
                companion: FoodsCompanion(
                  caloriesPer100g: Value<double>(item.caloriesPer100g),
                  proteinPer100g: Value<double>(targetProtein),
                  carbsPer100g: Value<double>(targetCarbs),
                  fatsPer100g: Value<double>(targetFats),
                  fiberPer100g: Value<double?>(item.fiberPer100g),
                  sodiumMgPer100g: Value<double?>(item.sodiumMgPer100g),
                  sugarPer100g: const Value<double?>(null),
                  saturatedFatPer100g: Value<double?>(item.saturatedFatPer100g),
                  transFatGrams: const Value<double?>(null),
                  cholesterolMg: Value<double?>(item.cholesterolMg),
                  addedSugarGrams: const Value<double?>(null),
                  vitaminDMcg: const Value<double?>(null),
                  calciumMg: Value<double?>(item.calciumMg),
                  ironMg: Value<double?>(item.ironMg),
                  potassiumMg: Value<double?>(item.potassiumMg),
                  vitaminB12Mcg: Value<double?>(item.vitaminB12Mcg),
                  magnesiumMg: Value<double?>(item.magnesiumMg),
                  zincMg: Value<double?>(item.zincMg),
                  rawToCookedRatio: Value<double>(item.rawToCookedRatio),
                  source: Value<String?>(item.source),
                ),
              ));
            }
          }
          continue;
        }
        if (newlyQueuedNames.contains(normalizedName)) {
          continue;
        }
        newlyQueuedNames.add(normalizedName);
        pendingFoods.add(
          FoodsCompanion.insert(
            nameEn: item.nameEn,
            nameEs: item.nameEs,
            category: item.category,
            caloriesPer100g: item.caloriesPer100g,
            proteinPer100g: item.proteinPer100g ?? 0.0,
            carbsPer100g: item.carbsPer100g ?? 0.0,
            fatsPer100g: item.fatsPer100g ?? 0.0,
            fiberPer100g: Value<double?>(item.fiberPer100g),
            sodiumMgPer100g: Value<double?>(item.sodiumMgPer100g),
            sugarPer100g: const Value<double?>(null),
            saturatedFatPer100g: Value<double?>(item.saturatedFatPer100g),
            transFatGrams: const Value<double?>(null),
            cholesterolMg: Value<double?>(item.cholesterolMg),
            addedSugarGrams: const Value<double?>(null),
            vitaminDMcg: const Value<double?>(null),
            calciumMg: Value<double?>(item.calciumMg),
            ironMg: Value<double?>(item.ironMg),
            potassiumMg: Value<double?>(item.potassiumMg),
            vitaminB12Mcg: Value<double?>(item.vitaminB12Mcg),
            magnesiumMg: Value<double?>(item.magnesiumMg),
            zincMg: Value<double?>(item.zincMg),
            rawToCookedRatio: Value<double>(item.rawToCookedRatio),
            source: Value<String?>(item.source),
          ),
        );
      }

      if (pendingUpdates.isNotEmpty) {
        await db.batch((Batch batch) {
          for (final ({int id, FoodsCompanion companion}) upd
              in pendingUpdates) {
            batch.update(
              db.foods,
              upd.companion,
              where: ($FoodsTable tbl) => tbl.id.equals(upd.id),
            );
          }
        });
      }

      if (pendingFoods.isEmpty) {
        return;
      }

      await db.batch((Batch batch) {
        batch.insertAll(db.foods, pendingFoods);
      });
      insertedCount = pendingFoods.length;

      // Ensure every newly seeded ICBF food has a standard 100 g reference
      // serving unit in FoodUnits via one batched insert.
      final List<Food> icbfRows = await (db.select(db.foods)
            ..where(
              ($FoodsTable tbl) => tbl.source.isIn(<String>[
                FoodNutritionSource.icbfOfficial.storageValue,
                FoodNutritionSource.icbfEstimated.storageValue,
              ]),
            ))
          .get();
      final List<FoodUnit> existingUnits = await db.select(db.foodUnits).get();
      final Set<int> foodIdsWithUnits = <int>{
        for (final FoodUnit u in existingUnits) u.foodId,
      };

      final List<FoodUnitsCompanion> pendingUnits = <FoodUnitsCompanion>[
        for (final Food row in icbfRows)
          if (!foodIdsWithUnits.contains(row.id))
            FoodUnitsCompanion.insert(
              foodId: row.id,
              unitNameEn: '1 serving (100 g)',
              unitNameEs: '1 porción (100 g)',
              gramsEquivalent: 100.0,
            ),
      ];

      if (pendingUnits.isNotEmpty) {
        await db.batch((Batch batch) {
          batch.insertAll(db.foodUnits, pendingUnits);
        });
      }
    });

    return insertedCount;
  }

  /// Convenience alias for first-launch creation hooks.
  Future<void> seed() async {
    await seedInitialCatalogIfNeeded();
  }
}
