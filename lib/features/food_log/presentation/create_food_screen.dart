import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/data/nutrition_label_ocr_parser.dart';
import 'package:macrolab/features/food_log/data/nutrition_label_ocr_service.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/presentation/widgets/nutrition_source_badge.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Nutrition label input basis before normalization to 100 g.
enum NutritionBasis { per100g, perServing }

/// Screen for creating custom bilingual foods normalized per 100 g, with
/// optional serving-size conversion and custom household measurement units.
class CreateFoodScreen extends ConsumerStatefulWidget {
  const CreateFoodScreen({
    super.key,
    this.initialBarcode,
    this.initialDeepLink,
    this.onCreateFood,
    this.onLogToMeal,
  });

  /// Pre-filled EAN/UPC barcode when opened from a barcode scan miss.
  final String? initialBarcode;

  /// Pre-filled food & nutrition payload received via `macrolab://add-food`.
  final DeepLinkFoodPayload? initialDeepLink;

  /// Optional persistence hook for isolated widget testing.
  final Future<int> Function({
    required FoodsCompanion food,
    required List<FoodUnitsCompanion> units,
  })? onCreateFood;

  /// Optional diary logging hook for isolated widget testing of deep links.
  final Future<void> Function(DailyLogsCompanion entry)? onLogToMeal;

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
  final TextEditingController _transFatController = TextEditingController();
  final TextEditingController _cholesterolController = TextEditingController();
  final TextEditingController _addedSugarController = TextEditingController();
  final TextEditingController _vitaminDController = TextEditingController();
  final TextEditingController _calciumController = TextEditingController();
  final TextEditingController _ironController = TextEditingController();
  final TextEditingController _potassiumController = TextEditingController();
  final TextEditingController _vitaminB12Controller = TextEditingController();
  final TextEditingController _magnesiumController = TextEditingController();
  final TextEditingController _zincController = TextEditingController();
  final TextEditingController _omega3Controller = TextEditingController();
  final TextEditingController _unitNameEnController = TextEditingController();
  final TextEditingController _unitNameEsController = TextEditingController();
  final TextEditingController _unitGramsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _barcodeController = TextEditingController(
      text: widget.initialBarcode ?? '',
    );
    _selectedMealType = _defaultMealForHour(DateTime.now().hour);
    final DeepLinkFoodPayload? deepLink = widget.initialDeepLink;
    if (deepLink != null) {
      _applyDeepLinkPayload(deepLink);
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

  void _applyDeepLinkPayload(DeepLinkFoodPayload payload) {
    _selectedCategory = _categories.contains(payload.category)
        ? payload.category
        : DeepLinkService.defaultFoodCategory;
    if (payload.name.isNotEmpty) {
      _nameEnController.text = payload.name;
      _nameEsController.text = payload.name;
    }
    _caloriesController.text = _formatParsedValue(payload.calories);
    _proteinController.text = _formatParsedValue(payload.protein);
    _carbsController.text = _formatParsedValue(payload.carbs);
    _fatsController.text = _formatParsedValue(payload.fat);

    final double? weight = payload.weight;
    final String serving = payload.serving.trim();
    final String labelEn = payload.formattedServingLabel(languageCode: 'en');
    final String labelEs = payload.formattedServingLabel(languageCode: 'es');
    if (weight != null && weight > 0) {
      if ((weight - 100.0).abs() > 0.01) {
        _basis = NutritionBasis.perServing;
        _servingSizeController.text = _formatParsedValue(weight);
      } else {
        _basis = NutritionBasis.per100g;
      }
      if (serving.isNotEmpty) {
        _unitNameEnController.text = labelEn;
        _unitNameEsController.text = labelEs;
        _unitGramsController.text = _formatParsedValue(weight);
      }
    } else {
      _basis = NutritionBasis.per100g;
      final String lowerServing = serving.toLowerCase();
      if (serving.isNotEmpty &&
          lowerServing != '100 g' &&
          lowerServing != '100g') {
        _unitNameEnController.text = labelEn;
        _unitNameEsController.text = labelEs;
        _unitGramsController.text = '100';
      }
    }
  }

  static const List<String> _categories = <String>[
    'protein',
    'carb',
    'fat',
    'veggie_fruit',
    'complete_meals',
    'dairy_other',
  ];

  String _selectedCategory = 'dairy_other';
  late MealType _selectedMealType;
  NutritionBasis _basis = NutritionBasis.per100g;
  bool _isSaving = false;
  bool _isScanningOcr = false;
  bool _appliedOcr = false;

  bool get _isDeepLinkImport => widget.initialDeepLink != null;

  FoodNutritionSource get _resolvedSource {
    if (_isDeepLinkImport) {
      return FoodNutritionSource.chefLab;
    }
    if (_appliedOcr) {
      return FoodNutritionSource.official;
    }
    return FoodNutritionSource.user;
  }

  String _mealLabel(MealType meal, AppLocalizations l10n) {
    return switch (meal) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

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
    _transFatController.dispose();
    _cholesterolController.dispose();
    _addedSugarController.dispose();
    _vitaminDController.dispose();
    _calciumController.dispose();
    _ironController.dispose();
    _potassiumController.dispose();
    _vitaminB12Controller.dispose();
    _magnesiumController.dispose();
    _zincController.dispose();
    _omega3Controller.dispose();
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
      'carb' => l10n.categoryCarb,
      'fat' => l10n.categoryFats,
      'veggie_fruit' => l10n.categoryVeggieFruit,
      'complete_meals' => l10n.categoryCompleteMeals,
      _ => l10n.categoryDairyOther,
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

  String _formatParsedValue(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  void _applyParsedLabel(ParsedNutritionLabel parsed) {
    setState(() {
      _appliedOcr = true;
      if (parsed.servingSizeGrams != null && parsed.servingSizeGrams! > 0) {
        if ((parsed.servingSizeGrams! - 100.0).abs() > 0.01) {
          _basis = NutritionBasis.perServing;
          _servingSizeController.text =
              _formatParsedValue(parsed.servingSizeGrams!);
        } else {
          _basis = NutritionBasis.per100g;
        }
      }
      if (parsed.calories != null) {
        _caloriesController.text = _formatParsedValue(parsed.calories!);
      }
      if (parsed.proteinGrams != null) {
        _proteinController.text = _formatParsedValue(parsed.proteinGrams!);
      }
      if (parsed.carbsGrams != null) {
        _carbsController.text = _formatParsedValue(parsed.carbsGrams!);
      }
      if (parsed.fatsGrams != null) {
        _fatsController.text = _formatParsedValue(parsed.fatsGrams!);
      }
      if (parsed.fiberGrams != null) {
        _fiberController.text = _formatParsedValue(parsed.fiberGrams!);
      }
      if (parsed.sodiumMg != null) {
        _sodiumController.text = _formatParsedValue(parsed.sodiumMg!);
      }
      if (parsed.sugarGrams != null) {
        _sugarController.text = _formatParsedValue(parsed.sugarGrams!);
      }
      if (parsed.saturatedFatGrams != null) {
        _saturatedFatController.text =
            _formatParsedValue(parsed.saturatedFatGrams!);
      }
    });
  }

  Future<void> _onScanNutritionLabelPressed() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final NutritionLabelOcrService ocrService =
        ref.read(nutritionLabelOcrServiceProvider);

    if (!ocrService.isSupported) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.ocrDesktopUnsupported)));
      return;
    }

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_camera_rounded),
                title: Text(l10n.scanFromCamera),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: Text(l10n.scanFromGallery),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) {
      return;
    }

    setState(() => _isScanningOcr = true);
    try {
      final OcrScanResult result = await ocrService.scanFromSource(source);
      if (!mounted) {
        return;
      }

      switch (result.status) {
        case OcrScanStatus.success:
          if (result.parsed != null) {
            _applyParsedLabel(result.parsed!);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.ocrFieldsAutofilled)));
          }
        case OcrScanStatus.unsupportedPlatform:
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.ocrDesktopUnsupported)));
        case OcrScanStatus.noValuesFound:
        case OcrScanStatus.error:
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.ocrNoValuesFound)));
        case OcrScanStatus.cancelled:
          break;
      }
    } finally {
      if (mounted) {
        setState(() => _isScanningOcr = false);
      }
    }
  }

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
    final double transFatInput =
        _parseDecimal(_transFatController.text) ?? 0.0;
    final double cholesterolInput =
        _parseDecimal(_cholesterolController.text) ?? 0.0;
    final double addedSugarInput =
        _parseDecimal(_addedSugarController.text) ?? 0.0;
    final double vitaminDInput =
        _parseDecimal(_vitaminDController.text) ?? 0.0;
    final double calciumInput = _parseDecimal(_calciumController.text) ?? 0.0;
    final double ironInput = _parseDecimal(_ironController.text) ?? 0.0;
    final double potassiumInput =
        _parseDecimal(_potassiumController.text) ?? 0.0;
    final double? vitaminB12Raw = _parseDecimal(_vitaminB12Controller.text);
    final double? magnesiumRaw = _parseDecimal(_magnesiumController.text);
    final double? zincRaw = _parseDecimal(_zincController.text);
    final double? omega3Raw = _parseDecimal(_omega3Controller.text);
    final double advancedScale = _basis == NutritionBasis.per100g
        ? 1.0
        : 100.0 / _parseDecimal(_servingSizeController.text)!;
    final double? vitaminB12Per100g =
        vitaminB12Raw != null ? vitaminB12Raw * advancedScale : null;
    final double? magnesiumPer100g =
        magnesiumRaw != null ? magnesiumRaw * advancedScale : null;
    final double? zincPer100g =
        zincRaw != null ? zincRaw * advancedScale : null;
    final double? omega3Per100g =
        omega3Raw != null ? omega3Raw * advancedScale : null;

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
            transFatPer100g: transFatInput,
            cholesterolMgPer100g: cholesterolInput,
            addedSugarPer100g: addedSugarInput,
            vitaminDMcgPer100g: vitaminDInput,
            calciumMgPer100g: calciumInput,
            ironMgPer100g: ironInput,
            potassiumMgPer100g: potassiumInput,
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
            transFatGrams: transFatInput,
            cholesterolMg: cholesterolInput,
            addedSugarGrams: addedSugarInput,
            vitaminDMcg: vitaminDInput,
            calciumMg: calciumInput,
            ironMg: ironInput,
            potassiumMg: potassiumInput,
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
      fiberPer100g: Value<double?>(normalized.fiberPer100g),
      sodiumMgPer100g: Value<double?>(normalized.sodiumMgPer100g),
      sugarPer100g: Value<double?>(normalized.sugarPer100g),
      saturatedFatPer100g: Value<double?>(normalized.saturatedFatPer100g),
      transFatGrams: Value<double?>(normalized.transFatPer100g),
      cholesterolMg: Value<double?>(normalized.cholesterolMgPer100g),
      addedSugarGrams: Value<double?>(normalized.addedSugarPer100g),
      vitaminDMcg: Value<double?>(normalized.vitaminDMcgPer100g),
      calciumMg: Value<double?>(normalized.calciumMgPer100g),
      ironMg: Value<double?>(normalized.ironMgPer100g),
      potassiumMg: Value<double?>(normalized.potassiumMgPer100g),
      vitaminB12Mcg: vitaminB12Per100g != null
          ? Value<double?>(vitaminB12Per100g)
          : const Value<double?>.absent(),
      magnesiumMg: magnesiumPer100g != null
          ? Value<double?>(magnesiumPer100g)
          : const Value<double?>.absent(),
      zincMg: zincPer100g != null
          ? Value<double?>(zincPer100g)
          : const Value<double?>.absent(),
      omega3Grams: omega3Per100g != null
          ? Value<double?>(omega3Per100g)
          : const Value<double?>.absent(),
      rawToCookedRatio: widget.initialDeepLink?.rawToCookedRatio != null
          ? Value<double>(widget.initialDeepLink!.rawToCookedRatio!)
          : const Value<double>.absent(),
      source: Value<String?>(_resolvedSource.storageValue),
      isCustom: const Value<bool>(true),
    );

    setState(() => _isSaving = true);
    try {
      final int foodId;
      if (widget.onCreateFood != null) {
        foodId = await widget.onCreateFood!(food: companion, units: units);
      } else {
        int? reusedFoodId;
        if (_isDeepLinkImport) {
          final List<Food> existingMatches =
              await ref.read(foodDaoProvider).searchFoods(nameEs);
          for (final Food candidate in existingMatches) {
            if (candidate.source == FoodNutritionSource.chefLab.storageValue &&
                candidate.nameEs.trim().toLowerCase() ==
                    nameEs.trim().toLowerCase() &&
                (candidate.caloriesPer100g - normalized.caloriesPer100g).abs() <
                    1.0 &&
                (candidate.proteinPer100g - normalized.proteinPer100g).abs() <
                    0.5) {
              reusedFoodId = candidate.id;
              break;
            }
          }
        }
        foodId = reusedFoodId ??
            await ref.read(foodDaoProvider).insertCustomFood(
                  food: companion,
                  units: units,
                );
      }

      if (_isDeepLinkImport) {
        final DeepLinkFoodPayload payload = widget.initialDeepLink!;
        final double loggedGrams = _basis == NutritionBasis.perServing
            ? (_parseDecimal(_servingSizeController.text) ?? 100.0)
            : (_hasAnyUnitInput
                ? (_parseDecimal(_unitGramsController.text) ?? 100.0)
                : 100.0);
        final double logQuantity = payload.quantity > 0 ? payload.quantity : 1.0;
        final String fallbackServingEn =
            payload.formattedServingLabel(languageCode: 'en');
        final String fallbackServingEs =
            payload.formattedServingLabel(languageCode: 'es');
        final String unitEn = _hasAnyUnitInput &&
                _unitNameEnController.text.trim().isNotEmpty
            ? _unitNameEnController.text.trim()
            : (_hasAnyUnitInput &&
                    _unitNameEsController.text.trim().isNotEmpty
                ? _unitNameEsController.text.trim()
                : fallbackServingEn);
        final String unitEs = _hasAnyUnitInput &&
                _unitNameEsController.text.trim().isNotEmpty
            ? _unitNameEsController.text.trim()
            : fallbackServingEs;

        final DailyLogsCompanion logEntry = DailyLogsCompanion.insert(
          logDate: ref.read(selectedDateIsoProvider),
          mealType: _selectedMealType.storageValue,
          foodId: Value<int?>(foodId),
          quantity: logQuantity,
          unitLabelEn: unitEn,
          unitLabelEs: unitEs,
          totalGrams: loggedGrams * logQuantity,
        );

        if (widget.onLogToMeal != null) {
          await widget.onLogToMeal!(logEntry);
        } else {
          await ref.read(dailyLogDaoProvider).addLog(logEntry);
        }
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isDeepLinkImport
                  ? l10n.foodAddedMessage
                  : l10n.customFoodCreatedMessage,
            ),
          ),
        );
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      } else {
        GoRouter.maybeOf(context)?.go(AppRoutes.dashboard);
      }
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
        title: Text(
          _isDeepLinkImport
              ? l10n.importFromChefLabTitle
              : l10n.createCustomFood,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: NutritionSourceBadge(
                    source: _resolvedSource,
                    compact: false,
                  ),
                ),
                const SizedBox(height: 10),
                if (_isDeepLinkImport) ...<Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.restaurant_menu_rounded,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.importFromChefLabHint,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (widget.initialDeepLink!.preparationForm != null ||
                              widget.initialDeepLink!.unit != null) ...<Widget>[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                if (widget.initialDeepLink!.preparationForm !=
                                    null)
                                  Chip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: const Icon(
                                      Icons.local_fire_department_outlined,
                                      size: 16,
                                    ),
                                    label: Text(
                                      '${l10n.chefLabFoodFormLabel}: '
                                      '${DeepLinkService.localizePreparationForm(widget.initialDeepLink!.preparationForm!, Localizations.localeOf(context).languageCode)}',
                                    ),
                                  ),
                                if (widget.initialDeepLink!.unit != null)
                                  Chip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: const Icon(
                                      Icons.scale_outlined,
                                      size: 16,
                                    ),
                                    label: Text(
                                      '${l10n.chefLabUnitLabel}: '
                                      '${widget.initialDeepLink!.formattedServingLabel(languageCode: Localizations.localeOf(context).languageCode)}',
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            l10n.selectMealLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: MealType.values.map((MealType meal) {
                              return ChoiceChip(
                                label: Text(_mealLabel(meal, l10n)),
                                selected: _selectedMealType == meal,
                                onSelected: (_) {
                                  setState(() => _selectedMealType = meal);
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else ...<Widget>[
                  FilledButton.tonalIcon(
                    onPressed:
                        _isScanningOcr ? null : _onScanNutritionLabelPressed,
                    icon: _isScanningOcr
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.document_scanner_rounded),
                    label: Text(
                      _isScanningOcr
                          ? l10n.ocrScanning
                          : l10n.scanNutritionLabel,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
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
                const SizedBox(height: 16),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    leading: Icon(
                      Icons.receipt_long_rounded,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      l10n.nutritionLabelDetailsOptional,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: _fiberController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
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
                              keyboardType:
                                  const TextInputType.numberWithOptions(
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
                              keyboardType:
                                  const TextInputType.numberWithOptions(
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
                              controller: _addedSugarController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.addedSugarOptional,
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
                              controller: _saturatedFatController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.saturatedFatOptional,
                              ),
                              validator: (String? v) =>
                                  _validateOptionalNonNegative(v, l10n),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _transFatController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.transFatOptional,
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
                              controller: _cholesterolController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.cholesterolMgOptional,
                              ),
                              validator: (String? v) =>
                                  _validateOptionalNonNegative(v, l10n),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _vitaminDController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.vitaminDMcgOptional,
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
                              controller: _calciumController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.calciumMgOptional,
                              ),
                              validator: (String? v) =>
                                  _validateOptionalNonNegative(v, l10n),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _ironController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.ironMgOptional,
                              ),
                              validator: (String? v) =>
                                  _validateOptionalNonNegative(v, l10n),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _potassiumController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.potassiumMgOptional,
                        ),
                        validator: (String? v) =>
                            _validateOptionalNonNegative(v, l10n),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: _vitaminB12Controller,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.vitaminB12McgOptional,
                              ),
                              validator: (String? v) =>
                                  _validateOptionalNonNegative(v, l10n),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _magnesiumController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.magnesiumMgOptional,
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
                              controller: _zincController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.zincMgOptional,
                              ),
                              validator: (String? v) =>
                                  _validateOptionalNonNegative(v, l10n),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _omega3Controller,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.omega3GramsOptional,
                              ),
                              validator: (String? v) =>
                                  _validateOptionalNonNegative(v, l10n),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
                      : Text(_isDeepLinkImport ? l10n.addToMeal : l10n.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
