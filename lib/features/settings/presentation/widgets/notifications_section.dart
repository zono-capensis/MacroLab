import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/utils/notification_service.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Settings card managing offline local notification schedules for meals,
/// hydration, and weekly weigh-ins.
class NotificationsSettingsSection extends ConsumerWidget {
  const NotificationsSettingsSection({super.key});

  NotificationCopy _buildNotificationCopy(AppLocalizations l10n) {
    return NotificationCopy(
      channelName: l10n.notifications,
      channelDescription: l10n.notificationsDesc,
      breakfastTitle: l10n.breakfast,
      breakfastBody: l10n.breakfastReminderBody,
      lunchTitle: l10n.lunch,
      lunchBody: l10n.lunchReminderBody,
      dinnerTitle: l10n.dinner,
      dinnerBody: l10n.dinnerReminderBody,
      waterTitle: l10n.waterIntake,
      waterBody: l10n.waterReminderBody,
      weighInTitle: l10n.weeklyWeighInReminder,
      weighInBody: l10n.weighInReminderBody,
    );
  }

  Future<void> _updateNotifications(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences nextPrefs,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final NotificationService service = ref.read(notificationServiceProvider);

    final bool anyEnabled = nextPrefs.mealRemindersEnabled ||
        nextPrefs.waterRemindersEnabled ||
        nextPrefs.weeklyWeighInEnabled;
    if (anyEnabled) {
      await service.requestPermissions();
    }

    await ref.read(appPreferencesProvider.notifier).setNotifications(nextPrefs);
    await service.syncSchedules(
      prefs: nextPrefs,
      copy: _buildNotificationCopy(l10n),
    );
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    WidgetRef ref, {
    required TimeOfDay initialTime,
    required NotificationPreferences Function(TimeOfDay picked) onPicked,
  }) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await _updateNotifications(context, ref, onPicked(picked));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final NotificationService notificationService =
        ref.watch(notificationServiceProvider);
    final NotificationPreferences notifPrefs =
        ref.watch(appPreferencesProvider).notifications;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SwitchListTile(
            secondary: const Icon(Icons.restaurant_outlined),
            title: Text(l10n.mealReminders),
            subtitle: Text(l10n.mealRemindersDesc),
            value: notifPrefs.mealRemindersEnabled,
            onChanged: (bool enabled) => _updateNotifications(
              context,
              ref,
              notifPrefs.copyWith(mealRemindersEnabled: enabled),
            ),
          ),
          if (notifPrefs.mealRemindersEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ActionChip(
                    avatar: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text(
                      '${l10n.breakfast}: ${notifPrefs.breakfastTime.format(context)}',
                    ),
                    onPressed: () => _pickReminderTime(
                      context,
                      ref,
                      initialTime: notifPrefs.breakfastTime,
                      onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                        breakfastHour: t.hour,
                        breakfastMinute: t.minute,
                      ),
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text(
                      '${l10n.lunch}: ${notifPrefs.lunchTime.format(context)}',
                    ),
                    onPressed: () => _pickReminderTime(
                      context,
                      ref,
                      initialTime: notifPrefs.lunchTime,
                      onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                        lunchHour: t.hour,
                        lunchMinute: t.minute,
                      ),
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text(
                      '${l10n.dinner}: ${notifPrefs.dinnerTime.format(context)}',
                    ),
                    onPressed: () => _pickReminderTime(
                      context,
                      ref,
                      initialTime: notifPrefs.dinnerTime,
                      onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                        dinnerHour: t.hour,
                        dinnerMinute: t.minute,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          SwitchListTile(
            secondary: const Icon(Icons.water_drop_outlined),
            title: Text(l10n.waterReminders),
            subtitle: Text(l10n.waterRemindersDesc),
            value: notifPrefs.waterRemindersEnabled,
            onChanged: (bool enabled) => _updateNotifications(
              context,
              ref,
              notifPrefs.copyWith(waterRemindersEnabled: enabled),
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          SwitchListTile(
            secondary: const Icon(Icons.monitor_weight_outlined),
            title: Text(l10n.weeklyWeighInReminder),
            subtitle: Text(l10n.weeklyWeighInDesc),
            value: notifPrefs.weeklyWeighInEnabled,
            onChanged: (bool enabled) => _updateNotifications(
              context,
              ref,
              notifPrefs.copyWith(weeklyWeighInEnabled: enabled),
            ),
          ),
          if (notifPrefs.weeklyWeighInEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 16),
                  label: Text(notifPrefs.weighInTime.format(context)),
                  onPressed: () => _pickReminderTime(
                    context,
                    ref,
                    initialTime: notifPrefs.weighInTime,
                    onPicked: (TimeOfDay t) => notifPrefs.copyWith(
                      weighInHour: t.hour,
                      weighInMinute: t.minute,
                    ),
                  ),
                ),
              ),
            ),
          if (!notificationService.isSupportedPlatform)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(
                l10n.desktopNotificationsNote,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
