import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/data/cheflab_handoff_service.dart';
import 'package:macrolab/features/smart_plan/domain/smart_meal_planner.dart';
import 'package:macrolab/features/smart_plan/presentation/shopping_list_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Fitia Smart-inspired offline meal plan generator screen with per-food
/// Lock and Swap actions and one-tap application to the selected day's diary.
class SmartPlanScreen extends ConsumerStatefulWidget {
  const SmartPlanScreen({super.key});

  @override
  ConsumerState<SmartPlanScreen> createState() => _SmartPlanScreenState();
}

class _SmartPlanScreenState extends ConsumerState<SmartPlanScreen> {
  List<Food> _availableFoods = const <Food>[];
  SmartMealPlan? _plan;
  bool _isLoading = true;
  bool _isApplying = false;
  int _seedCounter = 1;

  @override
  void initState() {
    super.initState();
    _loadAndGenerate();
  }

  MacroTargets _targetsFromProfile(UserProfile profile) {
    return MacroTargets(
      calories: profile.dailyCalories,
      proteinGrams: profile.proteinGrams,
      carbsGrams: profile.carbsGrams,
      fatsGrams: profile.fatsGrams,
      bmr: profile.dailyCalories,
      tdee: profile.dailyCalories,
      waterGoalMl: profile.dailyWaterGoalMl,
    );
  }

