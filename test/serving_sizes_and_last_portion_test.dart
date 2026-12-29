import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/meal_section_card.dart';
import 'package:macrolab/features/food_log/data/last_used_portion_store.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/domain/last_used_portion.dart';
import 'package:macrolab/features/food_log/domain/serving_size_presets.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

Food _makeFood({
  int id = 1,
  required String nameEn,
  required String nameEs,
  String category = 'carb',
  double caloriesPer100g = 130.0,
  double proteinPer100g = 2.7,
  double carbsPer100g = 28.0,
  double fatsPer100g = 0.3,
  double rawToCookedRatio = 1.0,
}) {
  return Food(
    id: id,
    nameEn: nameEn,
    nameEs: nameEs,
    category: category,
    caloriesPer100g: caloriesPer100g,
    proteinPer100g: proteinPer100g,
    carbsPer100g: carbsPer100g,
    fatsPer100g: fatsPer100g,
    rawToCookedRatio: rawToCookedRatio,
    isCustom: false,
  );
}

Widget _wrapWithApp(
  Widget child, {
  Locale locale = const Locale('es'),
  List<Override> overrides = const <Override>[],
}) {
  return ProviderScope(
    overrides: overrides,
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
  group('ServingSizePresets', () {
    test('maps all 8 basic Colombian household food groups accurately', () {
      // 1. Egg (~50 g)
      final List<HouseholdServingPreset> egg = ServingSizePresets.forFood(
        _makeFood(nameEn: 'Whole Egg', nameEs: 'Huevo entero', category: 'protein'),
      );
      expect(egg, hasLength(1));
      expect(egg.first.group, equals(ServingPresetGroup.egg));
      expect(egg.first.grams, equals(50.0));

      // 2. Arepa (~90 g)
      final List<HouseholdServingPreset> arepa = ServingSizePresets.forFood(
        _makeFood(nameEn: 'White Corn Arepa', nameEs: 'Arepa de maíz'),
      );
      expect(arepa, hasLength(1));
      expect(arepa.first.group, equals(ServingPresetGroup.arepa));
      expect(arepa.first.grams, equals(90.0));

      // 3. Cooked rice (1 cup ≈ 160 g, ½ cup ≈ 80 g)
      final List<HouseholdServingPreset> rice = ServingSizePresets.forFood(
        _makeFood(nameEn: 'White Rice (cooked)', nameEs: 'Arroz blanco (cocido)'),
      );
      expect(rice, hasLength(2));
      expect(rice[0].grams, equals(160.0));
      expect(rice[1].grams, equals(80.0));

      // 4. Cooked beans / legumes (1 cup ≈ 180 g)
      final List<HouseholdServingPreset> beans = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Red Kidney Beans (cooked)',
          nameEs: 'Frijoles rojos / cargamanto (cocidos)',
        ),
      );
      expect(beans, hasLength(1));
      expect(beans.first.group, equals(ServingPresetGroup.cookedLegumes));
      expect(beans.first.grams, equals(180.0));

      final List<HouseholdServingPreset> lentils = ServingSizePresets.forFood(
        _makeFood(nameEn: 'Lentils (cooked)', nameEs: 'Lentejas (cocidas)'),
      );
      expect(lentils.single.grams, equals(180.0));

      // 5. Potato / yuca / plantain (100–120 g)
      final List<HouseholdServingPreset> potato = ServingSizePresets.forFood(
        _makeFood(nameEn: 'Boiled Potato', nameEs: 'Papa cocida'),
      );
      expect(potato.single.grams, inInclusiveRange(100.0, 120.0));

      final List<HouseholdServingPreset> yuca = ServingSizePresets.forFood(
        _makeFood(nameEn: 'Boiled Cassava / Yuca', nameEs: 'Yuca cocida'),
      );
      expect(yuca.single.grams, inInclusiveRange(100.0, 120.0));

      final List<HouseholdServingPreset> plantain = ServingSizePresets.forFood(
        _makeFood(nameEn: 'Ripe Plantain (cooked)', nameEs: 'Plátano maduro (cocido)'),
      );
      expect(plantain.single.grams, inInclusiveRange(100.0, 120.0));

      // 6. Chicken / beef / fish (120 g)
      final List<HouseholdServingPreset> chicken = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Chicken Breast (cooked)',
          nameEs: 'Pechuga de pollo (cocida)',
          category: 'protein',
        ),
      );
      expect(chicken.single.group, equals(ServingPresetGroup.meatPoultryFish));
      expect(chicken.single.grams, equals(120.0));

      final List<HouseholdServingPreset> beef = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Lean Beef Sirloin (cooked)',
          nameEs: 'Lomo de res magro (cocido)',
          category: 'protein',
        ),
      );
      expect(beef.single.grams, equals(120.0));

      final List<HouseholdServingPreset> fish = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Tilapia Fillet (cooked)',
          nameEs: 'Filete de tilapia (cocido)',
          category: 'protein',
        ),
      );
      expect(fish.single.grams, equals(120.0));

      // 7. Milk / yogurt (1 glass ≈ 240 ml/g)
      final List<HouseholdServingPreset> milk = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Whole Milk',
          nameEs: 'Leche entera',
          category: 'dairy_other',
        ),
      );
      expect(milk.single.grams, equals(240.0));
      expect(milk.single.isLiquidMl, isTrue);

      final List<HouseholdServingPreset> yogurt = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Plain Greek Yogurt',
          nameEs: 'Yogur griego natural',
          category: 'protein',
        ),
      );
      expect(yogurt.single.grams, equals(240.0));

      // 8. Oil / butter (1 tbsp ≈ 14 g, 1 tsp ≈ 5 g)
      final List<HouseholdServingPreset> oil = ServingSizePresets.forFood(
        _makeFood(nameEn: 'Olive Oil', nameEs: 'Aceite de oliva', category: 'fat'),
      );
      expect(oil, hasLength(2));
      expect(oil[0].grams, equals(14.0));
      expect(oil[1].grams, equals(5.0));

      final List<HouseholdServingPreset> butter = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Unsalted Butter',
          nameEs: 'Mantequilla sin sal',
          category: 'fat',
        ),
      );
      expect(butter, hasLength(2));
      expect(butter[0].grams, equals(14.0));
      expect(butter[1].grams, equals(5.0));
    });

    test('avoids false positives and respects raw vs cooked preparation state',
        () {
      // Papaya must NOT match Papa
      expect(
        ServingSizePresets.forFood(
          _makeFood(nameEn: 'Papaya', nameEs: 'Papaya', category: 'veggie_fruit'),
        ),
        isEmpty,
      );

      // Tuna in oil must match fish fillet, NOT oil tbsp
      final List<HouseholdServingPreset> tunaInOil = ServingSizePresets.forFood(
        _makeFood(
          nameEn: 'Tuna in Oil',
          nameEs: 'Atún en aceite',
          category: 'protein',
        ),
      );
      expect(tunaInOil.single.group, equals(ServingPresetGroup.meatPoultryFish));

      // Egg white must NOT suggest 50 g whole egg
      expect(
        ServingSizePresets.forFood(
          _makeFood(
            nameEn: 'Egg White',
            nameEs: 'Clara de huevo',
            category: 'protein',
          ),
        ),
        isEmpty,
      );

      // Dulce de leche / cream / powdered milk must NOT suggest 240 ml glass
      expect(
        ServingSizePresets.forFood(
          _makeFood(
            nameEn: 'Arequipe (Dulce de Leche)',
            nameEs: 'Arequipe Alpina',
            category: 'dairy_other',
          ),
        ),
        isEmpty,
      );
      expect(
        ServingSizePresets.forFood(
          _makeFood(
            nameEn: 'Heavy Cream',
            nameEs: 'Crema de leche',
            category: 'fat',
          ),
        ),
        isEmpty,
      );

      // Raw rice returns empty when raw, but suggests cooked cups when cooked state selected
      final Food rawRice = _makeFood(
        nameEn: 'Diana White Rice (uncooked)',
        nameEs: 'Arroz Blanco Diana (crudo)',
        rawToCookedRatio: 2.5,
      );
      expect(ServingSizePresets.forFood(rawRice), isEmpty);
      expect(
        ServingSizePresets.forFood(
          rawRice,
          preparationState: PreparationState.raw,
        ),
        isEmpty,
      );
      expect(
        ServingSizePresets.forFood(
          rawRice,
          preparationState: PreparationState.cooked,
        ),
        hasLength(2),
      );
    });
  });

  group('LastUsedPortion & LastUsedPortionStore', () {
    test('FileLastUsedPortionStore persists and reloads per-food portions on disk',
        () async {
      final Directory tempDir =
          await Directory.systemTemp.createTemp('macrolab_last_portion_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final FileLastUsedPortionStore store1 = FileLastUsedPortionStore(
        directoryResolver: () async => tempDir,
      );

      expect(await store1.getForFood(42), isNull);

      const LastUsedPortion ricePortion = LastUsedPortion(
        foodId: 42,
        quantity: 1.0,
        gramsEquivalent: 160.0,
        totalGrams: 160.0,
        unitLabelEn: '1 cup',
        unitLabelEs: '1 taza',
        isEstimated: true,
        preparationState: 'cooked',
        updatedAtIso: '2026-12-29T10:00:00.000',
      );

      await store1.save(ricePortion);
      expect(await store1.getForFood(42), equals(ricePortion));

      // Fresh instance reads back the persisted JSON from disk.
      final FileLastUsedPortionStore store2 = FileLastUsedPortionStore(
        directoryResolver: () async => tempDir,
      );
      final LastUsedPortion? reloaded = await store2.getForFood(42);
      expect(reloaded, equals(ricePortion));
      expect(reloaded!.formattedSummary('es', 'g'), equals('1 × 1 taza (160 g)'));
      expect(reloaded.formattedSummary('en', 'g'), equals('1 × 1 cup (160 g)'));

      // Overwrite with custom gram portion (e.g. after editing in diary)
      const LastUsedPortion edited = LastUsedPortion(
        foodId: 42,
        quantity: 135.0,
        gramsEquivalent: 1.0,
        totalGrams: 135.0,
        unitLabelEn: '1 g',
        unitLabelEs: '1 g',
        isGramUnit: true,
      );
      await store2.save(edited);

      final FileLastUsedPortionStore store3 = FileLastUsedPortionStore(
        directoryResolver: () async => tempDir,
      );
      final LastUsedPortion? reloadedEdited = await store3.getForFood(42);
      expect(reloadedEdited, equals(edited));
      expect(reloadedEdited!.formattedSummary('es', 'g'), equals('135 g'));
    });

    test('DailyLogDao.getLatestLogForFood returns most recent log for fallback',
        () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final int foodId = await db.foodDao.insertCustomFood(
        food: FoodsCompanion.insert(
          nameEn: 'Boiled Cassava',
          nameEs: 'Yuca cocida',
          category: 'carb',
          caloriesPer100g: 160.0,
          proteinPer100g: 1.4,
          carbsPer100g: 38.0,
          fatsPer100g: 0.3,
        ),
      );

      expect(await db.dailyLogDao.getLatestLogForFood(foodId), isNull);

      await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-28',
          mealType: 'lunch',
          foodId: Value<int?>(foodId),
          quantity: 100.0,
          unitLabelEn: '1 g',
          unitLabelEs: '1 g',
          totalGrams: 100.0,
          createdAt: Value<DateTime>(DateTime(2026, 12, 28, 12, 0)),
        ),
      );
      await db.dailyLogDao.addLog(
        DailyLogsCompanion.insert(
          logDate: '2026-12-29',
          mealType: 'lunch',
          foodId: Value<int?>(foodId),
          quantity: 1.0,
          unitLabelEn: '1 medium portion',
          unitLabelEs: '1 porción mediana',
          totalGrams: 120.0,
          createdAt: Value<DateTime>(DateTime(2026, 12, 29, 13, 0)),
        ),
      );

      final DailyLog? latest = await db.dailyLogDao.getLatestLogForFood(foodId);
      expect(latest, isNotNull);
      expect(latest!.totalGrams, equals(120.0));

      final LastUsedPortion? mapped = LastUsedPortion.fromDailyLog(latest);
      expect(mapped, isNotNull);
      expect(mapped!.foodId, equals(foodId));
      expect(mapped.totalGrams, equals(120.0));
      expect(mapped.unitLabelEs, equals('1 porción mediana'));
    });
  });

  group('Portion UX widgets', () {
    testWidgets(
      'PortionSelectorSheet displays estimated household presets, saves last portion, and preselects it on next open',
      (WidgetTester tester) async {
        final InMemoryLastUsedPortionStore store =
            InMemoryLastUsedPortionStore();
        final Food cookedRice = _makeFood(
          id: 77,
          nameEn: 'White Rice (cooked)',
          nameEs: 'Arroz blanco (cocido)',
          caloriesPer100g: 130.0,
          proteinPer100g: 2.7,
          carbsPer100g: 28.0,
          fatsPer100g: 0.3,
        );

        DailyLogsCompanion? loggedEntry;

        await tester.pumpWidget(
          _wrapWithApp(
            PortionSelectorSheet(
              food: cookedRice,
              mealType: MealType.lunch,
              dateIso: '2026-12-29',
              initialUnits: const <FoodUnit>[],
              onConfirmLog: (DailyLogsCompanion entry) async {
                loggedEntry = entry;
              },
            ),
            locale: const Locale('es'),
            overrides: <Override>[
              lastUsedPortionStoreProvider.overrideWithValue(store),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Estimated household chips are visible with subtle "Estimado" label.
        expect(find.text('Porciones caseras'), findsOneWidget);
        expect(find.text('Estimado'), findsOneWidget);
        expect(find.text('1 taza (≈ 160 g)'), findsOneWidget);
        expect(find.text('½ taza (≈ 80 g)'), findsOneWidget);

        // Tap "1 taza (≈ 160 g)" -> 160 g -> 208 kcal (130 * 1.6)
        await tester.tap(find.text('1 taza (≈ 160 g)'));
        await tester.pump();
        expect(find.text('Peso total: 160 g'), findsOneWidget);
        expect(find.text('208 kcal'), findsOneWidget);

        // Confirm log -> saves into LastUsedPortionStore
        final Finder addButton = find.text('Agregar a comida');
        await tester.ensureVisible(addButton);
        await tester.tap(addButton);
        await tester.pumpAndSettle();

        expect(loggedEntry, isNotNull);
        expect(loggedEntry!.totalGrams.value, closeTo(160.0, 0.01));
        expect(loggedEntry!.unitLabelEs.value, equals('1 taza'));

        final LastUsedPortion? savedPortion = await store.getForFood(77);
        expect(savedPortion, isNotNull);
        expect(savedPortion!.totalGrams, closeTo(160.0, 0.01));
        expect(savedPortion.isEstimated, isTrue);

        // Re-open PortionSelectorSheet for the same food: preselects 160 g & shows "Última usada" chip!
        await tester.pumpWidget(
          _wrapWithApp(
            PortionSelectorSheet(
              key: const ValueKey<String>('reopened'),
              food: cookedRice,
              mealType: MealType.dinner,
              dateIso: '2026-12-29',
              initialUnits: const <FoodUnit>[],
              onConfirmLog: (_) async {},
            ),
            locale: const Locale('es'),
            overrides: <Override>[
              lastUsedPortionStoreProvider.overrideWithValue(store),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Peso total: 160 g'), findsOneWidget);
        expect(find.text('208 kcal'), findsOneWidget);
        expect(find.text('Última usada: 1 × 1 taza (160 g)'), findsOneWidget);

        // Switching to 100 g changes preview, and tapping "Última usada" restores 160 g!
        await tester.tap(find.text('100 g'));
        await tester.pump();
        expect(find.text('Peso total: 100 g'), findsOneWidget);

        await tester.tap(find.text('Última usada: 1 × 1 taza (160 g)'));
        await tester.pump();
        expect(find.text('Peso total: 160 g'), findsOneWidget);
      },
    );

    testWidgets(
      'MealSectionCard edit sheet shows estimated presets in EN and updates portion cleanly',
      (WidgetTester tester) async {
        final Food eggFood = _makeFood(
          id: 88,
          nameEn: 'Whole Egg',
          nameEs: 'Huevo entero',
          category: 'protein',
          caloriesPer100g: 143.0,
          proteinPer100g: 12.6,
          carbsPer100g: 0.7,
          fatsPer100g: 9.5,
        );
        final LoggedFoodItem item = LoggedFoodItem(
          log: DailyLog(
            id: 5,
            logDate: '2026-12-29',
            mealType: 'breakfast',
            foodId: 88,
            quantity: 1.0,
            unitLabelEn: '100 g',
            unitLabelEs: '100 g',
            totalGrams: 100.0,
            createdAt: DateTime(2026, 12, 29, 8, 0),
          ),
          food: eggFood,
          calories: 143.0,
          proteinGrams: 12.6,
          carbsGrams: 0.7,
          fatsGrams: 9.5,
        );

        double? updatedQty;
        double? updatedGrams;
        String? updatedUnitEn;
        bool? updatedEstimated;

        await tester.pumpWidget(
          _wrapWithApp(
            MealSectionCard(
              section: MealSectionSummary(
                mealType: MealType.breakfast,
                items: <LoggedFoodItem>[item],
                totals: item.totals,
              ),
              onAddFood: () {},
              onUpdateQuantity: (_, __, ___) async {},
              onUpdatePortion: (
                LoggedFoodItem _,
                double qty,
                double grams, {
                String? unitLabelEn,
                String? unitLabelEs,
                bool isEstimated = false,
              }) async {
                updatedQty = qty;
                updatedGrams = grams;
                updatedUnitEn = unitLabelEn;
                updatedEstimated = isEstimated;
              },
              onDeleteLog: (_) async {},
            ),
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Whole Egg'));
        await tester.pumpAndSettle();

        expect(find.text('Household portions'), findsOneWidget);
        expect(find.text('Estimated'), findsOneWidget);
        expect(find.text('1 medium egg (≈ 50 g)'), findsOneWidget);

        await tester.tap(find.text('1 medium egg (≈ 50 g)'));
        await tester.pump();
        expect(find.text('50 g'), findsOneWidget);

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(updatedQty, equals(1.0));
        expect(updatedGrams, equals(50.0));
        expect(updatedUnitEn, equals('1 medium egg'));
        expect(updatedEstimated, isTrue);
      },
    );
  });
}
