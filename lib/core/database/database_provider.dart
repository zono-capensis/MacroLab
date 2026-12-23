import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/biomarker_dao.dart';
import 'package:macrolab/core/database/daos/body_measurement_dao.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/food_dao.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/database/daos/user_profile_dao.dart';
import 'package:macrolab/core/database/daos/water_log_dao.dart';
import 'package:macrolab/core/database/daos/weight_log_dao.dart';
import 'package:macrolab/core/database/daos/workout_log_dao.dart';

/// Singleton provider for the local Drift [AppDatabase], automatically closed
/// when the provider container is disposed.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>(
  (Ref ref) {
    final AppDatabase database = AppDatabase();
    ref.onDispose(database.close);
    return database;
  },
);

/// Provider exposing [UserProfileDao].
final Provider<UserProfileDao> userProfileDaoProvider =
    Provider<UserProfileDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).userProfileDao,
);

/// Provider exposing [FoodDao].
final Provider<FoodDao> foodDaoProvider = Provider<FoodDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).foodDao,
);

/// Provider exposing [DailyLogDao].
final Provider<DailyLogDao> dailyLogDaoProvider = Provider<DailyLogDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).dailyLogDao,
);

/// Provider exposing [WeightLogDao].
final Provider<WeightLogDao> weightLogDaoProvider = Provider<WeightLogDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).weightLogDao,
);

/// Provider exposing [WaterLogDao].
final Provider<WaterLogDao> waterLogDaoProvider = Provider<WaterLogDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).waterLogDao,
);

/// Provider exposing [RecipeDao].
final Provider<RecipeDao> recipeDaoProvider = Provider<RecipeDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).recipeDao,
);

/// Provider exposing [BodyMeasurementDao].
final Provider<BodyMeasurementDao> bodyMeasurementDaoProvider =
    Provider<BodyMeasurementDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).bodyMeasurementDao,
);

/// Provider exposing [SupplementDao].
final Provider<SupplementDao> supplementDaoProvider = Provider<SupplementDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).supplementDao,
);

/// Provider exposing [WorkoutLogDao].
final Provider<WorkoutLogDao> workoutLogDaoProvider = Provider<WorkoutLogDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).workoutLogDao,
);

/// Provider exposing [MealGoalDao].
final Provider<MealGoalDao> mealGoalDaoProvider = Provider<MealGoalDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).mealGoalDao,
);

/// Provider exposing [BiomarkerDao].
final Provider<BiomarkerDao> biomarkerDaoProvider = Provider<BiomarkerDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).biomarkerDao,
);
