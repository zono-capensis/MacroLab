import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';

/// Synchronizes today's calorie and macro totals to the native Android home
/// screen AppWidget (`MacroLabWidgetProvider`). Safely no-ops on Linux/Desktop
/// and web.
abstract final class HomeWidgetService {
  static const String androidProviderName = 'MacroLabWidgetProvider';

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static Future<void> syncDashboardSummary(
    DailyDashboardSummary summary,
  ) async {
    if (!isSupported) {
      return;
    }

    try {
      await Future.wait<bool?>(<Future<bool?>>[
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
      ]);

      await HomeWidget.updateWidget(androidName: androidProviderName);
    } catch (_) {
      // Never block or crash dashboard streams if the launcher widget isn't pinned.
    }
  }
}
