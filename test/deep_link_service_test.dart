import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/presentation/create_food_screen.dart';
import 'package:macrolab/l10n/app_localizations.dart';

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('es')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  group('DeepLinkService.parseAddFoodUri', () {
    test('parses complete ChefLab URI with URL-decoded strings and weight', () {
      final Uri uri = Uri.parse(
        'macrolab://add-food?name=Ajiaco%20Santafere%C3%B1o&calories=420&protein=28&carbs=45&fat=12&serving=1%20porcion&weight=350',
      );

      final DeepLinkFoodPayload? payload = DeepLinkService.parseAddFoodUri(uri);

      expect(payload, isNotNull);
      expect(payload!.name, 'Ajiaco Santafereño');
      expect(payload.calories, closeTo(420.0, 0.001));
      expect(payload.protein, closeTo(28.0, 0.001));
      expect(payload.carbs, closeTo(45.0, 0.001));
      expect(payload.fat, closeTo(12.0, 0.001));
      expect(payload.serving, '1 porcion');
      expect(payload.weight, closeTo(350.0, 0.001));
      expect(payload.category, 'complete_meals');
    });

    test('handles comma decimals, missing parameters, and malformed numbers safely',
        () {
      final Uri uri = Uri.parse(
        'macrolab://add-food?name=Arepas&calories=bad&protein=12,5&carbs=-5&fat=3,25&weight=0',
      );

      final DeepLinkFoodPayload? payload = DeepLinkService.parseAddFoodUri(uri);

      expect(payload, isNotNull);
      expect(payload!.name, 'Arepas');
      expect(payload.calories, 0.0);
      expect(payload.protein, closeTo(12.5, 0.001));
      expect(payload.carbs, 0.0);
      expect(payload.fat, closeTo(3.25, 0.001));
      expect(payload.serving, '100 g');
      expect(payload.weight, isNull);
    });

    test('returns null for unrelated schemes or hosts', () {
      expect(
        DeepLinkService.parseAddFoodUri(Uri.parse('https://example.com/add-food')),
        isNull,
      );
      expect(
        DeepLinkService.parseAddFoodUri(Uri.parse('macrolab://other-route')),
        isNull,
      );
    });
  });

  group('DeepLinkService lifecycle & deduplication', () {
    test(
      'handles initial link once, ignores immediate duplicate stream echo, and receives later warm links',
      () async {
        final StreamController<Uri> controller = StreamController<Uri>();
        addTearDown(controller.close);

        DateTime fakeNow = DateTime(2026, 12, 17, 12, 0, 0);
        final Uri initialUri = Uri.parse(
          'macrolab://add-food?name=Ajiaco&calories=420&protein=28&carbs=45&fat=12&serving=1%20porcion&weight=350',
        );

        final DeepLinkService service = DeepLinkService(
          getInitialLinkOverride: () async => initialUri,
          uriLinkStreamOverride: controller.stream,
          nowProvider: () => fakeNow,
        );
        addTearDown(service.dispose);

        final List<DeepLinkFoodPayload> received = <DeepLinkFoodPayload>[];
        await service.start(received.add);
        // Calling start() again (e.g. on widget rebuild) must not re-fire initialLink.
        await service.start(received.add);

        // Immediate duplicate echo on uriLinkStream must be ignored.
        controller.add(initialUri);
        await Future<void>.delayed(Duration.zero);

        expect(received, hasLength(1));
        expect(received.first.name, 'Ajiaco');

        // A later warm link while app is open must be delivered.
        fakeNow = fakeNow.add(const Duration(seconds: 5));
        controller.add(
          Uri.parse(
            'macrolab://add-food?name=Bandeja&calories=650&protein=35&carbs=60&fat=25&serving=1%20plato&weight=450',
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(received, hasLength(2));
        expect(received.last.name, 'Bandeja');
        expect(received.last.weight, closeTo(450.0, 0.001));
      },
    );
  });

  group('CreateFoodScreen deep-link prefill & meal logging', () {
    testWidgets(
      'prefills ChefLab payload, lets user pick meal, normalizes per 100 g, and logs serving',
      (WidgetTester tester) async {
        final DeepLinkFoodPayload payload = DeepLinkService.parseAddFoodUri(
          Uri.parse(
            'macrolab://add-food?name=Ajiaco&calories=420&protein=28&carbs=45&fat=12&serving=1%20porcion&weight=350',
          ),
        )!;

        FoodsCompanion? savedFood;
        List<FoodUnitsCompanion>? savedUnits;
        DailyLogsCompanion? loggedEntry;

        await tester.pumpWidget(
          _wrapWithApp(
            CreateFoodScreen(
              initialDeepLink: payload,
              onCreateFood: ({
                required FoodsCompanion food,
                required List<FoodUnitsCompanion> units,
              }) async {
                savedFood = food;
                savedUnits = units;
                return 99;
              },
              onLogToMeal: (DailyLogsCompanion entry) async {
                loggedEntry = entry;
              },
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Importar desde ChefLab'), findsOneWidget);
        expect(find.text('Comidas completas'), findsOneWidget);
        expect(find.text('Ajiaco'), findsWidgets);
        expect(find.text('420'), findsOneWidget);
        expect(find.text('350'), findsWidgets);

        // Select "Almuerzo" meal chip.
        final Finder lunchChip = find.widgetWithText(ChoiceChip, 'Almuerzo');
        expect(lunchChip, findsOneWidget);
        await tester.tap(lunchChip);
        await tester.pump(const Duration(milliseconds: 50));

        // Submit the form.
        final Finder submitBtn = find.widgetWithText(
          FilledButton,
          'Agregar a comida',
        );
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pump(const Duration(milliseconds: 100));

        expect(savedFood, isNotNull);
        expect(savedFood!.category.value, 'complete_meals');
        // 420 kcal per 350 g -> 120 kcal per 100 g.
        expect(savedFood!.caloriesPer100g.value, closeTo(120.0, 0.01));
        expect(savedFood!.proteinPer100g.value, closeTo(8.0, 0.01));
        expect(savedUnits, isNotNull);
        expect(savedUnits!, hasLength(1));
        expect(savedUnits!.first.unitNameEs.value, '1 porcion');
        expect(savedUnits!.first.gramsEquivalent.value, closeTo(350.0, 0.01));

        expect(loggedEntry, isNotNull);
        expect(loggedEntry!.foodId.value, 99);
        expect(loggedEntry!.mealType.value, 'lunch');
        expect(loggedEntry!.quantity.value, closeTo(1.0, 0.001));
        expect(loggedEntry!.totalGrams.value, closeTo(350.0, 0.01));
        expect(loggedEntry!.unitLabelEs.value, '1 porcion');
      },
    );
  });
}
