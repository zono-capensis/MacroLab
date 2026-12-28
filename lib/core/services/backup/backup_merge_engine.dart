import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/services/backup/backup_models.dart';

/// Performs idempotent incremental merges of [ParsedBackup] payloads into the
/// local Drift database, resolving conflicts by `id` / natural key and
/// `updatedAt` timestamp (newest wins).
class BackupMergeEngine {
  const BackupMergeEngine();

  /// Merges [parsed] into [db] inside a single Drift transaction without wiping
  /// existing local records.
  Future<SyncMergeReport> merge(AppDatabase db, ParsedBackup parsed) async {
    bool profileUpdated = false;
    int customFoodsAdded = 0;
    int dailyLogsAdded = 0;
    int dailyLogsUpdated = 0;
    int weightLogsAdded = 0;
    int weightLogsUpdated = 0;
    int waterLogsAdded = 0;
    int recipesAdded = 0;
    int measurementsAdded = 0;
    int supplementsAdded = 0;
    int workoutsAdded = 0;
    int mealGoalsUpdated = 0;
    int biomarkersAdded = 0;
    int biomarkersUpdated = 0;
    int conflictsResolvedByNewer = 0;

    await db.transaction(() async {
      // 1. UserProfile merge (newest updatedAt wins).
      if (parsed.profile != null) {
        final UserProfile? localProfile = await db.userProfileDao.getProfile();
        final DateTime remoteUpdatedAt = parsed.profile!.updatedAt.present
            ? parsed.profile!.updatedAt.value
            : DateTime.fromMillisecondsSinceEpoch(0);
        if (localProfile == null) {
          await db.into(db.userProfiles).insert(parsed.profile!);
          profileUpdated = true;
        } else if (remoteUpdatedAt.isAfter(localProfile.updatedAt)) {
          await (db.update(db.userProfiles)
                ..where(($UserProfilesTable t) => t.id.equals(localProfile.id)))
              .write(parsed.profile!);
          profileUpdated = true;
          conflictsResolvedByNewer++;
        }
      }

      // 2. Custom Foods merge (deduplicate by barcode or normalized nameEn).
      final List<Food> existingFoods = await db.select(db.foods).get();
      final Map<String, Food> existingCustomByKey = <String, Food>{
        for (final Food f in existingFoods.where((Food f) => f.isCustom))
          customFoodKey(f.nameEn, f.barcode): f,
      };
      final Map<int, int> customFoodIdMap = <int, int>{};

      for (final ParsedCustomFood custom in parsed.customFoods) {
        final String key = customFoodKey(
          custom.food.nameEn.value,
          custom.food.barcode.present ? custom.food.barcode.value : null,
        );
        final Food? existing = existingCustomByKey[key];
        if (existing != null) {
          if (custom.originalId != null) {
            customFoodIdMap[custom.originalId!] = existing.id;
          }
          continue;
        }
        final int insertedId = await db.into(db.foods).insert(custom.food);
        if (custom.originalId != null) {
          customFoodIdMap[custom.originalId!] = insertedId;
        }
        for (final FoodUnitsCompanion unit in custom.units) {
          await db.into(db.foodUnits).insert(
                unit.copyWith(foodId: Value<int>(insertedId)),
              );
        }
        customFoodsAdded++;
      }

      final List<Food> availableFoods = await db.select(db.foods).get();
      final Map<int, Food> foodById = <int, Food>{
        for (final Food f in availableFoods) f.id: f,
      };
      final Map<String, Food> baseFoodByNameEn = <String, Food>{
        for (final Food f in availableFoods.where((Food f) => !f.isCustom))
          f.nameEn.toLowerCase(): f,
      };

      // 3. Daily Logs merge (deduplicate by id/fingerprint; newer updatedAt wins).
      final List<DailyLog> existingLogs = await db.select(db.dailyLogs).get();
      final Map<int, DailyLog> localLogById = <int, DailyLog>{
        for (final DailyLog l in existingLogs) l.id: l,
      };
      final Set<String> localLogFingerprints = <String>{
        for (final DailyLog l in existingLogs)
          dailyLogFingerprint(
            logDate: l.logDate,
            mealType: l.mealType,
            foodNameOrTitle: l.foodId != null
                ? (foodById[l.foodId!]?.nameEn ?? 'id:${l.foodId}')
                : (l.customTitleEn ?? l.unitLabelEn),
            totalGrams: l.totalGrams,
            quickCalories: l.quickCalories,
            createdAt: l.createdAt,
          ),
      };

      for (final ParsedDailyLog incoming in parsed.dailyLogs) {
        int? resolvedFoodId;
        if (incoming.foodId != null) {
          if (incoming.foodIsCustom) {
            resolvedFoodId = customFoodIdMap[incoming.foodId!];
          } else {
            if (incoming.foodNameEn != null) {
              resolvedFoodId =
                  baseFoodByNameEn[incoming.foodNameEn!.toLowerCase()]?.id;
            }
            resolvedFoodId ??= foodById[incoming.foodId!]?.id;
          }
          if (resolvedFoodId == null) {
            continue;
          }
        }

        final DateTime incomingTs = incoming.updatedAt ??
            (incoming.companion.createdAt.present
                ? incoming.companion.createdAt.value
                : DateTime.fromMillisecondsSinceEpoch(0));
        final String fp = dailyLogFingerprint(
          logDate: incoming.companion.logDate.value,
          mealType: incoming.companion.mealType.value,
          foodNameOrTitle: resolvedFoodId != null
              ? (foodById[resolvedFoodId]?.nameEn ?? 'id:$resolvedFoodId')
              : (incoming.companion.customTitleEn.present
                  ? (incoming.companion.customTitleEn.value ??
                      incoming.companion.unitLabelEn.value)
                  : incoming.companion.unitLabelEn.value),
          totalGrams: incoming.companion.totalGrams.value,
          quickCalories: incoming.companion.quickCalories.present
              ? incoming.companion.quickCalories.value
              : null,
          createdAt: incomingTs,
        );

        if (localLogFingerprints.contains(fp)) {
          continue;
        }

        final DailyLog? sameIdLocal = incoming.originalId != null
            ? localLogById[incoming.originalId!]
            : null;
        if (sameIdLocal != null &&
            sameIdLocal.logDate == incoming.companion.logDate.value &&
            sameIdLocal.mealType == incoming.companion.mealType.value &&
            sameIdLocal.foodId == resolvedFoodId) {
          if (incomingTs.isAfter(sameIdLocal.createdAt)) {
            await (db.update(db.dailyLogs)
                  ..where(($DailyLogsTable t) => t.id.equals(sameIdLocal.id)))
                .write(
              incoming.companion.copyWith(
                foodId: Value<int?>(resolvedFoodId),
                createdAt: Value<DateTime>(incomingTs),
              ),
            );
            dailyLogsUpdated++;
            conflictsResolvedByNewer++;
          }
          continue;
        }

        await db.into(db.dailyLogs).insert(
              incoming.companion.copyWith(foodId: Value<int?>(resolvedFoodId)),
            );
        localLogFingerprints.add(fp);
        dailyLogsAdded++;
      }

      // 4. Weight Logs merge (deduplicate by date/value/note; newer wins on same id+date).
      final List<WeightLog> existingWeights =
          await db.select(db.weightLogs).get();
      final Map<String, WeightLog> localWeightByDate = <String, WeightLog>{
        for (final WeightLog w in existingWeights) w.logDate: w,
      };
      final Set<String> localWeightKeys = <String>{
        for (final WeightLog w in existingWeights)
          '${w.logDate}|${w.weightKg.toStringAsFixed(2)}|${w.note ?? ''}',
      };
      for (final ParsedWeightLog incoming in parsed.parsedWeightLogs) {
        final String key =
            '${incoming.companion.logDate.value}|${incoming.companion.weightKg.value.toStringAsFixed(2)}|${incoming.companion.note.present ? (incoming.companion.note.value ?? '') : ''}';
        if (localWeightKeys.contains(key)) {
          continue;
        }
        final WeightLog? sameDate =
            localWeightByDate[incoming.companion.logDate.value];
        if (sameDate != null &&
            incoming.originalId != null &&
            incoming.originalId == sameDate.id) {
          if (incoming.updatedAt != null) {
            await (db.update(db.weightLogs)
                  ..where(($WeightLogsTable t) => t.id.equals(sameDate.id)))
                .write(incoming.companion);
            weightLogsUpdated++;
            conflictsResolvedByNewer++;
          }
          continue;
        }
        await db.into(db.weightLogs).insert(incoming.companion);
        localWeightKeys.add(key);
        weightLogsAdded++;
      }

      // 5. Water Logs merge.
      final List<WaterLog> existingWater = await db.select(db.waterLogs).get();
      final Set<String> localWaterKeys = <String>{
        for (final WaterLog w in existingWater)
          '${w.logDate}|${w.amountMl}|${w.createdAt.millisecondsSinceEpoch ~/ 1000}',
      };
      for (final WaterLogsCompanion incoming in parsed.waterLogs) {
        final int tsSec = incoming.createdAt.present
            ? incoming.createdAt.value.millisecondsSinceEpoch ~/ 1000
            : 0;
        final String key =
            '${incoming.logDate.value}|${incoming.amountMl.value}|$tsSec';
        if (localWaterKeys.contains(key)) {
          continue;
        }
        await db.into(db.waterLogs).insert(incoming);
        localWaterKeys.add(key);
        waterLogsAdded++;
      }

      // 6. Meal Goals merge (keyed by mealType; newer updatedAt wins).
      final List<MealGoal> existingMealGoals =
          await db.select(db.mealGoals).get();
      final Map<String, MealGoal> localGoalByMeal = <String, MealGoal>{
        for (final MealGoal g in existingMealGoals) g.mealType: g,
      };
      for (final MealGoalsCompanion incoming in parsed.mealGoals) {
        final MealGoal? local = localGoalByMeal[incoming.mealType.value];
        final DateTime incomingUpdated = incoming.updatedAt.present
            ? incoming.updatedAt.value
            : DateTime.fromMillisecondsSinceEpoch(0);
        if (local == null) {
          await db.into(db.mealGoals).insert(incoming);
          mealGoalsUpdated++;
        } else if (incomingUpdated.isAfter(local.updatedAt)) {
          await db.into(db.mealGoals).insertOnConflictUpdate(incoming);
          mealGoalsUpdated++;
          conflictsResolvedByNewer++;
        }
      }

      // 7. Recipes merge (deduplicate by lowercase nameEn).
      final List<Recipe> existingRecipes = await db.select(db.recipes).get();
      final Set<String> localRecipeNames = <String>{
        for (final Recipe r in existingRecipes) r.nameEn.toLowerCase(),
      };
      for (final ParsedRecipe recipe in parsed.recipes) {
        if (localRecipeNames.contains(recipe.recipe.nameEn.value.toLowerCase())) {
          continue;
        }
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
        localRecipeNames.add(recipe.recipe.nameEn.value.toLowerCase());
        recipesAdded++;
      }

      // 8. Body Measurements merge (deduplicate by logDate).
      final List<BodyMeasurement> existingMeasurements =
          await db.select(db.bodyMeasurements).get();
      final Set<String> localMeasurementDates = <String>{
        for (final BodyMeasurement m in existingMeasurements) m.logDate,
      };
      for (final BodyMeasurementsCompanion m in parsed.bodyMeasurements) {
        if (localMeasurementDates.contains(m.logDate.value)) {
          continue;
        }
        await db.into(db.bodyMeasurements).insert(m);
        localMeasurementDates.add(m.logDate.value);
        measurementsAdded++;
      }

      // 9. Supplements & logs merge.
      final List<Supplement> existingSupps =
          await db.select(db.supplements).get();
      final Map<String, Supplement> localSuppByName = <String, Supplement>{
        for (final Supplement s in existingSupps) s.name.toLowerCase(): s,
      };
      final List<SupplementLog> existingSuppLogs =
          await db.select(db.supplementLogs).get();
      final Set<String> localSuppLogKeys = <String>{
        for (final SupplementLog sl in existingSuppLogs)
          '${sl.supplementId}|${sl.logDate}',
      };
      for (final ParsedSupplement sup in parsed.supplements) {
        final String nameKey = sup.supplement.name.value.toLowerCase();
        int supId;
        if (localSuppByName.containsKey(nameKey)) {
          supId = localSuppByName[nameKey]!.id;
        } else {
          supId = await db.into(db.supplements).insert(sup.supplement);
          supplementsAdded++;
        }
        for (final String logDate in sup.logDates) {
          final String logKey = '$supId|$logDate';
          if (!localSuppLogKeys.contains(logKey)) {
            await db.into(db.supplementLogs).insert(
                  SupplementLogsCompanion.insert(
                    supplementId: supId,
                    logDate: logDate,
                  ),
                );
            localSuppLogKeys.add(logKey);
          }
        }
      }

      // 10. Workout Logs merge (deduplicated by fingerprint).
      final List<WorkoutLog> existingWorkouts =
          await db.select(db.workoutLogs).get();
      final Set<String> localWorkoutFingerprints = <String>{
        for (final WorkoutLog w in existingWorkouts) w.fingerprint,
      };
      for (final WorkoutLogsCompanion w in parsed.workoutLogs) {
        if (localWorkoutFingerprints.contains(w.fingerprint.value)) {
          continue;
        }
        await db.into(db.workoutLogs).insert(w);
        localWorkoutFingerprints.add(w.fingerprint.value);
        workoutsAdded++;
      }

      // 11. Clinical Biomarkers merge (deduplicate & resolve conflicts by newer updatedAt).
      final List<Biomarker> existingBiomarkers =
          await db.select(db.biomarkers).get();
      final Map<String, Biomarker> localBiomarkerBySlot = <String, Biomarker>{
        for (final Biomarker b in existingBiomarkers)
          '${b.type}|${b.name.toLowerCase()}|${b.measuredAt}': b,
      };
      for (final ParsedBiomarker incoming in parsed.parsedBiomarkers) {
        final String slotKey =
            '${incoming.companion.type.value}|${incoming.companion.name.value.toLowerCase()}|${incoming.companion.measuredAt.value}';
        final Biomarker? local = localBiomarkerBySlot[slotKey];
        final DateTime incomingTs = incoming.updatedAt ??
            (incoming.companion.createdAt.present
                ? incoming.companion.createdAt.value
                : DateTime.fromMillisecondsSinceEpoch(0));

        if (local == null) {
          await db.into(db.biomarkers).insert(incoming.companion);
          biomarkersAdded++;
        } else if (incomingTs.isAfter(local.createdAt)) {
          await (db.update(db.biomarkers)
                ..where(($BiomarkersTable t) => t.id.equals(local.id)))
              .write(
            incoming.companion.copyWith(createdAt: Value<DateTime>(incomingTs)),
          );
          biomarkersUpdated++;
          conflictsResolvedByNewer++;
        }
      }
    });

    return SyncMergeReport(
      profileUpdated: profileUpdated,
      customFoodsAdded: customFoodsAdded,
      dailyLogsAdded: dailyLogsAdded,
      dailyLogsUpdated: dailyLogsUpdated,
      weightLogsAdded: weightLogsAdded,
      weightLogsUpdated: weightLogsUpdated,
      waterLogsAdded: waterLogsAdded,
      recipesAdded: recipesAdded,
      measurementsAdded: measurementsAdded,
      supplementsAdded: supplementsAdded,
      workoutsAdded: workoutsAdded,
      mealGoalsUpdated: mealGoalsUpdated,
      biomarkersAdded: biomarkersAdded,
      biomarkersUpdated: biomarkersUpdated,
      conflictsResolvedByNewer: conflictsResolvedByNewer,
    );
  }

  static String customFoodKey(String nameEn, String? barcode) {
    final String cleanBarcode = barcode?.trim() ?? '';
    if (cleanBarcode.isNotEmpty) {
      return 'bc:$cleanBarcode';
    }
    return 'name:${nameEn.trim().toLowerCase()}';
  }

  static String dailyLogFingerprint({
    required String logDate,
    required String mealType,
    required String foodNameOrTitle,
    required double totalGrams,
    required double? quickCalories,
    required DateTime createdAt,
  }) {
    final int sec = createdAt.millisecondsSinceEpoch ~/ 1000;
    return '$logDate|$mealType|${foodNameOrTitle.trim().toLowerCase()}|'
        '${totalGrams.toStringAsFixed(1)}|'
        '${(quickCalories ?? -1).toStringAsFixed(1)}|$sec';
  }
}
