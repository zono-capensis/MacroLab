import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/features/onboarding/onboarding_controller.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Initial profile setup flow with real-time calorie and macro target preview.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _ageController;
  late final TextEditingController _heightController;
  late final TextEditingController _currentWeightController;
  late final TextEditingController _targetWeightController;

  @override
  void initState() {
    super.initState();
    final OnboardingState initial = ref.read(onboardingControllerProvider);
    _ageController = TextEditingController(
      text: initial.age?.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: _formatInitialDecimal(initial.heightCm),
    );
    _currentWeightController = TextEditingController(
      text: _formatInitialDecimal(initial.currentWeightKg),
    );
    _targetWeightController = TextEditingController(
      text: _formatInitialDecimal(initial.targetWeightKg),
    );
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _currentWeightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  String _formatInitialDecimal(double? value) {
    if (value == null) {
      return '';
    }
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
  }

  double? _parseDecimal(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  String? _validateAge(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return l10n.validationRequired;
    }
    final int? parsed = int.tryParse(raw.trim());
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (!OnboardingState.isValidAge(parsed)) {
      return l10n.validationAgeRange;
    }
    return null;
  }

  String? _validateHeight(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return l10n.validationRequired;
    }
    final double? parsed = _parseDecimal(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (!OnboardingState.isValidHeight(parsed)) {
      return l10n.validationHeightRange;
    }
    return null;
  }

  String? _validateWeight(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return l10n.validationRequired;
    }
    final double? parsed = _parseDecimal(raw);
    if (parsed == null) {
      return l10n.validationInvalidNumber;
    }
    if (!OnboardingState.isValidWeight(parsed)) {
      return l10n.validationWeightRange;
    }
    return null;
  }

  Future<void> _onSavePressed() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final bool saved =
        await ref.read(onboardingControllerProvider.notifier).saveProfile();
    if (mounted && saved) {
      context.go(AppRoutes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final OnboardingState state = ref.watch(onboardingControllerProvider);
    final OnboardingController controller =
        ref.read(onboardingControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.welcomeTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.welcomeSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _SectionLabel(label: l10n.sex),
                const SizedBox(height: 8),
                SegmentedButton<Sex>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<Sex>>[
                    ButtonSegment<Sex>(
                      value: Sex.male,
                      label: Text(l10n.male),
                      icon: const Icon(Icons.male_rounded),
                    ),
                    ButtonSegment<Sex>(
                      value: Sex.female,
                      label: Text(l10n.female),
                      icon: const Icon(Icons.female_rounded),
                    ),
                  ],
                  selected: <Sex>{state.sex},
                  onSelectionChanged: (Set<Sex> selection) {
                    controller.setSex(selection.first);
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: l10n.age),
                        validator: (String? value) => _validateAge(value, l10n),
                        onChanged: (String value) {
                          controller.setAge(int.tryParse(value.trim()));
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
                        validator: (String? value) =>
                            _validateHeight(value, l10n),
                        onChanged: (String value) {
                          controller.setHeightCm(_parseDecimal(value));
                        },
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
                        controller: _currentWeightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.currentWeightKg,
                        ),
                        validator: (String? value) =>
                            _validateWeight(value, l10n),
                        onChanged: (String value) {
                          controller.setCurrentWeightKg(_parseDecimal(value));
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
                        validator: (String? value) =>
                            _validateWeight(value, l10n),
                        onChanged: (String value) {
                          controller.setTargetWeightKg(_parseDecimal(value));
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionLabel(label: l10n.activityLevel),
                const SizedBox(height: 8),
                _ActivityLevelSelector(
                  selected: state.activityLevel,
                  onSelected: controller.setActivityLevel,
                ),
                const SizedBox(height: 24),
                _SectionLabel(label: l10n.fitnessGoal),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: Text(l10n.loseWeight),
                      selected: state.goal == FitnessGoal.lose,
                      onSelected: (_) => controller.setGoal(FitnessGoal.lose),
                    ),
                    ChoiceChip(
                      label: Text(l10n.bodyRecomposition),
                      selected: state.goal == FitnessGoal.recomp,
                      onSelected: (_) => controller.setGoal(FitnessGoal.recomp),
                    ),
                    ChoiceChip(
                      label: Text(l10n.maintainWeight),
                      selected: state.goal == FitnessGoal.maintain,
                      onSelected: (_) =>
                          controller.setGoal(FitnessGoal.maintain),
                    ),
                    ChoiceChip(
                      label: Text(l10n.gainMuscle),
                      selected: state.goal == FitnessGoal.gain,
                      onSelected: (_) => controller.setGoal(FitnessGoal.gain),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _TargetsPreviewCard(targets: state.targets),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: state.isSaving ? null : _onSavePressed,
                  child: state.isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.saveAndContinue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class _ActivityLevelSelector extends StatelessWidget {
  const _ActivityLevelSelector({
    required this.selected,
    required this.onSelected,
  });

  final ActivityLevel selected;
  final ValueChanged<ActivityLevel> onSelected;

  String _titleFor(ActivityLevel level, AppLocalizations l10n) {
    return switch (level) {
      ActivityLevel.sedentary => l10n.sedentary,
      ActivityLevel.light => l10n.lightActivity,
      ActivityLevel.moderate => l10n.moderateActivity,
      ActivityLevel.active => l10n.active,
      ActivityLevel.veryActive => l10n.veryActive,
    };
  }

  String _descriptionFor(ActivityLevel level, AppLocalizations l10n) {
    return switch (level) {
      ActivityLevel.sedentary => l10n.sedentaryDesc,
      ActivityLevel.light => l10n.lightActivityDesc,
      ActivityLevel.moderate => l10n.moderateActivityDesc,
      ActivityLevel.active => l10n.activeDesc,
      ActivityLevel.veryActive => l10n.veryActiveDesc,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (int i = 0; i < ActivityLevel.values.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: colorScheme.outlineVariant,
              ),
            _ActivityTile(
              title: _titleFor(ActivityLevel.values[i], l10n),
              description: _descriptionFor(ActivityLevel.values[i], l10n),
              isSelected: ActivityLevel.values[i] == selected,
              onTap: () => onSelected(ActivityLevel.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        color: isSelected
            ? colorScheme.secondaryContainer.withValues(alpha: 0.45)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetsPreviewCard extends StatelessWidget {
  const _TargetsPreviewCard({required this.targets});

  final MacroTargets? targets;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);

    final MacroTargets? resolved = targets;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: resolved == null
            ? Text(
                l10n.previewIncompleteHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.dailyCalorieTarget,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        '${resolved.calories.round()}',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: macroColors.calories,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.kcalUnit,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: macroColors.calories,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: <Widget>[
                      _MetabolicPill(
                        label: l10n.bmrLabel,
                        value: '${resolved.bmr.round()} ${l10n.kcalUnit}',
                      ),
                      _MetabolicPill(
                        label: l10n.tdeeLabel,
                        value: '${resolved.tdee.round()} ${l10n.kcalUnit}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.recommendedMacros,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _MacroTargetTile(
                          label: l10n.protein,
                          grams: resolved.proteinGrams.round(),
                          unit: l10n.gramsUnit,
                          color: macroColors.protein,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroTargetTile(
                          label: l10n.carbs,
                          grams: resolved.carbsGrams.round(),
                          unit: l10n.gramsUnit,
                          color: macroColors.carbs,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroTargetTile(
                          label: l10n.fats,
                          grams: resolved.fatsGrams.round(),
                          unit: l10n.gramsUnit,
                          color: macroColors.fats,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _MetabolicPill extends StatelessWidget {
  const _MetabolicPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MacroTargetTile extends StatelessWidget {
  const _MacroTargetTile({
    required this.label,
    required this.grams,
    required this.unit,
    required this.color,
  });

  final String label;
  final int grams;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$grams$unit',
            style: theme.textTheme.titleMedium?.copyWith(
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
