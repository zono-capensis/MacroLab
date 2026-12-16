import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/calorie_and_macros_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/hydration_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/meal_section_card.dart';
import 'package:macrolab/features/dashboard/presentation/widgets/weekly_calendar_strip.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final List<DayAdherenceSummary> weekDays =
        ref.watch(weeklyAdherenceProvider).valueOrNull ??
            const <DayAdherenceSummary>[];
    final AsyncValue<DailyDashboardSummary> dashboardAsync =
        ref.watch(dailyDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.generateDayPlan,
            icon: const Icon(Icons.auto_awesome_rounded),
            onPressed: () => context.push(AppRoutes.smartPlan),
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
                      onUpdateQuantity: (
                        LoggedFoodItem item,
                        double newQuantity,
                        double newTotalGrams,
                      ) async {
                        await ref.read(dailyLogDaoProvider).updateLog(
                              id: item.log.id,
                              quantity: newQuantity,
                              totalGrams: newTotalGrams,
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
