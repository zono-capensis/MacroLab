import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_screen.dart';
import 'package:macrolab/features/food_log/presentation/ai_meal_photo_screen.dart';
import 'package:macrolab/features/food_log/presentation/barcode_scanner_screen.dart';
import 'package:macrolab/features/food_log/presentation/create_food_screen.dart';
import 'package:macrolab/features/food_log/presentation/create_recipe_screen.dart';
import 'package:macrolab/features/food_log/presentation/food_search_screen.dart';
import 'package:macrolab/features/onboarding/presentation/onboarding_screen.dart';
import 'package:macrolab/features/progress/presentation/biomarkers_screen.dart';
import 'package:macrolab/features/progress/presentation/progress_screen.dart';
import 'package:macrolab/features/progress/presentation/settings_screen.dart';
import 'package:macrolab/features/smart_plan/presentation/smart_plan_screen.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Route path constants for MacroLab navigation.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String foodSearch = '/food-search';
  static const String aiMealPhoto = '/ai-meal-photo';
  static const String scanBarcode = '/scan-barcode';
  static const String createFood = '/create-food';
  static const String addFood = '/add-food';
  static const String sync = '/sync';
  static const String quickLog = '/quick-log';
  static const String createRecipe = '/create-recipe';
  static const String smartPlan = '/smart-plan';
  static const String biomarkers = '/biomarkers';
  static const String progress = '/progress';
  static const String settings = '/settings';
}

/// Reactively streams the active [UserProfile] from local Drift storage.
final StreamProvider<UserProfile?> userProfileProvider =
    StreamProvider<UserProfile?>((Ref ref) {
  return ref.watch(userProfileDaoProvider).watchProfile();
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Riverpod provider exposing the application's [GoRouter] instance wired to
/// [userProfileProvider] so missing/present profiles automatically redirect.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final _RouterRefreshNotifier refreshNotifier = _RouterRefreshNotifier();

  ref.listen<AsyncValue<UserProfile?>>(
    userProfileProvider,
    (AsyncValue<UserProfile?>? previous, AsyncValue<UserProfile?> next) {
      refreshNotifier.refresh();
    },
  );

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.onboarding,
    refreshListenable: refreshNotifier,
    redirect: (BuildContext context, GoRouterState state) {
      final AsyncValue<UserProfile?> profileState =
          ref.read(userProfileProvider);

      if (profileState.isLoading && !profileState.hasValue) {
        return null;
      }

      final UserProfile? profile = profileState.valueOrNull;
      final bool isOnOnboarding = state.matchedLocation == AppRoutes.onboarding;

      if (profile == null) {
        return isOnOnboarding ? null : AppRoutes.onboarding;
      }

      if (isOnOnboarding) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (BuildContext context, GoRouterState state) {
          return const OnboardingScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.scanBarcode,
        builder: (BuildContext context, GoRouterState state) {
          return const BarcodeScannerScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.aiMealPhoto,
        builder: (BuildContext context, GoRouterState state) {
          return AiMealPhotoScreen(
            initialMealType: state.uri.queryParameters['mealType'],
            initialDateIso: state.uri.queryParameters['date'],
            initialMode: state.uri.queryParameters['mode'] == 'text'
                ? AiMealInputMode.text
                : AiMealInputMode.photo,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createFood,
        builder: (BuildContext context, GoRouterState state) {
          final DeepLinkFoodPayload? deepLink = state.extra is DeepLinkFoodPayload
              ? state.extra as DeepLinkFoodPayload
              : null;
          return CreateFoodScreen(
            initialBarcode: state.uri.queryParameters['barcode'],
            initialDeepLink: deepLink,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.addFood,
        builder: (BuildContext context, GoRouterState state) {
          final DeepLinkFoodPayload? deepLink =
              state.extra is DeepLinkFoodPayload
                  ? state.extra as DeepLinkFoodPayload
                  : DeepLinkService.parseAddFoodUri(
                      Uri(
                        scheme: DeepLinkService.scheme,
                        host: DeepLinkService.addFoodHost,
                        queryParameters: state.uri.queryParameters,
                      ),
                    );
          return CreateFoodScreen(
            initialDeepLink: deepLink,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sync,
        redirect: (BuildContext context, GoRouterState state) {
          final FormLabWorkoutSummary? summary =
              state.extra is FormLabWorkoutSummary
                  ? state.extra as FormLabWorkoutSummary
                  : DeepLinkService.parseFormLabSyncUri(
                      Uri(
                        scheme: DeepLinkService.scheme,
                        host: DeepLinkService.syncHost,
                        queryParameters: state.uri.queryParameters,
                      ),
                    );
          if (summary != null) {
            Future<void>.microtask(() {
              ref.read(pendingFormLabSyncProvider.notifier).state = summary;
            });
          }
          return AppRoutes.dashboard;
        },
      ),
      GoRoute(
        path: AppRoutes.quickLog,
        redirect: (BuildContext context, GoRouterState state) {
          final DeepLinkQuickLogPayload? payload =
              state.extra is DeepLinkQuickLogPayload
                  ? state.extra as DeepLinkQuickLogPayload
                  : DeepLinkService.parseQuickLogUri(
                      Uri(
                        scheme: DeepLinkService.scheme,
                        host: DeepLinkService.quickLogHost,
                        queryParameters: state.uri.queryParameters,
                      ),
                    );
          if (payload != null) {
            Future<void>.microtask(() {
              ref.read(pendingQuickLogProvider.notifier).state = payload;
            });
          }
          return AppRoutes.dashboard;
        },
      ),
      GoRoute(
        path: AppRoutes.createRecipe,
        builder: (BuildContext context, GoRouterState state) {
          final RecipeWithItems? existing =
              state.extra is RecipeWithItems ? state.extra as RecipeWithItems : null;
          return CreateRecipeScreen(existingRecipe: existing);
        },
      ),
      GoRoute(
        path: AppRoutes.smartPlan,
        builder: (BuildContext context, GoRouterState state) {
          return const SmartPlanScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.biomarkers,
        builder: (BuildContext context, GoRouterState state) {
          return const BiomarkersScreen();
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return _MainNavigationShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (BuildContext context, GoRouterState state) {
                  return const DashboardScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.foodSearch,
                builder: (BuildContext context, GoRouterState state) {
                  return FoodSearchScreen(
                    initialMealType: state.uri.queryParameters['mealType'],
                    initialDateIso: state.uri.queryParameters['date'],
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.progress,
                builder: (BuildContext context, GoRouterState state) {
                  return const ProgressScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settings,
                builder: (BuildContext context, GoRouterState state) {
                  return const SettingsScreen();
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    refreshNotifier.dispose();
    router.dispose();
  });

  return router;
});

class _MainNavigationShell extends StatelessWidget {
  const _MainNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: l10n.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.book_outlined),
            selectedIcon: const Icon(Icons.book),
            label: l10n.diary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.show_chart_outlined),
            selectedIcon: const Icon(Icons.show_chart),
            label: l10n.progress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}
