import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/workouts/data/formlab_profile_sync_service.dart';
import 'package:macrolab/features/workouts/domain/formlab_profile_sync.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_profile_sync_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

UserProfile _sampleProfile({
  String goal = 'recomp',
  double currentWeightKg = 78.4,
  double heightCm = 178.0,
}) {
  return UserProfile(
    id: 1,
    age: 29,
    sex: 'male',
    heightCm: heightCm,
    currentWeightKg: currentWeightKg,
    targetWeightKg: 75.0,
    activityLevel: 'moderate',
    goal: goal,
    dailyCalories: 2250.0,
    proteinGrams: 172.0,
    carbsGrams: 240.0,
    fatsGrams: 62.0,
    dailyWaterGoalMl: 2744,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 0.0,
    trainingDayCarbBonusGrams: 0.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime.utc(2026, 12, 23, 14, 0, 0),
  );
}

void main() {
  group('FormLabProfileSync JSON & Deep Link contract', () {
    test('maps every MacroLab goal to exact FormLab goal wire values', () {
      expect(FormLabGoal.fromMacroLabGoal('lose'), FormLabGoal.fatLoss);
      expect(FormLabGoal.fromMacroLabGoal('lose').wireValue, 'fat_loss');

      expect(FormLabGoal.fromMacroLabGoal('recomp'), FormLabGoal.recomposition);
      expect(
        FormLabGoal.fromMacroLabGoal('recomp').wireValue,
        'recomposition',
      );

      expect(FormLabGoal.fromMacroLabGoal('gain'), FormLabGoal.muscleGain);
      expect(FormLabGoal.fromMacroLabGoal('gain').wireValue, 'muscle_gain');

      expect(
        FormLabGoal.fromMacroLabGoal('maintain'),
        FormLabGoal.maintenance,
      );
      expect(
        FormLabGoal.fromMacroLabGoal('maintain').wireValue,
        'maintenance',
      );
    });

    test(
      'serializes full biometric JSON with optional bodyFatPercent and muscleLevel',
      () {
        final DateTime exportedAt = DateTime.utc(2026, 12, 23, 14, 45, 0);
        final FormLabProfileSync payload = FormLabProfileSync.fromUserData(
          profile: _sampleProfile(goal: 'recomp', currentWeightKg: 80.0),
          weightHistory: const <WeightLog>[
            WeightLog(id: 1, logDate: '2026-12-20', weightKg: 79.1),
            WeightLog(id: 2, logDate: '2026-12-23', weightKg: 78.4),
          ],
          measurements: const <BodyMeasurement>[
            BodyMeasurement(
              id: 1,
              logDate: '2026-12-15',
              waistCm: 84.0,
              neckCm: 38.0,
              estimatedBodyFatPct: 16.0,
            ),
            BodyMeasurement(
              id: 2,
              logDate: '2026-12-23',
              waistCm: 82.5,
              neckCm: 38.0,
              estimatedBodyFatPct: 15.2,
            ),
          ],
          muscleLevel: FormLabMuscleLevel.intermediate,
          exportedAt: exportedAt,
        );

        final Map<String, dynamic> json = payload.toJson();
        expect(json['source'], 'macrolab');
        expect(json['schemaVersion'], 1);
        expect(json['bodyWeightKg'], 78.4);
        expect(json['heightCm'], 178.0);
        expect(json['bodyFatPercent'], 15.2);
        expect(json['goal'], 'recomposition');
        expect(json['muscleLevel'], 'intermediate');
        expect(json['updatedAt'], '2026-12-23T14:45:00.000Z');

        // Round-trip pretty JSON decode check.
        final Map<String, dynamic> decoded =
            jsonDecode(payload.toPrettyJson()) as Map<String, dynamic>;
        expect(decoded['bodyWeightKg'], 78.4);
        expect(decoded['goal'], 'recomposition');
      },
    );

    test(
      'omits optional bodyFatPercent and muscleLevel when unset for backwards compatibility',
      () {
        final DateTime exportedAt = DateTime.utc(2026, 12, 23, 14, 45, 0);
        final FormLabProfileSync payload = FormLabProfileSync.fromUserData(
          profile: _sampleProfile(goal: 'lose', currentWeightKg: 76.0),
          exportedAt: exportedAt,
        );

        final Map<String, dynamic> json = payload.toJson();
        expect(json['bodyWeightKg'], 76.0);
        expect(json['heightCm'], 178.0);
        expect(json['goal'], 'fat_loss');
        expect(json['updatedAt'], '2026-12-23T14:45:00.000Z');
        expect(json.containsKey('bodyFatPercent'), isFalse);
        expect(json.containsKey('muscleLevel'), isFalse);
      },
    );

    test(
      'builds valid formlab://profile?... deep link URI with and without optional bf',
      () {
        final DateTime exportedAt = DateTime.utc(2026, 12, 23, 14, 45, 0);

        final FormLabProfileSync withBf = FormLabProfileSync(
          bodyWeightKg: 78.4,
          heightCm: 178.0,
          bodyFatPercent: 15.2,
          goal: FormLabGoal.recomposition,
          muscleLevel: FormLabMuscleLevel.advanced,
          updatedAt: exportedAt,
        );
        final Uri uriWithBf = withBf.toDeepLinkUri();
        expect(uriWithBf.scheme, 'formlab');
        expect(uriWithBf.host, 'profile');
        expect(uriWithBf.queryParameters['weight'], '78.4');
        expect(uriWithBf.queryParameters['height'], '178');
        expect(uriWithBf.queryParameters['bf'], '15.2');
        expect(uriWithBf.queryParameters['goal'], 'recomposition');
        expect(uriWithBf.queryParameters['muscleLevel'], 'advanced');
        expect(
          uriWithBf.queryParameters['updatedAt'],
          '2026-12-23T14:45:00.000Z',
        );

        final FormLabProfileSync withoutBf = FormLabProfileSync(
          bodyWeightKg: 82.0,
          heightCm: 180.0,
          goal: FormLabGoal.muscleGain,
          updatedAt: exportedAt,
        );
        final Uri uriWithoutBf = withoutBf.toDeepLinkUri();
        expect(uriWithoutBf.scheme, 'formlab');
        expect(uriWithoutBf.host, 'profile');
        expect(uriWithoutBf.queryParameters['weight'], '82');
        expect(uriWithoutBf.queryParameters['height'], '180');
        expect(uriWithoutBf.queryParameters.containsKey('bf'), isFalse);
        expect(
          uriWithoutBf.queryParameters.containsKey('muscleLevel'),
          isFalse,
        );
        expect(uriWithoutBf.queryParameters['goal'], 'muscle_gain');
      },
    );
  });

  group('FormLabProfileSyncService & AppPreferences persistence', () {
    test('launches deep link, copies JSON, and persists last sync timestamp',
        () async {
      Uri? launchedUri;
      String? copiedJson;

      final FormLabProfileSyncService service = FormLabProfileSyncService(
        launchUriOverride: (Uri uri) async {
          launchedUri = uri;
          return true;
        },
        copyToClipboardOverride: (String text) async {
          copiedJson = text;
        },
      );

      final FormLabProfileSync payload = FormLabProfileSync.fromUserData(
        profile: _sampleProfile(goal: 'gain', currentWeightKg: 75.5),
        muscleLevel: FormLabMuscleLevel.beginner,
        exportedAt: DateTime.utc(2026, 12, 23, 15, 0, 0),
      );

      expect(await service.openInFormLab(payload), isTrue);
      expect(launchedUri, isNotNull);
      expect(launchedUri!.scheme, 'formlab');
      expect(launchedUri!.queryParameters['goal'], 'muscle_gain');

      final String resultJson = await service.copyProfileJson(payload);
      expect(copiedJson, resultJson);
      expect(copiedJson, contains('"bodyWeightKg": 75.5'));

      // Verify AppPreferences persists lastFormLabProfileSyncIso & muscleLevel.
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferencesStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(appPreferencesProvider.notifier)
          .setFormLabMuscleLevel('intermediate');
      final DateTime syncedAt = DateTime.utc(2026, 12, 23, 15, 5, 0);
      await container
          .read(appPreferencesProvider.notifier)
          .recordFormLabProfileSync(syncedAt);

      final AppPreferences reloaded = await store.load();
      expect(reloaded.formLabMuscleLevel, 'intermediate');
      expect(reloaded.lastFormLabProfileSyncAt, syncedAt);
    });
  });

  group('FormLabProfileSyncSheet UI', () {
    testWidgets(
      'shows friendly fallback when FormLab is not installed and copies JSON cleanly',
      (WidgetTester tester) async {
        String? copiedJson;
        final InMemoryPreferencesStore store = InMemoryPreferencesStore();

        final FormLabProfileSyncService fakeService = FormLabProfileSyncService(
          launchUriOverride: (_) async => false,
          copyToClipboardOverride: (String text) async {
            copiedJson = text;
          },
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              preferencesStoreProvider.overrideWithValue(store),
              formLabProfileSyncServiceProvider.overrideWithValue(fakeService),
            ],
            child: MaterialApp(
              locale: const Locale('es'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: FormLabProfileSyncSheet(
                  profile: _sampleProfile(goal: 'recomp'),
                  measurements: const <BodyMeasurement>[
                    BodyMeasurement(
                      id: 1,
                      logDate: '2026-12-23',
                      waistCm: 82.0,
                      neckCm: 38.0,
                      estimatedBodyFatPct: 14.8,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Enviar perfil a FormLab'), findsOneWidget);
        expect(find.text('78.4 kg'), findsOneWidget);
        expect(find.text('178 cm'), findsOneWidget);
        expect(find.text('14.8%'), findsOneWidget);

        // Select optional training level "Intermedio".
        await tester.tap(find.widgetWithText(ChoiceChip, 'Intermedio'));
        await tester.pump(const Duration(milliseconds: 50));

        // Attempt to open in FormLab (returns false -> fallback notice).
        await tester.tap(find.text('Abrir en FormLab'));
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.text(
            'No se pudo abrir FormLab. Copia el JSON para importarlo manualmente.',
          ),
          findsWidgets,
        );

        // Tap Copy JSON button -> copies payload & records last sync timestamp.
        final Finder copyBtn = find.widgetWithText(
          OutlinedButton,
          'Copiar JSON',
        );
        await tester.ensureVisible(copyBtn);
        await tester.tap(copyBtn);
        await tester.pump(const Duration(milliseconds: 100));

        expect(copiedJson, isNotNull);
        final Map<String, dynamic> decoded =
            jsonDecode(copiedJson!) as Map<String, dynamic>;
        expect(decoded['bodyWeightKg'], 78.4);
        expect(decoded['heightCm'], 178.0);
        expect(decoded['bodyFatPercent'], 14.8);
        expect(decoded['goal'], 'recomposition');
        expect(decoded['muscleLevel'], 'intermediate');
        expect(decoded['updatedAt'], isA<String>());

        final AppPreferences savedPrefs = await store.load();
        expect(savedPrefs.lastFormLabProfileSyncIso, isNotNull);
      },
    );
  });
}
