import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/food_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';

/// Typed failure categories for online food catalog lookups so UI messages
/// never falsely report "no internet" on HTTP 404/429/500 or JSON parse errors.
enum OnlineSearchErrorType {
  noConnection,
  timeout,
  rateLimited,
  notFound,
  serverError,
  parseError,
}

/// Structured exception thrown by [BarcodeLookupService.searchOnlineByName].
class OnlineSearchException implements Exception {
  const OnlineSearchException(
    this.type, {
    this.statusCode,
    this.endpoint,
    this.detail,
    this.isUsdaDemoKeyRateLimit = false,
  });

  final OnlineSearchErrorType type;
  final int? statusCode;
  final String? endpoint;
  final String? detail;
  final bool isUsdaDemoKeyRateLimit;

  @override
  String toString() =>
      'OnlineSearchException($type, statusCode: $statusCode, '
      'endpoint: $endpoint, detail: $detail, '
      'isUsdaDemoKeyRateLimit: $isUsdaDemoKeyRateLimit)';
}

/// Origin of a resolved barcode lookup.
enum BarcodeLookupSource {
  localCache,
  openFoodFactsColombia,
  openFoodFactsWorld,
  usdaFoodDataCentral,
}

/// Outcome of looking up an EAN/UPC barcode in the cascading offline/online pipeline.
class BarcodeLookupResult {
  const BarcodeLookupResult._({
    required this.barcode,
    this.food,
    this.source,
    this.usdaDemoKeyRateLimited = false,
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

  factory BarcodeLookupResult.notFound(
    String barcode, {
    bool usdaDemoKeyRateLimited = false,
  }) {
    return BarcodeLookupResult._(
      barcode: barcode,
      usdaDemoKeyRateLimited: usdaDemoKeyRateLimited,
    );
  }

  final String barcode;
  final Food? food;
  final BarcodeLookupSource? source;
  final bool usdaDemoKeyRateLimited;

  bool get found => food != null;
}

/// Candidate food returned from Open Food Facts Colombia online name search
/// before the user chooses to save it into local Drift storage.
class OnlineFoodCandidate {
  const OnlineFoodCandidate({
    required this.nameEn,
    required this.nameEs,
    this.brand,
    this.barcode,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    this.fiberPer100g = 0.0,
    this.sodiumMgPer100g = 0.0,
    this.sugarPer100g = 0.0,
    this.saturatedFatPer100g = 0.0,
    this.servingGrams,
    this.servingLabel,
    this.source = FoodNutritionSource.openFoodFacts,
  });

  final String nameEn;
  final String nameEs;
  final String? brand;
  final String? barcode;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;
  final double sodiumMgPer100g;
  final double sugarPer100g;
  final double saturatedFatPer100g;
  final double? servingGrams;
  final String? servingLabel;
  final FoodNutritionSource source;

  String localizedName(String languageCode) =>
      languageCode == 'es' ? nameEs : nameEn;
}

/// Cascading barcode lookup & online food search service:
/// 1. Local Drift SQLite cache (`0 ms`, offline).
/// 2. Open Food Facts Colombia (`co.openfoodfacts.org`), then World (`world.openfoodfacts.org`).
/// 3. USDA FoodData Central Branded Foods (`api.nal.usda.gov`) for imported products/supplements.
///
/// Any externally resolved product is cached immediately into Drift (`Foods` + `FoodUnits`).
class BarcodeLookupService {
  BarcodeLookupService({
    required this.foodDao,
    http.Client? httpClient,
    this.usdaApiKey = defaultUsdaApiKey,
    this.timeout = const Duration(seconds: 5),
  })  : _httpClient = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  static const String defaultUsdaApiKey = 'DEMO_KEY';
  static const String userAgent =
      'MacroLab/1.10 (Android; Flutter; https://github.com/zono-capensis/MacroLab)';
  static const Map<String, String> _requestHeaders = <String, String>{
    'User-Agent': userAgent,
    'Accept': 'application/json',
  };

  final FoodDao foodDao;
  final http.Client _httpClient;
  final bool _ownsClient;
  final String usdaApiKey;
  final Duration timeout;

  String get _effectiveUsdaApiKey =>
      usdaApiKey.trim().isNotEmpty ? usdaApiKey.trim() : defaultUsdaApiKey;

  /// Whether USDA FoodData Central requests are currently using the shared
  /// default `DEMO_KEY` (which has strict hourly/daily rate limits).
  bool get isUsingDefaultUsdaDemoKey =>
      _effectiveUsdaApiKey.toUpperCase() == defaultUsdaApiKey;

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }

  /// Looks up [rawBarcode] in cascade order:
  /// Drift local -> Open Food Facts CO -> Open Food Facts World -> USDA FDC.
  Future<BarcodeLookupResult> lookupBarcode(String rawBarcode) async {
    final String barcode = rawBarcode.trim();
    if (barcode.isEmpty) {
      return BarcodeLookupResult.notFound('');
    }

    // 1. Offline local SQLite cache first (0 ms).
    final Food? cached = await foodDao.findFoodByBarcode(barcode);
    if (cached != null) {
      return BarcodeLookupResult.found(
        cached,
        source: BarcodeLookupSource.localCache,
      );
    }

    // 2a. Open Food Facts Colombia.
    final OnlineFoodCandidate? offCo = await _fetchOpenFoodFactsProduct(
      host: 'co.openfoodfacts.org',
      barcode: barcode,
    );
    if (offCo != null) {
      final Food saved = await saveOnlineCandidateToLocal(offCo);
      return BarcodeLookupResult.found(
        saved,
        source: BarcodeLookupSource.openFoodFactsColombia,
      );
    }

    // 2b. Open Food Facts World fallback.
    final OnlineFoodCandidate? offWorld = await _fetchOpenFoodFactsProduct(
      host: 'world.openfoodfacts.org',
      barcode: barcode,
    );
    if (offWorld != null) {
      final Food saved = await saveOnlineCandidateToLocal(offWorld);
      return BarcodeLookupResult.found(
        saved,
        source: BarcodeLookupSource.openFoodFactsWorld,
      );
    }

    // 3. USDA FoodData Central Branded Foods fallback.
    final ({OnlineFoodCandidate? candidate, bool demoKeyRateLimited}) usda =
        await _fetchUsdaBrandedProduct(barcode);
    if (usda.candidate != null) {
      final Food saved = await saveOnlineCandidateToLocal(usda.candidate!);
      return BarcodeLookupResult.found(
        saved,
        source: BarcodeLookupSource.usdaFoodDataCentral,
      );
    }

    return BarcodeLookupResult.notFound(
      barcode,
      usdaDemoKeyRateLimited: usda.demoKeyRateLimited,
    );
  }

  /// Searches Open Food Facts Colombia, falling back to Open Food Facts World
  /// and USDA FoodData Central when upstream servers error or return empty.
  ///
  /// Throws a typed [OnlineSearchException] distinguishing real network
  /// connectivity errors (`SocketException`) from timeouts, HTTP `429`/`404`/
  /// `5xx` responses, and JSON parsing failures.
  Future<List<OnlineFoodCandidate>> searchOnlineByName(String rawQuery) async {
    final String query = rawQuery.trim();
    if (query.isEmpty) {
      return const <OnlineFoodCandidate>[];
    }

    OnlineSearchException? lastError;

    // 1. Open Food Facts Colombia, then Open Food Facts World.
    for (final String host in const <String>[
      'co.openfoodfacts.org',
      'world.openfoodfacts.org',
    ]) {
      try {
        final List<OnlineFoodCandidate> offResults =
            await _searchOpenFoodFactsByName(host: host, query: query);
        if (offResults.isNotEmpty) {
          return offResults;
        }
        // Successful HTTP 200 with zero matches: clear prior error if any.
        lastError = null;
      } on OnlineSearchException catch (e) {
        lastError = e;
        if (e.type == OnlineSearchErrorType.noConnection) {
          rethrow;
        }
      }
    }

    // 2. Fallback to USDA FoodData Central Branded Foods name search.
    try {
      final List<OnlineFoodCandidate> usdaResults =
          await _searchUsdaByName(query);
      if (usdaResults.isNotEmpty) {
        return usdaResults;
      }
      if (lastError == null) {
        return const <OnlineFoodCandidate>[];
      }
    } on OnlineSearchException catch (e) {
      if (e.isUsdaDemoKeyRateLimit) {
        lastError = e;
      } else {
        lastError ??= e;
      }
      if (e.type == OnlineSearchErrorType.noConnection) {
        rethrow;
      }
    }

    throw lastError;
  }

  Future<List<OnlineFoodCandidate>> _searchOpenFoodFactsByName({
    required String host,
    required String query,
  }) async {
    final Uri uri = Uri.https(
      host,
      '/cgi/search.pl',
      <String, String>{
        'search_terms': query,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '20',
      },
    );

    final http.Response response = await _getWithClassifiedErrors(
      uri,
      searchTimeout: const Duration(seconds: 12),
    );

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (e, st) {
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'Invalid JSON from $host (HTTP ${response.statusCode})',
      );
      throw OnlineSearchException(
        OnlineSearchErrorType.parseError,
        statusCode: response.statusCode,
        endpoint: host,
        detail: e.message,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw OnlineSearchException(
        OnlineSearchErrorType.parseError,
        statusCode: response.statusCode,
        endpoint: host,
        detail: 'Expected JSON object from $host',
      );
    }

    final Object? rawProducts = decoded['products'];
    if (rawProducts is! List<dynamic>) {
      return const <OnlineFoodCandidate>[];
    }

    final List<OnlineFoodCandidate> results = <OnlineFoodCandidate>[];
    for (final Object? entry in rawProducts) {
      if (entry is! Map<String, dynamic>) {
        continue;
      }
      final String? code = entry['code'] is String &&
              (entry['code'] as String).trim().isNotEmpty
          ? (entry['code'] as String).trim()
          : null;
      final OnlineFoodCandidate? parsed = parseOpenFoodFactsProduct(
        entry,
        barcode: code,
      );
      if (parsed != null) {
        results.add(parsed);
      }
    }
    return results;
  }

  Future<List<OnlineFoodCandidate>> _searchUsdaByName(String query) async {
    final Uri uri = Uri.https(
      'api.nal.usda.gov',
      '/fdc/v1/foods/search',
      <String, String>{
        'query': query,
        'dataType': 'Branded,Foundation,SR Legacy',
        'pageSize': '10',
        'api_key': _effectiveUsdaApiKey,
      },
    );

    final http.Response response = await _getWithClassifiedErrors(
      uri,
      searchTimeout: const Duration(seconds: 10),
    );

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (e, st) {
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'Invalid JSON from USDA search (HTTP ${response.statusCode})',
      );
      throw OnlineSearchException(
        OnlineSearchErrorType.parseError,
        statusCode: response.statusCode,
        endpoint: 'api.nal.usda.gov',
        detail: e.message,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw OnlineSearchException(
        OnlineSearchErrorType.parseError,
        statusCode: response.statusCode,
        endpoint: 'api.nal.usda.gov',
        detail: 'Expected JSON object from USDA search',
      );
    }

    final Object? foods = decoded['foods'];
    if (foods is! List<dynamic>) {
      return const <OnlineFoodCandidate>[];
    }

    final List<OnlineFoodCandidate> results = <OnlineFoodCandidate>[];
    for (final Object? item in foods) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final OnlineFoodCandidate? parsed = parseUsdaFood(item);
      if (parsed != null) {
        results.add(parsed);
      }
    }
    return results;
  }

