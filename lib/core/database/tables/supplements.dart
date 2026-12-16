import 'package:drift/drift.dart';

/// Stores user-configured daily supplements (e.g. Creatine 5g, Whey Protein).
class Supplements extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get doseLabel => text()();

  BoolColumn get isActive =>
      boolean().withDefault(const Constant<bool>(true))();
}
