import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/widgets/nutrition_facts_table.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/data/last_used_portion_store.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';
import 'package:macrolab/features/food_log/domain/last_used_portion.dart';
import 'package:macrolab/features/food_log/domain/serving_size_presets.dart';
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
  LastUsedPortion? initialLastPortion,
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
        initialLastPortion: initialLastPortion,
      );
    },
  );
  return added ?? false;
}

/// Interactive bottom sheet letting the user choose a household, estimated, or
/// gram unit, pick or type a quantity, preview live macros, and log the entry
/// to Drift while remembering the last used portion per food.
class PortionSelectorSheet extends ConsumerStatefulWidget {
  const PortionSelectorSheet({
    super.key,
    required this.food,
    required this.mealType,
    required this.dateIso,
    this.initialUnits,
    this.initialLastPortion,
    this.onConfirmLog,
  });

  final Food food;
  final MealType mealType;
  final String dateIso;
  final List<FoodUnit>? initialUnits;

  /// Optional preloaded last-used portion (useful in tests or pre-hydrated callers).
  final LastUsedPortion? initialLastPortion;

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
  LastUsedPortion? _lastUsedPortion;
  double? _quantity = 1.0;
  bool _isLoadingUnits = false;
  bool _isSaving = false;
  bool _userModifiedPortion = false;

  static const List<double> _unitQuickQuantities = <double>[0.5, 1, 1.5, 2];
  static const List<double> _gramQuickQuantities = <double>[50, 100, 150, 200];

  bool get _supportsPreparationToggle =>
      FoodPortionCalculator.supportsPreparationToggle(widget.food);

  List<HouseholdServingPreset> get _estimatedPresets =>
      ServingSizePresets.forFood(
        widget.food,
        preparationState:
            _supportsPreparationToggle ? _preparationState : null,
      );

