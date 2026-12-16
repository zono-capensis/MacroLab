import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Nutrition label input basis before normalization to 100 g.
enum NutritionBasis { per100g, perServing }

/// Screen for creating custom bilingual foods normalized per 100 g, with
/// optional serving-size conversion and custom household measurement units.
class CreateFoodScreen extends ConsumerStatefulWidget {
  const CreateFoodScreen({
    super.key,
    this.initialBarcode,
    this.onCreateFood,
  });

  /// Pre-filled EAN/UPC barcode when opened from a barcode scan miss.
  final String? initialBarcode;

  /// Optional persistence hook for isolated widget testing.
  final Future<int> Function({
    required FoodsCompanion food,
    required List<FoodUnitsCompanion> units,
  })? onCreateFood;

  @override
  ConsumerState<CreateFoodScreen> createState() => _CreateFoodScreenState();
}

class _CreateFoodScreenState extends ConsumerState<CreateFoodScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameEnController = TextEditingController();
  final TextEditingController _nameEsController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  late final TextEditingController _barcodeController;
  final TextEditingController _servingSizeController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatsController = TextEditingController();
  final TextEditingController _fiberController = TextEditingController();
  final TextEditingController _sodiumController = TextEditingController();
  final TextEditingController _sugarController = TextEditingController();
  final TextEditingController _saturatedFatController = TextEditingController();
  final TextEditingController _unitNameEnController = TextEditingController();
  final TextEditingController _unitNameEsController = TextEditingController();
  final TextEditingController _unitGramsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _barcodeController = TextEditingController(
      text: widget.initialBarcode ?? '',
    );
  }

  static const List<String> _categories = <String>[
    'protein',
    'grains',
    'fruits',
    'vegetables',
    'dairy',
    'fats',
    'legumes',
    'other',
  ];

  String _selectedCategory = 'other';
  NutritionBasis _basis = NutritionBasis.per100g;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameEsController.dispose();
    _brandController.dispose();
    _barcodeController.dispose();
    _servingSizeController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _fiberController.dispose();
    _sodiumController.dispose();
    _sugarController.dispose();
    _saturatedFatController.dispose();
    _unitNameEnController.dispose();
    _unitNameEsController.dispose();
    _unitGramsController.dispose();
    super.dispose();
  }

  double? _parseDecimal(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  String _categoryLabel(String key, AppLocalizations l10n) {
    return switch (key) {
      'protein' => l10n.categoryProtein,
      'grains' => l10n.categoryGrains,
      'fruits' => l10n.categoryFruits,
      'vegetables' => l10n.categoryVegetables,
      'dairy' => l10n.categoryDairy,
      'fats' => l10n.categoryFats,
      'legumes' => l10n.categoryLegumes,
      _ => l10n.categoryOther,
    };
  }

  String? _validateNonNegative(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return l10n.validationRequired;
    }
    final double? parsed = _parseDecimal(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (parsed < 0) {
      return l10n.validationNonNegativeNumber;
    }
    return null;
  }

  String? _validateOptionalNonNegative(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final double? parsed = _parseDecimal(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (parsed < 0) {
      return l10n.validationNonNegativeNumber;
    }
    return null;
  }

  bool get _hasAnyUnitInput =>
      _unitNameEnController.text.trim().isNotEmpty ||
      _unitNameEsController.text.trim().isNotEmpty ||
      _unitGramsController.text.trim().isNotEmpty;

  Future<void> _onSavePressed() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final String rawEn = _nameEnController.text.trim();
    final String rawEs = _nameEsController.text.trim();
    final String nameEn = rawEn.isNotEmpty ? rawEn : rawEs;
    final String nameEs = rawEs.isNotEmpty ? rawEs : rawEn;
    final String brand = _brandController.text.trim();
    final String barcode = _barcodeController.text.trim();

    final double caloriesInput = _parseDecimal(_caloriesController.text)!;
    final double proteinInput = _parseDecimal(_proteinController.text)!;
    final double carbsInput = _parseDecimal(_carbsController.text)!;
    final double fatsInput = _parseDecimal(_fatsController.text)!;
    final double fiberInput = _parseDecimal(_fiberController.text) ?? 0.0;
    final double sodiumInput = _parseDecimal(_sodiumController.text) ?? 0.0;
    final double sugarInput = _parseDecimal(_sugarController.text) ?? 0.0;
    final double saturatedFatInput =
        _parseDecimal(_saturatedFatController.text) ?? 0.0;

    final NormalizedNutrition normalized = _basis == NutritionBasis.per100g
        ? NormalizedNutrition(
            caloriesPer100g: caloriesInput,
            proteinPer100g: proteinInput,
            carbsPer100g: carbsInput,
            fatsPer100g: fatsInput,
            fiberPer100g: fiberInput,
            sodiumMgPer100g: sodiumInput,
            sugarPer100g: sugarInput,
            saturatedFatPer100g: saturatedFatInput,
          )
        : FoodPortionCalculator.normalizeTo100g(
            servingGrams: _parseDecimal(_servingSizeController.text)!,
            calories: caloriesInput,
            proteinGrams: proteinInput,
            carbsGrams: carbsInput,
            fatsGrams: fatsInput,
            fiberGrams: fiberInput,
            sodiumMg: sodiumInput,
            sugarGrams: sugarInput,
            saturatedFatGrams: saturatedFatInput,
          );

    final List<FoodUnitsCompanion> units = <FoodUnitsCompanion>[];
    if (_hasAnyUnitInput) {
      final String uEn = _unitNameEnController.text.trim();
      final String uEs = _unitNameEsController.text.trim();
      final double uGrams = _parseDecimal(_unitGramsController.text)!;
      units.add(
        FoodUnitsCompanion.insert(
          foodId: 0,
          unitNameEn: uEn.isNotEmpty ? uEn : uEs,
          unitNameEs: uEs.isNotEmpty ? uEs : uEn,
          gramsEquivalent: uGrams,
        ),
      );
    }

    final FoodsCompanion companion = FoodsCompanion.insert(
      nameEn: nameEn,
      nameEs: nameEs,
      brand: brand.isNotEmpty
          ? Value<String>(brand)
          : const Value<String>.absent(),
      barcode: barcode.isNotEmpty
          ? Value<String>(barcode)
          : const Value<String>.absent(),
      category: _selectedCategory,
      caloriesPer100g: normalized.caloriesPer100g,
      proteinPer100g: normalized.proteinPer100g,
      carbsPer100g: normalized.carbsPer100g,
      fatsPer100g: normalized.fatsPer100g,
      fiberPer100g: Value<double>(normalized.fiberPer100g),
      sodiumMgPer100g: Value<double>(normalized.sodiumMgPer100g),
      sugarPer100g: Value<double>(normalized.sugarPer100g),
      saturatedFatPer100g: Value<double>(normalized.saturatedFatPer100g),
      isCustom: const Value<bool>(true),
    );

    setState(() => _isSaving = true);
    try {
      if (widget.onCreateFood != null) {
        await widget.onCreateFood!(food: companion, units: units);
      } else {
        await ref.read(foodDaoProvider).insertCustomFood(
              food: companion,
              units: units,
            );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.customFoodCreatedMessage)),
        );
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createCustomFood),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextFormField(
                  controller: _nameEnController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l10n.foodNameEn),
                  validator: (_) {
                    if (_nameEnController.text.trim().isEmpty &&
                        _nameEsController.text.trim().isEmpty) {
                      return l10n.validationAtLeastOneName;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameEsController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l10n.foodNameEs),
                  validator: (_) {
                    if (_nameEnController.text.trim().isEmpty &&
                        _nameEsController.text.trim().isEmpty) {
                      return l10n.validationAtLeastOneName;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _brandController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.brandOptional),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _barcodeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.barcodeOptional,
                    hintText: l10n.barcodeInputHint,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: InputDecoration(labelText: l10n.category),
                  items: _categories.map((String key) {
                    return DropdownMenuItem<String>(
                      value: key,
                      child: Text(_categoryLabel(key, l10n)),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.nutritionBasis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<NutritionBasis>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<NutritionBasis>>[
                    ButtonSegment<NutritionBasis>(
                      value: NutritionBasis.per100g,
                      label: Text(l10n.per100g),
                    ),
                    ButtonSegment<NutritionBasis>(
                      value: NutritionBasis.perServing,
                      label: Text(l10n.perServing),
                    ),
                  ],
                  selected: <NutritionBasis>{_basis},
                  onSelectionChanged: (Set<NutritionBasis> selection) {
                    setState(() => _basis = selection.first);
                  },
                ),
                if (_basis == NutritionBasis.perServing) ...<Widget>[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _servingSizeController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.servingSizeGrams,
                    ),
                    validator: (String? value) {
                      if (_basis != NutritionBasis.perServing) {
                        return null;
                      }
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
                ],
                const SizedBox(height: 20),
                Text(
                  l10n.nutritionalValues,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _caloriesController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: '${l10n.calories} (${l10n.kcalUnit})',
                        ),
                        validator: (String? v) =>
                            _validateNonNegative(v, l10n),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _proteinController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: '${l10n.protein} (${l10n.gramsShort})',
                        ),
                        validator: (String? v) =>
                            _validateNonNegative(v, l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _carbsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: '${l10n.carbs} (${l10n.gramsShort})',
                        ),
                        validator: (String? v) =>
                            _validateNonNegative(v, l10n),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _fatsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: '${l10n.fats} (${l10n.gramsShort})',
                        ),
                        validator: (String? v) =>
                            _validateNonNegative(v, l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _fiberController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.fiberOptional,
                        ),
                        validator: (String? v) =>
                            _validateOptionalNonNegative(v, l10n),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _sodiumController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.sodiumMgOptional,
                        ),
                        validator: (String? v) =>
                            _validateOptionalNonNegative(v, l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _sugarController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.sugarOptional,
                        ),
                        validator: (String? v) =>
                            _validateOptionalNonNegative(v, l10n),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _saturatedFatController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.saturatedFatOptional,
                        ),
                        validator: (String? v) =>
                            _validateOptionalNonNegative(v, l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.householdUnitOptional,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        TextFormField(
                          controller: _unitNameEnController,
                          decoration: InputDecoration(
                            labelText: l10n.unitNameEn,
                          ),
                          validator: (_) {
                            if (_hasAnyUnitInput &&
                                _unitNameEnController.text.trim().isEmpty &&
                                _unitNameEsController.text.trim().isEmpty) {
                              return l10n.validationUnitIncomplete;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _unitNameEsController,
                          decoration: InputDecoration(
                            labelText: l10n.unitNameEs,
                          ),
                          validator: (_) {
                            if (_hasAnyUnitInput &&
                                _unitNameEnController.text.trim().isEmpty &&
                                _unitNameEsController.text.trim().isEmpty) {
                              return l10n.validationUnitIncomplete;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _unitGramsController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.unitGrams,
                          ),
                          validator: (String? value) {
                            if (!_hasAnyUnitInput) {
                              return null;
                            }
                            if (value == null || value.trim().isEmpty) {
                              return l10n.validationUnitIncomplete;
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
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSaving ? null : _onSavePressed,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
