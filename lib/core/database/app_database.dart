import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/daos/food_dao.dart';
import 'package:macrolab/core/database/daos/user_profile_dao.dart';
import 'package:macrolab/core/database/daos/weight_log_dao.dart';
import 'package:macrolab/core/database/database_seeder.dart';
import 'package:macrolab/core/database/tables/daily_logs.dart';
import 'package:macrolab/core/database/tables/food_units.dart';
import 'package:macrolab/core/database/tables/foods.dart';
import 'package:macrolab/core/database/tables/user_profiles.dart';
import 'package:macrolab/core/database/tables/weight_logs.dart';

part 'app_database.g.dart';

/// Local offline-first SQLite database for MacroLab managed by Drift.
@DriftDatabase(
  tables: <Type>[
    UserProfiles,
    Foods,
    FoodUnits,
    DailyLogs,
    WeightLogs,
  ],
  daos: <Type>[
    UserProfileDao,
    FoodDao,
    DailyLogDao,
    WeightLogDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await DatabaseSeeder(this).seed();
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'macrolab_db');
  }
}
