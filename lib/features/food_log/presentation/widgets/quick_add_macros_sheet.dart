import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Opens the Quick Add macros modal bottom sheet for [mealType] on [dateIso].
/// Returns `true` if the user saved a Quick Add entry.
Future<bool> showQuickAddMacrosSheet(
  BuildContext context, {
  required MealType mealType,
  required String dateIso,
  String? initialTitle,
  double? initialCalories,
  double? initialProtein,
  double? initialCarbs,
  double? initialFats,
}) async {
  final bool? saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return QuickAddMacrosSheet(
        mealType: mealType,
        dateIso: dateIso,
        initialTitle: initialTitle,
        initialCalories: initialCalories,
        initialProtein: initialProtein,
        initialCarbs: initialCarbs,
        initialFats: initialFats,
      );
    },
  );
  return saved ?? false;
}

/// Pure payload emitted by [QuickAddMacrosSheet] when saving a Quick Add log.
class QuickAddMacroPayload {
  const QuickAddMacroPayload({
    required this.titleEn,
    required this.titleEs,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    this.sodiumMg = 0.0,
  });

  final String titleEn;
  final String titleEs;
  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double sodiumMg;
}

/// Clean bottom sheet letting the user log standalone calories and macros
/// (optional title, auto-calculated calories when left blank) directly into
/// a meal without creating a catalog food.
class QuickAddMacrosSheet extends ConsumerStatefulWidget {
  const QuickAddMacrosSheet({
    super.key,
    required this.mealType,
    required this.dateIso,
    this.initialTitle,
    this.initialCalories,
    this.initialProtein,
    this.initialCarbs,
    this.initialFats,
    this.onSaveQuickAdd,
  });

  final MealType mealType;
  final String dateIso;
  final String? initialTitle;
  final double? initialCalories;
  final double? initialProtein;
  final double? initialCarbs;
  final double? initialFats;

  /// Optional override callback for widget testing without a live Drift DB.
  final Future<void> Function(QuickAddMacroPayload payload)? onSaveQuickAdd;

  @override
  ConsumerState<QuickAddMacrosSheet> createState() =>
      _QuickAddMacrosSheetState();
}

