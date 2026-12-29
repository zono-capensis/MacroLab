import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/widgets/nutrition_facts_table.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/presentation/widgets/nutrition_source_badge.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Opens the live portion selector modal sheet for [food] and returns `true`
/// if the user confirmed and logged the entry.
Future<bool> showPortionSelectorSheet(
  BuildContext context, {
  required Food food,
  required MealType mealType,
  required String dateIso,
  List<FoodUnit>? initialUnits,
}) async {
  final bool? added = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return PortionSelectorSheet(
        food: food,
        mealType: mealType,
        dateIso: dateIso,
        initialUnits: initialUnits,
      );
    },
  );
  return added ?? false;
}

/// Interactive bottom sheet letting the user choose a household or gram unit,
/// pick or type a quantity, preview live macros, and log the entry to Drift.
class PortionSelectorSheet extends ConsumerStatefulWidget {
  const PortionSelectorSheet({
    super.key,
    required this.food,
    required this.mealType,
    required this.dateIso,
    this.initialUnits,
    this.onConfirmLog,
  });

  final Food food;
  final MealType mealType;
  final String dateIso;
  final List<FoodUnit>? initialUnits;

  /// Optional callback overriding default Drift persistence (useful in tests).
  final Future<void> Function(DailyLogsCompanion entry)? onConfirmLog;

  @override
  ConsumerState<PortionSelectorSheet> createState() =>
      _PortionSelectorSheetState();
}

