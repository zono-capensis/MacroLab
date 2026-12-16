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

/// Reactively combines [userProfileProvider] and [DailyLogDao.watchLogsForDate]
/// to emit a computed [DailyDashboardSummary] for the selected day.
final StreamProvider<DailyDashboardSummary> dailyDashboardProvider =
    StreamProvider<DailyDashboardSummary>((Ref ref) {
  final String dateIso = ref.watch(selectedDateIsoProvider);
  final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
  final DailyLogDao logDao = ref.watch(dailyLogDaoProvider);

  return logDao.watchLogsForDate(dateIso).map((List<DailyLogWithFood> logs) {
    return buildDailyDashboardSummary(
      dateIso: dateIso,
      profile: profile,
      logs: logs,
    );
  });
});