class _QuickAddMacrosSheetState extends ConsumerState<QuickAddMacrosSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatsController = TextEditingController();
  final TextEditingController _sodiumController = TextEditingController();

  bool _isSaving = false;
  String? _formError;

  String _fmtInitial(double? value) {
    if (value == null) {
      return '';
    }
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(1);
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialTitle != null && widget.initialTitle!.isNotEmpty) {
      _titleController.text = widget.initialTitle!;
    }
    if (widget.initialCalories != null) {
      _caloriesController.text = _fmtInitial(widget.initialCalories);
    }
    if (widget.initialProtein != null) {
      _proteinController.text = _fmtInitial(widget.initialProtein);
    }
    if (widget.initialCarbs != null) {
      _carbsController.text = _fmtInitial(widget.initialCarbs);
    }
    if (widget.initialFats != null) {
      _fatsController.text = _fmtInitial(widget.initialFats);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _sodiumController.dispose();
    super.dispose();
  }

  double? _parseOptionalDouble(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  double _resolvedAutoCalories() {
    final double p = _parseOptionalDouble(_proteinController.text) ?? 0.0;
    final double c = _parseOptionalDouble(_carbsController.text) ?? 0.0;
    final double f = _parseOptionalDouble(_fatsController.text) ?? 0.0;
    return (p * 4.0) + (c * 4.0) + (f * 9.0);
  }

  String? _validateOptionalNonNegative(
    String? raw,
    AppLocalizations l10n,
  ) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final double? parsed = _parseOptionalDouble(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (parsed < 0) {
      return l10n.validationNonNegativeNumber;
    }
    return null;
  }

  String _mealLabel(AppLocalizations l10n) {
    return switch (widget.mealType) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

  Future<void> _onSubmit() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    setState(() => _formError = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final double? explicitCalories =
        _parseOptionalDouble(_caloriesController.text);
    final double protein = _parseOptionalDouble(_proteinController.text) ?? 0.0;
    final double carbs = _parseOptionalDouble(_carbsController.text) ?? 0.0;
    final double fats = _parseOptionalDouble(_fatsController.text) ?? 0.0;
    final double sodium = _parseOptionalDouble(_sodiumController.text) ?? 0.0;
    final double resolvedCalories =
        explicitCalories ?? ((protein * 4.0) + (carbs * 4.0) + (fats * 9.0));

    if (resolvedCalories <= 0 && protein <= 0 && carbs <= 0 && fats <= 0) {
      setState(() => _formError = l10n.quickAddValidationNeedValue);
      return;
    }

    final String typedTitle = _titleController.text.trim();
    final String titleEn = typedTitle.isEmpty ? 'Quick Add' : typedTitle;
    final String titleEs = typedTitle.isEmpty ? 'Entrada rápida' : typedTitle;

    setState(() => _isSaving = true);
    try {
      final QuickAddMacroPayload payload = QuickAddMacroPayload(
        titleEn: titleEn,
        titleEs: titleEs,
        calories: resolvedCalories,
        proteinGrams: protein,
        carbsGrams: carbs,
        fatsGrams: fats,
        sodiumMg: sodium,
      );

      if (widget.onSaveQuickAdd != null) {
        await widget.onSaveQuickAdd!(payload);
      } else {
        await ref.read(dailyLogDaoProvider).addQuickMacroLog(
              logDate: widget.dateIso,
              mealType: widget.mealType.storageValue,
              titleEn: payload.titleEn,
              titleEs: payload.titleEs,
              calories: explicitCalories,
              proteinGrams: payload.proteinGrams,
              carbsGrams: payload.carbsGrams,
              fatsGrams: payload.fatsGrams,
              sodiumMg: payload.sodiumMg,
            );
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

    final double? explicitCalories =
        _parseOptionalDouble(_caloriesController.text);
    final double autoCalories = _resolvedAutoCalories();
    final double previewCalories = explicitCalories ?? autoCalories;
    final bool isUsingAutoCalories = explicitCalories == null;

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
              Row(
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.bolt_rounded,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.quickAddMacros,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _mealLabel(l10n),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${previewCalories.round()} ${l10n.kcalUnit}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: macroColors.calories,
                      fontWeight: FontWeight.w800,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.quickAddSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.quickAddTitleOptional,
                  hintText: l10n.quickAddTitleHint,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caloriesController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l10n.calories} (${l10n.kcalUnit})',
                  helperText: l10n.quickAddCaloriesAutoHint,
                  helperMaxLines: 2,
                  suffixText: l10n.kcalUnit,
                ),
                validator: (String? value) =>
                    _validateOptionalNonNegative(value, l10n),
                onChanged: (_) => setState(() => _formError = null),
              ),
              if (isUsingAutoCalories && autoCalories > 0) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  '${l10n.quickAddAutoCaloriesPreview}: '
                  '${autoCalories.round()} ${l10n.kcalUnit}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w700,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _proteinController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: '${l10n.protein} (${l10n.gramsShort})',
                        labelStyle: TextStyle(color: macroColors.protein),
                      ),
                      validator: (String? value) =>
                          _validateOptionalNonNegative(value, l10n),
                      onChanged: (_) => setState(() => _formError = null),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _carbsController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: '${l10n.carbs} (${l10n.gramsShort})',
                        labelStyle: TextStyle(color: macroColors.carbs),
                      ),
                      validator: (String? value) =>
                          _validateOptionalNonNegative(value, l10n),
                      onChanged: (_) => setState(() => _formError = null),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _fatsController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: '${l10n.fats} (${l10n.gramsShort})',
                        labelStyle: TextStyle(color: macroColors.fats),
                      ),
                      validator: (String? value) =>
                          _validateOptionalNonNegative(value, l10n),
                      onChanged: (_) => setState(() => _formError = null),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sodiumController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.sodiumMgOptional,
                  suffixText: l10n.mgUnit,
                ),
                validator: (String? value) =>
                    _validateOptionalNonNegative(value, l10n),
              ),
              if (_formError != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _formError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _isSaving ? null : _onSubmit,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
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
