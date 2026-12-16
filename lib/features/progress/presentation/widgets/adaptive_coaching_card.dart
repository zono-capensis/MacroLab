import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Card presenting a weekly adaptive coaching calorie adjustment with one-tap
/// Accept / Dismiss actions persisted to [UserProfiles].
class AdaptiveCoachingCard extends ConsumerWidget {
  const AdaptiveCoachingCard({
    super.key,
    required this.profile,
    required this.recommendation,
  });

  final UserProfile profile;
  final AdaptiveCoachingRecommendation recommendation;

  String _reasonCopy(AppLocalizations l10n) {
    return switch (recommendation.reason) {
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

  String _signedKcal(double delta) {
    final int rounded = delta.round();
    return rounded > 0 ? '+$rounded' : '$rounded';
  }

  String _signedTrend(double weeklyKg) {
    final String formatted = weeklyKg.toStringAsFixed(2);
    return weeklyKg > 0 ? '+$formatted' : formatted;
  }

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String todayIso = formatIsoDate(DateTime.now());
    final double nextAdjustment =
        profile.adaptiveCalorieAdjustment + recommendation.suggestedDeltaCalories;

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

  Future<void> _dismiss(WidgetRef ref) async {
    final String todayIso = formatIsoDate(DateTime.now());
    await ref.read(userProfileDaoProvider).upsertProfile(
          UserProfilesCompanion(
            id: Value<int>(profile.id),
            lastCoachingCheckDate: Value<String?>(todayIso),
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final String deltaText = _signedKcal(recommendation.suggestedDeltaCalories);
    final int adherencePct = (recommendation.adherenceRatio * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: macroColors.calories.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    size: 20,
                    color: macroColors.calories,
                  ),
                ),
                const SizedBox(width: 10),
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
                        l10n.coachingAdherenceSummary(
                          adherencePct,
                          _signedTrend(recommendation.weeklyWeightDeltaKg),
                        ),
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
            const SizedBox(height: 10),
            Text(
              _reasonCopy(l10n),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _dismiss(ref),
                    child: Text(l10n.dismissAdjustment),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _accept(context, ref),
                    child: Text(l10n.acceptAdjustment(deltaText)),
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