  Future<void> _loadAndGenerate() async {
    setState(() => _isLoading = true);
    try {
      final UserProfile? profile =
          ref.read(userProfileProvider).valueOrNull ??
              await ref.read(userProfileDaoProvider).getProfile();
      final List<Food> foods = await ref.read(foodDaoProvider).searchFoods('');

      if (!mounted) {
        return;
      }

      if (profile == null || foods.isEmpty) {
        setState(() {
          _availableFoods = foods;
          _plan = null;
          _isLoading = false;
        });
        return;
      }

      final SmartMealPlan generated = SmartMealPlanner.generatePlan(
        targets: _targetsFromProfile(profile),
        availableFoods: foods,
        seed: DateTime.now().millisecondsSinceEpoch,
      );

      setState(() {
        _availableFoods = foods;
        _plan = generated;
        _isLoading = false;
      });
    } catch (e, st) {
      AppLogger.error(
        'SmartPlanScreen',
        e,
        st,
        'Failed generating smart meal plan',
      );
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _regeneratePlan() {
    final SmartMealPlan? current = _plan;
    if (current == null || _availableFoods.isEmpty) {
      return;
    }

    final List<PlannedMealItem> locked = current.allItems
        .where((PlannedMealItem item) => item.isLocked)
        .toList();

    _seedCounter++;
    final SmartMealPlan next = SmartMealPlanner.generatePlan(
      targets: current.targets,
      availableFoods: _availableFoods,
      lockedItems: locked,
      seed: DateTime.now().millisecondsSinceEpoch + (_seedCounter * 97),
    );
    setState(() => _plan = next);
  }

  void _toggleLock(MealType mealType, int itemIndex) {
    final SmartMealPlan? current = _plan;
    if (current == null) {
      return;
    }

    final Map<MealType, PlannedMeal> updatedMeals = <MealType, PlannedMeal>{};
    for (final MealType meal in MealType.values) {
      final PlannedMeal existing = current.meals[meal]!;
      if (meal != mealType) {
        updatedMeals[meal] = existing;
      } else {
        final List<PlannedMealItem> nextItems = <PlannedMealItem>[
          for (int i = 0; i < existing.items.length; i++)
            i == itemIndex
                ? existing.items[i]
                    .copyWith(isLocked: !existing.items[i].isLocked)
                : existing.items[i],
        ];
        updatedMeals[meal] = PlannedMeal(
          mealType: meal,
          items: List<PlannedMealItem>.unmodifiable(nextItems),
          totals: existing.totals,
        );
      }
    }

    setState(() {
      _plan = SmartMealPlan(
        meals: Map<MealType, PlannedMeal>.unmodifiable(updatedMeals),
        targets: current.targets,
        totals: current.totals,
      );
    });
  }

  void _swapItem(MealType mealType, int itemIndex) {
    final SmartMealPlan? current = _plan;
    if (current == null || _availableFoods.isEmpty) {
      return;
    }

    _seedCounter++;
    final SmartMealPlan updated = SmartMealPlanner.swapItem(
      currentPlan: current,
      mealType: mealType,
      itemIndex: itemIndex,
      availableFoods: _availableFoods,
      seed: DateTime.now().millisecondsSinceEpoch + (_seedCounter * 131),
    );
    setState(() => _plan = updated);
  }

  Future<void> _applyPlanToToday() async {
    final SmartMealPlan? current = _plan;
    if (current == null || _isApplying) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String dateIso = ref.read(selectedDateIsoProvider);
    final AppDatabase db = ref.read(appDatabaseProvider);

    setState(() => _isApplying = true);
    try {
      await db.transaction(() async {
        for (final PlannedMealItem item in current.allItems) {
          await db.dailyLogDao.addLog(
            DailyLogsCompanion.insert(
              logDate: dateIso,
              mealType: item.mealType.storageValue,
              foodId: Value<int?>(item.food.id),
              quantity: item.quantity,
              unitLabelEn: item.unitLabelEn,
              unitLabelEs: item.unitLabelEs,
              totalGrams: item.grams,
            ),
          );
        }
      });

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.planAppliedMessage)));
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) {
        setState(() => _isApplying = false);
      }
    }
  }

  Future<void> _openChefLabForPlan(SmartMealPlan plan) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ChefLabLaunchStatus status =
        await ChefLabHandoffService.openChefLabRecipes(
      targetCalories: plan.targets.calories,
      targetProteinGrams: plan.targets.proteinGrams,
      targetCarbsGrams: plan.targets.carbsGrams,
      targetFatsGrams: plan.targets.fatsGrams,
    );
    if (!mounted || status == ChefLabLaunchStatus.launched) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.chefLabNotInstalledMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final SmartMealPlan? plan = _plan;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.smartPlanTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.generateShoppingList,
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: plan == null || _isApplying
                ? null
                : () => showShoppingListSheet(context, plan: plan),
          ),
          IconButton(
            tooltip: l10n.regeneratePlan,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: plan == null || _isApplying ? null : _regeneratePlan,
          ),
        ],
      ),
      bottomNavigationBar: plan == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: _isApplying
                          ? null
                          : () => showShoppingListSheet(context, plan: plan),
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: Text(l10n.generateShoppingList),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _isApplying ? null : _applyPlanToToday,
                      icon: _isApplying
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline_rounded),
                      label: Text(l10n.applyPlanToDay),
                    ),
                  ],
                ),
              ),
            ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : plan == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.smartPlanNoProfile,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: <Widget>[
                    _PlanSummaryCard(plan: plan),
                    const SizedBox(height: 16),
                    for (final MealType meal in MealType.values) ...<Widget>[
                      _PlannedMealCard(
                        plannedMeal: plan.meals[meal]!,
                        onToggleLock: (int idx) => _toggleLock(meal, idx),
                        onSwap: (int idx) => _swapItem(meal, idx),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              l10n.chefLabHandoffSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => _openChefLabForPlan(plan),
                              icon: const Icon(
                                Icons.restaurant_rounded,
                                size: 18,
                              ),
                              label: Text(l10n.chefLabFindRecipeButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _PlanSummaryCard extends StatelessWidget {
  const _PlanSummaryCard({required this.plan});

  final SmartMealPlan plan;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  l10n.planSummaryTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${plan.totals.calories.round()} / '
                  '${plan.targets.calories.round()} ${l10n.kcalUnit}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _TargetComparisonBadge(
                    label: l10n.protein,
                    actual: plan.totals.proteinGrams.round(),
                    target: plan.targets.proteinGrams.round(),
                    unit: l10n.gramsShort,
                    color: macroColors.protein,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TargetComparisonBadge(
                    label: l10n.carbs,
                    actual: plan.totals.carbsGrams.round(),
                    target: plan.targets.carbsGrams.round(),
                    unit: l10n.gramsShort,
                    color: macroColors.carbs,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TargetComparisonBadge(
                    label: l10n.fats,
                    actual: plan.totals.fatsGrams.round(),
                    target: plan.targets.fatsGrams.round(),
                    unit: l10n.gramsShort,
                    color: macroColors.fats,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetComparisonBadge extends StatelessWidget {
  const _TargetComparisonBadge({
    required this.label,
    required this.actual,
    required this.target,
    required this.unit,
    required this.color,
  });

  final String label;
  final int actual;
  final int target;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$actual / $target$unit',
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlannedMealCard extends StatelessWidget {
  const _PlannedMealCard({
    required this.plannedMeal,
    required this.onToggleLock,
    required this.onSwap,
  });

  final PlannedMeal plannedMeal;
  final ValueChanged<int> onToggleLock;
  final ValueChanged<int> onSwap;

  String _mealTitle(AppLocalizations l10n) {
    return switch (plannedMeal.mealType) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

  IconData _mealIcon() {
    return switch (plannedMeal.mealType) {
      MealType.breakfast => Icons.wb_sunny_rounded,
      MealType.lunch => Icons.restaurant_rounded,
      MealType.dinner => Icons.nights_stay_rounded,
      MealType.snack => Icons.local_cafe_rounded,
    };
  }

  Color _mealAccent(MacroColors macroColors) {
    return switch (plannedMeal.mealType) {
      MealType.breakfast => macroColors.carbs,
      MealType.lunch => macroColors.calories,
      MealType.dinner => macroColors.fats,
      MealType.snack => macroColors.protein,
    };
  }

  String _portionSubtitle(
    PlannedMealItem item,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final String gramsText = '${item.grams.round()} ${l10n.gramsShort}';
    if (item.unitLabelEn != '1 g') {
      final String qtyText = item.quantity == item.quantity.roundToDouble()
          ? item.quantity.round().toString()
          : item.quantity.toStringAsFixed(1);
      return '$qtyText × ${item.localizedUnit(languageCode)} · $gramsText';
    }
    return gramsText;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final Color accent = _mealAccent(macroColors);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_mealIcon(), size: 18, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _mealTitle(l10n),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${plannedMeal.totals.calories.round()} ${l10n.kcalUnit}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          for (int i = 0; i < plannedMeal.items.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colorScheme.outlineVariant,
              ),
            _PlannedItemRow(
              item: plannedMeal.items[i],
              portionText: _portionSubtitle(
                plannedMeal.items[i],
                languageCode,
                l10n,
              ),
              languageCode: languageCode,
              onToggleLock: () => onToggleLock(i),
              onSwap: () => onSwap(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlannedItemRow extends StatelessWidget {
  const _PlannedItemRow({
    required this.item,
    required this.portionText,
    required this.languageCode,
    required this.onToggleLock,
    required this.onSwap,
  });

  final PlannedMealItem item;
  final String portionText;
  final String languageCode;
  final VoidCallback onToggleLock;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Container(
      color: item.isLocked
          ? colorScheme.primary.withValues(alpha: 0.08)
          : Colors.transparent,
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.localizedName(languageCode),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$portionText · ${item.calories.round()} ${l10n.kcalUnit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: item.isLocked ? l10n.unlockFood : l10n.lockFood,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              item.isLocked
                  ? Icons.lock_rounded
                  : Icons.lock_open_rounded,
              size: 19,
              color: item.isLocked
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            onPressed: onToggleLock,
          ),
          IconButton(
            tooltip: l10n.swapFood,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.sync_rounded,
              size: 19,
              color: colorScheme.onSurfaceVariant,
            ),
            onPressed: onSwap,
          ),
        ],
      ),
    );
  }
}
