import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/calorie_and_macros_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/date_selector_header.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/meal_section_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/weekly_calendar_strip.dart';
import 'package:macrolab/l10n/app_localizations.dart';

UserProfile _testProfile({double dailyCalories = 2000.0}) {
  return UserProfile(
    id: 1,
    age: 28,
    sex: 'male',
    heightCm: 178.0,
    currentWeightKg: 75.0,
    targetWeightKg: 72.0,
    activityLevel: 'moderate',
    goal: 'lose',
    dailyCalories: dailyCalories,
    proteinGrams: 150.0,
    carbsGrams: 220.0,
    fatsGrams: 55.0,
    dailyWaterGoalMl: 2625,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: '1,3,5',
    trainingDayCalorieBonus: 0.0,
    trainingDayCarbBonusGrams: 0.0,
    adaptiveCalorieAdjustment: 0.0,
    updatedAt: DateTime(2026, 12, 15),
  );
}

Food _eggFood() {
  return const Food(
    id: 1,
    nameEn: 'Whole Egg',
    nameEs: 'Huevo entero',
    category: 'protein',
    caloriesPer100g: 143.0,
    proteinPer100g: 12.6,
    carbsPer100g: 0.7,
    fatsPer100g: 9.5,
    fiberPer100g: 0.0,
    sodiumMgPer100g: 142.0,
    sugarPer100g: 0.4,
    saturatedFatPer100g: 3.1,
    transFatGrams: 0.0,
    cholesterolMg: 0.0,
    addedSugarGrams: 0.0,
    vitaminDMcg: 0.0,
    calciumMg: 0.0,
    ironMg: 0.0,
    potassiumMg: 0.0,
    rawToCookedRatio: 1.0,
    isCustom: false,
  );
}

Food _chickenFood() {
  return const Food(
    id: 2,
    nameEn: 'Chicken Breast (cooked)',
    nameEs: 'Pechuga de pollo (cocida)',
    category: 'protein',
    caloriesPer100g: 165.0,
    proteinPer100g: 31.0,
    carbsPer100g: 0.0,
    fatsPer100g: 3.6,
    fiberPer100g: 0.0,
    sodiumMgPer100g: 74.0,
    sugarPer100g: 0.0,
    saturatedFatPer100g: 1.0,
    transFatGrams: 0.0,
    cholesterolMg: 0.0,
    addedSugarGrams: 0.0,
    vitaminDMcg: 0.0,
    calciumMg: 0.0,
    ironMg: 0.0,
    potassiumMg: 0.0,
    rawToCookedRatio: 0.75,
    isCustom: false,
  );
}

