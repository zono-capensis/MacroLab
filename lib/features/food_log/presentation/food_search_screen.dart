import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/data/barcode_lookup_service.dart';
import 'package:macrolab/features/food_log/presentation/food_log_providers.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Offline bilingual food search screen with recent foods, custom filter,
/// hybrid barcode scanner, optional Open Food Facts Colombia online search,
/// live portion logging, and shortcut to create custom foods.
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

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  late final TextEditingController _searchController;
  late MealType _selectedMealType;
  String _query = '';
  bool _customOnly = false;

  bool _isSearchingOnline = false;
  bool _hasSearchedOnline = false;
  bool _onlineSearchFailed = false;
  List<OnlineFoodCandidate> _onlineResults = const <OnlineFoodCandidate>[];

  bool get _openedFromDashboardMeal => widget.initialMealType != null;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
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
        ..showSnackBar(
          SnackBar(content: Text(l10n.foodAddedMessage)),
        );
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
    } catch (_) {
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
    final ThemeData theme = Theme.of(context);
    final String targetDateIso =
        widget.initialDateIso ?? ref.watch(selectedDateIsoProvider);

    final bool showingRecents = _query.trim().isEmpty && !_customOnly;
    final bool canSearchOnline = _query.trim().length >= 2 && !_customOnly;
    final AsyncValue<List<Food>> foodsAsync = showingRecents
        ? ref.watch(recentFoodsProvider)
        : ref.watch(
            foodSearchResultsProvider(
              (query: _query, customOnly: _customOnly),
            ),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.foodSearch),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.scanBarcode,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => _onScanBarcodePressed(targetDateIso),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createFood),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.createCustomFood),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: <Widget>[
                FilterChip(
                  label: Text(l10n.allFoods),
                  selected: !_customOnly,
                  onSelected: (_) {
                    if (_customOnly) {
                      setState(() => _customOnly = false);
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.customFoods),
                  selected: _customOnly,
                  onSelected: (_) {
                    if (!_customOnly) {
                      setState(() {
                        _customOnly = true;
                        _resetOnlineSearchState();
                      });
                    }
                  },
                ),
                if (showingRecents) ...<Widget>[
                  const Spacer(),
                  Text(
                    l10n.recentFoods,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: foodsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (Object error, StackTrace stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.noResultsFound,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (List<Food> foods) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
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
                        ),
                        const SizedBox(height: 8),
                      ],
                    if (canSearchOnline) ...<Widget>[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        onPressed:
                            _isSearchingOnline ? null : _searchOnlineCatalog,
                        icon: _isSearchingOnline
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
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
                            onImportAndLog: () => _importAndLogCandidate(
                              candidate,
                              targetDateIso,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodResultCard extends StatelessWidget {
  const _FoodResultCard({
    required this.food,
    required this.onTap,
  });

  final Food food;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final String primaryName =
        languageCode == 'es' ? food.nameEs : food.nameEn;
    final String secondaryName =
        languageCode == 'es' ? food.nameEn : food.nameEs;

    final List<String> subtitleParts = <String>[];
    if (food.brand != null && food.brand!.trim().isNotEmpty) {
      subtitleParts.add(food.brand!.trim());
    }
    if (secondaryName.toLowerCase() != primaryName.toLowerCase()) {
      subtitleParts.add(secondaryName);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      primaryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitleParts.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' · '),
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
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${food.caloriesPer100g.round()} ${l10n.kcalUnit}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: macroColors.calories,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.per100g,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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

    return Card(
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    candidate.localizedName(languageCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (candidate.brand != null &&
                      candidate.brand!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      candidate.brand!,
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
                        '${candidate.caloriesPer100g.round()} ${l10n.kcalUnit}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: macroColors.calories,
                          fontWeight: FontWeight.w700,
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
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              onPressed: onImportAndLog,
              icon: const Icon(Icons.download_done_rounded, size: 18),
              label: Text(l10n.importAndLog),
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
          ),
    );
  }
}
