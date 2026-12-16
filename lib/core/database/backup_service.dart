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

    return _ParsedBackup(
      profile: profile,
      customFoods: customFoods,
      dailyLogs: dailyLogs,
      weightLogs: weightLogs,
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

class _ParsedBackup {
  const _ParsedBackup({
    required this.profile,
    required this.customFoods,
    required this.dailyLogs,
    required this.weightLogs,
  });

  final UserProfilesCompanion? profile;
  final List<_ParsedCustomFood> customFoods;
  final List<_ParsedDailyLog> dailyLogs;
  final List<WeightLogsCompanion> weightLogs;
}

final Provider<BackupService> backupServiceProvider = Provider<BackupService>(
  (Ref ref) => BackupService(ref.watch(appDatabaseProvider)),
);
