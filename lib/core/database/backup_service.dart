import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/date_formatter.dart';

/// Thrown when an imported backup JSON does not match the MacroLab schema.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Offline JSON export/import service for MacroLab's local Drift database.
class BackupService {
  const BackupService(this.db);

  static const int currentVersion = 1;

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

    final Map<String, dynamic> payload = <String, dynamic>{
      'version': currentVersion,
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
              'logDate': entry.logDate,
              'weightKg': entry.weightKg,
              'note': entry.note,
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
              'type': b.type,
              'name': b.name,
              'value': b.value,
              'unit': b.unit,
              'referenceMin': b.referenceMin,
              'referenceMax': b.referenceMax,
              'measuredAt': b.measuredAt,
              'notes': b.notes,
              'createdAt': b.createdAt.toIso8601String(),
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
    } catch (_) {
      // Fallback to application documents directory below.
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
    } catch (_) {
      return const <File>[];
    }
  }

  /// Reads UTF-8 JSON content from [file] and restores it via [importFromJson].
  Future<void> importFromFile(File file) async {
    final String content = await file.readAsString();
    await importFromJson(content);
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
    for (final Object? item in rawWeightLogs) {
      if (item is! Map<String, dynamic>) {
        throw const BackupFormatException('Invalid weightLog item.');
      }
      final Object? note = item['note'];
      weightLogs.add(
        WeightLogsCompanion.insert(
          logDate: _requireString(item, 'logDate'),
          weightKg: _requireDouble(item, 'weightKg'),
          note: note is String
              ? Value<String>(note)
              : const Value<String>.absent(),
        ),
      );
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
    final Object? rawBiomarkers = decoded['biomarkers'];
    if (rawBiomarkers != null) {
      if (rawBiomarkers is! List<dynamic>) {
        throw const BackupFormatException('biomarkers must be a list.');
      }
      for (final Object? item in rawBiomarkers) {
        if (item is! Map<String, dynamic>) {
          throw const BackupFormatException('Invalid biomarker item.');
        }
        biomarkers.add(
          BiomarkersCompanion.insert(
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
          ),
        );
      }
    }

    return _ParsedBackup(
      profile: profile,
      customFoods: customFoods,
      dailyLogs: dailyLogs,
      weightLogs: weightLogs,
      recipes: recipes,
      bodyMeasurements: bodyMeasurements,
      supplements: supplements,
      biomarkers: biomarkers,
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
    required this.foodId,
    required this.foodNameEn,
    required this.foodIsCustom,
    required this.companion,
  });

  final int? foodId;
  final String? foodNameEn;
  final bool foodIsCustom;
  final DailyLogsCompanion companion;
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
    this.recipes = const <_ParsedRecipe>[],
    this.bodyMeasurements = const <BodyMeasurementsCompanion>[],
    this.supplements = const <_ParsedSupplement>[],
    this.biomarkers = const <BiomarkersCompanion>[],
  });

  final UserProfilesCompanion? profile;
  final List<_ParsedCustomFood> customFoods;
  final List<_ParsedDailyLog> dailyLogs;
  final List<WeightLogsCompanion> weightLogs;
  final List<_ParsedRecipe> recipes;
  final List<BodyMeasurementsCompanion> bodyMeasurements;
  final List<_ParsedSupplement> supplements;
  final List<BiomarkersCompanion> biomarkers;
}

final Provider<BackupService> backupServiceProvider = Provider<BackupService>(
  (Ref ref) => BackupService(ref.watch(appDatabaseProvider)),
);
