import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/biometric_lock_service.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/core/services/wear_os_bridge_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/home_widget_service.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

void main() {
  runApp(const ProviderScope(child: MacroLabApp()));
}

/// Root widget configuring Riverpod routing, Material 3 themes, preferences,
/// ChefLab deep-link listening, and EN/ES localization.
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
        ref.read(deepLinkServiceProvider).start(
          (DeepLinkFoodPayload payload) {
            if (!mounted) {
              return;
            }
            ref.read(pendingDeepLinkFoodProvider.notifier).state = payload;
          },
          onFormLabSync: (FormLabWorkoutSummary summary) {
            if (!mounted) {
              return;
            }
            ref.read(pendingFormLabSyncProvider.notifier).state = summary;
          },
          onQuickLog: (DeepLinkQuickLogPayload payload) {
            if (!mounted) {
              return;
            }
            ref.read(pendingQuickLogProvider.notifier).state = payload;
          },
        ),
      );
      ref.read(wearOsBridgeServiceProvider).startListening(
        (DeepLinkQuickLogPayload payload) {
          if (!mounted) {
            return;
          }
          ref.read(pendingQuickLogProvider.notifier).state = payload;
        },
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

  Future<void> _consumePendingFormLabSyncIfReady() async {
    final FormLabWorkoutSummary? pending = ref.read(pendingFormLabSyncProvider);
    if (pending == null) {
      return;
    }

    final UserProfile? profile = ref.read(userProfileProvider).valueOrNull;
    if (profile == null) {
      return;
    }

    // Do not silently persist external FormLab deep links: navigate to
    // Dashboard where DashboardScreen shows a confirmation dialog with Undo.
    final DateTime? workoutDate = DateTime.tryParse(pending.fecha);
    if (workoutDate != null) {
      ref.read(selectedDateProvider.notifier).state =
          normalizeLocalDate(workoutDate);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(appRouterProvider).go(AppRoutes.dashboard);
    });
  }

  Future<void> _consumePendingQuickLogIfReady() async {
    final DeepLinkQuickLogPayload? pending = ref.read(pendingQuickLogProvider);
    if (pending == null) {
      return;
    }

    final UserProfile? profile = ref.read(userProfileProvider).valueOrNull;
    if (profile == null) {
      return;
    }

    final DateTime today = normalizeLocalDate(DateTime.now());
    final String todayIso = formatIsoDate(today);

    // Only non-exported internal native channels (e.g. private Wear OS
    // MethodChannel) log immediately with an Undo SnackBar. Every external URI
    // (including links claiming source=widget|shortcut|wearos) stays in
    // `pendingQuickLogProvider` so DashboardScreen requires explicit user
    // confirmation before writing to Drift.
    if (pending.type == QuickLogActionType.addWater &&
        pending.isTrustedLocalSource) {
      ref.read(pendingQuickLogProvider.notifier).state = null;
      final int ml = pending.waterMl ?? 250;
      final int insertedId = await ref.read(waterLogDaoProvider).addWater(
            date: todayIso,
            amountMl: ml,
          );

      if (ref.read(appPreferencesProvider).healthConnectEnabled) {
        unawaited(
          ref
              .read(healthConnectServiceProvider)
              .writeWaterMl(ml, DateTime.now()),
        );
      }

      final List<WaterLog> todayWater =
          await ref.read(waterLogDaoProvider).watchWaterForDate(todayIso).first;
      final int totalMl = todayWater.fold<int>(
        0,
        (int sum, WaterLog entry) => sum + entry.amountMl,
      );
      unawaited(
        HomeWidgetService.syncWaterTotals(
          waterConsumedMl: totalMl,
          waterGoalMl: profile.dailyWaterGoalMl,
        ),
      );

      if (!mounted) {
        return;
      }
      ref.read(selectedDateProvider.notifier).state = today;
      ref.read(pendingDeepLinkUndoProvider.notifier).state =
          DeepLinkUndoEvent.water(logId: insertedId, waterMl: ml);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ref.read(appRouterProvider).go(AppRoutes.dashboard);
      });
      return;
    }

    if (pending.allowImmediateAutoSave && (pending.calories ?? 0) > 0) {
      ref.read(pendingQuickLogProvider.notifier).state = null;
      final String meal =
          pending.mealType ?? _defaultMealForHour(DateTime.now().hour);
      final String title = pending.title ??
          (pending.source == 'wearos' ? 'Wear OS Quick Log' : 'Quick Calories');
      final int insertedId = await ref.read(dailyLogDaoProvider).addQuickMacroLog(
            logDate: todayIso,
            mealType: meal,
            titleEn: title,
            titleEs: title,
            calories: pending.calories,
            proteinGrams: pending.protein ?? 0.0,
            carbsGrams: pending.carbs ?? 0.0,
            fatsGrams: pending.fats ?? 0.0,
          );
      if (!mounted) {
        return;
      }
      ref.read(selectedDateProvider.notifier).state = today;
      ref.read(pendingDeepLinkUndoProvider.notifier).state =
          DeepLinkUndoEvent.quickCalories(
        logId: insertedId,
        title: title,
        calories: pending.calories ?? 0.0,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ref.read(appRouterProvider).go(AppRoutes.dashboard);
      });
      return;
    }

    // Untrusted external links & interactive quick-calories actions route to
    // Dashboard where DashboardScreen shows a confirmation dialog or opens
    // the prefilled QuickAddMacrosSheet.
    ref.read(selectedDateProvider.notifier).state = today;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(appRouterProvider).go(AppRoutes.dashboard);
    });
  }

  static String _defaultMealForHour(int hour) {
    if (hour < 11) {
      return 'breakfast';
    }
    if (hour < 16) {
      return 'lunch';
    }
    if (hour < 19) {
      return 'snack';
    }
    return 'dinner';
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

    ref.listen<FormLabWorkoutSummary?>(
      pendingFormLabSyncProvider,
      (FormLabWorkoutSummary? previous, FormLabWorkoutSummary? next) {
        if (next != null) {
          unawaited(_consumePendingFormLabSyncIfReady());
        }
      },
    );

    ref.listen<DeepLinkQuickLogPayload?>(
      pendingQuickLogProvider,
      (DeepLinkQuickLogPayload? previous, DeepLinkQuickLogPayload? next) {
        if (next != null) {
          unawaited(_consumePendingQuickLogIfReady());
        }
      },
    );

    ref.listen<AsyncValue<UserProfile?>>(
      userProfileProvider,
      (AsyncValue<UserProfile?>? previous, AsyncValue<UserProfile?> next) {
        if (next.valueOrNull != null) {
          if (ref.read(pendingDeepLinkFoodProvider) != null) {
            _consumePendingDeepLinkIfReady();
          }
          if (ref.read(pendingFormLabSyncProvider) != null) {
            unawaited(_consumePendingFormLabSyncIfReady());
          }
          if (ref.read(pendingQuickLogProvider) != null) {
            unawaited(_consumePendingQuickLogIfReady());
          }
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
