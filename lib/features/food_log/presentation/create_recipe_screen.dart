import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/l10n/app_localizations.dart';

class _DraftIngredient {
  const _DraftIngredient({
    required this.food,
    required this.quantity,
    required this.unitLabelEn,
    required this.unitLabelEs,
    required this.totalGrams,
  });

  final Food food;
  final double quantity;
  final String unitLabelEn;
  final String unitLabelEs;
  final double totalGrams;

  double get _factor => totalGrams / 100.0;
  double get calories => food.caloriesPer100g * _factor;
  double get proteinGrams => food.proteinPer100g * _factor;
  double get carbsGrams => food.carbsPer100g * _factor;
  double get fatsGrams => food.fatsPer100g * _factor;

  String localizedName(String languageCode) =>
      languageCode == 'es' ? food.nameEs : food.nameEn;

  String localizedUnit(String languageCode) =>
      languageCode == 'es' ? unitLabelEs : unitLabelEn;
}

/// Screen for creating or editing a saved composite meal / recipe ("My Meals")
/// with live per-serving macro preview and offline ingredient search.
class CreateRecipeScreen extends ConsumerStatefulWidget {
  const CreateRecipeScreen({
    super.key,
    this.existingRecipe,
  });

  final RecipeWithItems? existingRecipe;

  @override
  ConsumerState<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends ConsumerState<CreateRecipeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _servingsController;
  late final TextEditingController _cookedWeightController;

  late List<_DraftIngredient> _ingredients;
  bool _isSaving = false;

  bool get _isEditing => widget.existingRecipe != null;

  @override
  void initState() {
    super.initState();
    final RecipeWithItems? existing = widget.existingRecipe;
    _nameController = TextEditingController(
      text: existing?.recipe.nameEs ?? '',
    );
    final double initialServings = existing?.recipe.servings ?? 1.0;
    _servingsController = TextEditingController(
      text: initialServings == initialServings.roundToDouble()
          ? initialServings.round().toString()
          : initialServings.toString(),
    );
    final double? initialCookedWeight = existing?.recipe.totalCookedWeightGrams;
    _cookedWeightController = TextEditingController(
      text: initialCookedWeight == null
          ? ''
          : (initialCookedWeight == initialCookedWeight.roundToDouble()
              ? initialCookedWeight.round().toString()
              : initialCookedWeight.toString()),
    );
    _ingredients = existing == null
        ? <_DraftIngredient>[]
        : existing.items
            .map(
              (RecipeItemWithFood row) => _DraftIngredient(
                food: row.food,
                quantity: row.item.quantity,
                unitLabelEn: row.item.unitLabelEn,
                unitLabelEs: row.item.unitLabelEs,
                totalGrams: row.item.totalGrams,
              ),
            )
            .toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _servingsController.dispose();
    _cookedWeightController.dispose();
    super.dispose();
  }

  double? _parseDecimal(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  double get _effectiveServings {
    final double? parsed = _parseDecimal(_servingsController.text);
    return (parsed != null && parsed > 0) ? parsed : 1.0;
  }

  Future<void> _openIngredientPicker() async {
    final _DraftIngredient? picked =
        await showModalBottomSheet<_DraftIngredient>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return const _IngredientPickerSheet();
      },
    );