  @override
  void initState() {
    super.initState();
    _preparationState = FoodPortionCalculator.defaultPreparationState(
      widget.food,
    );
    _quantityController = TextEditingController(text: '1');

    if (widget.initialUnits != null) {
      _applyUnits(widget.initialUnits!);
      if (widget.initialLastPortion != null &&
          widget.initialLastPortion!.isValid) {
        _lastUsedPortion = widget.initialLastPortion;
        _applyLastUsedPortion(widget.initialLastPortion!);
      } else {
        unawaited(_loadLastUsedPortion(allowDbFallback: false));
      }
    } else {
      unawaited(_loadUnitsAndLastPortion());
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

  Future<void> _loadUnitsAndLastPortion() async {
    setState(() => _isLoadingUnits = true);
    try {
      final List<FoodUnit> units =
          await ref.read(foodDaoProvider).getUnitsForFood(widget.food.id);
      final LastUsedPortion? lastUsed = await _resolveLastUsedPortion(
        allowDbFallback: true,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _applyUnits(units);
        _lastUsedPortion = lastUsed;
        if (lastUsed != null && !_userModifiedPortion) {
          _applyLastUsedPortion(lastUsed);
        }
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

  Future<void> _loadLastUsedPortion({required bool allowDbFallback}) async {
    final LastUsedPortion? lastUsed = await _resolveLastUsedPortion(
      allowDbFallback: allowDbFallback,
    );
    if (!mounted || lastUsed == null) {
      return;
    }
    setState(() {
      _lastUsedPortion = lastUsed;
      if (!_userModifiedPortion) {
        _applyLastUsedPortion(lastUsed);
      }
    });
  }

  Future<LastUsedPortion?> _resolveLastUsedPortion({
    required bool allowDbFallback,
  }) async {
    try {
      final LastUsedPortion? stored =
          await ref.read(lastUsedPortionStoreProvider).getForFood(
                widget.food.id,
              );
      if (stored != null && stored.isValid) {
        return stored;
      }
      if (!allowDbFallback) {
        return null;
      }
      final DailyLog? latestLog = await ref
          .read(dailyLogDaoProvider)
          .getLatestLogForFood(widget.food.id);
      if (latestLog == null) {
        return null;
      }
      return LastUsedPortion.fromDailyLog(latestLog);
    } catch (e, st) {
      AppLogger.error(
        'PortionSelectorSheet',
        e,
        st,
        'Failed loading last used portion for foodId=${widget.food.id}',
      );
      return null;
    }
  }

  void _applyLastUsedPortion(LastUsedPortion lastUsed) {
    if (!lastUsed.isValid) {
      return;
    }

    if (_supportsPreparationToggle && lastUsed.preparationState != null) {
      _preparationState = lastUsed.preparationState == 'raw'
          ? PreparationState.raw
          : PreparationState.cooked;
    }

    if (lastUsed.isGramUnit) {
      _selectedOption = PortionOption.standard1g;
      _quantity = lastUsed.totalGrams;
      _quantityController.text = _formatNumber(lastUsed.totalGrams);
      return;
    }

    for (final PortionOption option in _options) {
      final bool labelMatches = option.labelEn == lastUsed.unitLabelEn ||
          option.labelEs == lastUsed.unitLabelEs;
      final bool gramsMatch =
          (option.gramsEquivalent - lastUsed.gramsEquivalent).abs() < 0.1;
      if (labelMatches && gramsMatch) {
        _selectedOption = option;
        _quantity = lastUsed.quantity;
        _quantityController.text = _formatNumber(lastUsed.quantity);
        return;
      }
    }

    for (final HouseholdServingPreset preset in _estimatedPresets) {
      final bool labelMatches = preset.labelEn == lastUsed.unitLabelEn ||
          preset.labelEs == lastUsed.unitLabelEs;
      final bool gramsMatch =
          (preset.grams - lastUsed.gramsEquivalent).abs() < 0.1;
      if (labelMatches && gramsMatch) {
        _selectedOption = PortionOption.fromHouseholdPreset(preset);
        _quantity = lastUsed.quantity;
        _quantityController.text = _formatNumber(lastUsed.quantity);
        return;
      }
    }

    // Fallback: select 1 g unit with the exact remembered total grams.
    _selectedOption = PortionOption.standard1g;
    _quantity = lastUsed.totalGrams;
    _quantityController.text = _formatNumber(lastUsed.totalGrams);
  }

  String _formatNumber(double value) {
    if ((value - value.roundToDouble()).abs() < 0.001) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  double? _parseNumber(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  void _selectOption(PortionOption option) {
    _userModifiedPortion = true;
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

  void _selectEstimatedPreset(HouseholdServingPreset preset) {
    _userModifiedPortion = true;
    final PortionOption option = PortionOption.fromHouseholdPreset(preset);
    setState(() {
      _selectedOption = option;
      _quantity = 1.0;
      _quantityController.text = '1';
    });
  }

  void _setQuickQuantity(double value) {
    _userModifiedPortion = true;
    setState(() {
      _quantity = value;
      _quantityController.text = _formatNumber(value);
    });
  }

  void _onPreparationStateChanged(PreparationState nextState) {
    _userModifiedPortion = true;
    setState(() {
      _preparationState = nextState;
      if (_selectedOption.isEstimated) {
        final List<HouseholdServingPreset> available = _estimatedPresets;
        final bool stillValid = available.any(
          (HouseholdServingPreset p) =>
              p.labelEn == _selectedOption.labelEn &&
              (p.grams - _selectedOption.gramsEquivalent).abs() < 0.01,
        );
        if (!stillValid) {
          _selectedOption = _options.first;
          final double defaultQty = _selectedOption.isGramUnit ? 100.0 : 1.0;
          _quantity = defaultQty;
          _quantityController.text = _formatNumber(defaultQty);
        }
      }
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

      await ref.read(lastUsedPortionStoreProvider).save(
            LastUsedPortion(
              foodId: widget.food.id,
              quantity: qty,
              gramsEquivalent: _selectedOption.gramsEquivalent,
              totalGrams: enteredGrams,
              unitLabelEn: _selectedOption.labelEn,
              unitLabelEs: _selectedOption.labelEs,
              isGramUnit: _selectedOption.isGramUnit,
              isEstimated: _selectedOption.isEstimated,
              preparationState:
                  _supportsPreparationToggle ? _preparationState.name : null,
              updatedAtIso: DateTime.now().toIso8601String(),
            ),
          );

      if (mounted && Navigator.of(context).canPop()) {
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
    final List<HouseholdServingPreset> estimatedPresets = _estimatedPresets;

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
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  NutritionSourceBadge(
                    source: FoodNutritionSource.resolve(
                      rawSource: widget.food.source,
                      isCustom: widget.food.isCustom,
                    ),
                    compact: false,
                  ),
                  if (_lastUsedPortion != null)
                    _LastUsedPortionChip(
                      portion: _lastUsedPortion!,
                      languageCode: languageCode,
                      onPressed: () {
                        setState(() {
                          _userModifiedPortion = true;
                          _applyLastUsedPortion(_lastUsedPortion!);
                        });
                      },
                    ),
                ],
              ),
              if (FoodNutritionSource.resolve(
                    rawSource: widget.food.source,
                    isCustom: widget.food.isCustom,
                  ) ==
                  FoodNutritionSource.icbfEstimated) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  l10n.icbfEstimatedSourceNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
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
                      _onPreparationStateChanged(selection.first);
                    }
                  },
                ),
              ],
              const SizedBox(height: 10),
              Text(
                l10n.unit,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              if (_isLoadingUnits)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _options.map((PortionOption option) {
                    final bool isSelected = !_selectedOption.isEstimated &&
                        (identical(option, _selectedOption) ||
                            (option.labelEn == _selectedOption.labelEn &&
                                option.gramsEquivalent ==
                                    _selectedOption.gramsEquivalent));
                    final String baseLabel = option.localizedLabel(languageCode);
                    final String chipLabel = option.isGramUnit ||
                            option.labelEn == '100 g'
                        ? baseLabel
                        : '$baseLabel (${_formatNumber(option.gramsEquivalent)} ${l10n.gramsShort})';

                    return ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(chipLabel),
                      selected: isSelected,
                      onSelected: (_) => _selectOption(option),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  isDense: true,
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
                  _userModifiedPortion = true;
                  setState(() => _quantity = _parseNumber(value));
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: quickValues.map((double preset) {
                  return ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(_formatNumber(preset)),
                    onPressed: () => _setQuickQuantity(preset),
                  );
                }).toList(),
              ),
              if (estimatedPresets.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                EstimatedServingPresetsBar(
                  presets: estimatedPresets,
                  languageCode: languageCode,
                  selectedPreset: _selectedOption.isEstimated
                      ? estimatedPresets.cast<HouseholdServingPreset?>().firstWhere(
                            (HouseholdServingPreset? p) =>
                                p != null &&
                                p.labelEn == _selectedOption.labelEn &&
                                (p.grams - _selectedOption.gramsEquivalent)
                                        .abs() <
                                    0.01,
                            orElse: () => null,
                          )
                      : null,
                  onSelectPreset: _selectEstimatedPreset,
                ),
              ],
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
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
                      const SizedBox(height: 8),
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
                      const SizedBox(height: 8),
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
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  dense: true,
                  tilePadding: const EdgeInsets.symmetric(horizontal: 14),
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
              const SizedBox(height: 12),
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

/// Reusable compact row of curated **estimated** household serving chips with
/// a subtle `Estimated` / `Estimado` badge, used in both portion logging and
/// diary portion editing sheets.
class EstimatedServingPresetsBar extends StatelessWidget {
  const EstimatedServingPresetsBar({
    super.key,
    required this.presets,
    required this.languageCode,
    required this.onSelectPreset,
    this.selectedPreset,
  });

  final List<HouseholdServingPreset> presets;
  final String languageCode;
  final HouseholdServingPreset? selectedPreset;
  final ValueChanged<HouseholdServingPreset> onSelectPreset;

  String _formatGrams(double value) {
    if ((value - value.roundToDouble()).abs() < 0.001) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    if (presets.isEmpty) {
      return const SizedBox.shrink();
    }

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.estimatedHouseholdPortions,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                l10n.estimatedBadge,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        ...presets.map((HouseholdServingPreset preset) {
          final bool isSelected =
              selectedPreset != null && selectedPreset!.id == preset.id;
          final String label = preset.localizedLabel(languageCode);
          final String gramsText = _formatGrams(preset.grams);
          final String unitSuffix = preset.isLiquidMl
              ? '${l10n.mlUnit}/${l10n.gramsShort}'
              : l10n.gramsShort;

          return Semantics(
            button: true,
            selected: isSelected,
            label: l10n.semanticsEstimatedPortion(label, gramsText),
            child: ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text('$label (≈ $gramsText $unitSuffix)'),
              selected: isSelected,
              onSelected: (_) => onSelectPreset(preset),
            ),
          );
        }),
      ],
    );
  }
}

class _LastUsedPortionChip extends StatelessWidget {
  const _LastUsedPortionChip({
    required this.portion,
    required this.languageCode,
    required this.onPressed,
  });

  final LastUsedPortion portion;
  final String languageCode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String summary = portion.formattedSummary(
      languageCode,
      l10n.gramsShort,
    );
    return Semantics(
      button: true,
      label: l10n.semanticsLastUsedPortion(summary),
      child: ActionChip(
        visualDensity: VisualDensity.compact,
        avatar: const Icon(Icons.history_rounded, size: 16),
        label: Text(l10n.lastUsedPortionChip(summary)),
        onPressed: onPressed,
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
