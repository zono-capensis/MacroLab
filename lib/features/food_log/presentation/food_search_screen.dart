import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';
import 'package:macrolab/features/food_log/data/last_used_portion_store.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/domain/last_used_portion.dart';
import 'package:macrolab/features/food_log/domain/macro_gap_matcher.dart';
import 'package:macrolab/features/food_log/presentation/food_log_providers.dart';
import 'package:macrolab/features/food_log/presentation/widgets/food_search_header.dart';
import 'package:macrolab/features/food_log/presentation/widgets/food_search_tabs.dart';
import 'package:macrolab/features/food_log/presentation/widgets/macro_gap_matcher_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/quick_add_macros_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/recipe_action_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/voice_meal_log_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Fitia-inspired fast food search screen featuring a top meal selector,
/// instant offline + Open Food Facts online search, barcode scanner,
/// 4 quick tabs (Recent, Frequent, My Foods, My Meals), and 1-tap `+` logging
/// with instant Undo SnackBars.
class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({
    super.key,
    this.initialMealType,
    this.initialDateIso,
  });

  final String? initialMealType;
  final String? initialDateIso;

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  late final TabController _tabController;
  late MealType _selectedMealType;
  String _query = '';

  bool _isSearchingOnline = false;
  bool _hasSearchedOnline = false;
  OnlineSearchException? _onlineSearchError;
  List<OnlineFoodCandidate> _onlineResults = const <OnlineFoodCandidate>[];

  bool get _openedFromDashboardMeal => widget.initialMealType != null;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _tabController = TabController(length: 4, vsync: this)
      ..addListener(() {
        if (mounted) {
          setState(() {});
        }
      });
    _selectedMealType = widget.initialMealType != null
        ? MealType.fromStorage(widget.initialMealType!)
        : MealType.breakfast;
  }

  @override
  void didUpdateWidget(covariant FoodSearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialMealType != null &&
        widget.initialMealType != oldWidget.initialMealType) {
      _selectedMealType = MealType.fromStorage(widget.initialMealType!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _resetOnlineSearchState() {
    _isSearchingOnline = false;
    _hasSearchedOnline = false;
    _onlineSearchError = null;
    _onlineResults = const <OnlineFoodCandidate>[];
  }

  Future<void> _onFoodTapped(Food food, String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool added = await showPortionSelectorSheet(
      context,
      food: food,
      mealType: _selectedMealType,
      dateIso: targetDateIso,
    );

    if (!mounted || !added) {
      return;
    }

    if (_openedFromDashboardMeal) {
      context.go(AppRoutes.dashboard);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.foodAddedMessage)));
    }
  }

  /// Logs 1 remembered serving (if available) or default serving (first
  /// household unit or 100 g) in one tap and displays a discrete SnackBar with
  /// an Undo action.
  Future<void> _quickAddFood(Food food, String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final LastUsedPortion? lastUsed =
        await ref.read(lastUsedPortionStoreProvider).getForFood(food.id);

    final double quantity;
    final String unitEn;
    final String unitEs;
    final double totalGrams;

    if (lastUsed != null && lastUsed.isValid) {
      quantity = lastUsed.quantity;
      unitEn = lastUsed.unitLabelEn;
      unitEs = lastUsed.unitLabelEs;
      if (FoodPortionCalculator.supportsPreparationToggle(food) &&
          lastUsed.preparationState != null) {
        final PreparationState state = lastUsed.preparationState == 'raw'
            ? PreparationState.raw
            : PreparationState.cooked;
        totalGrams = FoodPortionCalculator.convertToStoredGrams(
          food: food,
          enteredGrams: lastUsed.totalGrams,
          selectedState: state,
        );
      } else {
        totalGrams = lastUsed.totalGrams;
      }
    } else {
      final List<FoodUnit> units =
          await ref.read(foodDaoProvider).getUnitsForFood(food.id);
      quantity = 1.0;
      unitEn = units.isNotEmpty ? units.first.unitNameEn : '100 g';
      unitEs = units.isNotEmpty ? units.first.unitNameEs : '100 g';
      totalGrams = units.isNotEmpty ? units.first.gramsEquivalent : 100.0;
    }

    final int insertedId = await ref.read(dailyLogDaoProvider).addLog(
          DailyLogsCompanion.insert(
            logDate: targetDateIso,
            mealType: _selectedMealType.storageValue,
            foodId: Value<int?>(food.id),
            quantity: quantity,
            unitLabelEn: unitEn,
            unitLabelEs: unitEs,
            totalGrams: totalGrams,
          ),
        );

    if (lastUsed == null) {
      await ref.read(lastUsedPortionStoreProvider).save(
            LastUsedPortion(
              foodId: food.id,
              quantity: quantity,
              gramsEquivalent: totalGrams,
              totalGrams: totalGrams,
              unitLabelEn: unitEn,
              unitLabelEs: unitEs,
              updatedAtIso: DateTime.now().toIso8601String(),
            ),
          );
    }

    if (!mounted) {
      return;
    }

    final String foodName = languageCode == 'es' ? food.nameEs : food.nameEn;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text('$foodName · ${l10n.quickAddedMessage}'),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () {
              ref.read(dailyLogDaoProvider).deleteLog(insertedId);
            },
          ),
        ),
      );
  }

  /// Logs 1 serving of a saved recipe in one tap with an Undo SnackBar.
  Future<void> _quickAddRecipe(
    RecipeWithItems recipeWithItems,
    String targetDateIso, {
    double servingsMultiplier = 1.0,
  }) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String languageCode = Localizations.localeOf(context).languageCode;

    final List<int> insertedIds =
        await ref.read(recipeDaoProvider).logRecipeToMeal(
              recipeId: recipeWithItems.recipe.id,
              dateIso: targetDateIso,
              mealType: _selectedMealType.storageValue,
              servingsMultiplier: servingsMultiplier,
            );

    if (!mounted || insertedIds.isEmpty) {
      return;
    }

    final String recipeName = recipeWithItems.localizedName(languageCode);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text('$recipeName · ${l10n.recipeLoggedMessage}'),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              for (final int id in insertedIds) {
                await ref.read(dailyLogDaoProvider).deleteLog(id);
              }
            },
          ),
        ),
      );
  }

  Future<void> _onRecipeTapped(
    RecipeWithItems recipeWithItems,
    String targetDateIso,
  ) async {
    final ({bool byCookedGrams, double value})? choice =
        await showModalBottomSheet<({bool byCookedGrams, double value})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return RecipeActionSheet(
          recipeWithItems: recipeWithItems,
          onEdit: () {
            Navigator.of(sheetContext).pop();
            context.push(AppRoutes.createRecipe, extra: recipeWithItems);
          },
          onDelete: () async {
            Navigator.of(sheetContext).pop();
            await _confirmDeleteRecipe(recipeWithItems);
          },
        );
      },
    );

    if (choice == null || choice.value <= 0 || !mounted) {
      return;
    }

    if (choice.byCookedGrams) {
      final AppLocalizations l10n = AppLocalizations.of(context)!;
      final String languageCode = Localizations.localeOf(context).languageCode;
      final List<int> insertedIds =
          await ref.read(recipeDaoProvider).logRecipeByCookedGrams(
                recipeId: recipeWithItems.recipe.id,
                dateIso: targetDateIso,
                mealType: _selectedMealType.storageValue,
                servedCookedGrams: choice.value,
              );
      if (!mounted || insertedIds.isEmpty) {
        return;
      }
      final String recipeName = recipeWithItems.localizedName(languageCode);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 3),
            content: Text('$recipeName · ${l10n.recipeLoggedMessage}'),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () async {
                for (final int id in insertedIds) {
                  await ref.read(dailyLogDaoProvider).deleteLog(id);
                }
              },
            ),
          ),
        );
    } else {
      await _quickAddRecipe(
        recipeWithItems,
        targetDateIso,
        servingsMultiplier: choice.value,
      );
    }
  }

  Future<void> _confirmDeleteRecipe(RecipeWithItems recipeWithItems) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteRecipeTitle),
          content: Text(l10n.deleteRecipeConfirm),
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
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(recipeDaoProvider).deleteRecipe(recipeWithItems.recipe.id);
    }
  }

  Future<void> _onVoiceLogPressed(String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool saved = await showVoiceMealLogSheet(
      context,
      mealType: _selectedMealType,
      dateIso: targetDateIso,
    );
    if (!mounted || !saved) {
      return;
    }

    if (_openedFromDashboardMeal) {
      context.go(AppRoutes.dashboard);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.foodAddedMessage)));
    }
  }

  Future<void> _onMacroGapPressed(String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final DailyDashboardSummary? summary =
        ref.read(dailyDashboardProvider).valueOrNull;
    if (summary == null) {
      return;
    }
    final MacroGap gap = MacroGap.fromDashboardSummary(summary);
    final bool added = await showMacroGapMatcherSheet(
      context,
      gap: gap,
      mealType: _selectedMealType,
      dateIso: targetDateIso,
    );
    if (!mounted || !added) {
      return;
    }

    if (_openedFromDashboardMeal) {
      context.go(AppRoutes.dashboard);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.foodAddedMessage)));
    }
  }

  Future<void> _onQuickAddMacrosPressed(String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool saved = await showQuickAddMacrosSheet(
      context,
      mealType: _selectedMealType,
      dateIso: targetDateIso,
    );
    if (!mounted || !saved) {
      return;
    }

    if (_openedFromDashboardMeal) {
      context.go(AppRoutes.dashboard);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.quickAddAddedMessage)));
    }
  }

  Future<void> _onScanBarcodePressed(String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final BarcodeLookupResult? result =
        await context.push<BarcodeLookupResult>(AppRoutes.scanBarcode);

    if (!mounted || result == null) {
      return;
    }

    if (result.found && result.food != null) {
      await _onFoodTapped(result.food!, targetDateIso);
      return;
    }

    if (result.barcode.isNotEmpty) {
      final String message = result.usdaDemoKeyRateLimited
          ? l10n.usdaDemoKeyRateLimitedError
          : l10n.productNotFoundOffline;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      final Uri createUri = Uri(
        path: AppRoutes.createFood,
        queryParameters: <String, String>{'barcode': result.barcode},
      );
      await context.push(createUri.toString());
    }
  }

  Future<void> _searchOnlineCatalog() async {
    final String trimmed = _query.trim();
    if (trimmed.isEmpty || _isSearchingOnline) {
      return;
    }

    setState(() {
      _isSearchingOnline = true;
      _hasSearchedOnline = true;
      _onlineSearchError = null;
      _onlineResults = const <OnlineFoodCandidate>[];
    });

    try {
      final List<OnlineFoodCandidate> results = await ref
          .read(barcodeLookupServiceProvider)
          .searchOnlineByName(trimmed);
      if (!mounted || _query.trim() != trimmed) {
        return;
      }
      setState(() {
        _onlineResults = results;
        _isSearchingOnline = false;
      });
    } on OnlineSearchException catch (e, st) {
      AppLogger.error(
        'FoodSearchScreen',
        e,
        st,
        'Online catalog search failed (${e.type}, HTTP ${e.statusCode}) for query="$trimmed"',
      );
      if (!mounted || _query.trim() != trimmed) {
        return;
      }
      setState(() {
        _onlineSearchError = e;
        _isSearchingOnline = false;
      });
    } catch (e, st) {
      AppLogger.error(
        'FoodSearchScreen',
        e,
        st,
        'Unexpected online catalog search failure for query="$trimmed"',
      );
      if (!mounted || _query.trim() != trimmed) {
        return;
      }
      setState(() {
        _onlineSearchError = OnlineSearchException(
          OnlineSearchErrorType.parseError,
          detail: e.toString(),
        );
        _isSearchingOnline = false;
      });
    }
  }

  Future<void> _importAndLogCandidate(
    OnlineFoodCandidate candidate,
    String targetDateIso,
  ) async {
    final Food savedFood = await ref
        .read(barcodeLookupServiceProvider)
        .saveOnlineCandidateToLocal(candidate);
    if (!mounted) {
      return;
    }
    await _onFoodTapped(savedFood, targetDateIso);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String targetDateIso =
        widget.initialDateIso ?? ref.watch(selectedDateIsoProvider);
    final bool isSearching = _query.trim().isNotEmpty;
    final bool onMyMealsTab = !isSearching && _tabController.index == 3;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.diary),
        actions: buildFoodSearchAppBarActions(
          l10n: l10n,
          onScanBarcode: () => _onScanBarcodePressed(targetDateIso),
          onOpenAddMethods: () => showAddFoodMethodsSheet(
            context,
            onAiMealPhoto: () {
              final Uri uri = Uri(
                path: AppRoutes.aiMealPhoto,
                queryParameters: <String, String>{
                  'mealType': _selectedMealType.storageValue,
                  'date': targetDateIso,
                },
              );
              context.push(uri.toString());
            },
            onAiMealText: () {
              final Uri uri = Uri(
                path: AppRoutes.aiMealPhoto,
                queryParameters: <String, String>{
                  'mealType': _selectedMealType.storageValue,
                  'date': targetDateIso,
                  'mode': 'text',
                },
              );
              context.push(uri.toString());
            },
            onScanBarcode: () => _onScanBarcodePressed(targetDateIso),
            onScanNutritionLabel: () => context.push(AppRoutes.createFood),
            onVoiceLog: () => _onVoiceLogPressed(targetDateIso),
            onQuickAddMacros: () => _onQuickAddMacrosPressed(targetDateIso),
            onMacroGap: () => _onMacroGapPressed(targetDateIso),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          onMyMealsTab ? AppRoutes.createRecipe : AppRoutes.createFood,
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(onMyMealsTab ? l10n.createRecipe : l10n.createCustomFood),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          FoodSearchControls(
            selectedMealType: _selectedMealType,
            onMealSelected: (MealType meal) {
              setState(() => _selectedMealType = meal);
            },
            searchController: _searchController,
            query: _query,
            onQueryChanged: (String value) {
              setState(() {
                _query = value;
                _resetOnlineSearchState();
              });
            },
            onClearQuery: () {
              _searchController.clear();
              setState(() {
                _query = '';
                _resetOnlineSearchState();
              });
            },
          ),
          if (!isSearching) ...<Widget>[
            const SizedBox(height: 8),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: <Tab>[
                Tab(text: l10n.tabRecent),
                Tab(text: l10n.tabFrequent),
                Tab(text: l10n.tabMyFoods),
                Tab(text: l10n.tabMyMeals),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: <Widget>[
                  FoodListTab(
                    foodsAsync: ref.watch(recentFoodsProvider),
                    emptyMessage: l10n.noResultsFound,
                    onTapFood: (Food f) => _onFoodTapped(f, targetDateIso),
                    onQuickAddFood: (Food f) => _quickAddFood(f, targetDateIso),
                  ),
                  FoodListTab(
                    foodsAsync: ref.watch(frequentFoodsProvider),
                    emptyMessage: l10n.noResultsFound,
                    onTapFood: (Food f) => _onFoodTapped(f, targetDateIso),
                    onQuickAddFood: (Food f) => _quickAddFood(f, targetDateIso),
                  ),
                  FoodListTab(
                    foodsAsync: ref.watch(customFoodsProvider),
                    emptyMessage: l10n.noCustomFoodsYet,
                    onTapFood: (Food f) => _onFoodTapped(f, targetDateIso),
                    onQuickAddFood: (Food f) => _quickAddFood(f, targetDateIso),
                  ),
                  RecipesTab(
                    recipesAsync: ref.watch(recipesProvider),
                    onCreateRecipe: () => context.push(AppRoutes.createRecipe),
                    onTapRecipe: (RecipeWithItems r) =>
                        _onRecipeTapped(r, targetDateIso),
                    onQuickAddRecipe: (RecipeWithItems r) =>
                        _quickAddRecipe(r, targetDateIso),
                  ),
                ],
              ),
            ),
          ] else
            Expanded(
              child: InstantSearchResultsView(
                foodsAsync: ref.watch(
                  foodSearchResultsProvider((query: _query, customOnly: false)),
                ),
                canSearchOnline: _query.trim().length >= 2,
                isSearchingOnline: _isSearchingOnline,
                hasSearchedOnline: _hasSearchedOnline,
                onlineSearchError: _onlineSearchError,
                onlineResults: _onlineResults,
                onTapFood: (Food f) => _onFoodTapped(f, targetDateIso),
                onQuickAddFood: (Food f) => _quickAddFood(f, targetDateIso),
                onSearchOnline: _searchOnlineCatalog,
                onImportOnlineCandidate: (OnlineFoodCandidate c) =>
                    _importAndLogCandidate(c, targetDateIso),
              ),
            ),
        ],
      ),
    );
  }
}
