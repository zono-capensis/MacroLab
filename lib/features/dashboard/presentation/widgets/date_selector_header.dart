import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/l10n/app_localizations.dart';

enum _DateHeaderMenuAction {
  copyFullDayYesterday,
  copyFullDayOtherDate,
}

/// Top date navigation bar with previous/next day arrows, calendar picker,
/// and optional full-day copy menu.
class DateSelectorHeader extends StatelessWidget {
  const DateSelectorHeader({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.referenceToday,
    this.onCopyFullDayFromYesterday,
    this.onCopyFullDayFromAnotherDate,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final DateTime? referenceToday;
  final VoidCallback? onCopyFullDayFromYesterday;
  final VoidCallback? onCopyFullDayFromAnotherDate;

  void _shiftDays(int delta) {
    onDateChanged(
      DateTime(selectedDate.year, selectedDate.month, selectedDate.day + delta),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onDateChanged(normalizeLocalDate(picked));
    }
  }

  String _primaryLabel(BuildContext context, AppLocalizations l10n) {
    final DateTime today = normalizeLocalDate(referenceToday ?? DateTime.now());
    final DateTime normalized = normalizeLocalDate(selectedDate);
    final DateTime yesterday = DateTime(today.year, today.month, today.day - 1);
    final DateTime tomorrow = DateTime(today.year, today.month, today.day + 1);

    if (normalized == today) {
      return l10n.today;
    }
    if (normalized == yesterday) {
      return l10n.yesterday;
    }
    if (normalized == tomorrow) {
      return l10n.tomorrow;
    }

    final String localeTag = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.MMMEd(localeTag).format(normalized);
  }

  String? _secondaryDateLabel(BuildContext context) {
    final DateTime today = normalizeLocalDate(referenceToday ?? DateTime.now());
    final DateTime normalized = normalizeLocalDate(selectedDate);
    final DateTime yesterday = DateTime(today.year, today.month, today.day - 1);
    final DateTime tomorrow = DateTime(today.year, today.month, today.day + 1);

    if (normalized == today ||
        normalized == yesterday ||
        normalized == tomorrow) {
      final String localeTag = Localizations.localeOf(context).toLanguageTag();
      return DateFormat.MMMd(localeTag).format(normalized);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final String primary = _primaryLabel(context, l10n);
    final String? secondary = _secondaryDateLabel(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: <Widget>[
            IconButton(
              onPressed: () => _shiftDays(-1),
              tooltip: l10n.previousDay,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Tooltip(
                message: l10n.selectDate,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _openPicker(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                primary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (secondary != null)
                                Text(
                                  secondary,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () => _shiftDays(1),
              tooltip: l10n.nextDay,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
            if (onCopyFullDayFromYesterday != null ||
                onCopyFullDayFromAnotherDate != null)
              PopupMenuButton<_DateHeaderMenuAction>(
                tooltip: l10n.dayOptions,
                icon: Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onSelected: (_DateHeaderMenuAction action) {
                  switch (action) {
                    case _DateHeaderMenuAction.copyFullDayYesterday:
                      onCopyFullDayFromYesterday?.call();
                    case _DateHeaderMenuAction.copyFullDayOtherDate:
                      onCopyFullDayFromAnotherDate?.call();
                  }
                },
                itemBuilder: (BuildContext menuContext) =>
                    <PopupMenuEntry<_DateHeaderMenuAction>>[
                  if (onCopyFullDayFromYesterday != null)
                    PopupMenuItem<_DateHeaderMenuAction>(
                      value: _DateHeaderMenuAction.copyFullDayYesterday,
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.history_rounded, size: 18),
                          const SizedBox(width: 10),
                          Text(l10n.copyFullDayFromYesterday),
                        ],
                      ),
                    ),
                  if (onCopyFullDayFromAnotherDate != null)
                    PopupMenuItem<_DateHeaderMenuAction>(
                      value: _DateHeaderMenuAction.copyFullDayOtherDate,
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.event_repeat_rounded, size: 18),
                          const SizedBox(width: 10),
                          Text(l10n.copyFullDayFromDate),
                        ],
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
