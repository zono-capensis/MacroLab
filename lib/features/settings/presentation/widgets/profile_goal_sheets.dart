import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/onboarding/onboarding_controller.dart';
import 'package:macrolab/features/settings/presentation/widgets/settings_common_widgets.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Modal bottom sheet for recalculating calorie and macronutrient targets
/// from updated anthropometric data and fitness goal.
class RecalculateProfileSheet extends StatefulWidget {
  const RecalculateProfileSheet({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<RecalculateProfileSheet> createState() =>
      _RecalculateProfileSheetState();
}

class _RecalculateProfileSheetState extends State<RecalculateProfileSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late Sex _sex;
  late ActivityLevel _activityLevel;
  late FitnessGoal _goal;
  late final TextEditingController _ageController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _targetWeightController;

  @override
  void initState() {
    super.initState();
    _sex = Sex.fromStorage(widget.profile.sex);
    _activityLevel = ActivityLevel.fromStorage(widget.profile.activityLevel);
    _goal = FitnessGoal.fromStorage(widget.profile.goal);
    _ageController = TextEditingController(text: '${widget.profile.age}');
    _heightController = TextEditingController(
      text: widget.profile.heightCm.toStringAsFixed(0),
    );
    _weightController = TextEditingController(
      text: widget.profile.currentWeightKg.toStringAsFixed(1),
    );
    _targetWeightController = TextEditingController(
      text: widget.profile.targetWeightKg.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  double? _parseDecimal(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  MacroTargets? _computeLiveTargets() {
    final int? age = int.tryParse(_ageController.text.trim());
    final double? height = _parseDecimal(_heightController.text);
    final double? weight = _parseDecimal(_weightController.text);

    if (!OnboardingState.isValidAge(age) ||
        !OnboardingState.isValidHeight(height) ||
        !OnboardingState.isValidWeight(weight)) {
      return null;
    }

    return NutritionCalculator.calculateTargets(
      sex: _sex,
      age: age!,
      heightCm: height!,
      weightKg: weight!,
      activityLevel: _activityLevel,
      goal: _goal,
    );
  }

  String _activityLabel(ActivityLevel level, AppLocalizations l10n) {
    return switch (level) {
      ActivityLevel.sedentary => l10n.sedentary,
      ActivityLevel.light => l10n.lightActivity,
      ActivityLevel.moderate => l10n.moderateActivity,
      ActivityLevel.active => l10n.active,
      ActivityLevel.veryActive => l10n.veryActive,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final MacroTargets? preview = _computeLiveTargets();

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
                l10n.recalculateTargets,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<Sex>(
                showSelectedIcon: false,
                segments: <ButtonSegment<Sex>>[
                  ButtonSegment<Sex>(value: Sex.male, label: Text(l10n.male)),
                  ButtonSegment<Sex>(
                    value: Sex.female,
                    label: Text(l10n.female),
                  ),
                ],
                selected: <Sex>{_sex},
                onSelectionChanged: (Set<Sex> selection) {
                  setState(() => _sex = selection.first);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.age),
                      onChanged: (_) => setState(() {}),
                      validator: (String? v) {
                        final int? parsed = int.tryParse((v ?? '').trim());
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidAge(parsed)) {
                          return l10n.validationAgeRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.heightCm),
                      onChanged: (_) => setState(() {}),
                      validator: (String? v) {
                        final double? parsed = _parseDecimal(v ?? '');
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidHeight(parsed)) {
                          return l10n.validationHeightRange;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.currentWeightKg,
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (String? v) {
                        final double? parsed = _parseDecimal(v ?? '');
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidWeight(parsed)) {
                          return l10n.validationWeightRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _targetWeightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.targetWeightKg,
                      ),
                      validator: (String? v) {
                        final double? parsed = _parseDecimal(v ?? '');
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (!OnboardingState.isValidWeight(parsed)) {
                          return l10n.validationWeightRange;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ActivityLevel>(
                initialValue: _activityLevel,
                decoration: InputDecoration(labelText: l10n.activityLevel),
                items: ActivityLevel.values.map((ActivityLevel level) {
                  return DropdownMenuItem<ActivityLevel>(
                    value: level,
                    child: Text(_activityLabel(level, l10n)),
                  );
                }).toList(),
                onChanged: (ActivityLevel? value) {
                  if (value != null) {
                    setState(() => _activityLevel = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: Text(l10n.loseWeight),
                    selected: _goal == FitnessGoal.lose,
                    onSelected: (_) => setState(() => _goal = FitnessGoal.lose),
                  ),
                  ChoiceChip(
                    label: Text(l10n.bodyRecomposition),
                    selected: _goal == FitnessGoal.recomp,
                    onSelected: (_) =>
                        setState(() => _goal = FitnessGoal.recomp),
                  ),
                  ChoiceChip(
                    label: Text(l10n.maintainWeight),
                    selected: _goal == FitnessGoal.maintain,
                    onSelected: (_) =>
                        setState(() => _goal = FitnessGoal.maintain),
                  ),
                  ChoiceChip(
                    label: Text(l10n.gainMuscle),
                    selected: _goal == FitnessGoal.gain,
                    onSelected: (_) => setState(() => _goal = FitnessGoal.gain),
                  ),
                ],
              ),
              if (preview != null) ...<Widget>[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    SettingsGoalChip(
                      label: '${preview.calories.round()} ${l10n.kcalUnit}',
                      color: macroColors.calories,
                    ),
                    SettingsGoalChip(
                      label:
                          '${l10n.macroProteinShort} ${preview.proteinGrams.round()}${l10n.gramsShort}',
                      color: macroColors.protein,
                    ),
                    SettingsGoalChip(
                      label:
                          '${l10n.macroCarbsShort} ${preview.carbsGrams.round()}${l10n.gramsShort}',
                      color: macroColors.carbs,
                    ),
                    SettingsGoalChip(
                      label:
                          '${l10n.macroFatsShort} ${preview.fatsGrams.round()}${l10n.gramsShort}',
                      color: macroColors.fats,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) {
                    return;
                  }
                  final MacroTargets? computed = _computeLiveTargets();
                  if (computed == null) {
                    return;
                  }
                  Navigator.of(context).pop(
                    UserProfilesCompanion(
                      id: Value<int>(widget.profile.id),
                      age: Value<int>(int.parse(_ageController.text.trim())),
                      sex: Value<String>(_sex.storageValue),
                      heightCm:
                          Value<double>(_parseDecimal(_heightController.text)!),
                      currentWeightKg:
                          Value<double>(_parseDecimal(_weightController.text)!),
                      targetWeightKg: Value<double>(
                        _parseDecimal(_targetWeightController.text)!,
                      ),
                      activityLevel: Value<String>(_activityLevel.storageValue),
                      goal: Value<String>(_goal.storageValue),
                      dailyCalories: Value<double>(computed.calories),
                      proteinGrams: Value<double>(computed.proteinGrams),
                      carbsGrams: Value<double>(computed.carbsGrams),
                      fatsGrams: Value<double>(computed.fatsGrams),
                      dailyWaterGoalMl: Value<int>(computed.waterGoalMl),
                    ),
                  );
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet allowing direct manual edits to daily calories and
/// macronutrient gram targets.
class EditManualGoalsSheet extends StatefulWidget {
  const EditManualGoalsSheet({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditManualGoalsSheet> createState() => _EditManualGoalsSheetState();
}

class _EditManualGoalsSheetState extends State<EditManualGoalsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatsController;

  @override
  void initState() {
    super.initState();
    _caloriesController = TextEditingController(
      text: widget.profile.dailyCalories.round().toString(),
    );
    _proteinController = TextEditingController(
      text: widget.profile.proteinGrams.round().toString(),
    );
    _carbsController = TextEditingController(
      text: widget.profile.carbsGrams.round().toString(),
    );
    _fatsController = TextEditingController(
      text: widget.profile.fatsGrams.round().toString(),
    );
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  double? _parseDecimal(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  String? _validatePositive(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return l10n.validationRequired;
    }
    final double? parsed = _parseDecimal(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (parsed <= 0) {
      return l10n.validationPositiveNumber;
    }
    return null;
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
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.editGoals,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _caloriesController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: '${l10n.calories} (${l10n.kcalUnit})',
              ),
              validator: (String? v) => _validatePositive(v, l10n),
            ),
            const SizedBox(height: 12),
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
                    ),
                    validator: (String? v) => _validatePositive(v, l10n),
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
                    ),
                    validator: (String? v) => _validatePositive(v, l10n),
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
                    ),
                    validator: (String? v) => _validatePositive(v, l10n),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (!(_formKey.currentState?.validate() ?? false)) {
                  return;
                }
                Navigator.of(context).pop(
                  UserProfilesCompanion(
                    id: Value<int>(widget.profile.id),
                    dailyCalories: Value<double>(
                      _parseDecimal(_caloriesController.text)!,
                    ),
                    proteinGrams: Value<double>(
                      _parseDecimal(_proteinController.text)!,
                    ),
                    carbsGrams: Value<double>(
                      _parseDecimal(_carbsController.text)!,
                    ),
                    fatsGrams: Value<double>(
                      _parseDecimal(_fatsController.text)!,
                    ),
                  ),
                );
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
