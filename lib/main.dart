import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/biometric_lock_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/l10n/app_localizations.dart';

void main() {
  runApp(const ProviderScope(child: MacroLabApp()));
}

/// Root widget configuring Riverpod routing, Material 3 themes, preferences,
/// and EN/ES localization.
class MacroLabApp extends ConsumerWidget {
  const MacroLabApp({super.key, this.locale});

  /// Optional explicit locale override (primarily for widget tests).
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);
    final AppPreferences preferences = ref.watch(appPreferencesProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: locale ?? preferences.locale,
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: preferences.themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (BuildContext context, Widget? child) {
        return BiometricLockGate(
          enabled: preferences.biometricLockEnabled,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
