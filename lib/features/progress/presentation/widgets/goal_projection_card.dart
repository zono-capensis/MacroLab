import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Card presenting the projected goal weight date and interactive ±200 kcal/day
/// "what-if" simulation controls in `ProgressScreen`.
class GoalProjectionCard extends StatelessWidget {
  const GoalProjectionCard({
    super.key,
    required this.projection,
    required this.simulatedDelta,
    required this.onSimulatedDeltaChanged,
  });

  final GoalProjectionResult projection;
  final int simulatedDelta;
  final ValueChanged<int> onSimulatedDeltaChanged;

  String _signedRate(double rate) {
    final String formatted = rate.toStringAsFixed(2);
    return rate > 0 ? '+$formatted' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String localeTag = Localizations.localeOf(context).toLanguageTag();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.auto_graph_rounded,
                  size: 20,
                  color: macroColors.calories,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.goalProjectionTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            switch (projection.status) {
              GoalProjectionStatus.insufficientData => Text(
                  l10n.projectionNeedMoreData,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              GoalProjectionStatus.goalReached => Row(
                  children: <Widget>[
                    Icon(
                      Icons.emoji_events_rounded,
                      color: macroColors.calories,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.projectionGoalReached,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: macroColors.calories,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              GoalProjectionStatus.movingAway => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.projectionMovingAway,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: macroColors.carbs,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.weeklyRateLabel}: '
                      '${_signedRate(projection.weeklyRateKg)} ${l10n.kgUnit}/sem',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ],
                ),
              GoalProjectionStatus.onTrack => Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.estimatedGoalDateLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            projection.estimatedGoalDate != null
                                ? DateFormat.yMMMd(localeTag)
                                    .format(projection.estimatedGoalDate!)
                                : '--',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: macroColors.calories,
                              fontWeight: FontWeight.w800,
                              fontFeatures: kTabularFigures,
                            ),
                          ),
                          if (projection.daysToGoal != null)
                            Text(
                              l10n.daysCountLabel(projection.daysToGoal!),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontFeatures: kTabularFigures,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          l10n.weeklyRateLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_signedRate(projection.weeklyRateKg)} ${l10n.kgUnit}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            },
            if (projection.status != GoalProjectionStatus.insufficientData &&
                projection.status != GoalProjectionStatus.goalReached) ...<Widget>[
              const SizedBox(height: 14),
              Text(
                l10n.whatIfSimulationLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const <ButtonSegment<int>>[
                  ButtonSegment<int>(value: -200, label: Text('-200')),
                  ButtonSegment<int>(value: 0, label: Text('0')),
                  ButtonSegment<int>(value: 200, label: Text('+200')),
                ],
                selected: <int>{simulatedDelta},
                onSelectionChanged: (Set<int> selection) {
                  onSimulatedDeltaChanged(selection.first);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
