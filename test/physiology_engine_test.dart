import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

UserProfile _makeProfile({
  String sex = 'male',
  String goal = 'lose',
  double dailyCalories = 2200.0,
  double proteinGrams = 160.0,
  double carbsGrams = 240.0,
  double fatsGrams = 60.0,
  String trainingDaysMask = '1,3,5',
  double trainingDayCalorieBonus = 250.0,
  double trainingDayCarbBonusGrams = 60.0,
  double adaptiveCalorieAdjustment = 0.0,
  String? lastCoachingCheckDate,
}) {
  return UserProfile(
    id: 1,
    age: 29,
    sex: sex,
    heightCm: 178.0,
    currentWeightKg: 80.0,
    targetWeightKg: 75.0,
    activityLevel: 'moderate',
    goal: goal,
    dailyCalories: dailyCalories,
    proteinGrams: proteinGrams,
    carbsGrams: carbsGrams,
    fatsGrams: fatsGrams,
    dailyWaterGoalMl: 2800,
    dailySodiumLimitMg: 2300.0,
    trainingDaysMask: trainingDaysMask,
    trainingDayCalorieBonus: trainingDayCalorieBonus,
    trainingDayCarbBonusGrams: trainingDayCarbBonusGrams,
    lastCoachingCheckDate: lastCoachingCheckDate,
    adaptiveCalorieAdjustment: adaptiveCalorieAdjustment,
    updatedAt: DateTime(2026, 12, 15),
  );
}

Map<String, double> _buildLoggedDays({
  required DateTime referenceToday,
  required int count,
  double dailyKcal = 2150.0,
}) {
  final Map<String, double> map = <String, double>{};
  for (int i = 0; i < count; i++) {
    final DateTime d = DateTime(
      referenceToday.year,
      referenceToday.month,
      referenceToday.day - i,
    );
    map[formatIsoDate(d)] = dailyKcal;
  }
  return map;
}

