import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';

/// Reactively streams chronological body weight logs from Drift.
final StreamProvider<List<WeightLog>> weightHistoryProvider =
    StreamProvider<List<WeightLog>>((Ref ref) {
  return ref.watch(weightLogDaoProvider).watchWeightHistory();
});
