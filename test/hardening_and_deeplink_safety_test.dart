import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/services/wear_os_bridge_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_screen.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/l10n/app_localizations.dart';

UserProfile _testProfile() {
  return UserProfile(
    id: 1,
    age: 30,
    sex: 'male',
    heightCm: 180.0,
    currentWeightKg: 80.0,
    targetWeightKg: 75.0,
    activityLevel: 'moderate',
    goal: 'lose',
    dailyCalories: 2200.0,
    proteinGrams: 160.0,
    carbsGrams: 230.0,
    fatsGrams: 65.0,
    dailyWaterGoalMl: 2800,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 0.0,
    trainingDayCarbBonusGrams: 0.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime(2026, 12, 20),
  );
}

void main() {
  group('AppLogger redaction & diagnostics', () {
    test('redacts Gemini API keys, header keys, and bearer tokens before emitting', () {
      final List<String> captured = <String>[];
      AppLogger.setTestSink(captured.add);
      addTearDown(() => AppLogger.setTestSink(null));

      AppLogger.error(
        'TestScope',
        Exception(
          'Failed with key AIzaSyD1234567890ABCDEF and '
          'x-goog-api-key: secret123 and api_key=my_usda_secret '
          'and Bearer eyJhbGciOiJIUzI1NiJ9.token',
        ),
        StackTrace.current,
        'Network failure',
      );

      expect(captured, hasLength(1));
      final String line = captured.first;
      expect(line, contains('[MacroLab][ERROR][TestScope]'));
      expect(line, isNot(contains('AIzaSyD1234567890ABCDEF')));
      expect(line, isNot(contains('secret123')));
      expect(line, isNot(contains('my_usda_secret')));
      expect(line, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(line, contains('[REDACTED_API_KEY]'));
      expect(line, contains('[REDACTED]'));
    });
  });

  group('Deep link consent & Undo hardening', () {
    test(
      'external quick-log URIs never allow silent autoSave even with spoofed source=widget|shortcut|wearos',
      () {
        for (final String uriStr in <String>[
          'macrolab://quick-log?action=calories&calories=500&autoSave=true',
          'macrolab://quick-log?action=calories&calories=250&autoSave=true&source=widget',
          'macrolab://quick-log?action=calories&calories=250&autoSave=true&source=shortcut',
          'macrolab://quick-log?action=calories&calories=250&autoSave=true&source=wearos',
          'macrolab://quick-log?action=water&ml=500&autoSave=true&source=widget',
          'macrolab://quick-log?action=water&ml=500&autoSave=true&source=shortcut',
          'macrolab://quick-log?action=water&ml=500&autoSave=true&source=wearos',
        ]) {
          final DeepLinkQuickLogPayload? parsed =
              DeepLinkService.parseQuickLogUri(Uri.parse(uriStr));
          expect(parsed, isNotNull, reason: 'Failed to parse $uriStr');
          expect(
            parsed!.isInternalNativeChannel,
            isFalse,
            reason: 'External URI must not be trusted: $uriStr',
          );
          expect(
            parsed.isTrustedLocalSource,
            isFalse,
            reason: 'Spoofed source must not bypass confirmation: $uriStr',
          );
          expect(
            parsed.allowImmediateAutoSave,
            isFalse,
            reason: 'External URI must never silently auto-save: $uriStr',
          );
        }

        // Only non-exported internal native channel events (Wear OS bridge)
        // are marked as trusted internal native channel actions.
        final DeepLinkQuickLogPayload? internalWear =
            WearOsBridgeService.parseWearActionMap(<String, Object>{
          'action': 'quick_calories',
          'calories': 250,
          'autoSave': true,
        });
        expect(internalWear, isNotNull);
        expect(internalWear!.isInternalNativeChannel, isTrue);
        expect(internalWear.isTrustedLocalSource, isTrue);
        expect(internalWear.allowImmediateAutoSave, isTrue);
      },
    );

    testWidgets(
      'external water deep link requires confirmation dialog and supports Undo SnackBar',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await db.customSelect('SELECT 1').get();
        });
        addTearDown(() async {
          await tester.runAsync(db.close);
        });

        final UserProfile profile = _testProfile();
        final String todayIso = formatIsoDate(DateTime.now());

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
              preferencesStoreProvider.overrideWithValue(
                InMemoryPreferencesStore(),
              ),
              userProfileProvider.overrideWith(
                (Ref ref) => Stream<UserProfile?>.value(profile),
              ),
              dailyDashboardProvider.overrideWith(
                (Ref ref) => Stream<DailyDashboardSummary>.value(
                  buildDailyDashboardSummary(
                    dateIso: todayIso,
                    profile: profile,
                    logs: const <DailyLogWithFood>[],
                  ),
                ),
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
              mealGoalsProvider.overrideWith(
                (Ref ref) => Stream<Map<MealType, MealGoalTarget>>.value(
                  const <MealType, MealGoalTarget>{},
                ),
              ),
              weightHistoryProvider.overrideWith(
                (Ref ref) => Stream<List<WeightLog>>.value(const <WeightLog>[]),
              ),
              last30DaysLogsProvider.overrideWith(
                (Ref ref) => Stream<List<DailyLogWithFood>>.value(
                  const <DailyLogWithFood>[],
                ),
              ),
              pendingQuickLogProvider.overrideWith(
                (Ref ref) => DeepLinkService.parseQuickLogUri(
                  Uri.parse(
                    'macrolab://quick-log?action=water&ml=500&source=widget',
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const DashboardScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 150));

        // 1. Confirmation dialog must appear and nothing is persisted yet.
        expect(find.text('Confirm external action'), findsOneWidget);
        final List<WaterLog> beforeConfirm =
            await tester.runAsync(() => db.select(db.waterLogs).get()) ??
                <WaterLog>[];
        expect(beforeConfirm, isEmpty);

        // 2. Confirming inserts the 500 ml water log and displays an Undo SnackBar.
        await tester.tap(find.text('Confirm'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        // Pump twice so the SnackBar finishes its slide-up entrance animation
        // and becomes hit-testable inside the viewport.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final List<WaterLog> afterConfirm =
            await tester.runAsync(() => db.select(db.waterLogs).get()) ??
                <WaterLog>[];
        expect(afterConfirm, hasLength(1));
        expect(afterConfirm.first.amountMl, equals(500));
        expect(find.text('Undo'), findsOneWidget);

        // 3. Tapping Undo reverts the inserted water log cleanly.
        await tester.tap(find.text('Undo'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pump(const Duration(milliseconds: 150));

        final List<WaterLog> afterUndo =
            await tester.runAsync(() => db.select(db.waterLogs).get()) ??
                <WaterLog>[];
        expect(afterUndo, isEmpty);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  });
}
