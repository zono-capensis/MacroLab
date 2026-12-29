import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/domain/adaptive_energy_engine.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Unified adaptive card in [ProgressScreen] combining the longitudinal
/// [AdaptiveEnergyEstimate] (observed EWMA-based TDEE vs. Mifflin-St Jeor
/// baseline, confidence badge, explanation, disclaimer, and confirmed target
/// update) with any active weekly [AdaptiveCoachingRecommendation] check-in
/// so users see a single cohesive adaptive section without duplicate cards.
class AdaptiveEnergyCard extends ConsumerWidget {
  const AdaptiveEnergyCard({
    super.key,
    required this.profile,
    required this.estimate,
    this.coachingRecommendation,
  });

  final UserProfile profile;
  final AdaptiveEnergyEstimate estimate;
  final AdaptiveCoachingRecommendation? coachingRecommendation;

  String _signedInt(double value) {
    final int rounded = value.round();
    return rounded > 0 ? '+$rounded' : '$rounded';
  }

  String _signedWeeklyKg(double value) {
    final String formatted = value.toStringAsFixed(2);
    return value > 0 ? '+$formatted' : formatted;
  }

  String _confidenceLabel(
    AdaptiveEnergyConfidence confidence,
    AppLocalizations l10n,
  ) {
    return switch (confidence) {
      AdaptiveEnergyConfidence.high => l10n.adaptiveEnergyConfidenceHigh,
      AdaptiveEnergyConfidence.medium => l10n.adaptiveEnergyConfidenceMedium,
      AdaptiveEnergyConfidence.low => l10n.adaptiveEnergyConfidenceLow,
      AdaptiveEnergyConfidence.insufficient =>
        l10n.adaptiveEnergyConfidenceCalibrating,
    };
  }

  Color _confidenceColor(
    AdaptiveEnergyConfidence confidence,
    ColorScheme colorScheme,
    MacroColors macroColors,
  ) {
    return switch (confidence) {
      AdaptiveEnergyConfidence.high => macroColors.calories,
      AdaptiveEnergyConfidence.medium => macroColors.protein,
      AdaptiveEnergyConfidence.low => macroColors.carbs,
      AdaptiveEnergyConfidence.insufficient => colorScheme.onSurfaceVariant,
    };
  }

  String _explanation(AppLocalizations l10n) {
    final double delta = estimate.deltaVsFormulaKcal ?? 0.0;
    final String signedDelta = _signedInt(delta);
    final String absDelta = delta.abs().round().toString();
    return switch (estimate.deltaReason) {
      AdaptiveEnergyDeltaReason.calibrating =>
        l10n.adaptiveEnergyCalibratingBody(
          estimate.validCalorieDays,
          estimate.requiredDays,
          estimate.validWeightDays,
          estimate.requiredWeighIns,
        ),
      AdaptiveEnergyDeltaReason.matchesFormula =>
        l10n.adaptiveEnergyExplainMatches(signedDelta),
      AdaptiveEnergyDeltaReason.higherThanFormula =>
        l10n.adaptiveEnergyExplainHigher(absDelta),
      AdaptiveEnergyDeltaReason.lowerThanFormula =>
        l10n.adaptiveEnergyExplainLower(absDelta),
    };
  }

  String _coachingReasonCopy(
    CoachingReason reason,
    AppLocalizations l10n,
  ) {
    return switch (reason) {
      CoachingReason.loseTooSlow => l10n.coachingReasonLoseTooSlow,
      CoachingReason.loseTooFast => l10n.coachingReasonLoseTooFast,
      CoachingReason.recompGainingWeight => l10n.coachingReasonRecompGaining,
      CoachingReason.recompLosingTooFast =>
        l10n.coachingReasonRecompLosingTooFast,
      CoachingReason.gainTooSlow => l10n.coachingReasonGainTooSlow,
      CoachingReason.gainTooFast => l10n.coachingReasonGainTooFast,
      CoachingReason.maintainDriftingUp => l10n.coachingReasonMaintainUp,
      CoachingReason.maintainDriftingDown => l10n.coachingReasonMaintainDown,
    };
  }

