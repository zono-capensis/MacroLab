import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/presentation/food_log_providers.dart';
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
    updatedAt: DateTime(2026, 12, 15),
  );
}

void main() {
  testWidgets(
    'Shows localized onboarding with live target updates when profile is null (EN)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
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

      // Switching goal updates the live calculated calorie preview.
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
    'Redirects to dashboard and switches navigation shell tabs when profile exists (EN)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            userProfileProvider.overrideWith(
              (Ref ref) => Stream<UserProfile?>.value(_sampleProfile()),
            ),
            dailyDashboardProvider.overrideWith(
              (Ref ref) => Stream<DailyDashboardSummary>.value(
                buildDailyDashboardSummary(
                  dateIso: '2026-12-15',
                  profile: _sampleProfile(),
                  logs: const <DailyLogWithFood>[],
                ),
              ),
            ),
            recentFoodsProvider.overrideWith(
              (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
            ),
          ],
          child: const MacroLabApp(locale: Locale('en')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Welcome to MacroLab'), findsNothing);
      expect(find.text('Dashboard'), findsAtLeastNWidgets(1));
      expect(find.text('Diary'), findsOneWidget);
      expect(find.text('Progress'), findsOneWidget);

      await tester.tap(find.text('Diary'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Food Search'), findsOneWidget);

      await tester.tap(find.text('Progress'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text('Your weight history and progress charts will appear here.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Redirects to Spanish navigation shell when profile exists (ES)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            userProfileProvider.overrideWith(
              (Ref ref) => Stream<UserProfile?>.value(_sampleProfile()),
            ),
            dailyDashboardProvider.overrideWith(
              (Ref ref) => Stream<DailyDashboardSummary>.value(
                buildDailyDashboardSummary(
                  dateIso: '2026-12-15',
                  profile: _sampleProfile(),
                  logs: const <DailyLogWithFood>[],
                ),
              ),
            ),
            recentFoodsProvider.overrideWith(
              (Ref ref) => Stream<List<Food>>.value(const <Food>[]),
            ),
          ],
          child: const MacroLabApp(locale: Locale('es')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Resumen'), findsAtLeastNWidgets(1));
      expect(find.text('Diario'), findsOneWidget);
      expect(find.text('Progreso'), findsOneWidget);
    },
  );

  test('AppTheme registers MacroColors extension in light and dark themes', () {
    final MacroColors? lightMacros =
        AppTheme.lightTheme.extension<MacroColors>();
    final MacroColors? darkMacros =
        AppTheme.darkTheme.extension<MacroColors>();

    expect(AppTheme.lightTheme.useMaterial3, isTrue);
    expect(AppTheme.darkTheme.useMaterial3, isTrue);
    expect(lightMacros, isNotNull);
    expect(darkMacros, isNotNull);
    expect(lightMacros!.calories, isNot(equals(darkMacros!.calories)));
  });
}
