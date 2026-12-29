import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/widgets/nutrition_facts_table.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/domain/serving_size_presets.dart';
import 'package:macrolab/features/food_log/presentation/widgets/portion_selector_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

enum _MealCardMenuAction {
  aiMealPhoto,
  aiMealText,
  quickAdd,
  copyYesterday,
  copyOtherDate,
}

/// Fitia-inspired meal block card with a distinctive color badge per meal,
/// tabular kcal subtotal, contextual quick-actions menu (`Quick Add`,
/// `Copy from yesterday`, `Copy from another date`), direct top-right `+`
/// button, and clean food rows with quick edit and delete actions.
class MealSectionCard extends StatelessWidget {
  const MealSectionCard({
    super.key,
    required this.section,
    required this.onAddFood,
    required this.onUpdateQuantity,
    required this.onDeleteLog,
    this.onUpdatePortion,
    this.onAiMealPhoto,
    this.onAiMealText,
    this.onQuickAdd,
    this.onCopyFromYesterday,
    this.onCopyFromAnotherDate,
  });

  final MealSectionSummary section;
  final VoidCallback onAddFood;
  final Future<void> Function(
    LoggedFoodItem item,
    double newQuantity,
    double newTotalGrams,
  ) onUpdateQuantity;
  final Future<void> Function(
    LoggedFoodItem item,
    double newQuantity,
    double newTotalGrams, {
    String? unitLabelEn,
    String? unitLabelEs,
    bool isEstimated,
  })? onUpdatePortion;
  final Future<void> Function(int logId) onDeleteLog;
  final VoidCallback? onAiMealPhoto;
  final VoidCallback? onAiMealText;
  final VoidCallback? onQuickAdd;
  final VoidCallback? onCopyFromYesterday;
  final VoidCallback? onCopyFromAnotherDate;

  String _mealTitle(AppLocalizations l10n) {
    return switch (section.mealType) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

  IconData _mealIcon() {
    return switch (section.mealType) {
      MealType.breakfast => Icons.wb_sunny_rounded,
      MealType.lunch => Icons.restaurant_rounded,
      MealType.dinner => Icons.nights_stay_rounded,
      MealType.snack => Icons.local_cafe_rounded,
    };
  }

  Color _mealAccent(MacroColors macroColors) {
    return switch (section.mealType) {
      MealType.breakfast => macroColors.carbs,
      MealType.lunch => macroColors.calories,
      MealType.dinner => macroColors.fats,
      MealType.snack => macroColors.protein,
    };
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteLogTitle),
          content: Text(l10n.deleteLogConfirm),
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
    return confirmed ?? false;
  }

