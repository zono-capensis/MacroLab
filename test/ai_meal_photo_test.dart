import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/services/ai_credentials_store.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/data/ai_meal_photo_service.dart';
import 'package:macrolab/features/food_log/presentation/ai_meal_photo_screen.dart';
import 'package:macrolab/features/progress/presentation/widgets/ai_gemini_settings_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

String _wrapGeminiText(String text) {
  return jsonEncode(<String, dynamic>{
    'candidates': <Map<String, dynamic>>[
      <String, dynamic>{
        'content': <String, dynamic>{
          'parts': <Map<String, dynamic>>[
            <String, dynamic>{'text': text},
          ],
        },
      },
    ],
  });
}

void main() {
  group('AiMealPhotoService JSON parsing & validation', () {
    test('parses strict Gemini JSON response with items, fiber, and notes', () {
      final String body = _wrapGeminiText(
        jsonEncode(<String, dynamic>{
          'items': <Map<String, dynamic>>[
            <String, dynamic>{
              'name': 'Pechuga de pollo a la plancha',
              'estimated_grams': 150,
              'calories': 247.5,
              'protein_grams': 46.5,
              'carbs_grams': 0,
              'fats_grams': 5.4,
              'fiber_grams': 0,
            },
            <String, dynamic>{
              'name': 'Arroz blanco cocido',
              'estimated_grams': 180,
              'calories': 234,
              'protein_grams': 4.9,
              'carbs_grams': 50.4,
              'fats_grams': 0.5,
              'fiber_grams': 0.7,
            },
            <String, dynamic>{
              'name': 'Ensalada con aguacate',
              'estimated_grams': 90,
              'calories': 115,
              'protein_grams': 1.8,
              'carbs_grams': 6.5,
              'fats_grams': 9.2,
              'fiber_grams': 4.8,
            },
          ],
          'notes': 'Portions estimated from standard 26 cm plate.',
        }),
      );

      final ({List<AiDetectedFoodItem> items, String? notes}) parsed =
          AiMealPhotoService.parseGeminiResponseBody(body);

      expect(parsed.items, hasLength(3));
      expect(parsed.items[0].name, equals('Pechuga de pollo a la plancha'));
      expect(parsed.items[0].estimatedGrams, equals(150.0));
      expect(parsed.items[0].proteinGrams, equals(46.5));
      expect(parsed.items[2].fiberGrams, equals(4.8));
      expect(
        parsed.notes,
        equals('Portions estimated from standard 26 cm plate.'),
      );
    });

    test('strips markdown code fences, handles missing optional fields, comma strings, and negative clamping', () {
      const String fenced = '''
```json
{
  "foods": [
    {
      "food": "Oatmeal bowl",
      "grams": "120,5g",
      "protein": "8,2",
      "carbs": "32",
      "fat": "4.5",
      "fiber": "-2"
    },
    {
      "name": "",
      "grams": 50
    }
  ]
}
```
''';

      final ({List<AiDetectedFoodItem> items, String? notes}) parsed =
          AiMealPhotoService.parseDetectedItemsJson(fenced);

      // Unnamed row is skipped; missing calories computed from 8.2*4 + 32*4 + 4.5*9 = 201.3.
      expect(parsed.items, hasLength(1));
      final AiDetectedFoodItem item = parsed.items.first;
      expect(item.name, equals('Oatmeal bowl'));
      expect(item.estimatedGrams, equals(120.5));
      expect(item.proteinGrams, equals(8.2));
      expect(item.carbsGrams, equals(32.0));
      expect(item.fatsGrams, equals(4.5));
      expect(item.fiberGrams, equals(0.0));
      expect(item.calories, closeTo(201.3, 0.1));
    });

    test('accepts bare JSON array and defaults missing grams to 100 g', () {
      final String bareArray = jsonEncode(<Map<String, dynamic>>[
        <String, dynamic>{
          'nombre': 'Banano',
          'calorias': 105,
          'proteina': 1.3,
          'carbohidratos': 27,
          'grasas': 0.3,
          'fibra': 3.1,
        },
      ]);

      final ({List<AiDetectedFoodItem> items, String? notes}) parsed =
          AiMealPhotoService.parseDetectedItemsJson(bareArray);

      expect(parsed.items, hasLength(1));
      expect(parsed.items.first.name, equals('Banano'));
      expect(parsed.items.first.estimatedGrams, equals(100.0));
      expect(parsed.items.first.fiberGrams, equals(3.1));
    });

    test('throws emptyResponse when items array is empty or candidates missing', () {
      expect(
        () => AiMealPhotoService.parseDetectedItemsJson('{"items": []}'),
        throwsA(
          isA<AiMealPhotoException>().having(
            (AiMealPhotoException e) => e.type,
            'type',
            AiMealPhotoErrorType.emptyResponse,
          ),
        ),
      );

      expect(
        () => AiMealPhotoService.parseGeminiResponseBody('{"candidates": []}'),
        throwsA(
          isA<AiMealPhotoException>().having(
            (AiMealPhotoException e) => e.type,
            'type',
            AiMealPhotoErrorType.emptyResponse,
          ),
        ),
      );
    });

    test('throws malformedResponse on invalid JSON or missing items key', () {
      expect(
        () => AiMealPhotoService.parseDetectedItemsJson('not json at all'),
        throwsA(
          isA<AiMealPhotoException>().having(
            (AiMealPhotoException e) => e.type,
            'type',
            AiMealPhotoErrorType.malformedResponse,
          ),
        ),
      );

      expect(
        () => AiMealPhotoService.parseDetectedItemsJson('{"unexpected": 123}'),
        throwsA(
          isA<AiMealPhotoException>().having(
            (AiMealPhotoException e) => e.type,
            'type',
            AiMealPhotoErrorType.malformedResponse,
          ),
        ),
      );
    });

    test('AiDetectedFoodItem.scaleToGrams proportionally rescales macros and fiber', () {
      const AiDetectedFoodItem base = AiDetectedFoodItem(
        id: '1',
        name: 'Rice',
        estimatedGrams: 100,
        calories: 130,
        proteinGrams: 2.7,
        carbsGrams: 28.0,
        fatsGrams: 0.3,
        fiberGrams: 0.4,
      );

      final AiDetectedFoodItem doubled = base.scaleToGrams(200);
      expect(doubled.estimatedGrams, equals(200.0));
      expect(doubled.calories, equals(260.0));
      expect(doubled.proteinGrams, equals(5.4));
      expect(doubled.carbsGrams, equals(56.0));
      expect(doubled.fatsGrams, equals(0.6));
      expect(doubled.fiberGrams, equals(0.8));
    });
  });

  group('AiMealPhotoService HTTP fallback and error handling', () {
    final Uint8List fakeJpeg = Uint8List.fromList(<int>[0xFF, 0xD8, 0xFF, 0xD9]);

    test('uses Gemini 3.5 Flash-Lite as default model aligned with ChefLab headers and v1beta endpoint', () async {
      expect(GeminiModelOption.defaultModelId, equals('gemini-3.5-flash-lite'));
      expect(
        const AppPreferences().geminiModelId,
        equals('gemini-3.5-flash-lite'),
      );
      expect(
        GeminiModelOption.fromModelId(null),
        equals(GeminiModelOption.gemini35FlashLite),
      );

      late http.Request capturedRequest;
      final MockClient client = MockClient((http.Request request) async {
        capturedRequest = request;
        return http.Response(
          _wrapGeminiText(
            jsonEncode(<String, dynamic>{
              'items': <Map<String, dynamic>>[
                <String, dynamic>{
                  'name': 'Huevos revueltos',
                  'estimated_grams': 120,
                  'calories': 185,
                  'protein_grams': 13.0,
                  'carbs_grams': 1.5,
                  'fats_grams': 14.0,
                  'fiber_grams': 0.0,
                },
              ],
            }),
          ),
          200,
        );
      });

      final AiMealPhotoService service = AiMealPhotoService(httpClient: client);
      final AiMealAnalysisResult result = await service.analyzeMealImage(
        imageBytes: fakeJpeg,
        mimeType: 'image/jpeg',
        apiKey: 'AIzaChefLabAlignedKey',
        languageCode: 'es',
      );

      expect(
        capturedRequest.url.toString(),
        equals(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent',
        ),
      );
      expect(
        capturedRequest.headers['x-goog-api-key'],
        equals('AIzaChefLabAlignedKey'),
      );
      expect(capturedRequest.headers['Accept'], equals('application/json'));
      final Map<String, dynamic> sentBody =
          jsonDecode(capturedRequest.body) as Map<String, dynamic>;
      final Map<String, dynamic> genConfig =
          sentBody['generationConfig'] as Map<String, dynamic>;
      expect(genConfig['responseMimeType'], equals('application/json'));
      expect(genConfig['temperature'], equals(0.2));
      expect(genConfig.containsKey('responseSchema'), isFalse);

      expect(result.modelUsed, equals('gemini-3.5-flash-lite'));
      expect(result.usedFallbackModel, isFalse);
      expect(result.items.first.name, equals('Huevos revueltos'));
    });

    test('falls back cleanly from Gemini 3.5 to remaining ChefLab vision models on 404 or 503', () async {
      final List<String> requestedUrls = <String>[];
      final MockClient client = MockClient((http.Request request) async {
        requestedUrls.add(request.url.toString());
        expect(request.headers['x-goog-api-key'], equals('AIzaTestKey1234'));

        if (request.url.path.contains('gemini-3.5-flash-lite:generateContent')) {
          return http.Response('{"error":{"message":"Model not found"}}', 404);
        }
        if (request.url.path.contains('gemini-3.5-flash:generateContent')) {
          return http.Response('{"error":{"message":"Model unavailable"}}', 503);
        }
        return http.Response(
          _wrapGeminiText(
            jsonEncode(<String, dynamic>{
              'items': <Map<String, dynamic>>[
                <String, dynamic>{
                  'name': 'Arepa con queso',
                  'estimated_grams': 110,
                  'calories': 260,
                  'protein_grams': 9.5,
                  'carbs_grams': 34,
                  'fats_grams': 9,
                  'fiber_grams': 2.2,
                },
              ],
            }),
          ),
          200,
        );
      });

      final AiMealPhotoService service = AiMealPhotoService(httpClient: client);
      final AiMealAnalysisResult result = await service.analyzeMealImage(
        imageBytes: fakeJpeg,
        mimeType: 'image/jpeg',
        apiKey: 'AIzaTestKey1234',
        preferredModel: GeminiModelOption.gemini35FlashLite,
        languageCode: 'es',
      );

      expect(requestedUrls, hasLength(3));
      expect(result.usedFallbackModel, isTrue);
      expect(result.modelUsed, equals('gemini-2.5-flash'));
      expect(result.items, hasLength(1));
      expect(result.items.first.name, equals('Arepa con queso'));
    });

    test('maps HTTP 429 quota exceeded without wasting retries', () async {
      int calls = 0;
      final MockClient client = MockClient((http.Request request) async {
        calls += 1;
        return http.Response('{"error":{"message":"Quota exceeded"}}', 429);
      });

      final AiMealPhotoService service = AiMealPhotoService(httpClient: client);
      await expectLater(
        service.analyzeMealImage(
          imageBytes: fakeJpeg,
          mimeType: 'image/jpeg',
          apiKey: 'AIzaQuotaKey',
        ),
        throwsA(
          isA<AiMealPhotoException>().having(
            (AiMealPhotoException e) => e.type,
            'type',
            AiMealPhotoErrorType.quotaExceeded,
          ),
        ),
      );
      expect(calls, equals(1));
    });

    test('reports attempted models and API error body when all fallback models fail with 404 or 503', () async {
      final MockClient client404 = MockClient((http.Request request) async {
        return http.Response(
          '{"error":{"message":"models/custom is not found for API version v1beta"}}',
          404,
        );
      });

      final AiMealPhotoService service404 =
          AiMealPhotoService(httpClient: client404);
      await expectLater(
        service404.analyzeMealImage(
          imageBytes: fakeJpeg,
          mimeType: 'image/jpeg',
          apiKey: 'AIzaTestKey',
        ),
        throwsA(
          isA<AiMealPhotoException>()
              .having(
                (AiMealPhotoException e) => e.type,
                'type',
                AiMealPhotoErrorType.modelNotFound,
              )
              .having(
                (AiMealPhotoException e) => e.attemptedModels,
                'attemptedModels',
                containsAllInOrder(<String>[
                  'gemini-3.5-flash-lite',
                  'gemini-3.5-flash',
                  'gemini-2.5-flash',
                ]),
              )
              .having(
                (AiMealPhotoException e) => e.detail,
                'detail',
                allOf(
                  contains('gemini-3.5-flash-lite'),
                  contains('not found for API version v1beta'),
                ),
              )
              .having(
                (AiMealPhotoException e) => e.responseBody,
                'responseBody',
                contains('not found for API version v1beta'),
              ),
        ),
      );

      final MockClient client503 = MockClient((http.Request request) async {
        return http.Response('{"error":{"message":"Overloaded"}}', 503);
      });

      final AiMealPhotoService service503 =
          AiMealPhotoService(httpClient: client503);
      await expectLater(
        service503.analyzeMealImage(
          imageBytes: fakeJpeg,
          mimeType: 'image/jpeg',
          apiKey: 'AIzaTestKey',
        ),
        throwsA(
          isA<AiMealPhotoException>()
              .having(
                (AiMealPhotoException e) => e.type,
                'type',
                AiMealPhotoErrorType.serviceUnavailable,
              )
              .having(
                (AiMealPhotoException e) => e.detail,
                'detail',
                contains('Overloaded'),
              ),
        ),
      );
    });

    test('validates Gemini API key starting with Gemini 3.5 and handles 404 fallback & 403', () async {
      final List<String> checkedPaths = <String>[];
      final MockClient validClient = MockClient((http.Request request) async {
        checkedPaths.add(request.url.path);
        if (request.url.path.endsWith('/models/gemini-3.5-flash-lite')) {
          return http.Response('{"error":{"message":"not found"}}', 404);
        }
        return http.Response('{"name":"models/gemini-3.5-flash"}', 200);
      });

      final AiMealPhotoService validService =
          AiMealPhotoService(httpClient: validClient);
      final AiKeyValidationResult ok = await validService.validateApiKey(
        apiKey: 'AIzaValidFallback',
      );
      expect(ok.isValid, isTrue);
      expect(ok.modelUsed, equals('gemini-3.5-flash'));
      expect(
        checkedPaths.first,
        endsWith('/v1beta/models/gemini-3.5-flash-lite'),
      );

      final MockClient invalidClient = MockClient((http.Request request) async {
        return http.Response('{"error":{"message":"API key not valid"}}', 403);
      });
      final AiMealPhotoService invalidService =
          AiMealPhotoService(httpClient: invalidClient);
      final AiKeyValidationResult bad = await invalidService.validateApiKey(
        apiKey: 'bad-key',
      );
      expect(bad.isValid, isFalse);
      expect(bad.errorType, equals(AiMealPhotoErrorType.invalidApiKey));
    });
  });

  group('Drift v9 -> v10 migration (quickFiber) & logging', () {
    test('migrates existing v9 database to v10 preserving logs and storing AI photo quickFiber', () async {
      final AppDatabase db = AppDatabase(
        NativeDatabase.memory(
          setup: (dynamic rawDb) {
            rawDb.execute('PRAGMA user_version = 9;');
            rawDb.execute('''
        CREATE TABLE user_profiles (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          age INTEGER NOT NULL,
          sex TEXT NOT NULL,
          height_cm REAL NOT NULL,
          current_weight_kg REAL NOT NULL,
          target_weight_kg REAL NOT NULL,
          activity_level TEXT NOT NULL,
          goal TEXT NOT NULL,
          daily_calories REAL NOT NULL,
          protein_grams REAL NOT NULL,
          carbs_grams REAL NOT NULL,
          fats_grams REAL NOT NULL,
          daily_water_goal_ml INTEGER NOT NULL DEFAULT 2500,
          daily_sodium_limit_mg REAL NOT NULL DEFAULT 2300.0,
          training_days_mask TEXT NOT NULL DEFAULT '1,3,5',
          training_day_calorie_bonus REAL NOT NULL DEFAULT 0.0,
          training_day_carb_bonus_grams REAL NOT NULL DEFAULT 0.0,
          last_coaching_check_date TEXT NULL,
          adaptive_calorie_adjustment REAL NOT NULL DEFAULT 0.0,
          updated_at INTEGER NOT NULL
        );
      ''');
            rawDb.execute('''
        CREATE TABLE foods (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name_en TEXT NOT NULL,
          name_es TEXT NOT NULL,
          brand TEXT NULL,
          barcode TEXT NULL,
          category TEXT NOT NULL,
          calories_per100g REAL NOT NULL,
          protein_per100g REAL NOT NULL,
          carbs_per100g REAL NOT NULL,
          fats_per100g REAL NOT NULL,
          fiber_per100g REAL NOT NULL DEFAULT 0.0,
          sodium_mg_per100g REAL NOT NULL DEFAULT 0.0,
          sugar_per100g REAL NOT NULL DEFAULT 0.0,
          saturated_fat_per100g REAL NOT NULL DEFAULT 0.0,
          trans_fat_grams REAL NOT NULL DEFAULT 0.0,
          cholesterol_mg REAL NOT NULL DEFAULT 0.0,
          added_sugar_grams REAL NOT NULL DEFAULT 0.0,
          vitamin_d_mcg REAL NOT NULL DEFAULT 0.0,
          calcium_mg REAL NOT NULL DEFAULT 0.0,
          iron_mg REAL NOT NULL DEFAULT 0.0,
          potassium_mg REAL NOT NULL DEFAULT 0.0,
          raw_to_cooked_ratio REAL NOT NULL DEFAULT 1.0,
          is_custom INTEGER NOT NULL DEFAULT 0
        );
      ''');
            rawDb.execute('''
        CREATE TABLE food_units (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          food_id INTEGER NOT NULL,
          unit_name_en TEXT NOT NULL,
          unit_name_es TEXT NOT NULL,
          grams_equivalent REAL NOT NULL
        );
      ''');
            rawDb.execute('''
        CREATE TABLE daily_logs (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          log_date TEXT NOT NULL,
          meal_type TEXT NOT NULL,
          food_id INTEGER NULL,
          quantity REAL NOT NULL,
          unit_label_en TEXT NOT NULL,
          unit_label_es TEXT NOT NULL,
          total_grams REAL NOT NULL,
          custom_title_en TEXT NULL,
          custom_title_es TEXT NULL,
          quick_calories REAL NULL,
          quick_protein REAL NULL,
          quick_carbs REAL NULL,
          quick_fats REAL NULL,
          quick_sodium_mg REAL NULL,
          created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
            rawDb.execute('''
        CREATE TABLE meal_goals (
          meal_type TEXT NOT NULL PRIMARY KEY,
          target_calories REAL NULL,
          min_protein_grams REAL NULL,
          updated_at INTEGER NOT NULL
        );
      ''');
            rawDb.execute('''
        INSERT INTO daily_logs (
          log_date, meal_type, food_id, quantity, unit_label_en, unit_label_es,
          total_grams, custom_title_en, custom_title_es, quick_calories,
          quick_protein, quick_carbs, quick_fats, created_at
        ) VALUES (
          '2026-12-20', 'lunch', NULL, 1.0, 'Quick Add', 'Entrada rápida',
          0.0, 'Existing Quick Log', 'Registro previo', 300.0, 20.0, 30.0, 10.0, 1700000000
        );
      ''');
          },
        ),
      );
      addTearDown(db.close);

      await db.dailyLogDao.addQuickMacroLog(
        logDate: '2026-12-20',
        mealType: 'dinner',
        titleEn: 'Avocado Toast',
        titleEs: 'Tostada con aguacate',
        calories: 320,
        proteinGrams: 10,
        carbsGrams: 28,
        fatsGrams: 18,
        fiberGrams: 7.5,
        totalGrams: 140,
        unitLabelEn: '140 g (AI Photo)',
        unitLabelEs: '140 g (Foto IA)',
      );

      final List<DailyLogWithFood> logs =
          await db.dailyLogDao.watchLogsForDate('2026-12-20').first;
      expect(logs, hasLength(2));
      expect(logs[0].log.customTitleEn, equals('Existing Quick Log'));
      expect(logs[0].fiber, equals(0.0));

      expect(logs[1].log.customTitleEn, equals('Avocado Toast'));
      expect(logs[1].fiber, equals(7.5));
      expect(logs[1].log.totalGrams, equals(140.0));

      final TopNutrientContributorsReport fiberReport =
          await db.dailyLogDao.getTopNutrientContributors(
        nutrient: ContributorNutrient.fiber,
        startDateIso: '2026-12-20',
        endDateIso: '2026-12-20',
      );
      expect(fiberReport.items, hasLength(1));
      expect(fiberReport.items.first.nameEn, equals('Avocado Toast'));
      expect(fiberReport.items.first.amount, closeTo(7.5, 0.01));
    });
  });

  group('BYOK Settings & Editable AI Meal Photo Review UI', () {
    testWidgets('AiGeminiSettingsCard saves, validates, and deletes API key in SecureKeyStore', (WidgetTester tester) async {
      final InMemorySecureKeyStore keyStore = InMemorySecureKeyStore();
      final MockClient mockClient = MockClient(
        (http.Request request) async =>
            http.Response('{"name":"models/gemini-3.5-flash-lite"}', 200),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            preferencesStoreProvider.overrideWithValue(
              InMemoryPreferencesStore(),
            ),
            secureKeyStoreProvider.overrideWithValue(keyStore),
            aiMealPhotoServiceProvider.overrideWithValue(
              AiMealPhotoService(httpClient: mockClient),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(child: AiGeminiSettingsCard()),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Not configured (offline-only mode)'), findsOneWidget);
      expect(find.text('Gemini 3.5 Flash-Lite'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'AIzaTestSecretKey9876');
      await tester.tap(find.text('Save key'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        await keyStore.read(AiCredentialsNotifier.geminiApiKeyStorageKey),
        equals('AIzaTestSecretKey9876'),
      );
      expect(
        find.text('API key configured (AIza••••9876)'),
        findsOneWidget,
      );

      await tester.tap(find.text('Validate key'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('API key is valid and ready'), findsOneWidget);

      await tester.tap(find.text('Delete key'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        await keyStore.read(AiCredentialsNotifier.geminiApiKeyStorageKey),
        isNull,
      );
      expect(find.text('Not configured (offline-only mode)'), findsOneWidget);
      expect(find.text('Gemini 3.5 Flash-Lite'), findsOneWidget);
    });

    testWidgets('AiMealPhotoScreen guides user to Settings when no key is configured', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            preferencesStoreProvider.overrideWithValue(
              InMemoryPreferencesStore(),
            ),
            secureKeyStoreProvider.overrideWithValue(InMemorySecureKeyStore()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AiMealPhotoScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Gemini API key required'), findsOneWidget);
      expect(find.text('Open Settings'), findsOneWidget);
    });

    testWidgets('AiMealPhotoScreen lets user edit grams/macros, remove item, switch meal, and save to Drift', (WidgetTester tester) async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await db.customSelect('SELECT 1').get();
      });
      addTearDown(() async {
        await tester.runAsync(db.close);
      });

      final InMemorySecureKeyStore keyStore = InMemorySecureKeyStore(
        <String, String>{
          AiCredentialsNotifier.geminiApiKeyStorageKey: 'AIzaTestKey1234',
        },
      );

      const AiMealAnalysisResult preloaded = AiMealAnalysisResult(
        modelUsed: 'gemini-2.5-flash',
        items: <AiDetectedFoodItem>[
          AiDetectedFoodItem(
            id: 'item_1',
            name: 'Grilled Chicken',
            estimatedGrams: 100,
            calories: 165,
            proteinGrams: 31,
            carbsGrams: 0,
            fatsGrams: 3.6,
            fiberGrams: 0,
          ),
          AiDetectedFoodItem(
            id: 'item_2',
            name: 'Side Salad',
            estimatedGrams: 80,
            calories: 40,
            proteinGrams: 1.5,
            carbsGrams: 7,
            fatsGrams: 0.5,
            fiberGrams: 3.0,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            preferencesStoreProvider.overrideWithValue(
              InMemoryPreferencesStore(),
            ),
            secureKeyStoreProvider.overrideWithValue(keyStore),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AiMealPhotoScreen(
              initialMealType: 'lunch',
              initialDateIso: '2026-12-23',
              initialResult: preloaded,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Detected foods (2)'), findsOneWidget);

      // Switch meal from Lunch to Dinner.
      await tester.tap(find.text('Dinner'));
      await tester.pump(const Duration(milliseconds: 50));

      // Scroll down to reveal Side Salad and remove it.
      final Finder screenScrollable = find
          .descendant(
            of: find.byType(AiMealPhotoScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Side Salad'),
        200,
        scrollable: screenScrollable,
      );
      await tester.pump(const Duration(milliseconds: 50));

      final Finder deleteIcons = find.byTooltip('Remove item');
      expect(deleteIcons, findsAtLeastNWidgets(1));
      await tester.tap(deleteIcons.last);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Save 1 to diary'), findsOneWidget);

      // Scroll back up to verify the updated count and edit grams with live auto-scaling.
      await tester.scrollUntilVisible(
        find.text('Detected foods (1)'),
        -200,
        scrollable: screenScrollable,
      );
      expect(find.text('Detected foods (1)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Grilled Chicken'),
        200,
        scrollable: screenScrollable,
      );
      await tester.enterText(
        find.widgetWithText(TextField, '100').first,
        '200',
      );
      await tester.pump(const Duration(milliseconds: 50));

      // Save remaining item to Drift.
      await tester.tap(find.text('Save 1 to diary'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final List<DailyLog> saved = await tester.runAsync(
        () => db.select(db.dailyLogs).get(),
      ) ?? <DailyLog>[];
      expect(saved, hasLength(1));
      expect(saved.first.mealType, equals('dinner'));
      expect(saved.first.customTitleEn, equals('Grilled Chicken'));
      expect(saved.first.quickCalories, equals(330.0));
      expect(saved.first.quickProtein, equals(62.0));
      expect(saved.first.totalGrams, equals(200.0));
    });
  });
}
