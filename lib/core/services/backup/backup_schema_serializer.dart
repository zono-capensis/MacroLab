import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/services/backup/backup_models.dart';

/// Handles versioned JSON serialization of the Drift database and atomic full
/// restores from validated [ParsedBackup] payloads.
class BackupSchemaSerializer {
  const BackupSchemaSerializer({this.currentVersion = 1});

  final int currentVersion;

  /// Serializes all MacroLab tables into a formatted, versioned JSON snapshot.
  Future<String> exportToJson(AppDatabase db) async {
    final UserProfile? profile = await db.userProfileDao.getProfile();

    final List<Food> allFoods = await db.select(db.foods).get();
    final Map<int, Food> foodById = <int, Food>{
      for (final Food food in allFoods) food.id: food,
    };

    final List<Food> customFoods =
        allFoods.where((Food f) => f.isCustom).toList();
    final List<Map<String, dynamic>> serializedCustomFoods =
        <Map<String, dynamic>>[];

    for (final Food food in customFoods) {
      final List<FoodUnit> units = await db.foodDao.getUnitsForFood(food.id);
      serializedCustomFoods.add(<String, dynamic>{
        'id': food.id,
        'nameEn': food.nameEn,
        'nameEs': food.nameEs,
        'brand': food.brand,
        'barcode': food.barcode,
        'category': food.category,
        'caloriesPer100g': food.caloriesPer100g,
        'proteinPer100g': food.proteinPer100g,
        'carbsPer100g': food.carbsPer100g,
        'fatsPer100g': food.fatsPer100g,
        'fiberPer100g': food.fiberPer100g,
        'sodiumMgPer100g': food.sodiumMgPer100g,
        'sugarPer100g': food.sugarPer100g,
        'saturatedFatPer100g': food.saturatedFatPer100g,
        'transFatGrams': food.transFatGrams,
        'cholesterolMg': food.cholesterolMg,
        'addedSugarGrams': food.addedSugarGrams,
        'vitaminDMcg': food.vitaminDMcg,
        'calciumMg': food.calciumMg,
        'ironMg': food.ironMg,
        'potassiumMg': food.potassiumMg,
        'vitaminB12Mcg': food.vitaminB12Mcg,
        'magnesiumMg': food.magnesiumMg,
        'zincMg': food.zincMg,
        'omega3Grams': food.omega3Grams,
        'source': food.source,
        'units': units
            .map(
              (FoodUnit unit) => <String, dynamic>{
                'unitNameEn': unit.unitNameEn,
                'unitNameEs': unit.unitNameEs,
                'gramsEquivalent': unit.gramsEquivalent,
              },
            )
            .toList(),
      });
    }

    final List<DailyLog> dailyLogs = await (db.select(db.dailyLogs)
          ..orderBy(<OrderingTerm Function($DailyLogsTable)>[
            ($DailyLogsTable tbl) => OrderingTerm.asc(tbl.logDate),
            ($DailyLogsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();

    final List<Map<String, dynamic>> serializedDailyLogs = dailyLogs.map((
      DailyLog log,
    ) {
      final Food? referencedFood =
          log.foodId != null ? foodById[log.foodId!] : null;
      return <String, dynamic>{
        'id': log.id,
        'logDate': log.logDate,
        'mealType': log.mealType,
        'foodId': log.foodId,
        'foodNameEn': referencedFood?.nameEn,
        'foodIsCustom': referencedFood?.isCustom ?? false,
        'quantity': log.quantity,
        'unitLabelEn': log.unitLabelEn,
        'unitLabelEs': log.unitLabelEs,
        'totalGrams': log.totalGrams,
        'customTitleEn': log.customTitleEn,
        'customTitleEs': log.customTitleEs,
        'quickCalories': log.quickCalories,
        'quickProtein': log.quickProtein,
        'quickCarbs': log.quickCarbs,
        'quickFats': log.quickFats,
        'quickFiber': log.quickFiber,
        'quickSodiumMg': log.quickSodiumMg,
        'createdAt': log.createdAt.toIso8601String(),
        'updatedAt': log.createdAt.toIso8601String(),
      };
    }).toList();

    final List<WeightLog> weightLogs = await (db.select(db.weightLogs)
          ..orderBy(<OrderingTerm Function($WeightLogsTable)>[
            ($WeightLogsTable tbl) => OrderingTerm.asc(tbl.logDate),
            ($WeightLogsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();

    final List<Recipe> allRecipes = await (db.select(db.recipes)
          ..orderBy(<OrderingTerm Function($RecipesTable)>[
            ($RecipesTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();
    final List<RecipeItem> allRecipeItems = await (db.select(db.recipeItems)
          ..orderBy(<OrderingTerm Function($RecipeItemsTable)>[
            ($RecipeItemsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();

    final List<Map<String, dynamic>> serializedRecipes = allRecipes.map((
      Recipe recipe,
    ) {
      final List<RecipeItem> items = allRecipeItems
          .where((RecipeItem item) => item.recipeId == recipe.id)
          .toList();
      return <String, dynamic>{
        'nameEn': recipe.nameEn,
        'nameEs': recipe.nameEs,
        'servings': recipe.servings,
        'totalCookedWeightGrams': recipe.totalCookedWeightGrams,
        'createdAt': recipe.createdAt.toIso8601String(),
        'items': items.map((RecipeItem item) {
          final Food? referenced = foodById[item.foodId];
          return <String, dynamic>{
            'foodId': item.foodId,
            'foodNameEn': referenced?.nameEn,
            'foodIsCustom': referenced?.isCustom ?? false,
            'quantity': item.quantity,
            'unitLabelEn': item.unitLabelEn,
            'unitLabelEs': item.unitLabelEs,
            'totalGrams': item.totalGrams,
          };
        }).toList(),
      };
    }).toList();

    final List<BodyMeasurement> bodyMeasurements =
        await (db.select(db.bodyMeasurements)
              ..orderBy(<OrderingTerm Function($BodyMeasurementsTable)>[
                ($BodyMeasurementsTable tbl) => OrderingTerm.asc(tbl.logDate),
                ($BodyMeasurementsTable tbl) => OrderingTerm.asc(tbl.id),
              ]))
            .get();

    final List<Supplement> allSupplements = await (db.select(db.supplements)
          ..orderBy(<OrderingTerm Function($SupplementsTable)>[
            ($SupplementsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();
    final List<SupplementLog> allSupplementLogs =
        await (db.select(db.supplementLogs)
              ..orderBy(<OrderingTerm Function($SupplementLogsTable)>[
                ($SupplementLogsTable tbl) => OrderingTerm.asc(tbl.logDate),
                ($SupplementLogsTable tbl) => OrderingTerm.asc(tbl.id),
              ]))
            .get();

    final List<Map<String, dynamic>> serializedSupplements =
        allSupplements.map((Supplement supplement) {
      final List<String> logDates = allSupplementLogs
          .where((SupplementLog log) => log.supplementId == supplement.id)
          .map((SupplementLog log) => log.logDate)
          .toList();
      return <String, dynamic>{
        'name': supplement.name,
        'doseLabel': supplement.doseLabel,
        'isActive': supplement.isActive,
        'logDates': logDates,
      };
    }).toList();

    final List<Biomarker> allBiomarkers = await (db.select(db.biomarkers)
          ..orderBy(<OrderingTerm Function($BiomarkersTable)>[
            ($BiomarkersTable tbl) => OrderingTerm.asc(tbl.measuredAt),
            ($BiomarkersTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();

    final List<WaterLog> waterLogs = await (db.select(db.waterLogs)
          ..orderBy(<OrderingTerm Function($WaterLogsTable)>[
            ($WaterLogsTable tbl) => OrderingTerm.asc(tbl.logDate),
            ($WaterLogsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();

    final List<MealGoal> allMealGoals = await db.select(db.mealGoals).get();

    final List<WorkoutLog> allWorkouts = await (db.select(db.workoutLogs)
          ..orderBy(<OrderingTerm Function($WorkoutLogsTable)>[
            ($WorkoutLogsTable tbl) => OrderingTerm.asc(tbl.logDate),
            ($WorkoutLogsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();

    final Map<String, dynamic> payload = <String, dynamic>{
      'version': currentVersion,
      'syncFormat': 'incremental_v1',
      'exportedAt': DateTime.now().toIso8601String(),
      'userProfile': profile == null
          ? null
          : <String, dynamic>{
              'age': profile.age,
              'sex': profile.sex,
              'heightCm': profile.heightCm,
              'currentWeightKg': profile.currentWeightKg,
              'targetWeightKg': profile.targetWeightKg,
              'activityLevel': profile.activityLevel,
              'goal': profile.goal,
              'dailyCalories': profile.dailyCalories,
              'proteinGrams': profile.proteinGrams,
              'carbsGrams': profile.carbsGrams,
              'fatsGrams': profile.fatsGrams,
              'dailyWaterGoalMl': profile.dailyWaterGoalMl,
              'dailySodiumLimitMg': profile.dailySodiumLimitMg,
              'trainingDaysMask': profile.trainingDaysMask,
              'trainingDayCalorieBonus': profile.trainingDayCalorieBonus,
              'trainingDayCarbBonusGrams': profile.trainingDayCarbBonusGrams,
              'lastCoachingCheckDate': profile.lastCoachingCheckDate,
              'adaptiveCalorieAdjustment': profile.adaptiveCalorieAdjustment,
              'updatedAt': profile.updatedAt.toIso8601String(),
            },
      'customFoods': serializedCustomFoods,
      'dailyLogs': serializedDailyLogs,
      'weightLogs': weightLogs
          .map(
            (WeightLog entry) => <String, dynamic>{
              'id': entry.id,
              'logDate': entry.logDate,
              'weightKg': entry.weightKg,
              'note': entry.note,
            },
          )
          .toList(),
      'waterLogs': waterLogs
          .map(
            (WaterLog entry) => <String, dynamic>{
              'id': entry.id,
              'logDate': entry.logDate,
              'amountMl': entry.amountMl,
              'createdAt': entry.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'mealGoals': allMealGoals
          .map(
            (MealGoal goal) => <String, dynamic>{
              'mealType': goal.mealType,
              'targetCalories': goal.targetCalories,
              'minProteinGrams': goal.minProteinGrams,
              'updatedAt': goal.updatedAt.toIso8601String(),
            },
          )
          .toList(),
      'workoutLogs': allWorkouts
          .map(
            (WorkoutLog w) => <String, dynamic>{
              'fingerprint': w.fingerprint,
              'logDate': w.logDate,
              'workoutType': w.workoutType,
              'durationMinutes': w.durationMinutes,
              'volumeKg': w.volumeKg,
              'estimatedCalories': w.estimatedCalories,
              'readinessScore': w.readinessScore,
              'source': w.source,
              'importedAt': w.importedAt.toIso8601String(),
            },
          )
          .toList(),
      'recipes': serializedRecipes,
      'bodyMeasurements': bodyMeasurements
          .map(
            (BodyMeasurement entry) => <String, dynamic>{
              'logDate': entry.logDate,
              'waistCm': entry.waistCm,
              'neckCm': entry.neckCm,
              'hipCm': entry.hipCm,
              'estimatedBodyFatPct': entry.estimatedBodyFatPct,
            },
          )
          .toList(),
      'supplements': serializedSupplements,
      'biomarkers': allBiomarkers
          .map(
            (Biomarker b) => <String, dynamic>{
              'id': b.id,
              'type': b.type,
              'name': b.name,
              'value': b.value,
              'unit': b.unit,
              'referenceMin': b.referenceMin,
              'referenceMax': b.referenceMax,
              'measuredAt': b.measuredAt,
              'notes': b.notes,
              'createdAt': b.createdAt.toIso8601String(),
              'updatedAt': b.createdAt.toIso8601String(),
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Replaces user data in [db] with [parsed] inside an atomic Drift
  /// transaction.
  Future<void> restoreAtomically(AppDatabase db, ParsedBackup parsed) async {
    await db.transaction(() async {
      await db.delete(db.dailyLogs).go();
      await db.delete(db.weightLogs).go();
      await db.delete(db.recipeItems).go();
      await db.delete(db.recipes).go();
      await db.delete(db.bodyMeasurements).go();
      await db.delete(db.supplementLogs).go();
      await db.delete(db.supplements).go();
      await db.delete(db.biomarkers).go();
      await db.delete(db.userProfiles).go();
      await (db.delete(db.foods)
            ..where(($FoodsTable tbl) => tbl.isCustom.equals(true)))
          .go();

      if (parsed.profile != null) {
        await db.into(db.userProfiles).insert(parsed.profile!);
      }

      final Map<int, int> customFoodIdMap = <int, int>{};
      for (final ParsedCustomFood custom in parsed.customFoods) {
        final int insertedId = await db.into(db.foods).insert(custom.food);
        if (custom.originalId != null) {
          customFoodIdMap[custom.originalId!] = insertedId;
        }
        for (final FoodUnitsCompanion unit in custom.units) {
          await db.into(db.foodUnits).insert(
                unit.copyWith(foodId: Value<int>(insertedId)),
              );
        }
      }

      final List<Food> availableFoods = await db.select(db.foods).get();
      final Map<int, Food> foodById = <int, Food>{
        for (final Food food in availableFoods) food.id: food,
      };
      final Map<String, Food> baseFoodByNameEn = <String, Food>{
        for (final Food food in availableFoods)
          if (!food.isCustom) food.nameEn.toLowerCase(): food,
      };

      for (final ParsedDailyLog log in parsed.dailyLogs) {
        if (log.foodId == null) {
          await db.into(db.dailyLogs).insert(
                log.companion.copyWith(foodId: const Value<int?>(null)),
              );
          continue;
        }

        int? resolvedFoodId;
        if (log.foodIsCustom) {
          resolvedFoodId = customFoodIdMap[log.foodId!];
        } else {
          if (log.foodNameEn != null) {
            resolvedFoodId =
                baseFoodByNameEn[log.foodNameEn!.toLowerCase()]?.id;
          }
          resolvedFoodId ??= foodById[log.foodId!]?.id;
        }

        if (resolvedFoodId == null) {
          throw BackupFormatException(
            'Could not resolve referenced food (id=${log.foodId}) for daily log.',
          );
        }

        await db.into(db.dailyLogs).insert(
              log.companion.copyWith(foodId: Value<int?>(resolvedFoodId)),
            );
      }

      for (final WeightLogsCompanion weight in parsed.weightLogs) {
        await db.into(db.weightLogs).insert(weight);
      }

      for (final ParsedRecipe recipe in parsed.recipes) {
        final int recipeId = await db.into(db.recipes).insert(recipe.recipe);
        for (final ParsedRecipeItem item in recipe.items) {
          int? resolvedFoodId;
          if (item.foodIsCustom) {
            resolvedFoodId = customFoodIdMap[item.foodId];
          } else {
            if (item.foodNameEn != null) {
              resolvedFoodId =
                  baseFoodByNameEn[item.foodNameEn!.toLowerCase()]?.id;
            }
            resolvedFoodId ??= foodById[item.foodId]?.id;
          }
          if (resolvedFoodId == null) {
            continue;
          }
          await db.into(db.recipeItems).insert(
                item.companion.copyWith(
                  recipeId: Value<int>(recipeId),
                  foodId: Value<int>(resolvedFoodId),
                ),
              );
        }
      }

      for (final BodyMeasurementsCompanion measurement
          in parsed.bodyMeasurements) {
        await db.into(db.bodyMeasurements).insert(measurement);
      }

      for (final ParsedSupplement sup in parsed.supplements) {
        final int supId = await db.into(db.supplements).insert(sup.supplement);
        for (final String logDate in sup.logDates) {
          await db.into(db.supplementLogs).insert(
                SupplementLogsCompanion.insert(
                  supplementId: supId,
                  logDate: logDate,
                ),
              );
        }
      }

      for (final BiomarkersCompanion biomarker in parsed.biomarkers) {
        await db.into(db.biomarkers).insert(biomarker);
      }
    });
  }
}
