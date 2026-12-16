import 'package:drift/drift.dart';

import 'package:macrolab/core/database/tables/supplements.dart';

/// Records daily completion check-offs for [Supplements] entries.
class SupplementLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Foreign key referencing [Supplements.id] (enforced via table-level
  /// `ON DELETE CASCADE` constraint in [customConstraints]).
  IntColumn get supplementId => integer()();

  /// Local ISO-8601 date string (`YYYY-MM-DD`).
  TextColumn get logDate => text()();

  @override
  List<String> get customConstraints => <String>[
        'FOREIGN KEY (supplement_id) REFERENCES supplements (id) ON DELETE CASCADE',
      ];
}
