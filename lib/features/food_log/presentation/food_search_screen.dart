import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';
import 'package:macrolab/features/food_log/domain/macro_gap_matcher.dart';
import 'package:macrolab/features/food_log/presentation/food_log_providers.dart';
import 'package:macrolab/features/food_log/presentation/widgets/macro_gap_matcher_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
import 'package:macrolab/features/food_log/presentation/widgets/quick_add_macros_sheet.dart';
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
  bool _onlineSearchFailed = false;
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
    _onlineSearchFailed = false;
    _onlineResults = const <OnlineFoodCandidate>[];
  }

  String _mealLabel(MealType meal, AppLocalizations l10n) {
    return switch (meal) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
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

  /// Logs 1 default serving (first household unit or 100 g) in one tap and
  /// displays a discrete SnackBar with an Undo action.
  Future<void> _quickAddFood(Food food, String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final List<FoodUnit> units =
        await ref.read(foodDaoProvider).getUnitsForFood(food.id);

    final String unitEn = units.isNotEmpty ? units.first.unitNameEn : '100 g';
    final String unitEs = units.isNotEmpty ? units.first.unitNameEs : '100 g';
    final double grams =
        units.isNotEmpty ? units.first.gramsEquivalent : 100.0;

    final int insertedId = await ref.read(dailyLogDaoProvider).addLog(
          DailyLogsCompanion.insert(
            logDate: targetDateIso,
            mealType: _selectedMealType.storageValue,
            foodId: Value<int?>(food.id),
            quantity: 1.0,
            unitLabelEn: unitEn,
            unitLabelEs: unitEs,
            totalGrams: grams,
          ),
        );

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
        return _RecipeActionSheet(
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.productNotFoundOffline)));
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
      _onlineSearchFailed = false;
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
    } catch (e, st) {
      AppLogger.error(
        'FoodSearchScreen',
        e,
        st,
        'Online catalog search failed for query="$trimmed"',
      );
      if (!mounted || _query.trim() != trimmed) {
        return;
      }
      setState(() {
        _onlineSearchFailed = true;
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
        title: Text(l10n.foodSearch),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.whatCanIEatTitle,
            icon: const Icon(Icons.auto_awesome_mosaic_outlined),
            onPressed: () => _onMacroGapPressed(targetDateIso),
          ),
          IconButton(
            tooltip: l10n.voiceLogTitle,
            icon: const Icon(Icons.mic_rounded),
            onPressed: () => _onVoiceLogPressed(targetDateIso),
          ),
          IconButton(
            tooltip: l10n.quickAddMacros,
            icon: const Icon(Icons.bolt_rounded),
            onPressed: () => _onQuickAddMacrosPressed(targetDateIso),
          ),
          IconButton(
            tooltip: l10n.aiMealPhotoTitle,
            icon: const Icon(Icons.photo_camera_outlined),
            onPressed: () {
              final Uri uri = Uri(
                path: AppRoutes.aiMealPhoto,
                queryParameters: <String, String>{
                  'mealType': _selectedMealType.storageValue,
                  'date': targetDateIso,
                },
              );
              context.push(uri.toString());
            },
          ),
          IconButton(
            tooltip: l10n.scanBarcode,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => _onScanBarcodePressed(targetDateIso),
          ),
        ],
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: MealType.values.map((MealType meal) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_mealLabel(meal, l10n)),
                      selected: _selectedMealType == meal,
                      onSelected: (_) {
                        setState(() => _selectedMealType = meal);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              autofocus: false,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchFoodHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: l10n.clearSearch,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _resetOnlineSearchState();
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (String value) {
                setState(() {
                  _query = value;
                  _resetOnlineSearchState();
                });
              },
            ),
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
                  _FoodListTab(
                    foodsAsync: ref.watch(recentFoodsProvider),
                    emptyMessage: l10n.noResultsFound,
                    onTapFood: (Food f) => _onFoodTapped(f, targetDateIso),
                    onQuickAddFood: (Food f) => _quickAddFood(f, targetDateIso),
                  ),
                  _FoodListTab(
                    foodsAsync: ref.watch(frequentFoodsProvider),
                    emptyMessage: l10n.noResultsFound,
                    onTapFood: (Food f) => _onFoodTapped(f, targetDateIso),
                    onQuickAddFood: (Food f) => _quickAddFood(f, targetDateIso),
                  ),
                  _FoodListTab(
                    foodsAsync: ref.watch(customFoodsProvider),
                    emptyMessage: l10n.noCustomFoodsYet,
                    onTapFood: (Food f) => _onFoodTapped(f, targetDateIso),
                    onQuickAddFood: (Food f) => _quickAddFood(f, targetDateIso),
                  ),
                  _RecipesTab(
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
              child: _buildInstantSearchResults(context, targetDateIso),
            ),
        ],
      ),
    );
  }

  Widget _buildInstantSearchResults(
    BuildContext context,
    String targetDateIso,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final bool canSearchOnline = _query.trim().length >= 2;
    final AsyncValue<List<Food>> foodsAsync = ref.watch(
      foodSearchResultsProvider((query: _query, customOnly: false)),
    );

    return foodsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.noResultsFound, textAlign: TextAlign.center),
        ),
      ),
      data: (List<Food> foods) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: <Widget>[
            if (foods.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 28,
                ),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.search_off_rounded,
                      size: 44,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.noResultsFound,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final Food food in foods) ...<Widget>[
                _FoodResultCard(
                  food: food,
                  onTap: () => _onFoodTapped(food, targetDateIso),
                  onQuickAdd: () => _quickAddFood(food, targetDateIso),
                ),
                const SizedBox(height: 8),
              ],
            if (canSearchOnline) ...<Widget>[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: _isSearchingOnline ? null : _searchOnlineCatalog,
                icon: _isSearchingOnline
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.travel_explore_rounded),
                label: Text(
                  _isSearchingOnline
                      ? l10n.searchingOnline
                      : l10n.searchOnlineCatalog,
                ),
              ),
            ],
            if (_hasSearchedOnline && !_isSearchingOnline) ...<Widget>[
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.public_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.onlineResults,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_onlineSearchFailed)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.onlineSearchError,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                )
              else if (_onlineResults.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.noOnlineResults,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (final OnlineFoodCandidate candidate
                    in _onlineResults) ...<Widget>[
                  _OnlineFoodResultCard(
                    candidate: candidate,
                    onImportAndLog: () =>
                        _importAndLogCandidate(candidate, targetDateIso),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ],
        );
      },
    );
  }
}

