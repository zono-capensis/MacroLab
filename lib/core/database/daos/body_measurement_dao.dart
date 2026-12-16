import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/body_measurements.dart';

part 'body_measurement_dao.g.dart';

/// Data access object for anthropometric [BodyMeasurements] history.
@DriftAccessor(tables: <Type>[BodyMeasurements])
class BodyMeasurementDao extends DatabaseAccessor<AppDatabase>
    with _$BodyMeasurementDaoMixin {
  BodyMeasurementDao(super.db);

  /// Observes all body measurements ordered chronologically by `logDate`.
  Stream<List<BodyMeasurement>> watchMeasurements() {
    return (select(bodyMeasurements)
          ..orderBy(<OrderingTerm Function($BodyMeasurementsTable)>[
            ($BodyMeasurementsTable tbl) => OrderingTerm.asc(tbl.logDate),
            ($BodyMeasurementsTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .watch();
  }

  /// Inserts a new body measurement entry and returns its row ID.
  Future<int> addMeasurement(BodyMeasurementsCompanion entry) {
    return into(bodyMeasurements).insert(entry);
  }

  /// Deletes a body measurement row by [id].
  Future<int> deleteMeasurement(int id) {
    return (delete(bodyMeasurements)
          ..where(($BodyMeasurementsTable tbl) => tbl.id.equals(id)))
        .go();
  }
}
