import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/database/database_seeder.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/meal_section_card.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/presentation/food_log_providers.dart';
import 'package:macrolab/features/food_log/presentation/food_search_screen.dart';
import 'package:macrolab/features/food_log/presentation/widgets/food_search_tabs.dart';
import 'package:macrolab/l10n/app_localizations.dart';

void main() {
  group('Online search error classification & fallback (Point 1)', () {
    test(
      'distinguishes SocketException from HTTP 429, HTTP 500, and malformed JSON',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        // 1. True connectivity error -> noConnection
        final BarcodeLookupService offlineService = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: MockClient(
            (_) async => throw const SocketException('Failed host lookup'),
          ),
        );
        await expectLater(
          () => offlineService.searchOnlineByName('avena'),
          throwsA(
            isA<OnlineSearchException>().having(
              (OnlineSearchException e) => e.type,
              'type',
              OnlineSearchErrorType.noConnection,
            ),
          ),
        );

        // 2. HTTP 429 -> rateLimited (NOT noConnection!)
        final BarcodeLookupService rateLimitedService = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: MockClient(
            (_) async => http.Response('Too Many Requests', 429),
          ),
        );
        await expectLater(
          () => rateLimitedService.searchOnlineByName('avena'),
          throwsA(
            isA<OnlineSearchException>()
                .having(
                  (OnlineSearchException e) => e.type,
                  'type',
                  OnlineSearchErrorType.rateLimited,
                )
                .having((OnlineSearchException e) => e.statusCode, 'code', 429),
          ),
        );

        // 3. HTTP 500 -> serverError (NOT noConnection!)
        final BarcodeLookupService serverErrorService = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: MockClient(
            (_) async => http.Response('Internal Server Error', 500),
          ),
        );
        await expectLater(
          () => serverErrorService.searchOnlineByName('avena'),
          throwsA(
            isA<OnlineSearchException>()
                .having(
                  (OnlineSearchException e) => e.type,
                  'type',
                  OnlineSearchErrorType.serverError,
                )
                .having((OnlineSearchException e) => e.statusCode, 'code', 500),
          ),
        );

        // 4. Malformed JSON on HTTP 200 -> parseError (NOT noConnection!)
        final BarcodeLookupService parseErrorService = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: MockClient(
            (_) async => http.Response('<html>Bad Gateway</html>', 200),
          ),
        );
        await expectLater(
          () => parseErrorService.searchOnlineByName('avena'),
          throwsA(
            isA<OnlineSearchException>().having(
              (OnlineSearchException e) => e.type,
              'type',
              OnlineSearchErrorType.parseError,
            ),
          ),
        );

        // 5. Sends required Open Food Facts User-Agent and falls back to USDA
        // when Open Food Facts returns 503.
        final List<String> seenUserAgents = <String>[];
        final BarcodeLookupService fallbackService = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: MockClient((http.Request req) async {
            seenUserAgents.add(req.headers['User-Agent'] ?? '');
            if (req.url.host.contains('openfoodfacts.org')) {
              return http.Response('Service Unavailable', 503);
            }
            return http.Response(
              jsonEncode(<String, dynamic>{
                'foods': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'description': 'Rolled Oats',
                    'brandName': 'Quaker',
                    'foodNutrients': <Map<String, dynamic>>[
                      <String, dynamic>{'nutrientNumber': '208', 'value': 380},
                      <String, dynamic>{'nutrientNumber': '203', 'value': 13},
                      <String, dynamic>{'nutrientNumber': '205', 'value': 67},
                      <String, dynamic>{'nutrientNumber': '204', 'value': 7},
                    ],
                  },
                ],
              }),
              200,
            );
          }),
        );
        final List<OnlineFoodCandidate> results =
            await fallbackService.searchOnlineByName('oats');
        expect(results, hasLength(1));
        expect(results.first.nameEn, equals('Rolled Oats'));
        expect(results.first.source, equals(FoodNutritionSource.usda));
        expect(
          seenUserAgents.every((String ua) => ua.contains('MacroLab/1.10')),
          isTrue,
        );
      },
    );

    test(
      'flags USDA DEMO_KEY HTTP 429 rate limit on both online search and barcode lookup',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        // Default DEMO_KEY hits USDA HTTP 429 after OFF returns empty ->
        // surfaces isUsdaDemoKeyRateLimit == true.
        final BarcodeLookupService demoKeyService = BarcodeLookupService(
          foodDao: db.foodDao,
          httpClient: MockClient((http.Request req) async {
            if (req.url.host.contains('openfoodfacts.org')) {
              return http.Response(jsonEncode(<String, dynamic>{'products': <dynamic>[]}), 200);
            }
            return http.Response('{"error":{"code":"OVER_RATE_LIMIT"}}', 429);
          }),
        );
        expect(demoKeyService.isUsingDefaultUsdaDemoKey, isTrue);

        await expectLater(
          () => demoKeyService.searchOnlineByName('brown rice'),
          throwsA(
            isA<OnlineSearchException>()
                .having(
                  (OnlineSearchException e) => e.type,
                  'type',
                  OnlineSearchErrorType.rateLimited,
                )
                .having(
                  (OnlineSearchException e) => e.isUsdaDemoKeyRateLimit,
                  'isUsdaDemoKeyRateLimit',
                  isTrue,
                ),
          ),
        );

        final BarcodeLookupResult barcodeResult =
            await demoKeyService.lookupBarcode('0012345678905');
        expect(barcodeResult.found, isFalse);
        expect(barcodeResult.usdaDemoKeyRateLimited, isTrue);

        // Custom USDA API key hitting 429 must NOT report DEMO_KEY specifically.
        final BarcodeLookupService customKeyService = BarcodeLookupService(
          foodDao: db.foodDao,
          usdaApiKey: 'USER_PERSONAL_KEY',
          httpClient: MockClient((http.Request req) async {
            if (req.url.host.contains('openfoodfacts.org')) {
              return http.Response(jsonEncode(<String, dynamic>{'products': <dynamic>[]}), 200);
            }
            return http.Response('{"error":{"code":"OVER_RATE_LIMIT"}}', 429);
          }),
        );
        expect(customKeyService.isUsingDefaultUsdaDemoKey, isFalse);
        await expectLater(
          () => customKeyService.searchOnlineByName('brown rice'),
          throwsA(
            isA<OnlineSearchException>()
                .having(
                  (OnlineSearchException e) => e.type,
                  'type',
                  OnlineSearchErrorType.rateLimited,
                )
                .having(
                  (OnlineSearchException e) => e.isUsdaDemoKeyRateLimit,
                  'isUsdaDemoKeyRateLimit',
                  isFalse,
                ),
          ),
        );
      },
    );

    testWidgets(
      'displays clear USDA DEMO_KEY 429 warning in InstantSearchResultsView',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: InstantSearchResultsView(
                foodsAsync: const AsyncValue<List<Food>>.data(<Food>[]),
                canSearchOnline: true,
                isSearchingOnline: false,
                hasSearchedOnline: true,
                onlineSearchError: const OnlineSearchException(
                  OnlineSearchErrorType.rateLimited,
                  statusCode: 429,
                  endpoint: 'api.nal.usda.gov',
                  isUsdaDemoKeyRateLimit: true,
                ),
                onlineResults: const <OnlineFoodCandidate>[],
                onTapFood: (_) {},
                onQuickAddFood: (_) {},
                onSearchOnline: () {},
                onImportOnlineCandidate: (_) {},
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.textContaining('DEMO_KEY'), findsOneWidget);
        expect(find.textContaining('429'), findsOneWidget);
      },
    );
  });

  group('AI-logged entry portion editing (Point 2)', () {
    testWidgets(
      'allows tapping an AI entry in MealSectionCard, editing grams, and rescaling Drift macros',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await db.customSelect('SELECT 1').get();
        });
        addTearDown(() async {
          await tester.runAsync(db.close);
        });

        final int logId = (await tester.runAsync(
          () => db.dailyLogDao.addQuickMacroLog(
            logDate: '2026-12-28',
            mealType: 'lunch',
            titleEn: 'Grilled Chicken Plate',
            titleEs: 'Plato de Pollo a la Plancha',
            calories: 300.0,
            proteinGrams: 30.0,
            carbsGrams: 20.0,
            fatsGrams: 10.0,
            fiberGrams: 4.0,
            totalGrams: 150.0,
            unitLabelEn: '150 g (AI Photo)',
            unitLabelEs: '150 g (Foto IA)',
          ),
        ))!;

        final List<DailyLogWithFood> initialRows = (await tester.runAsync(
          () => db.dailyLogDao.watchLogsForDate('2026-12-28').first,
        ))!;
        final LoggedFoodItem aiItem = LoggedFoodItem.fromJoin(
          initialRows.first,
        );
        expect(aiItem.isQuickAdd, isTrue);

        final MealSectionSummary section = MealSectionSummary(
          mealType: MealType.lunch,
          items: <LoggedFoodItem>[aiItem],
          totals: const MacroTotals(
            calories: 300,
            proteinGrams: 30,
            carbsGrams: 20,
            fatsGrams: 10,
            fiberGrams: 4,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MealSectionCard(
                section: section,
                onAddFood: () {},
                onDeleteLog: (_) async {},
                onUpdateQuantity: (
                  LoggedFoodItem item,
                  double newQty,
                  double newGrams,
                ) async {
                  await db.dailyLogDao.updateQuickLogPortion(
                    id: item.log.id,
                    newQuantity: newQty,
                    newTotalGrams: newGrams,
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();

        // Tap the AI food row directly to open the portion editor.
        await tester.tap(find.text('Plato de Pollo a la Plancha'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Editar porción'), findsOneWidget);
        expect(find.text('Peso de la porción (g)'), findsOneWidget);

        // Tap the 1.5× preset chip (150 g -> 225 g) and save.
        await tester.ensureVisible(find.text('1.5×'));
        await tester.pump();
        await tester.tap(find.text('1.5×'));
        await tester.pump();
        await tester.ensureVisible(find.text('Guardar'));
        await tester.pump();
        await tester.tap(find.text('Guardar'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 300));

        final DailyLog updated = (await tester.runAsync(
          () => (db.select(db.dailyLogs)
                ..where(($DailyLogsTable t) => t.id.equals(logId)))
              .getSingle(),
        ))!;
        expect(updated.totalGrams, closeTo(225.0, 0.1));
        expect(updated.unitLabelEs, equals('225 g (Foto IA)'));
        expect(updated.unitLabelEn, equals('225 g (AI Photo)'));
        expect(updated.quickCalories, closeTo(450.0, 0.1));
        expect(updated.quickProtein, closeTo(45.0, 0.1));
        expect(updated.quickCarbs, closeTo(30.0, 0.1));
        expect(updated.quickFats, closeTo(15.0, 0.1));
        expect(updated.quickFiber, closeTo(6.0, 0.1));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  });

  group('Simplified Log AppBar & unified Add sheet (Point 3)', () {
    testWidgets(
      'shows clean AppBar and opens unified thumb-friendly logging methods sheet',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await db.customSelect('SELECT 1').get();
        });
        addTearDown(() async {
          await tester.runAsync(db.close);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
              recentFoodsProvider.overrideWith(
                (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
              ),
              frequentFoodsProvider.overrideWith(
                (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
              ),
              customFoodsProvider.overrideWith(
                (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('es'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const FoodSearchScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('Registro'),
          ),
          findsOneWidget,
        );
        // Only 1 IconButton (barcode) + 1 tonal "Agregar" button in AppBar.
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(IconButton),
          ),
          findsOneWidget,
        );
        expect(find.text('Agregar'), findsOneWidget);

        await tester.tap(find.text('Agregar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Métodos de registro'), findsOneWidget);
        expect(find.text('Analizar foto de comida (IA)'), findsOneWidget);
        expect(find.text('Describir comida (IA)'), findsOneWidget);
        expect(find.text('Escanear tabla nutricional (OCR)'), findsOneWidget);
        expect(find.text('Registro por Voz'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  });

  group('ChefLab deep link with form/preparation & unit (Point 5)', () {
    test(
      'parses preparation form, unit, quantity, and embedded serving grams while staying backwards-compatible',
      () {
        final Uri enhanced = Uri.parse(
          'macrolab://add-food?name=Arroz%20con%20Pollo&calories=460&protein=32&carbs=52&fat=12&form=cocido&unit=taza&serving=1%20taza%20(250g)&quantity=1.5&rawToCookedRatio=2.5',
        );
        final DeepLinkFoodPayload? parsed =
            DeepLinkService.parseAddFoodUri(enhanced);
        expect(parsed, isNotNull);
        expect(parsed!.name, equals('Arroz con Pollo'));
        expect(parsed.preparationForm, equals('cooked'));
        expect(parsed.unit, equals('taza'));
        expect(parsed.weight, closeTo(250.0, 0.01));
        expect(parsed.quantity, closeTo(1.5, 0.01));
        expect(parsed.rawToCookedRatio, closeTo(2.5, 0.01));
        expect(
          parsed.formattedServingLabel(languageCode: 'es'),
          equals('1 taza (250g) (Cocido)'),
        );
        expect(
          parsed.formattedServingLabel(languageCode: 'en'),
          equals('1 taza (250g) (Cooked)'),
        );

        // Legacy link without form/unit/quantity remains 100% compatible.
        final Uri legacy = Uri.parse(
          'macrolab://add-food?name=Ajiaco&calories=420&protein=28&carbs=45&fat=12&serving=1%20porcion&weight=350',
        );
        final DeepLinkFoodPayload? legacyParsed =
            DeepLinkService.parseAddFoodUri(legacy);
        expect(legacyParsed, isNotNull);
        expect(legacyParsed!.preparationForm, isNull);
        expect(legacyParsed.unit, isNull);
        expect(legacyParsed.quantity, closeTo(1.0, 0.01));
        expect(legacyParsed.weight, closeTo(350.0, 0.01));
      },
    );
  });

  group('Expanded Colombia local catalog idempotent seeding (Point 6)', () {
    test(
      'ships >= 220 curated official foods including D1/Ara/Exito and seeds idempotently without duplicates',
      () async {
        final String rawJson =
            await File('assets/data/colombia_foods.json').readAsString();
        final List<CatalogFoodItem> items =
            DatabaseSeeder.parseCatalogJson(rawJson);

        expect(items.length, greaterThanOrEqualTo(220));
        expect(
          items.any((CatalogFoodItem f) => (f.brand ?? '').contains('D1')),
          isTrue,
        );
        expect(
          items.any((CatalogFoodItem f) => (f.brand ?? '').contains('Ara')),
          isTrue,
        );
        expect(
          items.any((CatalogFoodItem f) => (f.brand ?? '').contains('Éxito')),
          isTrue,
        );

        // Zero duplicate Spanish names.
        final Set<String> uniqueNames =
            items.map((CatalogFoodItem f) => f.nameEs.trim().toLowerCase()).toSet();
        expect(uniqueNames.length, equals(items.length));

        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        // First open already seeded via onCreate; running seeder again must be a no-op.
        final List<Food> seeded = await db.select(db.foods).get();
        expect(seeded.length, greaterThanOrEqualTo(220));
        expect(
          seeded.every(
            (Food f) =>
                f.source == FoodNutritionSource.official.storageValue ||
                f.source == FoodNutritionSource.icbfOfficial.storageValue ||
                f.source == FoodNutritionSource.icbfEstimated.storageValue,
          ),
          isTrue,
        );

        final int secondPassInserted = await DatabaseSeeder(db)
            .seedInitialCatalogIfNeeded(overrideJson: rawJson);
        expect(secondPassInserted, equals(0));

        // Legacy row with null source is backfilled to 'official' without duplicating.
        final Food firstFood = seeded.first;
        await (db.update(db.foods)
              ..where(($FoodsTable t) => t.id.equals(firstFood.id)))
            .write(const FoodsCompanion(source: Value<String?>(null)));

        final int backfillPass = await DatabaseSeeder(db)
            .seedInitialCatalogIfNeeded(overrideJson: rawJson);
        expect(backfillPass, equals(0));

        final Food refreshed = await (db.select(db.foods)
              ..where(($FoodsTable t) => t.id.equals(firstFood.id)))
            .getSingle();
        expect(refreshed.source, equals('official'));
      },
    );
  });
}
