import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_seeder.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/widgets/nutrition_facts_table.dart';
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
            equals(
              item.code == 'A011'
                  ? FoodNutritionSource.icbfEstimated.storageValue
                  : FoodNutritionSource.icbfOfficial.storageValue,
            ),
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

        // Blank/ND cells remain null (e.g. A002 fiber/sodium/saturated fat are blank in TCAC PDF).
        final IcbfFoodItem almojabana = byCode['A002']!;
        expect(almojabana.fiberPer100g, isNull);
        expect(almojabana.sodiumMgPer100g, isNull);
        expect(almojabana.saturatedFatPer100g, isNull);
        expect(almojabana.cholesterolMg, isNull);

        // Verified PDF erratum fix on A011 (cooked brown rice normalized from
        // dry-grain 370 kcal -> 123 kcal/100 g, explicitly tagged icbf_estimated).
        final IcbfFoodItem cookedBrownRice = byCode['A011']!;
        expect(cookedBrownRice.nameEs, equals('Arroz integral, cocido, sin sal'));
        expect(
          cookedBrownRice.source,
          equals(FoodNutritionSource.icbfEstimated.storageValue),
        );
        expect(cookedBrownRice.caloriesPer100g, closeTo(123.0, 0.01));
        expect(cookedBrownRice.proteinPer100g, closeTo(2.5, 0.01));
        expect(cookedBrownRice.carbsPer100g, closeTo(25.8, 0.01));
        expect(cookedBrownRice.fatsPer100g, closeTo(0.9, 0.01));
        expect(cookedBrownRice.sourceErratumNote, isNotNull);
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

        // A011 (cooked brown rice adjusted by 1:3 yield) is seeded as
        // icbf_estimated (not unaltered icbf_official) and still gets its 100 g unit.
        final List<Food> brownRiceMatches = await db.foodDao.searchFoods(
          'Arroz integral, cocido, sin sal',
        );
        final Food brownRice = brownRiceMatches.firstWhere(
          (Food f) => f.nameEs == 'Arroz integral, cocido, sin sal',
        );
        expect(
          brownRice.source,
          equals(FoodNutritionSource.icbfEstimated.storageValue),
        );
        final List<FoodUnit> brownRiceUnits =
            await db.foodDao.getUnitsForFood(brownRice.id);
        expect(brownRiceUnits, isNotEmpty);
        expect(brownRiceUnits.first.gramsEquivalent, closeTo(100.0, 0.01));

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

        expect(
          FoodNutritionSource.resolve(rawSource: 'icbf_estimated'),
          equals(FoodNutritionSource.icbfEstimated),
        );
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: NutritionSourceBadge(
                source: FoodNutritionSource.icbfEstimated,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('ICBF (Estimado)'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: NutritionSourceBadge(
                source: FoodNutritionSource.icbfEstimated,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('ICBF (Estimated)'), findsOneWidget);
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

    testWidgets(
      'renders em-dash (—) for null optional nutrients in NutritionFactsTable and sums null-safe daily totals',
      (WidgetTester tester) async {
        expect(
          NutritionFactsTable.formatDecimalAmount(null, 'g'),
          equals('—'),
        );
        expect(
          NutritionFactsTable.formatWholeAmount(null, 'mg'),
          equals('—'),
        );
        expect(
          NutritionFactsTable.formatDecimalAmount(0.0, 'g'),
          equals('0 g'),
        );

        const Food partialIcbfFood = Food(
          id: 900,
          nameEn: 'Almojábana, bogotana, horneada',
          nameEs: 'Almojábana, bogotana, horneada',
          category: 'carb',
          caloriesPer100g: 285.0,
          proteinPer100g: 13.0,
          carbsPer100g: 30.6,
          fatsPer100g: 12.3,
          fiberPer100g: null,
          sodiumMgPer100g: null,
          sugarPer100g: null,
          saturatedFatPer100g: null,
          transFatGrams: null,
          cholesterolMg: null,
          addedSugarGrams: null,
          vitaminDMcg: null,
          calciumMg: 320.0,
          ironMg: 2.2,
          potassiumMg: null,
          rawToCookedRatio: 1.0,
          source: 'icbf_official',
          isCustom: false,
        );

        final ScaledNutritionFacts facts = ScaledNutritionFacts.fromFood(
          partialIcbfFood,
          100.0,
        );
        expect(facts.fiberGrams, isNull);
        expect(facts.fiberDv, isNull);
        expect(facts.sodiumMg, isNull);
        expect(facts.sodiumDv, isNull);
        expect(facts.saturatedFatGrams, isNull);
        expect(facts.cholesterolMg, isNull);
        expect(facts.potassiumMg, isNull);
        expect(facts.calciumMg, closeTo(320.0, 0.01));
        expect(facts.ironMg, closeTo(2.2, 0.01));

        // Daily sum treats null nutrients safely as 0 contribution without NaN.
        final DailyLogWithFood logEntry = DailyLogWithFood(
          log: DailyLog(
            id: 1,
            logDate: '2026-12-29',
            mealType: 'breakfast',
            foodId: partialIcbfFood.id,
            quantity: 1.0,
            unitLabelEn: '100 g',
            unitLabelEs: '100 g',
            totalGrams: 100.0,
            createdAt: DateTime(2026, 12, 29),
          ),
          food: partialIcbfFood,
        );
        expect(logEntry.fiber, equals(0.0));
        expect(logEntry.sodiumMg, equals(0.0));
        expect(logEntry.saturatedFat, equals(0.0));
        expect(logEntry.calories, closeTo(285.0, 0.01));

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: NutritionFactsTable(
                  food: partialIcbfFood,
                  totalGrams: 100.0,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // RichText spans must render "—" for null fiber/sodium/saturated fat/cholesterol/potassium,
        // and real numbers for calcium (320 mg) & iron (2.2 mg), never false "0 g" / "0 mg".
        final String fullRichText = tester
            .widgetList<RichText>(find.byType(RichText))
            .map((RichText rt) => rt.text.toPlainText())
            .join('\n');
        expect(fullRichText, contains('Fibra —'));
        expect(fullRichText, contains('Sodio —'));
        expect(fullRichText, contains('Grasa saturada —'));
        expect(fullRichText, contains('Colesterol —'));
        expect(fullRichText, contains('Potasio —'));
        expect(fullRichText, contains('Calcio 320 mg'));
        expect(fullRichText, contains('Hierro 2.2 mg'));
      },
    );
  });
}
