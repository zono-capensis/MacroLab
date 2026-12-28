import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/utils/date_formatter.dart';

/// Thrown when an imported backup JSON does not match the MacroLab schema.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Summary of an incremental merge operation (`BackupService.mergeFromJson`),
/// reporting newly added records and conflicts resolved in favor of the newest
/// `updatedAt` timestamp.
class SyncMergeReport {
  const SyncMergeReport({
    this.profileUpdated = false,
    this.customFoodsAdded = 0,
    this.dailyLogsAdded = 0,
    this.dailyLogsUpdated = 0,
    this.weightLogsAdded = 0,
    this.weightLogsUpdated = 0,
    this.waterLogsAdded = 0,
    this.recipesAdded = 0,
    this.measurementsAdded = 0,
    this.supplementsAdded = 0,
    this.workoutsAdded = 0,
    this.mealGoalsUpdated = 0,
    this.biomarkersAdded = 0,
    this.biomarkersUpdated = 0,
    this.conflictsResolvedByNewer = 0,
  });

  final bool profileUpdated;
  final int customFoodsAdded;
  final int dailyLogsAdded;
  final int dailyLogsUpdated;
  final int weightLogsAdded;
  final int weightLogsUpdated;
  final int waterLogsAdded;
  final int recipesAdded;
  final int measurementsAdded;
  final int supplementsAdded;
  final int workoutsAdded;
  final int mealGoalsUpdated;
  final int biomarkersAdded;
  final int biomarkersUpdated;
  final int conflictsResolvedByNewer;

  int get totalChanges =>
      (profileUpdated ? 1 : 0) +
      customFoodsAdded +
      dailyLogsAdded +
      dailyLogsUpdated +
      weightLogsAdded +
      weightLogsUpdated +
      waterLogsAdded +
      recipesAdded +
      measurementsAdded +
      supplementsAdded +
      workoutsAdded +
      mealGoalsUpdated +
      biomarkersAdded +
      biomarkersUpdated;
}

/// Outcome of a one-tap bidirectional local file synchronization
/// (e.g. ThinkPad ↔ Redmi via Syncthing or a shared local folder).
class LocalFileSyncResult {
  const LocalFileSyncResult({
    required this.filePath,
    required this.mergeReport,
    required this.syncedAt,
    required this.mergedRemoteFile,
  });

  final String filePath;
  final SyncMergeReport mergeReport;
  final DateTime syncedAt;
  final bool mergedRemoteFile;
}

/// Offline JSON export/import & incremental sync service for MacroLab's local
/// Drift database.
class BackupService {
  const BackupService(this.db);

  static const int currentVersion = 1;
  static const String defaultSyncFileName = 'macrolab_sync.json';

  final AppDatabase db;

