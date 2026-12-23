// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biomarker_dao.dart';

// ignore_for_file: type=lint
mixin _$BiomarkerDaoMixin on DatabaseAccessor<AppDatabase> {
  $BiomarkersTable get biomarkers => attachedDatabase.biomarkers;
  BiomarkerDaoManager get managers => BiomarkerDaoManager(this);
}

class BiomarkerDaoManager {
  final _$BiomarkerDaoMixin _db;
  BiomarkerDaoManager(this._db);
  $$BiomarkersTableTableManager get biomarkers =>
      $$BiomarkersTableTableManager(_db.attachedDatabase, _db.biomarkers);
}