    if (picked != null && mounted) {
      setState(() => _ingredients.add(picked));
    }
  }

  Future<void> _onSavePressed() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.validationAtLeastOneIngredient)),
        );
      return;
    }

    final String name = _nameController.text.trim();
    final double servings = _parseDecimal(_servingsController.text)!;
    final double? cookedWeightGrams =
        _parseDecimal(_cookedWeightController.text);

    setState(() => _isSaving = true);
    try {
      await ref.read(recipeDaoProvider).saveRecipeWithItems(
            recipeId: widget.existingRecipe?.recipe.id,
            nameEn: name,
            nameEs: name,
            servings: servings,
            totalCookedWeightGrams: cookedWeightGrams,
            items: _ingredients
                .map(
                  (_DraftIngredient ing) => RecipeItemsCompanion.insert(
                    recipeId: 0,
                    foodId: ing.food.id,
                    quantity: ing.quantity,
                    unitLabelEn: ing.unitLabelEn,
                    unitLabelEs: ing.unitLabelEs,
                    totalGrams: ing.totalGrams,
                  ),
                )
                .toList(),
          );

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.recipeSavedMessage)));
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final double servings = _effectiveServings;
    final double totalCalories = _ingredients.fold<double>(
      0.0,
      (double sum, _DraftIngredient e) => sum + e.calories,
    );
    final double totalProtein = _ingredients.fold<double>(
      0.0,
      (double sum, _DraftIngredient e) => sum + e.proteinGrams,
    );
    final double totalCarbs = _ingredients.fold<double>(
      0.0,
      (double sum, _DraftIngredient e) => sum + e.carbsGrams,
    );
    final double totalFats = _ingredients.fold<double>(
      0.0,
      (double sum, _DraftIngredient e) => sum + e.fatsGrams,
    );

    final double kcalPerServing = totalCalories / servings;
    final double proteinPerServing = totalProtein / servings;
    final double carbsPerServing = totalCarbs / servings;
    final double fatsPerServing = totalFats / servings;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editRecipe : l10n.createRecipe),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: <Widget>[
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.recipeName,
                  hintText: l10n.recipeNameHint,
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.validationRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _servingsController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.servingsCount,
                ),
                onChanged: (_) => setState(() {}),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.validationRequired;
                  }
                  final double? parsed = _parseDecimal(value);
                  if (parsed == null) {
                    return l10n.validationInvalidNumber;
                  }
                  if (parsed <= 0) {
                    return l10n.validationPositiveNumber;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cookedWeightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.totalCookedWeightOptional,
                  hintText: l10n.totalCookedWeightHint,
                  suffixText: l10n.gramsShort,
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }
                  final double? parsed = _parseDecimal(value);
                  if (parsed == null) {
                    return l10n.validationInvalidNumber;
                  }
                  if (parsed <= 0) {
                    return l10n.validationPositiveNumber;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            l10n.perServingPreview,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${kcalPerServing.round()} ${l10n.kcalUnit}',
                            style: theme.textTheme.titleLarge?.copyWith(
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
                            child: _RecipeMacroPill(
                              label: l10n.protein,
                              value:
                                  '${proteinPerServing.toStringAsFixed(1)}${l10n.gramsShort}',
                              color: macroColors.protein,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _RecipeMacroPill(
                              label: l10n.carbs,
                              value:
                                  '${carbsPerServing.toStringAsFixed(1)}${l10n.gramsShort}',
                              color: macroColors.carbs,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _RecipeMacroPill(
                              label: l10n.fats,
                              value:
                                  '${fatsPerServing.toStringAsFixed(1)}${l10n.gramsShort}',
                              color: macroColors.fats,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    l10n.ingredients,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: _openIngredientPicker,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.addIngredient),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_ingredients.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      l10n.noIngredientsYet,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < _ingredients.length; i++) ...<Widget>[
                        if (i > 0)
                          Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: colorScheme.outlineVariant,
                          ),
                        ListTile(
                          title: Text(
                            _ingredients[i].localizedName(languageCode),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${_formatQty(_ingredients[i].quantity)} × '
                            '${_ingredients[i].localizedUnit(languageCode)} · '
                            '${_ingredients[i].totalGrams.round()} ${l10n.gramsShort}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                '${_ingredients[i].calories.round()} ${l10n.kcalUnit}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: macroColors.calories,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: kTabularFigures,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.delete,
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                onPressed: () {
                                  setState(() => _ingredients.removeAt(i));
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSaving ? null : _onSavePressed,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatQty(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);
}

class _RecipeMacroPill extends StatelessWidget {
  const _RecipeMacroPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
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
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontFeatures: kTabularFigures,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _IngredientPickerSheet extends ConsumerStatefulWidget {
  const _IngredientPickerSheet();

  @override
  ConsumerState<_IngredientPickerSheet> createState() =>
      _IngredientPickerSheetState();
}

class _IngredientPickerSheetState
    extends ConsumerState<_IngredientPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: '1');

  List<Food> _results = const <Food>[];
  bool _loading = true;

  Food? _selectedFood;
  List<PortionOption> _options = const <PortionOption>[];
  PortionOption _selectedOption = PortionOption.standard100g;

  @override
  void initState() {
    super.initState();
    _runSearch('');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String query) async {
    setState(() => _loading = true);
    final List<Food> found = await ref.read(foodDaoProvider).searchFoods(query);
    if (!mounted) {
      return;
    }
    setState(() {
      _results = found.take(30).toList();
      _loading = false;
    });
  }

  Future<void> _selectFood(Food food) async {
    final List<FoodUnit> units =
        await ref.read(foodDaoProvider).getUnitsForFood(food.id);
    if (!mounted) {
      return;
    }
    final List<PortionOption> built = PortionOption.fromFoodUnits(units);
    setState(() {
      _selectedFood = food;
      _options = built;
      _selectedOption = built.first;
      _qtyController.text = _selectedOption.isGramUnit ? '100' : '1';
    });
  }

  double? _parseQty(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    if (_selectedFood != null) {
      final Food food = _selectedFood!;
      final double qty = _parseQty(_qtyController.text) ?? 0.0;
      final PortionNutritionPreview preview =
          FoodPortionCalculator.calculatePortion(
        food: food,
        quantity: qty > 0 ? qty : 0.0,
        gramsEquivalent: _selectedOption.gramsEquivalent,
      );

      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => setState(() => _selectedFood = null),
                  ),
                  Expanded(
                    child: Text(
                      languageCode == 'es' ? food.nameEs : food.nameEn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _options.map((PortionOption option) {
                  final bool selected = option.labelEn == _selectedOption.labelEn &&
                      option.gramsEquivalent == _selectedOption.gramsEquivalent;
                  return ChoiceChip(
                    label: Text(option.localizedLabel(languageCode)),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        final bool toGram =
                            option.isGramUnit && !_selectedOption.isGramUnit;
                        final bool fromGram =
                            !option.isGramUnit && _selectedOption.isGramUnit;
                        _selectedOption = option;
                        if (toGram) {
                          _qtyController.text = '100';
                        } else if (fromGram) {
                          _qtyController.text = '1';
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _qtyController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.quantity,
                  suffixText: _selectedOption.localizedLabel(languageCode),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '${l10n.totalWeight}: ${preview.totalGrams.round()} ${l10n.gramsShort}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                  Text(
                    '${preview.calories.round()} ${l10n.kcalUnit}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: macroColors.calories,
                      fontWeight: FontWeight.w800,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: qty > 0
                    ? () {
                        Navigator.of(context).pop(
                          _DraftIngredient(
                            food: food,
                            quantity: qty,
                            unitLabelEn: _selectedOption.labelEn,
                            unitLabelEs: _selectedOption.labelEs,
                            totalGrams: qty * _selectedOption.gramsEquivalent,
                          ),
                        );
                      }
                    : null,
                child: Text(l10n.addIngredient),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.72,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.addIngredient,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchFoodHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: _runSearch,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty
                      ? Center(child: Text(l10n.noResultsFound))
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (BuildContext context, int index) {
                            final Food food = _results[index];
                            return ListTile(
                              title: Text(
                                languageCode == 'es'
                                    ? food.nameEs
                                    : food.nameEn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: food.brand != null
                                  ? Text(food.brand!)
                                  : null,
                              trailing: Text(
                                '${food.caloriesPer100g.round()} ${l10n.kcalUnit}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: macroColors.calories,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: kTabularFigures,
                                ),
                              ),
                              onTap: () => _selectFood(food),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
