// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weight_log_dao.dart';

// ignore_for_file: type=lint
mixin _$WeightLogDaoMixin on DatabaseAccessor<AppDatabase> {
  $WeightLogsTable get weightLogs => attachedDatabase.weightLogs;
  WeightLogDaoManager get managers => WeightLogDaoManager(this);
}

class WeightLogDaoManager {
  final _$WeightLogDaoMixin _db;
  WeightLogDaoManager(this._db);
  $$WeightLogsTableTableManager get weightLogs =>
      $$WeightLogsTableTableManager(_db.attachedDatabase, _db.weightLogs);
}
