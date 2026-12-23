import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/tables/biomarkers.dart';

part 'biomarker_dao.g.dart';

/// Data access object for CRUD and reactive observation of local clinical
/// laboratory [Biomarkers].
@DriftAccessor(tables: <Type>[Biomarkers])
class BiomarkerDao extends DatabaseAccessor<AppDatabase>
    with _$BiomarkerDaoMixin {
  BiomarkerDao(super.db);

  /// Reactively observes all biomarker readings ordered newest-first.
  Stream<List<Biomarker>> watchAllBiomarkers() {
    return (select(biomarkers)
          ..orderBy(<OrderingTerm Function($BiomarkersTable)>[
            ($BiomarkersTable tbl) => OrderingTerm.desc(tbl.measuredAt),
            ($BiomarkersTable tbl) => OrderingTerm.desc(tbl.id),
          ]))
        .watch();
  }

  /// Reactively observes biomarker readings matching [type] ordered
  /// chronologically (`ASC`) for trend charting.
  Stream<List<Biomarker>> watchBiomarkersByType(String type) {
    return (select(biomarkers)
          ..where(($BiomarkersTable tbl) => tbl.type.equals(type))
          ..orderBy(<OrderingTerm Function($BiomarkersTable)>[
            ($BiomarkersTable tbl) => OrderingTerm.asc(tbl.measuredAt),
            ($BiomarkersTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .watch();
  }

  /// Fetches all biomarker readings ordered chronologically (`ASC`).
  Future<List<Biomarker>> getAllBiomarkers() {
    return (select(biomarkers)
          ..orderBy(<OrderingTerm Function($BiomarkersTable)>[
            ($BiomarkersTable tbl) => OrderingTerm.asc(tbl.measuredAt),
            ($BiomarkersTable tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();
  }

  /// Inserts a new biomarker reading and returns its row ID.
  Future<int> addBiomarker(BiomarkersCompanion entry) {
    return into(biomarkers).insert(entry);
  }

  /// Updates an existing biomarker reading identified by [id].
  Future<bool> updateBiomarker(int id, BiomarkersCompanion entry) async {
    final int rows = await (update(biomarkers)
          ..where(($BiomarkersTable tbl) => tbl.id.equals(id)))
        .write(entry);
    return rows > 0;
  }

  /// Deletes the biomarker reading with the given [id].
  Future<int> deleteBiomarker(int id) {
    return (delete(biomarkers)
          ..where(($BiomarkersTable tbl) => tbl.id.equals(id)))
        .go();
  }
}
