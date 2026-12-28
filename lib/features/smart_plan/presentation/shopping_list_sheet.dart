import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/smart_plan/domain/shopping_list_generator.dart';
import 'package:macrolab/features/smart_plan/domain/smart_meal_planner.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Opens the interactive multi-day grocery checklist sheet for [plan].
Future<void> showShoppingListSheet(
  BuildContext context, {
  required SmartMealPlan plan,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (BuildContext context, ScrollController scrollController) {
          return ShoppingListSheet(
            plan: plan,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

/// Interactive checklist aggregating a [SmartMealPlan] across 1 to 7 days with
/// live check-off toggles and one-tap clipboard export.
class ShoppingListSheet extends ConsumerStatefulWidget {
  const ShoppingListSheet({
    super.key,
    required this.plan,
    this.scrollController,
    this.initialPreferredUnits,
  });

  final SmartMealPlan plan;
  final ScrollController? scrollController;
  final Map<int, FoodUnit>? initialPreferredUnits;

  @override
  ConsumerState<ShoppingListSheet> createState() => _ShoppingListSheetState();
}

class _ShoppingListSheetState extends ConsumerState<ShoppingListSheet> {
  int _selectedDays = 5;
  final Set<int> _checkedFoodIds = <int>{};
  Map<int, FoodUnit> _preferredUnits = const <int, FoodUnit>{};

  @override
  void initState() {
    super.initState();
    if (widget.initialPreferredUnits != null) {
      _preferredUnits = widget.initialPreferredUnits!;
    } else {
      _loadPreferredUnits();
    }
  }

  Future<void> _loadPreferredUnits() async {
    final Set<int> uniqueIds = widget.plan.allItems
        .map((PlannedMealItem e) => e.food.id)
        .toSet();
    final Map<int, FoodUnit> loaded = <int, FoodUnit>{};
    for (final int id in uniqueIds) {
      try {
        final List<FoodUnit> units =
            await ref.read(foodDaoProvider).getUnitsForFood(id);
        if (units.isNotEmpty) {
          loaded[id] = units.first;
        }
      } catch (e, st) {
        AppLogger.error(
          'ShoppingListSheet',
          e,
          st,
          'Failed loading preferred units for foodId=$id',
        );
      }
    }
    if (mounted && loaded.isNotEmpty) {
      setState(() => _preferredUnits = loaded);
    }
  }

  String _categoryLabel(String category, AppLocalizations l10n) {
    return switch (category) {
      'protein' => l10n.categoryProtein,
      'carb' => l10n.categoryCarb,
      'fat' => l10n.categoryFats,
      'veggie_fruit' => l10n.categoryVeggieFruit,
      'complete_meals' => l10n.categoryCompleteMeals,
      _ => l10n.categoryDairyOther,
    };
  }

  Future<void> _copyToClipboard(
    List<ShoppingListItem> items,
    AppLocalizations l10n,
    String languageCode,
  ) async {
    final String text = ShoppingListGenerator.formatAsPlainText(
      items: items,
      header: '${l10n.shoppingListTitle} (${l10n.daysCountLabel(_selectedDays)})',
      languageCode: languageCode,
      checkedFoodIds: _checkedFoodIds,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.shoppingListCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final String languageCode = Localizations.localeOf(context).languageCode;

    final List<ShoppingListItem> items = ShoppingListGenerator.generate(
      plan: widget.plan,
      days: _selectedDays,
      preferredUnits: _preferredUnits,
    );
    final int remainingCount = items
        .where((ShoppingListItem item) => !_checkedFoodIds.contains(item.food.id))
        .length;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.shoppingListTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        remainingCount == 0
                            ? l10n.shoppingListAllChecked
                            : l10n.itemsRemainingLabel(
                                remainingCount,
                                items.length,
                              ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: remainingCount == 0
                              ? MacroColors.of(context).calories
                              : colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onPressed: items.isEmpty
                      ? null
                      : () => _copyToClipboard(items, l10n, languageCode),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(l10n.copyShoppingList),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.shoppingListDaysLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List<Widget>.generate(7, (int index) {
                      final int dayCount = index + 1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(l10n.daysCountLabel(dayCount)),
                          selected: _selectedDays == dayCount,
                          onSelected: (_) {
                            setState(() => _selectedDays = dayCount);
                          },
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          Expanded(
            child: ListView.separated(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colorScheme.outlineVariant,
              ),
              itemBuilder: (BuildContext context, int index) {
                final ShoppingListItem item = items[index];
                final bool isChecked = _checkedFoodIds.contains(item.food.id);
                final String? household =
                    item.formattedHouseholdSummary(languageCode);
                final String categoryLabel =
                    _categoryLabel(item.food.category, l10n);

                return CheckboxListTile(
                  value: isChecked,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    item.localizedName(languageCode),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: isChecked ? TextDecoration.lineThrough : null,
                      color: isChecked
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    household != null
                        ? '$categoryLabel · $household'
                        : categoryLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                  secondary: Text(
                    item.formattedWeight(),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isChecked
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.primary,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                  onChanged: (bool? checked) {
                    setState(() {
                      if (checked == true) {
                        _checkedFoodIds.add(item.food.id);
                      } else {
                        _checkedFoodIds.remove(item.food.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
