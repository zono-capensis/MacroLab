import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/ai_credentials_store.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/presentation/food_log_providers.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/progress/presentation/progress_screen.dart';
import 'package:macrolab/features/progress/presentation/settings_screen.dart';
import 'package:macrolab/main.dart';

UserProfile _sampleProfile() {
  return UserProfile(
    id: 1,
    age: 30,
    sex: 'male',
    heightCm: 180.0,
    currentWeightKg: 80.0,
    targetWeightKg: 75.0,
    activityLevel: 'moderate',
    goal: 'lose',
    dailyCalories: 2259.0,
    proteinGrams: 160.0,
    carbsGrams: 263.5,
    fatsGrams: 62.75,
    dailyWaterGoalMl: 2800,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 0.0,
    trainingDayCarbBonusGrams: 0.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime(2026, 12, 15),
  );
}

List<Override> _authenticatedOverrides(UserProfile profile) {
  return <Override>[
    preferencesStoreProvider.overrideWithValue(InMemoryPreferencesStore()),
    secureKeyStoreProvider.overrideWithValue(InMemorySecureKeyStore()),
    userProfileProvider.overrideWith(
      (Ref ref) => Stream<UserProfile?>.value(profile),
    ),
    dailyDashboardProvider.overrideWith(
      (Ref ref) => Stream<DailyDashboardSummary>.value(
        buildDailyDashboardSummary(
          dateIso: '2026-12-15',
          profile: profile,
          logs: const <DailyLogWithFood>[],
        ),
      ),
    ),
    recentFoodsProvider.overrideWith(
      (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
    ),
    frequentFoodsProvider.overrideWith(
      (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
    ),
    customFoodsProvider.overrideWith(
      (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
    ),
    recipesProvider.overrideWith(
      (Ref ref) => Stream<List<RecipeWithItems>>.value(const <RecipeWithItems>[]),
    ),
    weightHistoryProvider.overrideWith(
      (Ref ref) => Stream<List<WeightLog>>.value(const <WeightLog>[]),
    ),
    waterLogsForDateProvider.overrideWith(
      (Ref ref) => Stream<List<WaterLog>>.value(const <WaterLog>[]),
    ),
    supplementsForDateProvider.overrideWith(
      (Ref ref) => Stream<List<SupplementDailyStatus>>.value(
        const <SupplementDailyStatus>[],
      ),
    ),
    bodyMeasurementsProvider.overrideWith(
      (Ref ref) => Stream<List<BodyMeasurement>>.value(
        const <BodyMeasurement>[],
      ),
    ),
    biomarkersProvider.overrideWith(
      (Ref ref) => Stream<List<Biomarker>>.value(const <Biomarker>[]),
    ),
    last30DaysLogsProvider.overrideWith(
      (Ref ref) => Stream<List<DailyLogWithFood>>.value(
        const <DailyLogWithFood>[],
      ),
    ),
    mealGoalsProvider.overrideWith(
      (Ref ref) => Stream<Map<MealType, MealGoalTarget>>.value(
        const <MealType, MealGoalTarget>{},
      ),
    ),
    topContributorsProvider.overrideWith(
      (Ref ref) => Stream<TopNutrientContributorsReport>.value(
        const TopNutrientContributorsReport(
          nutrient: ContributorNutrient.protein,
          windowDays: 7,
          totalAmount: 0,
          items: <NutrientContributorItem>[],
        ),
      ),
    ),
    weeklyAdherenceProvider.overrideWith(
      (Ref ref) => Stream<List<DayAdherenceSummary>>.value(
        buildWeeklyAdherence(
          weekStartMonday: DateTime(2026, 12, 14),
          profile: profile,
          logs: const <DailyLogWithFood>[],
        ),
      ),
    ),
  ];
}

void main() {
  testWidgets(
    'Shows localized onboarding with live target updates when profile is null (EN)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            preferencesStoreProvider.overrideWithValue(
              InMemoryPreferencesStore(),
            ),
            userProfileProvider.overrideWith(
              (Ref ref) => Stream<UserProfile?>.value(null),
            ),
          ],
          child: const MacroLabApp(locale: Locale('en')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Welcome to MacroLab'), findsOneWidget);
      expect(find.text('Daily calorie target'), findsOneWidget);
      expect(find.text('Recommended macros'), findsOneWidget);
      expect(find.text('Save & Continue'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.ensureVisible(find.text('Lose weight'));
      await tester.tap(find.text('Lose weight'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Daily calorie target'), findsOneWidget);
    },
  );

  testWidgets(
    'Shows localized onboarding in Spanish when profile is null (ES)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            preferencesStoreProvider.overrideWithValue(
              InMemoryPreferencesStore(),
            ),
            userProfileProvider.overrideWith(
              (Ref ref) => Stream<UserProfile?>.value(null),
            ),
          ],
          child: const MacroLabApp(locale: Locale('es')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Bienvenido a MacroLab'), findsOneWidget);
      expect(find.text('Objetivo calórico diario'), findsOneWidget);
      expect(find.text('Macros recomendados'), findsOneWidget);
      expect(find.text('Guardar y continuar'), findsOneWidget);
    },
  );

  testWidgets(
    'Redirects to dashboard and switches all four navigation shell tabs (EN)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: _authenticatedOverrides(_sampleProfile()),
          child: const MacroLabApp(locale: Locale('en')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Welcome to MacroLab'), findsNothing);
      expect(find.text('Today'), findsAtLeastNWidgets(1));
      expect(find.text('Log'), findsOneWidget);
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.text('Log'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Log')),
        findsOneWidget,
      );
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('Frequent'), findsOneWidget);
      expect(find.text('My Foods'), findsOneWidget);
      expect(find.text('My Meals'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Progress'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Log weight'), findsOneWidget);
      final Finder progressScrollable = find
          .descendant(
            of: find.byType(ProgressScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Weight history'),
        200,
        scrollable: progressScrollable,
      );
      expect(find.text('Weight history'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Settings'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Profile & Goals'), findsOneWidget);
      expect(find.text('Per-meal goals'), findsOneWidget);
      final Finder settingsScrollable = find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Intermittent Fasting'),
        120,
        scrollable: settingsScrollable,
      );
      expect(find.text('Intermittent Fasting'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Appearance & Language'),
        120,
        scrollable: settingsScrollable,
      );
      expect(find.text('Appearance & Language'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Backup & Restore'),
        200,
        scrollable: settingsScrollable,
      );
      expect(find.text('Backup & Restore'), findsOneWidget);
    },
  );

  testWidgets(
    'Redirects to Spanish navigation shell when profile exists (ES)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: _authenticatedOverrides(_sampleProfile()),
          child: const MacroLabApp(locale: Locale('es')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Hoy'), findsAtLeastNWidgets(1));
      expect(find.text('Registro'), findsOneWidget);
      expect(find.text('Progreso'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);
    },
  );

  test('AppTheme registers Fitia palettes and MacroColors in light and dark themes', () {
    final MacroColors? lightMacros =
        AppTheme.lightTheme.extension<MacroColors>();
    final MacroColors? darkMacros =
        AppTheme.darkTheme.extension<MacroColors>();

    expect(AppTheme.lightTheme.useMaterial3, isTrue);
    expect(AppTheme.darkTheme.useMaterial3, isTrue);
    expect(
      AppTheme.darkTheme.scaffoldBackgroundColor,
      equals(const Color(0xFF0F1115)),
    );
    expect(
      AppTheme.lightTheme.scaffoldBackgroundColor,
      equals(const Color(0xFFF6F7F9)),
    );
    expect(lightMacros, isNotNull);
    expect(darkMacros, isNotNull);
    expect(darkMacros!.calories, equals(const Color(0xFF10B981)));
    expect(darkMacros.protein, equals(const Color(0xFF3B82F6)));
    expect(darkMacros.carbs, equals(const Color(0xFFF59E0B)));
    expect(darkMacros.fats, equals(const Color(0xFFA855F7)));
    expect(darkMacros.excess, equals(const Color(0xFFEF4444)));
    expect(lightMacros!.calories, isNot(equals(darkMacros.calories)));
  });
}
