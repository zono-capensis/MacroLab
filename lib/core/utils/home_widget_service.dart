import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'package:macrolab/core/services/wear_os_bridge_service.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

/// Synchronizes today's calorie, macro, and hydration totals to the native
/// Android home screen AppWidget (`MacroLabWidgetProvider`) and forwards the
/// compact daily summary to [WearOsBridgeService]. Safely no-ops on
/// Linux/Desktop and web.
abstract final class HomeWidgetService {
  static const String androidProviderName = 'MacroLabWidgetProvider';

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static Future<void> syncDashboardSummary(
    DailyDashboardSummary summary, {
    int? waterConsumedMl,
    int? waterGoalMl,
    WearOsBridgeService? wearBridge,
  }) async {
    if (!isSupported) {
      return;
    }

    try {
      final List<Future<bool?>> writes = <Future<bool?>>[
        HomeWidget.saveWidgetData<String>('date_iso', summary.dateIso),
        HomeWidget.saveWidgetData<int>(
          'calories_remaining',
          summary.remainingCalories.round(),
        ),
        HomeWidget.saveWidgetData<int>(
          'calories_consumed',
          summary.consumed.calories.round(),
        ),
        HomeWidget.saveWidgetData<int>(
          'calories_goal',
          summary.target.calories.round(),
        ),
        HomeWidget.saveWidgetData<bool>(
          'is_over_calories',
          summary.isOverCalories,
        ),
        HomeWidget.saveWidgetData<int>(
          'protein_consumed',
          summary.consumed.proteinGrams.round(),
        ),
        HomeWidget.saveWidgetData<int>(
          'protein_goal',
          summary.target.proteinGrams.round(),
        ),
        HomeWidget.saveWidgetData<int>(
          'carbs_consumed',
          summary.consumed.carbsGrams.round(),
        ),
        HomeWidget.saveWidgetData<int>(
          'carbs_goal',
          summary.target.carbsGrams.round(),
        ),
        HomeWidget.saveWidgetData<int>(
          'fats_consumed',
          summary.consumed.fatsGrams.round(),
        ),
        HomeWidget.saveWidgetData<int>(
          'fats_goal',
          summary.target.fatsGrams.round(),
        ),
      ];

      if (waterConsumedMl != null) {
        writes.add(
          HomeWidget.saveWidgetData<int>('water_consumed_ml', waterConsumedMl),
        );
      }
      if (waterGoalMl != null) {
        writes.add(
          HomeWidget.saveWidgetData<int>('water_goal_ml', waterGoalMl),
        );
      }

      await Future.wait<bool?>(writes);
      await HomeWidget.updateWidget(androidName: androidProviderName);

      final WearOsBridgeService bridge = wearBridge ?? WearOsBridgeService();
      unawaited(
        bridge.syncDailySummary(
          WearDailySummaryPayload(
            dateIso: summary.dateIso,
            caloriesRemaining: summary.remainingCalories.round(),
            caloriesConsumed: summary.consumed.calories.round(),
            caloriesGoal: summary.target.calories.round(),
            proteinConsumedGrams: summary.consumed.proteinGrams.round(),
            proteinGoalGrams: summary.target.proteinGrams.round(),
            waterConsumedMl: waterConsumedMl ?? 0,
            waterGoalMl: waterGoalMl ?? 2500,
            updatedAtIso: DateTime.now().toIso8601String(),
          ),
        ),
      );
    } catch (e, st) {
      AppLogger.error(
        'HomeWidgetService',
        e,
        st,
        'Failed syncing dashboard summary to home widget',
      );
    }
  }

  /// Updates only the hydration totals on the Android home widget.
  static Future<void> syncWaterTotals({
    required int waterConsumedMl,
    required int waterGoalMl,
  }) async {
    if (!isSupported) {
      return;
    }
    try {
      await Future.wait<bool?>(<Future<bool?>>[
        HomeWidget.saveWidgetData<int>('water_consumed_ml', waterConsumedMl),
        HomeWidget.saveWidgetData<int>('water_goal_ml', waterGoalMl),
      ]);
      await HomeWidget.updateWidget(androidName: androidProviderName);
    } catch (e, st) {
      AppLogger.error(
        'HomeWidgetService',
        e,
        st,
        'Failed syncing water totals to home widget',
      );
    }
  }
}