class _FoodListTab extends StatelessWidget {
  const _FoodListTab({
    required this.foodsAsync,
    required this.emptyMessage,
    required this.onTapFood,
    required this.onQuickAddFood,
  });

  final AsyncValue<List<Food>> foodsAsync;
  final String emptyMessage;
  final ValueChanged<Food> onTapFood;
  final ValueChanged<Food> onQuickAddFood;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return foodsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(emptyMessage, textAlign: TextAlign.center),
        ),
      ),
      data: (List<Food> foods) {
        if (foods.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: foods.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int index) {
            final Food food = foods[index];
            return _FoodResultCard(
              food: food,
              onTap: () => onTapFood(food),
              onQuickAdd: () => onQuickAddFood(food),
            );
          },
        );
      },
    );
  }
}

class _RecipesTab extends StatelessWidget {
  const _RecipesTab({
    required this.recipesAsync,
    required this.onCreateRecipe,
    required this.onTapRecipe,
    required this.onQuickAddRecipe,
  });

  final AsyncValue<List<RecipeWithItems>> recipesAsync;
  final VoidCallback onCreateRecipe;
  final ValueChanged<RecipeWithItems> onTapRecipe;
  final ValueChanged<RecipeWithItems> onQuickAddRecipe;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return recipesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.noRecipesYet, textAlign: TextAlign.center),
        ),
      ),
      data: (List<RecipeWithItems> recipes) {
        if (recipes.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.restaurant_menu_rounded,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noRecipesYet,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: onCreateRecipe,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.createRecipe),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: recipes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int index) {
            final RecipeWithItems recipe = recipes[index];
            return _RecipeResultCard(
              recipeWithItems: recipe,
              onTap: () => onTapRecipe(recipe),
              onQuickAdd: () => onQuickAddRecipe(recipe),
            );
          },
        );
      },
    );
  }
}

class _FoodResultCard extends StatelessWidget {
  const _FoodResultCard({
    required this.food,
    required this.onTap,
    required this.onQuickAdd,
  });

