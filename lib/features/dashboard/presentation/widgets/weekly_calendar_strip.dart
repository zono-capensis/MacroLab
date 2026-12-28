import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

enum _DayStripMenuAction {
  copyFullDayYesterday,
  copyFullDayOtherDate,
}

/// Fitia-inspired 7-day horizontal weekly calendar strip (Monday–Sunday)
/// displaying per-day calorie adherence mini-rings, week navigation arrows,
/// a quick "Today" return pill, day actions menu, and a calendar picker trigger.
class WeeklyCalendarStrip extends StatelessWidget {
  const WeeklyCalendarStrip({
    super.key,
    required this.selectedDate,
    required this.weekDays,
    required this.onDateSelected,
    this.referenceToday,
    this.onCopyFullDayFromYesterday,
    this.onCopyFullDayFromAnotherDate,
  });

  final DateTime selectedDate;
  final List<DayAdherenceSummary> weekDays;
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? referenceToday;
  final VoidCallback? onCopyFullDayFromYesterday;
  final VoidCallback? onCopyFullDayFromAnotherDate;

  void _shiftWeeks(int deltaWeeks) {
    onDateSelected(
      DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day + (deltaWeeks * 7),
      ),
    );
  }

  Future<void> _openDatePicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onDateSelected(normalizeLocalDate(picked));
    }
  }

  String _weekdayLetter(int weekday, AppLocalizations l10n) {
    return switch (weekday) {
      DateTime.monday => l10n.weekdayMon,
      DateTime.tuesday => l10n.weekdayTue,
      DateTime.wednesday => l10n.weekdayWed,
      DateTime.thursday => l10n.weekdayThu,
      DateTime.friday => l10n.weekdayFri,
      DateTime.saturday => l10n.weekdaySat,
      _ => l10n.weekdaySun,
    };
  }

  String _headerDateLabel(
    BuildContext context,
    AppLocalizations l10n,
    DateTime today,
    DateTime normalizedSelected,
  ) {
    final String localeTag = Localizations.localeOf(context).toLanguageTag();
    final DateTime yesterday = DateTime(today.year, today.month, today.day - 1);
    final DateTime tomorrow = DateTime(today.year, today.month, today.day + 1);
    final String shortDate = DateFormat.MMMd(localeTag).format(normalizedSelected);

    if (normalizedSelected == today) {
      return '${l10n.today}, $shortDate';
    }
    if (normalizedSelected == yesterday) {
      return '${l10n.yesterday}, $shortDate';
    }
    if (normalizedSelected == tomorrow) {
      return '${l10n.tomorrow}, $shortDate';
    }
    return DateFormat.MMMEd(localeTag).format(normalizedSelected);
  }

  List<DayAdherenceSummary> _resolvedWeekDays(DateTime normalizedSelected) {
    if (weekDays.length == 7) {
      return weekDays;
    }
    final DateTime monday = startOfWeekMonday(normalizedSelected);
    return List<DayAdherenceSummary>.generate(7, (int index) {
      final DateTime day = DateTime(monday.year, monday.month, monday.day + index);
      return DayAdherenceSummary(
        date: day,
        dateIso: formatIsoDate(day),
        consumedCalories: 0.0,
        targetCalories: 0.0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final DateTime today = normalizeLocalDate(referenceToday ?? DateTime.now());
    final DateTime normalizedSelected = normalizeLocalDate(selectedDate);
    final bool isTodaySelected = normalizedSelected == today;
    final List<DayAdherenceSummary> days = _resolvedWeekDays(normalizedSelected);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Semantics(
                  button: true,
                  label: l10n.previousWeek,
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: l10n.previousWeek,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => _shiftWeeks(-1),
                  ),
                ),
                Expanded(
                  child: Tooltip(
                    message: l10n.selectDate,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _openDatePicker(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 15,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _headerDateLabel(
                                  context,
                                  l10n,
                                  today,
                                  normalizedSelected,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: kTabularFigures,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (!isTodaySelected)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor:
                            colorScheme.primary.withValues(alpha: 0.14),
                        foregroundColor: colorScheme.primary,
                      ),
                      onPressed: () => onDateSelected(today),
                      child: Text(
                        l10n.today,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                Semantics(
                  button: true,
                  label: l10n.nextWeek,
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: l10n.nextWeek,
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => _shiftWeeks(1),
                  ),
                ),
                if (onCopyFullDayFromYesterday != null ||
                    onCopyFullDayFromAnotherDate != null)
                  Semantics(
                    button: true,
                    label: l10n.dayOptions,
                    child: PopupMenuButton<_DayStripMenuAction>(
                    tooltip: l10n.dayOptions,
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    onSelected: (_DayStripMenuAction action) {
                      switch (action) {
                        case _DayStripMenuAction.copyFullDayYesterday:
                          onCopyFullDayFromYesterday?.call();
                        case _DayStripMenuAction.copyFullDayOtherDate:
                          onCopyFullDayFromAnotherDate?.call();
                      }
                    },
                    itemBuilder: (BuildContext menuContext) =>
                        <PopupMenuEntry<_DayStripMenuAction>>[
                      if (onCopyFullDayFromYesterday != null)
                        PopupMenuItem<_DayStripMenuAction>(
                          value: _DayStripMenuAction.copyFullDayYesterday,
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.history_rounded, size: 18),
                              const SizedBox(width: 10),
                              Text(l10n.copyFullDayFromYesterday),
                            ],
                          ),
                        ),
                      if (onCopyFullDayFromAnotherDate != null)
                        PopupMenuItem<_DayStripMenuAction>(
                          value: _DayStripMenuAction.copyFullDayOtherDate,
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
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: days.map((DayAdherenceSummary day) {
                final DateTime normalizedDay = normalizeLocalDate(day.date);
                final bool isSelected = normalizedDay == normalizedSelected;
                final bool isToday = normalizedDay == today;

                return Expanded(
                  child: _WeeklyDayCapsule(
                    weekdayLetter: _weekdayLetter(day.date.weekday, l10n),
                    dayNumber: day.date.day,
                    progress: day.progress,
                    status: day.status,
                    isSelected: isSelected,
                    isToday: isToday,
                    macroColors: macroColors,
                    onTap: () => onDateSelected(normalizedDay),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyDayCapsule extends StatelessWidget {
  const _WeeklyDayCapsule({
    required this.weekdayLetter,
    required this.dayNumber,
    required this.progress,
    required this.status,
    required this.isSelected,
    required this.isToday,
    required this.macroColors,
    required this.onTap,
  });

  final String weekdayLetter;
  final int dayNumber;
  final double progress;
  final DayAdherenceStatus status;
  final bool isSelected;
  final bool isToday;
  final MacroColors macroColors;
  final VoidCallback onTap;

  Color _ringColor(ColorScheme colorScheme) {
    return switch (status) {
      DayAdherenceStatus.onTarget => macroColors.calories,
      DayAdherenceStatus.under => macroColors.carbs,
      DayAdherenceStatus.over => macroColors.excess,
      DayAdherenceStatus.empty =>
        colorScheme.onSurfaceVariant.withValues(alpha: 0.28),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    final Color capsuleColor = isSelected
        ? colorScheme.primary
        : Colors.transparent;
    final Color weekdayColor = isSelected
        ? colorScheme.onPrimary.withValues(alpha: 0.85)
        : colorScheme.onSurfaceVariant;
    final Color numberColor = isSelected
        ? colorScheme.onPrimary
        : (isToday ? colorScheme.primary : colorScheme.onSurface);

    final Color ringColor = isSelected
        ? (status == DayAdherenceStatus.empty
            ? colorScheme.onPrimary.withValues(alpha: 0.35)
            : (status == DayAdherenceStatus.onTarget
                ? colorScheme.onPrimary
                : _ringColor(colorScheme)))
        : _ringColor(colorScheme);

    final Color trackColor = isSelected
        ? colorScheme.onPrimary.withValues(alpha: 0.22)
        : colorScheme.onSurfaceVariant.withValues(alpha: isDark ? 0.22 : 0.16);

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final int adherencePercent =
        status == DayAdherenceStatus.empty ? 0 : (progress * 100).round();

    return Semantics(
      button: true,
      selected: isSelected,
      label: l10n.semanticsDayAdherence(dayNumber, adherencePercent),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: capsuleColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    weekdayLetter,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: weekdayColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: CustomPaint(
                      painter: _MiniAdherenceRingPainter(
                        progress:
                            status == DayAdherenceStatus.empty ? 0.0 : progress,
                        trackColor: trackColor,
                        progressColor: ringColor,
                        strokeWidth: 3.0,
                      ),
                      child: Center(
                        child: Text(
                          '$dayNumber',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: numberColor,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w800
                                : FontWeight.w600,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 4,
                    child: isToday
                      ? Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? colorScheme.onPrimary
                                : colorScheme.primary,
                          ),
                        )
                      : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniAdherenceRingPainter extends CustomPainter {
  const _MiniAdherenceRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) {
      return;
    }

    final Paint progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniAdherenceRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
