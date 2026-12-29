// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentWeightKgMeta = const VerificationMeta(
    'currentWeightKg',
  );
  @override
  late final GeneratedColumn<double> currentWeightKg = GeneratedColumn<double>(
    'current_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityLevelMeta = const VerificationMeta(
    'activityLevel',
  );
  @override
  late final GeneratedColumn<String> activityLevel = GeneratedColumn<String>(
    'activity_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyCaloriesMeta = const VerificationMeta(
    'dailyCalories',
  );
  @override
  late final GeneratedColumn<double> dailyCalories = GeneratedColumn<double>(
    'daily_calories',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGramsMeta = const VerificationMeta(
    'proteinGrams',
  );
  @override
  late final GeneratedColumn<double> proteinGrams = GeneratedColumn<double>(
    'protein_grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsGramsMeta = const VerificationMeta(
    'carbsGrams',
  );
  @override
  late final GeneratedColumn<double> carbsGrams = GeneratedColumn<double>(
    'carbs_grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatsGramsMeta = const VerificationMeta(
    'fatsGrams',
  );
  @override
  late final GeneratedColumn<double> fatsGrams = GeneratedColumn<double>(
    'fats_grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyWaterGoalMlMeta = const VerificationMeta(
    'dailyWaterGoalMl',
  );
  @override
  late final GeneratedColumn<int> dailyWaterGoalMl = GeneratedColumn<int>(
    'daily_water_goal_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(2500),
  );
  static const VerificationMeta _dailySodiumLimitMgMeta =
      const VerificationMeta('dailySodiumLimitMg');
  @override
  late final GeneratedColumn<double> dailySodiumLimitMg =
      GeneratedColumn<double>(
        'daily_sodium_limit_mg',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant<double>(2300.0),
      );
  static const VerificationMeta _trainingDaysMaskMeta = const VerificationMeta(
    'trainingDaysMask',
  );
  @override
  late final GeneratedColumn<String> trainingDaysMask = GeneratedColumn<String>(
    'training_days_mask',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('1,3,5'),
  );
  static const VerificationMeta _trainingDayCalorieBonusMeta =
      const VerificationMeta('trainingDayCalorieBonus');
  @override
  late final GeneratedColumn<double> trainingDayCalorieBonus =
      GeneratedColumn<double>(
        'training_day_calorie_bonus',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant<double>(0.0),
      );
  static const VerificationMeta _trainingDayCarbBonusGramsMeta =
      const VerificationMeta('trainingDayCarbBonusGrams');
  @override
  late final GeneratedColumn<double> trainingDayCarbBonusGrams =
      GeneratedColumn<double>(
        'training_day_carb_bonus_grams',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant<double>(0.0),
      );
  static const VerificationMeta _lastCoachingCheckDateMeta =
      const VerificationMeta('lastCoachingCheckDate');
  @override
  late final GeneratedColumn<String> lastCoachingCheckDate =
      GeneratedColumn<String>(
        'last_coaching_check_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _adaptiveCalorieAdjustmentMeta =
      const VerificationMeta('adaptiveCalorieAdjustment');
  @override
  late final GeneratedColumn<double> adaptiveCalorieAdjustment =
      GeneratedColumn<double>(
        'adaptive_calorie_adjustment',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant<double>(0.0),
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    age,
    sex,
    heightCm,
    currentWeightKg,
    targetWeightKg,
    activityLevel,
    goal,
    dailyCalories,
    proteinGrams,
    carbsGrams,
    fatsGrams,
    dailyWaterGoalMl,
    dailySodiumLimitMg,
    trainingDaysMask,
    trainingDayCalorieBonus,
    trainingDayCarbBonusGrams,
    lastCoachingCheckDate,
    adaptiveCalorieAdjustment,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('current_weight_kg')) {
      context.handle(
        _currentWeightKgMeta,
        currentWeightKg.isAcceptableOrUnknown(
          data['current_weight_kg']!,
          _currentWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentWeightKgMeta);
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWeightKgMeta);
    }
    if (data.containsKey('activity_level')) {
      context.handle(
        _activityLevelMeta,
        activityLevel.isAcceptableOrUnknown(
          data['activity_level']!,
          _activityLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityLevelMeta);
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    } else if (isInserting) {
      context.missing(_goalMeta);
    }
    if (data.containsKey('daily_calories')) {
      context.handle(
        _dailyCaloriesMeta,
        dailyCalories.isAcceptableOrUnknown(
          data['daily_calories']!,
          _dailyCaloriesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyCaloriesMeta);
    }
    if (data.containsKey('protein_grams')) {
      context.handle(
        _proteinGramsMeta,
        proteinGrams.isAcceptableOrUnknown(
          data['protein_grams']!,
          _proteinGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_proteinGramsMeta);
    }
    if (data.containsKey('carbs_grams')) {
      context.handle(
        _carbsGramsMeta,
        carbsGrams.isAcceptableOrUnknown(data['carbs_grams']!, _carbsGramsMeta),
      );
    } else if (isInserting) {
      context.missing(_carbsGramsMeta);
    }
    if (data.containsKey('fats_grams')) {
      context.handle(
        _fatsGramsMeta,
        fatsGrams.isAcceptableOrUnknown(data['fats_grams']!, _fatsGramsMeta),
      );
    } else if (isInserting) {
      context.missing(_fatsGramsMeta);
    }
    if (data.containsKey('daily_water_goal_ml')) {
      context.handle(
        _dailyWaterGoalMlMeta,
        dailyWaterGoalMl.isAcceptableOrUnknown(
          data['daily_water_goal_ml']!,
          _dailyWaterGoalMlMeta,
        ),
      );
    }
    if (data.containsKey('daily_sodium_limit_mg')) {
      context.handle(
        _dailySodiumLimitMgMeta,
        dailySodiumLimitMg.isAcceptableOrUnknown(
          data['daily_sodium_limit_mg']!,
          _dailySodiumLimitMgMeta,
        ),
      );
    }
    if (data.containsKey('training_days_mask')) {
      context.handle(
        _trainingDaysMaskMeta,
        trainingDaysMask.isAcceptableOrUnknown(
          data['training_days_mask']!,
          _trainingDaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('training_day_calorie_bonus')) {
      context.handle(
        _trainingDayCalorieBonusMeta,
        trainingDayCalorieBonus.isAcceptableOrUnknown(
          data['training_day_calorie_bonus']!,
          _trainingDayCalorieBonusMeta,
        ),
      );
    }
    if (data.containsKey('training_day_carb_bonus_grams')) {
      context.handle(
        _trainingDayCarbBonusGramsMeta,
        trainingDayCarbBonusGrams.isAcceptableOrUnknown(
          data['training_day_carb_bonus_grams']!,
          _trainingDayCarbBonusGramsMeta,
        ),
      );
    }
    if (data.containsKey('last_coaching_check_date')) {
      context.handle(
        _lastCoachingCheckDateMeta,
        lastCoachingCheckDate.isAcceptableOrUnknown(
          data['last_coaching_check_date']!,
          _lastCoachingCheckDateMeta,
        ),
      );
    }
    if (data.containsKey('adaptive_calorie_adjustment')) {
      context.handle(
        _adaptiveCalorieAdjustmentMeta,
        adaptiveCalorieAdjustment.isAcceptableOrUnknown(
          data['adaptive_calorie_adjustment']!,
          _adaptiveCalorieAdjustmentMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      currentWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_weight_kg'],
      )!,
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      )!,
      activityLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_level'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      dailyCalories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_calories'],
      )!,
      proteinGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_grams'],
      )!,
      carbsGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_grams'],
      )!,
      fatsGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fats_grams'],
      )!,
      dailyWaterGoalMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_water_goal_ml'],
      )!,
      dailySodiumLimitMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_sodium_limit_mg'],
      )!,
      trainingDaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}training_days_mask'],
      )!,
      trainingDayCalorieBonus: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}training_day_calorie_bonus'],
      )!,
      trainingDayCarbBonusGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}training_day_carb_bonus_grams'],
      )!,
      lastCoachingCheckDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_coaching_check_date'],
      ),
      adaptiveCalorieAdjustment: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}adaptive_calorie_adjustment'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final int id;
  final int age;

  /// Expected values: `'male'` or `'female'`.
  final String sex;
  final double heightCm;
  final double currentWeightKg;
  final double targetWeightKg;
  final String activityLevel;

  /// Expected values: `'lose'`, `'recomp'`, `'maintain'`, or `'gain'`.
  final String goal;
  final double dailyCalories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;

  /// Daily hydration goal in milliliters (default: `(currentWeightKg * 35).round()`).
  final int dailyWaterGoalMl;

  /// Daily sodium ceiling in milligrams (WHO/FDA guideline default: 2300 mg).
  final double dailySodiumLimitMg;

  /// Comma-separated ISO weekdays (`1`=Mon..`7`=Sun) marked as training days.
  final String trainingDaysMask;

  /// Extra calorie allowance applied automatically on training days.
  final double trainingDayCalorieBonus;

  /// Extra carbohydrate grams applied automatically on training days.
  final double trainingDayCarbBonusGrams;

  /// Local ISO date (`YYYY-MM-DD`) when weekly adaptive coaching was last
  /// accepted or dismissed.
  final String? lastCoachingCheckDate;

  /// Cumulative adaptive calorie adjustment applied by weekly coaching.
  final double adaptiveCalorieAdjustment;
  final DateTime updatedAt;
  const UserProfile({
    required this.id,
    required this.age,
    required this.sex,
    required this.heightCm,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.activityLevel,
    required this.goal,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.dailyWaterGoalMl,
    required this.dailySodiumLimitMg,
    required this.trainingDaysMask,
    required this.trainingDayCalorieBonus,
    required this.trainingDayCarbBonusGrams,
    this.lastCoachingCheckDate,
    required this.adaptiveCalorieAdjustment,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['age'] = Variable<int>(age);
    map['sex'] = Variable<String>(sex);
    map['height_cm'] = Variable<double>(heightCm);
    map['current_weight_kg'] = Variable<double>(currentWeightKg);
    map['target_weight_kg'] = Variable<double>(targetWeightKg);
    map['activity_level'] = Variable<String>(activityLevel);
    map['goal'] = Variable<String>(goal);
    map['daily_calories'] = Variable<double>(dailyCalories);
    map['protein_grams'] = Variable<double>(proteinGrams);
    map['carbs_grams'] = Variable<double>(carbsGrams);
    map['fats_grams'] = Variable<double>(fatsGrams);
    map['daily_water_goal_ml'] = Variable<int>(dailyWaterGoalMl);
    map['daily_sodium_limit_mg'] = Variable<double>(dailySodiumLimitMg);
    map['training_days_mask'] = Variable<String>(trainingDaysMask);
    map['training_day_calorie_bonus'] = Variable<double>(
      trainingDayCalorieBonus,
    );
    map['training_day_carb_bonus_grams'] = Variable<double>(
      trainingDayCarbBonusGrams,
    );
    if (!nullToAbsent || lastCoachingCheckDate != null) {
      map['last_coaching_check_date'] = Variable<String>(lastCoachingCheckDate);
    }
    map['adaptive_calorie_adjustment'] = Variable<double>(
      adaptiveCalorieAdjustment,
    );
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      age: Value(age),
      sex: Value(sex),
      heightCm: Value(heightCm),
      currentWeightKg: Value(currentWeightKg),
      targetWeightKg: Value(targetWeightKg),
      activityLevel: Value(activityLevel),
      goal: Value(goal),
      dailyCalories: Value(dailyCalories),
      proteinGrams: Value(proteinGrams),
      carbsGrams: Value(carbsGrams),
      fatsGrams: Value(fatsGrams),
      dailyWaterGoalMl: Value(dailyWaterGoalMl),
      dailySodiumLimitMg: Value(dailySodiumLimitMg),
      trainingDaysMask: Value(trainingDaysMask),
      trainingDayCalorieBonus: Value(trainingDayCalorieBonus),
      trainingDayCarbBonusGrams: Value(trainingDayCarbBonusGrams),
      lastCoachingCheckDate: lastCoachingCheckDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCoachingCheckDate),
      adaptiveCalorieAdjustment: Value(adaptiveCalorieAdjustment),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<int>(json['id']),
      age: serializer.fromJson<int>(json['age']),
      sex: serializer.fromJson<String>(json['sex']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      currentWeightKg: serializer.fromJson<double>(json['currentWeightKg']),
      targetWeightKg: serializer.fromJson<double>(json['targetWeightKg']),
      activityLevel: serializer.fromJson<String>(json['activityLevel']),
      goal: serializer.fromJson<String>(json['goal']),
      dailyCalories: serializer.fromJson<double>(json['dailyCalories']),
      proteinGrams: serializer.fromJson<double>(json['proteinGrams']),
      carbsGrams: serializer.fromJson<double>(json['carbsGrams']),
      fatsGrams: serializer.fromJson<double>(json['fatsGrams']),
      dailyWaterGoalMl: serializer.fromJson<int>(json['dailyWaterGoalMl']),
      dailySodiumLimitMg: serializer.fromJson<double>(
        json['dailySodiumLimitMg'],
      ),
      trainingDaysMask: serializer.fromJson<String>(json['trainingDaysMask']),
      trainingDayCalorieBonus: serializer.fromJson<double>(
        json['trainingDayCalorieBonus'],
      ),
      trainingDayCarbBonusGrams: serializer.fromJson<double>(
        json['trainingDayCarbBonusGrams'],
      ),
      lastCoachingCheckDate: serializer.fromJson<String?>(
        json['lastCoachingCheckDate'],
      ),
      adaptiveCalorieAdjustment: serializer.fromJson<double>(
        json['adaptiveCalorieAdjustment'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'age': serializer.toJson<int>(age),
      'sex': serializer.toJson<String>(sex),
      'heightCm': serializer.toJson<double>(heightCm),
      'currentWeightKg': serializer.toJson<double>(currentWeightKg),
      'targetWeightKg': serializer.toJson<double>(targetWeightKg),
      'activityLevel': serializer.toJson<String>(activityLevel),
      'goal': serializer.toJson<String>(goal),
      'dailyCalories': serializer.toJson<double>(dailyCalories),
      'proteinGrams': serializer.toJson<double>(proteinGrams),
      'carbsGrams': serializer.toJson<double>(carbsGrams),
      'fatsGrams': serializer.toJson<double>(fatsGrams),
      'dailyWaterGoalMl': serializer.toJson<int>(dailyWaterGoalMl),
      'dailySodiumLimitMg': serializer.toJson<double>(dailySodiumLimitMg),
      'trainingDaysMask': serializer.toJson<String>(trainingDaysMask),
      'trainingDayCalorieBonus': serializer.toJson<double>(
        trainingDayCalorieBonus,
      ),
      'trainingDayCarbBonusGrams': serializer.toJson<double>(
        trainingDayCarbBonusGrams,
      ),
      'lastCoachingCheckDate': serializer.toJson<String?>(
        lastCoachingCheckDate,
      ),
      'adaptiveCalorieAdjustment': serializer.toJson<double>(
        adaptiveCalorieAdjustment,
      ),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProfile copyWith({
    int? id,
    int? age,
    String? sex,
    double? heightCm,
    double? currentWeightKg,
    double? targetWeightKg,
    String? activityLevel,
    String? goal,
    double? dailyCalories,
    double? proteinGrams,
    double? carbsGrams,
    double? fatsGrams,
    int? dailyWaterGoalMl,
    double? dailySodiumLimitMg,
    String? trainingDaysMask,
    double? trainingDayCalorieBonus,
    double? trainingDayCarbBonusGrams,
    Value<String?> lastCoachingCheckDate = const Value.absent(),
    double? adaptiveCalorieAdjustment,
    DateTime? updatedAt,
  }) => UserProfile(
    id: id ?? this.id,
    age: age ?? this.age,
    sex: sex ?? this.sex,
    heightCm: heightCm ?? this.heightCm,
    currentWeightKg: currentWeightKg ?? this.currentWeightKg,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    activityLevel: activityLevel ?? this.activityLevel,
    goal: goal ?? this.goal,
    dailyCalories: dailyCalories ?? this.dailyCalories,
    proteinGrams: proteinGrams ?? this.proteinGrams,
    carbsGrams: carbsGrams ?? this.carbsGrams,
    fatsGrams: fatsGrams ?? this.fatsGrams,
    dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
    dailySodiumLimitMg: dailySodiumLimitMg ?? this.dailySodiumLimitMg,
    trainingDaysMask: trainingDaysMask ?? this.trainingDaysMask,
    trainingDayCalorieBonus:
        trainingDayCalorieBonus ?? this.trainingDayCalorieBonus,
    trainingDayCarbBonusGrams:
        trainingDayCarbBonusGrams ?? this.trainingDayCarbBonusGrams,
    lastCoachingCheckDate: lastCoachingCheckDate.present
        ? lastCoachingCheckDate.value
        : this.lastCoachingCheckDate,
    adaptiveCalorieAdjustment:
        adaptiveCalorieAdjustment ?? this.adaptiveCalorieAdjustment,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      age: data.age.present ? data.age.value : this.age,
      sex: data.sex.present ? data.sex.value : this.sex,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      currentWeightKg: data.currentWeightKg.present
          ? data.currentWeightKg.value
          : this.currentWeightKg,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      goal: data.goal.present ? data.goal.value : this.goal,
      dailyCalories: data.dailyCalories.present
          ? data.dailyCalories.value
          : this.dailyCalories,
      proteinGrams: data.proteinGrams.present
          ? data.proteinGrams.value
          : this.proteinGrams,
      carbsGrams: data.carbsGrams.present
          ? data.carbsGrams.value
          : this.carbsGrams,
      fatsGrams: data.fatsGrams.present ? data.fatsGrams.value : this.fatsGrams,
      dailyWaterGoalMl: data.dailyWaterGoalMl.present
          ? data.dailyWaterGoalMl.value
          : this.dailyWaterGoalMl,
      dailySodiumLimitMg: data.dailySodiumLimitMg.present
          ? data.dailySodiumLimitMg.value
          : this.dailySodiumLimitMg,
      trainingDaysMask: data.trainingDaysMask.present
          ? data.trainingDaysMask.value
          : this.trainingDaysMask,
      trainingDayCalorieBonus: data.trainingDayCalorieBonus.present
          ? data.trainingDayCalorieBonus.value
          : this.trainingDayCalorieBonus,
      trainingDayCarbBonusGrams: data.trainingDayCarbBonusGrams.present
          ? data.trainingDayCarbBonusGrams.value
          : this.trainingDayCarbBonusGrams,
      lastCoachingCheckDate: data.lastCoachingCheckDate.present
          ? data.lastCoachingCheckDate.value
          : this.lastCoachingCheckDate,
      adaptiveCalorieAdjustment: data.adaptiveCalorieAdjustment.present
          ? data.adaptiveCalorieAdjustment.value
          : this.adaptiveCalorieAdjustment,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('heightCm: $heightCm, ')
          ..write('currentWeightKg: $currentWeightKg, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('goal: $goal, ')
          ..write('dailyCalories: $dailyCalories, ')
          ..write('proteinGrams: $proteinGrams, ')
          ..write('carbsGrams: $carbsGrams, ')
          ..write('fatsGrams: $fatsGrams, ')
          ..write('dailyWaterGoalMl: $dailyWaterGoalMl, ')
          ..write('dailySodiumLimitMg: $dailySodiumLimitMg, ')
          ..write('trainingDaysMask: $trainingDaysMask, ')
          ..write('trainingDayCalorieBonus: $trainingDayCalorieBonus, ')
          ..write('trainingDayCarbBonusGrams: $trainingDayCarbBonusGrams, ')
          ..write('lastCoachingCheckDate: $lastCoachingCheckDate, ')
          ..write('adaptiveCalorieAdjustment: $adaptiveCalorieAdjustment, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    age,
    sex,
    heightCm,
    currentWeightKg,
    targetWeightKg,
    activityLevel,
    goal,
    dailyCalories,
    proteinGrams,
    carbsGrams,
    fatsGrams,
    dailyWaterGoalMl,
    dailySodiumLimitMg,
    trainingDaysMask,
    trainingDayCalorieBonus,
    trainingDayCarbBonusGrams,
    lastCoachingCheckDate,
    adaptiveCalorieAdjustment,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.age == this.age &&
          other.sex == this.sex &&
          other.heightCm == this.heightCm &&
          other.currentWeightKg == this.currentWeightKg &&
          other.targetWeightKg == this.targetWeightKg &&
          other.activityLevel == this.activityLevel &&
          other.goal == this.goal &&
          other.dailyCalories == this.dailyCalories &&
          other.proteinGrams == this.proteinGrams &&
          other.carbsGrams == this.carbsGrams &&
          other.fatsGrams == this.fatsGrams &&
          other.dailyWaterGoalMl == this.dailyWaterGoalMl &&
          other.dailySodiumLimitMg == this.dailySodiumLimitMg &&
          other.trainingDaysMask == this.trainingDaysMask &&
          other.trainingDayCalorieBonus == this.trainingDayCalorieBonus &&
          other.trainingDayCarbBonusGrams == this.trainingDayCarbBonusGrams &&
          other.lastCoachingCheckDate == this.lastCoachingCheckDate &&
          other.adaptiveCalorieAdjustment == this.adaptiveCalorieAdjustment &&
          other.updatedAt == this.updatedAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<int> id;
  final Value<int> age;
  final Value<String> sex;
  final Value<double> heightCm;
  final Value<double> currentWeightKg;
  final Value<double> targetWeightKg;
  final Value<String> activityLevel;
  final Value<String> goal;
  final Value<double> dailyCalories;
  final Value<double> proteinGrams;
  final Value<double> carbsGrams;
  final Value<double> fatsGrams;
  final Value<int> dailyWaterGoalMl;
  final Value<double> dailySodiumLimitMg;
  final Value<String> trainingDaysMask;
  final Value<double> trainingDayCalorieBonus;
  final Value<double> trainingDayCarbBonusGrams;
  final Value<String?> lastCoachingCheckDate;
  final Value<double> adaptiveCalorieAdjustment;
  final Value<DateTime> updatedAt;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.age = const Value.absent(),
    this.sex = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.currentWeightKg = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.goal = const Value.absent(),
    this.dailyCalories = const Value.absent(),
    this.proteinGrams = const Value.absent(),
    this.carbsGrams = const Value.absent(),
    this.fatsGrams = const Value.absent(),
    this.dailyWaterGoalMl = const Value.absent(),
    this.dailySodiumLimitMg = const Value.absent(),
    this.trainingDaysMask = const Value.absent(),
    this.trainingDayCalorieBonus = const Value.absent(),
    this.trainingDayCarbBonusGrams = const Value.absent(),
    this.lastCoachingCheckDate = const Value.absent(),
    this.adaptiveCalorieAdjustment = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    required int age,
    required String sex,
    required double heightCm,
    required double currentWeightKg,
    required double targetWeightKg,
    required String activityLevel,
    required String goal,
    required double dailyCalories,
    required double proteinGrams,
    required double carbsGrams,
    required double fatsGrams,
    this.dailyWaterGoalMl = const Value.absent(),
    this.dailySodiumLimitMg = const Value.absent(),
    this.trainingDaysMask = const Value.absent(),
    this.trainingDayCalorieBonus = const Value.absent(),
    this.trainingDayCarbBonusGrams = const Value.absent(),
    this.lastCoachingCheckDate = const Value.absent(),
    this.adaptiveCalorieAdjustment = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : age = Value(age),
       sex = Value(sex),
       heightCm = Value(heightCm),
       currentWeightKg = Value(currentWeightKg),
       targetWeightKg = Value(targetWeightKg),
       activityLevel = Value(activityLevel),
       goal = Value(goal),
       dailyCalories = Value(dailyCalories),
       proteinGrams = Value(proteinGrams),
       carbsGrams = Value(carbsGrams),
       fatsGrams = Value(fatsGrams);
  static Insertable<UserProfile> custom({
    Expression<int>? id,
    Expression<int>? age,
    Expression<String>? sex,
    Expression<double>? heightCm,
    Expression<double>? currentWeightKg,
    Expression<double>? targetWeightKg,
    Expression<String>? activityLevel,
    Expression<String>? goal,
    Expression<double>? dailyCalories,
    Expression<double>? proteinGrams,
    Expression<double>? carbsGrams,
    Expression<double>? fatsGrams,
    Expression<int>? dailyWaterGoalMl,
    Expression<double>? dailySodiumLimitMg,
    Expression<String>? trainingDaysMask,
    Expression<double>? trainingDayCalorieBonus,
    Expression<double>? trainingDayCarbBonusGrams,
    Expression<String>? lastCoachingCheckDate,
    Expression<double>? adaptiveCalorieAdjustment,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (age != null) 'age': age,
      if (sex != null) 'sex': sex,
      if (heightCm != null) 'height_cm': heightCm,
      if (currentWeightKg != null) 'current_weight_kg': currentWeightKg,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (goal != null) 'goal': goal,
      if (dailyCalories != null) 'daily_calories': dailyCalories,
      if (proteinGrams != null) 'protein_grams': proteinGrams,
      if (carbsGrams != null) 'carbs_grams': carbsGrams,
      if (fatsGrams != null) 'fats_grams': fatsGrams,
      if (dailyWaterGoalMl != null) 'daily_water_goal_ml': dailyWaterGoalMl,
      if (dailySodiumLimitMg != null)
        'daily_sodium_limit_mg': dailySodiumLimitMg,
      if (trainingDaysMask != null) 'training_days_mask': trainingDaysMask,
      if (trainingDayCalorieBonus != null)
        'training_day_calorie_bonus': trainingDayCalorieBonus,
      if (trainingDayCarbBonusGrams != null)
        'training_day_carb_bonus_grams': trainingDayCarbBonusGrams,
      if (lastCoachingCheckDate != null)
        'last_coaching_check_date': lastCoachingCheckDate,
      if (adaptiveCalorieAdjustment != null)
        'adaptive_calorie_adjustment': adaptiveCalorieAdjustment,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserProfilesCompanion copyWith({
    Value<int>? id,
    Value<int>? age,
    Value<String>? sex,
    Value<double>? heightCm,
    Value<double>? currentWeightKg,
    Value<double>? targetWeightKg,
    Value<String>? activityLevel,
    Value<String>? goal,
    Value<double>? dailyCalories,
    Value<double>? proteinGrams,
    Value<double>? carbsGrams,
    Value<double>? fatsGrams,
    Value<int>? dailyWaterGoalMl,
    Value<double>? dailySodiumLimitMg,
    Value<String>? trainingDaysMask,
    Value<double>? trainingDayCalorieBonus,
    Value<double>? trainingDayCarbBonusGrams,
    Value<String?>? lastCoachingCheckDate,
    Value<double>? adaptiveCalorieAdjustment,
    Value<DateTime>? updatedAt,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      heightCm: heightCm ?? this.heightCm,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatsGrams: fatsGrams ?? this.fatsGrams,
      dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
      dailySodiumLimitMg: dailySodiumLimitMg ?? this.dailySodiumLimitMg,
      trainingDaysMask: trainingDaysMask ?? this.trainingDaysMask,
      trainingDayCalorieBonus:
          trainingDayCalorieBonus ?? this.trainingDayCalorieBonus,
      trainingDayCarbBonusGrams:
          trainingDayCarbBonusGrams ?? this.trainingDayCarbBonusGrams,
      lastCoachingCheckDate:
          lastCoachingCheckDate ?? this.lastCoachingCheckDate,
      adaptiveCalorieAdjustment:
          adaptiveCalorieAdjustment ?? this.adaptiveCalorieAdjustment,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (currentWeightKg.present) {
      map['current_weight_kg'] = Variable<double>(currentWeightKg.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(activityLevel.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (dailyCalories.present) {
      map['daily_calories'] = Variable<double>(dailyCalories.value);
    }
    if (proteinGrams.present) {
      map['protein_grams'] = Variable<double>(proteinGrams.value);
    }
    if (carbsGrams.present) {
      map['carbs_grams'] = Variable<double>(carbsGrams.value);
    }
    if (fatsGrams.present) {
      map['fats_grams'] = Variable<double>(fatsGrams.value);
    }
    if (dailyWaterGoalMl.present) {
      map['daily_water_goal_ml'] = Variable<int>(dailyWaterGoalMl.value);
    }
    if (dailySodiumLimitMg.present) {
      map['daily_sodium_limit_mg'] = Variable<double>(dailySodiumLimitMg.value);
    }
    if (trainingDaysMask.present) {
      map['training_days_mask'] = Variable<String>(trainingDaysMask.value);
    }
    if (trainingDayCalorieBonus.present) {
      map['training_day_calorie_bonus'] = Variable<double>(
        trainingDayCalorieBonus.value,
      );
    }
    if (trainingDayCarbBonusGrams.present) {
      map['training_day_carb_bonus_grams'] = Variable<double>(
        trainingDayCarbBonusGrams.value,
      );
    }
    if (lastCoachingCheckDate.present) {
      map['last_coaching_check_date'] = Variable<String>(
        lastCoachingCheckDate.value,
      );
    }
    if (adaptiveCalorieAdjustment.present) {
      map['adaptive_calorie_adjustment'] = Variable<double>(
        adaptiveCalorieAdjustment.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('heightCm: $heightCm, ')
          ..write('currentWeightKg: $currentWeightKg, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('goal: $goal, ')
          ..write('dailyCalories: $dailyCalories, ')
          ..write('proteinGrams: $proteinGrams, ')
          ..write('carbsGrams: $carbsGrams, ')
          ..write('fatsGrams: $fatsGrams, ')
          ..write('dailyWaterGoalMl: $dailyWaterGoalMl, ')
          ..write('dailySodiumLimitMg: $dailySodiumLimitMg, ')
          ..write('trainingDaysMask: $trainingDaysMask, ')
          ..write('trainingDayCalorieBonus: $trainingDayCalorieBonus, ')
          ..write('trainingDayCarbBonusGrams: $trainingDayCarbBonusGrams, ')
          ..write('lastCoachingCheckDate: $lastCoachingCheckDate, ')
          ..write('adaptiveCalorieAdjustment: $adaptiveCalorieAdjustment, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FoodsTable extends Foods with TableInfo<$FoodsTable, Food> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEsMeta = const VerificationMeta('nameEs');
  @override
  late final GeneratedColumn<String> nameEs = GeneratedColumn<String>(
    'name_es',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesPer100gMeta = const VerificationMeta(
    'caloriesPer100g',
  );
  @override
  late final GeneratedColumn<double> caloriesPer100g = GeneratedColumn<double>(
    'calories_per100g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinPer100gMeta = const VerificationMeta(
    'proteinPer100g',
  );
  @override
  late final GeneratedColumn<double> proteinPer100g = GeneratedColumn<double>(
    'protein_per100g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsPer100gMeta = const VerificationMeta(
    'carbsPer100g',
  );
  @override
  late final GeneratedColumn<double> carbsPer100g = GeneratedColumn<double>(
    'carbs_per100g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatsPer100gMeta = const VerificationMeta(
    'fatsPer100g',
  );
  @override
  late final GeneratedColumn<double> fatsPer100g = GeneratedColumn<double>(
    'fats_per100g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fiberPer100gMeta = const VerificationMeta(
    'fiberPer100g',
  );
  @override
  late final GeneratedColumn<double> fiberPer100g = GeneratedColumn<double>(
    'fiber_per100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgPer100gMeta = const VerificationMeta(
    'sodiumMgPer100g',
  );
  @override
  late final GeneratedColumn<double> sodiumMgPer100g = GeneratedColumn<double>(
    'sodium_mg_per100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarPer100gMeta = const VerificationMeta(
    'sugarPer100g',
  );
  @override
  late final GeneratedColumn<double> sugarPer100g = GeneratedColumn<double>(
    'sugar_per100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saturatedFatPer100gMeta =
      const VerificationMeta('saturatedFatPer100g');
  @override
  late final GeneratedColumn<double> saturatedFatPer100g =
      GeneratedColumn<double>(
        'saturated_fat_per100g',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _transFatGramsMeta = const VerificationMeta(
    'transFatGrams',
  );
  @override
  late final GeneratedColumn<double> transFatGrams = GeneratedColumn<double>(
    'trans_fat_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolMgMeta = const VerificationMeta(
    'cholesterolMg',
  );
  @override
  late final GeneratedColumn<double> cholesterolMg = GeneratedColumn<double>(
    'cholesterol_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedSugarGramsMeta = const VerificationMeta(
    'addedSugarGrams',
  );
  @override
  late final GeneratedColumn<double> addedSugarGrams = GeneratedColumn<double>(
    'added_sugar_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminDMcgMeta = const VerificationMeta(
    'vitaminDMcg',
  );
  @override
  late final GeneratedColumn<double> vitaminDMcg = GeneratedColumn<double>(
    'vitamin_d_mcg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calciumMgMeta = const VerificationMeta(
    'calciumMg',
  );
  @override
  late final GeneratedColumn<double> calciumMg = GeneratedColumn<double>(
    'calcium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ironMgMeta = const VerificationMeta('ironMg');
  @override
  late final GeneratedColumn<double> ironMg = GeneratedColumn<double>(
    'iron_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<double> potassiumMg = GeneratedColumn<double>(
    'potassium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB12McgMeta = const VerificationMeta(
    'vitaminB12Mcg',
  );
  @override
  late final GeneratedColumn<double> vitaminB12Mcg = GeneratedColumn<double>(
    'vitamin_b12_mcg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _magnesiumMgMeta = const VerificationMeta(
    'magnesiumMg',
  );
  @override
  late final GeneratedColumn<double> magnesiumMg = GeneratedColumn<double>(
    'magnesium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zincMgMeta = const VerificationMeta('zincMg');
  @override
  late final GeneratedColumn<double> zincMg = GeneratedColumn<double>(
    'zinc_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _omega3GramsMeta = const VerificationMeta(
    'omega3Grams',
  );
  @override
  late final GeneratedColumn<double> omega3Grams = GeneratedColumn<double>(
    'omega3_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawToCookedRatioMeta = const VerificationMeta(
    'rawToCookedRatio',
  );
  @override
  late final GeneratedColumn<double> rawToCookedRatio = GeneratedColumn<double>(
    'raw_to_cooked_ratio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(1.0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameEn,
    nameEs,
    brand,
    category,
    barcode,
    caloriesPer100g,
    proteinPer100g,
    carbsPer100g,
    fatsPer100g,
    fiberPer100g,
    sodiumMgPer100g,
    sugarPer100g,
    saturatedFatPer100g,
    transFatGrams,
    cholesterolMg,
    addedSugarGrams,
    vitaminDMcg,
    calciumMg,
    ironMg,
    potassiumMg,
    vitaminB12Mcg,
    magnesiumMg,
    zincMg,
    omega3Grams,
    rawToCookedRatio,
    source,
    isCustom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<Food> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_es')) {
      context.handle(
        _nameEsMeta,
        nameEs.isAcceptableOrUnknown(data['name_es']!, _nameEsMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEsMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('calories_per100g')) {
      context.handle(
        _caloriesPer100gMeta,
        caloriesPer100g.isAcceptableOrUnknown(
          data['calories_per100g']!,
          _caloriesPer100gMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_caloriesPer100gMeta);
    }
    if (data.containsKey('protein_per100g')) {
      context.handle(
        _proteinPer100gMeta,
        proteinPer100g.isAcceptableOrUnknown(
          data['protein_per100g']!,
          _proteinPer100gMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_proteinPer100gMeta);
    }
    if (data.containsKey('carbs_per100g')) {
      context.handle(
        _carbsPer100gMeta,
        carbsPer100g.isAcceptableOrUnknown(
          data['carbs_per100g']!,
          _carbsPer100gMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_carbsPer100gMeta);
    }
    if (data.containsKey('fats_per100g')) {
      context.handle(
        _fatsPer100gMeta,
        fatsPer100g.isAcceptableOrUnknown(
          data['fats_per100g']!,
          _fatsPer100gMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fatsPer100gMeta);
    }
    if (data.containsKey('fiber_per100g')) {
      context.handle(
        _fiberPer100gMeta,
        fiberPer100g.isAcceptableOrUnknown(
          data['fiber_per100g']!,
          _fiberPer100gMeta,
        ),
      );
    }
    if (data.containsKey('sodium_mg_per100g')) {
      context.handle(
        _sodiumMgPer100gMeta,
        sodiumMgPer100g.isAcceptableOrUnknown(
          data['sodium_mg_per100g']!,
          _sodiumMgPer100gMeta,
        ),
      );
    }
    if (data.containsKey('sugar_per100g')) {
      context.handle(
        _sugarPer100gMeta,
        sugarPer100g.isAcceptableOrUnknown(
          data['sugar_per100g']!,
          _sugarPer100gMeta,
        ),
      );
    }
    if (data.containsKey('saturated_fat_per100g')) {
      context.handle(
        _saturatedFatPer100gMeta,
        saturatedFatPer100g.isAcceptableOrUnknown(
          data['saturated_fat_per100g']!,
          _saturatedFatPer100gMeta,
        ),
      );
    }
    if (data.containsKey('trans_fat_grams')) {
      context.handle(
        _transFatGramsMeta,
        transFatGrams.isAcceptableOrUnknown(
          data['trans_fat_grams']!,
          _transFatGramsMeta,
        ),
      );
    }
    if (data.containsKey('cholesterol_mg')) {
      context.handle(
        _cholesterolMgMeta,
        cholesterolMg.isAcceptableOrUnknown(
          data['cholesterol_mg']!,
          _cholesterolMgMeta,
        ),
      );
    }
    if (data.containsKey('added_sugar_grams')) {
      context.handle(
        _addedSugarGramsMeta,
        addedSugarGrams.isAcceptableOrUnknown(
          data['added_sugar_grams']!,
          _addedSugarGramsMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_d_mcg')) {
      context.handle(
        _vitaminDMcgMeta,
        vitaminDMcg.isAcceptableOrUnknown(
          data['vitamin_d_mcg']!,
          _vitaminDMcgMeta,
        ),
      );
    }
    if (data.containsKey('calcium_mg')) {
      context.handle(
        _calciumMgMeta,
        calciumMg.isAcceptableOrUnknown(data['calcium_mg']!, _calciumMgMeta),
      );
    }
    if (data.containsKey('iron_mg')) {
      context.handle(
        _ironMgMeta,
        ironMg.isAcceptableOrUnknown(data['iron_mg']!, _ironMgMeta),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b12_mcg')) {
      context.handle(
        _vitaminB12McgMeta,
        vitaminB12Mcg.isAcceptableOrUnknown(
          data['vitamin_b12_mcg']!,
          _vitaminB12McgMeta,
        ),
      );
    }
    if (data.containsKey('magnesium_mg')) {
      context.handle(
        _magnesiumMgMeta,
        magnesiumMg.isAcceptableOrUnknown(
          data['magnesium_mg']!,
          _magnesiumMgMeta,
        ),
      );
    }
    if (data.containsKey('zinc_mg')) {
      context.handle(
        _zincMgMeta,
        zincMg.isAcceptableOrUnknown(data['zinc_mg']!, _zincMgMeta),
      );
    }
    if (data.containsKey('omega3_grams')) {
      context.handle(
        _omega3GramsMeta,
        omega3Grams.isAcceptableOrUnknown(
          data['omega3_grams']!,
          _omega3GramsMeta,
        ),
      );
    }
    if (data.containsKey('raw_to_cooked_ratio')) {
      context.handle(
        _rawToCookedRatioMeta,
        rawToCookedRatio.isAcceptableOrUnknown(
          data['raw_to_cooked_ratio']!,
          _rawToCookedRatioMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Food map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Food(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_es'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      caloriesPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_per100g'],
      )!,
      proteinPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_per100g'],
      )!,
      carbsPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_per100g'],
      )!,
      fatsPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fats_per100g'],
      )!,
      fiberPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_per100g'],
      ),
      sodiumMgPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg_per100g'],
      ),
      sugarPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar_per100g'],
      ),
      saturatedFatPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saturated_fat_per100g'],
      ),
      transFatGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}trans_fat_grams'],
      ),
      cholesterolMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol_mg'],
      ),
      addedSugarGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}added_sugar_grams'],
      ),
      vitaminDMcg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_d_mcg'],
      ),
      calciumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calcium_mg'],
      ),
      ironMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iron_mg'],
      ),
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potassium_mg'],
      ),
      vitaminB12Mcg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b12_mcg'],
      ),
      magnesiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}magnesium_mg'],
      ),
      zincMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}zinc_mg'],
      ),
      omega3Grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}omega3_grams'],
      ),
      rawToCookedRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}raw_to_cooked_ratio'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
    );
  }

  @override
  $FoodsTable createAlias(String alias) {
    return $FoodsTable(attachedDatabase, alias);
  }
}

class Food extends DataClass implements Insertable<Food> {
  final int id;
  final String nameEn;
  final String nameEs;
  final String? brand;
  final String category;

  /// Optional EAN/UPC barcode indexed for instant offline lookups.
  final String? barcode;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;

  /// Optional / partial nutrients per 100g. Stored as nullable `REAL` (schema v13)
  /// so unknown/missing values from official tables (e.g. ICBF TCAC) remain
  /// `null` instead of being misreported as `0.0`.
  final double? fiberPer100g;
  final double? sodiumMgPer100g;
  final double? sugarPer100g;
  final double? saturatedFatPer100g;
  final double? transFatGrams;
  final double? cholesterolMg;
  final double? addedSugarGrams;
  final double? vitaminDMcg;
  final double? calciumMg;
  final double? ironMg;
  final double? potassiumMg;

  /// Optional advanced micronutrients per 100g (nullable for full backwards
  /// compatibility with existing rows and JSON imports).
  final double? vitaminB12Mcg;
  final double? magnesiumMg;
  final double? zincMg;
  final double? omega3Grams;

  /// Yield ratio `cookedWeight / rawWeight` (e.g., `2.5` for rice, `2.2` for
  /// pasta, `0.75` for chicken breast, `2.4` for lentils; `1.0` when unchanged).
  final double rawToCookedRatio;

  /// Optional provenance tag for the nutritional values (e.g. `'official'`,
  /// `'usda'`, `'open_food_facts'`, `'user'`, `'ai_estimate'`, `'cheflab'`).
  /// Nullable for seamless migration of legacy rows.
  final String? source;
  final bool isCustom;
  const Food({
    required this.id,
    required this.nameEn,
    required this.nameEs,
    this.brand,
    required this.category,
    this.barcode,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    this.fiberPer100g,
    this.sodiumMgPer100g,
    this.sugarPer100g,
    this.saturatedFatPer100g,
    this.transFatGrams,
    this.cholesterolMg,
    this.addedSugarGrams,
    this.vitaminDMcg,
    this.calciumMg,
    this.ironMg,
    this.potassiumMg,
    this.vitaminB12Mcg,
    this.magnesiumMg,
    this.zincMg,
    this.omega3Grams,
    required this.rawToCookedRatio,
    this.source,
    required this.isCustom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_en'] = Variable<String>(nameEn);
    map['name_es'] = Variable<String>(nameEs);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['calories_per100g'] = Variable<double>(caloriesPer100g);
    map['protein_per100g'] = Variable<double>(proteinPer100g);
    map['carbs_per100g'] = Variable<double>(carbsPer100g);
    map['fats_per100g'] = Variable<double>(fatsPer100g);
    if (!nullToAbsent || fiberPer100g != null) {
      map['fiber_per100g'] = Variable<double>(fiberPer100g);
    }
    if (!nullToAbsent || sodiumMgPer100g != null) {
      map['sodium_mg_per100g'] = Variable<double>(sodiumMgPer100g);
    }
    if (!nullToAbsent || sugarPer100g != null) {
      map['sugar_per100g'] = Variable<double>(sugarPer100g);
    }
    if (!nullToAbsent || saturatedFatPer100g != null) {
      map['saturated_fat_per100g'] = Variable<double>(saturatedFatPer100g);
    }
    if (!nullToAbsent || transFatGrams != null) {
      map['trans_fat_grams'] = Variable<double>(transFatGrams);
    }
    if (!nullToAbsent || cholesterolMg != null) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg);
    }
    if (!nullToAbsent || addedSugarGrams != null) {
      map['added_sugar_grams'] = Variable<double>(addedSugarGrams);
    }
    if (!nullToAbsent || vitaminDMcg != null) {
      map['vitamin_d_mcg'] = Variable<double>(vitaminDMcg);
    }
    if (!nullToAbsent || calciumMg != null) {
      map['calcium_mg'] = Variable<double>(calciumMg);
    }
    if (!nullToAbsent || ironMg != null) {
      map['iron_mg'] = Variable<double>(ironMg);
    }
    if (!nullToAbsent || potassiumMg != null) {
      map['potassium_mg'] = Variable<double>(potassiumMg);
    }
    if (!nullToAbsent || vitaminB12Mcg != null) {
      map['vitamin_b12_mcg'] = Variable<double>(vitaminB12Mcg);
    }
    if (!nullToAbsent || magnesiumMg != null) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg);
    }
    if (!nullToAbsent || zincMg != null) {
      map['zinc_mg'] = Variable<double>(zincMg);
    }
    if (!nullToAbsent || omega3Grams != null) {
      map['omega3_grams'] = Variable<double>(omega3Grams);
    }
    map['raw_to_cooked_ratio'] = Variable<double>(rawToCookedRatio);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    map['is_custom'] = Variable<bool>(isCustom);
    return map;
  }

  FoodsCompanion toCompanion(bool nullToAbsent) {
    return FoodsCompanion(
      id: Value(id),
      nameEn: Value(nameEn),
      nameEs: Value(nameEs),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      category: Value(category),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      caloriesPer100g: Value(caloriesPer100g),
      proteinPer100g: Value(proteinPer100g),
      carbsPer100g: Value(carbsPer100g),
      fatsPer100g: Value(fatsPer100g),
      fiberPer100g: fiberPer100g == null && nullToAbsent
          ? const Value.absent()
          : Value(fiberPer100g),
      sodiumMgPer100g: sodiumMgPer100g == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMgPer100g),
      sugarPer100g: sugarPer100g == null && nullToAbsent
          ? const Value.absent()
          : Value(sugarPer100g),
      saturatedFatPer100g: saturatedFatPer100g == null && nullToAbsent
          ? const Value.absent()
          : Value(saturatedFatPer100g),
      transFatGrams: transFatGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(transFatGrams),
      cholesterolMg: cholesterolMg == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterolMg),
      addedSugarGrams: addedSugarGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(addedSugarGrams),
      vitaminDMcg: vitaminDMcg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminDMcg),
      calciumMg: calciumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(calciumMg),
      ironMg: ironMg == null && nullToAbsent
          ? const Value.absent()
          : Value(ironMg),
      potassiumMg: potassiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(potassiumMg),
      vitaminB12Mcg: vitaminB12Mcg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB12Mcg),
      magnesiumMg: magnesiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(magnesiumMg),
      zincMg: zincMg == null && nullToAbsent
          ? const Value.absent()
          : Value(zincMg),
      omega3Grams: omega3Grams == null && nullToAbsent
          ? const Value.absent()
          : Value(omega3Grams),
      rawToCookedRatio: Value(rawToCookedRatio),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      isCustom: Value(isCustom),
    );
  }

  factory Food.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Food(
      id: serializer.fromJson<int>(json['id']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameEs: serializer.fromJson<String>(json['nameEs']),
      brand: serializer.fromJson<String?>(json['brand']),
      category: serializer.fromJson<String>(json['category']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      caloriesPer100g: serializer.fromJson<double>(json['caloriesPer100g']),
      proteinPer100g: serializer.fromJson<double>(json['proteinPer100g']),
      carbsPer100g: serializer.fromJson<double>(json['carbsPer100g']),
      fatsPer100g: serializer.fromJson<double>(json['fatsPer100g']),
      fiberPer100g: serializer.fromJson<double?>(json['fiberPer100g']),
      sodiumMgPer100g: serializer.fromJson<double?>(json['sodiumMgPer100g']),
      sugarPer100g: serializer.fromJson<double?>(json['sugarPer100g']),
      saturatedFatPer100g: serializer.fromJson<double?>(
        json['saturatedFatPer100g'],
      ),
      transFatGrams: serializer.fromJson<double?>(json['transFatGrams']),
      cholesterolMg: serializer.fromJson<double?>(json['cholesterolMg']),
      addedSugarGrams: serializer.fromJson<double?>(json['addedSugarGrams']),
      vitaminDMcg: serializer.fromJson<double?>(json['vitaminDMcg']),
      calciumMg: serializer.fromJson<double?>(json['calciumMg']),
      ironMg: serializer.fromJson<double?>(json['ironMg']),
      potassiumMg: serializer.fromJson<double?>(json['potassiumMg']),
      vitaminB12Mcg: serializer.fromJson<double?>(json['vitaminB12Mcg']),
      magnesiumMg: serializer.fromJson<double?>(json['magnesiumMg']),
      zincMg: serializer.fromJson<double?>(json['zincMg']),
      omega3Grams: serializer.fromJson<double?>(json['omega3Grams']),
      rawToCookedRatio: serializer.fromJson<double>(json['rawToCookedRatio']),
      source: serializer.fromJson<String?>(json['source']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameEs': serializer.toJson<String>(nameEs),
      'brand': serializer.toJson<String?>(brand),
      'category': serializer.toJson<String>(category),
      'barcode': serializer.toJson<String?>(barcode),
      'caloriesPer100g': serializer.toJson<double>(caloriesPer100g),
      'proteinPer100g': serializer.toJson<double>(proteinPer100g),
      'carbsPer100g': serializer.toJson<double>(carbsPer100g),
      'fatsPer100g': serializer.toJson<double>(fatsPer100g),
      'fiberPer100g': serializer.toJson<double?>(fiberPer100g),
      'sodiumMgPer100g': serializer.toJson<double?>(sodiumMgPer100g),
      'sugarPer100g': serializer.toJson<double?>(sugarPer100g),
      'saturatedFatPer100g': serializer.toJson<double?>(saturatedFatPer100g),
      'transFatGrams': serializer.toJson<double?>(transFatGrams),
      'cholesterolMg': serializer.toJson<double?>(cholesterolMg),
      'addedSugarGrams': serializer.toJson<double?>(addedSugarGrams),
      'vitaminDMcg': serializer.toJson<double?>(vitaminDMcg),
      'calciumMg': serializer.toJson<double?>(calciumMg),
      'ironMg': serializer.toJson<double?>(ironMg),
      'potassiumMg': serializer.toJson<double?>(potassiumMg),
      'vitaminB12Mcg': serializer.toJson<double?>(vitaminB12Mcg),
      'magnesiumMg': serializer.toJson<double?>(magnesiumMg),
      'zincMg': serializer.toJson<double?>(zincMg),
      'omega3Grams': serializer.toJson<double?>(omega3Grams),
      'rawToCookedRatio': serializer.toJson<double>(rawToCookedRatio),
      'source': serializer.toJson<String?>(source),
      'isCustom': serializer.toJson<bool>(isCustom),
    };
  }

  Food copyWith({
    int? id,
    String? nameEn,
    String? nameEs,
    Value<String?> brand = const Value.absent(),
    String? category,
    Value<String?> barcode = const Value.absent(),
    double? caloriesPer100g,
    double? proteinPer100g,
    double? carbsPer100g,
    double? fatsPer100g,
    Value<double?> fiberPer100g = const Value.absent(),
    Value<double?> sodiumMgPer100g = const Value.absent(),
    Value<double?> sugarPer100g = const Value.absent(),
    Value<double?> saturatedFatPer100g = const Value.absent(),
    Value<double?> transFatGrams = const Value.absent(),
    Value<double?> cholesterolMg = const Value.absent(),
    Value<double?> addedSugarGrams = const Value.absent(),
    Value<double?> vitaminDMcg = const Value.absent(),
    Value<double?> calciumMg = const Value.absent(),
    Value<double?> ironMg = const Value.absent(),
    Value<double?> potassiumMg = const Value.absent(),
    Value<double?> vitaminB12Mcg = const Value.absent(),
    Value<double?> magnesiumMg = const Value.absent(),
    Value<double?> zincMg = const Value.absent(),
    Value<double?> omega3Grams = const Value.absent(),
    double? rawToCookedRatio,
    Value<String?> source = const Value.absent(),
    bool? isCustom,
  }) => Food(
    id: id ?? this.id,
    nameEn: nameEn ?? this.nameEn,
    nameEs: nameEs ?? this.nameEs,
    brand: brand.present ? brand.value : this.brand,
    category: category ?? this.category,
    barcode: barcode.present ? barcode.value : this.barcode,
    caloriesPer100g: caloriesPer100g ?? this.caloriesPer100g,
    proteinPer100g: proteinPer100g ?? this.proteinPer100g,
    carbsPer100g: carbsPer100g ?? this.carbsPer100g,
    fatsPer100g: fatsPer100g ?? this.fatsPer100g,
    fiberPer100g: fiberPer100g.present ? fiberPer100g.value : this.fiberPer100g,
    sodiumMgPer100g: sodiumMgPer100g.present
        ? sodiumMgPer100g.value
        : this.sodiumMgPer100g,
    sugarPer100g: sugarPer100g.present ? sugarPer100g.value : this.sugarPer100g,
    saturatedFatPer100g: saturatedFatPer100g.present
        ? saturatedFatPer100g.value
        : this.saturatedFatPer100g,
    transFatGrams: transFatGrams.present
        ? transFatGrams.value
        : this.transFatGrams,
    cholesterolMg: cholesterolMg.present
        ? cholesterolMg.value
        : this.cholesterolMg,
    addedSugarGrams: addedSugarGrams.present
        ? addedSugarGrams.value
        : this.addedSugarGrams,
    vitaminDMcg: vitaminDMcg.present ? vitaminDMcg.value : this.vitaminDMcg,
    calciumMg: calciumMg.present ? calciumMg.value : this.calciumMg,
    ironMg: ironMg.present ? ironMg.value : this.ironMg,
    potassiumMg: potassiumMg.present ? potassiumMg.value : this.potassiumMg,
    vitaminB12Mcg: vitaminB12Mcg.present
        ? vitaminB12Mcg.value
        : this.vitaminB12Mcg,
    magnesiumMg: magnesiumMg.present ? magnesiumMg.value : this.magnesiumMg,
    zincMg: zincMg.present ? zincMg.value : this.zincMg,
    omega3Grams: omega3Grams.present ? omega3Grams.value : this.omega3Grams,
    rawToCookedRatio: rawToCookedRatio ?? this.rawToCookedRatio,
    source: source.present ? source.value : this.source,
    isCustom: isCustom ?? this.isCustom,
  );
  Food copyWithCompanion(FoodsCompanion data) {
    return Food(
      id: data.id.present ? data.id.value : this.id,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameEs: data.nameEs.present ? data.nameEs.value : this.nameEs,
      brand: data.brand.present ? data.brand.value : this.brand,
      category: data.category.present ? data.category.value : this.category,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      caloriesPer100g: data.caloriesPer100g.present
          ? data.caloriesPer100g.value
          : this.caloriesPer100g,
      proteinPer100g: data.proteinPer100g.present
          ? data.proteinPer100g.value
          : this.proteinPer100g,
      carbsPer100g: data.carbsPer100g.present
          ? data.carbsPer100g.value
          : this.carbsPer100g,
      fatsPer100g: data.fatsPer100g.present
          ? data.fatsPer100g.value
          : this.fatsPer100g,
      fiberPer100g: data.fiberPer100g.present
          ? data.fiberPer100g.value
          : this.fiberPer100g,
      sodiumMgPer100g: data.sodiumMgPer100g.present
          ? data.sodiumMgPer100g.value
          : this.sodiumMgPer100g,
      sugarPer100g: data.sugarPer100g.present
          ? data.sugarPer100g.value
          : this.sugarPer100g,
      saturatedFatPer100g: data.saturatedFatPer100g.present
          ? data.saturatedFatPer100g.value
          : this.saturatedFatPer100g,
      transFatGrams: data.transFatGrams.present
          ? data.transFatGrams.value
          : this.transFatGrams,
      cholesterolMg: data.cholesterolMg.present
          ? data.cholesterolMg.value
          : this.cholesterolMg,
      addedSugarGrams: data.addedSugarGrams.present
          ? data.addedSugarGrams.value
          : this.addedSugarGrams,
      vitaminDMcg: data.vitaminDMcg.present
          ? data.vitaminDMcg.value
          : this.vitaminDMcg,
      calciumMg: data.calciumMg.present ? data.calciumMg.value : this.calciumMg,
      ironMg: data.ironMg.present ? data.ironMg.value : this.ironMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      vitaminB12Mcg: data.vitaminB12Mcg.present
          ? data.vitaminB12Mcg.value
          : this.vitaminB12Mcg,
      magnesiumMg: data.magnesiumMg.present
          ? data.magnesiumMg.value
          : this.magnesiumMg,
      zincMg: data.zincMg.present ? data.zincMg.value : this.zincMg,
      omega3Grams: data.omega3Grams.present
          ? data.omega3Grams.value
          : this.omega3Grams,
      rawToCookedRatio: data.rawToCookedRatio.present
          ? data.rawToCookedRatio.value
          : this.rawToCookedRatio,
      source: data.source.present ? data.source.value : this.source,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Food(')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameEs: $nameEs, ')
          ..write('brand: $brand, ')
          ..write('category: $category, ')
          ..write('barcode: $barcode, ')
          ..write('caloriesPer100g: $caloriesPer100g, ')
          ..write('proteinPer100g: $proteinPer100g, ')
          ..write('carbsPer100g: $carbsPer100g, ')
          ..write('fatsPer100g: $fatsPer100g, ')
          ..write('fiberPer100g: $fiberPer100g, ')
          ..write('sodiumMgPer100g: $sodiumMgPer100g, ')
          ..write('sugarPer100g: $sugarPer100g, ')
          ..write('saturatedFatPer100g: $saturatedFatPer100g, ')
          ..write('transFatGrams: $transFatGrams, ')
          ..write('cholesterolMg: $cholesterolMg, ')
          ..write('addedSugarGrams: $addedSugarGrams, ')
          ..write('vitaminDMcg: $vitaminDMcg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('vitaminB12Mcg: $vitaminB12Mcg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('zincMg: $zincMg, ')
          ..write('omega3Grams: $omega3Grams, ')
          ..write('rawToCookedRatio: $rawToCookedRatio, ')
          ..write('source: $source, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    nameEn,
    nameEs,
    brand,
    category,
    barcode,
    caloriesPer100g,
    proteinPer100g,
    carbsPer100g,
    fatsPer100g,
    fiberPer100g,
    sodiumMgPer100g,
    sugarPer100g,
    saturatedFatPer100g,
    transFatGrams,
    cholesterolMg,
    addedSugarGrams,
    vitaminDMcg,
    calciumMg,
    ironMg,
    potassiumMg,
    vitaminB12Mcg,
    magnesiumMg,
    zincMg,
    omega3Grams,
    rawToCookedRatio,
    source,
    isCustom,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Food &&
          other.id == this.id &&
          other.nameEn == this.nameEn &&
          other.nameEs == this.nameEs &&
          other.brand == this.brand &&
          other.category == this.category &&
          other.barcode == this.barcode &&
          other.caloriesPer100g == this.caloriesPer100g &&
          other.proteinPer100g == this.proteinPer100g &&
          other.carbsPer100g == this.carbsPer100g &&
          other.fatsPer100g == this.fatsPer100g &&
          other.fiberPer100g == this.fiberPer100g &&
          other.sodiumMgPer100g == this.sodiumMgPer100g &&
          other.sugarPer100g == this.sugarPer100g &&
          other.saturatedFatPer100g == this.saturatedFatPer100g &&
          other.transFatGrams == this.transFatGrams &&
          other.cholesterolMg == this.cholesterolMg &&
          other.addedSugarGrams == this.addedSugarGrams &&
          other.vitaminDMcg == this.vitaminDMcg &&
          other.calciumMg == this.calciumMg &&
          other.ironMg == this.ironMg &&
          other.potassiumMg == this.potassiumMg &&
          other.vitaminB12Mcg == this.vitaminB12Mcg &&
          other.magnesiumMg == this.magnesiumMg &&
          other.zincMg == this.zincMg &&
          other.omega3Grams == this.omega3Grams &&
          other.rawToCookedRatio == this.rawToCookedRatio &&
          other.source == this.source &&
          other.isCustom == this.isCustom);
}

class FoodsCompanion extends UpdateCompanion<Food> {
  final Value<int> id;
  final Value<String> nameEn;
  final Value<String> nameEs;
  final Value<String?> brand;
  final Value<String> category;
  final Value<String?> barcode;
  final Value<double> caloriesPer100g;
  final Value<double> proteinPer100g;
  final Value<double> carbsPer100g;
  final Value<double> fatsPer100g;
  final Value<double?> fiberPer100g;
  final Value<double?> sodiumMgPer100g;
  final Value<double?> sugarPer100g;
  final Value<double?> saturatedFatPer100g;
  final Value<double?> transFatGrams;
  final Value<double?> cholesterolMg;
  final Value<double?> addedSugarGrams;
  final Value<double?> vitaminDMcg;
  final Value<double?> calciumMg;
  final Value<double?> ironMg;
  final Value<double?> potassiumMg;
  final Value<double?> vitaminB12Mcg;
  final Value<double?> magnesiumMg;
  final Value<double?> zincMg;
  final Value<double?> omega3Grams;
  final Value<double> rawToCookedRatio;
  final Value<String?> source;
  final Value<bool> isCustom;
  const FoodsCompanion({
    this.id = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameEs = const Value.absent(),
    this.brand = const Value.absent(),
    this.category = const Value.absent(),
    this.barcode = const Value.absent(),
    this.caloriesPer100g = const Value.absent(),
    this.proteinPer100g = const Value.absent(),
    this.carbsPer100g = const Value.absent(),
    this.fatsPer100g = const Value.absent(),
    this.fiberPer100g = const Value.absent(),
    this.sodiumMgPer100g = const Value.absent(),
    this.sugarPer100g = const Value.absent(),
    this.saturatedFatPer100g = const Value.absent(),
    this.transFatGrams = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.addedSugarGrams = const Value.absent(),
    this.vitaminDMcg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.vitaminB12Mcg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.zincMg = const Value.absent(),
    this.omega3Grams = const Value.absent(),
    this.rawToCookedRatio = const Value.absent(),
    this.source = const Value.absent(),
    this.isCustom = const Value.absent(),
  });
  FoodsCompanion.insert({
    this.id = const Value.absent(),
    required String nameEn,
    required String nameEs,
    this.brand = const Value.absent(),
    required String category,
    this.barcode = const Value.absent(),
    required double caloriesPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatsPer100g,
    this.fiberPer100g = const Value.absent(),
    this.sodiumMgPer100g = const Value.absent(),
    this.sugarPer100g = const Value.absent(),
    this.saturatedFatPer100g = const Value.absent(),
    this.transFatGrams = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.addedSugarGrams = const Value.absent(),
    this.vitaminDMcg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.vitaminB12Mcg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.zincMg = const Value.absent(),
    this.omega3Grams = const Value.absent(),
    this.rawToCookedRatio = const Value.absent(),
    this.source = const Value.absent(),
    this.isCustom = const Value.absent(),
  }) : nameEn = Value(nameEn),
       nameEs = Value(nameEs),
       category = Value(category),
       caloriesPer100g = Value(caloriesPer100g),
       proteinPer100g = Value(proteinPer100g),
       carbsPer100g = Value(carbsPer100g),
       fatsPer100g = Value(fatsPer100g);
  static Insertable<Food> custom({
    Expression<int>? id,
    Expression<String>? nameEn,
    Expression<String>? nameEs,
    Expression<String>? brand,
    Expression<String>? category,
    Expression<String>? barcode,
    Expression<double>? caloriesPer100g,
    Expression<double>? proteinPer100g,
    Expression<double>? carbsPer100g,
    Expression<double>? fatsPer100g,
    Expression<double>? fiberPer100g,
    Expression<double>? sodiumMgPer100g,
    Expression<double>? sugarPer100g,
    Expression<double>? saturatedFatPer100g,
    Expression<double>? transFatGrams,
    Expression<double>? cholesterolMg,
    Expression<double>? addedSugarGrams,
    Expression<double>? vitaminDMcg,
    Expression<double>? calciumMg,
    Expression<double>? ironMg,
    Expression<double>? potassiumMg,
    Expression<double>? vitaminB12Mcg,
    Expression<double>? magnesiumMg,
    Expression<double>? zincMg,
    Expression<double>? omega3Grams,
    Expression<double>? rawToCookedRatio,
    Expression<String>? source,
    Expression<bool>? isCustom,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameEn != null) 'name_en': nameEn,
      if (nameEs != null) 'name_es': nameEs,
      if (brand != null) 'brand': brand,
      if (category != null) 'category': category,
      if (barcode != null) 'barcode': barcode,
      if (caloriesPer100g != null) 'calories_per100g': caloriesPer100g,
      if (proteinPer100g != null) 'protein_per100g': proteinPer100g,
      if (carbsPer100g != null) 'carbs_per100g': carbsPer100g,
      if (fatsPer100g != null) 'fats_per100g': fatsPer100g,
      if (fiberPer100g != null) 'fiber_per100g': fiberPer100g,
      if (sodiumMgPer100g != null) 'sodium_mg_per100g': sodiumMgPer100g,
      if (sugarPer100g != null) 'sugar_per100g': sugarPer100g,
      if (saturatedFatPer100g != null)
        'saturated_fat_per100g': saturatedFatPer100g,
      if (transFatGrams != null) 'trans_fat_grams': transFatGrams,
      if (cholesterolMg != null) 'cholesterol_mg': cholesterolMg,
      if (addedSugarGrams != null) 'added_sugar_grams': addedSugarGrams,
      if (vitaminDMcg != null) 'vitamin_d_mcg': vitaminDMcg,
      if (calciumMg != null) 'calcium_mg': calciumMg,
      if (ironMg != null) 'iron_mg': ironMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (vitaminB12Mcg != null) 'vitamin_b12_mcg': vitaminB12Mcg,
      if (magnesiumMg != null) 'magnesium_mg': magnesiumMg,
      if (zincMg != null) 'zinc_mg': zincMg,
      if (omega3Grams != null) 'omega3_grams': omega3Grams,
      if (rawToCookedRatio != null) 'raw_to_cooked_ratio': rawToCookedRatio,
      if (source != null) 'source': source,
      if (isCustom != null) 'is_custom': isCustom,
    });
  }

  FoodsCompanion copyWith({
    Value<int>? id,
    Value<String>? nameEn,
    Value<String>? nameEs,
    Value<String?>? brand,
    Value<String>? category,
    Value<String?>? barcode,
    Value<double>? caloriesPer100g,
    Value<double>? proteinPer100g,
    Value<double>? carbsPer100g,
    Value<double>? fatsPer100g,
    Value<double?>? fiberPer100g,
    Value<double?>? sodiumMgPer100g,
    Value<double?>? sugarPer100g,
    Value<double?>? saturatedFatPer100g,
    Value<double?>? transFatGrams,
    Value<double?>? cholesterolMg,
    Value<double?>? addedSugarGrams,
    Value<double?>? vitaminDMcg,
    Value<double?>? calciumMg,
    Value<double?>? ironMg,
    Value<double?>? potassiumMg,
    Value<double?>? vitaminB12Mcg,
    Value<double?>? magnesiumMg,
    Value<double?>? zincMg,
    Value<double?>? omega3Grams,
    Value<double>? rawToCookedRatio,
    Value<String?>? source,
    Value<bool>? isCustom,
  }) {
    return FoodsCompanion(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameEs: nameEs ?? this.nameEs,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      barcode: barcode ?? this.barcode,
      caloriesPer100g: caloriesPer100g ?? this.caloriesPer100g,
      proteinPer100g: proteinPer100g ?? this.proteinPer100g,
      carbsPer100g: carbsPer100g ?? this.carbsPer100g,
      fatsPer100g: fatsPer100g ?? this.fatsPer100g,
      fiberPer100g: fiberPer100g ?? this.fiberPer100g,
      sodiumMgPer100g: sodiumMgPer100g ?? this.sodiumMgPer100g,
      sugarPer100g: sugarPer100g ?? this.sugarPer100g,
      saturatedFatPer100g: saturatedFatPer100g ?? this.saturatedFatPer100g,
      transFatGrams: transFatGrams ?? this.transFatGrams,
      cholesterolMg: cholesterolMg ?? this.cholesterolMg,
      addedSugarGrams: addedSugarGrams ?? this.addedSugarGrams,
      vitaminDMcg: vitaminDMcg ?? this.vitaminDMcg,
      calciumMg: calciumMg ?? this.calciumMg,
      ironMg: ironMg ?? this.ironMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      vitaminB12Mcg: vitaminB12Mcg ?? this.vitaminB12Mcg,
      magnesiumMg: magnesiumMg ?? this.magnesiumMg,
      zincMg: zincMg ?? this.zincMg,
      omega3Grams: omega3Grams ?? this.omega3Grams,
      rawToCookedRatio: rawToCookedRatio ?? this.rawToCookedRatio,
      source: source ?? this.source,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameEs.present) {
      map['name_es'] = Variable<String>(nameEs.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (caloriesPer100g.present) {
      map['calories_per100g'] = Variable<double>(caloriesPer100g.value);
    }
    if (proteinPer100g.present) {
      map['protein_per100g'] = Variable<double>(proteinPer100g.value);
    }
    if (carbsPer100g.present) {
      map['carbs_per100g'] = Variable<double>(carbsPer100g.value);
    }
    if (fatsPer100g.present) {
      map['fats_per100g'] = Variable<double>(fatsPer100g.value);
    }
    if (fiberPer100g.present) {
      map['fiber_per100g'] = Variable<double>(fiberPer100g.value);
    }
    if (sodiumMgPer100g.present) {
      map['sodium_mg_per100g'] = Variable<double>(sodiumMgPer100g.value);
    }
    if (sugarPer100g.present) {
      map['sugar_per100g'] = Variable<double>(sugarPer100g.value);
    }
    if (saturatedFatPer100g.present) {
      map['saturated_fat_per100g'] = Variable<double>(
        saturatedFatPer100g.value,
      );
    }
    if (transFatGrams.present) {
      map['trans_fat_grams'] = Variable<double>(transFatGrams.value);
    }
    if (cholesterolMg.present) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg.value);
    }
    if (addedSugarGrams.present) {
      map['added_sugar_grams'] = Variable<double>(addedSugarGrams.value);
    }
    if (vitaminDMcg.present) {
      map['vitamin_d_mcg'] = Variable<double>(vitaminDMcg.value);
    }
    if (calciumMg.present) {
      map['calcium_mg'] = Variable<double>(calciumMg.value);
    }
    if (ironMg.present) {
      map['iron_mg'] = Variable<double>(ironMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<double>(potassiumMg.value);
    }
    if (vitaminB12Mcg.present) {
      map['vitamin_b12_mcg'] = Variable<double>(vitaminB12Mcg.value);
    }
    if (magnesiumMg.present) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg.value);
    }
    if (zincMg.present) {
      map['zinc_mg'] = Variable<double>(zincMg.value);
    }
    if (omega3Grams.present) {
      map['omega3_grams'] = Variable<double>(omega3Grams.value);
    }
    if (rawToCookedRatio.present) {
      map['raw_to_cooked_ratio'] = Variable<double>(rawToCookedRatio.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodsCompanion(')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameEs: $nameEs, ')
          ..write('brand: $brand, ')
          ..write('category: $category, ')
          ..write('barcode: $barcode, ')
          ..write('caloriesPer100g: $caloriesPer100g, ')
          ..write('proteinPer100g: $proteinPer100g, ')
          ..write('carbsPer100g: $carbsPer100g, ')
          ..write('fatsPer100g: $fatsPer100g, ')
          ..write('fiberPer100g: $fiberPer100g, ')
          ..write('sodiumMgPer100g: $sodiumMgPer100g, ')
          ..write('sugarPer100g: $sugarPer100g, ')
          ..write('saturatedFatPer100g: $saturatedFatPer100g, ')
          ..write('transFatGrams: $transFatGrams, ')
          ..write('cholesterolMg: $cholesterolMg, ')
          ..write('addedSugarGrams: $addedSugarGrams, ')
          ..write('vitaminDMcg: $vitaminDMcg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('vitaminB12Mcg: $vitaminB12Mcg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('zincMg: $zincMg, ')
          ..write('omega3Grams: $omega3Grams, ')
          ..write('rawToCookedRatio: $rawToCookedRatio, ')
          ..write('source: $source, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }
}

class $FoodUnitsTable extends FoodUnits
    with TableInfo<$FoodUnitsTable, FoodUnit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodUnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitNameEnMeta = const VerificationMeta(
    'unitNameEn',
  );
  @override
  late final GeneratedColumn<String> unitNameEn = GeneratedColumn<String>(
    'unit_name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitNameEsMeta = const VerificationMeta(
    'unitNameEs',
  );
  @override
  late final GeneratedColumn<String> unitNameEs = GeneratedColumn<String>(
    'unit_name_es',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsEquivalentMeta = const VerificationMeta(
    'gramsEquivalent',
  );
  @override
  late final GeneratedColumn<double> gramsEquivalent = GeneratedColumn<double>(
    'grams_equivalent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    foodId,
    unitNameEn,
    unitNameEs,
    gramsEquivalent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_units';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodUnit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('unit_name_en')) {
      context.handle(
        _unitNameEnMeta,
        unitNameEn.isAcceptableOrUnknown(
          data['unit_name_en']!,
          _unitNameEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitNameEnMeta);
    }
    if (data.containsKey('unit_name_es')) {
      context.handle(
        _unitNameEsMeta,
        unitNameEs.isAcceptableOrUnknown(
          data['unit_name_es']!,
          _unitNameEsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitNameEsMeta);
    }
    if (data.containsKey('grams_equivalent')) {
      context.handle(
        _gramsEquivalentMeta,
        gramsEquivalent.isAcceptableOrUnknown(
          data['grams_equivalent']!,
          _gramsEquivalentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gramsEquivalentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodUnit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodUnit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      )!,
      unitNameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_name_en'],
      )!,
      unitNameEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_name_es'],
      )!,
      gramsEquivalent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams_equivalent'],
      )!,
    );
  }

  @override
  $FoodUnitsTable createAlias(String alias) {
    return $FoodUnitsTable(attachedDatabase, alias);
  }
}

class FoodUnit extends DataClass implements Insertable<FoodUnit> {
  final int id;

  /// References [Foods.id] with `ON DELETE CASCADE`.
  final int foodId;
  final String unitNameEn;
  final String unitNameEs;
  final double gramsEquivalent;
  const FoodUnit({
    required this.id,
    required this.foodId,
    required this.unitNameEn,
    required this.unitNameEs,
    required this.gramsEquivalent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['food_id'] = Variable<int>(foodId);
    map['unit_name_en'] = Variable<String>(unitNameEn);
    map['unit_name_es'] = Variable<String>(unitNameEs);
    map['grams_equivalent'] = Variable<double>(gramsEquivalent);
    return map;
  }

  FoodUnitsCompanion toCompanion(bool nullToAbsent) {
    return FoodUnitsCompanion(
      id: Value(id),
      foodId: Value(foodId),
      unitNameEn: Value(unitNameEn),
      unitNameEs: Value(unitNameEs),
      gramsEquivalent: Value(gramsEquivalent),
    );
  }

  factory FoodUnit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodUnit(
      id: serializer.fromJson<int>(json['id']),
      foodId: serializer.fromJson<int>(json['foodId']),
      unitNameEn: serializer.fromJson<String>(json['unitNameEn']),
      unitNameEs: serializer.fromJson<String>(json['unitNameEs']),
      gramsEquivalent: serializer.fromJson<double>(json['gramsEquivalent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'foodId': serializer.toJson<int>(foodId),
      'unitNameEn': serializer.toJson<String>(unitNameEn),
      'unitNameEs': serializer.toJson<String>(unitNameEs),
      'gramsEquivalent': serializer.toJson<double>(gramsEquivalent),
    };
  }

  FoodUnit copyWith({
    int? id,
    int? foodId,
    String? unitNameEn,
    String? unitNameEs,
    double? gramsEquivalent,
  }) => FoodUnit(
    id: id ?? this.id,
    foodId: foodId ?? this.foodId,
    unitNameEn: unitNameEn ?? this.unitNameEn,
    unitNameEs: unitNameEs ?? this.unitNameEs,
    gramsEquivalent: gramsEquivalent ?? this.gramsEquivalent,
  );
  FoodUnit copyWithCompanion(FoodUnitsCompanion data) {
    return FoodUnit(
      id: data.id.present ? data.id.value : this.id,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      unitNameEn: data.unitNameEn.present
          ? data.unitNameEn.value
          : this.unitNameEn,
      unitNameEs: data.unitNameEs.present
          ? data.unitNameEs.value
          : this.unitNameEs,
      gramsEquivalent: data.gramsEquivalent.present
          ? data.gramsEquivalent.value
          : this.gramsEquivalent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodUnit(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('unitNameEn: $unitNameEn, ')
          ..write('unitNameEs: $unitNameEs, ')
          ..write('gramsEquivalent: $gramsEquivalent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, foodId, unitNameEn, unitNameEs, gramsEquivalent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodUnit &&
          other.id == this.id &&
          other.foodId == this.foodId &&
          other.unitNameEn == this.unitNameEn &&
          other.unitNameEs == this.unitNameEs &&
          other.gramsEquivalent == this.gramsEquivalent);
}

class FoodUnitsCompanion extends UpdateCompanion<FoodUnit> {
  final Value<int> id;
  final Value<int> foodId;
  final Value<String> unitNameEn;
  final Value<String> unitNameEs;
  final Value<double> gramsEquivalent;
  const FoodUnitsCompanion({
    this.id = const Value.absent(),
    this.foodId = const Value.absent(),
    this.unitNameEn = const Value.absent(),
    this.unitNameEs = const Value.absent(),
    this.gramsEquivalent = const Value.absent(),
  });
  FoodUnitsCompanion.insert({
    this.id = const Value.absent(),
    required int foodId,
    required String unitNameEn,
    required String unitNameEs,
    required double gramsEquivalent,
  }) : foodId = Value(foodId),
       unitNameEn = Value(unitNameEn),
       unitNameEs = Value(unitNameEs),
       gramsEquivalent = Value(gramsEquivalent);
  static Insertable<FoodUnit> custom({
    Expression<int>? id,
    Expression<int>? foodId,
    Expression<String>? unitNameEn,
    Expression<String>? unitNameEs,
    Expression<double>? gramsEquivalent,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (foodId != null) 'food_id': foodId,
      if (unitNameEn != null) 'unit_name_en': unitNameEn,
      if (unitNameEs != null) 'unit_name_es': unitNameEs,
      if (gramsEquivalent != null) 'grams_equivalent': gramsEquivalent,
    });
  }

  FoodUnitsCompanion copyWith({
    Value<int>? id,
    Value<int>? foodId,
    Value<String>? unitNameEn,
    Value<String>? unitNameEs,
    Value<double>? gramsEquivalent,
  }) {
    return FoodUnitsCompanion(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      unitNameEn: unitNameEn ?? this.unitNameEn,
      unitNameEs: unitNameEs ?? this.unitNameEs,
      gramsEquivalent: gramsEquivalent ?? this.gramsEquivalent,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (unitNameEn.present) {
      map['unit_name_en'] = Variable<String>(unitNameEn.value);
    }
    if (unitNameEs.present) {
      map['unit_name_es'] = Variable<String>(unitNameEs.value);
    }
    if (gramsEquivalent.present) {
      map['grams_equivalent'] = Variable<double>(gramsEquivalent.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodUnitsCompanion(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('unitNameEn: $unitNameEn, ')
          ..write('unitNameEs: $unitNameEs, ')
          ..write('gramsEquivalent: $gramsEquivalent')
          ..write(')'))
        .toString();
  }
}

class $DailyLogsTable extends DailyLogs
    with TableInfo<$DailyLogsTable, DailyLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitLabelEnMeta = const VerificationMeta(
    'unitLabelEn',
  );
  @override
  late final GeneratedColumn<String> unitLabelEn = GeneratedColumn<String>(
    'unit_label_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitLabelEsMeta = const VerificationMeta(
    'unitLabelEs',
  );
  @override
  late final GeneratedColumn<String> unitLabelEs = GeneratedColumn<String>(
    'unit_label_es',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalGramsMeta = const VerificationMeta(
    'totalGrams',
  );
  @override
  late final GeneratedColumn<double> totalGrams = GeneratedColumn<double>(
    'total_grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customTitleEnMeta = const VerificationMeta(
    'customTitleEn',
  );
  @override
  late final GeneratedColumn<String> customTitleEn = GeneratedColumn<String>(
    'custom_title_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customTitleEsMeta = const VerificationMeta(
    'customTitleEs',
  );
  @override
  late final GeneratedColumn<String> customTitleEs = GeneratedColumn<String>(
    'custom_title_es',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quickCaloriesMeta = const VerificationMeta(
    'quickCalories',
  );
  @override
  late final GeneratedColumn<double> quickCalories = GeneratedColumn<double>(
    'quick_calories',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quickProteinMeta = const VerificationMeta(
    'quickProtein',
  );
  @override
  late final GeneratedColumn<double> quickProtein = GeneratedColumn<double>(
    'quick_protein',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quickCarbsMeta = const VerificationMeta(
    'quickCarbs',
  );
  @override
  late final GeneratedColumn<double> quickCarbs = GeneratedColumn<double>(
    'quick_carbs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quickFatsMeta = const VerificationMeta(
    'quickFats',
  );
  @override
  late final GeneratedColumn<double> quickFats = GeneratedColumn<double>(
    'quick_fats',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quickFiberMeta = const VerificationMeta(
    'quickFiber',
  );
  @override
  late final GeneratedColumn<double> quickFiber = GeneratedColumn<double>(
    'quick_fiber',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quickSodiumMgMeta = const VerificationMeta(
    'quickSodiumMg',
  );
  @override
  late final GeneratedColumn<double> quickSodiumMg = GeneratedColumn<double>(
    'quick_sodium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    logDate,
    mealType,
    foodId,
    quantity,
    unitLabelEn,
    unitLabelEs,
    totalGrams,
    customTitleEn,
    customTitleEs,
    quickCalories,
    quickProtein,
    quickCarbs,
    quickFats,
    quickFiber,
    quickSodiumMg,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mealTypeMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_label_en')) {
      context.handle(
        _unitLabelEnMeta,
        unitLabelEn.isAcceptableOrUnknown(
          data['unit_label_en']!,
          _unitLabelEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitLabelEnMeta);
    }
    if (data.containsKey('unit_label_es')) {
      context.handle(
        _unitLabelEsMeta,
        unitLabelEs.isAcceptableOrUnknown(
          data['unit_label_es']!,
          _unitLabelEsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitLabelEsMeta);
    }
    if (data.containsKey('total_grams')) {
      context.handle(
        _totalGramsMeta,
        totalGrams.isAcceptableOrUnknown(data['total_grams']!, _totalGramsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalGramsMeta);
    }
    if (data.containsKey('custom_title_en')) {
      context.handle(
        _customTitleEnMeta,
        customTitleEn.isAcceptableOrUnknown(
          data['custom_title_en']!,
          _customTitleEnMeta,
        ),
      );
    }
    if (data.containsKey('custom_title_es')) {
      context.handle(
        _customTitleEsMeta,
        customTitleEs.isAcceptableOrUnknown(
          data['custom_title_es']!,
          _customTitleEsMeta,
        ),
      );
    }
    if (data.containsKey('quick_calories')) {
      context.handle(
        _quickCaloriesMeta,
        quickCalories.isAcceptableOrUnknown(
          data['quick_calories']!,
          _quickCaloriesMeta,
        ),
      );
    }
    if (data.containsKey('quick_protein')) {
      context.handle(
        _quickProteinMeta,
        quickProtein.isAcceptableOrUnknown(
          data['quick_protein']!,
          _quickProteinMeta,
        ),
      );
    }
    if (data.containsKey('quick_carbs')) {
      context.handle(
        _quickCarbsMeta,
        quickCarbs.isAcceptableOrUnknown(data['quick_carbs']!, _quickCarbsMeta),
      );
    }
    if (data.containsKey('quick_fats')) {
      context.handle(
        _quickFatsMeta,
        quickFats.isAcceptableOrUnknown(data['quick_fats']!, _quickFatsMeta),
      );
    }
    if (data.containsKey('quick_fiber')) {
      context.handle(
        _quickFiberMeta,
        quickFiber.isAcceptableOrUnknown(data['quick_fiber']!, _quickFiberMeta),
      );
    }
    if (data.containsKey('quick_sodium_mg')) {
      context.handle(
        _quickSodiumMgMeta,
        quickSodiumMg.isAcceptableOrUnknown(
          data['quick_sodium_mg']!,
          _quickSodiumMgMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_date'],
      )!,
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unitLabelEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label_en'],
      )!,
      unitLabelEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label_es'],
      )!,
      totalGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_grams'],
      )!,
      customTitleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_title_en'],
      ),
      customTitleEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_title_es'],
      ),
      quickCalories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quick_calories'],
      ),
      quickProtein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quick_protein'],
      ),
      quickCarbs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quick_carbs'],
      ),
      quickFats: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quick_fats'],
      ),
      quickFiber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quick_fiber'],
      ),
      quickSodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quick_sodium_mg'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DailyLogsTable createAlias(String alias) {
    return $DailyLogsTable(attachedDatabase, alias);
  }
}

class DailyLog extends DataClass implements Insertable<DailyLog> {
  final int id;

  /// Local ISO-8601 date string (`YYYY-MM-DD`) to prevent timezone drift.
  final String logDate;

  /// Expected values: `'breakfast'`, `'lunch'`, `'dinner'`, or `'snack'`.
  final String mealType;

  /// References [Foods.id] with `ON DELETE CASCADE`; `null` for Quick Add entries.
  final int? foodId;
  final double quantity;
  final String unitLabelEn;
  final String unitLabelEs;
  final double totalGrams;

  /// Optional localized titles for Quick Add entries (`foodId == null`).
  final String? customTitleEn;
  final String? customTitleEs;

  /// Direct nutritional fields for Quick Add entries (`foodId == null`).
  final double? quickCalories;
  final double? quickProtein;
  final double? quickCarbs;
  final double? quickFats;
  final double? quickFiber;
  final double? quickSodiumMg;
  final DateTime createdAt;
  const DailyLog({
    required this.id,
    required this.logDate,
    required this.mealType,
    this.foodId,
    required this.quantity,
    required this.unitLabelEn,
    required this.unitLabelEs,
    required this.totalGrams,
    this.customTitleEn,
    this.customTitleEs,
    this.quickCalories,
    this.quickProtein,
    this.quickCarbs,
    this.quickFats,
    this.quickFiber,
    this.quickSodiumMg,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['log_date'] = Variable<String>(logDate);
    map['meal_type'] = Variable<String>(mealType);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<int>(foodId);
    }
    map['quantity'] = Variable<double>(quantity);
    map['unit_label_en'] = Variable<String>(unitLabelEn);
    map['unit_label_es'] = Variable<String>(unitLabelEs);
    map['total_grams'] = Variable<double>(totalGrams);
    if (!nullToAbsent || customTitleEn != null) {
      map['custom_title_en'] = Variable<String>(customTitleEn);
    }
    if (!nullToAbsent || customTitleEs != null) {
      map['custom_title_es'] = Variable<String>(customTitleEs);
    }
    if (!nullToAbsent || quickCalories != null) {
      map['quick_calories'] = Variable<double>(quickCalories);
    }
    if (!nullToAbsent || quickProtein != null) {
      map['quick_protein'] = Variable<double>(quickProtein);
    }
    if (!nullToAbsent || quickCarbs != null) {
      map['quick_carbs'] = Variable<double>(quickCarbs);
    }
    if (!nullToAbsent || quickFats != null) {
      map['quick_fats'] = Variable<double>(quickFats);
    }
    if (!nullToAbsent || quickFiber != null) {
      map['quick_fiber'] = Variable<double>(quickFiber);
    }
    if (!nullToAbsent || quickSodiumMg != null) {
      map['quick_sodium_mg'] = Variable<double>(quickSodiumMg);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DailyLogsCompanion toCompanion(bool nullToAbsent) {
    return DailyLogsCompanion(
      id: Value(id),
      logDate: Value(logDate),
      mealType: Value(mealType),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      quantity: Value(quantity),
      unitLabelEn: Value(unitLabelEn),
      unitLabelEs: Value(unitLabelEs),
      totalGrams: Value(totalGrams),
      customTitleEn: customTitleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(customTitleEn),
      customTitleEs: customTitleEs == null && nullToAbsent
          ? const Value.absent()
          : Value(customTitleEs),
      quickCalories: quickCalories == null && nullToAbsent
          ? const Value.absent()
          : Value(quickCalories),
      quickProtein: quickProtein == null && nullToAbsent
          ? const Value.absent()
          : Value(quickProtein),
      quickCarbs: quickCarbs == null && nullToAbsent
          ? const Value.absent()
          : Value(quickCarbs),
      quickFats: quickFats == null && nullToAbsent
          ? const Value.absent()
          : Value(quickFats),
      quickFiber: quickFiber == null && nullToAbsent
          ? const Value.absent()
          : Value(quickFiber),
      quickSodiumMg: quickSodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(quickSodiumMg),
      createdAt: Value(createdAt),
    );
  }

  factory DailyLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyLog(
      id: serializer.fromJson<int>(json['id']),
      logDate: serializer.fromJson<String>(json['logDate']),
      mealType: serializer.fromJson<String>(json['mealType']),
      foodId: serializer.fromJson<int?>(json['foodId']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitLabelEn: serializer.fromJson<String>(json['unitLabelEn']),
      unitLabelEs: serializer.fromJson<String>(json['unitLabelEs']),
      totalGrams: serializer.fromJson<double>(json['totalGrams']),
      customTitleEn: serializer.fromJson<String?>(json['customTitleEn']),
      customTitleEs: serializer.fromJson<String?>(json['customTitleEs']),
      quickCalories: serializer.fromJson<double?>(json['quickCalories']),
      quickProtein: serializer.fromJson<double?>(json['quickProtein']),
      quickCarbs: serializer.fromJson<double?>(json['quickCarbs']),
      quickFats: serializer.fromJson<double?>(json['quickFats']),
      quickFiber: serializer.fromJson<double?>(json['quickFiber']),
      quickSodiumMg: serializer.fromJson<double?>(json['quickSodiumMg']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'logDate': serializer.toJson<String>(logDate),
      'mealType': serializer.toJson<String>(mealType),
      'foodId': serializer.toJson<int?>(foodId),
      'quantity': serializer.toJson<double>(quantity),
      'unitLabelEn': serializer.toJson<String>(unitLabelEn),
      'unitLabelEs': serializer.toJson<String>(unitLabelEs),
      'totalGrams': serializer.toJson<double>(totalGrams),
      'customTitleEn': serializer.toJson<String?>(customTitleEn),
      'customTitleEs': serializer.toJson<String?>(customTitleEs),
      'quickCalories': serializer.toJson<double?>(quickCalories),
      'quickProtein': serializer.toJson<double?>(quickProtein),
      'quickCarbs': serializer.toJson<double?>(quickCarbs),
      'quickFats': serializer.toJson<double?>(quickFats),
      'quickFiber': serializer.toJson<double?>(quickFiber),
      'quickSodiumMg': serializer.toJson<double?>(quickSodiumMg),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DailyLog copyWith({
    int? id,
    String? logDate,
    String? mealType,
    Value<int?> foodId = const Value.absent(),
    double? quantity,
    String? unitLabelEn,
    String? unitLabelEs,
    double? totalGrams,
    Value<String?> customTitleEn = const Value.absent(),
    Value<String?> customTitleEs = const Value.absent(),
    Value<double?> quickCalories = const Value.absent(),
    Value<double?> quickProtein = const Value.absent(),
    Value<double?> quickCarbs = const Value.absent(),
    Value<double?> quickFats = const Value.absent(),
    Value<double?> quickFiber = const Value.absent(),
    Value<double?> quickSodiumMg = const Value.absent(),
    DateTime? createdAt,
  }) => DailyLog(
    id: id ?? this.id,
    logDate: logDate ?? this.logDate,
    mealType: mealType ?? this.mealType,
    foodId: foodId.present ? foodId.value : this.foodId,
    quantity: quantity ?? this.quantity,
    unitLabelEn: unitLabelEn ?? this.unitLabelEn,
    unitLabelEs: unitLabelEs ?? this.unitLabelEs,
    totalGrams: totalGrams ?? this.totalGrams,
    customTitleEn: customTitleEn.present
        ? customTitleEn.value
        : this.customTitleEn,
    customTitleEs: customTitleEs.present
        ? customTitleEs.value
        : this.customTitleEs,
    quickCalories: quickCalories.present
        ? quickCalories.value
        : this.quickCalories,
    quickProtein: quickProtein.present ? quickProtein.value : this.quickProtein,
    quickCarbs: quickCarbs.present ? quickCarbs.value : this.quickCarbs,
    quickFats: quickFats.present ? quickFats.value : this.quickFats,
    quickFiber: quickFiber.present ? quickFiber.value : this.quickFiber,
    quickSodiumMg: quickSodiumMg.present
        ? quickSodiumMg.value
        : this.quickSodiumMg,
    createdAt: createdAt ?? this.createdAt,
  );
  DailyLog copyWithCompanion(DailyLogsCompanion data) {
    return DailyLog(
      id: data.id.present ? data.id.value : this.id,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitLabelEn: data.unitLabelEn.present
          ? data.unitLabelEn.value
          : this.unitLabelEn,
      unitLabelEs: data.unitLabelEs.present
          ? data.unitLabelEs.value
          : this.unitLabelEs,
      totalGrams: data.totalGrams.present
          ? data.totalGrams.value
          : this.totalGrams,
      customTitleEn: data.customTitleEn.present
          ? data.customTitleEn.value
          : this.customTitleEn,
      customTitleEs: data.customTitleEs.present
          ? data.customTitleEs.value
          : this.customTitleEs,
      quickCalories: data.quickCalories.present
          ? data.quickCalories.value
          : this.quickCalories,
      quickProtein: data.quickProtein.present
          ? data.quickProtein.value
          : this.quickProtein,
      quickCarbs: data.quickCarbs.present
          ? data.quickCarbs.value
          : this.quickCarbs,
      quickFats: data.quickFats.present ? data.quickFats.value : this.quickFats,
      quickFiber: data.quickFiber.present
          ? data.quickFiber.value
          : this.quickFiber,
      quickSodiumMg: data.quickSodiumMg.present
          ? data.quickSodiumMg.value
          : this.quickSodiumMg,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyLog(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('mealType: $mealType, ')
          ..write('foodId: $foodId, ')
          ..write('quantity: $quantity, ')
          ..write('unitLabelEn: $unitLabelEn, ')
          ..write('unitLabelEs: $unitLabelEs, ')
          ..write('totalGrams: $totalGrams, ')
          ..write('customTitleEn: $customTitleEn, ')
          ..write('customTitleEs: $customTitleEs, ')
          ..write('quickCalories: $quickCalories, ')
          ..write('quickProtein: $quickProtein, ')
          ..write('quickCarbs: $quickCarbs, ')
          ..write('quickFats: $quickFats, ')
          ..write('quickFiber: $quickFiber, ')
          ..write('quickSodiumMg: $quickSodiumMg, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    logDate,
    mealType,
    foodId,
    quantity,
    unitLabelEn,
    unitLabelEs,
    totalGrams,
    customTitleEn,
    customTitleEs,
    quickCalories,
    quickProtein,
    quickCarbs,
    quickFats,
    quickFiber,
    quickSodiumMg,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyLog &&
          other.id == this.id &&
          other.logDate == this.logDate &&
          other.mealType == this.mealType &&
          other.foodId == this.foodId &&
          other.quantity == this.quantity &&
          other.unitLabelEn == this.unitLabelEn &&
          other.unitLabelEs == this.unitLabelEs &&
          other.totalGrams == this.totalGrams &&
          other.customTitleEn == this.customTitleEn &&
          other.customTitleEs == this.customTitleEs &&
          other.quickCalories == this.quickCalories &&
          other.quickProtein == this.quickProtein &&
          other.quickCarbs == this.quickCarbs &&
          other.quickFats == this.quickFats &&
          other.quickFiber == this.quickFiber &&
          other.quickSodiumMg == this.quickSodiumMg &&
          other.createdAt == this.createdAt);
}

class DailyLogsCompanion extends UpdateCompanion<DailyLog> {
  final Value<int> id;
  final Value<String> logDate;
  final Value<String> mealType;
  final Value<int?> foodId;
  final Value<double> quantity;
  final Value<String> unitLabelEn;
  final Value<String> unitLabelEs;
  final Value<double> totalGrams;
  final Value<String?> customTitleEn;
  final Value<String?> customTitleEs;
  final Value<double?> quickCalories;
  final Value<double?> quickProtein;
  final Value<double?> quickCarbs;
  final Value<double?> quickFats;
  final Value<double?> quickFiber;
  final Value<double?> quickSodiumMg;
  final Value<DateTime> createdAt;
  const DailyLogsCompanion({
    this.id = const Value.absent(),
    this.logDate = const Value.absent(),
    this.mealType = const Value.absent(),
    this.foodId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitLabelEn = const Value.absent(),
    this.unitLabelEs = const Value.absent(),
    this.totalGrams = const Value.absent(),
    this.customTitleEn = const Value.absent(),
    this.customTitleEs = const Value.absent(),
    this.quickCalories = const Value.absent(),
    this.quickProtein = const Value.absent(),
    this.quickCarbs = const Value.absent(),
    this.quickFats = const Value.absent(),
    this.quickFiber = const Value.absent(),
    this.quickSodiumMg = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DailyLogsCompanion.insert({
    this.id = const Value.absent(),
    required String logDate,
    required String mealType,
    this.foodId = const Value.absent(),
    required double quantity,
    required String unitLabelEn,
    required String unitLabelEs,
    required double totalGrams,
    this.customTitleEn = const Value.absent(),
    this.customTitleEs = const Value.absent(),
    this.quickCalories = const Value.absent(),
    this.quickProtein = const Value.absent(),
    this.quickCarbs = const Value.absent(),
    this.quickFats = const Value.absent(),
    this.quickFiber = const Value.absent(),
    this.quickSodiumMg = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : logDate = Value(logDate),
       mealType = Value(mealType),
       quantity = Value(quantity),
       unitLabelEn = Value(unitLabelEn),
       unitLabelEs = Value(unitLabelEs),
       totalGrams = Value(totalGrams);
  static Insertable<DailyLog> custom({
    Expression<int>? id,
    Expression<String>? logDate,
    Expression<String>? mealType,
    Expression<int>? foodId,
    Expression<double>? quantity,
    Expression<String>? unitLabelEn,
    Expression<String>? unitLabelEs,
    Expression<double>? totalGrams,
    Expression<String>? customTitleEn,
    Expression<String>? customTitleEs,
    Expression<double>? quickCalories,
    Expression<double>? quickProtein,
    Expression<double>? quickCarbs,
    Expression<double>? quickFats,
    Expression<double>? quickFiber,
    Expression<double>? quickSodiumMg,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logDate != null) 'log_date': logDate,
      if (mealType != null) 'meal_type': mealType,
      if (foodId != null) 'food_id': foodId,
      if (quantity != null) 'quantity': quantity,
      if (unitLabelEn != null) 'unit_label_en': unitLabelEn,
      if (unitLabelEs != null) 'unit_label_es': unitLabelEs,
      if (totalGrams != null) 'total_grams': totalGrams,
      if (customTitleEn != null) 'custom_title_en': customTitleEn,
      if (customTitleEs != null) 'custom_title_es': customTitleEs,
      if (quickCalories != null) 'quick_calories': quickCalories,
      if (quickProtein != null) 'quick_protein': quickProtein,
      if (quickCarbs != null) 'quick_carbs': quickCarbs,
      if (quickFats != null) 'quick_fats': quickFats,
      if (quickFiber != null) 'quick_fiber': quickFiber,
      if (quickSodiumMg != null) 'quick_sodium_mg': quickSodiumMg,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DailyLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? logDate,
    Value<String>? mealType,
    Value<int?>? foodId,
    Value<double>? quantity,
    Value<String>? unitLabelEn,
    Value<String>? unitLabelEs,
    Value<double>? totalGrams,
    Value<String?>? customTitleEn,
    Value<String?>? customTitleEs,
    Value<double?>? quickCalories,
    Value<double?>? quickProtein,
    Value<double?>? quickCarbs,
    Value<double?>? quickFats,
    Value<double?>? quickFiber,
    Value<double?>? quickSodiumMg,
    Value<DateTime>? createdAt,
  }) {
    return DailyLogsCompanion(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      mealType: mealType ?? this.mealType,
      foodId: foodId ?? this.foodId,
      quantity: quantity ?? this.quantity,
      unitLabelEn: unitLabelEn ?? this.unitLabelEn,
      unitLabelEs: unitLabelEs ?? this.unitLabelEs,
      totalGrams: totalGrams ?? this.totalGrams,
      customTitleEn: customTitleEn ?? this.customTitleEn,
      customTitleEs: customTitleEs ?? this.customTitleEs,
      quickCalories: quickCalories ?? this.quickCalories,
      quickProtein: quickProtein ?? this.quickProtein,
      quickCarbs: quickCarbs ?? this.quickCarbs,
      quickFats: quickFats ?? this.quickFats,
      quickFiber: quickFiber ?? this.quickFiber,
      quickSodiumMg: quickSodiumMg ?? this.quickSodiumMg,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitLabelEn.present) {
      map['unit_label_en'] = Variable<String>(unitLabelEn.value);
    }
    if (unitLabelEs.present) {
      map['unit_label_es'] = Variable<String>(unitLabelEs.value);
    }
    if (totalGrams.present) {
      map['total_grams'] = Variable<double>(totalGrams.value);
    }
    if (customTitleEn.present) {
      map['custom_title_en'] = Variable<String>(customTitleEn.value);
    }
    if (customTitleEs.present) {
      map['custom_title_es'] = Variable<String>(customTitleEs.value);
    }
    if (quickCalories.present) {
      map['quick_calories'] = Variable<double>(quickCalories.value);
    }
    if (quickProtein.present) {
      map['quick_protein'] = Variable<double>(quickProtein.value);
    }
    if (quickCarbs.present) {
      map['quick_carbs'] = Variable<double>(quickCarbs.value);
    }
    if (quickFats.present) {
      map['quick_fats'] = Variable<double>(quickFats.value);
    }
    if (quickFiber.present) {
      map['quick_fiber'] = Variable<double>(quickFiber.value);
    }
    if (quickSodiumMg.present) {
      map['quick_sodium_mg'] = Variable<double>(quickSodiumMg.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyLogsCompanion(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('mealType: $mealType, ')
          ..write('foodId: $foodId, ')
          ..write('quantity: $quantity, ')
          ..write('unitLabelEn: $unitLabelEn, ')
          ..write('unitLabelEs: $unitLabelEs, ')
          ..write('totalGrams: $totalGrams, ')
          ..write('customTitleEn: $customTitleEn, ')
          ..write('customTitleEs: $customTitleEs, ')
          ..write('quickCalories: $quickCalories, ')
          ..write('quickProtein: $quickProtein, ')
          ..write('quickCarbs: $quickCarbs, ')
          ..write('quickFats: $quickFats, ')
          ..write('quickFiber: $quickFiber, ')
          ..write('quickSodiumMg: $quickSodiumMg, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WeightLogsTable extends WeightLogs
    with TableInfo<$WeightLogsTable, WeightLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, logDate, weightKg, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_date'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $WeightLogsTable createAlias(String alias) {
    return $WeightLogsTable(attachedDatabase, alias);
  }
}

class WeightLog extends DataClass implements Insertable<WeightLog> {
  final int id;

  /// Local ISO-8601 date string (`YYYY-MM-DD`) to prevent timezone drift.
  final String logDate;
  final double weightKg;
  final String? note;
  const WeightLog({
    required this.id,
    required this.logDate,
    required this.weightKg,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['log_date'] = Variable<String>(logDate);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  WeightLogsCompanion toCompanion(bool nullToAbsent) {
    return WeightLogsCompanion(
      id: Value(id),
      logDate: Value(logDate),
      weightKg: Value(weightKg),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory WeightLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightLog(
      id: serializer.fromJson<int>(json['id']),
      logDate: serializer.fromJson<String>(json['logDate']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'logDate': serializer.toJson<String>(logDate),
      'weightKg': serializer.toJson<double>(weightKg),
      'note': serializer.toJson<String?>(note),
    };
  }

  WeightLog copyWith({
    int? id,
    String? logDate,
    double? weightKg,
    Value<String?> note = const Value.absent(),
  }) => WeightLog(
    id: id ?? this.id,
    logDate: logDate ?? this.logDate,
    weightKg: weightKg ?? this.weightKg,
    note: note.present ? note.value : this.note,
  );
  WeightLog copyWithCompanion(WeightLogsCompanion data) {
    return WeightLog(
      id: data.id.present ? data.id.value : this.id,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightLog(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('weightKg: $weightKg, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, logDate, weightKg, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightLog &&
          other.id == this.id &&
          other.logDate == this.logDate &&
          other.weightKg == this.weightKg &&
          other.note == this.note);
}

class WeightLogsCompanion extends UpdateCompanion<WeightLog> {
  final Value<int> id;
  final Value<String> logDate;
  final Value<double> weightKg;
  final Value<String?> note;
  const WeightLogsCompanion({
    this.id = const Value.absent(),
    this.logDate = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.note = const Value.absent(),
  });
  WeightLogsCompanion.insert({
    this.id = const Value.absent(),
    required String logDate,
    required double weightKg,
    this.note = const Value.absent(),
  }) : logDate = Value(logDate),
       weightKg = Value(weightKg);
  static Insertable<WeightLog> custom({
    Expression<int>? id,
    Expression<String>? logDate,
    Expression<double>? weightKg,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logDate != null) 'log_date': logDate,
      if (weightKg != null) 'weight_kg': weightKg,
      if (note != null) 'note': note,
    });
  }

  WeightLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? logDate,
    Value<double>? weightKg,
    Value<String?>? note,
  }) {
    return WeightLogsCompanion(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      weightKg: weightKg ?? this.weightKg,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightLogsCompanion(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('weightKg: $weightKg, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $WaterLogsTable extends WaterLogs
    with TableInfo<$WaterLogsTable, WaterLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMlMeta = const VerificationMeta(
    'amountMl',
  );
  @override
  late final GeneratedColumn<int> amountMl = GeneratedColumn<int>(
    'amount_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, logDate, amountMl, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('amount_ml')) {
      context.handle(
        _amountMlMeta,
        amountMl.isAcceptableOrUnknown(data['amount_ml']!, _amountMlMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMlMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_date'],
      )!,
      amountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_ml'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WaterLogsTable createAlias(String alias) {
    return $WaterLogsTable(attachedDatabase, alias);
  }
}

class WaterLog extends DataClass implements Insertable<WaterLog> {
  final int id;

  /// Local ISO-8601 date string (`YYYY-MM-DD`) to prevent timezone drift.
  final String logDate;

  /// Logged water volume in milliliters.
  final int amountMl;
  final DateTime createdAt;
  const WaterLog({
    required this.id,
    required this.logDate,
    required this.amountMl,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['log_date'] = Variable<String>(logDate);
    map['amount_ml'] = Variable<int>(amountMl);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WaterLogsCompanion toCompanion(bool nullToAbsent) {
    return WaterLogsCompanion(
      id: Value(id),
      logDate: Value(logDate),
      amountMl: Value(amountMl),
      createdAt: Value(createdAt),
    );
  }

  factory WaterLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterLog(
      id: serializer.fromJson<int>(json['id']),
      logDate: serializer.fromJson<String>(json['logDate']),
      amountMl: serializer.fromJson<int>(json['amountMl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'logDate': serializer.toJson<String>(logDate),
      'amountMl': serializer.toJson<int>(amountMl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WaterLog copyWith({
    int? id,
    String? logDate,
    int? amountMl,
    DateTime? createdAt,
  }) => WaterLog(
    id: id ?? this.id,
    logDate: logDate ?? this.logDate,
    amountMl: amountMl ?? this.amountMl,
    createdAt: createdAt ?? this.createdAt,
  );
  WaterLog copyWithCompanion(WaterLogsCompanion data) {
    return WaterLog(
      id: data.id.present ? data.id.value : this.id,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      amountMl: data.amountMl.present ? data.amountMl.value : this.amountMl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterLog(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('amountMl: $amountMl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, logDate, amountMl, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterLog &&
          other.id == this.id &&
          other.logDate == this.logDate &&
          other.amountMl == this.amountMl &&
          other.createdAt == this.createdAt);
}

class WaterLogsCompanion extends UpdateCompanion<WaterLog> {
  final Value<int> id;
  final Value<String> logDate;
  final Value<int> amountMl;
  final Value<DateTime> createdAt;
  const WaterLogsCompanion({
    this.id = const Value.absent(),
    this.logDate = const Value.absent(),
    this.amountMl = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WaterLogsCompanion.insert({
    this.id = const Value.absent(),
    required String logDate,
    required int amountMl,
    this.createdAt = const Value.absent(),
  }) : logDate = Value(logDate),
       amountMl = Value(amountMl);
  static Insertable<WaterLog> custom({
    Expression<int>? id,
    Expression<String>? logDate,
    Expression<int>? amountMl,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logDate != null) 'log_date': logDate,
      if (amountMl != null) 'amount_ml': amountMl,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WaterLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? logDate,
    Value<int>? amountMl,
    Value<DateTime>? createdAt,
  }) {
    return WaterLogsCompanion(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      amountMl: amountMl ?? this.amountMl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    if (amountMl.present) {
      map['amount_ml'] = Variable<int>(amountMl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogsCompanion(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('amountMl: $amountMl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RecipesTable extends Recipes with TableInfo<$RecipesTable, Recipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEsMeta = const VerificationMeta('nameEs');
  @override
  late final GeneratedColumn<String> nameEs = GeneratedColumn<String>(
    'name_es',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingsMeta = const VerificationMeta(
    'servings',
  );
  @override
  late final GeneratedColumn<double> servings = GeneratedColumn<double>(
    'servings',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(1.0),
  );
  static const VerificationMeta _totalCookedWeightGramsMeta =
      const VerificationMeta('totalCookedWeightGrams');
  @override
  late final GeneratedColumn<double> totalCookedWeightGrams =
      GeneratedColumn<double>(
        'total_cooked_weight_grams',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameEn,
    nameEs,
    servings,
    totalCookedWeightGrams,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_es')) {
      context.handle(
        _nameEsMeta,
        nameEs.isAcceptableOrUnknown(data['name_es']!, _nameEsMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEsMeta);
    }
    if (data.containsKey('servings')) {
      context.handle(
        _servingsMeta,
        servings.isAcceptableOrUnknown(data['servings']!, _servingsMeta),
      );
    }
    if (data.containsKey('total_cooked_weight_grams')) {
      context.handle(
        _totalCookedWeightGramsMeta,
        totalCookedWeightGrams.isAcceptableOrUnknown(
          data['total_cooked_weight_grams']!,
          _totalCookedWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recipe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_es'],
      )!,
      servings: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}servings'],
      )!,
      totalCookedWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cooked_weight_grams'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }
}

class Recipe extends DataClass implements Insertable<Recipe> {
  final int id;
  final String nameEn;
  final String nameEs;
  final double servings;

  /// Optional total final cooked weight of the entire batch in grams for
  /// Meal Prep logging by served grams (`servedGrams / totalCookedWeightGrams`).
  final double? totalCookedWeightGrams;
  final DateTime createdAt;
  const Recipe({
    required this.id,
    required this.nameEn,
    required this.nameEs,
    required this.servings,
    this.totalCookedWeightGrams,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_en'] = Variable<String>(nameEn);
    map['name_es'] = Variable<String>(nameEs);
    map['servings'] = Variable<double>(servings);
    if (!nullToAbsent || totalCookedWeightGrams != null) {
      map['total_cooked_weight_grams'] = Variable<double>(
        totalCookedWeightGrams,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      id: Value(id),
      nameEn: Value(nameEn),
      nameEs: Value(nameEs),
      servings: Value(servings),
      totalCookedWeightGrams: totalCookedWeightGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCookedWeightGrams),
      createdAt: Value(createdAt),
    );
  }

  factory Recipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recipe(
      id: serializer.fromJson<int>(json['id']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameEs: serializer.fromJson<String>(json['nameEs']),
      servings: serializer.fromJson<double>(json['servings']),
      totalCookedWeightGrams: serializer.fromJson<double?>(
        json['totalCookedWeightGrams'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameEs': serializer.toJson<String>(nameEs),
      'servings': serializer.toJson<double>(servings),
      'totalCookedWeightGrams': serializer.toJson<double?>(
        totalCookedWeightGrams,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Recipe copyWith({
    int? id,
    String? nameEn,
    String? nameEs,
    double? servings,
    Value<double?> totalCookedWeightGrams = const Value.absent(),
    DateTime? createdAt,
  }) => Recipe(
    id: id ?? this.id,
    nameEn: nameEn ?? this.nameEn,
    nameEs: nameEs ?? this.nameEs,
    servings: servings ?? this.servings,
    totalCookedWeightGrams: totalCookedWeightGrams.present
        ? totalCookedWeightGrams.value
        : this.totalCookedWeightGrams,
    createdAt: createdAt ?? this.createdAt,
  );
  Recipe copyWithCompanion(RecipesCompanion data) {
    return Recipe(
      id: data.id.present ? data.id.value : this.id,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameEs: data.nameEs.present ? data.nameEs.value : this.nameEs,
      servings: data.servings.present ? data.servings.value : this.servings,
      totalCookedWeightGrams: data.totalCookedWeightGrams.present
          ? data.totalCookedWeightGrams.value
          : this.totalCookedWeightGrams,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recipe(')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameEs: $nameEs, ')
          ..write('servings: $servings, ')
          ..write('totalCookedWeightGrams: $totalCookedWeightGrams, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nameEn,
    nameEs,
    servings,
    totalCookedWeightGrams,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recipe &&
          other.id == this.id &&
          other.nameEn == this.nameEn &&
          other.nameEs == this.nameEs &&
          other.servings == this.servings &&
          other.totalCookedWeightGrams == this.totalCookedWeightGrams &&
          other.createdAt == this.createdAt);
}

class RecipesCompanion extends UpdateCompanion<Recipe> {
  final Value<int> id;
  final Value<String> nameEn;
  final Value<String> nameEs;
  final Value<double> servings;
  final Value<double?> totalCookedWeightGrams;
  final Value<DateTime> createdAt;
  const RecipesCompanion({
    this.id = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameEs = const Value.absent(),
    this.servings = const Value.absent(),
    this.totalCookedWeightGrams = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RecipesCompanion.insert({
    this.id = const Value.absent(),
    required String nameEn,
    required String nameEs,
    this.servings = const Value.absent(),
    this.totalCookedWeightGrams = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : nameEn = Value(nameEn),
       nameEs = Value(nameEs);
  static Insertable<Recipe> custom({
    Expression<int>? id,
    Expression<String>? nameEn,
    Expression<String>? nameEs,
    Expression<double>? servings,
    Expression<double>? totalCookedWeightGrams,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameEn != null) 'name_en': nameEn,
      if (nameEs != null) 'name_es': nameEs,
      if (servings != null) 'servings': servings,
      if (totalCookedWeightGrams != null)
        'total_cooked_weight_grams': totalCookedWeightGrams,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RecipesCompanion copyWith({
    Value<int>? id,
    Value<String>? nameEn,
    Value<String>? nameEs,
    Value<double>? servings,
    Value<double?>? totalCookedWeightGrams,
    Value<DateTime>? createdAt,
  }) {
    return RecipesCompanion(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameEs: nameEs ?? this.nameEs,
      servings: servings ?? this.servings,
      totalCookedWeightGrams:
          totalCookedWeightGrams ?? this.totalCookedWeightGrams,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameEs.present) {
      map['name_es'] = Variable<String>(nameEs.value);
    }
    if (servings.present) {
      map['servings'] = Variable<double>(servings.value);
    }
    if (totalCookedWeightGrams.present) {
      map['total_cooked_weight_grams'] = Variable<double>(
        totalCookedWeightGrams.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameEs: $nameEs, ')
          ..write('servings: $servings, ')
          ..write('totalCookedWeightGrams: $totalCookedWeightGrams, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RecipeItemsTable extends RecipeItems
    with TableInfo<$RecipeItemsTable, RecipeItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<int> recipeId = GeneratedColumn<int>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitLabelEnMeta = const VerificationMeta(
    'unitLabelEn',
  );
  @override
  late final GeneratedColumn<String> unitLabelEn = GeneratedColumn<String>(
    'unit_label_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitLabelEsMeta = const VerificationMeta(
    'unitLabelEs',
  );
  @override
  late final GeneratedColumn<String> unitLabelEs = GeneratedColumn<String>(
    'unit_label_es',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalGramsMeta = const VerificationMeta(
    'totalGrams',
  );
  @override
  late final GeneratedColumn<double> totalGrams = GeneratedColumn<double>(
    'total_grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recipeId,
    foodId,
    quantity,
    unitLabelEn,
    unitLabelEs,
    totalGrams,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_label_en')) {
      context.handle(
        _unitLabelEnMeta,
        unitLabelEn.isAcceptableOrUnknown(
          data['unit_label_en']!,
          _unitLabelEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitLabelEnMeta);
    }
    if (data.containsKey('unit_label_es')) {
      context.handle(
        _unitLabelEsMeta,
        unitLabelEs.isAcceptableOrUnknown(
          data['unit_label_es']!,
          _unitLabelEsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitLabelEsMeta);
    }
    if (data.containsKey('total_grams')) {
      context.handle(
        _totalGramsMeta,
        totalGrams.isAcceptableOrUnknown(data['total_grams']!, _totalGramsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalGramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unitLabelEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label_en'],
      )!,
      unitLabelEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label_es'],
      )!,
      totalGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_grams'],
      )!,
    );
  }

  @override
  $RecipeItemsTable createAlias(String alias) {
    return $RecipeItemsTable(attachedDatabase, alias);
  }
}

class RecipeItem extends DataClass implements Insertable<RecipeItem> {
  final int id;

  /// References [Recipes.id] with `ON DELETE CASCADE`.
  final int recipeId;

  /// References [Foods.id] with `ON DELETE CASCADE`.
  final int foodId;
  final double quantity;
  final String unitLabelEn;
  final String unitLabelEs;
  final double totalGrams;
  const RecipeItem({
    required this.id,
    required this.recipeId,
    required this.foodId,
    required this.quantity,
    required this.unitLabelEn,
    required this.unitLabelEs,
    required this.totalGrams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recipe_id'] = Variable<int>(recipeId);
    map['food_id'] = Variable<int>(foodId);
    map['quantity'] = Variable<double>(quantity);
    map['unit_label_en'] = Variable<String>(unitLabelEn);
    map['unit_label_es'] = Variable<String>(unitLabelEs);
    map['total_grams'] = Variable<double>(totalGrams);
    return map;
  }

  RecipeItemsCompanion toCompanion(bool nullToAbsent) {
    return RecipeItemsCompanion(
      id: Value(id),
      recipeId: Value(recipeId),
      foodId: Value(foodId),
      quantity: Value(quantity),
      unitLabelEn: Value(unitLabelEn),
      unitLabelEs: Value(unitLabelEs),
      totalGrams: Value(totalGrams),
    );
  }

  factory RecipeItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeItem(
      id: serializer.fromJson<int>(json['id']),
      recipeId: serializer.fromJson<int>(json['recipeId']),
      foodId: serializer.fromJson<int>(json['foodId']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitLabelEn: serializer.fromJson<String>(json['unitLabelEn']),
      unitLabelEs: serializer.fromJson<String>(json['unitLabelEs']),
      totalGrams: serializer.fromJson<double>(json['totalGrams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recipeId': serializer.toJson<int>(recipeId),
      'foodId': serializer.toJson<int>(foodId),
      'quantity': serializer.toJson<double>(quantity),
      'unitLabelEn': serializer.toJson<String>(unitLabelEn),
      'unitLabelEs': serializer.toJson<String>(unitLabelEs),
      'totalGrams': serializer.toJson<double>(totalGrams),
    };
  }

  RecipeItem copyWith({
    int? id,
    int? recipeId,
    int? foodId,
    double? quantity,
    String? unitLabelEn,
    String? unitLabelEs,
    double? totalGrams,
  }) => RecipeItem(
    id: id ?? this.id,
    recipeId: recipeId ?? this.recipeId,
    foodId: foodId ?? this.foodId,
    quantity: quantity ?? this.quantity,
    unitLabelEn: unitLabelEn ?? this.unitLabelEn,
    unitLabelEs: unitLabelEs ?? this.unitLabelEs,
    totalGrams: totalGrams ?? this.totalGrams,
  );
  RecipeItem copyWithCompanion(RecipeItemsCompanion data) {
    return RecipeItem(
      id: data.id.present ? data.id.value : this.id,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitLabelEn: data.unitLabelEn.present
          ? data.unitLabelEn.value
          : this.unitLabelEn,
      unitLabelEs: data.unitLabelEs.present
          ? data.unitLabelEs.value
          : this.unitLabelEs,
      totalGrams: data.totalGrams.present
          ? data.totalGrams.value
          : this.totalGrams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeItem(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('quantity: $quantity, ')
          ..write('unitLabelEn: $unitLabelEn, ')
          ..write('unitLabelEs: $unitLabelEs, ')
          ..write('totalGrams: $totalGrams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recipeId,
    foodId,
    quantity,
    unitLabelEn,
    unitLabelEs,
    totalGrams,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeItem &&
          other.id == this.id &&
          other.recipeId == this.recipeId &&
          other.foodId == this.foodId &&
          other.quantity == this.quantity &&
          other.unitLabelEn == this.unitLabelEn &&
          other.unitLabelEs == this.unitLabelEs &&
          other.totalGrams == this.totalGrams);
}

class RecipeItemsCompanion extends UpdateCompanion<RecipeItem> {
  final Value<int> id;
  final Value<int> recipeId;
  final Value<int> foodId;
  final Value<double> quantity;
  final Value<String> unitLabelEn;
  final Value<String> unitLabelEs;
  final Value<double> totalGrams;
  const RecipeItemsCompanion({
    this.id = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitLabelEn = const Value.absent(),
    this.unitLabelEs = const Value.absent(),
    this.totalGrams = const Value.absent(),
  });
  RecipeItemsCompanion.insert({
    this.id = const Value.absent(),
    required int recipeId,
    required int foodId,
    required double quantity,
    required String unitLabelEn,
    required String unitLabelEs,
    required double totalGrams,
  }) : recipeId = Value(recipeId),
       foodId = Value(foodId),
       quantity = Value(quantity),
       unitLabelEn = Value(unitLabelEn),
       unitLabelEs = Value(unitLabelEs),
       totalGrams = Value(totalGrams);
  static Insertable<RecipeItem> custom({
    Expression<int>? id,
    Expression<int>? recipeId,
    Expression<int>? foodId,
    Expression<double>? quantity,
    Expression<String>? unitLabelEn,
    Expression<String>? unitLabelEs,
    Expression<double>? totalGrams,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recipeId != null) 'recipe_id': recipeId,
      if (foodId != null) 'food_id': foodId,
      if (quantity != null) 'quantity': quantity,
      if (unitLabelEn != null) 'unit_label_en': unitLabelEn,
      if (unitLabelEs != null) 'unit_label_es': unitLabelEs,
      if (totalGrams != null) 'total_grams': totalGrams,
    });
  }

  RecipeItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? recipeId,
    Value<int>? foodId,
    Value<double>? quantity,
    Value<String>? unitLabelEn,
    Value<String>? unitLabelEs,
    Value<double>? totalGrams,
  }) {
    return RecipeItemsCompanion(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      foodId: foodId ?? this.foodId,
      quantity: quantity ?? this.quantity,
      unitLabelEn: unitLabelEn ?? this.unitLabelEn,
      unitLabelEs: unitLabelEs ?? this.unitLabelEs,
      totalGrams: totalGrams ?? this.totalGrams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<int>(recipeId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitLabelEn.present) {
      map['unit_label_en'] = Variable<String>(unitLabelEn.value);
    }
    if (unitLabelEs.present) {
      map['unit_label_es'] = Variable<String>(unitLabelEs.value);
    }
    if (totalGrams.present) {
      map['total_grams'] = Variable<double>(totalGrams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeItemsCompanion(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('quantity: $quantity, ')
          ..write('unitLabelEn: $unitLabelEn, ')
          ..write('unitLabelEs: $unitLabelEs, ')
          ..write('totalGrams: $totalGrams')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementsTable extends BodyMeasurements
    with TableInfo<$BodyMeasurementsTable, BodyMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _neckCmMeta = const VerificationMeta('neckCm');
  @override
  late final GeneratedColumn<double> neckCm = GeneratedColumn<double>(
    'neck_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipCmMeta = const VerificationMeta('hipCm');
  @override
  late final GeneratedColumn<double> hipCm = GeneratedColumn<double>(
    'hip_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedBodyFatPctMeta =
      const VerificationMeta('estimatedBodyFatPct');
  @override
  late final GeneratedColumn<double> estimatedBodyFatPct =
      GeneratedColumn<double>(
        'estimated_body_fat_pct',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    logDate,
    waistCm,
    neckCm,
    hipCm,
    estimatedBodyFatPct,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('neck_cm')) {
      context.handle(
        _neckCmMeta,
        neckCm.isAcceptableOrUnknown(data['neck_cm']!, _neckCmMeta),
      );
    }
    if (data.containsKey('hip_cm')) {
      context.handle(
        _hipCmMeta,
        hipCm.isAcceptableOrUnknown(data['hip_cm']!, _hipCmMeta),
      );
    }
    if (data.containsKey('estimated_body_fat_pct')) {
      context.handle(
        _estimatedBodyFatPctMeta,
        estimatedBodyFatPct.isAcceptableOrUnknown(
          data['estimated_body_fat_pct']!,
          _estimatedBodyFatPctMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_date'],
      )!,
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      neckCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}neck_cm'],
      ),
      hipCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hip_cm'],
      ),
      estimatedBodyFatPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}estimated_body_fat_pct'],
      ),
    );
  }

  @override
  $BodyMeasurementsTable createAlias(String alias) {
    return $BodyMeasurementsTable(attachedDatabase, alias);
  }
}

class BodyMeasurement extends DataClass implements Insertable<BodyMeasurement> {
  final int id;

  /// Local ISO-8601 date string (`YYYY-MM-DD`).
  final String logDate;
  final double? waistCm;
  final double? neckCm;
  final double? hipCm;
  final double? estimatedBodyFatPct;
  const BodyMeasurement({
    required this.id,
    required this.logDate,
    this.waistCm,
    this.neckCm,
    this.hipCm,
    this.estimatedBodyFatPct,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['log_date'] = Variable<String>(logDate);
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || neckCm != null) {
      map['neck_cm'] = Variable<double>(neckCm);
    }
    if (!nullToAbsent || hipCm != null) {
      map['hip_cm'] = Variable<double>(hipCm);
    }
    if (!nullToAbsent || estimatedBodyFatPct != null) {
      map['estimated_body_fat_pct'] = Variable<double>(estimatedBodyFatPct);
    }
    return map;
  }

  BodyMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementsCompanion(
      id: Value(id),
      logDate: Value(logDate),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      neckCm: neckCm == null && nullToAbsent
          ? const Value.absent()
          : Value(neckCm),
      hipCm: hipCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipCm),
      estimatedBodyFatPct: estimatedBodyFatPct == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedBodyFatPct),
    );
  }

  factory BodyMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurement(
      id: serializer.fromJson<int>(json['id']),
      logDate: serializer.fromJson<String>(json['logDate']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      neckCm: serializer.fromJson<double?>(json['neckCm']),
      hipCm: serializer.fromJson<double?>(json['hipCm']),
      estimatedBodyFatPct: serializer.fromJson<double?>(
        json['estimatedBodyFatPct'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'logDate': serializer.toJson<String>(logDate),
      'waistCm': serializer.toJson<double?>(waistCm),
      'neckCm': serializer.toJson<double?>(neckCm),
      'hipCm': serializer.toJson<double?>(hipCm),
      'estimatedBodyFatPct': serializer.toJson<double?>(estimatedBodyFatPct),
    };
  }

  BodyMeasurement copyWith({
    int? id,
    String? logDate,
    Value<double?> waistCm = const Value.absent(),
    Value<double?> neckCm = const Value.absent(),
    Value<double?> hipCm = const Value.absent(),
    Value<double?> estimatedBodyFatPct = const Value.absent(),
  }) => BodyMeasurement(
    id: id ?? this.id,
    logDate: logDate ?? this.logDate,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    neckCm: neckCm.present ? neckCm.value : this.neckCm,
    hipCm: hipCm.present ? hipCm.value : this.hipCm,
    estimatedBodyFatPct: estimatedBodyFatPct.present
        ? estimatedBodyFatPct.value
        : this.estimatedBodyFatPct,
  );
  BodyMeasurement copyWithCompanion(BodyMeasurementsCompanion data) {
    return BodyMeasurement(
      id: data.id.present ? data.id.value : this.id,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      neckCm: data.neckCm.present ? data.neckCm.value : this.neckCm,
      hipCm: data.hipCm.present ? data.hipCm.value : this.hipCm,
      estimatedBodyFatPct: data.estimatedBodyFatPct.present
          ? data.estimatedBodyFatPct.value
          : this.estimatedBodyFatPct,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurement(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('waistCm: $waistCm, ')
          ..write('neckCm: $neckCm, ')
          ..write('hipCm: $hipCm, ')
          ..write('estimatedBodyFatPct: $estimatedBodyFatPct')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, logDate, waistCm, neckCm, hipCm, estimatedBodyFatPct);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurement &&
          other.id == this.id &&
          other.logDate == this.logDate &&
          other.waistCm == this.waistCm &&
          other.neckCm == this.neckCm &&
          other.hipCm == this.hipCm &&
          other.estimatedBodyFatPct == this.estimatedBodyFatPct);
}

class BodyMeasurementsCompanion extends UpdateCompanion<BodyMeasurement> {
  final Value<int> id;
  final Value<String> logDate;
  final Value<double?> waistCm;
  final Value<double?> neckCm;
  final Value<double?> hipCm;
  final Value<double?> estimatedBodyFatPct;
  const BodyMeasurementsCompanion({
    this.id = const Value.absent(),
    this.logDate = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.hipCm = const Value.absent(),
    this.estimatedBodyFatPct = const Value.absent(),
  });
  BodyMeasurementsCompanion.insert({
    this.id = const Value.absent(),
    required String logDate,
    this.waistCm = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.hipCm = const Value.absent(),
    this.estimatedBodyFatPct = const Value.absent(),
  }) : logDate = Value(logDate);
  static Insertable<BodyMeasurement> custom({
    Expression<int>? id,
    Expression<String>? logDate,
    Expression<double>? waistCm,
    Expression<double>? neckCm,
    Expression<double>? hipCm,
    Expression<double>? estimatedBodyFatPct,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logDate != null) 'log_date': logDate,
      if (waistCm != null) 'waist_cm': waistCm,
      if (neckCm != null) 'neck_cm': neckCm,
      if (hipCm != null) 'hip_cm': hipCm,
      if (estimatedBodyFatPct != null)
        'estimated_body_fat_pct': estimatedBodyFatPct,
    });
  }

  BodyMeasurementsCompanion copyWith({
    Value<int>? id,
    Value<String>? logDate,
    Value<double?>? waistCm,
    Value<double?>? neckCm,
    Value<double?>? hipCm,
    Value<double?>? estimatedBodyFatPct,
  }) {
    return BodyMeasurementsCompanion(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      waistCm: waistCm ?? this.waistCm,
      neckCm: neckCm ?? this.neckCm,
      hipCm: hipCm ?? this.hipCm,
      estimatedBodyFatPct: estimatedBodyFatPct ?? this.estimatedBodyFatPct,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (neckCm.present) {
      map['neck_cm'] = Variable<double>(neckCm.value);
    }
    if (hipCm.present) {
      map['hip_cm'] = Variable<double>(hipCm.value);
    }
    if (estimatedBodyFatPct.present) {
      map['estimated_body_fat_pct'] = Variable<double>(
        estimatedBodyFatPct.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('waistCm: $waistCm, ')
          ..write('neckCm: $neckCm, ')
          ..write('hipCm: $hipCm, ')
          ..write('estimatedBodyFatPct: $estimatedBodyFatPct')
          ..write(')'))
        .toString();
  }
}

class $SupplementsTable extends Supplements
    with TableInfo<$SupplementsTable, Supplement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseLabelMeta = const VerificationMeta(
    'doseLabel',
  );
  @override
  late final GeneratedColumn<String> doseLabel = GeneratedColumn<String>(
    'dose_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, doseLabel, isActive];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Supplement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dose_label')) {
      context.handle(
        _doseLabelMeta,
        doseLabel.isAcceptableOrUnknown(data['dose_label']!, _doseLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_doseLabelMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Supplement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supplement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      doseLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_label'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $SupplementsTable createAlias(String alias) {
    return $SupplementsTable(attachedDatabase, alias);
  }
}

class Supplement extends DataClass implements Insertable<Supplement> {
  final int id;
  final String name;
  final String doseLabel;
  final bool isActive;
  const Supplement({
    required this.id,
    required this.name,
    required this.doseLabel,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['dose_label'] = Variable<String>(doseLabel);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  SupplementsCompanion toCompanion(bool nullToAbsent) {
    return SupplementsCompanion(
      id: Value(id),
      name: Value(name),
      doseLabel: Value(doseLabel),
      isActive: Value(isActive),
    );
  }

  factory Supplement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supplement(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      doseLabel: serializer.fromJson<String>(json['doseLabel']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'doseLabel': serializer.toJson<String>(doseLabel),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  Supplement copyWith({
    int? id,
    String? name,
    String? doseLabel,
    bool? isActive,
  }) => Supplement(
    id: id ?? this.id,
    name: name ?? this.name,
    doseLabel: doseLabel ?? this.doseLabel,
    isActive: isActive ?? this.isActive,
  );
  Supplement copyWithCompanion(SupplementsCompanion data) {
    return Supplement(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      doseLabel: data.doseLabel.present ? data.doseLabel.value : this.doseLabel,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supplement(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('doseLabel: $doseLabel, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, doseLabel, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supplement &&
          other.id == this.id &&
          other.name == this.name &&
          other.doseLabel == this.doseLabel &&
          other.isActive == this.isActive);
}

class SupplementsCompanion extends UpdateCompanion<Supplement> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> doseLabel;
  final Value<bool> isActive;
  const SupplementsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.doseLabel = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  SupplementsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String doseLabel,
    this.isActive = const Value.absent(),
  }) : name = Value(name),
       doseLabel = Value(doseLabel);
  static Insertable<Supplement> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? doseLabel,
    Expression<bool>? isActive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (doseLabel != null) 'dose_label': doseLabel,
      if (isActive != null) 'is_active': isActive,
    });
  }

  SupplementsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? doseLabel,
    Value<bool>? isActive,
  }) {
    return SupplementsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      doseLabel: doseLabel ?? this.doseLabel,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (doseLabel.present) {
      map['dose_label'] = Variable<String>(doseLabel.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplementsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('doseLabel: $doseLabel, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $SupplementLogsTable extends SupplementLogs
    with TableInfo<$SupplementLogsTable, SupplementLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplementLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _supplementIdMeta = const VerificationMeta(
    'supplementId',
  );
  @override
  late final GeneratedColumn<int> supplementId = GeneratedColumn<int>(
    'supplement_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, supplementId, logDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplement_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplementLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('supplement_id')) {
      context.handle(
        _supplementIdMeta,
        supplementId.isAcceptableOrUnknown(
          data['supplement_id']!,
          _supplementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supplementIdMeta);
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplementLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplementLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      supplementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}supplement_id'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_date'],
      )!,
    );
  }

  @override
  $SupplementLogsTable createAlias(String alias) {
    return $SupplementLogsTable(attachedDatabase, alias);
  }
}

class SupplementLog extends DataClass implements Insertable<SupplementLog> {
  final int id;

  /// Foreign key referencing [Supplements.id] (enforced via table-level
  /// `ON DELETE CASCADE` constraint in [customConstraints]).
  final int supplementId;

  /// Local ISO-8601 date string (`YYYY-MM-DD`).
  final String logDate;
  const SupplementLog({
    required this.id,
    required this.supplementId,
    required this.logDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['supplement_id'] = Variable<int>(supplementId);
    map['log_date'] = Variable<String>(logDate);
    return map;
  }

  SupplementLogsCompanion toCompanion(bool nullToAbsent) {
    return SupplementLogsCompanion(
      id: Value(id),
      supplementId: Value(supplementId),
      logDate: Value(logDate),
    );
  }

  factory SupplementLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplementLog(
      id: serializer.fromJson<int>(json['id']),
      supplementId: serializer.fromJson<int>(json['supplementId']),
      logDate: serializer.fromJson<String>(json['logDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'supplementId': serializer.toJson<int>(supplementId),
      'logDate': serializer.toJson<String>(logDate),
    };
  }

  SupplementLog copyWith({int? id, int? supplementId, String? logDate}) =>
      SupplementLog(
        id: id ?? this.id,
        supplementId: supplementId ?? this.supplementId,
        logDate: logDate ?? this.logDate,
      );
  SupplementLog copyWithCompanion(SupplementLogsCompanion data) {
    return SupplementLog(
      id: data.id.present ? data.id.value : this.id,
      supplementId: data.supplementId.present
          ? data.supplementId.value
          : this.supplementId,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplementLog(')
          ..write('id: $id, ')
          ..write('supplementId: $supplementId, ')
          ..write('logDate: $logDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, supplementId, logDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplementLog &&
          other.id == this.id &&
          other.supplementId == this.supplementId &&
          other.logDate == this.logDate);
}

class SupplementLogsCompanion extends UpdateCompanion<SupplementLog> {
  final Value<int> id;
  final Value<int> supplementId;
  final Value<String> logDate;
  const SupplementLogsCompanion({
    this.id = const Value.absent(),
    this.supplementId = const Value.absent(),
    this.logDate = const Value.absent(),
  });
  SupplementLogsCompanion.insert({
    this.id = const Value.absent(),
    required int supplementId,
    required String logDate,
  }) : supplementId = Value(supplementId),
       logDate = Value(logDate);
  static Insertable<SupplementLog> custom({
    Expression<int>? id,
    Expression<int>? supplementId,
    Expression<String>? logDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supplementId != null) 'supplement_id': supplementId,
      if (logDate != null) 'log_date': logDate,
    });
  }

  SupplementLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? supplementId,
    Value<String>? logDate,
  }) {
    return SupplementLogsCompanion(
      id: id ?? this.id,
      supplementId: supplementId ?? this.supplementId,
      logDate: logDate ?? this.logDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (supplementId.present) {
      map['supplement_id'] = Variable<int>(supplementId.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplementLogsCompanion(')
          ..write('id: $id, ')
          ..write('supplementId: $supplementId, ')
          ..write('logDate: $logDate')
          ..write(')'))
        .toString();
  }
}

class $WorkoutLogsTable extends WorkoutLogs
    with TableInfo<$WorkoutLogsTable, WorkoutLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutTypeMeta = const VerificationMeta(
    'workoutType',
  );
  @override
  late final GeneratedColumn<String> workoutType = GeneratedColumn<String>(
    'workout_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeKgMeta = const VerificationMeta(
    'volumeKg',
  );
  @override
  late final GeneratedColumn<double> volumeKg = GeneratedColumn<double>(
    'volume_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedCaloriesMeta = const VerificationMeta(
    'estimatedCalories',
  );
  @override
  late final GeneratedColumn<double> estimatedCalories =
      GeneratedColumn<double>(
        'estimated_calories',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _readinessScoreMeta = const VerificationMeta(
    'readinessScore',
  );
  @override
  late final GeneratedColumn<int> readinessScore = GeneratedColumn<int>(
    'readiness_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('formlab'),
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    logDate,
    workoutType,
    durationMinutes,
    volumeKg,
    estimatedCalories,
    readinessScore,
    fingerprint,
    source,
    importedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('workout_type')) {
      context.handle(
        _workoutTypeMeta,
        workoutType.isAcceptableOrUnknown(
          data['workout_type']!,
          _workoutTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutTypeMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('volume_kg')) {
      context.handle(
        _volumeKgMeta,
        volumeKg.isAcceptableOrUnknown(data['volume_kg']!, _volumeKgMeta),
      );
    }
    if (data.containsKey('estimated_calories')) {
      context.handle(
        _estimatedCaloriesMeta,
        estimatedCalories.isAcceptableOrUnknown(
          data['estimated_calories']!,
          _estimatedCaloriesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estimatedCaloriesMeta);
    }
    if (data.containsKey('readiness_score')) {
      context.handle(
        _readinessScoreMeta,
        readinessScore.isAcceptableOrUnknown(
          data['readiness_score']!,
          _readinessScoreMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_date'],
      )!,
      workoutType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_type'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      volumeKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume_kg'],
      ),
      estimatedCalories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}estimated_calories'],
      )!,
      readinessScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}readiness_score'],
      ),
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
    );
  }

  @override
  $WorkoutLogsTable createAlias(String alias) {
    return $WorkoutLogsTable(attachedDatabase, alias);
  }
}

class WorkoutLog extends DataClass implements Insertable<WorkoutLog> {
  final int id;

  /// Local ISO-8601 date string (`YYYY-MM-DD`).
  final String logDate;

  /// Training modality (e.g. `fuerza`, `cardio`, `hipertrofia`).
  final String workoutType;

  /// Session duration in minutes.
  final int durationMinutes;

  /// Optional total lifted volume in kilograms.
  final double? volumeKg;

  /// Estimated energy expenditure in kilocalories.
  final double estimatedCalories;

  /// Optional readiness score (`0–100`).
  final int? readinessScore;

  /// Deterministic deduplication fingerprint preventing duplicate imports.
  final String fingerprint;

  /// Origin source identifier (`formlab`, `health_connect`, etc.).
  final String source;

  /// Timestamp when the summary was imported locally.
  final DateTime importedAt;
  const WorkoutLog({
    required this.id,
    required this.logDate,
    required this.workoutType,
    required this.durationMinutes,
    this.volumeKg,
    required this.estimatedCalories,
    this.readinessScore,
    required this.fingerprint,
    required this.source,
    required this.importedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['log_date'] = Variable<String>(logDate);
    map['workout_type'] = Variable<String>(workoutType);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    if (!nullToAbsent || volumeKg != null) {
      map['volume_kg'] = Variable<double>(volumeKg);
    }
    map['estimated_calories'] = Variable<double>(estimatedCalories);
    if (!nullToAbsent || readinessScore != null) {
      map['readiness_score'] = Variable<int>(readinessScore);
    }
    map['fingerprint'] = Variable<String>(fingerprint);
    map['source'] = Variable<String>(source);
    map['imported_at'] = Variable<DateTime>(importedAt);
    return map;
  }

  WorkoutLogsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutLogsCompanion(
      id: Value(id),
      logDate: Value(logDate),
      workoutType: Value(workoutType),
      durationMinutes: Value(durationMinutes),
      volumeKg: volumeKg == null && nullToAbsent
          ? const Value.absent()
          : Value(volumeKg),
      estimatedCalories: Value(estimatedCalories),
      readinessScore: readinessScore == null && nullToAbsent
          ? const Value.absent()
          : Value(readinessScore),
      fingerprint: Value(fingerprint),
      source: Value(source),
      importedAt: Value(importedAt),
    );
  }

  factory WorkoutLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutLog(
      id: serializer.fromJson<int>(json['id']),
      logDate: serializer.fromJson<String>(json['logDate']),
      workoutType: serializer.fromJson<String>(json['workoutType']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      volumeKg: serializer.fromJson<double?>(json['volumeKg']),
      estimatedCalories: serializer.fromJson<double>(json['estimatedCalories']),
      readinessScore: serializer.fromJson<int?>(json['readinessScore']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      source: serializer.fromJson<String>(json['source']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'logDate': serializer.toJson<String>(logDate),
      'workoutType': serializer.toJson<String>(workoutType),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'volumeKg': serializer.toJson<double?>(volumeKg),
      'estimatedCalories': serializer.toJson<double>(estimatedCalories),
      'readinessScore': serializer.toJson<int?>(readinessScore),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'source': serializer.toJson<String>(source),
      'importedAt': serializer.toJson<DateTime>(importedAt),
    };
  }

  WorkoutLog copyWith({
    int? id,
    String? logDate,
    String? workoutType,
    int? durationMinutes,
    Value<double?> volumeKg = const Value.absent(),
    double? estimatedCalories,
    Value<int?> readinessScore = const Value.absent(),
    String? fingerprint,
    String? source,
    DateTime? importedAt,
  }) => WorkoutLog(
    id: id ?? this.id,
    logDate: logDate ?? this.logDate,
    workoutType: workoutType ?? this.workoutType,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    volumeKg: volumeKg.present ? volumeKg.value : this.volumeKg,
    estimatedCalories: estimatedCalories ?? this.estimatedCalories,
    readinessScore: readinessScore.present
        ? readinessScore.value
        : this.readinessScore,
    fingerprint: fingerprint ?? this.fingerprint,
    source: source ?? this.source,
    importedAt: importedAt ?? this.importedAt,
  );
  WorkoutLog copyWithCompanion(WorkoutLogsCompanion data) {
    return WorkoutLog(
      id: data.id.present ? data.id.value : this.id,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      workoutType: data.workoutType.present
          ? data.workoutType.value
          : this.workoutType,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      volumeKg: data.volumeKg.present ? data.volumeKg.value : this.volumeKg,
      estimatedCalories: data.estimatedCalories.present
          ? data.estimatedCalories.value
          : this.estimatedCalories,
      readinessScore: data.readinessScore.present
          ? data.readinessScore.value
          : this.readinessScore,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      source: data.source.present ? data.source.value : this.source,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutLog(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('workoutType: $workoutType, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('volumeKg: $volumeKg, ')
          ..write('estimatedCalories: $estimatedCalories, ')
          ..write('readinessScore: $readinessScore, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('source: $source, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    logDate,
    workoutType,
    durationMinutes,
    volumeKg,
    estimatedCalories,
    readinessScore,
    fingerprint,
    source,
    importedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutLog &&
          other.id == this.id &&
          other.logDate == this.logDate &&
          other.workoutType == this.workoutType &&
          other.durationMinutes == this.durationMinutes &&
          other.volumeKg == this.volumeKg &&
          other.estimatedCalories == this.estimatedCalories &&
          other.readinessScore == this.readinessScore &&
          other.fingerprint == this.fingerprint &&
          other.source == this.source &&
          other.importedAt == this.importedAt);
}

class WorkoutLogsCompanion extends UpdateCompanion<WorkoutLog> {
  final Value<int> id;
  final Value<String> logDate;
  final Value<String> workoutType;
  final Value<int> durationMinutes;
  final Value<double?> volumeKg;
  final Value<double> estimatedCalories;
  final Value<int?> readinessScore;
  final Value<String> fingerprint;
  final Value<String> source;
  final Value<DateTime> importedAt;
  const WorkoutLogsCompanion({
    this.id = const Value.absent(),
    this.logDate = const Value.absent(),
    this.workoutType = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.volumeKg = const Value.absent(),
    this.estimatedCalories = const Value.absent(),
    this.readinessScore = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.source = const Value.absent(),
    this.importedAt = const Value.absent(),
  });
  WorkoutLogsCompanion.insert({
    this.id = const Value.absent(),
    required String logDate,
    required String workoutType,
    required int durationMinutes,
    this.volumeKg = const Value.absent(),
    required double estimatedCalories,
    this.readinessScore = const Value.absent(),
    required String fingerprint,
    this.source = const Value.absent(),
    this.importedAt = const Value.absent(),
  }) : logDate = Value(logDate),
       workoutType = Value(workoutType),
       durationMinutes = Value(durationMinutes),
       estimatedCalories = Value(estimatedCalories),
       fingerprint = Value(fingerprint);
  static Insertable<WorkoutLog> custom({
    Expression<int>? id,
    Expression<String>? logDate,
    Expression<String>? workoutType,
    Expression<int>? durationMinutes,
    Expression<double>? volumeKg,
    Expression<double>? estimatedCalories,
    Expression<int>? readinessScore,
    Expression<String>? fingerprint,
    Expression<String>? source,
    Expression<DateTime>? importedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logDate != null) 'log_date': logDate,
      if (workoutType != null) 'workout_type': workoutType,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (volumeKg != null) 'volume_kg': volumeKg,
      if (estimatedCalories != null) 'estimated_calories': estimatedCalories,
      if (readinessScore != null) 'readiness_score': readinessScore,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (source != null) 'source': source,
      if (importedAt != null) 'imported_at': importedAt,
    });
  }

  WorkoutLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? logDate,
    Value<String>? workoutType,
    Value<int>? durationMinutes,
    Value<double?>? volumeKg,
    Value<double>? estimatedCalories,
    Value<int?>? readinessScore,
    Value<String>? fingerprint,
    Value<String>? source,
    Value<DateTime>? importedAt,
  }) {
    return WorkoutLogsCompanion(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      workoutType: workoutType ?? this.workoutType,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      volumeKg: volumeKg ?? this.volumeKg,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      readinessScore: readinessScore ?? this.readinessScore,
      fingerprint: fingerprint ?? this.fingerprint,
      source: source ?? this.source,
      importedAt: importedAt ?? this.importedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    if (workoutType.present) {
      map['workout_type'] = Variable<String>(workoutType.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (volumeKg.present) {
      map['volume_kg'] = Variable<double>(volumeKg.value);
    }
    if (estimatedCalories.present) {
      map['estimated_calories'] = Variable<double>(estimatedCalories.value);
    }
    if (readinessScore.present) {
      map['readiness_score'] = Variable<int>(readinessScore.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutLogsCompanion(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('workoutType: $workoutType, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('volumeKg: $volumeKg, ')
          ..write('estimatedCalories: $estimatedCalories, ')
          ..write('readinessScore: $readinessScore, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('source: $source, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }
}

class $MealGoalsTable extends MealGoals
    with TableInfo<$MealGoalsTable, MealGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetCaloriesMeta = const VerificationMeta(
    'targetCalories',
  );
  @override
  late final GeneratedColumn<double> targetCalories = GeneratedColumn<double>(
    'target_calories',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minProteinGramsMeta = const VerificationMeta(
    'minProteinGrams',
  );
  @override
  late final GeneratedColumn<double> minProteinGrams = GeneratedColumn<double>(
    'min_protein_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    mealType,
    targetCalories,
    minProteinGrams,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mealTypeMeta);
    }
    if (data.containsKey('target_calories')) {
      context.handle(
        _targetCaloriesMeta,
        targetCalories.isAcceptableOrUnknown(
          data['target_calories']!,
          _targetCaloriesMeta,
        ),
      );
    }
    if (data.containsKey('min_protein_grams')) {
      context.handle(
        _minProteinGramsMeta,
        minProteinGrams.isAcceptableOrUnknown(
          data['min_protein_grams']!,
          _minProteinGramsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mealType};
  @override
  MealGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealGoal(
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      targetCalories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_calories'],
      ),
      minProteinGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_protein_grams'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MealGoalsTable createAlias(String alias) {
    return $MealGoalsTable(attachedDatabase, alias);
  }
}

class MealGoal extends DataClass implements Insertable<MealGoal> {
  /// Meal slot identifier (`breakfast`, `lunch`, `dinner`, `snack`).
  final String mealType;

  /// Optional calorie ceiling/target for this meal in kcal.
  final double? targetCalories;

  /// Optional minimum protein target for this meal in grams.
  final double? minProteinGrams;

  /// Last update timestamp.
  final DateTime updatedAt;
  const MealGoal({
    required this.mealType,
    this.targetCalories,
    this.minProteinGrams,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['meal_type'] = Variable<String>(mealType);
    if (!nullToAbsent || targetCalories != null) {
      map['target_calories'] = Variable<double>(targetCalories);
    }
    if (!nullToAbsent || minProteinGrams != null) {
      map['min_protein_grams'] = Variable<double>(minProteinGrams);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MealGoalsCompanion toCompanion(bool nullToAbsent) {
    return MealGoalsCompanion(
      mealType: Value(mealType),
      targetCalories: targetCalories == null && nullToAbsent
          ? const Value.absent()
          : Value(targetCalories),
      minProteinGrams: minProteinGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(minProteinGrams),
      updatedAt: Value(updatedAt),
    );
  }

  factory MealGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealGoal(
      mealType: serializer.fromJson<String>(json['mealType']),
      targetCalories: serializer.fromJson<double?>(json['targetCalories']),
      minProteinGrams: serializer.fromJson<double?>(json['minProteinGrams']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mealType': serializer.toJson<String>(mealType),
      'targetCalories': serializer.toJson<double?>(targetCalories),
      'minProteinGrams': serializer.toJson<double?>(minProteinGrams),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MealGoal copyWith({
    String? mealType,
    Value<double?> targetCalories = const Value.absent(),
    Value<double?> minProteinGrams = const Value.absent(),
    DateTime? updatedAt,
  }) => MealGoal(
    mealType: mealType ?? this.mealType,
    targetCalories: targetCalories.present
        ? targetCalories.value
        : this.targetCalories,
    minProteinGrams: minProteinGrams.present
        ? minProteinGrams.value
        : this.minProteinGrams,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MealGoal copyWithCompanion(MealGoalsCompanion data) {
    return MealGoal(
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      targetCalories: data.targetCalories.present
          ? data.targetCalories.value
          : this.targetCalories,
      minProteinGrams: data.minProteinGrams.present
          ? data.minProteinGrams.value
          : this.minProteinGrams,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealGoal(')
          ..write('mealType: $mealType, ')
          ..write('targetCalories: $targetCalories, ')
          ..write('minProteinGrams: $minProteinGrams, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(mealType, targetCalories, minProteinGrams, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealGoal &&
          other.mealType == this.mealType &&
          other.targetCalories == this.targetCalories &&
          other.minProteinGrams == this.minProteinGrams &&
          other.updatedAt == this.updatedAt);
}

class MealGoalsCompanion extends UpdateCompanion<MealGoal> {
  final Value<String> mealType;
  final Value<double?> targetCalories;
  final Value<double?> minProteinGrams;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MealGoalsCompanion({
    this.mealType = const Value.absent(),
    this.targetCalories = const Value.absent(),
    this.minProteinGrams = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealGoalsCompanion.insert({
    required String mealType,
    this.targetCalories = const Value.absent(),
    this.minProteinGrams = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mealType = Value(mealType);
  static Insertable<MealGoal> custom({
    Expression<String>? mealType,
    Expression<double>? targetCalories,
    Expression<double>? minProteinGrams,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mealType != null) 'meal_type': mealType,
      if (targetCalories != null) 'target_calories': targetCalories,
      if (minProteinGrams != null) 'min_protein_grams': minProteinGrams,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealGoalsCompanion copyWith({
    Value<String>? mealType,
    Value<double?>? targetCalories,
    Value<double?>? minProteinGrams,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MealGoalsCompanion(
      mealType: mealType ?? this.mealType,
      targetCalories: targetCalories ?? this.targetCalories,
      minProteinGrams: minProteinGrams ?? this.minProteinGrams,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (targetCalories.present) {
      map['target_calories'] = Variable<double>(targetCalories.value);
    }
    if (minProteinGrams.present) {
      map['min_protein_grams'] = Variable<double>(minProteinGrams.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealGoalsCompanion(')
          ..write('mealType: $mealType, ')
          ..write('targetCalories: $targetCalories, ')
          ..write('minProteinGrams: $minProteinGrams, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BiomarkersTable extends Biomarkers
    with TableInfo<$BiomarkersTable, Biomarker> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BiomarkersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMinMeta = const VerificationMeta(
    'referenceMin',
  );
  @override
  late final GeneratedColumn<double> referenceMin = GeneratedColumn<double>(
    'reference_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMaxMeta = const VerificationMeta(
    'referenceMax',
  );
  @override
  late final GeneratedColumn<double> referenceMax = GeneratedColumn<double>(
    'reference_max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _measuredAtMeta = const VerificationMeta(
    'measuredAt',
  );
  @override
  late final GeneratedColumn<String> measuredAt = GeneratedColumn<String>(
    'measured_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    name,
    value,
    unit,
    referenceMin,
    referenceMax,
    measuredAt,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'biomarkers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Biomarker> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('reference_min')) {
      context.handle(
        _referenceMinMeta,
        referenceMin.isAcceptableOrUnknown(
          data['reference_min']!,
          _referenceMinMeta,
        ),
      );
    }
    if (data.containsKey('reference_max')) {
      context.handle(
        _referenceMaxMeta,
        referenceMax.isAcceptableOrUnknown(
          data['reference_max']!,
          _referenceMaxMeta,
        ),
      );
    }
    if (data.containsKey('measured_at')) {
      context.handle(
        _measuredAtMeta,
        measuredAt.isAcceptableOrUnknown(data['measured_at']!, _measuredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Biomarker map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Biomarker(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      referenceMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reference_min'],
      ),
      referenceMax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reference_max'],
      ),
      measuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measured_at'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BiomarkersTable createAlias(String alias) {
    return $BiomarkersTable(attachedDatabase, alias);
  }
}

class Biomarker extends DataClass implements Insertable<Biomarker> {
  final int id;

  /// Canonical preset key (e.g. `'fasting_glucose'`, `'hba1c'`, `'ldl'`,
  /// `'hdl'`, `'total_cholesterol'`, `'triglycerides'`, `'vitamin_d'`,
  /// `'ferritin'`, or `'custom'`).
  final String type;

  /// Human-readable display label (preset label or custom lab marker name).
  final String name;
  final double value;
  final String unit;

  /// Optional lower bound of the reference range (inclusive).
  final double? referenceMin;

  /// Optional upper bound of the reference range (inclusive).
  final double? referenceMax;

  /// Local ISO-8601 date (`YYYY-MM-DD`) when the lab test was taken.
  final String measuredAt;
  final String? notes;
  final DateTime createdAt;
  const Biomarker({
    required this.id,
    required this.type,
    required this.name,
    required this.value,
    required this.unit,
    this.referenceMin,
    this.referenceMax,
    required this.measuredAt,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['name'] = Variable<String>(name);
    map['value'] = Variable<double>(value);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || referenceMin != null) {
      map['reference_min'] = Variable<double>(referenceMin);
    }
    if (!nullToAbsent || referenceMax != null) {
      map['reference_max'] = Variable<double>(referenceMax);
    }
    map['measured_at'] = Variable<String>(measuredAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BiomarkersCompanion toCompanion(bool nullToAbsent) {
    return BiomarkersCompanion(
      id: Value(id),
      type: Value(type),
      name: Value(name),
      value: Value(value),
      unit: Value(unit),
      referenceMin: referenceMin == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceMin),
      referenceMax: referenceMax == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceMax),
      measuredAt: Value(measuredAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Biomarker.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Biomarker(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String>(json['unit']),
      referenceMin: serializer.fromJson<double?>(json['referenceMin']),
      referenceMax: serializer.fromJson<double?>(json['referenceMax']),
      measuredAt: serializer.fromJson<String>(json['measuredAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String>(unit),
      'referenceMin': serializer.toJson<double?>(referenceMin),
      'referenceMax': serializer.toJson<double?>(referenceMax),
      'measuredAt': serializer.toJson<String>(measuredAt),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Biomarker copyWith({
    int? id,
    String? type,
    String? name,
    double? value,
    String? unit,
    Value<double?> referenceMin = const Value.absent(),
    Value<double?> referenceMax = const Value.absent(),
    String? measuredAt,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => Biomarker(
    id: id ?? this.id,
    type: type ?? this.type,
    name: name ?? this.name,
    value: value ?? this.value,
    unit: unit ?? this.unit,
    referenceMin: referenceMin.present ? referenceMin.value : this.referenceMin,
    referenceMax: referenceMax.present ? referenceMax.value : this.referenceMax,
    measuredAt: measuredAt ?? this.measuredAt,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  Biomarker copyWithCompanion(BiomarkersCompanion data) {
    return Biomarker(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
      referenceMin: data.referenceMin.present
          ? data.referenceMin.value
          : this.referenceMin,
      referenceMax: data.referenceMax.present
          ? data.referenceMax.value
          : this.referenceMax,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Biomarker(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('referenceMin: $referenceMin, ')
          ..write('referenceMax: $referenceMax, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    name,
    value,
    unit,
    referenceMin,
    referenceMax,
    measuredAt,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Biomarker &&
          other.id == this.id &&
          other.type == this.type &&
          other.name == this.name &&
          other.value == this.value &&
          other.unit == this.unit &&
          other.referenceMin == this.referenceMin &&
          other.referenceMax == this.referenceMax &&
          other.measuredAt == this.measuredAt &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class BiomarkersCompanion extends UpdateCompanion<Biomarker> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> name;
  final Value<double> value;
  final Value<String> unit;
  final Value<double?> referenceMin;
  final Value<double?> referenceMax;
  final Value<String> measuredAt;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const BiomarkersCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
    this.referenceMin = const Value.absent(),
    this.referenceMax = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BiomarkersCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String name,
    required double value,
    required String unit,
    this.referenceMin = const Value.absent(),
    this.referenceMax = const Value.absent(),
    required String measuredAt,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : type = Value(type),
       name = Value(name),
       value = Value(value),
       unit = Value(unit),
       measuredAt = Value(measuredAt);
  static Insertable<Biomarker> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? name,
    Expression<double>? value,
    Expression<String>? unit,
    Expression<double>? referenceMin,
    Expression<double>? referenceMax,
    Expression<String>? measuredAt,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
      if (referenceMin != null) 'reference_min': referenceMin,
      if (referenceMax != null) 'reference_max': referenceMax,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BiomarkersCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? name,
    Value<double>? value,
    Value<String>? unit,
    Value<double?>? referenceMin,
    Value<double?>? referenceMax,
    Value<String>? measuredAt,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return BiomarkersCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      referenceMin: referenceMin ?? this.referenceMin,
      referenceMax: referenceMax ?? this.referenceMax,
      measuredAt: measuredAt ?? this.measuredAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (referenceMin.present) {
      map['reference_min'] = Variable<double>(referenceMin.value);
    }
    if (referenceMax.present) {
      map['reference_max'] = Variable<double>(referenceMax.value);
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<String>(measuredAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BiomarkersCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('referenceMin: $referenceMin, ')
          ..write('referenceMax: $referenceMax, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $FoodsTable foods = $FoodsTable(this);
  late final $FoodUnitsTable foodUnits = $FoodUnitsTable(this);
  late final $DailyLogsTable dailyLogs = $DailyLogsTable(this);
  late final $WeightLogsTable weightLogs = $WeightLogsTable(this);
  late final $WaterLogsTable waterLogs = $WaterLogsTable(this);
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $RecipeItemsTable recipeItems = $RecipeItemsTable(this);
  late final $BodyMeasurementsTable bodyMeasurements = $BodyMeasurementsTable(
    this,
  );
  late final $SupplementsTable supplements = $SupplementsTable(this);
  late final $SupplementLogsTable supplementLogs = $SupplementLogsTable(this);
  late final $WorkoutLogsTable workoutLogs = $WorkoutLogsTable(this);
  late final $MealGoalsTable mealGoals = $MealGoalsTable(this);
  late final $BiomarkersTable biomarkers = $BiomarkersTable(this);
  late final UserProfileDao userProfileDao = UserProfileDao(
    this as AppDatabase,
  );
  late final FoodDao foodDao = FoodDao(this as AppDatabase);
  late final DailyLogDao dailyLogDao = DailyLogDao(this as AppDatabase);
  late final WeightLogDao weightLogDao = WeightLogDao(this as AppDatabase);
  late final WaterLogDao waterLogDao = WaterLogDao(this as AppDatabase);
  late final RecipeDao recipeDao = RecipeDao(this as AppDatabase);
  late final BodyMeasurementDao bodyMeasurementDao = BodyMeasurementDao(
    this as AppDatabase,
  );
  late final SupplementDao supplementDao = SupplementDao(this as AppDatabase);
  late final WorkoutLogDao workoutLogDao = WorkoutLogDao(this as AppDatabase);
  late final MealGoalDao mealGoalDao = MealGoalDao(this as AppDatabase);
  late final BiomarkerDao biomarkerDao = BiomarkerDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    foods,
    foodUnits,
    dailyLogs,
    weightLogs,
    waterLogs,
    recipes,
    recipeItems,
    bodyMeasurements,
    supplements,
    supplementLogs,
    workoutLogs,
    mealGoals,
    biomarkers,
  ];
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      required int age,
      required String sex,
      required double heightCm,
      required double currentWeightKg,
      required double targetWeightKg,
      required String activityLevel,
      required String goal,
      required double dailyCalories,
      required double proteinGrams,
      required double carbsGrams,
      required double fatsGrams,
      Value<int> dailyWaterGoalMl,
      Value<double> dailySodiumLimitMg,
      Value<String> trainingDaysMask,
      Value<double> trainingDayCalorieBonus,
      Value<double> trainingDayCarbBonusGrams,
      Value<String?> lastCoachingCheckDate,
      Value<double> adaptiveCalorieAdjustment,
      Value<DateTime> updatedAt,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      Value<int> age,
      Value<String> sex,
      Value<double> heightCm,
      Value<double> currentWeightKg,
      Value<double> targetWeightKg,
      Value<String> activityLevel,
      Value<String> goal,
      Value<double> dailyCalories,
      Value<double> proteinGrams,
      Value<double> carbsGrams,
      Value<double> fatsGrams,
      Value<int> dailyWaterGoalMl,
      Value<double> dailySodiumLimitMg,
      Value<String> trainingDaysMask,
      Value<double> trainingDayCalorieBonus,
      Value<double> trainingDayCarbBonusGrams,
      Value<String?> lastCoachingCheckDate,
      Value<double> adaptiveCalorieAdjustment,
      Value<DateTime> updatedAt,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentWeightKg => $composableBuilder(
    column: $table.currentWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyCalories => $composableBuilder(
    column: $table.dailyCalories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinGrams => $composableBuilder(
    column: $table.proteinGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsGrams => $composableBuilder(
    column: $table.carbsGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatsGrams => $composableBuilder(
    column: $table.fatsGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyWaterGoalMl => $composableBuilder(
    column: $table.dailyWaterGoalMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailySodiumLimitMg => $composableBuilder(
    column: $table.dailySodiumLimitMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainingDaysMask => $composableBuilder(
    column: $table.trainingDaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trainingDayCalorieBonus => $composableBuilder(
    column: $table.trainingDayCalorieBonus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trainingDayCarbBonusGrams => $composableBuilder(
    column: $table.trainingDayCarbBonusGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCoachingCheckDate => $composableBuilder(
    column: $table.lastCoachingCheckDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get adaptiveCalorieAdjustment => $composableBuilder(
    column: $table.adaptiveCalorieAdjustment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentWeightKg => $composableBuilder(
    column: $table.currentWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyCalories => $composableBuilder(
    column: $table.dailyCalories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinGrams => $composableBuilder(
    column: $table.proteinGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsGrams => $composableBuilder(
    column: $table.carbsGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatsGrams => $composableBuilder(
    column: $table.fatsGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyWaterGoalMl => $composableBuilder(
    column: $table.dailyWaterGoalMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailySodiumLimitMg => $composableBuilder(
    column: $table.dailySodiumLimitMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainingDaysMask => $composableBuilder(
    column: $table.trainingDaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trainingDayCalorieBonus => $composableBuilder(
    column: $table.trainingDayCalorieBonus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trainingDayCarbBonusGrams => $composableBuilder(
    column: $table.trainingDayCarbBonusGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCoachingCheckDate => $composableBuilder(
    column: $table.lastCoachingCheckDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get adaptiveCalorieAdjustment => $composableBuilder(
    column: $table.adaptiveCalorieAdjustment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get currentWeightKg => $composableBuilder(
    column: $table.currentWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<double> get dailyCalories => $composableBuilder(
    column: $table.dailyCalories,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinGrams => $composableBuilder(
    column: $table.proteinGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get carbsGrams => $composableBuilder(
    column: $table.carbsGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fatsGrams =>
      $composableBuilder(column: $table.fatsGrams, builder: (column) => column);

  GeneratedColumn<int> get dailyWaterGoalMl => $composableBuilder(
    column: $table.dailyWaterGoalMl,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dailySodiumLimitMg => $composableBuilder(
    column: $table.dailySodiumLimitMg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trainingDaysMask => $composableBuilder(
    column: $table.trainingDaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<double> get trainingDayCalorieBonus => $composableBuilder(
    column: $table.trainingDayCalorieBonus,
    builder: (column) => column,
  );

  GeneratedColumn<double> get trainingDayCarbBonusGrams => $composableBuilder(
    column: $table.trainingDayCarbBonusGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCoachingCheckDate => $composableBuilder(
    column: $table.lastCoachingCheckDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get adaptiveCalorieAdjustment => $composableBuilder(
    column: $table.adaptiveCalorieAdjustment,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfile,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfile,
            BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
          ),
          UserProfile,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<double> heightCm = const Value.absent(),
                Value<double> currentWeightKg = const Value.absent(),
                Value<double> targetWeightKg = const Value.absent(),
                Value<String> activityLevel = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<double> dailyCalories = const Value.absent(),
                Value<double> proteinGrams = const Value.absent(),
                Value<double> carbsGrams = const Value.absent(),
                Value<double> fatsGrams = const Value.absent(),
                Value<int> dailyWaterGoalMl = const Value.absent(),
                Value<double> dailySodiumLimitMg = const Value.absent(),
                Value<String> trainingDaysMask = const Value.absent(),
                Value<double> trainingDayCalorieBonus = const Value.absent(),
                Value<double> trainingDayCarbBonusGrams = const Value.absent(),
                Value<String?> lastCoachingCheckDate = const Value.absent(),
                Value<double> adaptiveCalorieAdjustment = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                age: age,
                sex: sex,
                heightCm: heightCm,
                currentWeightKg: currentWeightKg,
                targetWeightKg: targetWeightKg,
                activityLevel: activityLevel,
                goal: goal,
                dailyCalories: dailyCalories,
                proteinGrams: proteinGrams,
                carbsGrams: carbsGrams,
                fatsGrams: fatsGrams,
                dailyWaterGoalMl: dailyWaterGoalMl,
                dailySodiumLimitMg: dailySodiumLimitMg,
                trainingDaysMask: trainingDaysMask,
                trainingDayCalorieBonus: trainingDayCalorieBonus,
                trainingDayCarbBonusGrams: trainingDayCarbBonusGrams,
                lastCoachingCheckDate: lastCoachingCheckDate,
                adaptiveCalorieAdjustment: adaptiveCalorieAdjustment,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int age,
                required String sex,
                required double heightCm,
                required double currentWeightKg,
                required double targetWeightKg,
                required String activityLevel,
                required String goal,
                required double dailyCalories,
                required double proteinGrams,
                required double carbsGrams,
                required double fatsGrams,
                Value<int> dailyWaterGoalMl = const Value.absent(),
                Value<double> dailySodiumLimitMg = const Value.absent(),
                Value<String> trainingDaysMask = const Value.absent(),
                Value<double> trainingDayCalorieBonus = const Value.absent(),
                Value<double> trainingDayCarbBonusGrams = const Value.absent(),
                Value<String?> lastCoachingCheckDate = const Value.absent(),
                Value<double> adaptiveCalorieAdjustment = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                age: age,
                sex: sex,
                heightCm: heightCm,
                currentWeightKg: currentWeightKg,
                targetWeightKg: targetWeightKg,
                activityLevel: activityLevel,
                goal: goal,
                dailyCalories: dailyCalories,
                proteinGrams: proteinGrams,
                carbsGrams: carbsGrams,
                fatsGrams: fatsGrams,
                dailyWaterGoalMl: dailyWaterGoalMl,
                dailySodiumLimitMg: dailySodiumLimitMg,
                trainingDaysMask: trainingDaysMask,
                trainingDayCalorieBonus: trainingDayCalorieBonus,
                trainingDayCarbBonusGrams: trainingDayCarbBonusGrams,
                lastCoachingCheckDate: lastCoachingCheckDate,
                adaptiveCalorieAdjustment: adaptiveCalorieAdjustment,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfile,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfile,
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
      ),
      UserProfile,
      PrefetchHooks Function()
    >;
typedef $$FoodsTableCreateCompanionBuilder =
    FoodsCompanion Function({
      Value<int> id,
      required String nameEn,
      required String nameEs,
      Value<String?> brand,
      required String category,
      Value<String?> barcode,
      required double caloriesPer100g,
      required double proteinPer100g,
      required double carbsPer100g,
      required double fatsPer100g,
      Value<double?> fiberPer100g,
      Value<double?> sodiumMgPer100g,
      Value<double?> sugarPer100g,
      Value<double?> saturatedFatPer100g,
      Value<double?> transFatGrams,
      Value<double?> cholesterolMg,
      Value<double?> addedSugarGrams,
      Value<double?> vitaminDMcg,
      Value<double?> calciumMg,
      Value<double?> ironMg,
      Value<double?> potassiumMg,
      Value<double?> vitaminB12Mcg,
      Value<double?> magnesiumMg,
      Value<double?> zincMg,
      Value<double?> omega3Grams,
      Value<double> rawToCookedRatio,
      Value<String?> source,
      Value<bool> isCustom,
    });
typedef $$FoodsTableUpdateCompanionBuilder =
    FoodsCompanion Function({
      Value<int> id,
      Value<String> nameEn,
      Value<String> nameEs,
      Value<String?> brand,
      Value<String> category,
      Value<String?> barcode,
      Value<double> caloriesPer100g,
      Value<double> proteinPer100g,
      Value<double> carbsPer100g,
      Value<double> fatsPer100g,
      Value<double?> fiberPer100g,
      Value<double?> sodiumMgPer100g,
      Value<double?> sugarPer100g,
      Value<double?> saturatedFatPer100g,
      Value<double?> transFatGrams,
      Value<double?> cholesterolMg,
      Value<double?> addedSugarGrams,
      Value<double?> vitaminDMcg,
      Value<double?> calciumMg,
      Value<double?> ironMg,
      Value<double?> potassiumMg,
      Value<double?> vitaminB12Mcg,
      Value<double?> magnesiumMg,
      Value<double?> zincMg,
      Value<double?> omega3Grams,
      Value<double> rawToCookedRatio,
      Value<String?> source,
      Value<bool> isCustom,
    });

class $$FoodsTableFilterComposer extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesPer100g => $composableBuilder(
    column: $table.caloriesPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinPer100g => $composableBuilder(
    column: $table.proteinPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsPer100g => $composableBuilder(
    column: $table.carbsPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatsPer100g => $composableBuilder(
    column: $table.fatsPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberPer100g => $composableBuilder(
    column: $table.fiberPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMgPer100g => $composableBuilder(
    column: $table.sodiumMgPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugarPer100g => $composableBuilder(
    column: $table.sugarPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saturatedFatPer100g => $composableBuilder(
    column: $table.saturatedFatPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get transFatGrams => $composableBuilder(
    column: $table.transFatGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get addedSugarGrams => $composableBuilder(
    column: $table.addedSugarGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminDMcg => $composableBuilder(
    column: $table.vitaminDMcg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB12Mcg => $composableBuilder(
    column: $table.vitaminB12Mcg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get zincMg => $composableBuilder(
    column: $table.zincMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get omega3Grams => $composableBuilder(
    column: $table.omega3Grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rawToCookedRatio => $composableBuilder(
    column: $table.rawToCookedRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesPer100g => $composableBuilder(
    column: $table.caloriesPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinPer100g => $composableBuilder(
    column: $table.proteinPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsPer100g => $composableBuilder(
    column: $table.carbsPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatsPer100g => $composableBuilder(
    column: $table.fatsPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberPer100g => $composableBuilder(
    column: $table.fiberPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMgPer100g => $composableBuilder(
    column: $table.sodiumMgPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugarPer100g => $composableBuilder(
    column: $table.sugarPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saturatedFatPer100g => $composableBuilder(
    column: $table.saturatedFatPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get transFatGrams => $composableBuilder(
    column: $table.transFatGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get addedSugarGrams => $composableBuilder(
    column: $table.addedSugarGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminDMcg => $composableBuilder(
    column: $table.vitaminDMcg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB12Mcg => $composableBuilder(
    column: $table.vitaminB12Mcg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get zincMg => $composableBuilder(
    column: $table.zincMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get omega3Grams => $composableBuilder(
    column: $table.omega3Grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rawToCookedRatio => $composableBuilder(
    column: $table.rawToCookedRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameEs =>
      $composableBuilder(column: $table.nameEs, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get caloriesPer100g => $composableBuilder(
    column: $table.caloriesPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinPer100g => $composableBuilder(
    column: $table.proteinPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get carbsPer100g => $composableBuilder(
    column: $table.carbsPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fatsPer100g => $composableBuilder(
    column: $table.fatsPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fiberPer100g => $composableBuilder(
    column: $table.fiberPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sodiumMgPer100g => $composableBuilder(
    column: $table.sodiumMgPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sugarPer100g => $composableBuilder(
    column: $table.sugarPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saturatedFatPer100g => $composableBuilder(
    column: $table.saturatedFatPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get transFatGrams => $composableBuilder(
    column: $table.transFatGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get addedSugarGrams => $composableBuilder(
    column: $table.addedSugarGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminDMcg => $composableBuilder(
    column: $table.vitaminDMcg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calciumMg =>
      $composableBuilder(column: $table.calciumMg, builder: (column) => column);

  GeneratedColumn<double> get ironMg =>
      $composableBuilder(column: $table.ironMg, builder: (column) => column);

  GeneratedColumn<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB12Mcg => $composableBuilder(
    column: $table.vitaminB12Mcg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get zincMg =>
      $composableBuilder(column: $table.zincMg, builder: (column) => column);

  GeneratedColumn<double> get omega3Grams => $composableBuilder(
    column: $table.omega3Grams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rawToCookedRatio => $composableBuilder(
    column: $table.rawToCookedRatio,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);
}

class $$FoodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodsTable,
          Food,
          $$FoodsTableFilterComposer,
          $$FoodsTableOrderingComposer,
          $$FoodsTableAnnotationComposer,
          $$FoodsTableCreateCompanionBuilder,
          $$FoodsTableUpdateCompanionBuilder,
          (Food, BaseReferences<_$AppDatabase, $FoodsTable, Food>),
          Food,
          PrefetchHooks Function()
        > {
  $$FoodsTableTableManager(_$AppDatabase db, $FoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameEs = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<double> caloriesPer100g = const Value.absent(),
                Value<double> proteinPer100g = const Value.absent(),
                Value<double> carbsPer100g = const Value.absent(),
                Value<double> fatsPer100g = const Value.absent(),
                Value<double?> fiberPer100g = const Value.absent(),
                Value<double?> sodiumMgPer100g = const Value.absent(),
                Value<double?> sugarPer100g = const Value.absent(),
                Value<double?> saturatedFatPer100g = const Value.absent(),
                Value<double?> transFatGrams = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<double?> addedSugarGrams = const Value.absent(),
                Value<double?> vitaminDMcg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> vitaminB12Mcg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> zincMg = const Value.absent(),
                Value<double?> omega3Grams = const Value.absent(),
                Value<double> rawToCookedRatio = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
              }) => FoodsCompanion(
                id: id,
                nameEn: nameEn,
                nameEs: nameEs,
                brand: brand,
                category: category,
                barcode: barcode,
                caloriesPer100g: caloriesPer100g,
                proteinPer100g: proteinPer100g,
                carbsPer100g: carbsPer100g,
                fatsPer100g: fatsPer100g,
                fiberPer100g: fiberPer100g,
                sodiumMgPer100g: sodiumMgPer100g,
                sugarPer100g: sugarPer100g,
                saturatedFatPer100g: saturatedFatPer100g,
                transFatGrams: transFatGrams,
                cholesterolMg: cholesterolMg,
                addedSugarGrams: addedSugarGrams,
                vitaminDMcg: vitaminDMcg,
                calciumMg: calciumMg,
                ironMg: ironMg,
                potassiumMg: potassiumMg,
                vitaminB12Mcg: vitaminB12Mcg,
                magnesiumMg: magnesiumMg,
                zincMg: zincMg,
                omega3Grams: omega3Grams,
                rawToCookedRatio: rawToCookedRatio,
                source: source,
                isCustom: isCustom,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameEn,
                required String nameEs,
                Value<String?> brand = const Value.absent(),
                required String category,
                Value<String?> barcode = const Value.absent(),
                required double caloriesPer100g,
                required double proteinPer100g,
                required double carbsPer100g,
                required double fatsPer100g,
                Value<double?> fiberPer100g = const Value.absent(),
                Value<double?> sodiumMgPer100g = const Value.absent(),
                Value<double?> sugarPer100g = const Value.absent(),
                Value<double?> saturatedFatPer100g = const Value.absent(),
                Value<double?> transFatGrams = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<double?> addedSugarGrams = const Value.absent(),
                Value<double?> vitaminDMcg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> vitaminB12Mcg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> zincMg = const Value.absent(),
                Value<double?> omega3Grams = const Value.absent(),
                Value<double> rawToCookedRatio = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
              }) => FoodsCompanion.insert(
                id: id,
                nameEn: nameEn,
                nameEs: nameEs,
                brand: brand,
                category: category,
                barcode: barcode,
                caloriesPer100g: caloriesPer100g,
                proteinPer100g: proteinPer100g,
                carbsPer100g: carbsPer100g,
                fatsPer100g: fatsPer100g,
                fiberPer100g: fiberPer100g,
                sodiumMgPer100g: sodiumMgPer100g,
                sugarPer100g: sugarPer100g,
                saturatedFatPer100g: saturatedFatPer100g,
                transFatGrams: transFatGrams,
                cholesterolMg: cholesterolMg,
                addedSugarGrams: addedSugarGrams,
                vitaminDMcg: vitaminDMcg,
                calciumMg: calciumMg,
                ironMg: ironMg,
                potassiumMg: potassiumMg,
                vitaminB12Mcg: vitaminB12Mcg,
                magnesiumMg: magnesiumMg,
                zincMg: zincMg,
                omega3Grams: omega3Grams,
                rawToCookedRatio: rawToCookedRatio,
                source: source,
                isCustom: isCustom,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodsTable,
      Food,
      $$FoodsTableFilterComposer,
      $$FoodsTableOrderingComposer,
      $$FoodsTableAnnotationComposer,
      $$FoodsTableCreateCompanionBuilder,
      $$FoodsTableUpdateCompanionBuilder,
      (Food, BaseReferences<_$AppDatabase, $FoodsTable, Food>),
      Food,
      PrefetchHooks Function()
    >;
typedef $$FoodUnitsTableCreateCompanionBuilder =
    FoodUnitsCompanion Function({
      Value<int> id,
      required int foodId,
      required String unitNameEn,
      required String unitNameEs,
      required double gramsEquivalent,
    });
typedef $$FoodUnitsTableUpdateCompanionBuilder =
    FoodUnitsCompanion Function({
      Value<int> id,
      Value<int> foodId,
      Value<String> unitNameEn,
      Value<String> unitNameEs,
      Value<double> gramsEquivalent,
    });

class $$FoodUnitsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodUnitsTable> {
  $$FoodUnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitNameEn => $composableBuilder(
    column: $table.unitNameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitNameEs => $composableBuilder(
    column: $table.unitNameEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gramsEquivalent => $composableBuilder(
    column: $table.gramsEquivalent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodUnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodUnitsTable> {
  $$FoodUnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitNameEn => $composableBuilder(
    column: $table.unitNameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitNameEs => $composableBuilder(
    column: $table.unitNameEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gramsEquivalent => $composableBuilder(
    column: $table.gramsEquivalent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodUnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodUnitsTable> {
  $$FoodUnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => column);

  GeneratedColumn<String> get unitNameEn => $composableBuilder(
    column: $table.unitNameEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitNameEs => $composableBuilder(
    column: $table.unitNameEs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get gramsEquivalent => $composableBuilder(
    column: $table.gramsEquivalent,
    builder: (column) => column,
  );
}

class $$FoodUnitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodUnitsTable,
          FoodUnit,
          $$FoodUnitsTableFilterComposer,
          $$FoodUnitsTableOrderingComposer,
          $$FoodUnitsTableAnnotationComposer,
          $$FoodUnitsTableCreateCompanionBuilder,
          $$FoodUnitsTableUpdateCompanionBuilder,
          (FoodUnit, BaseReferences<_$AppDatabase, $FoodUnitsTable, FoodUnit>),
          FoodUnit,
          PrefetchHooks Function()
        > {
  $$FoodUnitsTableTableManager(_$AppDatabase db, $FoodUnitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodUnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodUnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodUnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> foodId = const Value.absent(),
                Value<String> unitNameEn = const Value.absent(),
                Value<String> unitNameEs = const Value.absent(),
                Value<double> gramsEquivalent = const Value.absent(),
              }) => FoodUnitsCompanion(
                id: id,
                foodId: foodId,
                unitNameEn: unitNameEn,
                unitNameEs: unitNameEs,
                gramsEquivalent: gramsEquivalent,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int foodId,
                required String unitNameEn,
                required String unitNameEs,
                required double gramsEquivalent,
              }) => FoodUnitsCompanion.insert(
                id: id,
                foodId: foodId,
                unitNameEn: unitNameEn,
                unitNameEs: unitNameEs,
                gramsEquivalent: gramsEquivalent,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodUnitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodUnitsTable,
      FoodUnit,
      $$FoodUnitsTableFilterComposer,
      $$FoodUnitsTableOrderingComposer,
      $$FoodUnitsTableAnnotationComposer,
      $$FoodUnitsTableCreateCompanionBuilder,
      $$FoodUnitsTableUpdateCompanionBuilder,
      (FoodUnit, BaseReferences<_$AppDatabase, $FoodUnitsTable, FoodUnit>),
      FoodUnit,
      PrefetchHooks Function()
    >;
typedef $$DailyLogsTableCreateCompanionBuilder =
    DailyLogsCompanion Function({
      Value<int> id,
      required String logDate,
      required String mealType,
      Value<int?> foodId,
      required double quantity,
      required String unitLabelEn,
      required String unitLabelEs,
      required double totalGrams,
      Value<String?> customTitleEn,
      Value<String?> customTitleEs,
      Value<double?> quickCalories,
      Value<double?> quickProtein,
      Value<double?> quickCarbs,
      Value<double?> quickFats,
      Value<double?> quickFiber,
      Value<double?> quickSodiumMg,
      Value<DateTime> createdAt,
    });
typedef $$DailyLogsTableUpdateCompanionBuilder =
    DailyLogsCompanion Function({
      Value<int> id,
      Value<String> logDate,
      Value<String> mealType,
      Value<int?> foodId,
      Value<double> quantity,
      Value<String> unitLabelEn,
      Value<String> unitLabelEs,
      Value<double> totalGrams,
      Value<String?> customTitleEn,
      Value<String?> customTitleEs,
      Value<double?> quickCalories,
      Value<double?> quickProtein,
      Value<double?> quickCarbs,
      Value<double?> quickFats,
      Value<double?> quickFiber,
      Value<double?> quickSodiumMg,
      Value<DateTime> createdAt,
    });

class $$DailyLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyLogsTable> {
  $$DailyLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabelEn => $composableBuilder(
    column: $table.unitLabelEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabelEs => $composableBuilder(
    column: $table.unitLabelEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalGrams => $composableBuilder(
    column: $table.totalGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customTitleEn => $composableBuilder(
    column: $table.customTitleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customTitleEs => $composableBuilder(
    column: $table.customTitleEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quickCalories => $composableBuilder(
    column: $table.quickCalories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quickProtein => $composableBuilder(
    column: $table.quickProtein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quickCarbs => $composableBuilder(
    column: $table.quickCarbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quickFats => $composableBuilder(
    column: $table.quickFats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quickFiber => $composableBuilder(
    column: $table.quickFiber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quickSodiumMg => $composableBuilder(
    column: $table.quickSodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyLogsTable> {
  $$DailyLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabelEn => $composableBuilder(
    column: $table.unitLabelEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabelEs => $composableBuilder(
    column: $table.unitLabelEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalGrams => $composableBuilder(
    column: $table.totalGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customTitleEn => $composableBuilder(
    column: $table.customTitleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customTitleEs => $composableBuilder(
    column: $table.customTitleEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quickCalories => $composableBuilder(
    column: $table.quickCalories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quickProtein => $composableBuilder(
    column: $table.quickProtein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quickCarbs => $composableBuilder(
    column: $table.quickCarbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quickFats => $composableBuilder(
    column: $table.quickFats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quickFiber => $composableBuilder(
    column: $table.quickFiber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quickSodiumMg => $composableBuilder(
    column: $table.quickSodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyLogsTable> {
  $$DailyLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<int> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unitLabelEn => $composableBuilder(
    column: $table.unitLabelEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitLabelEs => $composableBuilder(
    column: $table.unitLabelEs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalGrams => $composableBuilder(
    column: $table.totalGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customTitleEn => $composableBuilder(
    column: $table.customTitleEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customTitleEs => $composableBuilder(
    column: $table.customTitleEs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quickCalories => $composableBuilder(
    column: $table.quickCalories,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quickProtein => $composableBuilder(
    column: $table.quickProtein,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quickCarbs => $composableBuilder(
    column: $table.quickCarbs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quickFats =>
      $composableBuilder(column: $table.quickFats, builder: (column) => column);

  GeneratedColumn<double> get quickFiber => $composableBuilder(
    column: $table.quickFiber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quickSodiumMg => $composableBuilder(
    column: $table.quickSodiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DailyLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyLogsTable,
          DailyLog,
          $$DailyLogsTableFilterComposer,
          $$DailyLogsTableOrderingComposer,
          $$DailyLogsTableAnnotationComposer,
          $$DailyLogsTableCreateCompanionBuilder,
          $$DailyLogsTableUpdateCompanionBuilder,
          (DailyLog, BaseReferences<_$AppDatabase, $DailyLogsTable, DailyLog>),
          DailyLog,
          PrefetchHooks Function()
        > {
  $$DailyLogsTableTableManager(_$AppDatabase db, $DailyLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> logDate = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<int?> foodId = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> unitLabelEn = const Value.absent(),
                Value<String> unitLabelEs = const Value.absent(),
                Value<double> totalGrams = const Value.absent(),
                Value<String?> customTitleEn = const Value.absent(),
                Value<String?> customTitleEs = const Value.absent(),
                Value<double?> quickCalories = const Value.absent(),
                Value<double?> quickProtein = const Value.absent(),
                Value<double?> quickCarbs = const Value.absent(),
                Value<double?> quickFats = const Value.absent(),
                Value<double?> quickFiber = const Value.absent(),
                Value<double?> quickSodiumMg = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DailyLogsCompanion(
                id: id,
                logDate: logDate,
                mealType: mealType,
                foodId: foodId,
                quantity: quantity,
                unitLabelEn: unitLabelEn,
                unitLabelEs: unitLabelEs,
                totalGrams: totalGrams,
                customTitleEn: customTitleEn,
                customTitleEs: customTitleEs,
                quickCalories: quickCalories,
                quickProtein: quickProtein,
                quickCarbs: quickCarbs,
                quickFats: quickFats,
                quickFiber: quickFiber,
                quickSodiumMg: quickSodiumMg,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String logDate,
                required String mealType,
                Value<int?> foodId = const Value.absent(),
                required double quantity,
                required String unitLabelEn,
                required String unitLabelEs,
                required double totalGrams,
                Value<String?> customTitleEn = const Value.absent(),
                Value<String?> customTitleEs = const Value.absent(),
                Value<double?> quickCalories = const Value.absent(),
                Value<double?> quickProtein = const Value.absent(),
                Value<double?> quickCarbs = const Value.absent(),
                Value<double?> quickFats = const Value.absent(),
                Value<double?> quickFiber = const Value.absent(),
                Value<double?> quickSodiumMg = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DailyLogsCompanion.insert(
                id: id,
                logDate: logDate,
                mealType: mealType,
                foodId: foodId,
                quantity: quantity,
                unitLabelEn: unitLabelEn,
                unitLabelEs: unitLabelEs,
                totalGrams: totalGrams,
                customTitleEn: customTitleEn,
                customTitleEs: customTitleEs,
                quickCalories: quickCalories,
                quickProtein: quickProtein,
                quickCarbs: quickCarbs,
                quickFats: quickFats,
                quickFiber: quickFiber,
                quickSodiumMg: quickSodiumMg,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyLogsTable,
      DailyLog,
      $$DailyLogsTableFilterComposer,
      $$DailyLogsTableOrderingComposer,
      $$DailyLogsTableAnnotationComposer,
      $$DailyLogsTableCreateCompanionBuilder,
      $$DailyLogsTableUpdateCompanionBuilder,
      (DailyLog, BaseReferences<_$AppDatabase, $DailyLogsTable, DailyLog>),
      DailyLog,
      PrefetchHooks Function()
    >;
typedef $$WeightLogsTableCreateCompanionBuilder =
    WeightLogsCompanion Function({
      Value<int> id,
      required String logDate,
      required double weightKg,
      Value<String?> note,
    });
typedef $$WeightLogsTableUpdateCompanionBuilder =
    WeightLogsCompanion Function({
      Value<int> id,
      Value<String> logDate,
      Value<double> weightKg,
      Value<String?> note,
    });

class $$WeightLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$WeightLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightLogsTable,
          WeightLog,
          $$WeightLogsTableFilterComposer,
          $$WeightLogsTableOrderingComposer,
          $$WeightLogsTableAnnotationComposer,
          $$WeightLogsTableCreateCompanionBuilder,
          $$WeightLogsTableUpdateCompanionBuilder,
          (
            WeightLog,
            BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLog>,
          ),
          WeightLog,
          PrefetchHooks Function()
        > {
  $$WeightLogsTableTableManager(_$AppDatabase db, $WeightLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> logDate = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => WeightLogsCompanion(
                id: id,
                logDate: logDate,
                weightKg: weightKg,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String logDate,
                required double weightKg,
                Value<String?> note = const Value.absent(),
              }) => WeightLogsCompanion.insert(
                id: id,
                logDate: logDate,
                weightKg: weightKg,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightLogsTable,
      WeightLog,
      $$WeightLogsTableFilterComposer,
      $$WeightLogsTableOrderingComposer,
      $$WeightLogsTableAnnotationComposer,
      $$WeightLogsTableCreateCompanionBuilder,
      $$WeightLogsTableUpdateCompanionBuilder,
      (WeightLog, BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLog>),
      WeightLog,
      PrefetchHooks Function()
    >;
typedef $$WaterLogsTableCreateCompanionBuilder =
    WaterLogsCompanion Function({
      Value<int> id,
      required String logDate,
      required int amountMl,
      Value<DateTime> createdAt,
    });
typedef $$WaterLogsTableUpdateCompanionBuilder =
    WaterLogsCompanion Function({
      Value<int> id,
      Value<String> logDate,
      Value<int> amountMl,
      Value<DateTime> createdAt,
    });

class $$WaterLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<int> get amountMl =>
      $composableBuilder(column: $table.amountMl, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WaterLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterLogsTable,
          WaterLog,
          $$WaterLogsTableFilterComposer,
          $$WaterLogsTableOrderingComposer,
          $$WaterLogsTableAnnotationComposer,
          $$WaterLogsTableCreateCompanionBuilder,
          $$WaterLogsTableUpdateCompanionBuilder,
          (WaterLog, BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLog>),
          WaterLog,
          PrefetchHooks Function()
        > {
  $$WaterLogsTableTableManager(_$AppDatabase db, $WaterLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> logDate = const Value.absent(),
                Value<int> amountMl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WaterLogsCompanion(
                id: id,
                logDate: logDate,
                amountMl: amountMl,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String logDate,
                required int amountMl,
                Value<DateTime> createdAt = const Value.absent(),
              }) => WaterLogsCompanion.insert(
                id: id,
                logDate: logDate,
                amountMl: amountMl,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterLogsTable,
      WaterLog,
      $$WaterLogsTableFilterComposer,
      $$WaterLogsTableOrderingComposer,
      $$WaterLogsTableAnnotationComposer,
      $$WaterLogsTableCreateCompanionBuilder,
      $$WaterLogsTableUpdateCompanionBuilder,
      (WaterLog, BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLog>),
      WaterLog,
      PrefetchHooks Function()
    >;
typedef $$RecipesTableCreateCompanionBuilder =
    RecipesCompanion Function({
      Value<int> id,
      required String nameEn,
      required String nameEs,
      Value<double> servings,
      Value<double?> totalCookedWeightGrams,
      Value<DateTime> createdAt,
    });
typedef $$RecipesTableUpdateCompanionBuilder =
    RecipesCompanion Function({
      Value<int> id,
      Value<String> nameEn,
      Value<String> nameEs,
      Value<double> servings,
      Value<double?> totalCookedWeightGrams,
      Value<DateTime> createdAt,
    });

class $$RecipesTableFilterComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCookedWeightGrams => $composableBuilder(
    column: $table.totalCookedWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCookedWeightGrams => $composableBuilder(
    column: $table.totalCookedWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameEs =>
      $composableBuilder(column: $table.nameEs, builder: (column) => column);

  GeneratedColumn<double> get servings =>
      $composableBuilder(column: $table.servings, builder: (column) => column);

  GeneratedColumn<double> get totalCookedWeightGrams => $composableBuilder(
    column: $table.totalCookedWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipesTable,
          Recipe,
          $$RecipesTableFilterComposer,
          $$RecipesTableOrderingComposer,
          $$RecipesTableAnnotationComposer,
          $$RecipesTableCreateCompanionBuilder,
          $$RecipesTableUpdateCompanionBuilder,
          (Recipe, BaseReferences<_$AppDatabase, $RecipesTable, Recipe>),
          Recipe,
          PrefetchHooks Function()
        > {
  $$RecipesTableTableManager(_$AppDatabase db, $RecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameEs = const Value.absent(),
                Value<double> servings = const Value.absent(),
                Value<double?> totalCookedWeightGrams = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecipesCompanion(
                id: id,
                nameEn: nameEn,
                nameEs: nameEs,
                servings: servings,
                totalCookedWeightGrams: totalCookedWeightGrams,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameEn,
                required String nameEs,
                Value<double> servings = const Value.absent(),
                Value<double?> totalCookedWeightGrams = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecipesCompanion.insert(
                id: id,
                nameEn: nameEn,
                nameEs: nameEs,
                servings: servings,
                totalCookedWeightGrams: totalCookedWeightGrams,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipesTable,
      Recipe,
      $$RecipesTableFilterComposer,
      $$RecipesTableOrderingComposer,
      $$RecipesTableAnnotationComposer,
      $$RecipesTableCreateCompanionBuilder,
      $$RecipesTableUpdateCompanionBuilder,
      (Recipe, BaseReferences<_$AppDatabase, $RecipesTable, Recipe>),
      Recipe,
      PrefetchHooks Function()
    >;
typedef $$RecipeItemsTableCreateCompanionBuilder =
    RecipeItemsCompanion Function({
      Value<int> id,
      required int recipeId,
      required int foodId,
      required double quantity,
      required String unitLabelEn,
      required String unitLabelEs,
      required double totalGrams,
    });
typedef $$RecipeItemsTableUpdateCompanionBuilder =
    RecipeItemsCompanion Function({
      Value<int> id,
      Value<int> recipeId,
      Value<int> foodId,
      Value<double> quantity,
      Value<String> unitLabelEn,
      Value<String> unitLabelEs,
      Value<double> totalGrams,
    });

class $$RecipeItemsTableFilterComposer
    extends Composer<_$AppDatabase, $RecipeItemsTable> {
  $$RecipeItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabelEn => $composableBuilder(
    column: $table.unitLabelEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabelEs => $composableBuilder(
    column: $table.unitLabelEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalGrams => $composableBuilder(
    column: $table.totalGrams,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipeItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipeItemsTable> {
  $$RecipeItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabelEn => $composableBuilder(
    column: $table.unitLabelEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabelEs => $composableBuilder(
    column: $table.unitLabelEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalGrams => $composableBuilder(
    column: $table.totalGrams,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipeItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipeItemsTable> {
  $$RecipeItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => column);

  GeneratedColumn<int> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unitLabelEn => $composableBuilder(
    column: $table.unitLabelEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitLabelEs => $composableBuilder(
    column: $table.unitLabelEs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalGrams => $composableBuilder(
    column: $table.totalGrams,
    builder: (column) => column,
  );
}

class $$RecipeItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipeItemsTable,
          RecipeItem,
          $$RecipeItemsTableFilterComposer,
          $$RecipeItemsTableOrderingComposer,
          $$RecipeItemsTableAnnotationComposer,
          $$RecipeItemsTableCreateCompanionBuilder,
          $$RecipeItemsTableUpdateCompanionBuilder,
          (
            RecipeItem,
            BaseReferences<_$AppDatabase, $RecipeItemsTable, RecipeItem>,
          ),
          RecipeItem,
          PrefetchHooks Function()
        > {
  $$RecipeItemsTableTableManager(_$AppDatabase db, $RecipeItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recipeId = const Value.absent(),
                Value<int> foodId = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> unitLabelEn = const Value.absent(),
                Value<String> unitLabelEs = const Value.absent(),
                Value<double> totalGrams = const Value.absent(),
              }) => RecipeItemsCompanion(
                id: id,
                recipeId: recipeId,
                foodId: foodId,
                quantity: quantity,
                unitLabelEn: unitLabelEn,
                unitLabelEs: unitLabelEs,
                totalGrams: totalGrams,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recipeId,
                required int foodId,
                required double quantity,
                required String unitLabelEn,
                required String unitLabelEs,
                required double totalGrams,
              }) => RecipeItemsCompanion.insert(
                id: id,
                recipeId: recipeId,
                foodId: foodId,
                quantity: quantity,
                unitLabelEn: unitLabelEn,
                unitLabelEs: unitLabelEs,
                totalGrams: totalGrams,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipeItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipeItemsTable,
      RecipeItem,
      $$RecipeItemsTableFilterComposer,
      $$RecipeItemsTableOrderingComposer,
      $$RecipeItemsTableAnnotationComposer,
      $$RecipeItemsTableCreateCompanionBuilder,
      $$RecipeItemsTableUpdateCompanionBuilder,
      (
        RecipeItem,
        BaseReferences<_$AppDatabase, $RecipeItemsTable, RecipeItem>,
      ),
      RecipeItem,
      PrefetchHooks Function()
    >;
typedef $$BodyMeasurementsTableCreateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      Value<int> id,
      required String logDate,
      Value<double?> waistCm,
      Value<double?> neckCm,
      Value<double?> hipCm,
      Value<double?> estimatedBodyFatPct,
    });
typedef $$BodyMeasurementsTableUpdateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      Value<int> id,
      Value<String> logDate,
      Value<double?> waistCm,
      Value<double?> neckCm,
      Value<double?> hipCm,
      Value<double?> estimatedBodyFatPct,
    });

class $$BodyMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipCm => $composableBuilder(
    column: $table.hipCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get estimatedBodyFatPct => $composableBuilder(
    column: $table.estimatedBodyFatPct,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipCm => $composableBuilder(
    column: $table.hipCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get estimatedBodyFatPct => $composableBuilder(
    column: $table.estimatedBodyFatPct,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get neckCm =>
      $composableBuilder(column: $table.neckCm, builder: (column) => column);

  GeneratedColumn<double> get hipCm =>
      $composableBuilder(column: $table.hipCm, builder: (column) => column);

  GeneratedColumn<double> get estimatedBodyFatPct => $composableBuilder(
    column: $table.estimatedBodyFatPct,
    builder: (column) => column,
  );
}

class $$BodyMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurement,
          $$BodyMeasurementsTableFilterComposer,
          $$BodyMeasurementsTableOrderingComposer,
          $$BodyMeasurementsTableAnnotationComposer,
          $$BodyMeasurementsTableCreateCompanionBuilder,
          $$BodyMeasurementsTableUpdateCompanionBuilder,
          (
            BodyMeasurement,
            BaseReferences<
              _$AppDatabase,
              $BodyMeasurementsTable,
              BodyMeasurement
            >,
          ),
          BodyMeasurement,
          PrefetchHooks Function()
        > {
  $$BodyMeasurementsTableTableManager(
    _$AppDatabase db,
    $BodyMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyMeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> logDate = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> neckCm = const Value.absent(),
                Value<double?> hipCm = const Value.absent(),
                Value<double?> estimatedBodyFatPct = const Value.absent(),
              }) => BodyMeasurementsCompanion(
                id: id,
                logDate: logDate,
                waistCm: waistCm,
                neckCm: neckCm,
                hipCm: hipCm,
                estimatedBodyFatPct: estimatedBodyFatPct,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String logDate,
                Value<double?> waistCm = const Value.absent(),
                Value<double?> neckCm = const Value.absent(),
                Value<double?> hipCm = const Value.absent(),
                Value<double?> estimatedBodyFatPct = const Value.absent(),
              }) => BodyMeasurementsCompanion.insert(
                id: id,
                logDate: logDate,
                waistCm: waistCm,
                neckCm: neckCm,
                hipCm: hipCm,
                estimatedBodyFatPct: estimatedBodyFatPct,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyMeasurementsTable,
      BodyMeasurement,
      $$BodyMeasurementsTableFilterComposer,
      $$BodyMeasurementsTableOrderingComposer,
      $$BodyMeasurementsTableAnnotationComposer,
      $$BodyMeasurementsTableCreateCompanionBuilder,
      $$BodyMeasurementsTableUpdateCompanionBuilder,
      (
        BodyMeasurement,
        BaseReferences<_$AppDatabase, $BodyMeasurementsTable, BodyMeasurement>,
      ),
      BodyMeasurement,
      PrefetchHooks Function()
    >;
typedef $$SupplementsTableCreateCompanionBuilder =
    SupplementsCompanion Function({
      Value<int> id,
      required String name,
      required String doseLabel,
      Value<bool> isActive,
    });
typedef $$SupplementsTableUpdateCompanionBuilder =
    SupplementsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> doseLabel,
      Value<bool> isActive,
    });

class $$SupplementsTableFilterComposer
    extends Composer<_$AppDatabase, $SupplementsTable> {
  $$SupplementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseLabel => $composableBuilder(
    column: $table.doseLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SupplementsTableOrderingComposer
    extends Composer<_$AppDatabase, $SupplementsTable> {
  $$SupplementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseLabel => $composableBuilder(
    column: $table.doseLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SupplementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupplementsTable> {
  $$SupplementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get doseLabel =>
      $composableBuilder(column: $table.doseLabel, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$SupplementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupplementsTable,
          Supplement,
          $$SupplementsTableFilterComposer,
          $$SupplementsTableOrderingComposer,
          $$SupplementsTableAnnotationComposer,
          $$SupplementsTableCreateCompanionBuilder,
          $$SupplementsTableUpdateCompanionBuilder,
          (
            Supplement,
            BaseReferences<_$AppDatabase, $SupplementsTable, Supplement>,
          ),
          Supplement,
          PrefetchHooks Function()
        > {
  $$SupplementsTableTableManager(_$AppDatabase db, $SupplementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupplementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupplementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> doseLabel = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
              }) => SupplementsCompanion(
                id: id,
                name: name,
                doseLabel: doseLabel,
                isActive: isActive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String doseLabel,
                Value<bool> isActive = const Value.absent(),
              }) => SupplementsCompanion.insert(
                id: id,
                name: name,
                doseLabel: doseLabel,
                isActive: isActive,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SupplementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupplementsTable,
      Supplement,
      $$SupplementsTableFilterComposer,
      $$SupplementsTableOrderingComposer,
      $$SupplementsTableAnnotationComposer,
      $$SupplementsTableCreateCompanionBuilder,
      $$SupplementsTableUpdateCompanionBuilder,
      (
        Supplement,
        BaseReferences<_$AppDatabase, $SupplementsTable, Supplement>,
      ),
      Supplement,
      PrefetchHooks Function()
    >;
typedef $$SupplementLogsTableCreateCompanionBuilder =
    SupplementLogsCompanion Function({
      Value<int> id,
      required int supplementId,
      required String logDate,
    });
typedef $$SupplementLogsTableUpdateCompanionBuilder =
    SupplementLogsCompanion Function({
      Value<int> id,
      Value<int> supplementId,
      Value<String> logDate,
    });

class $$SupplementLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SupplementLogsTable> {
  $$SupplementLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get supplementId => $composableBuilder(
    column: $table.supplementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SupplementLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SupplementLogsTable> {
  $$SupplementLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get supplementId => $composableBuilder(
    column: $table.supplementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SupplementLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupplementLogsTable> {
  $$SupplementLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get supplementId => $composableBuilder(
    column: $table.supplementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);
}

class $$SupplementLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupplementLogsTable,
          SupplementLog,
          $$SupplementLogsTableFilterComposer,
          $$SupplementLogsTableOrderingComposer,
          $$SupplementLogsTableAnnotationComposer,
          $$SupplementLogsTableCreateCompanionBuilder,
          $$SupplementLogsTableUpdateCompanionBuilder,
          (
            SupplementLog,
            BaseReferences<_$AppDatabase, $SupplementLogsTable, SupplementLog>,
          ),
          SupplementLog,
          PrefetchHooks Function()
        > {
  $$SupplementLogsTableTableManager(
    _$AppDatabase db,
    $SupplementLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupplementLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupplementLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplementLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> supplementId = const Value.absent(),
                Value<String> logDate = const Value.absent(),
              }) => SupplementLogsCompanion(
                id: id,
                supplementId: supplementId,
                logDate: logDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int supplementId,
                required String logDate,
              }) => SupplementLogsCompanion.insert(
                id: id,
                supplementId: supplementId,
                logDate: logDate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SupplementLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupplementLogsTable,
      SupplementLog,
      $$SupplementLogsTableFilterComposer,
      $$SupplementLogsTableOrderingComposer,
      $$SupplementLogsTableAnnotationComposer,
      $$SupplementLogsTableCreateCompanionBuilder,
      $$SupplementLogsTableUpdateCompanionBuilder,
      (
        SupplementLog,
        BaseReferences<_$AppDatabase, $SupplementLogsTable, SupplementLog>,
      ),
      SupplementLog,
      PrefetchHooks Function()
    >;
typedef $$WorkoutLogsTableCreateCompanionBuilder =
    WorkoutLogsCompanion Function({
      Value<int> id,
      required String logDate,
      required String workoutType,
      required int durationMinutes,
      Value<double?> volumeKg,
      required double estimatedCalories,
      Value<int?> readinessScore,
      required String fingerprint,
      Value<String> source,
      Value<DateTime> importedAt,
    });
typedef $$WorkoutLogsTableUpdateCompanionBuilder =
    WorkoutLogsCompanion Function({
      Value<int> id,
      Value<String> logDate,
      Value<String> workoutType,
      Value<int> durationMinutes,
      Value<double?> volumeKg,
      Value<double> estimatedCalories,
      Value<int?> readinessScore,
      Value<String> fingerprint,
      Value<String> source,
      Value<DateTime> importedAt,
    });

class $$WorkoutLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutLogsTable> {
  $$WorkoutLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volumeKg => $composableBuilder(
    column: $table.volumeKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get estimatedCalories => $composableBuilder(
    column: $table.estimatedCalories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readinessScore => $composableBuilder(
    column: $table.readinessScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkoutLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutLogsTable> {
  $$WorkoutLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volumeKg => $composableBuilder(
    column: $table.volumeKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get estimatedCalories => $composableBuilder(
    column: $table.estimatedCalories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readinessScore => $composableBuilder(
    column: $table.readinessScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutLogsTable> {
  $$WorkoutLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volumeKg =>
      $composableBuilder(column: $table.volumeKg, builder: (column) => column);

  GeneratedColumn<double> get estimatedCalories => $composableBuilder(
    column: $table.estimatedCalories,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readinessScore => $composableBuilder(
    column: $table.readinessScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );
}

class $$WorkoutLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutLogsTable,
          WorkoutLog,
          $$WorkoutLogsTableFilterComposer,
          $$WorkoutLogsTableOrderingComposer,
          $$WorkoutLogsTableAnnotationComposer,
          $$WorkoutLogsTableCreateCompanionBuilder,
          $$WorkoutLogsTableUpdateCompanionBuilder,
          (
            WorkoutLog,
            BaseReferences<_$AppDatabase, $WorkoutLogsTable, WorkoutLog>,
          ),
          WorkoutLog,
          PrefetchHooks Function()
        > {
  $$WorkoutLogsTableTableManager(_$AppDatabase db, $WorkoutLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> logDate = const Value.absent(),
                Value<String> workoutType = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<double?> volumeKg = const Value.absent(),
                Value<double> estimatedCalories = const Value.absent(),
                Value<int?> readinessScore = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
              }) => WorkoutLogsCompanion(
                id: id,
                logDate: logDate,
                workoutType: workoutType,
                durationMinutes: durationMinutes,
                volumeKg: volumeKg,
                estimatedCalories: estimatedCalories,
                readinessScore: readinessScore,
                fingerprint: fingerprint,
                source: source,
                importedAt: importedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String logDate,
                required String workoutType,
                required int durationMinutes,
                Value<double?> volumeKg = const Value.absent(),
                required double estimatedCalories,
                Value<int?> readinessScore = const Value.absent(),
                required String fingerprint,
                Value<String> source = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
              }) => WorkoutLogsCompanion.insert(
                id: id,
                logDate: logDate,
                workoutType: workoutType,
                durationMinutes: durationMinutes,
                volumeKg: volumeKg,
                estimatedCalories: estimatedCalories,
                readinessScore: readinessScore,
                fingerprint: fingerprint,
                source: source,
                importedAt: importedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutLogsTable,
      WorkoutLog,
      $$WorkoutLogsTableFilterComposer,
      $$WorkoutLogsTableOrderingComposer,
      $$WorkoutLogsTableAnnotationComposer,
      $$WorkoutLogsTableCreateCompanionBuilder,
      $$WorkoutLogsTableUpdateCompanionBuilder,
      (
        WorkoutLog,
        BaseReferences<_$AppDatabase, $WorkoutLogsTable, WorkoutLog>,
      ),
      WorkoutLog,
      PrefetchHooks Function()
    >;
typedef $$MealGoalsTableCreateCompanionBuilder =
    MealGoalsCompanion Function({
      required String mealType,
      Value<double?> targetCalories,
      Value<double?> minProteinGrams,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$MealGoalsTableUpdateCompanionBuilder =
    MealGoalsCompanion Function({
      Value<String> mealType,
      Value<double?> targetCalories,
      Value<double?> minProteinGrams,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MealGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $MealGoalsTable> {
  $$MealGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetCalories => $composableBuilder(
    column: $table.targetCalories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minProteinGrams => $composableBuilder(
    column: $table.minProteinGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MealGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealGoalsTable> {
  $$MealGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetCalories => $composableBuilder(
    column: $table.targetCalories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minProteinGrams => $composableBuilder(
    column: $table.minProteinGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealGoalsTable> {
  $$MealGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<double> get targetCalories => $composableBuilder(
    column: $table.targetCalories,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minProteinGrams => $composableBuilder(
    column: $table.minProteinGrams,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MealGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealGoalsTable,
          MealGoal,
          $$MealGoalsTableFilterComposer,
          $$MealGoalsTableOrderingComposer,
          $$MealGoalsTableAnnotationComposer,
          $$MealGoalsTableCreateCompanionBuilder,
          $$MealGoalsTableUpdateCompanionBuilder,
          (MealGoal, BaseReferences<_$AppDatabase, $MealGoalsTable, MealGoal>),
          MealGoal,
          PrefetchHooks Function()
        > {
  $$MealGoalsTableTableManager(_$AppDatabase db, $MealGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mealType = const Value.absent(),
                Value<double?> targetCalories = const Value.absent(),
                Value<double?> minProteinGrams = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealGoalsCompanion(
                mealType: mealType,
                targetCalories: targetCalories,
                minProteinGrams: minProteinGrams,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mealType,
                Value<double?> targetCalories = const Value.absent(),
                Value<double?> minProteinGrams = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealGoalsCompanion.insert(
                mealType: mealType,
                targetCalories: targetCalories,
                minProteinGrams: minProteinGrams,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealGoalsTable,
      MealGoal,
      $$MealGoalsTableFilterComposer,
      $$MealGoalsTableOrderingComposer,
      $$MealGoalsTableAnnotationComposer,
      $$MealGoalsTableCreateCompanionBuilder,
      $$MealGoalsTableUpdateCompanionBuilder,
      (MealGoal, BaseReferences<_$AppDatabase, $MealGoalsTable, MealGoal>),
      MealGoal,
      PrefetchHooks Function()
    >;
typedef $$BiomarkersTableCreateCompanionBuilder =
    BiomarkersCompanion Function({
      Value<int> id,
      required String type,
      required String name,
      required double value,
      required String unit,
      Value<double?> referenceMin,
      Value<double?> referenceMax,
      required String measuredAt,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$BiomarkersTableUpdateCompanionBuilder =
    BiomarkersCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String> name,
      Value<double> value,
      Value<String> unit,
      Value<double?> referenceMin,
      Value<double?> referenceMax,
      Value<String> measuredAt,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

class $$BiomarkersTableFilterComposer
    extends Composer<_$AppDatabase, $BiomarkersTable> {
  $$BiomarkersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get referenceMin => $composableBuilder(
    column: $table.referenceMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get referenceMax => $composableBuilder(
    column: $table.referenceMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BiomarkersTableOrderingComposer
    extends Composer<_$AppDatabase, $BiomarkersTable> {
  $$BiomarkersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get referenceMin => $composableBuilder(
    column: $table.referenceMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get referenceMax => $composableBuilder(
    column: $table.referenceMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BiomarkersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BiomarkersTable> {
  $$BiomarkersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get referenceMin => $composableBuilder(
    column: $table.referenceMin,
    builder: (column) => column,
  );

  GeneratedColumn<double> get referenceMax => $composableBuilder(
    column: $table.referenceMax,
    builder: (column) => column,
  );

  GeneratedColumn<String> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BiomarkersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BiomarkersTable,
          Biomarker,
          $$BiomarkersTableFilterComposer,
          $$BiomarkersTableOrderingComposer,
          $$BiomarkersTableAnnotationComposer,
          $$BiomarkersTableCreateCompanionBuilder,
          $$BiomarkersTableUpdateCompanionBuilder,
          (
            Biomarker,
            BaseReferences<_$AppDatabase, $BiomarkersTable, Biomarker>,
          ),
          Biomarker,
          PrefetchHooks Function()
        > {
  $$BiomarkersTableTableManager(_$AppDatabase db, $BiomarkersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BiomarkersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BiomarkersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BiomarkersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double?> referenceMin = const Value.absent(),
                Value<double?> referenceMax = const Value.absent(),
                Value<String> measuredAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BiomarkersCompanion(
                id: id,
                type: type,
                name: name,
                value: value,
                unit: unit,
                referenceMin: referenceMin,
                referenceMax: referenceMax,
                measuredAt: measuredAt,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String name,
                required double value,
                required String unit,
                Value<double?> referenceMin = const Value.absent(),
                Value<double?> referenceMax = const Value.absent(),
                required String measuredAt,
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BiomarkersCompanion.insert(
                id: id,
                type: type,
                name: name,
                value: value,
                unit: unit,
                referenceMin: referenceMin,
                referenceMax: referenceMax,
                measuredAt: measuredAt,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BiomarkersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BiomarkersTable,
      Biomarker,
      $$BiomarkersTableFilterComposer,
      $$BiomarkersTableOrderingComposer,
      $$BiomarkersTableAnnotationComposer,
      $$BiomarkersTableCreateCompanionBuilder,
      $$BiomarkersTableUpdateCompanionBuilder,
      (Biomarker, BaseReferences<_$AppDatabase, $BiomarkersTable, Biomarker>),
      Biomarker,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$FoodsTableTableManager get foods =>
      $$FoodsTableTableManager(_db, _db.foods);
  $$FoodUnitsTableTableManager get foodUnits =>
      $$FoodUnitsTableTableManager(_db, _db.foodUnits);
  $$DailyLogsTableTableManager get dailyLogs =>
      $$DailyLogsTableTableManager(_db, _db.dailyLogs);
  $$WeightLogsTableTableManager get weightLogs =>
      $$WeightLogsTableTableManager(_db, _db.weightLogs);
  $$WaterLogsTableTableManager get waterLogs =>
      $$WaterLogsTableTableManager(_db, _db.waterLogs);
  $$RecipesTableTableManager get recipes =>
      $$RecipesTableTableManager(_db, _db.recipes);
  $$RecipeItemsTableTableManager get recipeItems =>
      $$RecipeItemsTableTableManager(_db, _db.recipeItems);
  $$BodyMeasurementsTableTableManager get bodyMeasurements =>
      $$BodyMeasurementsTableTableManager(_db, _db.bodyMeasurements);
  $$SupplementsTableTableManager get supplements =>
      $$SupplementsTableTableManager(_db, _db.supplements);
  $$SupplementLogsTableTableManager get supplementLogs =>
      $$SupplementLogsTableTableManager(_db, _db.supplementLogs);
  $$WorkoutLogsTableTableManager get workoutLogs =>
      $$WorkoutLogsTableTableManager(_db, _db.workoutLogs);
  $$MealGoalsTableTableManager get mealGoals =>
      $$MealGoalsTableTableManager(_db, _db.mealGoals);
  $$BiomarkersTableTableManager get biomarkers =>
      $$BiomarkersTableTableManager(_db, _db.biomarkers);
}