  final Food food;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final String primaryName = languageCode == 'es'
        ? (food.nameEs.trim().isNotEmpty ? food.nameEs : food.nameEn)
        : (food.nameEn.trim().isNotEmpty ? food.nameEn : food.nameEs);
    final String? brandLabel =
        (food.brand != null && food.brand!.trim().isNotEmpty)
            ? food.brand!.trim()
            : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      primaryName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (brandLabel != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        brandLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: <Widget>[
                        Text(
                          '${food.caloriesPer100g.round()} ${l10n.kcalUnit}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: macroColors.calories,
                            fontWeight: FontWeight.w800,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                        _CompactMacroTag(
                          prefix: l10n.macroProteinShort,
                          grams: food.proteinPer100g,
                          unit: l10n.gramsShort,
                          color: macroColors.protein,
                        ),
                        _CompactMacroTag(
                          prefix: l10n.macroCarbsShort,
                          grams: food.carbsPer100g,
                          unit: l10n.gramsShort,
                          color: macroColors.carbs,
                        ),
                        _CompactMacroTag(
                          prefix: l10n.macroFatsShort,
                          grams: food.fatsPer100g,
                          unit: l10n.gramsShort,
                          color: macroColors.fats,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.quickAddTooltip,
                onPressed: onQuickAdd,
                style: IconButton.styleFrom(
                  backgroundColor:
                      macroColors.calories.withValues(alpha: 0.16),
                  foregroundColor: macroColors.calories,
                  minimumSize: const Size(38, 38),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.add_rounded, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeResultCard extends StatelessWidget {
  const _RecipeResultCard({
    required this.recipeWithItems,
    required this.onTap,
    required this.onQuickAdd,
  });

  final RecipeWithItems recipeWithItems;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final String servingsText = recipeWithItems.recipe.servings ==
            recipeWithItems.recipe.servings.roundToDouble()
        ? recipeWithItems.recipe.servings.round().toString()
        : recipeWithItems.recipe.servings.toStringAsFixed(1);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      recipeWithItems.localizedName(languageCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.ingredientsCountLabel(recipeWithItems.items.length)} · '
                      '$servingsText ${l10n.servingsShort}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: <Widget>[
                        Text(
                          '${recipeWithItems.caloriesPerServing.round()} ${l10n.kcalUnit}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: macroColors.calories,
                            fontWeight: FontWeight.w800,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                        _CompactMacroTag(
                          prefix: l10n.macroProteinShort,
                          grams: recipeWithItems.proteinPerServing,
                          unit: l10n.gramsShort,
                          color: macroColors.protein,
                        ),
                        _CompactMacroTag(
                          prefix: l10n.macroCarbsShort,
                          grams: recipeWithItems.carbsPerServing,
                          unit: l10n.gramsShort,
                          color: macroColors.carbs,
                        ),
                        _CompactMacroTag(
                          prefix: l10n.macroFatsShort,
                          grams: recipeWithItems.fatsPerServing,
                          unit: l10n.gramsShort,
                          color: macroColors.fats,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.quickAddTooltip,
                onPressed: onQuickAdd,
                style: IconButton.styleFrom(
                  backgroundColor:
                      macroColors.calories.withValues(alpha: 0.16),
                  foregroundColor: macroColors.calories,
                  minimumSize: const Size(38, 38),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.add_rounded, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeActionSheet extends StatefulWidget {
  const _RecipeActionSheet({
    required this.recipeWithItems,
    required this.onEdit,
    required this.onDelete,
  });

  final RecipeWithItems recipeWithItems;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_RecipeActionSheet> createState() => _RecipeActionSheetState();
}

class _RecipeActionSheetState extends State<_RecipeActionSheet> {
  final TextEditingController _multiplierController =
      TextEditingController(text: '1');
  final TextEditingController _cookedGramsController =
      TextEditingController(text: '250');
  double _multiplier = 1.0;
  double _cookedGrams = 250.0;
  bool _logByCookedGrams = false;

  static const List<double> _presets = <double>[0.5, 1.0, 1.5, 2.0];
  static const List<double> _gramPresets = <double>[150, 200, 250, 350];

  @override
  void initState() {
    super.initState();
    _logByCookedGrams = widget.recipeWithItems.supportsCookedWeightLogging;
  }

  @override
  void dispose() {
    _multiplierController.dispose();
    _cookedGramsController.dispose();
    super.dispose();
  }

  void _setMultiplier(double value) {
    setState(() {
      _multiplier = value;
      _multiplierController.text = value == value.roundToDouble()
          ? value.round().toString()
          : value.toString();
    });
  }

  void _setCookedGrams(double value) {
    setState(() {
      _cookedGrams = value;
      _cookedGramsController.text = value.round().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final RecipeWithItems r = widget.recipeWithItems;
    final double previewCalories;
    final double previewProtein;
    final double previewCarbs;
    final double previewFats;
    if (_logByCookedGrams && r.supportsCookedWeightLogging) {
      final double fraction = r.fractionForCookedGrams(_cookedGrams);
      previewCalories = r.totalCalories * fraction;
      previewProtein = r.totalProteinGrams * fraction;
      previewCarbs = r.totalCarbsGrams * fraction;
      previewFats = r.totalFatsGrams * fraction;
    } else {
      final double factor = _multiplier > 0 ? _multiplier : 0.0;
      previewCalories = r.caloriesPerServing * factor;
      previewProtein = r.proteinPerServing * factor;
      previewCarbs = r.carbsPerServing * factor;
      previewFats = r.fatsPerServing * factor;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  r.localizedName(languageCode),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.editRecipe,
                icon: const Icon(Icons.edit_outlined),
                onPressed: widget.onEdit,
              ),
              IconButton(
                tooltip: l10n.delete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.error,
                ),
                onPressed: widget.onDelete,
              ),
            ],
          ),
          if (r.supportsCookedWeightLogging) ...<Widget>[
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: <ButtonSegment<bool>>[
                ButtonSegment<bool>(
                  value: false,
                  label: Text(l10n.logByServings),
                ),
                ButtonSegment<bool>(
                  value: true,
                  label: Text(l10n.logByCookedGrams),
                ),
              ],
              selected: <bool>{_logByCookedGrams},
              onSelectionChanged: (Set<bool> selection) {
                setState(() => _logByCookedGrams = selection.first);
              },
            ),
          ],
          const SizedBox(height: 12),
          if (_logByCookedGrams && r.supportsCookedWeightLogging) ...<Widget>[
            TextField(
              controller: _cookedGramsController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.servedCookedGrams,
                suffixText: l10n.gramsShort,
              ),
              onChanged: (String raw) {
                final double? parsed =
                    double.tryParse(raw.trim().replaceAll(',', '.'));
                setState(() => _cookedGrams = parsed ?? 0.0);
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: _gramPresets.map((double preset) {
                return ActionChip(
                  label: Text('${preset.round()} ${l10n.gramsShort}'),
                  onPressed: () => _setCookedGrams(preset),
                );
              }).toList(),
            ),
          ] else ...<Widget>[
            TextField(
              controller: _multiplierController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l10n.servingsToLog),
              onChanged: (String raw) {
                final double? parsed =
                    double.tryParse(raw.trim().replaceAll(',', '.'));
                setState(() => _multiplier = parsed ?? 0.0);
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: _presets.map((double preset) {
                return ActionChip(
                  label: Text(
                    preset == preset.roundToDouble()
                        ? '${preset.round()}×'
                        : '$preset×',
                  ),
                  onPressed: () => _setMultiplier(preset),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${previewCalories.round()} ${l10n.kcalUnit}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: macroColors.calories,
                  fontWeight: FontWeight.w800,
                  fontFeatures: kTabularFigures,
                ),
              ),
              Wrap(
                spacing: 10,
                children: <Widget>[
                  _CompactMacroTag(
                    prefix: l10n.macroProteinShort,
                    grams: previewProtein,
                    unit: l10n.gramsShort,
                    color: macroColors.protein,
                  ),
                  _CompactMacroTag(
                    prefix: l10n.macroCarbsShort,
                    grams: previewCarbs,
                    unit: l10n.gramsShort,
                    color: macroColors.carbs,
                  ),
                  _CompactMacroTag(
                    prefix: l10n.macroFatsShort,
                    grams: previewFats,
                    unit: l10n.gramsShort,
                    color: macroColors.fats,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: (_logByCookedGrams && r.supportsCookedWeightLogging)
                ? (_cookedGrams > 0
                    ? () => Navigator.of(context).pop(
                          (byCookedGrams: true, value: _cookedGrams),
                        )
                    : null)
                : (_multiplier > 0
                    ? () => Navigator.of(context).pop(
                          (byCookedGrams: false, value: _multiplier),
                        )
                    : null),
            child: Text(l10n.logMeal),
          ),
        ],
      ),
    );
  }
}

class _OnlineFoodResultCard extends StatelessWidget {
  const _OnlineFoodResultCard({
    required this.candidate,
    required this.onImportAndLog,
  });

  final OnlineFoodCandidate candidate;
  final VoidCallback onImportAndLog;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final String? brandLabel =
        (candidate.brand != null && candidate.brand!.trim().isNotEmpty)
            ? candidate.brand!.trim()
            : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              candidate.localizedName(languageCode),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (brandLabel != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                brandLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: <Widget>[
                Text(
                  '${candidate.caloriesPer100g.round()} ${l10n.kcalUnit}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                _CompactMacroTag(
                  prefix: l10n.macroProteinShort,
                  grams: candidate.proteinPer100g,
                  unit: l10n.gramsShort,
                  color: macroColors.protein,
                ),
                _CompactMacroTag(
                  prefix: l10n.macroCarbsShort,
                  grams: candidate.carbsPer100g,
                  unit: l10n.gramsShort,
                  color: macroColors.carbs,
                ),
                _CompactMacroTag(
                  prefix: l10n.macroFatsShort,
                  grams: candidate.fatsPer100g,
                  unit: l10n.gramsShort,
                  color: macroColors.fats,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                onPressed: onImportAndLog,
                icon: const Icon(Icons.download_done_rounded, size: 16),
                label: Text(l10n.importAndLog),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactMacroTag extends StatelessWidget {
  const _CompactMacroTag({
    required this.prefix,
    required this.grams,
    required this.unit,
    required this.color,
  });

  final String prefix;
  final double grams;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$prefix ${grams.toStringAsFixed(1)}$unit',
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: kTabularFigures,
          ),
    );
  }
}
