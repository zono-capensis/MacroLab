// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_log_dao.dart';

// ignore_for_file: type=lint
mixin _$DailyLogDaoMixin on DatabaseAccessor<AppDatabase> {
  $FoodsTable get foods => attachedDatabase.foods;
  $DailyLogsTable get dailyLogs => attachedDatabase.dailyLogs;
  DailyLogDaoManager get managers => DailyLogDaoManager(this);
}

class DailyLogDaoManager {
  final _$DailyLogDaoMixin _db;
  DailyLogDaoManager(this._db);
  $$FoodsTableTableManager get foods =>
      $$FoodsTableTableManager(_db.attachedDatabase, _db.foods);
  $$DailyLogsTableTableManager get dailyLogs =>
      $$DailyLogsTableTableManager(_db.attachedDatabase, _db.dailyLogs);
}
