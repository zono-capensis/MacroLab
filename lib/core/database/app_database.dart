import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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
import 'package:macrolab/core/database/database_seeder.dart';
import 'package:macrolab/core/database/tables/biomarkers.dart';
import 'package:macrolab/core/database/tables/body_measurements.dart';
import 'package:macrolab/core/database/tables/daily_logs.dart';
import 'package:macrolab/core/database/tables/food_units.dart';
import 'package:macrolab/core/database/tables/foods.dart';
import 'package:macrolab/core/database/tables/meal_goals.dart';
import 'package:macrolab/core/database/tables/recipe_items.dart';
import 'package:macrolab/core/database/tables/recipes.dart';
import 'package:macrolab/core/database/tables/supplement_logs.dart';
import 'package:macrolab/core/database/tables/supplements.dart';
import 'package:macrolab/core/database/tables/user_profiles.dart';
import 'package:macrolab/core/database/tables/water_logs.dart';
import 'package:macrolab/core/database/tables/weight_logs.dart';
import 'package:macrolab/core/database/tables/workout_logs.dart';

part 'app_database.g.dart';

/// Local offline-first SQLite database for MacroLab managed by Drift.
@DriftDatabase(
  tables: <Type>[
    UserProfiles,
    Foods,
    FoodUnits,
    DailyLogs,
    WeightLogs,
    WaterLogs,
    Recipes,
    RecipeItems,
    BodyMeasurements,
    Supplements,
    SupplementLogs,
    WorkoutLogs,
    MealGoals,
    Biomarkers,
  ],
  daos: <Type>[
    UserProfileDao,
    FoodDao,
    DailyLogDao,
    WeightLogDao,
    WaterLogDao,
    RecipeDao,
    BodyMeasurementDao,
    SupplementDao,
    WorkoutLogDao,
    MealGoalDao,
    BiomarkerDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_foods_barcode ON foods (barcode)',
          );
          await DatabaseSeeder(this).seed();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(foods, foods.barcode);
            await m.addColumn(foods, foods.sodiumMgPer100g);
            await m.addColumn(foods, foods.sugarPer100g);
            await m.addColumn(foods, foods.saturatedFatPer100g);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_foods_barcode ON foods (barcode)',
            );
            await m.createTable(waterLogs);
            await m.addColumn(userProfiles, userProfiles.dailyWaterGoalMl);
            await m.addColumn(userProfiles, userProfiles.dailySodiumLimitMg);
            await customStatement(
              'UPDATE user_profiles '
              'SET daily_water_goal_ml = CAST(ROUND(current_weight_kg * 35.0) AS INTEGER)',
            );
          }
          if (from < 3) {
            await m.createTable(recipes);
            await m.createTable(recipeItems);
          }
          if (from < 4) {
            await m.addColumn(foods, foods.rawToCookedRatio);
            await customStatement('PRAGMA foreign_keys = OFF');
            try {
              await customStatement('''
                CREATE TABLE daily_logs_v4 (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  log_date TEXT NOT NULL,
                  meal_type TEXT NOT NULL,
                  food_id INTEGER NULL,
                  quantity REAL NOT NULL,
                  unit_label_en TEXT NOT NULL,
                  unit_label_es TEXT NOT NULL,
                  total_grams REAL NOT NULL,
                  custom_title_en TEXT NULL,
                  custom_title_es TEXT NULL,
                  quick_calories REAL NULL,
                  quick_protein REAL NULL,
                  quick_carbs REAL NULL,
                  quick_fats REAL NULL,
                  quick_sodium_mg REAL NULL,
                  created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
                  FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE CASCADE
                )
              ''');
              await customStatement('''
                INSERT INTO daily_logs_v4 (
                  id, log_date, meal_type, food_id, quantity,
                  unit_label_en, unit_label_es, total_grams, created_at
                )
                SELECT
                  id, log_date, meal_type, food_id, quantity,
                  unit_label_en, unit_label_es, total_grams, created_at
                FROM daily_logs
              ''');
              await customStatement('DROP TABLE daily_logs');
              await customStatement(
                'ALTER TABLE daily_logs_v4 RENAME TO daily_logs',
              );
            } finally {
              await customStatement('PRAGMA foreign_keys = ON');
            }
          }
          if (from < 5) {
            await m.addColumn(userProfiles, userProfiles.trainingDaysMask);
            await m.addColumn(
              userProfiles,
              userProfiles.trainingDayCalorieBonus,
            );
            await m.addColumn(
              userProfiles,
              userProfiles.trainingDayCarbBonusGrams,
            );
            await m.addColumn(
              userProfiles,
              userProfiles.lastCoachingCheckDate,
            );
            await m.addColumn(
              userProfiles,
              userProfiles.adaptiveCalorieAdjustment,
            );
            await m.createTable(bodyMeasurements);
            await m.createTable(supplements);
            await m.createTable(supplementLogs);
          }
          if (from >= 3 && from < 6) {
            await m.addColumn(recipes, recipes.totalCookedWeightGrams);
          }
          if (from < 7) {
            await m.addColumn(foods, foods.transFatGrams);
            await m.addColumn(foods, foods.cholesterolMg);
            await m.addColumn(foods, foods.addedSugarGrams);
            await m.addColumn(foods, foods.vitaminDMcg);
            await m.addColumn(foods, foods.calciumMg);
            await m.addColumn(foods, foods.ironMg);
            await m.addColumn(foods, foods.potassiumMg);
          }
          if (from < 8) {
            await m.createTable(workoutLogs);
          }
          if (from < 9) {
            await m.createTable(mealGoals);
          }
          if (from < 10) {
            await m.addColumn(dailyLogs, dailyLogs.quickFiber);
          }
          if (from < 11) {
            await m.createTable(biomarkers);
            await m.addColumn(foods, foods.vitaminB12Mcg);
            await m.addColumn(foods, foods.magnesiumMg);
            await m.addColumn(foods, foods.zincMg);
            await m.addColumn(foods, foods.omega3Grams);
          }
          if (from < 12) {
            await m.addColumn(foods, foods.source);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          if (!details.wasCreated) {
            await DatabaseSeeder(this).seedInitialCatalogIfNeeded();
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'macrolab_db');
  }
}
