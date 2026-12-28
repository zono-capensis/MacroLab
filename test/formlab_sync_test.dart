import 'dart:convert';

import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/calorie_and_macros_card.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/workouts/data/formlab_import_service.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_import_sheet.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_workout_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

const String _sampleFormLabJson = '''
{
  "fecha": "2026-12-19",
  "tipoEntreno": "fuerza",
  "duracionMinutos": 55,
  "volumenKg": 4200,
  "caloriasEstimadas": 350,
  "readinessScore": 82
}
''';

UserProfile _profileWithGoal(String goal) {
  return UserProfile(
    id: 1,
    age: 29,
    sex: 'male',
    heightCm: 178.0,
    currentWeightKg: 78.0,
    targetWeightKg: 74.0,
    activityLevel: 'moderate',
    goal: goal,
    dailyCalories: 2100.0,
    proteinGrams: 160.0,
    carbsGrams: 220.0,
    fatsGrams: 60.0,
    dailyWaterGoalMl: 2730,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 0.0,
    trainingDayCarbBonusGrams: 0.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime(2026, 12, 19),
  );
}

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('es')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('FormLabWorkoutSummary JSON parsing & validation', () {
    test('parses canonical FormLab JSON and serializes back accurately', () {
      final FormLabWorkoutSummary summary =
          FormLabWorkoutSummary.parseJsonString(_sampleFormLabJson);

      expect(summary.fecha, '2026-12-19');
      expect(summary.tipoEntreno, 'fuerza');
      expect(summary.duracionMinutos, 55);
      expect(summary.volumenKg, closeTo(4200.0, 0.01));
      expect(summary.caloriasEstimadas, closeTo(350.0, 0.01));
      expect(summary.readinessScore, 82);

      final Map<String, dynamic> serialized = summary.toJson();
      expect(serialized['source'], 'formlab');
      expect(serialized['schemaVersion'], 1);
      expect(serialized['fecha'], '2026-12-19');
      expect(serialized['tipoEntreno'], 'fuerza');
      expect(serialized['duracionMinutos'], 55);
      expect(serialized['volumenKg'], 4200);
      expect(serialized['caloriasEstimadas'], 350);
      expect(serialized['readinessScore'], 82);
    });

    test('parses and validates FormLab v1 contract with source and schemaVersion',
        () {
      const String v1Json = '''
      {
        "source": "formlab",
        "schemaVersion": 1,
        "fecha": "2026-12-19",
        "tipoEntreno": "fuerza",
        "duracionMinutos": 55,
        "volumenKg": 4200,
        "caloriasEstimadas": 350,
        "readinessScore": 82
      }
      ''';

      final FormLabWorkoutSummary summary =
          FormLabWorkoutSummary.parseJsonString(v1Json);

      expect(summary.source, 'formlab');
      expect(summary.schemaVersion, 1);
      expect(summary.fecha, '2026-12-19');
      expect(summary.caloriasEstimadas, closeTo(350.0, 0.01));
      expect(summary.readinessScore, 82);

      // Invalid source or unsupported schemaVersion must be rejected.
      expect(
        () => FormLabWorkoutSummary.parseJsonString(
          '{"source":"other_app","schemaVersion":1,"fecha":"2026-12-19","caloriasEstimadas":350}',
        ),
        throwsA(isA<FormLabFormatException>()),
      );
      expect(
        () => FormLabWorkoutSummary.parseJsonString(
          '{"source":"formlab","schemaVersion":2,"fecha":"2026-12-19","caloriasEstimadas":350}',
        ),
        throwsA(isA<FormLabFormatException>()),
      );
      expect(
        () => FormLabWorkoutSummary.parseJsonString(
          '{"source":"formlab","schemaVersion":"invalid","fecha":"2026-12-19","caloriasEstimadas":350}',
        ),
        throwsA(isA<FormLabFormatException>()),
      );
    });

    test('handles missing optional fields (volumenKg, readinessScore) safely',
        () {
      const String minimalJson = '''
      {
        "fecha": "2026-12-19",
        "tipoEntreno": "cardio",
        "duracionMinutos": "40",
        "caloriasEstimadas": "280,5"
      }
      ''';

      final FormLabWorkoutSummary summary =
          FormLabWorkoutSummary.parseJsonString(minimalJson);

      expect(summary.fecha, '2026-12-19');
      expect(summary.tipoEntreno, 'cardio');
      expect(summary.duracionMinutos, 40);
      expect(summary.volumenKg, isNull);
      expect(summary.caloriasEstimadas, closeTo(280.5, 0.01));
      expect(summary.readinessScore, isNull);
      expect(summary.toJson().containsKey('volumenKg'), isFalse);
      expect(summary.toJson().containsKey('readinessScore'), isFalse);
    });

    test('rejects invalid dates, malformed JSON, or negative calories', () {
      expect(
        () => FormLabWorkoutSummary.parseJsonString('not-json'),
        throwsA(isA<FormLabFormatException>()),
      );
      expect(
        () => FormLabWorkoutSummary.parseJsonString(
          '{"fecha":"2026-02-31","caloriasEstimadas":300}',
        ),
        throwsA(isA<FormLabFormatException>()),
      );
      expect(
        () => FormLabWorkoutSummary.parseJsonString(
          '{"fecha":"2026-12-19","caloriasEstimadas":-50}',
        ),
        throwsA(isA<FormLabFormatException>()),
      );
    });
  });

  group('WorkoutLogDao, Drift v8 deduplication & FormLabImportService', () {
    test('imports from clipboard/JSON once and deduplicates repeat imports',
        () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final FormLabImportService service = FormLabImportService(
        workoutLogDao: db.workoutLogDao,
        readClipboardOverride: () async => _sampleFormLabJson,
      );

      final FormLabImportResult first = await service.importFromClipboard();
      expect(first.importedCount, 1);
      expect(first.duplicateCount, 0);
      expect(first.primaryDateIso, '2026-12-19');

      // Re-importing the exact same workout must be ignored as duplicate.
      final FormLabImportResult second =
          await service.importFromJsonString(_sampleFormLabJson);
      expect(second.importedCount, 0);
      expect(second.duplicateCount, 1);
      expect(second.allDuplicates, isTrue);

      final List<FormLabWorkoutSummary> stored =
          await db.workoutLogDao.getWorkoutsForDate('2026-12-19');
      expect(stored, hasLength(1));
      expect(stored.first.caloriasEstimadas, closeTo(350.0, 0.01));
      expect(stored.first.readinessScore, 82);

      // A distinct workout on the same day should still be allowed.
      final FormLabImportResult third = await service.importFromJsonString(
        '{"fecha":"2026-12-19","tipoEntreno":"cardio","duracionMinutos":25,"caloriasEstimadas":210}',
      );
      expect(third.importedCount, 1);
      final List<FormLabWorkoutSummary> updated =
          await db.workoutLogDao.getWorkoutsForDate('2026-12-19');
      expect(updated, hasLength(2));
    });

    test('parses macrolab://sync?payload=... in both URL-encoded JSON and Base64URL',
        () {
      final String compactJson =
          '{"source":"formlab","schemaVersion":1,"fecha":"2026-12-19","tipoEntreno":"fuerza","duracionMinutos":55,"volumenKg":4200,"caloriasEstimadas":350,"readinessScore":82}';

      final Uri urlEncodedUri = Uri(
        scheme: 'macrolab',
        host: 'sync',
        queryParameters: <String, String>{'payload': compactJson},
      );
      final FormLabWorkoutSummary? parsedPlain =
          DeepLinkService.parseFormLabSyncUri(urlEncodedUri);
      expect(parsedPlain, isNotNull);
      expect(parsedPlain!.source, 'formlab');
      expect(parsedPlain.schemaVersion, 1);
      expect(parsedPlain.fecha, '2026-12-19');
      expect(parsedPlain.caloriasEstimadas, closeTo(350.0, 0.01));
      expect(parsedPlain.readinessScore, 82);

      final String encodedB64 = base64Url.encode(utf8.encode(compactJson));
      final Uri b64Uri = Uri.parse('macrolab://sync?payload=$encodedB64');
      final FormLabWorkoutSummary? parsedB64 =
          DeepLinkService.parseFormLabSyncUri(b64Uri);
      expect(parsedB64, isNotNull);
      expect(parsedB64!.source, 'formlab');
      expect(parsedB64.schemaVersion, 1);
      expect(parsedB64.volumenKg, closeTo(4200.0, 0.01));
      expect(parsedB64.tipoEntreno, 'fuerza');
    });

    testWidgets(
      'GoRouter /sync route parses payload and queues pendingFormLabSyncProvider',
      (WidgetTester tester) async {
        final UserProfile profile = _profileWithGoal('recomp');
        final DailyDashboardSummary emptySummary = buildDailyDashboardSummary(
          dateIso: '2026-12-19',
          profile: profile,
          logs: const <DailyLogWithFood>[],
        );

        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            userProfileProvider.overrideWith(
              (Ref ref) => Stream<UserProfile?>.value(profile),
            ),
            dailyDashboardProvider.overrideWith(
              (Ref ref) => Stream<DailyDashboardSummary>.value(emptySummary),
            ),
            weeklyAdherenceProvider.overrideWith(
              (Ref ref) => Stream<List<DayAdherenceSummary>>.value(
                const <DayAdherenceSummary>[],
              ),
            ),
            supplementsForDateProvider.overrideWith(
              (Ref ref) => Stream<List<SupplementDailyStatus>>.value(
                const <SupplementDailyStatus>[],
              ),
            ),
            adaptiveCoachingProvider.overrideWithValue(null),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) {
                return MaterialApp.router(
                  locale: const Locale('es'),
                  theme: AppTheme.lightTheme,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  routerConfig: ref.watch(appRouterProvider),
                );
              },
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        final String compactJson =
            '{"source":"formlab","schemaVersion":1,"fecha":"2026-12-19","tipoEntreno":"fuerza","duracionMinutos":55,"volumenKg":4200,"caloriasEstimadas":350,"readinessScore":82}';
        final Uri routeUri = Uri(
          path: AppRoutes.sync,
          queryParameters: <String, String>{'payload': compactJson},
        );

        final List<FormLabWorkoutSummary> captured = <FormLabWorkoutSummary>[];
        container.listen<FormLabWorkoutSummary?>(
          pendingFormLabSyncProvider,
          (_, FormLabWorkoutSummary? next) {
            if (next != null) {
              captured.add(next);
            }
          },
        );

        container.read(appRouterProvider).go(routeUri.toString());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(captured, isNotEmpty);
        final FormLabWorkoutSummary queued = captured.first;
        expect(queued.source, 'formlab');
        expect(queued.schemaVersion, 1);
        expect(queued.fecha, '2026-12-19');
        expect(queued.caloriasEstimadas, closeTo(350.0, 0.01));
        // DashboardScreen consumes the pending payload into a confirmation
        // dialog so external deep links never save silently.
        expect(find.text('Confirmar acción externa'), findsOneWidget);
      },
    );

    test('HealthConnectMapper maps FormLab workout types cleanly', () {
      expect(
        HealthConnectMapper.toHealthWorkoutActivityType('fuerza').name,
        'STRENGTH_TRAINING',
      );
      expect(
        HealthConnectMapper.toHealthWorkoutActivityType('cardio').name,
        'RUNNING',
      );
    });
  });

  group('Calorie budget impact & Dashboard UI widgets', () {
    test('adjusts daily calorie budget conservatively for recomp/lose vs gain',
        () {
      final FormLabWorkoutSummary workout =
          FormLabWorkoutSummary.parseJsonString(_sampleFormLabJson);

      final DailyDashboardSummary recompSummary = buildDailyDashboardSummary(
        dateIso: '2026-12-19',
        profile: _profileWithGoal('recomp'),
        logs: const <DailyLogWithFood>[],
        workouts: <FormLabWorkoutSummary>[workout],
      );
      // 50% of 350 kcal = +175 kcal added to base 2100 kcal -> 2275 kcal
      expect(recompSummary.workoutBurnedCalories, closeTo(350.0, 0.01));
      expect(recompSummary.workoutBudgetBonusCalories, closeTo(175.0, 0.01));
      expect(recompSummary.effectiveTargetCalories, closeTo(2275.0, 0.01));
      expect(recompSummary.latestReadinessScore, 82);
      expect(recompSummary.workoutBudgetImpact!.goal, FitnessGoal.recomp);

      final DailyDashboardSummary gainSummary = buildDailyDashboardSummary(
        dateIso: '2026-12-19',
        profile: _profileWithGoal('gain'),
        logs: const <DailyLogWithFood>[],
        workouts: <FormLabWorkoutSummary>[workout],
      );
      // 100% of 350 kcal = +350 kcal added -> 2450 kcal
      expect(gainSummary.workoutBudgetBonusCalories, closeTo(350.0, 0.01));
      expect(gainSummary.effectiveTargetCalories, closeTo(2450.0, 0.01));
    });

    testWidgets(
      'CalorieAndMacrosCard and FormLabWorkoutCard display training burn, adjusted budget, and Readiness badge',
      (WidgetTester tester) async {
        final FormLabWorkoutSummary workout = FormLabWorkoutSummary(
          id: 7,
          fecha: '2026-12-19',
          tipoEntreno: 'fuerza',
          duracionMinutos: 55,
          volumenKg: 4200,
          caloriasEstimadas: 350,
          readinessScore: 82,
        );
        final DailyDashboardSummary summary = buildDailyDashboardSummary(
          dateIso: '2026-12-19',
          profile: _profileWithGoal('recomp'),
          logs: const <DailyLogWithFood>[],
          workouts: <FormLabWorkoutSummary>[workout],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  CalorieAndMacrosCard(summary: summary),
                  FormLabWorkoutCard(
                    workouts: summary.workouts,
                    onImportTap: () {},
                    onDeleteWorkout: (_) async {},
                  ),
                ],
              ),
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Presupuesto ajustado'), findsOneWidget);
        expect(find.text('2275 kcal'), findsOneWidget);
        expect(find.text('Gasto entreno: -350 kcal'), findsWidgets);
        expect(find.text('Readiness 82'), findsWidgets);
        expect(find.text('Entrenamiento FormLab'), findsOneWidget);
        expect(find.text('Vol. 4200 kg'), findsOneWidget);
      },
    );

    testWidgets(
      'FormLabImportSheet pastes clipboard JSON, renders preview, and imports',
      (WidgetTester tester) async {
        String? importedRaw;
        await tester.pumpWidget(
          _wrapWithApp(
            FormLabImportSheet(
              readClipboardOverride: () async => _sampleFormLabJson,
              onImportJson: (String raw) async {
                importedRaw = raw;
                return FormLabImportResult(
                  imported: <FormLabWorkoutSummary>[
                    FormLabWorkoutSummary.parseJsonString(raw),
                  ],
                  duplicates: const <FormLabWorkoutSummary>[],
                );
              },
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.text('Pegar del portapapeles'));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('2026-12-19 · fuerza'), findsOneWidget);
        expect(find.text('Readiness 82'), findsOneWidget);
        expect(find.text('350 kcal'), findsOneWidget);

        await tester.tap(find.text('Importar entrenamiento'));
        await tester.pump(const Duration(milliseconds: 100));

        expect(importedRaw, isNotNull);
        expect(importedRaw, contains('"caloriasEstimadas": 350'));
      },
    );
  });
}
