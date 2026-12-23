// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_goal_dao.dart';

// ignore_for_file: type=lint
mixin _$MealGoalDaoMixin on DatabaseAccessor<AppDatabase> {
  $MealGoalsTable get mealGoals => attachedDatabase.mealGoals;
  MealGoalDaoManager get managers => MealGoalDaoManager(this);
}

class MealGoalDaoManager {
  final _$MealGoalDaoMixin _db;
  MealGoalDaoManager(this._db);
  $$MealGoalsTableTableManager get mealGoals =>
      $$MealGoalsTableTableManager(_db.attachedDatabase, _db.mealGoals);
}
