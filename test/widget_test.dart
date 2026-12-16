import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/main.dart';

void main() {
  testWidgets('Onboarding transitions into main navigation shell (EN)', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MacroLabApp(locale: Locale('en')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to MacroLab'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsAtLeastNWidgets(1));
    expect(find.text('Diary'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);

    await tester.tap(find.text('Diary'));
    await tester.pumpAndSettle();
    expect(find.text('Food Search'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(
      find.text('Your weight history and progress charts will appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('Spanish localization renders localized onboarding and tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MacroLabApp(locale: Locale('es')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido a MacroLab'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);

    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();

    expect(find.text('Resumen'), findsAtLeastNWidgets(1));
    expect(find.text('Diario'), findsOneWidget);
    expect(find.text('Progreso'), findsOneWidget);
  });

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