  /// Serializes the active user profile, custom foods (with their household
  /// units), daily food logs, and weight history into a versioned JSON string.
  Future<String> exportToJson() async {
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

  /// Validates and restores a MacroLab JSON backup atomically inside a Drift
  /// transaction. Throws [BackupFormatException] without mutating data if the
  /// payload is malformed or unsupported.
  Future<void> importFromJson(String jsonContent) async {
    final _ParsedBackup parsed = _parseAndValidate(jsonContent);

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
      for (final _ParsedCustomFood custom in parsed.customFoods) {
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

      for (final _ParsedDailyLog log in parsed.dailyLogs) {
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

      for (final _ParsedRecipe recipe in parsed.recipes) {
        final int recipeId = await db.into(db.recipes).insert(recipe.recipe);
        for (final _ParsedRecipeItem item in recipe.items) {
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

      for (final _ParsedSupplement sup in parsed.supplements) {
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

  /// Resolves the default user-accessible backup directory (Downloads when
  /// available, falling back to Application Documents).
  Future<Directory> resolveBackupDirectory() async {
    try {
      final Directory? downloads = await getDownloadsDirectory();
      if (downloads != null) {
        return downloads;
      }
    } catch (e, st) {
      AppLogger.error(
        'BackupService',
        e,
        st,
        'Downloads directory unavailable; falling back to app documents',
      );
    }
    return getApplicationDocumentsDirectory();
  }

  /// Exports the database to `macrolab_backup_YYYY-MM-DD.json` inside
  /// [directory] (or the default backup directory) and returns the saved [File].
  Future<File> exportToFile({Directory? directory}) async {
    final Directory targetDir = directory ?? await resolveBackupDirectory();
    await targetDir.create(recursive: true);

    final String fileName =
        'macrolab_backup_${formatIsoDate(DateTime.now())}.json';
    final File file = File(p.join(targetDir.path, fileName));
    final String jsonContent = await exportToJson();
    await file.writeAsString(jsonContent);
    return file;
  }

  /// Exports a JSON backup outside app-private storage using the OS file
  /// picker (Android Storage Access Framework / Linux & Desktop save dialog).
  ///
  /// Returns the destination URI/path string, or `null` if the user cancelled.
  Future<String?> exportWithSystemPicker({String? dialogTitle}) async {
    final String fileName =
        'macrolab_backup_${formatIsoDate(DateTime.now())}.json';
    final String jsonContent = await exportToJson();
    final Uint8List bytes = Uint8List.fromList(utf8.encode(jsonContent));

    final Uri? savedUri = await FilePicker.saveFile(
      dialogTitle: dialogTitle ?? fileName,
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
    );
    return savedUri?.toString();
  }

  /// Writes the current JSON backup to a temporary shareable file and opens
  /// the OS share sheet (`SharePlus`) so users can back up to Google Drive,
  /// Files, Nextcloud, email, or another device.
  Future<ShareResult> shareBackupJson({String? subject}) async {
    final Directory tempDir = await getTemporaryDirectory();
    final String fileName =
        'macrolab_backup_${formatIsoDate(DateTime.now())}.json';
    final File tempFile = File(p.join(tempDir.path, fileName));
    final String jsonContent = await exportToJson();
    await tempFile.writeAsString(jsonContent);

    return SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile(tempFile.path, mimeType: 'application/json', name: fileName),
        ],
        subject: subject ?? fileName,
      ),
    );
  }

  /// Opens the system file picker (SAF / desktop dialog) to select a `.json`
  /// backup or sync file and returns its decoded UTF-8 JSON content, or `null`
  /// if cancelled.
  Future<String?> pickJsonContentWithSystemPicker({String? dialogTitle}) async {
    final List<PlatformFile> files = await FilePicker.pickFiles(
      dialogTitle: dialogTitle,
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (files.isEmpty) {
      return null;
    }
    final Uint8List bytes = await files.first.readAsBytes();
    return utf8.decode(bytes);
  }

  /// Lists existing MacroLab JSON backups in [directory] (newest first).
  Future<List<File>> listBackupFiles({Directory? directory}) async {
    try {
      final Directory targetDir = directory ?? await resolveBackupDirectory();
      if (!await targetDir.exists()) {
        return const <File>[];
      }
      final List<File> files = targetDir
          .listSync()
          .whereType<File>()
          .where(
            (File file) =>
                p.basename(file.path).startsWith('macrolab_backup_') &&
                file.path.toLowerCase().endsWith('.json'),
          )
          .toList();
      files.sort(
        (File a, File b) =>
            b.lastModifiedSync().compareTo(a.lastModifiedSync()),
      );
      return files;
    } catch (e, st) {
      AppLogger.error(
        'BackupService',
        e,
        st,
        'Failed listing local backup files',
      );
      return const <File>[];
    }
  }

  /// Reads UTF-8 JSON content from [file] and restores it via [importFromJson].
  Future<void> importFromFile(File file) async {
    final String content = await file.readAsString();
    await importFromJson(content);
  }

  /// Resolves the default local sync file (`macrolab_sync.json`) inside the
  /// user-accessible backup directory (or inside [customPath] when configured).
  Future<File> resolveSyncFile({String? customPath}) async {
    final String trimmed = customPath?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      if (trimmed.toLowerCase().endsWith('.json')) {
        return File(trimmed);
      }
      return File(p.join(trimmed, defaultSyncFileName));
    }
    final Directory dir = await resolveBackupDirectory();
    return File(p.join(dir.path, defaultSyncFileName));
  }

  /// Performs a one-tap bidirectional incremental sync against [syncFile]:
  /// 1. If [syncFile] already exists, merges incoming records using `id` and
  ///    `updatedAt` conflict resolution (newer timestamp wins, zero duplicates).
  /// 2. Writes the freshly merged local snapshot back to [syncFile] so the
  ///    peer device (e.g. ThinkPad ↔ Redmi via Syncthing) receives all updates.
  Future<LocalFileSyncResult> syncWithFile(File syncFile) async {
    SyncMergeReport report = const SyncMergeReport();
    bool mergedRemote = false;

    if (await syncFile.exists()) {
      final String raw = await syncFile.readAsString();
      if (raw.trim().isNotEmpty) {
        report = await mergeFromJson(raw);
        mergedRemote = true;
      }
    }

    await syncFile.parent.create(recursive: true);
    final String mergedSnapshot = await exportToJson();
    await syncFile.writeAsString(mergedSnapshot);

    return LocalFileSyncResult(
      filePath: syncFile.path,
      mergeReport: report,
      syncedAt: DateTime.now(),
      mergedRemoteFile: mergedRemote,
    );
  }

  /// Incrementally merges an exported MacroLab JSON snapshot into the local
  /// Drift database without wiping existing local records.
  ///
  /// Resolves conflicts by `id` / natural key and `updatedAt` timestamp so the
  /// newer record always wins and repeated syncs remain 100% idempotent.
  /// Fully backwards-compatible with v1 JSON backups.
  Future<SyncMergeReport> mergeFromJson(String jsonContent) async {
    final _ParsedBackup parsed = _parseAndValidate(jsonContent);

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
          _customFoodKey(f.nameEn, f.barcode): f,
      };
      final Map<int, int> customFoodIdMap = <int, int>{};

      for (final _ParsedCustomFood custom in parsed.customFoods) {
        final String key = _customFoodKey(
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
          _dailyLogFingerprint(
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

      for (final _ParsedDailyLog incoming in parsed.dailyLogs) {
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
        final String fp = _dailyLogFingerprint(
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

        final DailyLog? sameIdLocal =
            incoming.originalId != null ? localLogById[incoming.originalId!] : null;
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
      for (final _ParsedWeightLog incoming in parsed.parsedWeightLogs) {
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
      for (final _ParsedRecipe recipe in parsed.recipes) {
        if (localRecipeNames.contains(recipe.recipe.nameEn.value.toLowerCase())) {
          continue;
        }
        final int recipeId = await db.into(db.recipes).insert(recipe.recipe);
        for (final _ParsedRecipeItem item in recipe.items) {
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
      for (final _ParsedSupplement sup in parsed.supplements) {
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
      for (final _ParsedBiomarker incoming in parsed.parsedBiomarkers) {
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

  static String _customFoodKey(String nameEn, String? barcode) {
    final String cleanBarcode = barcode?.trim() ?? '';
    if (cleanBarcode.isNotEmpty) {
      return 'bc:$cleanBarcode';
    }
    return 'name:${nameEn.trim().toLowerCase()}';
  }

  static String _dailyLogFingerprint({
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

  _ParsedBackup _parseAndValidate(String jsonContent) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonContent);
    } on FormatException catch (e) {
      throw BackupFormatException('Malformed JSON: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupFormatException('Backup root must be a JSON object.');
    }

    final Object? version = decoded['version'];
    if (version is! int || version != currentVersion) {
      throw BackupFormatException('Unsupported backup version: $version');
    }

    UserProfilesCompanion? profile;
    final Object? rawProfile = decoded['userProfile'];
    if (rawProfile != null) {
      if (rawProfile is! Map<String, dynamic>) {
        throw const BackupFormatException('userProfile must be an object.');
      }
      profile = UserProfilesCompanion.insert(
        age: _requireInt(rawProfile, 'age'),
        sex: _requireString(rawProfile, 'sex'),
        heightCm: _requireDouble(rawProfile, 'heightCm'),
        currentWeightKg: _requireDouble(rawProfile, 'currentWeightKg'),
        targetWeightKg: _requireDouble(rawProfile, 'targetWeightKg'),
        activityLevel: _requireString(rawProfile, 'activityLevel'),
        goal: _requireString(rawProfile, 'goal'),
        dailyCalories: _requireDouble(rawProfile, 'dailyCalories'),
        proteinGrams: _requireDouble(rawProfile, 'proteinGrams'),
        carbsGrams: _requireDouble(rawProfile, 'carbsGrams'),
        fatsGrams: _requireDouble(rawProfile, 'fatsGrams'),
        dailyWaterGoalMl: rawProfile['dailyWaterGoalMl'] is int
            ? Value<int>(rawProfile['dailyWaterGoalMl'] as int)
            : Value<int>((_requireDouble(rawProfile, 'currentWeightKg') * 35.0).round()),
        dailySodiumLimitMg: Value<double>(
          rawProfile['dailySodiumLimitMg'] is num
              ? (rawProfile['dailySodiumLimitMg'] as num).toDouble()
              : 2300.0,
        ),
        trainingDaysMask: rawProfile['trainingDaysMask'] is String
            ? Value<String>(rawProfile['trainingDaysMask'] as String)
            : const Value<String>.absent(),
        trainingDayCalorieBonus: Value<double>(
          _optionalDouble(rawProfile, 'trainingDayCalorieBonus'),
        ),
        trainingDayCarbBonusGrams: Value<double>(
          _optionalDouble(rawProfile, 'trainingDayCarbBonusGrams'),
        ),
        lastCoachingCheckDate: rawProfile['lastCoachingCheckDate'] is String
            ? Value<String?>(rawProfile['lastCoachingCheckDate'] as String)
            : const Value<String?>.absent(),
        adaptiveCalorieAdjustment: Value<double>(
          _optionalDouble(rawProfile, 'adaptiveCalorieAdjustment'),
        ),
        updatedAt: rawProfile['updatedAt'] is String
            ? Value<DateTime>(
                DateTime.tryParse(rawProfile['updatedAt'] as String) ??
                    DateTime.now(),
              )
            : const Value<DateTime>.absent(),
      );
    }

    final List<dynamic> rawCustomFoods = _requireList(decoded, 'customFoods');
    final List<_ParsedCustomFood> customFoods = <_ParsedCustomFood>[];
    for (final Object? item in rawCustomFoods) {
      if (item is! Map<String, dynamic>) {
        throw const BackupFormatException('Invalid customFood item.');
      }
      final Object? rawUnits = item['units'] ?? const <dynamic>[];
      if (rawUnits is! List<dynamic>) {
        throw const BackupFormatException('customFood units must be a list.');
      }
      final List<FoodUnitsCompanion> units = <FoodUnitsCompanion>[];
      for (final Object? rawUnit in rawUnits) {
        if (rawUnit is! Map<String, dynamic>) {
          throw const BackupFormatException('Invalid food unit item.');
        }
        units.add(
          FoodUnitsCompanion.insert(
            foodId: 0,
            unitNameEn: _requireString(rawUnit, 'unitNameEn'),
            unitNameEs: _requireString(rawUnit, 'unitNameEs'),
            gramsEquivalent: _requireDouble(rawUnit, 'gramsEquivalent'),
          ),
        );
      }

      final Object? brand = item['brand'];
      final Object? barcode = item['barcode'];
      customFoods.add(
        _ParsedCustomFood(
          originalId: item['id'] is int ? item['id'] as int : null,
          food: FoodsCompanion.insert(
            nameEn: _requireString(item, 'nameEn'),
            nameEs: _requireString(item, 'nameEs'),
            brand: brand is String
                ? Value<String>(brand)
                : const Value<String>.absent(),
            barcode: barcode is String
                ? Value<String>(barcode)
                : const Value<String>.absent(),
            category: _requireString(item, 'category'),
            caloriesPer100g: _requireDouble(item, 'caloriesPer100g'),
            proteinPer100g: _requireDouble(item, 'proteinPer100g'),
            carbsPer100g: _requireDouble(item, 'carbsPer100g'),
            fatsPer100g: _requireDouble(item, 'fatsPer100g'),
            fiberPer100g: Value<double>(_optionalDouble(item, 'fiberPer100g')),
            sodiumMgPer100g: Value<double>(_optionalDouble(item, 'sodiumMgPer100g')),
            sugarPer100g: Value<double>(_optionalDouble(item, 'sugarPer100g')),
            saturatedFatPer100g: Value<double>(
              _optionalDouble(item, 'saturatedFatPer100g'),
            ),
            transFatGrams: Value<double>(_optionalDouble(item, 'transFatGrams')),
            cholesterolMg: Value<double>(_optionalDouble(item, 'cholesterolMg')),
            addedSugarGrams: Value<double>(
              _optionalDouble(item, 'addedSugarGrams'),
            ),
            vitaminDMcg: Value<double>(_optionalDouble(item, 'vitaminDMcg')),
            calciumMg: Value<double>(_optionalDouble(item, 'calciumMg')),
            ironMg: Value<double>(_optionalDouble(item, 'ironMg')),
            potassiumMg: Value<double>(_optionalDouble(item, 'potassiumMg')),
            vitaminB12Mcg: item['vitaminB12Mcg'] is num
                ? Value<double?>((item['vitaminB12Mcg'] as num).toDouble())
                : const Value<double?>.absent(),
            magnesiumMg: item['magnesiumMg'] is num
                ? Value<double?>((item['magnesiumMg'] as num).toDouble())
                : const Value<double?>.absent(),
            zincMg: item['zincMg'] is num
                ? Value<double?>((item['zincMg'] as num).toDouble())
                : const Value<double?>.absent(),
            omega3Grams: item['omega3Grams'] is num
                ? Value<double?>((item['omega3Grams'] as num).toDouble())
                : const Value<double?>.absent(),
            isCustom: const Value<bool>(true),
          ),
          units: units,
        ),
      );
    }

    final List<dynamic> rawDailyLogs = _requireList(decoded, 'dailyLogs');
    final List<_ParsedDailyLog> dailyLogs = <_ParsedDailyLog>[];
    for (final Object? item in rawDailyLogs) {
      if (item is! Map<String, dynamic>) {
        throw const BackupFormatException('Invalid dailyLog item.');
      }
      final Object? rawFoodId = item['foodId'];
      if (rawFoodId != null && rawFoodId is! int) {
        throw const BackupFormatException('dailyLog foodId must be an int or null.');
      }
      dailyLogs.add(
        _ParsedDailyLog(
          originalId: item['id'] is int ? item['id'] as int : null,
          updatedAt: item['updatedAt'] is String
              ? DateTime.tryParse(item['updatedAt'] as String)
              : null,
          foodId: rawFoodId as int?,
          foodNameEn: item['foodNameEn'] as String?,
          foodIsCustom: item['foodIsCustom'] == true,
          companion: DailyLogsCompanion.insert(
            logDate: _requireString(item, 'logDate'),
            mealType: _requireString(item, 'mealType'),
            foodId: const Value<int?>(null),
            quantity: _requireDouble(item, 'quantity'),
            unitLabelEn: _requireString(item, 'unitLabelEn'),
            unitLabelEs: _requireString(item, 'unitLabelEs'),
            totalGrams: _requireDouble(item, 'totalGrams'),
            customTitleEn: item['customTitleEn'] is String
                ? Value<String?>(item['customTitleEn'] as String)
                : const Value<String?>.absent(),
            customTitleEs: item['customTitleEs'] is String
                ? Value<String?>(item['customTitleEs'] as String)
                : const Value<String?>.absent(),
            quickCalories: item['quickCalories'] is num
                ? Value<double?>((item['quickCalories'] as num).toDouble())
                : const Value<double?>.absent(),
            quickProtein: item['quickProtein'] is num
                ? Value<double?>((item['quickProtein'] as num).toDouble())
                : const Value<double?>.absent(),
            quickCarbs: item['quickCarbs'] is num
                ? Value<double?>((item['quickCarbs'] as num).toDouble())
                : const Value<double?>.absent(),
            quickFats: item['quickFats'] is num
                ? Value<double?>((item['quickFats'] as num).toDouble())
                : const Value<double?>.absent(),
            quickFiber: item['quickFiber'] is num
                ? Value<double?>((item['quickFiber'] as num).toDouble())
                : const Value<double?>.absent(),
            quickSodiumMg: item['quickSodiumMg'] is num
                ? Value<double?>((item['quickSodiumMg'] as num).toDouble())
                : const Value<double?>.absent(),
            createdAt: item['createdAt'] is String
                ? Value<DateTime>(
                    DateTime.tryParse(item['createdAt'] as String) ??
                        DateTime.now(),
                  )
                : const Value<DateTime>.absent(),
          ),
        ),
      );
    }

    final List<dynamic> rawWeightLogs = _requireList(decoded, 'weightLogs');
    final List<WeightLogsCompanion> weightLogs = <WeightLogsCompanion>[];
    final List<_ParsedWeightLog> parsedWeightLogs = <_ParsedWeightLog>[];
    for (final Object? item in rawWeightLogs) {
      if (item is! Map<String, dynamic>) {
        throw const BackupFormatException('Invalid weightLog item.');
      }
      final Object? note = item['note'];
      final WeightLogsCompanion companion = WeightLogsCompanion.insert(
        logDate: _requireString(item, 'logDate'),
        weightKg: _requireDouble(item, 'weightKg'),
        note: note is String
            ? Value<String>(note)
            : const Value<String>.absent(),
      );
      weightLogs.add(companion);
      parsedWeightLogs.add(
        _ParsedWeightLog(
          originalId: item['id'] is int ? item['id'] as int : null,
          updatedAt: item['updatedAt'] is String
              ? DateTime.tryParse(item['updatedAt'] as String)
              : null,
          companion: companion,
        ),
      );
    }

    final List<WaterLogsCompanion> waterLogs = <WaterLogsCompanion>[];
    final Object? rawWaterLogs = decoded['waterLogs'];
    if (rawWaterLogs is List<dynamic>) {
      for (final Object? item in rawWaterLogs) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        waterLogs.add(
          WaterLogsCompanion.insert(
            logDate: _requireString(item, 'logDate'),
            amountMl: _requireInt(item, 'amountMl'),
            createdAt: item['createdAt'] is String
                ? Value<DateTime>(
                    DateTime.tryParse(item['createdAt'] as String) ??
                        DateTime.now(),
                  )
                : const Value<DateTime>.absent(),
          ),
        );
      }
    }

    final List<MealGoalsCompanion> mealGoals = <MealGoalsCompanion>[];
    final Object? rawMealGoals = decoded['mealGoals'];
    if (rawMealGoals is List<dynamic>) {
      for (final Object? item in rawMealGoals) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        mealGoals.add(
          MealGoalsCompanion.insert(
            mealType: _requireString(item, 'mealType'),
            targetCalories: item['targetCalories'] is num
                ? Value<double?>((item['targetCalories'] as num).toDouble())
                : const Value<double?>.absent(),
            minProteinGrams: item['minProteinGrams'] is num
                ? Value<double?>((item['minProteinGrams'] as num).toDouble())
                : const Value<double?>.absent(),
            updatedAt: item['updatedAt'] is String
                ? Value<DateTime>(
                    DateTime.tryParse(item['updatedAt'] as String) ??
                        DateTime.now(),
                  )
                : const Value<DateTime>.absent(),
          ),
        );
      }
    }

    final List<WorkoutLogsCompanion> workoutLogs = <WorkoutLogsCompanion>[];
    final Object? rawWorkoutLogs = decoded['workoutLogs'];
    if (rawWorkoutLogs is List<dynamic>) {
      for (final Object? item in rawWorkoutLogs) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        workoutLogs.add(
          WorkoutLogsCompanion.insert(
            fingerprint: _requireString(item, 'fingerprint'),
            logDate: _requireString(item, 'logDate'),
            workoutType: _requireString(item, 'workoutType'),
            durationMinutes: _requireInt(item, 'durationMinutes'),
            volumeKg: item['volumeKg'] is num
                ? Value<double?>((item['volumeKg'] as num).toDouble())
                : const Value<double?>.absent(),
            estimatedCalories: _requireDouble(item, 'estimatedCalories'),
            readinessScore: item['readinessScore'] is int
                ? Value<int?>(item['readinessScore'] as int)
                : const Value<int?>.absent(),
            source: item['source'] is String
                ? Value<String>(item['source'] as String)
                : const Value<String>.absent(),
            importedAt: item['importedAt'] is String
                ? Value<DateTime>(
                    DateTime.tryParse(item['importedAt'] as String) ??
                        DateTime.now(),
                  )
                : const Value<DateTime>.absent(),
          ),
        );
      }
    }

    final List<_ParsedRecipe> recipes = <_ParsedRecipe>[];
    final Object? rawRecipes = decoded['recipes'];
    if (rawRecipes != null) {
      if (rawRecipes is! List<dynamic>) {
        throw const BackupFormatException('recipes must be a list.');
      }
      for (final Object? item in rawRecipes) {
        if (item is! Map<String, dynamic>) {
          throw const BackupFormatException('Invalid recipe item.');
        }
        final Object? rawItems = item['items'] ?? const <dynamic>[];
        if (rawItems is! List<dynamic>) {
          throw const BackupFormatException('recipe items must be a list.');
        }
        final List<_ParsedRecipeItem> parsedItems = <_ParsedRecipeItem>[];
        for (final Object? ri in rawItems) {
          if (ri is! Map<String, dynamic>) {
            throw const BackupFormatException('Invalid recipe ingredient.');
          }
          parsedItems.add(
            _ParsedRecipeItem(
              foodId: _requireInt(ri, 'foodId'),
              foodNameEn: ri['foodNameEn'] as String?,
              foodIsCustom: ri['foodIsCustom'] == true,
              companion: RecipeItemsCompanion.insert(
                recipeId: 0,
                foodId: 0,
                quantity: _requireDouble(ri, 'quantity'),
                unitLabelEn: _requireString(ri, 'unitLabelEn'),
                unitLabelEs: _requireString(ri, 'unitLabelEs'),
                totalGrams: _requireDouble(ri, 'totalGrams'),
              ),
            ),
          );
        }
        recipes.add(
          _ParsedRecipe(
            recipe: RecipesCompanion.insert(
              nameEn: _requireString(item, 'nameEn'),
              nameEs: _requireString(item, 'nameEs'),
              servings: Value<double>(
                item['servings'] is num
                    ? (item['servings'] as num).toDouble()
                    : 1.0,
              ),
              totalCookedWeightGrams: item['totalCookedWeightGrams'] is num
                  ? Value<double?>(
                      (item['totalCookedWeightGrams'] as num).toDouble(),
                    )
                  : const Value<double?>.absent(),
              createdAt: item['createdAt'] is String
                  ? Value<DateTime>(
                      DateTime.tryParse(item['createdAt'] as String) ??
                          DateTime.now(),
                    )
                  : const Value<DateTime>.absent(),
            ),
            items: parsedItems,
          ),
        );
      }
    }

    final List<BodyMeasurementsCompanion> bodyMeasurements =
        <BodyMeasurementsCompanion>[];
    final Object? rawMeasurements = decoded['bodyMeasurements'];
    if (rawMeasurements != null) {
      if (rawMeasurements is! List<dynamic>) {
        throw const BackupFormatException('bodyMeasurements must be a list.');
      }
      for (final Object? item in rawMeasurements) {
        if (item is! Map<String, dynamic>) {
          throw const BackupFormatException('Invalid bodyMeasurement item.');
        }
        bodyMeasurements.add(
          BodyMeasurementsCompanion.insert(
            logDate: _requireString(item, 'logDate'),
            waistCm: item['waistCm'] is num
                ? Value<double?>((item['waistCm'] as num).toDouble())
                : const Value<double?>.absent(),
            neckCm: item['neckCm'] is num
                ? Value<double?>((item['neckCm'] as num).toDouble())
                : const Value<double?>.absent(),
            hipCm: item['hipCm'] is num
                ? Value<double?>((item['hipCm'] as num).toDouble())
                : const Value<double?>.absent(),
            estimatedBodyFatPct: item['estimatedBodyFatPct'] is num
                ? Value<double?>(
                    (item['estimatedBodyFatPct'] as num).toDouble(),
                  )
                : const Value<double?>.absent(),
          ),
        );
      }
    }

    final List<_ParsedSupplement> supplements = <_ParsedSupplement>[];
    final Object? rawSupplements = decoded['supplements'];
    if (rawSupplements != null) {
      if (rawSupplements is! List<dynamic>) {
        throw const BackupFormatException('supplements must be a list.');
      }
      for (final Object? item in rawSupplements) {
        if (item is! Map<String, dynamic>) {
          throw const BackupFormatException('Invalid supplement item.');
        }
        final Object? rawDates = item['logDates'] ?? const <dynamic>[];
        if (rawDates is! List<dynamic>) {
          throw const BackupFormatException('supplement logDates must be a list.');
        }
        supplements.add(
          _ParsedSupplement(
            supplement: SupplementsCompanion.insert(
              name: _requireString(item, 'name'),
              doseLabel: _requireString(item, 'doseLabel'),
              isActive: Value<bool>(item['isActive'] != false),
            ),
            logDates: rawDates.whereType<String>().toList(),
          ),
        );
      }
    }

    final List<BiomarkersCompanion> biomarkers = <BiomarkersCompanion>[];
    final List<_ParsedBiomarker> parsedBiomarkers = <_ParsedBiomarker>[];
    final Object? rawBiomarkers = decoded['biomarkers'];
    if (rawBiomarkers != null) {
      if (rawBiomarkers is! List<dynamic>) {
        throw const BackupFormatException('biomarkers must be a list.');
      }
      for (final Object? item in rawBiomarkers) {
        if (item is! Map<String, dynamic>) {
          throw const BackupFormatException('Invalid biomarker item.');
        }
        final BiomarkersCompanion companion = BiomarkersCompanion.insert(
          type: _requireString(item, 'type'),
          name: _requireString(item, 'name'),
          value: _requireDouble(item, 'value'),
          unit: _requireString(item, 'unit'),
          referenceMin: item['referenceMin'] is num
              ? Value<double?>((item['referenceMin'] as num).toDouble())
              : const Value<double?>.absent(),
          referenceMax: item['referenceMax'] is num
              ? Value<double?>((item['referenceMax'] as num).toDouble())
              : const Value<double?>.absent(),
          measuredAt: _requireString(item, 'measuredAt'),
          notes: item['notes'] is String
              ? Value<String?>(item['notes'] as String)
              : const Value<String?>.absent(),
          createdAt: item['createdAt'] is String
              ? Value<DateTime>(
                  DateTime.tryParse(item['createdAt'] as String) ??
                      DateTime.now(),
                )
              : const Value<DateTime>.absent(),
        );
        biomarkers.add(companion);
        parsedBiomarkers.add(
          _ParsedBiomarker(
            originalId: item['id'] is int ? item['id'] as int : null,
            updatedAt: item['updatedAt'] is String
                ? DateTime.tryParse(item['updatedAt'] as String)
                : null,
            companion: companion,
          ),
        );
      }
    }

    return _ParsedBackup(
      profile: profile,
      customFoods: customFoods,
      dailyLogs: dailyLogs,
      weightLogs: weightLogs,
      parsedWeightLogs: parsedWeightLogs,
      waterLogs: waterLogs,
      mealGoals: mealGoals,
      workoutLogs: workoutLogs,
      recipes: recipes,
      bodyMeasurements: bodyMeasurements,
      supplements: supplements,
      biomarkers: biomarkers,
      parsedBiomarkers: parsedBiomarkers,
    );
  }

  List<dynamic> _requireList(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is! List<dynamic>) {
      throw BackupFormatException('Missing or invalid list field "$key".');
    }
    return value;
  }

  String _requireString(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is! String) {
      throw BackupFormatException('Missing or invalid string field "$key".');
    }
    return value;
  }

  int _requireInt(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is! int) {
      throw BackupFormatException('Missing or invalid int field "$key".');
    }
    return value;
  }

  double _requireDouble(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is num) {
      return value.toDouble();
    }
    throw BackupFormatException('Missing or invalid numeric field "$key".');
  }

  double _optionalDouble(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value == null) {
      return 0.0;
    }
    if (value is num) {
      return value.toDouble();
    }
    throw BackupFormatException('Invalid numeric field "$key".');
  }
}

class _ParsedCustomFood {
  const _ParsedCustomFood({
    required this.originalId,
    required this.food,
    required this.units,
  });

  final int? originalId;
  final FoodsCompanion food;
  final List<FoodUnitsCompanion> units;
}

class _ParsedDailyLog {
  const _ParsedDailyLog({
    this.originalId,
    this.updatedAt,
    required this.foodId,
    required this.foodNameEn,
    required this.foodIsCustom,
    required this.companion,
  });

  final int? originalId;
  final DateTime? updatedAt;
  final int? foodId;
  final String? foodNameEn;
  final bool foodIsCustom;
  final DailyLogsCompanion companion;
}

class _ParsedWeightLog {
  const _ParsedWeightLog({
    this.originalId,
    this.updatedAt,
    required this.companion,
  });

  final int? originalId;
  final DateTime? updatedAt;
  final WeightLogsCompanion companion;
}

class _ParsedBiomarker {
  const _ParsedBiomarker({
    this.originalId,
    this.updatedAt,
    required this.companion,
  });

  final int? originalId;
  final DateTime? updatedAt;
  final BiomarkersCompanion companion;
}

class _ParsedRecipeItem {
  const _ParsedRecipeItem({
    required this.foodId,
    required this.foodNameEn,
    required this.foodIsCustom,
    required this.companion,
  });

  final int foodId;
  final String? foodNameEn;
  final bool foodIsCustom;
  final RecipeItemsCompanion companion;
}

class _ParsedRecipe {
  const _ParsedRecipe({
    required this.recipe,
    required this.items,
  });

  final RecipesCompanion recipe;
  final List<_ParsedRecipeItem> items;
}

class _ParsedSupplement {
  const _ParsedSupplement({
    required this.supplement,
    required this.logDates,
  });

  final SupplementsCompanion supplement;
  final List<String> logDates;
}

class _ParsedBackup {
  const _ParsedBackup({
    required this.profile,
    required this.customFoods,
    required this.dailyLogs,
    required this.weightLogs,
    this.parsedWeightLogs = const <_ParsedWeightLog>[],
    this.waterLogs = const <WaterLogsCompanion>[],
    this.mealGoals = const <MealGoalsCompanion>[],
    this.workoutLogs = const <WorkoutLogsCompanion>[],
    this.recipes = const <_ParsedRecipe>[],
    this.bodyMeasurements = const <BodyMeasurementsCompanion>[],
    this.supplements = const <_ParsedSupplement>[],
    this.biomarkers = const <BiomarkersCompanion>[],
    this.parsedBiomarkers = const <_ParsedBiomarker>[],
  });

  final UserProfilesCompanion? profile;
  final List<_ParsedCustomFood> customFoods;
  final List<_ParsedDailyLog> dailyLogs;
  final List<WeightLogsCompanion> weightLogs;
  final List<_ParsedWeightLog> parsedWeightLogs;
  final List<WaterLogsCompanion> waterLogs;
  final List<MealGoalsCompanion> mealGoals;
  final List<WorkoutLogsCompanion> workoutLogs;
  final List<_ParsedRecipe> recipes;
  final List<BodyMeasurementsCompanion> bodyMeasurements;
  final List<_ParsedSupplement> supplements;
  final List<BiomarkersCompanion> biomarkers;
  final List<_ParsedBiomarker> parsedBiomarkers;
}

final Provider<BackupService> backupServiceProvider = Provider<BackupService>(
  (Ref ref) => BackupService(ref.watch(appDatabaseProvider)),
);