  Future<void> _acceptCoaching(
    BuildContext context,
    WidgetRef ref,
    AdaptiveCoachingRecommendation rec,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String todayIso = formatIsoDate(DateTime.now());
    final double nextAdjustment =
        profile.adaptiveCalorieAdjustment + rec.suggestedDeltaCalories;

    await ref.read(userProfileDaoProvider).upsertProfile(
          UserProfilesCompanion(
            id: Value<int>(profile.id),
            adaptiveCalorieAdjustment: Value<double>(nextAdjustment),
            lastCoachingCheckDate: Value<String?>(todayIso),
          ),
        );

    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.coachingAppliedMessage)));
    }
  }

  Future<void> _dismissCoaching(WidgetRef ref) async {
    final String todayIso = formatIsoDate(DateTime.now());
    await ref.read(userProfileDaoProvider).upsertProfile(
          UserProfilesCompanion(
            id: Value<int>(profile.id),
            lastCoachingCheckDate: Value<String?>(todayIso),
          ),
        );
  }

  Future<void> _confirmAndApply(BuildContext context, WidgetRef ref) async {
    final double? suggestedTarget = estimate.suggestedCalorieTarget;
    if (suggestedTarget == null || !estimate.hasActionableAdjustment) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final int currentKcal = profile.dailyCalories.round();
    final int newKcal = suggestedTarget.round();
    final String deltaText = _signedInt(estimate.suggestedAdjustmentKcal);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.adaptiveEnergyConfirmTitle),
          content: Text(
            l10n.adaptiveEnergyConfirmBody(currentKcal, newKcal, deltaText),
          ),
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
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.deepLinkConfirmAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await ref.read(userProfileDaoProvider).upsertProfile(
          UserProfilesCompanion(
            id: Value<int>(profile.id),
            dailyCalories: Value<double>(suggestedTarget),
            proteinGrams: estimate.suggestedProteinGrams != null
                ? Value<double>(estimate.suggestedProteinGrams!)
                : const Value<double>.absent(),
            carbsGrams: estimate.suggestedCarbsGrams != null
                ? Value<double>(estimate.suggestedCarbsGrams!)
                : const Value<double>.absent(),
            fatsGrams: estimate.suggestedFatsGrams != null
                ? Value<double>(estimate.suggestedFatsGrams!)
                : const Value<double>.absent(),
            adaptiveCalorieAdjustment: const Value<double>(0.0),
          ),
        );

    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.adaptiveEnergyAppliedSuccess(newKcal))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final String confidenceText = _confidenceLabel(estimate.confidence, l10n);
    final Color badgeColor =
        _confidenceColor(estimate.confidence, colorScheme, macroColors);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.local_fire_department_outlined,
                  size: 20,
                  color: macroColors.calories,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.adaptiveEnergyTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    confidenceText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!estimate.isReady) ...<Widget>[
              Semantics(
                container: true,
                label: l10n.semanticsAdaptiveEnergyCalibrating(
                  estimate.validCalorieDays,
                  estimate.requiredDays,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      l10n.adaptiveEnergyCalibratingTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (estimate.validCalorieDays /
                                estimate.requiredDays)
                            .clamp(0.0, 1.0),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _explanation(l10n),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.adaptiveEnergyFormulaBaseline}: '
                      '${estimate.mifflinTdeeKcal.round()} ${l10n.kcalUnit}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...<Widget>[
              Semantics(
                container: true,
                label: l10n.semanticsAdaptiveEnergyComparison(
                  estimate.estimatedTdeeKcal!.round(),
                  estimate.mifflinTdeeKcal.round(),
                  confidenceText,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _EnergyMetricBox(
                        label: l10n.adaptiveEnergyEstimatedTdee,
                        value:
                            '${estimate.estimatedTdeeKcal!.round()} ${l10n.kcalUnit}',
                        accent: macroColors.calories,
                        deltaTag:
                            '${_signedInt(estimate.deltaVsFormulaKcal ?? 0)} ${l10n.kcalUnit}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _EnergyMetricBox(
                        label: l10n.adaptiveEnergyFormulaBaseline,
                        value:
                            '${estimate.mifflinTdeeKcal.round()} ${l10n.kcalUnit}',
                        accent: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (estimate.averageDailyCalories != null &&
                  estimate.weeklyWeightChangeKg != null)
                Text(
                  l10n.adaptiveEnergyMetricsSummary(
                    estimate.averageDailyCalories!.round(),
                    _signedWeeklyKg(estimate.weeklyWeightChangeKg!),
                    estimate.validCalorieDays,
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              const SizedBox(height: 6),
              Text(
                _explanation(l10n),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (estimate.hasActionableAdjustment)
                FilledButton.tonalIcon(
                  onPressed: () => _confirmAndApply(context, ref),
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: Text(
                    l10n.adaptiveEnergyApplyButton(
                      _signedInt(estimate.suggestedAdjustmentKcal),
                    ),
                  ),
                )
              else
                Text(
                  l10n.adaptiveEnergyOnTargetNote(
                    profile.dailyCalories.round(),
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
            if (coachingRecommendation != null) ...<Widget>[
              const SizedBox(height: 14),
              Divider(height: 1, color: colorScheme.outlineVariant),
              const SizedBox(height: 12),
              _buildWeeklyCoachingSubsection(
                context,
                ref,
                coachingRecommendation!,
                l10n,
                theme,
                colorScheme,
                macroColors,
              ),
            ],
            const SizedBox(height: 10),
            Text(
              l10n.adaptiveEnergyDisclaimer,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyCoachingSubsection(
    BuildContext context,
    WidgetRef ref,
    AdaptiveCoachingRecommendation rec,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colorScheme,
    MacroColors macroColors,
  ) {
    final String deltaText = _signedInt(rec.suggestedDeltaCalories);
    final int adherencePct = (rec.adherenceRatio * 100).round();
    final String adherenceSummary = l10n.coachingAdherenceSummary(
      adherencePct,
      _signedWeeklyKg(rec.weeklyWeightDeltaKg),
    );
    final String reasonCopy = _coachingReasonCopy(rec.reason, l10n);

    return Semantics(
      container: true,
      label: '${l10n.adaptiveCoachingTitle}. $adherenceSummary. $reasonCopy',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.insights_rounded,
                size: 18,
                color: macroColors.calories,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.adaptiveCoachingTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      adherenceSummary,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            reasonCopy,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  button: true,
                  label: l10n.dismissAdjustment,
                  child: OutlinedButton(
                    onPressed: () => _dismissCoaching(ref),
                    child: Text(l10n.dismissAdjustment),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  button: true,
                  label: l10n.acceptAdjustment(deltaText),
                  child: FilledButton(
                    onPressed: () => _acceptCoaching(context, ref, rec),
                    child: Text(l10n.acceptAdjustment(deltaText)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EnergyMetricBox extends StatelessWidget {
  const _EnergyMetricBox({
    required this.label,
    required this.value,
    required this.accent,
    this.deltaTag,
  });

  final String label;
  final String value;
  final Color accent;
  final String? deltaTag;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
          if (deltaTag != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              deltaTag!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
                fontFeatures: kTabularFigures,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
