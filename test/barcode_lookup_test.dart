import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_seeder.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';

void main() {
  group('Colombia offline food catalog JSON', () {
    test('parses assets/data/colombia_foods.json cleanly with >= 120 items',
        () async {
      final File assetFile = File(DatabaseSeeder.catalogAssetPath);
      expect(await assetFile.exists(), isTrue);

      final String rawJson = await assetFile.readAsString();
      final List<CatalogFoodItem> items =
          DatabaseSeeder.parseCatalogJson(rawJson);

      expect(items.length, greaterThanOrEqualTo(120));

      final Set<String> seenBarcodes = <String>{};
      final Set<String> seenBrands = <String>{};

      for (final CatalogFoodItem item in items) {
        expect(item.nameEn, isNotEmpty);
        expect(item.nameEs, isNotEmpty);
        expect(item.caloriesPer100g, greaterThanOrEqualTo(0));
        expect(item.sodiumMgPer100g, greaterThanOrEqualTo(0));
        expect(item.units, isNotEmpty, reason: '${item.nameEs} needs units');

        if (item.brand != null) {
          seenBrands.add(item.brand!);
        }
        if (item.barcode != null) {
          expect(
            seenBarcodes.add(item.barcode!),
            isTrue,
            reason: 'Duplicate barcode ${item.barcode}',
          );
        }
      }

      expect(seenBarcodes.length, greaterThanOrEqualTo(30));
      expect(
        seenBrands,
        containsAll(<String>['Alpina', 'Colanta', 'Alquería', 'Bimbo', 'Noel']),
      );
    });

    test('seedInitialCatalogIfNeeded is idempotent and avoids duplicates',
        () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final List<Food> initialFoods = await db.foodDao.searchFoods('');
      expect(initialFoods.length, greaterThanOrEqualTo(120));

      // Calling seeder a second time must insert 0 duplicates.
      final int secondRunInserted =
          await DatabaseSeeder(db).seedInitialCatalogIfNeeded();
      expect(secondRunInserted, equals(0));

      final List<Food> afterSecondRun = await db.foodDao.searchFoods('');
      expect(afterSecondRun.length, equals(initialFoods.length));
    });
  });

  group('BarcodeLookupService cascade (Drift -> OFF CO/World -> USDA)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'falls back from OFF Colombia (status 0) to OFF World and converts kJ to kcal',
      () async {
        final List<String> requestedHosts = <String>[];
        final List<String?> userAgents = <String?>[];

        final MockClient mockClient = MockClient((http.Request request) async {
          requestedHosts.add(request.url.host);
          userAgents.add(request.headers['User-Agent']);

          if (request.url.host == 'co.openfoodfacts.org') {
            return http.Response('{"status": 0}', 200);
          }

          if (request.url.host == 'world.openfoodfacts.org') {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'status': 1,
                'product': <String, dynamic>{
                  'product_name': 'Dark Chocolate 85%',
                  'brands': 'Lindt',
                  'nutriments': <String, dynamic>{
                    // No energy-kcal_100g -> must convert 2443.456 kJ / 4.184 = 584 kcal
                    'energy_100g': 2443.456,
                    'proteins_100g': 12.5,
                    'carbohydrates_100g': 19.0,
                    'fat_100g': 46.0,
                    'fiber_100g': 15.0,
                    'sugars_100g': 11.0,
                    'saturated-fat_100g': 28.0,
                    'salt_100g': 0.05, // 0.05g salt / 2.5 * 1000 = 20mg sodium
                  },
                },
              }),
              200,
            );
          }

          return http.Response('Not found', 404);
        });

        final BarcodeLookupService service = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: mockClient,
        );

        final BarcodeLookupResult result =
            await service.lookupBarcode('3046920028004');

        expect(result.found, isTrue);
        expect(result.source, equals(BarcodeLookupSource.openFoodFactsWorld));
        expect(
          requestedHosts,
          equals(<String>['co.openfoodfacts.org', 'world.openfoodfacts.org']),
        );
        expect(
          userAgents,
          everyElement(equals(BarcodeLookupService.userAgent)),
        );
        expect(result.food!.caloriesPer100g, closeTo(584.0, 0.1));
        expect(result.food!.proteinPer100g, closeTo(12.5, 0.01));
        expect(result.food!.sodiumMgPer100g, closeTo(20.0, 0.01));
      },
    );

    test(
      'falls back to USDA FoodData Central Branded Foods when OFF misses and caches offline',
      () async {
        int networkCalls = 0;
        Uri? usdaRequestUri;

        final MockClient mockClient = MockClient((http.Request request) async {
          networkCalls++;
          if (request.url.host.endsWith('openfoodfacts.org')) {
            return http.Response('{"status": 0}', 200);
          }

          if (request.url.host == 'api.nal.usda.gov') {
            usdaRequestUri = request.url;
            return http.Response(
              jsonEncode(<String, dynamic>{
                'foods': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'description': 'GOLD STANDARD 100% WHEY PROTEIN',
                    'brandName': 'Optimum Nutrition',
                    'gtinUpc': '748927028669',
                    'servingSize': 31.0,
                    'servingSizeUnit': 'g',
                    'householdServingFullText': '1 rounded scoop',
                    'foodNutrients': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'nutrientNumber': '208',
                        'unitName': 'KCAL',
                        'value': 387.0,
                      },
                      <String, dynamic>{
                        'nutrientNumber': '203',
                        'unitName': 'G',
                        'value': 77.4,
                      },
                      <String, dynamic>{
                        'nutrientNumber': '205',
                        'unitName': 'G',
                        'value': 9.7,
                      },
                      <String, dynamic>{
                        'nutrientNumber': '204',
                        'unitName': 'G',
                        'value': 4.8,
                      },
                      <String, dynamic>{
                        'nutrientNumber': '291',
                        'unitName': 'G',
                        'value': 0.0,
                      },
                      <String, dynamic>{
                        'nutrientNumber': '269',
                        'unitName': 'G',
                        'value': 3.2,
                      },
                      <String, dynamic>{
                        'nutrientNumber': '606',
                        'unitName': 'G',
                        'value': 1.6,
                      },
                      <String, dynamic>{
                        'nutrientNumber': '307',
                        'unitName': 'MG',
                        'value': 419.0,
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }

          return http.Response('Not found', 404);
        });

        final BarcodeLookupService service = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: mockClient,
          usdaApiKey: 'TEST_KEY_123',
        );

        final BarcodeLookupResult first =
            await service.lookupBarcode('748927028669');
        expect(first.found, isTrue);
        expect(first.source, equals(BarcodeLookupSource.usdaFoodDataCentral));
        expect(usdaRequestUri?.queryParameters['api_key'], equals('TEST_KEY_123'));
        expect(usdaRequestUri?.queryParameters['dataType'], equals('Branded'));
        expect(first.food!.nameEn, equals('GOLD STANDARD 100% WHEY PROTEIN'));
        expect(first.food!.brand, equals('Optimum Nutrition'));
        expect(first.food!.caloriesPer100g, closeTo(387.0, 0.01));
        expect(first.food!.proteinPer100g, closeTo(77.4, 0.01));
        expect(first.food!.sodiumMgPer100g, closeTo(419.0, 0.01));
        expect(networkCalls, equals(3)); // OFF CO -> OFF World -> USDA

        final List<FoodUnit> savedUnits =
            await db.foodDao.getUnitsForFood(first.food!.id);
        expect(savedUnits, hasLength(1));
        expect(savedUnits.first.unitNameEn, equals('1 rounded scoop'));
        expect(savedUnits.first.gramsEquivalent, equals(31.0));

        // Second lookup hits local cache directly (no network calls).
        final BarcodeLookupResult second =
            await service.lookupBarcode('748927028669');
        expect(second.found, isTrue);
        expect(second.source, equals(BarcodeLookupSource.localCache));
        expect(networkCalls, equals(3));
      },
    );

    test(
      'searchOnlineByName parses Open Food Facts Colombia search results and imports cleanly',
      () async {
        final MockClient mockClient = MockClient((http.Request request) async {
          expect(request.url.host, equals('co.openfoodfacts.org'));
          expect(request.url.path, equals('/cgi/search.pl'));
          expect(request.url.queryParameters['search_terms'], equals('chocoramo'));

          return http.Response(
            jsonEncode(<String, dynamic>{
              'products': <Map<String, dynamic>>[
                <String, dynamic>{
                  'code': '7702914001018',
                  'product_name_es': 'Chocoramo',
                  'brands': 'Ramo',
                  'serving_size': '1 ponqué (65 g)',
                  'serving_quantity': 65,
                  'nutriments': <String, dynamic>{
                    'energy_100g': 1840.96, // 1840.96 / 4.184 = 440 kcal
                    'proteins_100g': 5.0,
                    'carbohydrates_100g': 61.0,
                    'fat_100g': 19.5,
                    'sugars_100g': 34.0,
                    'saturated-fat_100g': 10.5,
                    'sodium_100g': 0.28,
                  },
                },
              ],
            }),
            200,
          );
        });

        final BarcodeLookupService service = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: mockClient,
        );

        final List<OnlineFoodCandidate> results =
            await service.searchOnlineByName('chocoramo');
        expect(results, hasLength(1));
        expect(results.first.nameEs, equals('Chocoramo'));
        expect(results.first.brand, equals('Ramo'));
        expect(results.first.caloriesPer100g, closeTo(440.0, 0.1));
        expect(results.first.sodiumMgPer100g, closeTo(280.0, 0.1));

        final Food saved =
            await service.saveOnlineCandidateToLocal(results.first);
        expect(saved.barcode, equals('7702914001018'));

        // Re-importing the same candidate reuses the existing DB row.
        final Food savedAgain =
            await service.saveOnlineCandidateToLocal(results.first);
        expect(savedAgain.id, equals(saved.id));
      },
    );
  });
}
