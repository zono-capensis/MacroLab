import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_seeder.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/presentation/widgets/nutrition_source_badge.dart';
import 'package:macrolab/features/settings/presentation/widgets/about_and_attributions_section.dart';
import 'package:macrolab/l10n/app_localizations.dart';

void main() {
  group('ICBF TCAC JSON integrity (assets/data/icbf_tcac.json)', () {
    test(
      'parses all 773 ICBF TCAC foods across 16 groups without corrupted values',
      () async {
        final File assetFile = File(DatabaseSeeder.icbfAssetPath);
        expect(await assetFile.exists(), isTrue);

        final String rawJson = await assetFile.readAsString();
        final List<IcbfFoodItem> items = DatabaseSeeder.parseIcbfJson(rawJson);

        expect(items.length, equals(773));

        final Set<String> seenCodes = <String>{};
        final Set<String> seenGroups = <String>{};
        final Map<String, IcbfFoodItem> byCode = <String, IcbfFoodItem>{};

        for (final IcbfFoodItem item in items) {
          expect(
            seenCodes.add(item.code),
            isTrue,
            reason: 'Duplicate ICBF code ${item.code}',
          );
          seenGroups.add(item.icbfGroup);
          byCode[item.code] = item;

          expect(item.nameEs.trim(), isNotEmpty);
          expect(item.nameEn.trim(), isNotEmpty);
          expect(
            item.source,
            equals(FoodNutritionSource.icbfOfficial.storageValue),
          );

          // Valid non-negative, non-corrupted nutritional bounds per 100 g.
          expect(item.caloriesPer100g, inInclusiveRange(0.0, 950.0));
          expect(item.proteinPer100g, inInclusiveRange(0.0, 100.0));
          expect(item.carbsPer100g, inInclusiveRange(0.0, 100.0));
          expect(item.fatsPer100g, inInclusiveRange(0.0, 100.0));

          if (item.fiberPer100g != null) {
            expect(item.fiberPer100g, inInclusiveRange(0.0, 100.0));
          }
          if (item.sodiumMgPer100g != null) {
            expect(item.sodiumMgPer100g, greaterThanOrEqualTo(0.0));
          }
          if (item.saturatedFatPer100g != null) {
            expect(item.saturatedFatPer100g, inInclusiveRange(0.0, 100.0));
          }
        }

        // All 16 official ICBF TCAC food groups (A..T).
        expect(
          seenGroups,
          containsAll(<String>[
            'A',
            'B',
            'C',
            'D',
            'E',
            'F',
            'G',
            'H',
            'J',
            'K',
            'L',
            'N',
            'P',
            'R',
            'S',
            'T',
          ]),
        );

        // Spot-check canonical entries against ICBF TCAC 2018 printed columns.
        final IcbfFoodItem cookedRice = byCode['A009']!;
        expect(cookedRice.nameEs, equals('Arroz blanco, pulido, cocido, sin sal'));
        expect(cookedRice.preparation, equals('cooked'));
        expect(cookedRice.caloriesPer100g, closeTo(161.0, 0.01));
        expect(cookedRice.proteinPer100g, closeTo(2.3, 0.01));
        expect(cookedRice.carbsPer100g, closeTo(32.5, 0.01));
        expect(cookedRice.fatsPer100g, closeTo(2.1, 0.01));
        expect(cookedRice.fiberPer100g, closeTo(1.6, 0.01));

        final IcbfFoodItem chickenBreast = byCode['F087']!;
        expect(
          chickenBreast.nameEs,
          equals('Pollo, pechuga sin piel, cocida, sin sal'),
        );
        expect(chickenBreast.caloriesPer100g, closeTo(141.0, 0.01));
        expect(chickenBreast.proteinPer100g, closeTo(28.4, 0.01));
        expect(chickenBreast.fatsPer100g, closeTo(3.0, 0.01));

        final IcbfFoodItem bandejaPaisa = byCode['S004']!;
        expect(bandejaPaisa.nameEs, equals('Bandeja paisa'));
        expect(bandejaPaisa.category, equals('complete_meal'));
        expect(bandejaPaisa.caloriesPer100g, closeTo(212.0, 0.01));

        final IcbfFoodItem cookedLentils = byCode['T025']!;
        expect(cookedLentils.nameEs, equals('Lenteja común, cocida, sin sal'));
        expect(cookedLentils.caloriesPer100g, closeTo(122.0, 0.01));
        expect(cookedLentils.fiberPer100g, closeTo(6.5, 0.01));

        // Blank/ND cells remain null (e.g. A002 fiber is blank in TCAC PDF).
        expect(byCode['A002']!.fiberPer100g, isNull);
      },
    );
  });

  group('Drift ICBF TCAC idempotent seeding', () {
    test(
      'seeds ICBF TCAC foods tagged as icbf_official and inserts 0 duplicates on repeat runs',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final List<Food> allInitial = await db.select(db.foods).get();
        final List<Food> icbfFoods = allInitial
            .where(
              (Food f) =>
                  f.source == FoodNutritionSource.icbfOfficial.storageValue,
            )
            .toList();

        // Expect ~769 unique ICBF entries (773 minus exact nameEs overlaps with
        // colombia_foods.json) alongside the 232 curated entries -> >= 990 total.
        expect(icbfFoods.length, greaterThanOrEqualTo(750));
        expect(allInitial.length, greaterThanOrEqualTo(990));

        // Sample ICBF food is searchable offline and has its default 100 g unit.
        final List<Food> matches = await db.foodDao.searchFoods('Bandeja paisa');
        expect(matches, isNotEmpty);
        final Food bandeja = matches.firstWhere(
          (Food f) => f.nameEs == 'Bandeja paisa',
        );
        expect(bandeja.source, equals('icbf_official'));
        expect(bandeja.caloriesPer100g, closeTo(212.0, 0.01));

        final List<FoodUnit> units = await db.foodDao.getUnitsForFood(bandeja.id);
        expect(units, isNotEmpty);
        expect(units.first.gramsEquivalent, closeTo(100.0, 0.01));

        // Idempotency: running both seeders again must insert 0 rows.
        final int repeatIcbf = await DatabaseSeeder(db).seedIcbfTcacIfNeeded();
        expect(repeatIcbf, equals(0));

        final int repeatFull =
            await DatabaseSeeder(db).seedInitialCatalogIfNeeded();
        expect(repeatFull, equals(0));

        final List<Food> afterRepeat = await db.select(db.foods).get();
        expect(afterRepeat.length, equals(allInitial.length));
      },
    );
  });

  group('ICBF provenance badge & Data Source Attributions UI', () {
    testWidgets(
      'renders ICBF (Oficial) badge in ES and ICBF (Official) in EN',
      (WidgetTester tester) async {
        expect(
          FoodNutritionSource.resolve(rawSource: 'icbf_official'),
          equals(FoodNutritionSource.icbfOfficial),
        );
        expect(
          FoodNutritionSource.resolve(rawSource: 'ICBF (Oficial)'),
          equals(FoodNutritionSource.icbfOfficial),
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: NutritionSourceBadge(
                source: FoodNutritionSource.icbfOfficial,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('ICBF (Oficial)'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: NutritionSourceBadge(
                source: FoodNutritionSource.icbfOfficial,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('ICBF (Official)'), findsOneWidget);
      },
    );

    testWidgets(
      'AboutAndAttributionsSection displays ICBF TCAC, USDA (CC0), and Open Food Facts (ODbL)',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: AboutAndAttributionsSection(),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('ICBF TCAC (Colombia)'), findsOneWidget);
        expect(find.text('USDA FoodData Central (CC0)'), findsOneWidget);
        expect(find.text('Open Food Facts (ODbL)'), findsOneWidget);
      },
    );
  });
}