void main() {
  group('PhysiologyEngine — U.S. Navy Body Composition', () {
    test('calculates male body fat % and lean body mass accurately', () {
      // Male: 178 cm, 80 kg, waist 86 cm, neck 39 cm -> ~16.5% BF
      final BodyCompositionEstimate? est =
          PhysiologyEngine.estimateBodyComposition(
        sex: Sex.male,
        heightCm: 178.0,
        weightKg: 80.0,
        waistCm: 86.0,
        neckCm: 39.0,
      );

      expect(est, isNotNull);
      expect(est!.bodyFatPercent, closeTo(16.5, 0.6));
      expect(est.fatMassKg + est.leanBodyMassKg, closeTo(80.0, 0.001));
      expect(est.leanBodyMassKg, closeTo(66.8, 0.6));
    });

    test('calculates female body fat % requiring hip circumference', () {
      // Missing hip returns null for women.
      expect(
        PhysiologyEngine.estimateBodyComposition(
          sex: Sex.female,
          heightCm: 165.0,
          weightKg: 62.0,
          waistCm: 74.0,
          neckCm: 33.0,
        ),
        isNull,
      );

      final BodyCompositionEstimate? est =
          PhysiologyEngine.estimateBodyComposition(
        sex: Sex.female,
        heightCm: 165.0,
        weightKg: 62.0,
        waistCm: 74.0,
        neckCm: 33.0,
        hipCm: 98.0,
      );

      expect(est, isNotNull);
      expect(est!.bodyFatPercent, closeTo(27.5, 1.0));
      expect(est.leanBodyMassKg, closeTo(44.9, 0.8));
    });
  });

  group('PhysiologyEngine — Calorie & Carb Cycling', () {
    test(
      'applies training-day calorie/carb bonus on configured weekdays and adaptive adjustment every day',
      () {
        final UserProfile profile = _makeProfile(
          dailyCalories: 2200.0,
          carbsGrams: 240.0,
          trainingDaysMask: '1,3,5',
          trainingDayCalorieBonus: 250.0,
          trainingDayCarbBonusGrams: 60.0,
          adaptiveCalorieAdjustment: -100.0,
        );

        // Monday Dec 14, 2026 -> training day (weekday = 1)
        final EffectiveDailyTargets monday =
            PhysiologyEngine.calculateEffectiveTargetsForDate(
          profile: profile,
          date: DateTime(2026, 12, 14),
        );
        expect(monday.isTrainingDay, isTrue);
        expect(monday.calories, closeTo(2350.0, 0.01)); // 2200 + 250 - 100
        expect(monday.carbsGrams, closeTo(275.0, 0.01)); // 240 + 60 - 25

        // Tuesday Dec 15, 2026 -> rest day (weekday = 2)
        final EffectiveDailyTargets tuesday =
            PhysiologyEngine.calculateEffectiveTargetsForDate(
          profile: profile,
          date: DateTime(2026, 12, 15),
        );
        expect(tuesday.isTrainingDay, isFalse);
        expect(tuesday.calories, closeTo(2100.0, 0.01)); // 2200 - 100
        expect(tuesday.carbsGrams, closeTo(215.0, 0.01)); // 240 - 25

        // Verify weeklyAdherence uses each day's cycled calorie target.
        final List<DayAdherenceSummary> week = buildWeeklyAdherence(
          weekStartMonday: DateTime(2026, 12, 14),
          profile: profile,
          logs: const <DailyLogWithFood>[],
        );
        expect(week[0].targetCalories, closeTo(2350.0, 0.01)); // Mon
        expect(week[1].targetCalories, closeTo(2100.0, 0.01)); // Tue
        expect(week[2].targetCalories, closeTo(2350.0, 0.01)); // Wed
      },
    );
  });

  group('PhysiologyEngine — Adaptive Weekly Coaching', () {
    final DateTime today = DateTime(2026, 12, 15);

    test('suggests -150 kcal when fat loss stalls despite >=80% adherence', () {
      final UserProfile profile = _makeProfile(goal: 'lose');
      final List<WeightLog> stalledWeights = <WeightLog>[
        const WeightLog(id: 1, logDate: '2026-12-02', weightKg: 80.0),
        const WeightLog(id: 2, logDate: '2026-12-06', weightKg: 80.1),
        const WeightLog(id: 3, logDate: '2026-12-10', weightKg: 80.0),
        const WeightLog(id: 4, logDate: '2026-12-15', weightKg: 79.95),
      ];

      final AdaptiveCoachingRecommendation? rec =
          PhysiologyEngine.evaluateAdaptiveCoaching(
        profile: profile,
        weightLogs: stalledWeights,
        dailyCaloriesByDate: _buildLoggedDays(referenceToday: today, count: 13),
        referenceToday: today,
      );

      expect(rec, isNotNull);
      expect(rec!.suggestedDeltaCalories, equals(-150.0));
      expect(rec.reason, equals(CoachingReason.loseTooSlow));
      expect(rec.adherenceRatio, greaterThanOrEqualTo(0.80));
    });

    test('returns null when logging adherence is below 80%', () {
      final UserProfile profile = _makeProfile(goal: 'lose');
      final List<WeightLog> stalledWeights = <WeightLog>[
        const WeightLog(id: 1, logDate: '2026-12-02', weightKg: 80.0),
        const WeightLog(id: 2, logDate: '2026-12-15', weightKg: 80.0),
      ];

      // Only 9/14 days logged (~64%) -> should not trigger adjustment.
      final AdaptiveCoachingRecommendation? rec =
          PhysiologyEngine.evaluateAdaptiveCoaching(
        profile: profile,
        weightLogs: stalledWeights,
        dailyCaloriesByDate: _buildLoggedDays(referenceToday: today, count: 9),
        referenceToday: today,
      );

      expect(rec, isNull);
    });

    test('suggests +150 kcal when muscle gain pace is too slow', () {
      final UserProfile profile = _makeProfile(goal: 'gain');
      final List<WeightLog> flatWeights = <WeightLog>[
        const WeightLog(id: 1, logDate: '2026-12-02', weightKg: 70.0),
        const WeightLog(id: 2, logDate: '2026-12-15', weightKg: 70.0),
      ];

      final AdaptiveCoachingRecommendation? rec =
          PhysiologyEngine.evaluateAdaptiveCoaching(
        profile: profile,
        weightLogs: flatWeights,
        dailyCaloriesByDate: _buildLoggedDays(referenceToday: today, count: 14),
        referenceToday: today,
      );

      expect(rec, isNotNull);
      expect(rec!.suggestedDeltaCalories, equals(150.0));
      expect(rec.reason, equals(CoachingReason.gainTooSlow));
    });

    test('respects 7-day cooldown after lastCoachingCheckDate', () {
      final UserProfile profile = _makeProfile(
        goal: 'lose',
        lastCoachingCheckDate: '2026-12-12',
      );
      final List<WeightLog> stalledWeights = <WeightLog>[
        const WeightLog(id: 1, logDate: '2026-12-02', weightKg: 80.0),
        const WeightLog(id: 2, logDate: '2026-12-15', weightKg: 80.0),
      ];

      expect(
        PhysiologyEngine.evaluateAdaptiveCoaching(
          profile: profile,
          weightLogs: stalledWeights,
          dailyCaloriesByDate: _buildLoggedDays(referenceToday: today, count: 14),
          referenceToday: today,
        ),
        isNull,
      );
    });
  });

  group('Phase 10 DAOs & Schema v5', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('SupplementDao creates, toggles daily check-offs, and cascades delete',
        () async {
      final int creatineId = await db.supplementDao.addSupplement(
        name: 'Creatine',
        doseLabel: '5 g',
      );

      final List<SupplementDailyStatus> initial = await db.supplementDao
          .watchActiveSupplementsForDate('2026-12-15')
          .first;
      expect(initial, hasLength(1));
      expect(initial.first.taken, isFalse);

      final bool takenNow = await db.supplementDao.toggleSupplementForDate(
        supplementId: creatineId,
        dateIso: '2026-12-15',
      );
      expect(takenNow, isTrue);

      final List<SupplementDailyStatus> afterToggle = await db.supplementDao
          .watchActiveSupplementsForDate('2026-12-15')
          .first;
      expect(afterToggle.first.taken, isTrue);

      // Different date stays unchecked.
      final List<SupplementDailyStatus> nextDay = await db.supplementDao
          .watchActiveSupplementsForDate('2026-12-16')
          .first;
      expect(nextDay.first.taken, isFalse);

      await db.supplementDao.deleteSupplement(creatineId);
      expect(
        await db.supplementDao
            .watchActiveSupplementsForDate('2026-12-15')
            .first,
        isEmpty,
      );
    });

    test('BodyMeasurementDao stores and streams measurements chronologically',
        () async {
      await db.bodyMeasurementDao.addMeasurement(
        BodyMeasurementsCompanion.insert(
          logDate: '2026-12-15',
          waistCm: const Value<double?>(85.0),
          neckCm: const Value<double?>(39.0),
          estimatedBodyFatPct: const Value<double?>(15.8),
        ),
      );
      await db.bodyMeasurementDao.addMeasurement(
        BodyMeasurementsCompanion.insert(
          logDate: '2026-12-01',
          waistCm: const Value<double?>(87.0),
          neckCm: const Value<double?>(39.0),
          estimatedBodyFatPct: const Value<double?>(17.1),
        ),
      );

      final List<BodyMeasurement> rows =
          await db.bodyMeasurementDao.watchMeasurements().first;
      expect(rows, hasLength(2));
      expect(rows.first.logDate, equals('2026-12-01'));
      expect(rows.last.logDate, equals('2026-12-15'));
      expect(rows.last.estimatedBodyFatPct, closeTo(15.8, 0.01));
    });
  });
}
