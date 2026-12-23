import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/progress/domain/biomarker_analytics.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Returns the localized status label for a [BiomarkerRangeStatus].
String localizedBiomarkerStatus(
  AppLocalizations l10n,
  BiomarkerRangeStatus status,
) {
  return switch (status) {
    BiomarkerRangeStatus.low => l10n.biomarkerStatusLow,
    BiomarkerRangeStatus.inRange => l10n.biomarkerStatusInRange,
    BiomarkerRangeStatus.high => l10n.biomarkerStatusHigh,
    BiomarkerRangeStatus.unclassified => l10n.biomarkerStatusUnclassified,
  };
}

/// Returns the semantic color for a [BiomarkerRangeStatus].
Color biomarkerStatusColor(
  BuildContext context,
  BiomarkerRangeStatus status,
) {
  final MacroColors macroColors = MacroColors.of(context);
  final ColorScheme colorScheme = Theme.of(context).colorScheme;
  return switch (status) {
    BiomarkerRangeStatus.low => macroColors.carbs,
    BiomarkerRangeStatus.inRange => macroColors.calories,
    BiomarkerRangeStatus.high => macroColors.excess,
    BiomarkerRangeStatus.unclassified => colorScheme.onSurfaceVariant,
  };
}

/// Reusable colored pill showing Low / In range / High status.
class BiomarkerStatusBadge extends StatelessWidget {
  const BiomarkerStatusBadge({
    super.key,
    required this.status,
  });

  final BiomarkerRangeStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Color color = biomarkerStatusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        localizedBiomarkerStatus(l10n, status),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// Compact card rendered inside `ProgressScreen` summarizing the latest
/// clinical laboratory biomarker readings and linking to `BiomarkersScreen`.
class BiomarkersSummaryCard extends StatelessWidget {
  const BiomarkersSummaryCard({
    super.key,
    required this.biomarkers,
    required this.onOpenBiomarkers,
  });

  final List<Biomarker> biomarkers;
  final VoidCallback onOpenBiomarkers;

  String _fmtValue(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    // Show the most recent reading per distinct biomarker series (up to 3).
    final List<Biomarker> latestUnique = <Biomarker>[];
    final Set<String> seenKeys = <String>{};
    for (final Biomarker entry in biomarkers) {
      final String key = BiomarkerAnalytics.seriesKeyFor(entry);
      if (seenKeys.add(key)) {
        latestUnique.add(entry);
        if (latestUnique.length == 3) {
          break;
        }
      }
    }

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
                    color: colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.biotech_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.clinicalBiomarkersTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.clinicalBiomarkersSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (latestUnique.isEmpty)
              Text(
                l10n.noBiomarkersYet,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              Column(
                children: latestUnique.map((Biomarker entry) {
                  final BiomarkerRangeStatus status =
                      BiomarkerAnalytics.classifyBiomarker(entry);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                entry.name,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                entry.measuredAt,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontFeatures: kTabularFigures,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_fmtValue(entry.value)} ${entry.unit}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                        const SizedBox(width: 8),
                        BiomarkerStatusBadge(status: status),
                      ],
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: onOpenBiomarkers,
                icon: const Icon(Icons.show_chart_rounded, size: 18),
                label: Text(
                  latestUnique.isEmpty
                      ? l10n.addBiomarker
                      : l10n.manageBiomarkers,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
