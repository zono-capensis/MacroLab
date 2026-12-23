import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Card in `ProgressScreen` showing the Top 5 foods contributing to a user-
/// selected nutrient (Protein, Carbs, Fats, Sodium, Fiber, Sugar) over 7 or 30
/// days, backed by SQL aggregation in [DailyLogDao].
class TopContributorsCard extends StatelessWidget {
  const TopContributorsCard({
    super.key,
    required this.windowDays,
    required this.selectedNutrient,
    required this.report,
    required this.onWindowChanged,
    required this.onNutrientChanged,
  });

  final int windowDays;
  final ContributorNutrient selectedNutrient;
  final TopNutrientContributorsReport? report;
  final ValueChanged<int> onWindowChanged;
  final ValueChanged<ContributorNutrient> onNutrientChanged;

  String _nutrientLabel(ContributorNutrient nutrient, AppLocalizations l10n) {
    return switch (nutrient) {
      ContributorNutrient.protein => l10n.protein,
      ContributorNutrient.carbs => l10n.carbs,
      ContributorNutrient.fats => l10n.fats,
      ContributorNutrient.sodium => l10n.sodium,
      ContributorNutrient.fiber => l10n.fiber,
      ContributorNutrient.sugar => l10n.sugar,
    };
  }

  Color _nutrientColor(
    ContributorNutrient nutrient,
    MacroColors macroColors,
    ColorScheme colorScheme,
  ) {
    return switch (nutrient) {
      ContributorNutrient.protein => macroColors.protein,
      ContributorNutrient.carbs => macroColors.carbs,
      ContributorNutrient.fats => macroColors.fats,
      ContributorNutrient.sodium => macroColors.excess,
      ContributorNutrient.fiber => macroColors.calories,
      ContributorNutrient.sugar => colorScheme.tertiary,
    };
  }

  String _formatAmount(
    double amount,
    ContributorNutrient nutrient,
    AppLocalizations l10n,
  ) {
    if (nutrient.isMilligrams) {
      return '${amount.round()} ${l10n.mgUnit}';
    }
    if (amount >= 100 || amount == amount.roundToDouble()) {
      return '${amount.round()} ${l10n.gramsShort}';
    }
    return '${amount.toStringAsFixed(1)} ${l10n.gramsShort}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final Color accent =
        _nutrientColor(selectedNutrient, macroColors, colorScheme);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.leaderboard_rounded, size: 20, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.topContributorsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: <ButtonSegment<int>>[
                ButtonSegment<int>(value: 7, label: Text(l10n.window7Days)),
                ButtonSegment<int>(value: 30, label: Text(l10n.window30Days)),
              ],
              selected: <int>{windowDays},
              onSelectionChanged: (Set<int> selection) {
                onWindowChanged(selection.first);
              },
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ContributorNutrient.values.map((
                  ContributorNutrient nutrient,
                ) {
                  final bool isSelected = nutrient == selectedNutrient;
                  final Color chipColor =
                      _nutrientColor(nutrient, macroColors, colorScheme);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_nutrientLabel(nutrient, l10n)),
                      selected: isSelected,
                      selectedColor: chipColor.withValues(alpha: 0.18),
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? chipColor
                            : colorScheme.onSurfaceVariant,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => onNutrientChanged(nutrient),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            if (report == null || !report!.hasData)
              Text(
                l10n.noContributorsForNutrient,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else ...<Widget>[
              Text(
                l10n.totalInPeriodLabel(
                  _formatAmount(report!.totalAmount, selectedNutrient, l10n),
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontFeatures: kTabularFigures,
                ),
              ),
              const SizedBox(height: 10),
              for (int i = 0; i < report!.items.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10),
                _ContributorRow(
                  rank: i + 1,
                  name: report!.items[i].localizedName(languageCode),
                  amountLabel: _formatAmount(
                    report!.items[i].amount,
                    selectedNutrient,
                    l10n,
                  ),
                  sharePercent: report!.items[i].sharePercent,
                  accentColor: accent,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ContributorRow extends StatelessWidget {
  const _ContributorRow({
    required this.rank,
    required this.name,
    required this.amountLabel,
    required this.sharePercent,
    required this.accentColor,
  });

  final int rank;
  final String name;
  final String amountLabel;
  final double sharePercent;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final String pctText = sharePercent >= 10
        ? '${sharePercent.round()}%'
        : '${sharePercent.toStringAsFixed(1)}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$rank',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amountLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w700,
                fontFeatures: kTabularFigures,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 42,
              child: Text(
                pctText,
                textAlign: TextAlign.end,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (sharePercent / 100.0).clamp(0.0, 1.0),
            minHeight: 5,
            backgroundColor: colorScheme.outlineVariant,
            color: accentColor,
          ),
        ),
      ],
    );
  }
}
