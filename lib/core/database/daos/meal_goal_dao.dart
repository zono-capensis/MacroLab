import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/meal_goals.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

part 'meal_goal_dao.g.dart';

/// Immutable per-meal goal values (optional kcal target and/or minimum protein).
class MealGoalTarget {
  const MealGoalTarget({
    this.targetCalories,
    this.minProteinGrams,
  });

  final double? targetCalories;
  final double? minProteinGrams;

  bool get hasAnyGoal =>
      (targetCalories != null && targetCalories! > 0) ||
      (minProteinGrams != null && minProteinGrams! > 0);
}

/// Data Access Object for optional per-meal calorie and minimum protein goals.
@DriftAccessor(tables: <Type>[MealGoals])
class MealGoalDao extends DatabaseAccessor<AppDatabase>
    with _$MealGoalDaoMixin {
  MealGoalDao(super.attachedDatabase);

  static Map<MealType, MealGoalTarget> _toMap(List<MealGoal> rows) {
    final Map<MealType, MealGoalTarget> result = <MealType, MealGoalTarget>{};
    for (final MealGoal row in rows) {
      final MealType meal = MealType.fromStorage(row.mealType);
      final MealGoalTarget target = MealGoalTarget(
        targetCalories: (row.targetCalories != null && row.targetCalories! > 0)
            ? row.targetCalories
            : null,
        minProteinGrams:
            (row.minProteinGrams != null && row.minProteinGrams! > 0)
                ? row.minProteinGrams
                : null,
      );
      if (target.hasAnyGoal) {
        result[meal] = target;
      }
    }
    return Map<MealType, MealGoalTarget>.unmodifiable(result);
  }

  /// Reactively streams all configured per-meal goals keyed by [MealType].
  Stream<Map<MealType, MealGoalTarget>> watchMealGoals() {
    return select(mealGoals).watch().map(_toMap);
  }

  /// Returns all configured per-meal goals keyed by [MealType].
  Future<Map<MealType, MealGoalTarget>> getMealGoals() async {
    final List<MealGoal> rows = await select(mealGoals).get();
    return _toMap(rows);
  }

  /// Inserts or updates a single meal's optional goals. Deletes the row when
  /// both values are null or non-positive.
  Future<void> upsertMealGoal({
    required MealType mealType,
    double? targetCalories,
    double? minProteinGrams,
  }) async {
    final double? cleanCal =
        (targetCalories != null && targetCalories > 0) ? targetCalories : null;
    final double? cleanProt = (minProteinGrams != null && minProteinGrams > 0)
        ? minProteinGrams
        : null;

    if (cleanCal == null && cleanProt == null) {
      await (delete(mealGoals)
            ..where(
              ($MealGoalsTable tbl) => tbl.mealType.equals(mealType.storageValue),
            ))
          .go();
      return;
    }

    await into(mealGoals).insertOnConflictUpdate(
      MealGoalsCompanion(
        mealType: Value<String>(mealType.storageValue),
        targetCalories: Value<double?>(cleanCal),
        minProteinGrams: Value<double?>(cleanProt),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  /// Atomically replaces all per-meal goals inside a single transaction.
  Future<void> saveAllMealGoals(Map<MealType, MealGoalTarget> goals) {
    return transaction(() async {
      for (final MealType meal in MealType.values) {
        final MealGoalTarget? target = goals[meal];
        await upsertMealGoal(
          mealType: meal,
          targetCalories: target?.targetCalories,
          minProteinGrams: target?.minProteinGrams,
        );
      }
    });
  }
}
