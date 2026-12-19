// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_log_dao.dart';

// ignore_for_file: type=lint
mixin _$WorkoutLogDaoMixin on DatabaseAccessor<AppDatabase> {
  $WorkoutLogsTable get workoutLogs => attachedDatabase.workoutLogs;
  WorkoutLogDaoManager get managers => WorkoutLogDaoManager(this);
}

class WorkoutLogDaoManager {
  final _$WorkoutLogDaoMixin _db;
  WorkoutLogDaoManager(this._db);
  $$WorkoutLogsTableTableManager get workoutLogs =>
      $$WorkoutLogsTableTableManager(_db.attachedDatabase, _db.workoutLogs);
}
