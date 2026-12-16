import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Intermittent fasting progress card shown on DashboardScreen when a protocol
/// (`14:10`, `16:8`, or `18:6`) is active in Settings.
class FastingTimerCard extends StatefulWidget {
  const FastingTimerCard({
    super.key,
    required this.fasting,
    required this.onStartFast,
    required this.onBreakFast,
    this.nowOverride,
  });

  final FastingPreferences fasting;
  final VoidCallback onStartFast;
  final VoidCallback onBreakFast;

  /// Optional deterministic clock override for widget tests.
  final DateTime? nowOverride;

  @override
  State<FastingTimerCard> createState() => _FastingTimerCardState();
}

class _FastingTimerCardState extends State<FastingTimerCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant FastingTimerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fasting.isFasting != widget.fasting.isFasting ||
        oldWidget.nowOverride != widget.nowOverride) {
      _syncTicker();
    }
  }

  void _syncTicker() {
    _ticker?.cancel();
    _ticker = null;
    if (widget.fasting.isFasting && widget.nowOverride == null) {
      _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final Duration safe = duration.isNegative ? Duration.zero : duration;
    final int hours = safe.inHours;
    final int minutes = safe.inMinutes.remainder(60);
    return '${hours.toString().padLeft(2, '0')}h '
        '${minutes.toString().padLeft(2, '0')}m';
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.fasting.isEnabled) {
      return const SizedBox.shrink();
    }

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final DateTime now = widget.nowOverride ?? DateTime.now();
    final DateTime? start = widget.fasting.fastingStartTime;
    final Duration target = widget.fasting.targetDuration;
    final Duration elapsed =
        start != null ? now.difference(start) : Duration.zero;
    final Duration remaining = target - elapsed;
    final bool windowOpen = start != null && elapsed >= target;
    final double progress = (start != null && target.inSeconds > 0)
        ? (elapsed.inSeconds / target.inSeconds).clamp(0.0, 1.0)
        : 0.0;

    final Color accent = windowOpen ? macroColors.calories : macroColors.carbs;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.timer_outlined, size: 18, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.intermittentFasting,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        widget.fasting.protocol.storageValue,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    backgroundColor: accent.withValues(alpha: 0.16),
                    foregroundColor: accent,
                  ),
                  onPressed: widget.fasting.isFasting
                      ? widget.onBreakFast
                      : widget.onStartFast,
                  child: Text(
                    widget.fasting.isFasting ? l10n.breakFast : l10n.startFast,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!widget.fasting.isFasting)
              Text(
                l10n.fastingReadyPrompt(widget.fasting.protocol.storageValue),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else ...<Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: colorScheme.outlineVariant,
                  color: accent,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.fastingElapsed,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        _formatDuration(elapsed),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        windowOpen
                            ? l10n.fastingWindowOpen
                            : l10n.fastingRemaining,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: windowOpen
                              ? macroColors.calories
                              : colorScheme.onSurfaceVariant,
                          fontWeight:
                              windowOpen ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      if (!windowOpen)
                        Text(
                          _formatDuration(remaining),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
