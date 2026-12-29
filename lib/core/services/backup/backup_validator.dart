import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/services/backup/backup_models.dart';

/// Validates and parses MacroLab JSON backup payloads into strongly typed
/// Drift companions before any database mutation occurs.
class BackupValidator {
  const BackupValidator({this.supportedVersion = 1});

  final int supportedVersion;

  /// Parses [jsonContent] and validates its schema integrity.
  /// Throws [BackupFormatException] if the payload is malformed or unsupported.
  ParsedBackup parseAndValidate(String jsonContent) {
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
    if (version is! int || version != supportedVersion) {
      throw BackupFormatException('Unsupported backup version: $version');
    }

    final UserProfilesCompanion? profile = _parseProfile(decoded['userProfile']);
    final List<ParsedCustomFood> customFoods = _parseCustomFoods(
      _requireList(decoded, 'customFoods'),
    );
    final List<ParsedDailyLog> dailyLogs = _parseDailyLogs(
      _requireList(decoded, 'dailyLogs'),
    );
    final ({
      List<WeightLogsCompanion> companions,
      List<ParsedWeightLog> parsed,
    }) weights = _parseWeightLogs(_requireList(decoded, 'weightLogs'));
    final List<WaterLogsCompanion> waterLogs = _parseWaterLogs(
      decoded['waterLogs'],
    );
    final List<MealGoalsCompanion> mealGoals = _parseMealGoals(
      decoded['mealGoals'],
    );
    final List<WorkoutLogsCompanion> workoutLogs = _parseWorkoutLogs(
      decoded['workoutLogs'],
    );
    final List<ParsedRecipe> recipes = _parseRecipes(decoded['recipes']);
    final List<BodyMeasurementsCompanion> bodyMeasurements =
        _parseBodyMeasurements(decoded['bodyMeasurements']);
    final List<ParsedSupplement> supplements = _parseSupplements(
      decoded['supplements'],
    );
    final ({
      List<BiomarkersCompanion> companions,
      List<ParsedBiomarker> parsed,
    }) biomarkers = _parseBiomarkers(decoded['biomarkers']);

    return ParsedBackup(
      profile: profile,
      customFoods: customFoods,
      dailyLogs: dailyLogs,
      weightLogs: weights.companions,
      parsedWeightLogs: weights.parsed,
      waterLogs: waterLogs,
      mealGoals: mealGoals,
      workoutLogs: workoutLogs,
      recipes: recipes,
      bodyMeasurements: bodyMeasurements,
      supplements: supplements,
      biomarkers: biomarkers.companions,
      parsedBiomarkers: biomarkers.parsed,
    );
  }