class _PortionSelectorSheetState extends ConsumerState<PortionSelectorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantityController;

  List<PortionOption> _options = <PortionOption>[
    PortionOption.standard100g,
    PortionOption.standard1g,
  ];
  PortionOption _selectedOption = PortionOption.standard100g;
  late PreparationState _preparationState;
  double? _quantity = 1.0;
  bool _isLoadingUnits = false;
  bool _isSaving = false;

  static const List<double> _unitQuickQuantities = <double>[0.5, 1, 1.5, 2];
  static const List<double> _gramQuickQuantities = <double>[50, 100, 150, 200];

  bool get _supportsPreparationToggle =>
      FoodPortionCalculator.supportsPreparationToggle(widget.food);

  @override
  void initState() {
    super.initState();
    _preparationState = FoodPortionCalculator.defaultPreparationState(
      widget.food,
    );
    _quantityController = TextEditingController(text: '1');

    if (widget.initialUnits != null) {
      _applyUnits(widget.initialUnits!);
    } else {
      _loadUnits();
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _applyUnits(List<FoodUnit> units) {
    final List<PortionOption> built = PortionOption.fromFoodUnits(units);
    _options = built;
    _selectedOption = built.first;
    final double defaultQty = _selectedOption.isGramUnit ? 100.0 : 1.0;
    _quantity = defaultQty;
    _quantityController.text = _formatNumber(defaultQty);
  }

  Future<void> _loadUnits() async {
    setState(() => _isLoadingUnits = true);
    try {
      final List<FoodUnit> units =
          await ref.read(foodDaoProvider).getUnitsForFood(widget.food.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _applyUnits(units);
        _isLoadingUnits = false;
      });
    } catch (e, st) {
      AppLogger.error(
        'PortionSelectorSheet',
        e,
        st,
        'Failed loading household units for foodId=${widget.food.id}',
      );
      if (mounted) {
        setState(() => _isLoadingUnits = false);
      }
    }
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toString();
  }

  double? _parseNumber(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  void _selectOption(PortionOption option) {
    final bool switchedToGram = option.isGramUnit && !_selectedOption.isGramUnit;
    final bool switchedFromGram =
        !option.isGramUnit && _selectedOption.isGramUnit;

    setState(() {
      _selectedOption = option;
      if (switchedToGram) {
        _quantity = 100.0;
        _quantityController.text = '100';
      } else if (switchedFromGram) {
        _quantity = 1.0;
        _quantityController.text = '1';
      }
    });
  }

  void _setQuickQuantity(double value) {
    setState(() {
      _quantity = value;
      _quantityController.text = _formatNumber(value);
    });
  }

  Future<void> _onConfirm() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final double? qty = _parseNumber(_quantityController.text);
    if (qty == null || qty <= 0) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final double enteredGrams = qty * _selectedOption.gramsEquivalent;
      final double effectiveGrams = _supportsPreparationToggle
          ? FoodPortionCalculator.convertToStoredGrams(
              food: widget.food,
              enteredGrams: enteredGrams,
              selectedState: _preparationState,
            )
          : enteredGrams;

      final bool showStateSuffix = _supportsPreparationToggle &&
          _preparationState !=
              FoodPortionCalculator.defaultPreparationState(widget.food);
      final String unitLabelEn = showStateSuffix
          ? '${_selectedOption.labelEn} '
              '(${_preparationState == PreparationState.raw ? 'Raw' : 'Cooked'})'
          : _selectedOption.labelEn;
      final String unitLabelEs = showStateSuffix
          ? '${_selectedOption.labelEs} '
              '(${_preparationState == PreparationState.raw ? 'Crudo' : 'Cocido'})'
          : _selectedOption.labelEs;

      final DailyLogsCompanion entry = DailyLogsCompanion.insert(
        logDate: widget.dateIso,
        mealType: widget.mealType.storageValue,
        foodId: Value<int?>(widget.food.id),
        quantity: qty,
        unitLabelEn: unitLabelEn,
        unitLabelEs: unitLabelEs,
        totalGrams: effectiveGrams,
      );

      if (widget.onConfirmLog != null) {
        await widget.onConfirmLog!(entry);
      } else {
        await ref.read(dailyLogDaoProvider).addLog(entry);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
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
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final String foodName =
        languageCode == 'es' ? widget.food.nameEs : widget.food.nameEn;
    final double safeQty = (_quantity != null && _quantity! > 0) ? _quantity! : 0;
    final PortionNutritionPreview preview =
        FoodPortionCalculator.calculatePortion(
      food: widget.food,
      quantity: safeQty,
      gramsEquivalent: _selectedOption.gramsEquivalent,
      preparationState: _supportsPreparationToggle ? _preparationState : null,
    );
    final List<double> quickValues = _selectedOption.isGramUnit
        ? _gramQuickQuantities
        : _unitQuickQuantities;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                foodName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.food.brand != null &&
                  widget.food.brand!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  widget.food.brand!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: NutritionSourceBadge(
                  source: FoodNutritionSource.resolve(
                    rawSource: widget.food.source,
                    isCustom: widget.food.isCustom,
                  ),
                  compact: false,
                ),
              ),
              if (_supportsPreparationToggle) ...<Widget>[
                const SizedBox(height: 14),
                Text(
                  l10n.preparationState,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<PreparationState>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<PreparationState>>[
                    ButtonSegment<PreparationState>(
                      value: PreparationState.raw,
                      label: Text(l10n.rawState),
                      icon: const Icon(Icons.grass_rounded, size: 18),
                    ),
                    ButtonSegment<PreparationState>(
                      value: PreparationState.cooked,
                      label: Text(l10n.cookedState),
                      icon: const Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                      ),
                    ),
                  ],
                  selected: <PreparationState>{_preparationState},
                  onSelectionChanged: (Set<PreparationState> selection) {
                    if (selection.isNotEmpty) {
                      setState(() => _preparationState = selection.first);
                    }
                  },
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.unit,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (_isLoadingUnits)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _options.map((PortionOption option) {
                    final bool isSelected = identical(option, _selectedOption) ||
                        (option.labelEn == _selectedOption.labelEn &&
                            option.gramsEquivalent ==
                                _selectedOption.gramsEquivalent);
                    final String baseLabel = option.localizedLabel(languageCode);
                    final String chipLabel = option.isGramUnit ||
                            option.labelEn == '100 g'
                        ? baseLabel
                        : '$baseLabel (${_formatNumber(option.gramsEquivalent)} ${l10n.gramsShort})';

                    return ChoiceChip(
                      label: Text(chipLabel),
                      selected: isSelected,
                      onSelected: (_) => _selectOption(option),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.quantity,
                  suffixText: _selectedOption.localizedLabel(languageCode),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.validationRequired;
                  }
                  final double? parsed = _parseNumber(value);
                  if (parsed == null) {
                    return l10n.validationInvalidNumber;
                  }
                  if (parsed <= 0) {
                    return l10n.validationPositiveNumber;
                  }
                  return null;
                },
                onChanged: (String value) {
                  setState(() => _quantity = _parseNumber(value));
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: quickValues.map((double preset) {
                  return ActionChip(
                    label: Text(_formatNumber(preset)),
                    onPressed: () => _setQuickQuantity(preset),
                  );
                }).toList(),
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
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${l10n.totalWeight}: '
                                  '${preview.enteredGrams.round()} ${l10n.gramsShort}',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: kTabularFigures,
                                  ),
                                ),
                                if (preview.wasConverted) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${l10n.nutritionalEquivalent}: '
                                    '${preview.totalGrams.round()} ${l10n.gramsShort}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: kTabularFigures,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Text(
                            '${preview.calories.round()} ${l10n.kcalUnit}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: macroColors.calories,
                              fontWeight: FontWeight.w700,
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _MacroPreviewPill(
                              label: l10n.protein,
                              value:
                                  '${preview.proteinGrams.toStringAsFixed(1)}${l10n.gramsShort}',
                              color: macroColors.protein,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MacroPreviewPill(
                              label: l10n.carbs,
                              value:
                                  '${preview.carbsGrams.toStringAsFixed(1)}${l10n.gramsShort}',
                              color: macroColors.carbs,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MacroPreviewPill(
                              label: l10n.fats,
                              value:
                                  '${preview.fatsGrams.toStringAsFixed(1)}${l10n.gramsShort}',
                              color: macroColors.fats,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: <Widget>[
                          Text(
                            '${l10n.fiber}: ${NutritionFactsTable.formatDecimalAmount(preview.fiberGrams, l10n.gramsShort)}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                          Text(
                            '${l10n.sodium}: ${NutritionFactsTable.formatWholeAmount(preview.sodiumMg, l10n.mgUnit)}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  leading: Icon(
                    Icons.receipt_long_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  title: Text(
                    l10n.viewFullNutritionFacts,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: <Widget>[
                    NutritionFactsTable(
                      food: widget.food,
                      totalGrams: preview.totalGrams,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isSaving ? null : _onConfirm,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.addToMeal),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroPreviewPill extends StatelessWidget {
  const _MacroPreviewPill({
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
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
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
