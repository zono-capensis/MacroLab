import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';

/// Immutable form state for the onboarding wizard, computing live [MacroTargets].
class OnboardingState {
  const OnboardingState({
    this.sex = Sex.male,
    this.age = 28,
    this.heightCm = 175.0,
    this.currentWeightKg = 75.0,
    this.targetWeightKg = 72.0,
    this.activityLevel = ActivityLevel.moderate,
    this.goal = FitnessGoal.maintain,
    this.isSaving = false,
  });

  static const int minAge = 13;
  static const int maxAge = 100;
  static const double minHeightCm = 100.0;
  static const double maxHeightCm = 250.0;
  static const double minWeightKg = 30.0;
  static const double maxWeightKg = 300.0;

  final Sex sex;
  final int? age;
  final double? heightCm;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final ActivityLevel activityLevel;
  final FitnessGoal goal;
  final bool isSaving;

  static bool isValidAge(int? value) =>
      value != null && value >= minAge && value <= maxAge;

  static bool isValidHeight(double? value) =>
      value != null && value >= minHeightCm && value <= maxHeightCm;

  static bool isValidWeight(double? value) =>
      value != null && value >= minWeightKg && value <= maxWeightKg;

  /// Live calculated targets when biometrics are valid; `null` otherwise.
  MacroTargets? get targets {
    if (!isValidAge(age) ||
        !isValidHeight(heightCm) ||
        !isValidWeight(currentWeightKg)) {
      return null;
    }

    return NutritionCalculator.calculateTargets(
      sex: sex,
      age: age!,
      heightCm: heightCm!,
      weightKg: currentWeightKg!,
      activityLevel: activityLevel,
      goal: goal,
    );
  }

  OnboardingState copyWith({
    Sex? sex,
    int? Function()? age,
    double? Function()? heightCm,
    double? Function()? currentWeightKg,
    double? Function()? targetWeightKg,
    ActivityLevel? activityLevel,
    FitnessGoal? goal,
    bool? isSaving,
  }) {
    return OnboardingState(
      sex: sex ?? this.sex,
      age: age != null ? age() : this.age,
      heightCm: heightCm != null ? heightCm() : this.heightCm,
      currentWeightKg:
          currentWeightKg != null ? currentWeightKg() : this.currentWeightKg,
      targetWeightKg:
          targetWeightKg != null ? targetWeightKg() : this.targetWeightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

/// Manages onboarding form inputs, live macro calculations, and local persistence.
class OnboardingController extends AutoDisposeNotifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setSex(Sex sex) {
    state = state.copyWith(sex: sex);
  }

  void setAge(int? age) {
    state = state.copyWith(age: () => age);
  }

  void setHeightCm(double? heightCm) {
    state = state.copyWith(heightCm: () => heightCm);
  }

  void setCurrentWeightKg(double? weightKg) {
    state = state.copyWith(currentWeightKg: () => weightKg);
  }

  void setTargetWeightKg(double? weightKg) {
    state = state.copyWith(targetWeightKg: () => weightKg);
  }

  void setActivityLevel(ActivityLevel activityLevel) {
    state = state.copyWith(activityLevel: activityLevel);
  }

  void setGoal(FitnessGoal goal) {
    state = state.copyWith(goal: goal);
  }

  /// Persists the calculated profile and logs the initial weight entry locally.
  Future<bool> saveProfile() async {
    final MacroTargets? computed = state.targets;
    if (computed == null || !OnboardingState.isValidWeight(state.targetWeightKg)) {
      return false;
    }

    state = state.copyWith(isSaving: true);
    try {
      final String todayIso = formatIsoDate(DateTime.now());

      await ref.read(userProfileDaoProvider).upsertProfile(
            UserProfilesCompanion.insert(
              age: state.age!,
              sex: state.sex.storageValue,
              heightCm: state.heightCm!,
              currentWeightKg: state.currentWeightKg!,
              targetWeightKg: state.targetWeightKg!,
              activityLevel: state.activityLevel.storageValue,
              goal: state.goal.storageValue,
              dailyCalories: computed.calories,
              proteinGrams: computed.proteinGrams,
              carbsGrams: computed.carbsGrams,
              fatsGrams: computed.fatsGrams,
              dailyWaterGoalMl: Value<int>(computed.waterGoalMl),
            ),
          );

      await ref.read(weightLogDaoProvider).addWeightLog(
            WeightLogsCompanion.insert(
              logDate: todayIso,
              weightKg: state.currentWeightKg!,
            ),
          );

      return true;
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }
}

final AutoDisposeNotifierProvider<OnboardingController, OnboardingState>
    onboardingControllerProvider =
    AutoDisposeNotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