  Future<void> _showEditQuantitySheet(
    BuildContext context,
    LoggedFoodItem item,
  ) async {
    final ({
      double quantity,
      double totalGrams,
      String? unitLabelEn,
      String? unitLabelEs,
      bool isEstimated,
    })? updated = await showModalBottomSheet<
        ({
          double quantity,
          double totalGrams,
          String? unitLabelEn,
          String? unitLabelEs,
          bool isEstimated,
        })>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return _EditQuantitySheet(item: item);
      },
    );

    if (updated != null &&
        (updated.quantity > 0 || updated.totalGrams > 0)) {
      if (onUpdatePortion != null) {
        await onUpdatePortion!(
          item,
          updated.quantity,
          updated.totalGrams,
          unitLabelEn: updated.unitLabelEn,
          unitLabelEs: updated.unitLabelEs,
          isEstimated: updated.isEstimated,
        );
      } else {
        await onUpdateQuantity(item, updated.quantity, updated.totalGrams);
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
    final Color badgeColor = _mealAccent(macroColors);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _mealIcon(),
                    size: 20,
                    color: badgeColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _mealTitle(l10n),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        section.hasCalorieGoal
                            ? '${section.totals.calories.round()} / ${section.targetCalories!.round()} ${l10n.kcalUnit}'
                            : '${section.totals.calories.round()} ${l10n.kcalUnit}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: section.isOverCalorieGoal
                              ? macroColors.excess
                              : (section.totals.calories > 0
                                  ? macroColors.calories
                                  : colorScheme.onSurfaceVariant),
                          fontWeight: FontWeight.w700,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onAiMealPhoto != null ||
                    onAiMealText != null ||
                    onQuickAdd != null ||
                    onCopyFromYesterday != null ||
                    onCopyFromAnotherDate != null)
                  Semantics(
                    button: true,
                    label: l10n.mealOptions,
                    child: PopupMenuButton<_MealCardMenuAction>(
                      tooltip: l10n.mealOptions,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      onSelected: (_MealCardMenuAction action) {
                        switch (action) {
                          case _MealCardMenuAction.aiMealPhoto:
                            onAiMealPhoto?.call();
                          case _MealCardMenuAction.aiMealText:
                            onAiMealText?.call();
                          case _MealCardMenuAction.quickAdd:
                            onQuickAdd?.call();
                          case _MealCardMenuAction.copyYesterday:
                            onCopyFromYesterday?.call();
                          case _MealCardMenuAction.copyOtherDate:
                            onCopyFromAnotherDate?.call();
                        }
                      },
                      itemBuilder: (BuildContext menuContext) =>
                          <PopupMenuEntry<_MealCardMenuAction>>[
                        if (onAiMealPhoto != null)
                          PopupMenuItem<_MealCardMenuAction>(
                            value: _MealCardMenuAction.aiMealPhoto,
                            child: Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Text(l10n.aiMealPhotoTitle),
                              ],
                            ),
                          ),
                        if (onAiMealText != null)
                          PopupMenuItem<_MealCardMenuAction>(
                            value: _MealCardMenuAction.aiMealText,
                            child: Row(
                              children: <Widget>[
                                const Icon(Icons.edit_note_rounded, size: 18),
                                const SizedBox(width: 10),
                                Text(l10n.aiDescribeMealTitle),
                              ],
                            ),
                          ),
                      if (onQuickAdd != null)
                        PopupMenuItem<_MealCardMenuAction>(
                          value: _MealCardMenuAction.quickAdd,
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.bolt_rounded, size: 18),
                              const SizedBox(width: 10),
                              Text(l10n.quickAddMacros),
                            ],
                          ),
                        ),
                      if (onCopyFromYesterday != null)
                        PopupMenuItem<_MealCardMenuAction>(
                          value: _MealCardMenuAction.copyYesterday,
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.history_rounded, size: 18),
                              const SizedBox(width: 10),
                              Text(l10n.copyFromYesterday),
                            ],
                          ),
                        ),
                      if (onCopyFromAnotherDate != null)
                        PopupMenuItem<_MealCardMenuAction>(
                          value: _MealCardMenuAction.copyOtherDate,
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.event_repeat_rounded, size: 18),
                              const SizedBox(width: 10),
                              Text(l10n.copyFromAnotherDate),
                            ],
                          ),
                        ),
                    ],
                  ),
                  ),
                Semantics(
                  button: true,
                  label: l10n.semanticsMealAddFood(_mealTitle(l10n)),
                  child: IconButton.filledTonal(
                    tooltip: l10n.addFood,
                    onPressed: onAddFood,
                    style: IconButton.styleFrom(
                      backgroundColor: badgeColor.withValues(alpha: 0.16),
                      foregroundColor: badgeColor,
                      minimumSize: const Size(38, 38),
                      padding: EdgeInsets.zero,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 22),
                  ),
                ),
              ],
            ),
          ),
          if (section.hasGoal)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: _MealGoalProgressStrip(
                section: section,
                macroColors: macroColors,
              ),
            ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          if (section.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                l10n.noFoodsLogged,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            Column(
              children: <Widget>[
                for (int i = 0; i < section.items.length; i++) ...<Widget>[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colorScheme.outlineVariant,
                    ),
                  _LoggedFoodRow(
                    item: section.items[i],
                    languageCode: languageCode,
                    onEdit: () =>
                        _showEditQuantitySheet(context, section.items[i]),
                    onConfirmDelete: () => _confirmDelete(context),
                    onDelete: () => onDeleteLog(section.items[i].log.id),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _MealGoalProgressStrip extends StatelessWidget {
  const _MealGoalProgressStrip({
    required this.section,
    required this.macroColors,
  });

  final MealSectionSummary section;
  final MacroColors macroColors;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (section.hasCalorieGoal) ...<Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: section.calorieGoalProgress,
              minHeight: 4,
              backgroundColor: colorScheme.outlineVariant.withValues(alpha: 0.7),
              color: section.isOverCalorieGoal
                  ? macroColors.excess
                  : macroColors.calories,
            ),
          ),
        ],
        if (section.hasMinProteinGoal) ...<Widget>[
          if (section.hasCalorieGoal) const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Text(
                '${l10n.minProteinShort}: '
                '${section.totals.proteinGrams.round()} / '
                '${section.minProteinGrams!.round()}${l10n.gramsShort}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: section.metMinProteinGoal
                      ? macroColors.calories
                      : macroColors.protein,
                  fontWeight: FontWeight.w700,
                  fontFeatures: kTabularFigures,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: section.proteinGoalProgress,
                    minHeight: 4,
                    backgroundColor:
                        colorScheme.outlineVariant.withValues(alpha: 0.7),
                    color: section.metMinProteinGoal
                        ? macroColors.calories
                        : macroColors.protein,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LoggedFoodRow extends StatelessWidget {
  const _LoggedFoodRow({
    required this.item,
    required this.languageCode,
    required this.onEdit,
    required this.onConfirmDelete,
    required this.onDelete,
  });

  final LoggedFoodItem item;
  final String languageCode;
  final VoidCallback? onEdit;
  final Future<bool> Function() onConfirmDelete;
  final Future<void> Function() onDelete;

  String _formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final String quantityText = _formatQuantity(item.log.quantity);
    final String unitLabel = item.localizedUnit(languageCode);
    final String gramsText = '${item.log.totalGrams.round()} ${l10n.gramsShort}';
    final String sodiumSuffix = item.sodiumMg > 0
        ? ' · ${item.sodiumMg.round()} ${l10n.mgUnit} ${l10n.sodium}'
        : '';
    final String subtitleText = item.isQuickAdd
        ? '${l10n.protein[0]} ${item.proteinGrams.round()}${l10n.gramsShort} · '
            '${l10n.carbs[0]} ${item.carbsGrams.round()}${l10n.gramsShort} · '
            '${l10n.fats[0]} ${item.fatsGrams.round()}${l10n.gramsShort}$sodiumSuffix'
        : '$quantityText × $unitLabel · $gramsText$sodiumSuffix';

    return Dismissible(
      key: ValueKey<int>(item.log.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onConfirmDelete(),
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline_rounded,
          color: colorScheme.onErrorContainer,
        ),
      ),
      child: InkWell(
        onTap: onEdit,
        child: Padding(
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
                      subtitleText,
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
              const SizedBox(width: 8),
              Text(
                '${item.calories.round()} ${l10n.kcalUnit}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: kTabularFigures,
                ),
              ),
              if (onEdit != null)
                Semantics(
                  button: true,
                  label: l10n.editQuantity,
                  child: IconButton(
                    tooltip: l10n.editQuantity,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    onPressed: onEdit,
                  ),
                ),
              Semantics(
                button: true,
                label: l10n.semanticsDeleteEntry(
                  item.localizedName(languageCode),
                ),
                child: IconButton(
                  tooltip: l10n.delete,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () async {
                    final bool confirmed = await onConfirmDelete();
                    if (confirmed) {
                      await onDelete();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditQuantitySheet extends StatefulWidget {
  const _EditQuantitySheet({required this.item});

  final LoggedFoodItem item;

  @override
  State<_EditQuantitySheet> createState() => _EditQuantitySheetState();
}

class _EditQuantitySheetState extends State<_EditQuantitySheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  double? _inputValue;
  HouseholdServingPreset? _selectedPreset;
  bool _editingCustomGrams = false;

  /// True for AI-estimated entries saved via `addQuickMacroLog` with a positive
  /// `totalGrams` (lets users edit grams directly and rescales macros).
  bool get _editsQuickGrams =>
      widget.item.isQuickAdd && widget.item.log.totalGrams > 0;

  bool get _editsQuickMultiplier =>
      widget.item.isQuickAdd && widget.item.log.totalGrams <= 0;

  List<HouseholdServingPreset> get _estimatedPresets =>
      (!widget.item.isQuickAdd && widget.item.food != null)
          ? ServingSizePresets.forFood(widget.item.food!)
          : const <HouseholdServingPreset>[];

  @override
  void initState() {
    super.initState();
    final double initial = _editsQuickGrams
        ? widget.item.log.totalGrams
        : widget.item.log.quantity;
    _inputValue = initial;
    _controller = TextEditingController(
      text: _formatNumber(initial),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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

  void _applyMultiplierPreset(double multiplier) {
    final double base = _editsQuickGrams
        ? widget.item.log.totalGrams
        : widget.item.log.quantity;
    final double next = ((base * multiplier) * 10.0).round() / 10.0;
    setState(() {
      _inputValue = next;
      _controller.text = _formatNumber(next);
    });
  }

  void _applyEstimatedPreset(HouseholdServingPreset preset) {
    setState(() {
      _selectedPreset = preset;
      _editingCustomGrams = true;
      _inputValue = preset.grams;
      _controller.text = _formatNumber(preset.grams);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final List<HouseholdServingPreset> estimatedPresets = _estimatedPresets;

    final double? validValue =
        (_inputValue != null && _inputValue! > 0) ? _inputValue : null;

    final double previewGrams;
    final double previewKcal;
    final double previewProtein;
    final double previewCarbs;
    final double previewFats;

    if (validValue == null) {
      previewGrams = 0.0;
      previewKcal = 0.0;
      previewProtein = 0.0;
      previewCarbs = 0.0;
      previewFats = 0.0;
    } else if (_editsQuickGrams) {
      final double factor = validValue / widget.item.log.totalGrams;
      previewGrams = validValue;
      previewKcal = widget.item.calories * factor;
      previewProtein = widget.item.proteinGrams * factor;
      previewCarbs = widget.item.carbsGrams * factor;
      previewFats = widget.item.fatsGrams * factor;
    } else if (_editsQuickMultiplier) {
      final double baseQty =
          widget.item.log.quantity > 0 ? widget.item.log.quantity : 1.0;
      final double factor = validValue / baseQty;
      previewGrams = 0.0;
      previewKcal = widget.item.calories * factor;
      previewProtein = widget.item.proteinGrams * factor;
      previewCarbs = widget.item.carbsGrams * factor;
      previewFats = widget.item.fatsGrams * factor;
    } else if (_editingCustomGrams) {
      previewGrams = validValue;
      final double factor = previewGrams / 100.0;
      previewKcal = (widget.item.food?.caloriesPer100g ?? 0.0) * factor;
      previewProtein = (widget.item.food?.proteinPer100g ?? 0.0) * factor;
      previewCarbs = (widget.item.food?.carbsPer100g ?? 0.0) * factor;
      previewFats = (widget.item.food?.fatsPer100g ?? 0.0) * factor;
    } else {
      previewGrams = validValue * widget.item.gramsPerUnit;
      final double factor = previewGrams / 100.0;
      previewKcal = (widget.item.food?.caloriesPer100g ?? 0.0) * factor;
      previewProtein = (widget.item.food?.proteinPer100g ?? 0.0) * factor;
      previewCarbs = (widget.item.food?.carbsPer100g ?? 0.0) * factor;
      previewFats = (widget.item.food?.fatsPer100g ?? 0.0) * factor;
    }

    final bool showsGramsInput = _editsQuickGrams || _editingCustomGrams;
    final String fieldLabel = showsGramsInput
        ? l10n.portionGramsLabel
        : (_editsQuickMultiplier ? l10n.portionMultiplierLabel : l10n.quantity);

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
                widget.item.isQuickAdd
                    ? l10n.editPortionSize
                    : l10n.editQuantity,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.item.localizedName(languageCode)} · '
                '${widget.item.localizedUnit(languageCode)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _controller,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: fieldLabel,
                  suffixText: showsGramsInput ? l10n.gramsShort : null,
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
                  setState(() {
                    _inputValue = _parseNumber(value);
                    if (_selectedPreset != null &&
                        (_inputValue == null ||
                            (_inputValue! - _selectedPreset!.grams).abs() >
                                0.01)) {
                      _selectedPreset = null;
                    }
                  });
                },
              ),
              if (widget.item.isQuickAdd) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: const <double>[0.5, 0.75, 1.0, 1.5, 2.0].map(
                    (double mult) {
                      final String label = mult == mult.roundToDouble()
                          ? '${mult.round()}×'
                          : '$mult×';
                      return ActionChip(
                        label: Text(label),
                        onPressed: () => _applyMultiplierPreset(mult),
                      );
                    },
                  ).toList(),
                ),
              ] else if (estimatedPresets.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                EstimatedServingPresetsBar(
                  presets: estimatedPresets,
                  languageCode: languageCode,
                  selectedPreset: _selectedPreset,
                  onSelectPreset: _applyEstimatedPreset,
                ),
              ],
              if (validValue != null) ...<Widget>[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      previewGrams > 0
                          ? '${previewGrams.round()} ${l10n.gramsShort}'
                          : '${validValue.toStringAsFixed(1)}×',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                    Text(
                      '${previewKcal.round()} ${l10n.kcalUnit}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: macroColors.calories,
                        fontWeight: FontWeight.w700,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.macroProteinShort} ${previewProtein.toStringAsFixed(1)}${l10n.gramsShort} · '
                  '${l10n.macroCarbsShort} ${previewCarbs.toStringAsFixed(1)}${l10n.gramsShort} · '
                  '${l10n.macroFatsShort} ${previewFats.toStringAsFixed(1)}${l10n.gramsShort}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
              if (widget.item.food != null) ...<Widget>[
                const SizedBox(height: 14),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                    childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                    leading: Icon(
                      Icons.receipt_long_rounded,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      l10n.viewFullNutritionFacts,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: <Widget>[
                      NutritionFactsTable(
                        food: widget.item.food!,
                        totalGrams: previewGrams,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        final double parsed = _parseNumber(_controller.text)!;
                        if (_editsQuickGrams) {
                          Navigator.of(context).pop((
                            quantity: widget.item.log.quantity,
                            totalGrams: parsed,
                            unitLabelEn: null,
                            unitLabelEs: null,
                            isEstimated: false,
                          ));
                        } else if (_editsQuickMultiplier) {
                          Navigator.of(context).pop((
                            quantity: parsed,
                            totalGrams: 0.0,
                            unitLabelEn: null,
                            unitLabelEs: null,
                            isEstimated: false,
                          ));
                        } else if (_selectedPreset != null) {
                          Navigator.of(context).pop((
                            quantity: 1.0,
                            totalGrams: _selectedPreset!.grams,
                            unitLabelEn: _selectedPreset!.labelEn,
                            unitLabelEs: _selectedPreset!.labelEs,
                            isEstimated: true,
                          ));
                        } else if (_editingCustomGrams) {
                          Navigator.of(context).pop((
                            quantity: parsed,
                            totalGrams: parsed,
                            unitLabelEn: '1 g',
                            unitLabelEs: '1 g',
                            isEstimated: false,
                          ));
                        } else {
                          Navigator.of(context).pop((
                            quantity: parsed,
                            totalGrams: parsed * widget.item.gramsPerUnit,
                            unitLabelEn: null,
                            unitLabelEs: null,
                            isEstimated: false,
                          ));
                        }
                      },
                      child: Text(l10n.save),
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
