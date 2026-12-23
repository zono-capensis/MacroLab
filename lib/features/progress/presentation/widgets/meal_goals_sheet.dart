import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Opens the per-meal optional calorie & minimum protein goal editor sheet.
/// Returns `true` if the user saved changes.
Future<bool> showMealGoalsSheet(
  BuildContext context, {
  required Map<MealType, MealGoalTarget> initialGoals,
}) async {
  final bool? saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return MealGoalsSheet(initialGoals: initialGoals);
    },
  );
  return saved ?? false;
}

/// Modal sheet letting the user set optional calorie targets and/or minimum
/// protein grams for Breakfast, Lunch, Dinner, and Snack.
class MealGoalsSheet extends ConsumerStatefulWidget {
  const MealGoalsSheet({
    super.key,
    required this.initialGoals,
    this.onSaveGoals,
  });

  final Map<MealType, MealGoalTarget> initialGoals;

  /// Optional callback hook for isolated widget tests.
  final Future<void> Function(Map<MealType, MealGoalTarget> goals)? onSaveGoals;

  @override
  ConsumerState<MealGoalsSheet> createState() => _MealGoalsSheetState();
}

class _MealGoalsSheetState extends ConsumerState<MealGoalsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final Map<MealType, TextEditingController> _calorieControllers;
  late final Map<MealType, TextEditingController> _proteinControllers;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _calorieControllers = <MealType, TextEditingController>{};
    _proteinControllers = <MealType, TextEditingController>{};

    for (final MealType meal in MealType.values) {
      final MealGoalTarget? goal = widget.initialGoals[meal];
      _calorieControllers[meal] = TextEditingController(
        text: goal?.targetCalories != null
            ? goal!.targetCalories!.round().toString()
            : '',
      );
      _proteinControllers[meal] = TextEditingController(
        text: goal?.minProteinGrams != null
            ? goal!.minProteinGrams!.round().toString()
            : '',
      );
    }
  }

  @override
  void dispose() {
    for (final TextEditingController c in _calorieControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c in _proteinControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _parseOptionalPositive(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  String? _validateOptionalPositive(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final double? parsed = _parseOptionalPositive(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (parsed <= 0) {
      return l10n.validationPositiveNumber;
    }
    return null;
  }

  String _mealLabel(MealType meal, AppLocalizations l10n) {
    return switch (meal) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

  Future<void> _onSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final Map<MealType, MealGoalTarget> goals = <MealType, MealGoalTarget>{};
    for (final MealType meal in MealType.values) {
      final double? kcal =
          _parseOptionalPositive(_calorieControllers[meal]!.text);
      final double? minP =
          _parseOptionalPositive(_proteinControllers[meal]!.text);
      if (kcal != null || minP != null) {
        goals[meal] = MealGoalTarget(
          targetCalories: kcal,
          minProteinGrams: minP,
        );
      }
    }

    setState(() => _isSaving = true);
    try {
      if (widget.onSaveGoals != null) {
        await widget.onSaveGoals!(goals);
      } else {
        await ref.read(mealGoalDaoProvider).saveAllMealGoals(goals);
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
                l10n.perMealGoals,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.perMealGoalsHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              for (final MealType meal in MealType.values) ...<Widget>[
                Text(
                  _mealLabel(meal, l10n),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _calorieControllers[meal],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.mealGoalCaloriesLabel,
                        ),
                        validator: (String? v) =>
                            _validateOptionalPositive(v, l10n),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _proteinControllers[meal],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.mealGoalMinProteinLabel,
                        ),
                        validator: (String? v) =>
                            _validateOptionalPositive(v, l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 4),
              FilledButton(
                onPressed: _isSaving ? null : _onSave,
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
}
