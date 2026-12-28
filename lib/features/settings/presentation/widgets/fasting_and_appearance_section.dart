import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Settings card for selecting an intermittent fasting protocol (Off, 14:10,
/// 16:8, or 18:6).
class FastingProtocolSection extends ConsumerWidget {
  const FastingProtocolSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppPreferences preferences = ref.watch(appPreferencesProvider);
    final AppPreferencesNotifier prefsNotifier =
        ref.read(appPreferencesProvider.notifier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.intermittentFastingDesc,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<FastingProtocol>(
              showSelectedIcon: false,
              segments: <ButtonSegment<FastingProtocol>>[
                ButtonSegment<FastingProtocol>(
                  value: FastingProtocol.off,
                  label: Text(l10n.fastingOff),
                ),
                const ButtonSegment<FastingProtocol>(
                  value: FastingProtocol.h14_10,
                  label: Text('14:10'),
                ),
                const ButtonSegment<FastingProtocol>(
                  value: FastingProtocol.h16_8,
                  label: Text('16:8'),
                ),
                const ButtonSegment<FastingProtocol>(
                  value: FastingProtocol.h18_6,
                  label: Text('18:6'),
                ),
              ],
              selected: <FastingProtocol>{preferences.fasting.protocol},
              onSelectionChanged: (Set<FastingProtocol> selection) {
                prefsNotifier.setFastingProtocol(selection.first);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings card for instant theme mode (System / Light / Dark) and app
/// language (System / Español / English) switching.
class AppearanceAndLanguageSection extends ConsumerWidget {
  const AppearanceAndLanguageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final AppPreferences preferences = ref.watch(appPreferencesProvider);
    final AppPreferencesNotifier prefsNotifier =
        ref.read(appPreferencesProvider.notifier);
    final String localeKey = preferences.locale?.languageCode ?? 'system';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.theme,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: Text(l10n.systemDefault),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text(l10n.lightMode),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text(l10n.darkMode),
                ),
              ],
              selected: <ThemeMode>{preferences.themeMode},
              onSelectionChanged: (Set<ThemeMode> selection) {
                prefsNotifier.setThemeMode(selection.first);
              },
            ),
            const SizedBox(height: 16),
            Text(
              l10n.language,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'system',
                  label: Text(l10n.systemDefault),
                ),
                ButtonSegment<String>(
                  value: 'es',
                  label: Text(l10n.spanish),
                ),
                ButtonSegment<String>(
                  value: 'en',
                  label: Text(l10n.english),
                ),
              ],
              selected: <String>{localeKey},
              onSelectionChanged: (Set<String> selection) {
                final String selected = selection.first;
                prefsNotifier.setLocale(
                  selected == 'system' ? null : Locale(selected),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