Food _riceFood() {
  return const Food(
    id: 3,
    nameEn: 'White Rice (cooked)',
    nameEs: 'Arroz blanco (cocido)',
    category: 'grains',
    caloriesPer100g: 130.0,
    proteinPer100g: 2.7,
    carbsPer100g: 28.2,
    fatsPer100g: 0.3,
    fiberPer100g: 0.4,
    sodiumMgPer100g: 1.0,
    sugarPer100g: 0.1,
    saturatedFatPer100g: 0.1,
    transFatGrams: 0.0,
    cholesterolMg: 0.0,
    addedSugarGrams: 0.0,
    vitaminDMcg: 0.0,
    calciumMg: 0.0,
    ironMg: 0.0,
    potassiumMg: 0.0,
    rawToCookedRatio: 2.5,
    isCustom: false,
  );
}

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('buildDailyDashboardSummary calculations', () {
    test('scales macros proportionally by totalGrams / 100 and groups by meal',
        () {
      final List<DailyLogWithFood> logs = <DailyLogWithFood>[
        // Breakfast: 2 large eggs = 120g
        DailyLogWithFood(
          log: DailyLog(
            id: 10,
            logDate: '2026-12-15',
            mealType: 'breakfast',
            foodId: 1,
            quantity: 2.0,
            unitLabelEn: '1 large egg',
            unitLabelEs: '1 huevo grande',
            totalGrams: 120.0,
            createdAt: DateTime(2026, 12, 15, 8, 0),
          ),
          food: _eggFood(),
        ),
        // Lunch: 150g chicken breast + 200g white rice
        DailyLogWithFood(
          log: DailyLog(
            id: 11,
            logDate: '2026-12-15',
            mealType: 'lunch',
            foodId: 2,
            quantity: 1.0,
            unitLabelEn: '1 fillet',
            unitLabelEs: '1 filete',
            totalGrams: 150.0,
            createdAt: DateTime(2026, 12, 15, 13, 0),
          ),
          food: _chickenFood(),
        ),
        DailyLogWithFood(
          log: DailyLog(
            id: 12,
            logDate: '2026-12-15',
            mealType: 'lunch',
            foodId: 3,
            quantity: 200.0,
            unitLabelEn: 'g',
            unitLabelEs: 'g',
            totalGrams: 200.0,
            createdAt: DateTime(2026, 12, 15, 13, 5),
          ),
          food: _riceFood(),
        ),
      ];

      final DailyDashboardSummary summary = buildDailyDashboardSummary(
        dateIso: '2026-12-15',
        profile: _testProfile(dailyCalories: 2000.0),
        logs: logs,
      );

      // Breakfast expected: 120g eggs -> 171.6 kcal, P 15.12, C 0.84, F 11.4
      final MealSectionSummary breakfast = summary.meals[MealType.breakfast]!;
      expect(breakfast.items, hasLength(1));
      expect(breakfast.totals.calories, closeTo(171.6, 0.001));
      expect(breakfast.totals.proteinGrams, closeTo(15.12, 0.001));
      expect(breakfast.totals.carbsGrams, closeTo(0.84, 0.001));
      expect(breakfast.totals.fatsGrams, closeTo(11.4, 0.001));
      expect(breakfast.items.first.gramsPerUnit, closeTo(60.0, 0.001));

      // Lunch expected:
      // Chicken 150g: 247.5 kcal, P 46.5, C 0.0, F 5.4
      // Rice 200g: 260.0 kcal, P 5.4, C 56.4, F 0.6
      // Subtotal: 507.5 kcal, P 51.9, C 56.4, F 6.0
      final MealSectionSummary lunch = summary.meals[MealType.lunch]!;
      expect(lunch.items, hasLength(2));
      expect(lunch.totals.calories, closeTo(507.5, 0.001));
      expect(lunch.totals.proteinGrams, closeTo(51.9, 0.001));
      expect(lunch.totals.carbsGrams, closeTo(56.4, 0.001));
      expect(lunch.totals.fatsGrams, closeTo(6.0, 0.001));

      // Dinner and Snack should be empty with zero totals.
      expect(summary.meals[MealType.dinner]!.items, isEmpty);
      expect(summary.meals[MealType.dinner]!.totals.calories, equals(0.0));
      expect(summary.meals[MealType.snack]!.items, isEmpty);

      // Daily totals: 171.6 + 507.5 = 679.1 kcal
      expect(summary.consumed.calories, closeTo(679.1, 0.001));
      expect(summary.consumed.proteinGrams, closeTo(67.02, 0.001));
      expect(summary.consumed.carbsGrams, closeTo(57.24, 0.001));
      expect(summary.consumed.fatsGrams, closeTo(17.4, 0.001));
      expect(summary.remainingCalories, closeTo(1320.9, 0.001));
      expect(summary.isOverCalories, isFalse);
      expect(summary.overCalories, equals(0.0));
      expect(summary.calorieProgress, closeTo(679.1 / 2000.0, 0.001));
    });

    test('flags calorie excess and clamps progress bars at 1.0', () {
      final List<DailyLogWithFood> logs = <DailyLogWithFood>[
        DailyLogWithFood(
          log: DailyLog(
            id: 20,
            logDate: '2026-12-15',
            mealType: 'dinner',
            foodId: 3,
            quantity: 1000.0,
            unitLabelEn: 'g',
            unitLabelEs: 'g',
            totalGrams: 1000.0,
            createdAt: DateTime(2026, 12, 15, 20, 0),
          ),
          food: _riceFood(),
        ),
      ];

      final DailyDashboardSummary summary = buildDailyDashboardSummary(
        dateIso: '2026-12-15',
        profile: _testProfile(dailyCalories: 1000.0),
        logs: logs,
      );

      // 1000g rice = 1300 kcal vs 1000 kcal goal -> 300 kcal over.
      expect(summary.consumed.calories, closeTo(1300.0, 0.001));
      expect(summary.isOverCalories, isTrue);
      expect(summary.overCalories, closeTo(300.0, 0.001));
      expect(summary.remainingCalories, closeTo(-300.0, 0.001));
      expect(summary.calorieProgress, equals(1.0));
      expect(summary.carbsProgress, equals(1.0));
    });

    test('computes sodium, micronutrients, and hydration totals accurately',
        () {
      final DailyDashboardSummary summary = buildDailyDashboardSummary(
        dateIso: '2026-12-15',
        profile: _testProfile(dailyCalories: 2000.0),
        logs: <DailyLogWithFood>[
          DailyLogWithFood(
            log: DailyLog(
              id: 1,
              logDate: '2026-12-15',
              mealType: 'breakfast',
              foodId: 1,
              quantity: 2.0,
              unitLabelEn: '1 large egg',
              unitLabelEs: '1 huevo grande',
              totalGrams: 120.0,
              createdAt: DateTime(2026, 12, 15, 8, 0),
            ),
            food: _eggFood(),
          ),
        ],
        waterLogs: <WaterLog>[
          WaterLog(
            id: 1,
            logDate: '2026-12-15',
            amountMl: 500,
            createdAt: DateTime(2026, 12, 15, 9, 0),
          ),
          WaterLog(
            id: 2,
            logDate: '2026-12-15',
            amountMl: 250,
            createdAt: DateTime(2026, 12, 15, 11, 0),
          ),
        ],
      );

      expect(summary.consumed.sodiumMg, closeTo(170.4, 0.01));
      expect(summary.consumed.sugarGrams, closeTo(0.48, 0.01));
      expect(summary.consumed.saturatedFatGrams, closeTo(3.72, 0.01));
      expect(summary.waterConsumedMl, equals(750));
      expect(summary.waterGoalMl, equals(2625));
      expect(summary.waterProgress, closeTo(750 / 2625, 0.001));
      expect(summary.isOverSodium, isFalse);
    });

    test('buildWeeklyAdherence classifies empty, under, onTarget (±10%), and over days',
        () {
      // Monday Dec 14 -> Sunday Dec 20, 2026; Goal = 2000 kcal
      // Mon: 0 kcal -> empty
      // Tue: 1000g rice (1300 kcal, 65%) -> under
      // Wed: 1500g rice (1950 kcal, 97.5%) -> onTarget
      // Thu: 1800g rice (2340 kcal, 117%) -> over
      final List<DailyLogWithFood> logs = <DailyLogWithFood>[
        DailyLogWithFood(
          log: DailyLog(
            id: 1,
            logDate: '2026-12-15',
            mealType: 'lunch',
            foodId: 3,
            quantity: 1000.0,
            unitLabelEn: 'g',
            unitLabelEs: 'g',
            totalGrams: 1000.0,
            createdAt: DateTime(2026, 12, 15, 13, 0),
          ),
          food: _riceFood(),
        ),
        DailyLogWithFood(
          log: DailyLog(
            id: 2,
            logDate: '2026-12-16',
            mealType: 'lunch',
            foodId: 3,
            quantity: 1500.0,
            unitLabelEn: 'g',
            unitLabelEs: 'g',
            totalGrams: 1500.0,
            createdAt: DateTime(2026, 12, 16, 13, 0),
          ),
          food: _riceFood(),
        ),
        DailyLogWithFood(
          log: DailyLog(
            id: 3,
            logDate: '2026-12-17',
            mealType: 'lunch',
            foodId: 3,
            quantity: 1800.0,
            unitLabelEn: 'g',
            unitLabelEs: 'g',
            totalGrams: 1800.0,
            createdAt: DateTime(2026, 12, 17, 13, 0),
          ),
          food: _riceFood(),
        ),
      ];

      final List<DayAdherenceSummary> week = buildWeeklyAdherence(
        weekStartMonday: DateTime(2026, 12, 16), // Wednesday -> snaps to Monday Dec 14
        profile: _testProfile(dailyCalories: 2000.0),
        logs: logs,
      );

      expect(week, hasLength(7));
      expect(week[0].dateIso, equals('2026-12-14'));
      expect(week[0].status, equals(DayAdherenceStatus.empty));
      expect(week[1].dateIso, equals('2026-12-15'));
      expect(week[1].status, equals(DayAdherenceStatus.under));
      expect(week[2].dateIso, equals('2026-12-16'));
      expect(week[2].status, equals(DayAdherenceStatus.onTarget));
      expect(week[3].dateIso, equals('2026-12-17'));
      expect(week[3].status, equals(DayAdherenceStatus.over));
      expect(week[6].dateIso, equals('2026-12-20'));
      expect(week[6].status, equals(DayAdherenceStatus.empty));
    });
  });

  group('Dashboard widgets', () {
    testWidgets('DateSelectorHeader displays Today/Yesterday/Tomorrow cleanly',
        (WidgetTester tester) async {
      DateTime current = DateTime(2026, 12, 15);
      final DateTime referenceToday = DateTime(2026, 12, 15);

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return DateSelectorHeader(
                selectedDate: current,
                referenceToday: referenceToday,
                onDateChanged: (DateTime next) => setState(() => current = next),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Today'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Yesterday'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Today'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Tomorrow'), findsOneWidget);
    });

    testWidgets(
      'CalorieAndMacrosCard and MealSectionCard render Spanish labels and edit quantity',
      (WidgetTester tester) async {
        final DailyDashboardSummary summary = buildDailyDashboardSummary(
          dateIso: '2026-12-15',
          profile: _testProfile(dailyCalories: 2000.0),
          logs: <DailyLogWithFood>[
            DailyLogWithFood(
              log: DailyLog(
                id: 1,
                logDate: '2026-12-15',
                mealType: 'breakfast',
                foodId: 1,
                quantity: 2.0,
                unitLabelEn: '1 large egg',
                unitLabelEs: '1 huevo grande',
                totalGrams: 120.0,
                createdAt: DateTime(2026, 12, 15, 8, 0),
              ),
              food: _eggFood(),
            ),
          ],
        );

        double? updatedQty;
        double? updatedGrams;

        await tester.pumpWidget(
          _wrapWithApp(
            Column(
              children: <Widget>[
                CalorieAndMacrosCard(summary: summary),
                MealSectionCard(
                  section: summary.meals[MealType.breakfast]!,
                  onAddFood: () {},
                  onUpdateQuantity: (
                    LoggedFoodItem item,
                    double newQty,
                    double newGrams,
                  ) async {
                    updatedQty = newQty;
                    updatedGrams = newGrams;
                  },
                  onDeleteLog: (int id) async {},
                ),
              ],
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('kcal restantes'), findsOneWidget);
        expect(find.text('Desayuno'), findsOneWidget);
        expect(find.text('Huevo entero'), findsOneWidget);
        expect(find.byTooltip('Agregar alimento'), findsOneWidget);

        // Tap logged food to open Edit Quantity sheet and update quantity to 3.
        await tester.tap(find.text('Huevo entero'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Editar cantidad'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), '3');
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('Guardar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(updatedQty, equals(3.0));
        expect(updatedGrams, closeTo(180.0, 0.001));
      },
    );

    testWidgets(
      'WeeklyCalendarStrip displays 7 Spanish weekday initials, selects days, and jumps back to Hoy',
      (WidgetTester tester) async {
        DateTime selected = DateTime(2026, 12, 16); // Wednesday
        final DateTime referenceToday = DateTime(2026, 12, 16);

        await tester.pumpWidget(
          _wrapWithApp(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                final List<DayAdherenceSummary> week = buildWeeklyAdherence(
                  weekStartMonday: selected,
                  profile: _testProfile(dailyCalories: 2000.0),
                  logs: const <DailyLogWithFood>[],
                );
                return WeeklyCalendarStrip(
                  selectedDate: selected,
                  weekDays: week,
                  referenceToday: referenceToday,
                  onDateSelected: (DateTime next) =>
                      setState(() => selected = next),
                );
              },
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        for (final String letter in <String>['L', 'M', 'X', 'J', 'V', 'S', 'D']) {
          expect(find.text(letter), findsOneWidget);
        }

        // Tap Monday (14) -> quick "Hoy" return pill appears.
        await tester.tap(find.text('14'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(selected, equals(DateTime(2026, 12, 14)));
        expect(find.text('Hoy'), findsOneWidget);

        // Tap "Hoy" pill -> snaps back to Dec 16.
        await tester.tap(find.text('Hoy'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(selected, equals(DateTime(2026, 12, 16)));
      },
    );
  });
}
