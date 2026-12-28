import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/meal_goal_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/progress/presentation/widgets/calorie_cycling_sheet.dart';
import 'package:macrolab/features/progress/presentation/widgets/meal_goals_sheet.dart';
import 'package:macrolab/features/settings/presentation/widgets/profile_goal_sheets.dart';
import 'package:macrolab/features/settings/presentation/widgets/settings_common_widgets.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Settings card for profile targets, manual goal edits, weekly calorie/carb
/// cycling, per-meal goals, Total vs. Net Carbs mode, and adaptive coaching.
class ProfileGoalsSection extends ConsumerWidget {
  const ProfileGoalsSection({
    super.key,
    required this.profile,
  });

  final UserProfile? profile;

  Future<void> _openRecalculateSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile activeProfile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfilesCompanion? updated =
        await showModalBottomSheet<UserProfilesCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return RecalculateProfileSheet(profile: activeProfile);
      },
    );

    if (updated == null) {
      return;
    }

    await ref.read(userProfileDaoProvider).upsertProfile(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.goalsUpdatedMessage)));
    }
  }

  Future<void> _openEditGoalsSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile activeProfile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfilesCompanion? updated =
        await showModalBottomSheet<UserProfilesCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return EditManualGoalsSheet(profile: activeProfile);
      },
    );

    if (updated == null) {
      return;
    }

    await ref.read(userProfileDaoProvider).upsertProfile(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.goalsUpdatedMessage)));
    }
  }

  Future<void> _openCalorieCyclingSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile activeProfile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfilesCompanion? updated =
        await showModalBottomSheet<UserProfilesCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return CalorieCyclingSheet(profile: activeProfile);
      },
    );

    if (updated == null) {
      return;
    }

    await ref.read(userProfileDaoProvider).upsertProfile(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.cyclingSavedMessage)));
    }
  }

  Future<void> _openMealGoalsSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Map<MealType, MealGoalTarget> current =
        ref.read(mealGoalsProvider).valueOrNull ??
            await ref.read(mealGoalDaoProvider).getMealGoals();
    if (!context.mounted) {
      return;
    }

    final bool saved = await showMealGoalsSheet(
      context,
      initialGoals: current,
    );
    if (saved && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.mealGoalsSavedMessage)));
    }
  }

  Future<void> _resetAdaptiveAdjustment(
    BuildContext context,
    WidgetRef ref,
    UserProfile activeProfile,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    await ref.read(userProfileDaoProvider).upsertProfile(
          UserProfilesCompanion(
            id: Value<int>(activeProfile.id),
            adaptiveCalorieAdjustment: const Value<double>(0.0),
          ),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.goalsUpdatedMessage)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final AppPreferences preferences = ref.watch(appPreferencesProvider);
    final AppPreferencesNotifier prefsNotifier =
        ref.read(appPreferencesProvider.notifier);
    final UserProfile? activeProfile = profile;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          if (activeProfile != null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                children: <Widget>[
                  SettingsGoalChip(
                    label:
                        '${activeProfile.dailyCalories.round()} ${l10n.kcalUnit}',
                    color: macroColors.calories,
                  ),
                  SettingsGoalChip(
                    label:
                        '${l10n.macroProteinShort} ${activeProfile.proteinGrams.round()}${l10n.gramsShort}',
                    color: macroColors.protein,
                  ),
                  SettingsGoalChip(
                    label:
                        '${l10n.macroCarbsShort} ${activeProfile.carbsGrams.round()}${l10n.gramsShort}',
                    color: macroColors.carbs,
                  ),
                  SettingsGoalChip(
                    label:
                        '${l10n.macroFatsShort} ${activeProfile.fatsGrams.round()}${l10n.gramsShort}',
                    color: macroColors.fats,
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colorScheme.outlineVariant),
          ],
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(l10n.recalculateTargets),
            subtitle: Text(l10n.recalculateTargetsDesc),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: activeProfile == null
                ? null
                : () => _openRecalculateSheet(context, ref, activeProfile),
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colorScheme.outlineVariant,
          ),
          ListTile(
            leading: const Icon(Icons.tune_rounded),
            title: Text(l10n.editGoals),
            subtitle: Text(l10n.editGoalsDesc),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: activeProfile == null
                ? null
                : () => _openEditGoalsSheet(context, ref, activeProfile),
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colorScheme.outlineVariant,
          ),
          ListTile(
            leading: const Icon(Icons.fitness_center_rounded),
            title: Text(l10n.calorieCycling),
            subtitle: Text(l10n.calorieCyclingDesc),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: activeProfile == null
                ? null
                : () => _openCalorieCyclingSheet(context, ref, activeProfile),
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colorScheme.outlineVariant,
          ),
          ListTile(
            leading: const Icon(Icons.restaurant_menu_rounded),
            title: Text(l10n.perMealGoals),
            subtitle: Text(l10n.perMealGoalsDesc),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _openMealGoalsSheet(context, ref),
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colorScheme.outlineVariant,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.grain_rounded),
            title: Text(
              '${l10n.carbsDisplayMode}: '
              '${preferences.useNetCarbs ? l10n.netCarbs : l10n.totalCarbs}',
            ),
            subtitle: Text(l10n.netCarbsDesc),
            value: preferences.useNetCarbs,
            onChanged: (bool enabled) {
              prefsNotifier.setUseNetCarbs(enabled);
            },
          ),
          if (activeProfile != null &&
              activeProfile.adaptiveCalorieAdjustment.abs() >= 1.0) ...<Widget>[
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: colorScheme.outlineVariant,
            ),
            ListTile(
              leading: const Icon(Icons.insights_rounded),
              title: Text(
                l10n.adaptiveAdjustmentActive(
                  activeProfile.adaptiveCalorieAdjustment > 0
                      ? '+${activeProfile.adaptiveCalorieAdjustment.round()}'
                      : '${activeProfile.adaptiveCalorieAdjustment.round()}',
                ),
              ),
              trailing: TextButton(
                onPressed: () =>
                    _resetAdaptiveAdjustment(context, ref, activeProfile),
                child: Text(l10n.resetAdaptiveAdjustment),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
