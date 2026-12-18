import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/biometric_lock_service.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/l10n/app_localizations.dart';

void main() {
  runApp(const ProviderScope(child: MacroLabApp()));
}

/// Root widget configuring Riverpod routing, Material 3 themes, preferences,
/// ChefIA deep-link listening, and EN/ES localization.
class MacroLabApp extends ConsumerStatefulWidget {
  const MacroLabApp({super.key, this.locale});

  /// Optional explicit locale override (primarily for widget tests).
  final Locale? locale;

  @override
  ConsumerState<MacroLabApp> createState() => _MacroLabAppState();
}

class _MacroLabAppState extends ConsumerState<MacroLabApp> {
  bool _deepLinkInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _deepLinkInitialized) {
        return;
      }
      _deepLinkInitialized = true;
      unawaited(
        ref.read(deepLinkServiceProvider).start((DeepLinkFoodPayload payload) {
          if (!mounted) {
            return;
          }
          ref.read(pendingDeepLinkFoodProvider.notifier).state = payload;
        }),
      );
    });
  }

  void _consumePendingDeepLinkIfReady() {
    final DeepLinkFoodPayload? pending = ref.read(pendingDeepLinkFoodProvider);
    if (pending == null) {
      return;
    }

    final UserProfile? profile = ref.read(userProfileProvider).valueOrNull;
    if (profile == null) {
      // Wait until onboarding completes before opening the prefilled form.
      return;
    }

    // Consume immediately so widget rebuilds never open duplicate screens.
    ref.read(pendingDeepLinkFoodProvider.notifier).state = null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final GoRouter router = ref.read(appRouterProvider);
      final String currentLocation =
          router.routerDelegate.currentConfiguration.uri.path;
      if (currentLocation == AppRoutes.addFood) {
        router.pushReplacement(AppRoutes.addFood, extra: pending);
      } else {
        if (currentLocation == AppRoutes.onboarding) {
          router.go(AppRoutes.dashboard);
        }
        unawaited(router.push(AppRoutes.addFood, extra: pending));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final GoRouter router = ref.watch(appRouterProvider);
    final AppPreferences preferences = ref.watch(appPreferencesProvider);

    ref.listen<DeepLinkFoodPayload?>(
      pendingDeepLinkFoodProvider,
      (DeepLinkFoodPayload? previous, DeepLinkFoodPayload? next) {
        if (next != null) {
          _consumePendingDeepLinkIfReady();
        }
      },
    );

    ref.listen<AsyncValue<UserProfile?>>(
      userProfileProvider,
      (AsyncValue<UserProfile?>? previous, AsyncValue<UserProfile?> next) {
        if (next.valueOrNull != null &&
            ref.read(pendingDeepLinkFoodProvider) != null) {
          _consumePendingDeepLinkIfReady();
        }
      },
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: widget.locale ?? preferences.locale,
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
