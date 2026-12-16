import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart' as hc;
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/services/biometric_lock_service.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/progress/data/pdf_report_generator.dart';
import 'package:macrolab/features/progress/domain/adherence_analytics.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

UserProfile _sampleProfile() {
  return UserProfile(
    id: 1,
    age: 29,
    sex: 'male',
    heightCm: 178.0,
    currentWeightKg: 79.5,
    targetWeightKg: 75.0,
    activityLevel: 'moderate',
    goal: 'recomp',
    dailyCalories: 2250.0,
    proteinGrams: 175.0,
    carbsGrams: 245.0,
    fatsGrams: 62.0,
    dailyWaterGoalMl: 2800,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 200.0,
    trainingDayCarbBonusGrams: 50.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime(2026, 12, 15),
  );
}

void main() {
  group('Phase 14 — PdfReportGenerator', () {
    test(
      'generates valid 1-page PDF bytes in EN and ES and writes to file cleanly',
      () async {
        final UserProfile profile = _sampleProfile();
        final List<WeightLog> weights = <WeightLog>[
          const WeightLog(id: 1, logDate: '2026-12-01', weightKg: 80.5),
          const WeightLog(id: 2, logDate: '2026-12-08', weightKg: 80.0),
          const WeightLog(id: 3, logDate: '2026-12-15', weightKg: 79.5),
        ];
        final List<BodyMeasurement> measurements = <BodyMeasurement>[
          const BodyMeasurement(
            id: 1,
            logDate: '2026-12-15',
            waistCm: 85.0,
            neckCm: 39.0,
            estimatedBodyFatPct: 15.8,
          ),
        ];
        final AdherenceAnalyticsReport analytics =
            AdherenceAnalyticsEngine.compute(
          logs: const [],
          referenceToday: DateTime(2026, 12, 15),
        );
        final GoalProjectionResult projection =
            PredictiveAnalyticsEngine.projectGoalDate(
          profile: profile,
          weightHistory: weights,
          referenceToday: DateTime(2026, 12, 15),
        );

        final Uint8List esBytes = await PdfReportGenerator.generateReportBytes(
          profile: profile,
          analytics: analytics,
          weightHistory: weights,
          measurements: measurements,
          projection: projection,
          languageCode: 'es',
          generatedAt: DateTime(2026, 12, 15),
        );
        expect(esBytes.length, greaterThan(500));
        // Standard PDF magic header "%PDF-"
        expect(String.fromCharCodes(esBytes.sublist(0, 5)), equals('%PDF-'));

        final Uint8List enBytes = await PdfReportGenerator.generateReportBytes(
          profile: profile,
          analytics: analytics,
          weightHistory: weights,
          measurements: measurements,
          projection: projection,
          languageCode: 'en',
          generatedAt: DateTime(2026, 12, 15),
        );
        expect(enBytes.length, greaterThan(500));
        expect(String.fromCharCodes(enBytes.sublist(0, 5)), equals('%PDF-'));

        final Directory tempDir =
            await Directory.systemTemp.createTemp('macrolab_pdf_test_');
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });
        final File saved = await PdfReportGenerator.saveReportToFile(
          esBytes,
          directory: tempDir,
        );
        expect(await saved.exists(), isTrue);
        expect(await saved.length(), equals(esBytes.length));
      },
    );
  });

  group('Phase 14 — HealthConnectMapper & Preferences', () {
    test('maps MacroLab meals, hydration ml->L, and sodium mg->g accurately', () {
      expect(
        HealthConnectMapper.toHealthMealType(MealType.breakfast),
        equals(hc.MealType.BREAKFAST),
      );
      expect(
        HealthConnectMapper.toHealthMealType(MealType.lunch),
        equals(hc.MealType.LUNCH),
      );
      expect(
        HealthConnectMapper.toHealthMealType(MealType.dinner),
        equals(hc.MealType.DINNER),
      );
      expect(
        HealthConnectMapper.toHealthMealType(MealType.snack),
        equals(hc.MealType.SNACK),
      );

      expect(HealthConnectMapper.mlToLiters(250), closeTo(0.25, 0.0001));
      expect(HealthConnectMapper.mlToLiters(1500), closeTo(1.5, 0.0001));
      expect(HealthConnectMapper.mlToLiters(0), equals(0.0));

      final HealthNutritionPayload payload =
          HealthConnectMapper.buildNutritionPayload(
        name: 'Almuerzo',
        mealType: MealType.lunch,
        totals: const MacroTotals(
          calories: 650.0,
          proteinGrams: 48.0,
          carbsGrams: 70.0,
          fatsGrams: 18.0,
          fiberGrams: 8.0,
          sodiumMg: 750.0,
          sugarGrams: 6.0,
          saturatedFatGrams: 4.5,
        ),
      );
      expect(payload.mealType, equals(hc.MealType.LUNCH));
      expect(payload.calories, equals(650.0));
      expect(payload.sodiumGrams, closeTo(0.75, 0.0001));
    });

    test('persists healthConnectEnabled and biometricLockEnabled in AppPreferences',
        () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferencesStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      final AppPreferencesNotifier notifier =
          container.read(appPreferencesProvider.notifier);
      await notifier.setHealthConnectEnabled(true);
      await notifier.setBiometricLockEnabled(true);

      final AppPreferences persisted = await store.load();
      expect(persisted.healthConnectEnabled, isTrue);
      expect(persisted.biometricLockEnabled, isTrue);

      final AppPreferences roundTrip =
          AppPreferences.fromJson(persisted.toJson());
      expect(roundTrip.healthConnectEnabled, isTrue);
      expect(roundTrip.biometricLockEnabled, isTrue);
    });
  });

  group('Phase 14 — BiometricLockGate widget', () {
    testWidgets('locks content when enabled and unlocks after auth succeeds',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BiometricLockGate(
              enabled: true,
              onAuthenticateOverride: () async => true,
              child: const Scaffold(
                body: Center(child: Text('Contenido privado')),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('MacroLab está bloqueado'), findsOneWidget);
      expect(find.text('Desbloquear con biometría'), findsOneWidget);

      await tester.tap(find.text('Desbloquear con biometría'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('MacroLab está bloqueado'), findsNothing);
      expect(find.text('Contenido privado'), findsOneWidget);
    });
  });
}
