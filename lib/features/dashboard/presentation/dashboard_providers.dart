import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

/// Currently selected local calendar date on the dashboard.
final StateProvider<DateTime> selectedDateProvider = StateProvider<DateTime>(
  (Ref ref) => normalizeLocalDate(DateTime.now()),
);

/// Local ISO-8601 (`YYYY-MM-DD`) string for [selectedDateProvider].
final Provider<String> selectedDateIsoProvider = Provider<String>(
  (Ref ref) => formatIsoDate(ref.watch(selectedDateProvider)),
);

/// Reactively observes hydration entries for [selectedDateIsoProvider].
final StreamProvider<List<WaterLog>> waterLogsForDateProvider =
    StreamProvider<List<WaterLog>>((Ref ref) {
  final String dateIso = ref.watch(selectedDateIsoProvider);
  return ref.watch(waterLogDaoProvider).watchWaterForDate(dateIso);
});

/// Reactively combines [userProfileProvider], [waterLogsForDateProvider], and
/// [DailyLogDao.watchLogsForDate] to emit a [DailyDashboardSummary].
final StreamProvider<DailyDashboardSummary> dailyDashboardProvider =
    StreamProvider<DailyDashboardSummary>((Ref ref) {
  final String dateIso = ref.watch(selectedDateIsoProvider);
  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  final List<WaterLog> waterLogs =
      ref.watch(waterLogsForDateProvider).valueOrNull ?? const <WaterLog>[];
  final DailyLogDao logDao = ref.watch(dailyLogDaoProvider);

  return logDao.watchLogsForDate(dateIso).map((List<DailyLogWithFood> logs) {
    return buildDailyDashboardSummary(
      dateIso: dateIso,
      profile: profile,
      logs: logs,
      waterLogs: waterLogs,
    );
  });
});
