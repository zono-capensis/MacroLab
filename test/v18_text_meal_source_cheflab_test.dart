import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/services/ai_credentials_store.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/data/ai_meal_photo_service.dart';
import 'package:macrolab/features/food_log/data/cheflab_handoff_service.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/domain/macro_gap_matcher.dart';
import 'package:macrolab/features/food_log/presentation/ai_meal_photo_screen.dart';
import 'package:macrolab/features/food_log/presentation/widgets/nutrition_source_badge.dart';
import 'package:macrolab/l10n/app_localizations.dart';

class _FakeSecureKeyStore implements SecureKeyStore {
  _FakeSecureKeyStore({String? initialKey}) {
    if (initialKey != null) {
      _data[AiCredentialsNotifier.geminiApiKeyStorageKey] = initialKey;
    }
  }

  final Map<String, String> _data = <String, String>{};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}

void main() {
  group('AiMealPhotoService.analyzeMealText (BYOK Gemini 3.5)', () {
    test(
      'sends text prompt with Gemini 3.5 default and parses strict JSON items',
      () async {
        final List<Uri> requestedUris = <Uri>[];
        final List<Map<String, String>> requestedHeaders =
            <Map<String, String>>[];

        final MockClient mockClient = MockClient((http.Request request) async {
          requestedUris.add(request.url);
          requestedHeaders.add(request.headers);

          final Map<String, dynamic> geminiResponse = <String, dynamic>{
            'candidates': <Map<String, dynamic>>[
              <String, dynamic>{
                'content': <String, dynamic>{
                  'parts': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'text': jsonEncode(<String, dynamic>{
                        'items': <Map<String, dynamic>>[
                          <String, dynamic>{
                            'name': 'Huevos revueltos',
                            'estimated_grams': 120,
                            'calories': 190,
                            'protein_grams': 13.5,
                            'carbs_grams': 1.8,
                            'fats_grams': 14.2,
                            'fiber_grams': 0.0,
                          },
                          <String, dynamic>{
                            'name': 'Arepa con queso',
                            'estimated_grams': 110,
                            'calories': 260,
                            'protein_grams': 9.2,
                            'carbs_grams': 34.0,
                            'fats_grams': 9.5,
                            'fiber_grams': 3.1,
                          },
                        ],
                        'notes': 'Portions estimated for standard Colombian breakfast.',
                      }),
                    },
                  ],
                },
              },
            ],
          };
          return http.Response(jsonEncode(geminiResponse), 200);
        });

        final AiMealEstimationService service = AiMealEstimationService(
          httpClient: mockClient,
        );
        final AiMealAnalysisResult result = await service.analyzeMealText(
          mealDescription: '2 huevos revueltos con 1 arepa con queso',
          apiKey: 'AIzaSyTestKeyValue12345',
          languageCode: 'es',
        );

        expect(requestedUris, hasLength(1));
        expect(
          requestedUris.first.toString(),
          contains('/v1beta/models/gemini-3.5-flash-lite:generateContent'),
        );
        expect(
          requestedHeaders.first['x-goog-api-key'],
          equals('AIzaSyTestKeyValue12345'),
        );
        expect(result.modelUsed, equals('gemini-3.5-flash-lite'));
        expect(result.usedFallbackModel, isFalse);
        expect(result.items, hasLength(2));
        expect(result.items.first.name, equals('Huevos revueltos'));
        expect(result.items.first.estimatedGrams, closeTo(120.0, 0.1));
        expect(result.items.last.fiberGrams, closeTo(3.1, 0.1));
        expect(result.totalCalories, closeTo(450.0, 0.1));
      },
    );

    test(
      'falls back cleanly across vision/text models on 404/503 and maps 429',
      () async {
        int calls = 0;
        final List<String> urls = <String>[];
        final MockClient fallbackClient =
            MockClient((http.Request request) async {
          calls++;
          urls.add(request.url.toString());
          if (calls == 1) {
            return http.Response('{"error":{"message":"Not found"}}', 404);
          }
          if (calls == 2) {
            return http.Response('{"error":{"message":"Overloaded"}}', 503);
          }
          return http.Response(
            jsonEncode(<String, dynamic>{
              'candidates': <Map<String, dynamic>>[
                <String, dynamic>{
                  'content': <String, dynamic>{
                    'parts': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'text':
                            '{"items":[{"name":"Oatmeal","estimated_grams":200,"calories":150,"protein_grams":5,"carbs_grams":27,"fats_grams":3,"fiber_grams":4}]}',
                      },
                    ],
                  },
                },
              ],
            }),
            200,
          );
        });

        final AiMealEstimationService service = AiMealEstimationService(
          httpClient: fallbackClient,
        );
        final AiMealAnalysisResult result = await service.analyzeMealText(
          mealDescription: '1 bowl of oatmeal',
          apiKey: 'AIzaSyTestKeyValue12345',
        );

        expect(calls, equals(3));
        expect(result.usedFallbackModel, isTrue);
        expect(result.items, hasLength(1));
        expect(result.items.first.name, equals('Oatmeal'));

        final AiMealEstimationService rateLimitedService =
            AiMealEstimationService(
          httpClient: MockClient(
            (_) async => http.Response('{"error":{"message":"Quota"}}', 429),
          ),
        );
        await expectLater(
          () => rateLimitedService.analyzeMealText(
            mealDescription: 'Chicken salad',
            apiKey: 'AIzaSyTestKeyValue12345',
          ),
          throwsA(
            isA<AiMealPhotoException>().having(
              (AiMealPhotoException e) => e.type,
              'type',
              AiMealPhotoErrorType.quotaExceeded,
            ),
          ),
        );

        await expectLater(
          () => service.analyzeMealText(
            mealDescription: '   ',
            apiKey: 'AIzaSyTestKeyValue12345',
          ),
          throwsA(
            isA<AiMealPhotoException>().having(
              (AiMealPhotoException e) => e.type,
              'type',
              AiMealPhotoErrorType.emptyResponse,
            ),
          ),
        );
      },
    );
  });

  group('FoodNutritionSource mapping & NutritionSourceBadge', () {
    test('resolves explicit sources, legacy nulls, and AI quick-log units', () {
      expect(
        FoodNutritionSource.resolve(rawSource: 'official'),
        equals(FoodNutritionSource.official),
      );
      expect(
        FoodNutritionSource.resolve(rawSource: 'usda'),
        equals(FoodNutritionSource.usda),
      );
      expect(
        FoodNutritionSource.resolve(rawSource: 'open_food_facts'),
        equals(FoodNutritionSource.openFoodFacts),
      );
      expect(
        FoodNutritionSource.resolve(rawSource: 'user'),
        equals(FoodNutritionSource.user),
      );
      expect(
        FoodNutritionSource.resolve(rawSource: 'ai_estimate'),
        equals(FoodNutritionSource.aiEstimate),
      );
      expect(
        FoodNutritionSource.resolve(rawSource: 'cheflab'),
        equals(FoodNutritionSource.chefLab),
      );
      // Legacy null rows default safely based on isCustom.
      expect(
        FoodNutritionSource.resolve(rawSource: null, isCustom: false),
        equals(FoodNutritionSource.official),
      );
      expect(
        FoodNutritionSource.resolve(rawSource: null, isCustom: true),
        equals(FoodNutritionSource.user),
      );
      // Legacy quick-add AI logs detected from unit label.
      expect(
        FoodNutritionSource.resolve(
          rawSource: null,
          isCustom: true,
          unitLabelEs: '150 g (Texto IA)',
        ),
        equals(FoodNutritionSource.aiEstimate),
      );
    });

    testWidgets('renders localized provenance badges in EN and ES', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Wrap(
              children: <Widget>[
                NutritionSourceBadge(source: FoodNutritionSource.official),
                NutritionSourceBadge(source: FoodNutritionSource.usda),
                NutritionSourceBadge(source: FoodNutritionSource.openFoodFacts),
                NutritionSourceBadge(source: FoodNutritionSource.user),
                NutritionSourceBadge(source: FoodNutritionSource.aiEstimate),
                NutritionSourceBadge(source: FoodNutritionSource.chefLab),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Oficial / Etiqueta'), findsOneWidget);
      expect(find.text('USDA'), findsOneWidget);
      expect(find.text('Open Food Facts'), findsOneWidget);
      expect(find.text('Usuario'), findsOneWidget);
      expect(find.text('Estimación IA'), findsOneWidget);
      expect(find.text('ChefLab'), findsOneWidget);
    });
  });

  group('ChefLabHandoffService', () {
    test('builds cheflab://recipes URI with macro gap and meal parameters', () {
      const MacroGap gap = MacroGap(
        remainingCalories: 540.4,
        remainingProteinGrams: 42.2,
        remainingCarbsGrams: 55.0,
        remainingFatsGrams: 16.8,
      );

      final Uri uri = ChefLabHandoffService.buildRecipesUri(
        gap: gap,
        mealType: MealType.dinner,
      );

      expect(uri.scheme, equals('cheflab'));
      expect(uri.host, equals('recipes'));
      expect(uri.queryParameters['source'], equals('macrolab'));
      expect(uri.queryParameters['returnScheme'], equals('macrolab'));
      expect(uri.queryParameters['calories'], equals('540'));
      expect(uri.queryParameters['protein'], equals('42'));
      expect(uri.queryParameters['carbs'], equals('55'));
      expect(uri.queryParameters['fat'], equals('17'));
      expect(uri.queryParameters['meal'], equals('dinner'));
    });
  });

  group('AiMealPhotoScreen text mode review & save flow', () {
    testWidgets(
      'estimates typed meal via Gemini 3.5 and saves editable items to Drift',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await db.customSelect('SELECT 1').get();
        });
        addTearDown(() async {
          await tester.runAsync(db.close);
        });

        final _FakeSecureKeyStore keyStore = _FakeSecureKeyStore(
          initialKey: 'AIzaSyUnitTestKey12345',
        );
        final AiMealEstimationService mockService = AiMealEstimationService(
          httpClient: MockClient((http.Request request) async {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'candidates': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'content': <String, dynamic>{
                      'parts': <Map<String, dynamic>>[
                        <String, dynamic>{
                          'text': jsonEncode(<String, dynamic>{
                            'items': <Map<String, dynamic>>[
                              <String, dynamic>{
                                'name': 'Grilled Chicken Bowl',
                                'estimated_grams': 320,
                                'calories': 480,
                                'protein_grams': 45,
                                'carbs_grams': 48,
                                'fats_grams': 11,
                                'fiber_grams': 6,
                              },
                            ],
                          }),
                        },
                      ],
                    },
                  },
                ],
              }),
              200,
            );
          }),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
              preferencesStoreProvider.overrideWithValue(
                InMemoryPreferencesStore(),
              ),
              secureKeyStoreProvider.overrideWithValue(keyStore),
              aiMealPhotoServiceProvider.overrideWithValue(mockService),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AiMealPhotoScreen(
                initialMealType: 'lunch',
                initialDateIso: '2026-12-27',
                initialMode: AiMealInputMode.text,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Describe meal (AI)'), findsOneWidget);
        await tester.enterText(
          find.byType(TextField).first,
          'Grilled chicken rice bowl with avocado',
        );
        await tester.tap(find.text('Estimate with AI'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 150));

        expect(find.text('AI Estimate'), findsOneWidget);
        await tester.drag(find.byType(ListView), const Offset(0, -420));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Grilled Chicken Bowl'), findsOneWidget);

        await tester.tap(find.text('Save 1 to diary'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 150));

        final List<DailyLog> savedLogs =
            await tester.runAsync(() => db.select(db.dailyLogs).get()) ??
                <DailyLog>[];
        expect(savedLogs, hasLength(1));
        expect(savedLogs.first.customTitleEn, equals('Grilled Chicken Bowl'));
        expect(savedLogs.first.unitLabelEn, contains('AI Text'));
        expect(savedLogs.first.quickCalories, closeTo(480.0, 0.1));
        expect(savedLogs.first.quickFiber, closeTo(6.0, 0.1));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  });
}