  UserProfilesCompanion? _parseProfile(Object? rawProfile) {
    if (rawProfile == null) {
      return null;
    }
    if (rawProfile is! Map<String, dynamic>) {
      throw const BackupFormatException('userProfile must be an object.');
    }
    return UserProfilesCompanion.insert(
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
          : Value<int>(
              (_requireDouble(rawProfile, 'currentWeightKg') * 35.0).round(),
            ),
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

  List<ParsedCustomFood> _parseCustomFoods(List<dynamic> rawCustomFoods) {
    final List<ParsedCustomFood> customFoods = <ParsedCustomFood>[];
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
        ParsedCustomFood(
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
            fiberPer100g: Value<double?>(
              _optionalNullableDouble(item, 'fiberPer100g'),
            ),
            sodiumMgPer100g: Value<double?>(
              _optionalNullableDouble(item, 'sodiumMgPer100g'),
            ),
            sugarPer100g: Value<double?>(
              _optionalNullableDouble(item, 'sugarPer100g'),
            ),
            saturatedFatPer100g: Value<double?>(
              _optionalNullableDouble(item, 'saturatedFatPer100g'),
            ),
            transFatGrams: Value<double?>(
              _optionalNullableDouble(item, 'transFatGrams'),
            ),
            cholesterolMg: Value<double?>(
              _optionalNullableDouble(item, 'cholesterolMg'),
            ),
            addedSugarGrams: Value<double?>(
              _optionalNullableDouble(item, 'addedSugarGrams'),
            ),
            vitaminDMcg: Value<double?>(
              _optionalNullableDouble(item, 'vitaminDMcg'),
            ),
            calciumMg: Value<double?>(
              _optionalNullableDouble(item, 'calciumMg'),
            ),
            ironMg: Value<double?>(_optionalNullableDouble(item, 'ironMg')),
            potassiumMg: Value<double?>(
              _optionalNullableDouble(item, 'potassiumMg'),
            ),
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
            source: item['source'] is String &&
                    (item['source'] as String).trim().isNotEmpty
                ? Value<String?>((item['source'] as String).trim())
                : const Value<String?>.absent(),
            isCustom: const Value<bool>(true),
          ),
          units: units,
        ),
      );
    }
    return customFoods;
  }

  List<ParsedDailyLog> _parseDailyLogs(List<dynamic> rawDailyLogs) {
    final List<ParsedDailyLog> dailyLogs = <ParsedDailyLog>[];
    for (final Object? item in rawDailyLogs) {
      if (item is! Map<String, dynamic>) {
        throw const BackupFormatException('Invalid dailyLog item.');
      }
      final Object? rawFoodId = item['foodId'];
      if (rawFoodId != null && rawFoodId is! int) {
        throw const BackupFormatException(
          'dailyLog foodId must be an int or null.',
        );
      }
      dailyLogs.add(
        ParsedDailyLog(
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
    return dailyLogs;
  }

  ({List<WeightLogsCompanion> companions, List<ParsedWeightLog> parsed})
      _parseWeightLogs(List<dynamic> rawWeightLogs) {
    final List<WeightLogsCompanion> weightLogs = <WeightLogsCompanion>[];
    final List<ParsedWeightLog> parsedWeightLogs = <ParsedWeightLog>[];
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
        ParsedWeightLog(
          originalId: item['id'] is int ? item['id'] as int : null,
          updatedAt: item['updatedAt'] is String
              ? DateTime.tryParse(item['updatedAt'] as String)
              : null,
          companion: companion,
        ),
      );
    }
    return (companions: weightLogs, parsed: parsedWeightLogs);
  }

  List<WaterLogsCompanion> _parseWaterLogs(Object? rawWaterLogs) {
    final List<WaterLogsCompanion> waterLogs = <WaterLogsCompanion>[];
    if (rawWaterLogs is! List<dynamic>) {
      return waterLogs;
    }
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
    return waterLogs;
  }

  List<MealGoalsCompanion> _parseMealGoals(Object? rawMealGoals) {
    final List<MealGoalsCompanion> mealGoals = <MealGoalsCompanion>[];
    if (rawMealGoals is! List<dynamic>) {
      return mealGoals;
    }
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
    return mealGoals;
  }

  List<WorkoutLogsCompanion> _parseWorkoutLogs(Object? rawWorkoutLogs) {
    final List<WorkoutLogsCompanion> workoutLogs = <WorkoutLogsCompanion>[];
    if (rawWorkoutLogs is! List<dynamic>) {
      return workoutLogs;
    }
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
    return workoutLogs;
  }

  List<ParsedRecipe> _parseRecipes(Object? rawRecipes) {
    final List<ParsedRecipe> recipes = <ParsedRecipe>[];
    if (rawRecipes == null) {
      return recipes;
    }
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
      final List<ParsedRecipeItem> parsedItems = <ParsedRecipeItem>[];
      for (final Object? ri in rawItems) {
        if (ri is! Map<String, dynamic>) {
          throw const BackupFormatException('Invalid recipe ingredient.');
        }
        parsedItems.add(
          ParsedRecipeItem(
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
        ParsedRecipe(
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
    return recipes;
  }

  List<BodyMeasurementsCompanion> _parseBodyMeasurements(
    Object? rawMeasurements,
  ) {
    final List<BodyMeasurementsCompanion> bodyMeasurements =
        <BodyMeasurementsCompanion>[];
    if (rawMeasurements == null) {
      return bodyMeasurements;
    }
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
              ? Value<double?>((item['estimatedBodyFatPct'] as num).toDouble())
              : const Value<double?>.absent(),
        ),
      );
    }
    return bodyMeasurements;
  }

  List<ParsedSupplement> _parseSupplements(Object? rawSupplements) {
    final List<ParsedSupplement> supplements = <ParsedSupplement>[];
    if (rawSupplements == null) {
      return supplements;
    }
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
        ParsedSupplement(
          supplement: SupplementsCompanion.insert(
            name: _requireString(item, 'name'),
            doseLabel: _requireString(item, 'doseLabel'),
            isActive: Value<bool>(item['isActive'] != false),
          ),
          logDates: rawDates.whereType<String>().toList(),
        ),
      );
    }
    return supplements;
  }

  ({List<BiomarkersCompanion> companions, List<ParsedBiomarker> parsed})
      _parseBiomarkers(Object? rawBiomarkers) {
    final List<BiomarkersCompanion> biomarkers = <BiomarkersCompanion>[];
    final List<ParsedBiomarker> parsedBiomarkers = <ParsedBiomarker>[];
    if (rawBiomarkers == null) {
      return (companions: biomarkers, parsed: parsedBiomarkers);
    }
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
        ParsedBiomarker(
          originalId: item['id'] is int ? item['id'] as int : null,
          updatedAt: item['updatedAt'] is String
              ? DateTime.tryParse(item['updatedAt'] as String)
              : null,
          companion: companion,
        ),
      );
    }
    return (companions: biomarkers, parsed: parsedBiomarkers);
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

  double? _optionalNullableDouble(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toDouble();
    }
    throw BackupFormatException('Invalid numeric field "$key".');
  }
}