  Future<http.Response> _getWithClassifiedErrors(
    Uri uri, {
    required Duration searchTimeout,
  }) async {
    final http.Response response;
    try {
      response = await _httpClient
          .get(uri, headers: _requestHeaders)
          .timeout(searchTimeout);
    } on TimeoutException catch (e, st) {
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'Online search timed out for ${uri.host}',
      );
      throw OnlineSearchException(
        OnlineSearchErrorType.timeout,
        endpoint: uri.host,
        detail: e.message,
      );
    } on SocketException catch (e, st) {
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'No network connection while reaching ${uri.host}',
      );
      throw OnlineSearchException(
        OnlineSearchErrorType.noConnection,
        endpoint: uri.host,
        detail: e.message,
      );
    } on HandshakeException catch (e, st) {
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'TLS handshake failed for ${uri.host}',
      );
      throw OnlineSearchException(
        OnlineSearchErrorType.noConnection,
        endpoint: uri.host,
        detail: e.message,
      );
    } on http.ClientException catch (e, st) {
      final String lower = e.message.toLowerCase();
      final bool looksOffline = lower.contains('socketexception') ||
          lower.contains('failed host lookup') ||
          lower.contains('network is unreachable') ||
          lower.contains('connection refused');
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'HTTP client exception reaching ${uri.host}',
      );
      throw OnlineSearchException(
        looksOffline
            ? OnlineSearchErrorType.noConnection
            : OnlineSearchErrorType.serverError,
        endpoint: uri.host,
        detail: e.message,
      );
    }

    if (response.statusCode == 200) {
      return response;
    }

    final OnlineSearchErrorType errorType = switch (response.statusCode) {
      429 => OnlineSearchErrorType.rateLimited,
      404 => OnlineSearchErrorType.notFound,
      _ => OnlineSearchErrorType.serverError,
    };
    final bool isUsdaDemoKeyRateLimit = response.statusCode == 429 &&
        uri.host == 'api.nal.usda.gov' &&
        isUsingDefaultUsdaDemoKey;
    AppLogger.error(
      'BarcodeLookupService',
      'HTTP ${response.statusCode} from ${uri.host}',
      StackTrace.current,
      isUsdaDemoKeyRateLimit
          ? 'USDA DEMO_KEY rate limit reached (HTTP 429)'
          : 'Online search non-200 response (${response.body.length} bytes)',
    );
    throw OnlineSearchException(
      errorType,
      statusCode: response.statusCode,
      endpoint: uri.host,
      detail: 'HTTP ${response.statusCode}',
      isUsdaDemoKeyRateLimit: isUsdaDemoKeyRateLimit,
    );
  }

  /// Persists an [OnlineFoodCandidate] to Drift `Foods` (and optional serving
  /// unit in `FoodUnits`), reusing any existing record with the same barcode.
  Future<Food> saveOnlineCandidateToLocal(OnlineFoodCandidate candidate) async {
    if (candidate.barcode != null && candidate.barcode!.trim().isNotEmpty) {
      final Food? existing = await foodDao.findFoodByBarcode(candidate.barcode!);
      if (existing != null) {
        return existing;
      }
    }

    final List<FoodUnitsCompanion> units = <FoodUnitsCompanion>[];
    if (candidate.servingGrams != null && candidate.servingGrams! > 0) {
      final String label =
          candidate.servingLabel != null && candidate.servingLabel!.isNotEmpty
              ? candidate.servingLabel!
              : '';
      units.add(
        FoodUnitsCompanion.insert(
          foodId: 0,
          unitNameEn: label.isNotEmpty ? label : '1 serving',
          unitNameEs: label.isNotEmpty ? label : '1 porción',
          gramsEquivalent: candidate.servingGrams!,
        ),
      );
    }

    return foodDao.insertBarcodeFood(
      food: FoodsCompanion.insert(
        nameEn: candidate.nameEn,
        nameEs: candidate.nameEs,
        brand: candidate.brand != null && candidate.brand!.isNotEmpty
            ? Value<String>(candidate.brand!)
            : const Value<String>.absent(),
        barcode: candidate.barcode != null && candidate.barcode!.isNotEmpty
            ? Value<String>(candidate.barcode!)
            : const Value<String>.absent(),
        category: 'other',
        caloriesPer100g: candidate.caloriesPer100g,
        proteinPer100g: candidate.proteinPer100g,
        carbsPer100g: candidate.carbsPer100g,
        fatsPer100g: candidate.fatsPer100g,
        fiberPer100g: Value<double?>(candidate.fiberPer100g),
        sodiumMgPer100g: Value<double?>(candidate.sodiumMgPer100g),
        sugarPer100g: Value<double?>(candidate.sugarPer100g),
        saturatedFatPer100g: Value<double?>(candidate.saturatedFatPer100g),
        source: Value<String?>(candidate.source.storageValue),
      ),
      units: units,
    );
  }

  Future<OnlineFoodCandidate?> _fetchOpenFoodFactsProduct({
    required String host,
    required String barcode,
  }) async {
    try {
      final Uri uri = Uri.https(host, '/api/v2/product/$barcode.json');
      final http.Response response = await _httpClient
          .get(uri, headers: _requestHeaders)
          .timeout(timeout);

      if (response.statusCode != 200) {
        return null;
      }

      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['status'] != 1) {
        return null;
      }

      final Object? rawProduct = decoded['product'];
      if (rawProduct is! Map<String, dynamic>) {
        return null;
      }

      return parseOpenFoodFactsProduct(rawProduct, barcode: barcode);
    } catch (e, st) {
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'Open Food Facts lookup failed for barcode=$barcode',
      );
      return null;
    }
  }

  Future<({OnlineFoodCandidate? candidate, bool demoKeyRateLimited})>
      _fetchUsdaBrandedProduct(String barcode) async {
    try {
      final Uri uri = Uri.https(
        'api.nal.usda.gov',
        '/fdc/v1/foods/search',
        <String, String>{
          'query': barcode,
          'dataType': 'Branded',
          'pageSize': '1',
          'api_key': _effectiveUsdaApiKey,
        },
      );

      final http.Response response = await _httpClient
          .get(uri, headers: _requestHeaders)
          .timeout(timeout);

      if (response.statusCode == 429 && isUsingDefaultUsdaDemoKey) {
        AppLogger.warning(
          'BarcodeLookupService',
          'USDA DEMO_KEY rate limit reached (HTTP 429) during barcode lookup=$barcode',
        );
        return (candidate: null, demoKeyRateLimited: true);
      }

      if (response.statusCode != 200) {
        return (candidate: null, demoKeyRateLimited: false);
      }

      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return (candidate: null, demoKeyRateLimited: false);
      }

      final Object? rawFoods = decoded['foods'];
      if (rawFoods is! List<dynamic> || rawFoods.isEmpty) {
        return (candidate: null, demoKeyRateLimited: false);
      }

      final Object? first = rawFoods.first;
      if (first is! Map<String, dynamic>) {
        return (candidate: null, demoKeyRateLimited: false);
      }

      return (
        candidate: parseUsdaFood(first, barcode: barcode),
        demoKeyRateLimited: false,
      );
    } catch (e, st) {
      AppLogger.error(
        'BarcodeLookupService',
        e,
        st,
        'USDA FoodData Central lookup failed for barcode=$barcode',
      );
      return (candidate: null, demoKeyRateLimited: false);
    }
  }

  /// Parses an Open Food Facts `product` JSON map into an [OnlineFoodCandidate],
  /// converting `energy_100g` / `energy-kj_100g` (kJ / 4.184) when kcal is absent.
  static OnlineFoodCandidate? parseOpenFoodFactsProduct(
    Map<String, dynamic> product, {
    String? barcode,
  }) {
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
      return null;
    }

    final String brand = _firstNonEmpty(<Object?>[product['brands']]);
    final Map<String, dynamic> nutriments =
        product['nutriments'] is Map<String, dynamic>
            ? product['nutriments'] as Map<String, dynamic>
            : const <String, dynamic>{};

    final double? kcalDirect = _readNum(nutriments, 'energy-kcal_100g');
    final double? kjFallback =
        _readNum(nutriments, 'energy-kj_100g') ??
            _readNum(nutriments, 'energy_100g');
    final double calories =
        kcalDirect ?? (kjFallback != null ? kjFallback / 4.184 : 0.0);

    final double protein = _readNum(nutriments, 'proteins_100g') ?? 0.0;
    final double carbs = _readNum(nutriments, 'carbohydrates_100g') ?? 0.0;
    final double fats = _readNum(nutriments, 'fat_100g') ?? 0.0;
    final double fiber = _readNum(nutriments, 'fiber_100g') ?? 0.0;
    final double sugar = _readNum(nutriments, 'sugars_100g') ?? 0.0;
    final double saturatedFat =
        _readNum(nutriments, 'saturated-fat_100g') ?? 0.0;

    final double? sodiumGrams = _readNum(nutriments, 'sodium_100g');
    final double? saltGrams = _readNum(nutriments, 'salt_100g');
    final double sodiumMg = sodiumGrams != null
        ? sodiumGrams * 1000.0
        : (saltGrams != null ? (saltGrams / 2.5) * 1000.0 : 0.0);

    final double? servingQuantity = _readNum(product, 'serving_quantity');
    final String servingLabel = _firstNonEmpty(<Object?>[
      product['serving_size'],
    ]);

    return OnlineFoodCandidate(
      nameEn: resolvedEn,
      nameEs: resolvedEs,
      brand: brand.isNotEmpty ? brand : null,
      barcode: barcode,
      caloriesPer100g: calories,
      proteinPer100g: protein,
      carbsPer100g: carbs,
      fatsPer100g: fats,
      fiberPer100g: fiber,
      sodiumMgPer100g: sodiumMg,
      sugarPer100g: sugar,
      saturatedFatPer100g: saturatedFat,
      servingGrams:
          servingQuantity != null && servingQuantity > 0 ? servingQuantity : null,
      servingLabel: servingLabel.isNotEmpty ? servingLabel : null,
    );
  }

  /// Parses a USDA FoodData Central Branded Food search entry into an
  /// [OnlineFoodCandidate] normalized per 100 g.
  static OnlineFoodCandidate? parseUsdaFood(
    Map<String, dynamic> usdaFood, {
    String? barcode,
  }) {
    final String description = _firstNonEmpty(<Object?>[
      usdaFood['description'],
    ]);
    if (description.isEmpty) {
      return null;
    }

    final String brand = _firstNonEmpty(<Object?>[
      usdaFood['brandName'],
      usdaFood['brandOwner'],
    ]);

    final Object? rawNutrients = usdaFood['foodNutrients'];
    final List<dynamic> nutrients =
        rawNutrients is List<dynamic> ? rawNutrients : const <dynamic>[];

    double? caloriesKcal;
    double? energyKj;
    double protein = 0.0;
    double carbs = 0.0;
    double fats = 0.0;
    double fiber = 0.0;
    double sugar = 0.0;
    double saturatedFat = 0.0;
    double sodiumMg = 0.0;

    for (final Object? entry in nutrients) {
      if (entry is! Map<String, dynamic>) {
        continue;
      }
      final String number = '${entry['nutrientNumber'] ?? ''}'.trim();
      final int? id = entry['nutrientId'] is int ? entry['nutrientId'] as int : null;
      final String unit = '${entry['unitName'] ?? ''}'.trim().toUpperCase();
      final double? value = _readNum(entry, 'value');
      if (value == null) {
        continue;
      }

      if (number == '208' || id == 1008) {
        caloriesKcal = unit == 'KJ' ? value / 4.184 : value;
      } else if (number == '268' || id == 1062) {
        energyKj = value;
      } else if (number == '203' || id == 1003) {
        protein = value;
      } else if (number == '205' || id == 1005) {
        carbs = value;
      } else if (number == '204' || id == 1004) {
        fats = value;
      } else if (number == '291' || id == 1079) {
        fiber = value;
      } else if (number == '269' || id == 2000) {
        sugar = value;
      } else if (number == '606' || id == 1258) {
        saturatedFat = value;
      } else if (number == '307' || id == 1093) {
        sodiumMg = unit == 'G' ? value * 1000.0 : value;
      }
    }

    final double resolvedCalories =
        caloriesKcal ?? (energyKj != null ? energyKj / 4.184 : 0.0);

    final double? servingSize = _readNum(usdaFood, 'servingSize');
    final String servingUnit =
        '${usdaFood['servingSizeUnit'] ?? ''}'.trim().toLowerCase();
    final bool isGramOrMl = servingUnit == 'g' ||
        servingUnit == 'ml' ||
        servingUnit == 'grm' ||
        servingUnit == 'mlt';
    final String householdServing = _firstNonEmpty(<Object?>[
      usdaFood['householdServingFullText'],
    ]);

    final String resolvedBarcode = _firstNonEmpty(<Object?>[
      barcode,
      usdaFood['gtinUpc'],
    ]);

    return OnlineFoodCandidate(
      nameEn: description,
      nameEs: description,
      brand: brand.isNotEmpty ? brand : null,
      barcode: resolvedBarcode.isNotEmpty ? resolvedBarcode : null,
      caloriesPer100g: resolvedCalories,
      proteinPer100g: protein,
      carbsPer100g: carbs,
      fatsPer100g: fats,
      fiberPer100g: fiber,
      sodiumMgPer100g: sodiumMg,
      sugarPer100g: sugar,
      saturatedFatPer100g: saturatedFat,
      servingGrams:
          servingSize != null && servingSize > 0 && isGramOrMl ? servingSize : null,
      servingLabel: householdServing.isNotEmpty ? householdServing : null,
      source: FoodNutritionSource.usda,
    );
  }

  static String _firstNonEmpty(List<Object?> candidates) {
    for (final Object? candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return '';
  }

  static double? _readNum(Map<String, dynamic> map, String key) {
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
  final String? configuredUsdaKey = ref.watch(
    appPreferencesProvider.select((AppPreferences p) => p.usdaApiKey),
  );
  final BarcodeLookupService service = BarcodeLookupService(
    foodDao: ref.watch(foodDaoProvider),
    usdaApiKey: configuredUsdaKey ?? BarcodeLookupService.defaultUsdaApiKey,
  );
  ref.onDispose(service.dispose);
  return service;
});
