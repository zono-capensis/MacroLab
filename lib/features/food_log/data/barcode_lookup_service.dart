import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/food_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';

/// Origin of a resolved barcode lookup.
enum BarcodeLookupSource { localCache, openFoodFacts }

/// Outcome of looking up an EAN/UPC barcode locally or via Open Food Facts.
class BarcodeLookupResult {
  const BarcodeLookupResult._({
    required this.barcode,
    this.food,
    this.source,
  });

  factory BarcodeLookupResult.found(
    Food food, {
    required BarcodeLookupSource source,
  }) {
    return BarcodeLookupResult._(
      barcode: food.barcode ?? '',
      food: food,
      source: source,
    );
  }

  factory BarcodeLookupResult.notFound(String barcode) {
    return BarcodeLookupResult._(barcode: barcode);
  }

  final String barcode;
  final Food? food;
  final BarcodeLookupSource? source;

  bool get found => food != null;
}

/// Hybrid barcode lookup service:
/// 1. Queries local Drift SQLite cache (`0 ms`, offline).
/// 2. Falls back to Open Food Facts API v2 (5 s timeout) and caches results.
/// 3. Gracefully returns `notFound` when offline or absent from OFF.
class BarcodeLookupService {
  BarcodeLookupService({
    required this.foodDao,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 5),
  })  : _httpClient = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  final FoodDao foodDao;
  final http.Client _httpClient;
  final bool _ownsClient;
  final Duration timeout;

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }

  Future<BarcodeLookupResult> lookupBarcode(String rawBarcode) async {
    final String barcode = rawBarcode.trim();
    if (barcode.isEmpty) {
      return BarcodeLookupResult.notFound('');
    }

    // 1. Offline local cache first (0 ms).
    final Food? cached = await foodDao.findFoodByBarcode(barcode);
    if (cached != null) {
      return BarcodeLookupResult.found(
        cached,
        source: BarcodeLookupSource.localCache,
      );
    }

    // 2. Optional remote fallback to Open Food Facts v2 with 5s timeout.
    try {
      final Uri uri = Uri.https(
        'world.openfoodfacts.org',
        '/api/v2/product/$barcode.json',
      );
      final http.Response response = await _httpClient.get(
        uri,
        headers: const <String, String>{
          'User-Agent': 'MacroLab/1.0 (offline-first nutrition tracker)',
          'Accept': 'application/json',
        },
      ).timeout(timeout);

      if (response.statusCode != 200) {
        return BarcodeLookupResult.notFound(barcode);
      }

      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['status'] != 1) {
        return BarcodeLookupResult.notFound(barcode);
      }

      final Object? rawProduct = decoded['product'];
      if (rawProduct is! Map<String, dynamic>) {
        return BarcodeLookupResult.notFound(barcode);
      }

      final Food savedFood = await _persistOpenFoodFactsProduct(
        barcode: barcode,
        product: rawProduct,
      );
      return BarcodeLookupResult.found(
        savedFood,
        source: BarcodeLookupSource.openFoodFacts,
      );
    } catch (_) {
      // Offline, DNS failure, timeout, or unexpected payload -> manual fallback.
      return BarcodeLookupResult.notFound(barcode);
    }
  }

  Future<Food> _persistOpenFoodFactsProduct({
    required String barcode,
    required Map<String, dynamic> product,
  }) async {
    final String nameEs = _firstNonEmpty(<Object?>[
      product['product_name_es'],
      product['product_name'],
      product['generic_name_es'],
      product['generic_name'],
    ]);
    final String nameEn = _firstNonEmpty(<Object?>[
      product['product_name_en'],
      product['product_name'],
      product['generic_name_en'],
      nameEs,
    ]);

    final String resolvedEs = nameEs.isNotEmpty ? nameEs : nameEn;
    final String resolvedEn = nameEn.isNotEmpty ? nameEn : resolvedEs;
    if (resolvedEn.isEmpty) {
      throw const FormatException('Open Food Facts product missing name.');
    }

    final String brand = _firstNonEmpty(<Object?>[product['brands']]);
    final Map<String, dynamic> nutriments =
        product['nutriments'] is Map<String, dynamic>
            ? product['nutriments'] as Map<String, dynamic>
            : const <String, dynamic>{};

    final double? kcalDirect = _readNum(nutriments, 'energy-kcal_100g');
    final double? energyKj = _readNum(nutriments, 'energy_100g');
    final double calories = kcalDirect ??
        (energyKj != null ? energyKj / 4.184 : 0.0);

    final double protein = _readNum(nutriments, 'proteins_100g') ?? 0.0;
    final double carbs = _readNum(nutriments, 'carbohydrates_100g') ?? 0.0;
    final double fats = _readNum(nutriments, 'fat_100g') ?? 0.0;
    final double fiber = _readNum(nutriments, 'fiber_100g') ?? 0.0;
    final double sugar = _readNum(nutriments, 'sugars_100g') ?? 0.0;
    final double saturatedFat =
        _readNum(nutriments, 'saturated-fat_100g') ?? 0.0;

    // Open Food Facts reports sodium_100g in grams -> convert to mg (* 1000).
    final double? sodiumGrams = _readNum(nutriments, 'sodium_100g');
    final double? saltGrams = _readNum(nutriments, 'salt_100g');
    final double sodiumMg = sodiumGrams != null
        ? sodiumGrams * 1000.0
        : (saltGrams != null ? (saltGrams / 2.5) * 1000.0 : 0.0);

    final List<FoodUnitsCompanion> units = <FoodUnitsCompanion>[];
    final double? servingQuantity = _readNum(product, 'serving_quantity');
    if (servingQuantity != null && servingQuantity > 0) {
      final String servingLabel = _firstNonEmpty(<Object?>[
        product['serving_size'],
      ]);
      units.add(
        FoodUnitsCompanion.insert(
          foodId: 0,
          unitNameEn: servingLabel.isNotEmpty ? servingLabel : '1 serving',
          unitNameEs: servingLabel.isNotEmpty ? servingLabel : '1 porción',
          gramsEquivalent: servingQuantity,
        ),
      );
    }

    return foodDao.insertBarcodeFood(
      food: FoodsCompanion.insert(
        nameEn: resolvedEn,
        nameEs: resolvedEs,
        brand: brand.isNotEmpty
            ? Value<String>(brand)
            : const Value<String>.absent(),
        barcode: Value<String>(barcode),
        category: 'other',
        caloriesPer100g: calories,
        proteinPer100g: protein,
        carbsPer100g: carbs,
        fatsPer100g: fats,
        fiberPer100g: Value<double>(fiber),
        sodiumMgPer100g: Value<double>(sodiumMg),
        sugarPer100g: Value<double>(sugar),
        saturatedFatPer100g: Value<double>(saturatedFat),
      ),
      units: units,
    );
  }

  String _firstNonEmpty(List<Object?> candidates) {
    for (final Object? candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return '';
  }

  double? _readNum(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim().replaceAll(',', '.'));
    }
    return null;
  }
}

final Provider<BarcodeLookupService> barcodeLookupServiceProvider =
    Provider<BarcodeLookupService>((Ref ref) {
  final BarcodeLookupService service = BarcodeLookupService(
    foodDao: ref.watch(foodDaoProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
