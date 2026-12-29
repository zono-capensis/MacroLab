import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/home_widget_service.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/calorie_and_macros_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/fasting_timer_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/hydration_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/meal_section_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/nutrition_quality_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/supplements_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/weekly_calendar_strip.dart';
import 'package:macrolab/features/food_log/data/last_used_portion_store.dart';
import 'package:macrolab/features/food_log/domain/last_used_portion.dart';
import 'package:macrolab/features/food_log/domain/macro_gap_matcher.dart';
import 'package:macrolab/features/food_log/presentation/widgets/macro_gap_matcher_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/quick_add_macros_sheet.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/progress/presentation/widgets/adaptive_coaching_card.dart';
import 'package:macrolab/features/workouts/data/formlab_import_service.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_import_sheet.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_workout_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Main daily dashboard displaying the 7-day Fitia-style adherence carousel,
/// hero calorie & macro card, hydration card, and interactive meal blocks.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _navigateToFoodSearch(
    BuildContext context, {
    required MealType mealType,
    required String dateIso,
  }) {
    final Uri uri = Uri(
      path: AppRoutes.foodSearch,
      queryParameters: <String, String>{
        'mealType': mealType.storageValue,
        'date': dateIso,
      },
    );
    context.go(uri.toString());
  }

  void _navigateToAiMealPhoto(
    BuildContext context, {
    required MealType mealType,
    required String dateIso,
    bool textMode = false,
  }) {
    final Uri uri = Uri(
      path: AppRoutes.aiMealPhoto,
      queryParameters: <String, String>{
        'mealType': mealType.storageValue,
        'date': dateIso,
        if (textMode) 'mode': 'text',
      },
    );
    context.push(uri.toString());
  }

  void _showCopyResultSnackBar(BuildContext context, int copiedCount) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String message = copiedCount > 0
        ? l10n.entriesCopiedMessage(copiedCount)
        : l10n.noEntriesToCopy;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _copyMealFromDate(
    BuildContext context,
    WidgetRef ref, {
    required String sourceDateIso,
    required String targetDateIso,
    required MealType mealType,
  }) async {
    final int copied = await ref.read(dailyLogDaoProvider).copyMealFromDate(
          sourceDateIso,
          targetDateIso,
          mealType.storageValue,
        );
    if (context.mounted) {
      _showCopyResultSnackBar(context, copied);
    }
  }

  Future<void> _copyFullDayFromDate(
    BuildContext context,
    WidgetRef ref, {
    required String sourceDateIso,
    required String targetDateIso,
  }) async {
    final int copied = await ref.read(dailyLogDaoProvider).copyFullDayFromDate(
          sourceDateIso,
          targetDateIso,
        );
    if (context.mounted) {
      _showCopyResultSnackBar(context, copied);
    }
  }

  Future<DateTime?> _pickSourceDate(
    BuildContext context,
    DateTime selectedDate,
  ) {
    final DateTime initial = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - 1,
    );
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  Future<void> _openQuickAddSheet(
    BuildContext context, {
    required MealType mealType,
    required String dateIso,
    String? initialTitle,
    double? initialCalories,
    double? initialProtein,
    double? initialCarbs,
    double? initialFats,
  }) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool saved = await showQuickAddMacrosSheet(
      context,
      mealType: mealType,
      dateIso: dateIso,
      initialTitle: initialTitle,
      initialCalories: initialCalories,
      initialProtein: initialProtein,
      initialCarbs: initialCarbs,
      initialFats: initialFats,
    );
    if (saved && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.quickAddAddedMessage)));
    }
  }

  Future<void> _persistEditedPortion(
    WidgetRef ref, {
    required LoggedFoodItem item,
    required double newQuantity,
    required double newTotalGrams,
    String? unitLabelEn,
    String? unitLabelEs,
    bool isEstimated = false,
  }) async {
    if (item.isQuickAdd) {
      await ref.read(dailyLogDaoProvider).updateQuickLogPortion(
            id: item.log.id,
            newQuantity: newQuantity,
            newTotalGrams: newTotalGrams,
          );
      return;
    }

    await ref.read(dailyLogDaoProvider).updateLog(
          id: item.log.id,
          quantity: newQuantity,
          totalGrams: newTotalGrams,
          unitLabelEn: unitLabelEn,
          unitLabelEs: unitLabelEs,
        );

    final Food? food = item.food;
    if (food != null && newQuantity > 0 && newTotalGrams > 0) {
      final String resolvedEn = unitLabelEn ?? item.log.unitLabelEn;
      final String resolvedEs = unitLabelEs ?? item.log.unitLabelEs;
      final double gramsEq = newTotalGrams / newQuantity;
      final bool isGramUnit = resolvedEn == '1 g' ||
          resolvedEn == 'g' ||
          (gramsEq - 1.0).abs() < 0.01;
      await ref.read(lastUsedPortionStoreProvider).save(
            LastUsedPortion(
              foodId: food.id,
              quantity: newQuantity,
              gramsEquivalent: isGramUnit ? 1.0 : gramsEq,
              totalGrams: newTotalGrams,
              unitLabelEn: resolvedEn,
              unitLabelEs: resolvedEs,
              isGramUnit: isGramUnit,
              isEstimated: isEstimated,
              updatedAtIso: DateTime.now().toIso8601String(),
            ),
          );
    }
  }

  static MealType _defaultMealForHour(int hour) {
    if (hour < 11) {
      return MealType.breakfast;
    }
    if (hour < 16) {
      return MealType.lunch;
    }
    if (hour < 19) {
      return MealType.snack;
    }
    return MealType.dinner;
  }

  Future<void> _openFormLabImportSheet(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final FormLabImportResult? result = await showFormLabImportSheet(context);
    if (result == null || !context.mounted) {
      return;
    }

    final String message;
    if (result.hasImported) {
      final int totalKcal = result.imported
          .fold<double>(0.0, (double s, w) => s + w.caloriasEstimadas)
          .round();
      message = l10n.formLabImportedSuccess(totalKcal);
    } else {
      message = l10n.formLabDuplicateWarning;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmAndLogExternalWater(
    BuildContext context,
    WidgetRef ref, {
    required int ml,
    required UserProfile? profile,
  }) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deepLinkConfirmTitle),
          content: Text(l10n.deepLinkConfirmWaterBody(ml)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.deepLinkConfirmAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final String todayIso = formatIsoDate(DateTime.now());
    final int insertedId = await ref.read(waterLogDaoProvider).addWater(
          date: todayIso,
          amountMl: ml,
        );
    if (ref.read(appPreferencesProvider).healthConnectEnabled) {
      unawaited(
        ref.read(healthConnectServiceProvider).writeWaterMl(ml, DateTime.now()),
      );
    }
    if (profile != null) {
      final List<WaterLog> todayWater =
          await ref.read(waterLogDaoProvider).watchWaterForDate(todayIso).first;
      final int totalMl = todayWater.fold<int>(
        0,
        (int sum, WaterLog entry) => sum + entry.amountMl,
      );
      unawaited(
        HomeWidgetService.syncWaterTotals(
          waterConsumedMl: totalMl,
          waterGoalMl: profile.dailyWaterGoalMl,
        ),
      );
    }
    if (context.mounted) {
      _showUndoSnackBar(
        context,
        ref,
        DeepLinkUndoEvent.water(logId: insertedId, waterMl: ml),
        profile: profile,
      );
    }
  }

  Future<void> _confirmAndImportFormLabDeepLink(
    BuildContext context,
    WidgetRef ref,
    FormLabWorkoutSummary summary,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deepLinkConfirmTitle),
          content: Text(
            l10n.deepLinkConfirmFormLabBody(
              summary.tipoEntreno,
              summary.duracionMinutos,
              summary.caloriasEstimadas.round(),
              summary.fecha,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.deepLinkConfirmAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final bool syncHc = ref.read(appPreferencesProvider).healthConnectEnabled;
    final FormLabImportResult result = await ref
        .read(formLabImportServiceProvider)
        .importSummary(summary, syncToHealthConnect: syncHc);
    if (!context.mounted) {
      return;
    }

    if (!result.hasImported) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.formLabDuplicateWarning)));
      return;
    }

    final int kcal = summary.caloriasEstimadas.round();
    final List<FormLabWorkoutSummary> matching = await ref
        .read(workoutLogDaoProvider)
        .getWorkoutsForDate(summary.fecha);
    final FormLabWorkoutSummary? insertedRow =
        matching.cast<FormLabWorkoutSummary?>().firstWhere(
              (FormLabWorkoutSummary? row) =>
                  row?.fingerprint == summary.fingerprint,
              orElse: () => null,
            );
    final int? insertedId = insertedRow?.id;

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          content: Text(l10n.formLabImportedSuccess(kcal)),
          action: insertedId == null
              ? null
              : SnackBarAction(
                  label: l10n.undo,
                  onPressed: () {
                    unawaited(
                      ref
                          .read(workoutLogDaoProvider)
                          .deleteWorkout(insertedId),
                    );
                  },
                ),
        ),
      );
  }

  void _showUndoSnackBar(
    BuildContext context,
    WidgetRef ref,
    DeepLinkUndoEvent event, {
    required UserProfile? profile,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String label = switch (event.kind) {
      DeepLinkUndoKind.water => l10n.quickWaterAddedMessage(event.waterMl ?? 0),
      DeepLinkUndoKind.quickCalories => l10n.deepLinkQuickCaloriesSaved(
          event.title ?? l10n.quickAddMacros,
          (event.calories ?? 0).round(),
        ),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          content: Text(label),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () {
              unawaited(() async {
                switch (event.kind) {
                  case DeepLinkUndoKind.water:
                    await ref
                        .read(waterLogDaoProvider)
                        .deleteWaterLog(event.logId);
                    if (profile != null) {
                      final String todayIso = formatIsoDate(DateTime.now());
                      final List<WaterLog> remaining = await ref
                          .read(waterLogDaoProvider)
                          .watchWaterForDate(todayIso)
                          .first;
                      final int totalMl = remaining.fold<int>(
                        0,
                        (int sum, WaterLog w) => sum + w.amountMl,
                      );
                      await HomeWidgetService.syncWaterTotals(
                        waterConsumedMl: totalMl,
                        waterGoalMl: profile.dailyWaterGoalMl,
                      );
                    }
                  case DeepLinkUndoKind.quickCalories:
                    await ref.read(dailyLogDaoProvider).deleteLog(event.logId);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text(l10n.deepLinkActionReverted)),
                    );
                }
              }());
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final String selectedDateIso = formatIsoDate(selectedDate);
    final String previousDayIso = formatIsoDate(
      DateTime(selectedDate.year, selectedDate.month, selectedDate.day - 1),
    );
    final List<DayAdherenceSummary> weekDays =
        ref.watch(weeklyAdherenceProvider).valueOrNull ??
            const <DayAdherenceSummary>[];
    final AsyncValue<DailyDashboardSummary> dashboardAsync =
        ref.watch(dailyDashboardProvider);
    final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;
    final List<SupplementDailyStatus> supplements =
        ref.watch(supplementsForDateProvider).valueOrNull ??
            const <SupplementDailyStatus>[];
    final AdaptiveCoachingRecommendation? coaching =
        ref.watch(adaptiveCoachingProvider);
    final FastingPreferences fasting =
        ref.watch(appPreferencesProvider).fasting;
    final DailyActivityMetrics? activityMetrics =
        ref.watch(dailyActivityMetricsProvider).valueOrNull;

    final DeepLinkQuickLogPayload? pendingQuickLog =
        ref.watch(pendingQuickLogProvider);
    if (pendingQuickLog != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) {
          return;
        }
        final DeepLinkQuickLogPayload? current =
            ref.read(pendingQuickLogProvider);
        if (current == null) {
          return;
        }
        if (current.type == QuickLogActionType.addWater &&
            !current.isTrustedLocalSource) {
          ref.read(pendingQuickLogProvider.notifier).state = null;
          unawaited(
            _confirmAndLogExternalWater(
              context,
              ref,
              ml: current.waterMl ?? 250,
              profile: profile,
            ),
          );
          return;
        }
        if (current.type == QuickLogActionType.quickCalories &&
            !current.allowImmediateAutoSave) {
          ref.read(pendingQuickLogProvider.notifier).state = null;
          final MealType meal = current.mealType != null
              ? MealType.fromStorage(current.mealType!)
              : _defaultMealForHour(DateTime.now().hour);
          unawaited(
            _openQuickAddSheet(
              context,
              mealType: meal,
              dateIso: formatIsoDate(DateTime.now()),
              initialTitle: current.title,
              initialCalories: current.calories,
              initialProtein: current.protein,
              initialCarbs: current.carbs,
              initialFats: current.fats,
            ),
          );
        }
      });
    }

    final FormLabWorkoutSummary? pendingFormLab =
        ref.watch(pendingFormLabSyncProvider);
    if (pendingFormLab != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) {
          return;
        }
        final FormLabWorkoutSummary? current =
            ref.read(pendingFormLabSyncProvider);
        if (current == null) {
          return;
        }
        ref.read(pendingFormLabSyncProvider.notifier).state = null;
        unawaited(_confirmAndImportFormLabDeepLink(context, ref, current));
      });
    }

    final DeepLinkUndoEvent? undoEvent = ref.watch(pendingDeepLinkUndoProvider);
    if (undoEvent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) {
          return;
        }
        final DeepLinkUndoEvent? current =
            ref.read(pendingDeepLinkUndoProvider);
        if (current == null) {
          return;
        }
        ref.read(pendingDeepLinkUndoProvider.notifier).state = null;
        _showUndoSnackBar(context, ref, current, profile: profile);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard),
        actions: <Widget>[
          Semantics(
            button: true,
            label: l10n.importFormLabWorkout,
            child: IconButton(
              tooltip: l10n.importFormLabWorkout,
              icon: const Icon(Icons.fitness_center_rounded),
              onPressed: () => _openFormLabImportSheet(context),
            ),
          ),
          Semantics(
            button: true,
            label: l10n.generateDayPlan,
            child: IconButton(
              tooltip: l10n.generateDayPlan,
              icon: const Icon(Icons.auto_awesome_rounded),
              onPressed: () => context.push(AppRoutes.smartPlan),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            sliver: SliverToBoxAdapter(
              child: WeeklyCalendarStrip(
                selectedDate: selectedDate,
                weekDays: weekDays,
                onDateSelected: (DateTime date) {
                  ref.read(selectedDateProvider.notifier).state = date;
                },
                onCopyFullDayFromYesterday: () => _copyFullDayFromDate(
                  context,
                  ref,
                  sourceDateIso: previousDayIso,
                  targetDateIso: selectedDateIso,
                ),
                onCopyFullDayFromAnotherDate: () async {
                  final DateTime? picked =
                      await _pickSourceDate(context, selectedDate);
                  if (picked != null && context.mounted) {
                    await _copyFullDayFromDate(
                      context,
                      ref,
                      sourceDateIso: formatIsoDate(picked),
                      targetDateIso: selectedDateIso,
                    );
                  }
                },
              ),
            ),
          ),
          ...dashboardAsync.when(
            loading: () => <Widget>[
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ],
            error: (Object error, StackTrace stackTrace) => <Widget>[
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.dashboardError,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
            ],
            data: (DailyDashboardSummary summary) => <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: CalorieAndMacrosCard(summary: summary),
                ),
              ),
              if (summary.consumed.calories > 0)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: NutritionQualityCard(
                      quality:
                          PredictiveAnalyticsEngine.calculateDailyQualityScore(
                        consumed: summary.consumed,
                        sodiumLimitMg: summary.sodiumLimitMg,
                      ),
                    ),
                  ),
                ),
              if (profile != null && coaching != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: AdaptiveCoachingCard(
                      profile: profile,
                      recommendation: coaching,
                    ),
                  ),
                ),
              if (fasting.isEnabled)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: FastingTimerCard(
                      fasting: fasting,
                      onStartFast: () {
                        ref.read(appPreferencesProvider.notifier).startFast();
                      },
                      onBreakFast: () {
                        ref.read(appPreferencesProvider.notifier).endFast();
                      },
                    ),
                  ),
                ),
              if (activityMetrics != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: _DailyActivityCard(metrics: activityMetrics),
                  ),
                ),
              if (summary.workouts.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: FormLabWorkoutCard(
                      workouts: summary.workouts,
                      onImportTap: () => _openFormLabImportSheet(context),
                      onDeleteWorkout: (int workoutId) async {
                        await ref
                            .read(workoutLogDaoProvider)
                            .deleteWorkout(workoutId);
                      },
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: HydrationCard(
                    consumedMl: summary.waterConsumedMl,
                    goalMl: summary.waterGoalMl,
                    progress: summary.waterProgress,
                    onAddWater: (int amountMl) async {
                      await ref.read(waterLogDaoProvider).addWater(
                            date: summary.dateIso,
                            amountMl: amountMl,
                          );
                      if (ref.read(appPreferencesProvider).healthConnectEnabled) {
                        unawaited(
                          ref
                              .read(healthConnectServiceProvider)
                              .writeWaterMl(amountMl, DateTime.now()),
                        );
                      }
                    },
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: SupplementsCard(
                    items: supplements,
                    onToggle: (int supplementId) async {
                      await ref
                          .read(supplementDaoProvider)
                          .toggleSupplementForDate(
                            supplementId: supplementId,
                            dateIso: summary.dateIso,
                          );
                    },
                    onAddSupplement: (String name, String doseLabel) async {
                      await ref.read(supplementDaoProvider).addSupplement(
                            name: name,
                            doseLabel: doseLabel,
                          );
                    },
                    onDeleteSupplement: (int supplementId) async {
                      await ref
                          .read(supplementDaoProvider)
                          .deleteSupplement(supplementId);
                    },
                  ),
                ),
              ),
              if (summary.consumed.calories <= 0)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverToBoxAdapter(
                    child: _SmartPlanBannerCard(
                      onTap: () => context.push(AppRoutes.smartPlan),
                    ),
                  ),
                )
              else if (MacroGap.fromDashboardSummary(summary).hasMeaningfulGap)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showMacroGapMatcherSheet(
                          context,
                          gap: MacroGap.fromDashboardSummary(summary),
                          mealType: MealType.snack,
                          dateIso: summary.dateIso,
                        );
                      },
                      icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                      label: Text(l10n.whatCanIEatTitle),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.separated(
                  itemCount: MealType.values.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final MealType mealType = MealType.values[index];
                    final MealSectionSummary section = summary.meals[mealType]!;

                    return MealSectionCard(
                      section: section,
                      onAddFood: () => _navigateToFoodSearch(
                        context,
                        mealType: mealType,
                        dateIso: summary.dateIso,
                      ),
                      onAiMealPhoto: () => _navigateToAiMealPhoto(
                        context,
                        mealType: mealType,
                        dateIso: summary.dateIso,
                      ),
                      onAiMealText: () => _navigateToAiMealPhoto(
                        context,
                        mealType: mealType,
                        dateIso: summary.dateIso,
                        textMode: true,
                      ),
                      onQuickAdd: () => _openQuickAddSheet(
                        context,
                        mealType: mealType,
                        dateIso: summary.dateIso,
                      ),
                      onCopyFromYesterday: () => _copyMealFromDate(
                        context,
                        ref,
                        sourceDateIso: previousDayIso,
                        targetDateIso: summary.dateIso,
                        mealType: mealType,
                      ),
                      onCopyFromAnotherDate: () async {
                        final DateTime? picked =
                            await _pickSourceDate(context, selectedDate);
                        if (picked != null && context.mounted) {
                          await _copyMealFromDate(
                            context,
                            ref,
                            sourceDateIso: formatIsoDate(picked),
                            targetDateIso: summary.dateIso,
                            mealType: mealType,
                          );
                        }
                      },
                      onUpdateQuantity: (
                        LoggedFoodItem item,
                        double newQuantity,
                        double newTotalGrams,
                      ) async {
                        await _persistEditedPortion(
                          ref,
                          item: item,
                          newQuantity: newQuantity,
                          newTotalGrams: newTotalGrams,
                        );
                      },
                      onUpdatePortion: (
                        LoggedFoodItem item,
                        double newQuantity,
                        double newTotalGrams, {
                        String? unitLabelEn,
                        String? unitLabelEs,
                        bool isEstimated = false,
                      }) async {
                        await _persistEditedPortion(
                          ref,
                          item: item,
                          newQuantity: newQuantity,
                          newTotalGrams: newTotalGrams,
                          unitLabelEn: unitLabelEn,
                          unitLabelEs: unitLabelEs,
                          isEstimated: isEstimated,
                        );
                      },
                      onDeleteLog: (int logId) async {
                        await ref.read(dailyLogDaoProvider).deleteLog(logId);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyActivityCard extends StatelessWidget {
  const _DailyActivityCard({required this.metrics});

  final DailyActivityMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.directions_walk_rounded,
              color: macroColors.protein,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.dailyActivityTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${metrics.steps} ${l10n.stepsLabel} · '
              '${metrics.activeCaloriesKcal.round()} ${l10n.kcalUnit}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: macroColors.calories,
                fontWeight: FontWeight.w700,
                fontFeatures: kTabularFigures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmartPlanBannerCard extends StatelessWidget {
  const _SmartPlanBannerCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.generateDayPlan,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.generateDayPlanDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
