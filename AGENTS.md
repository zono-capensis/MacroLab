# MacroLab — Architecture & Coding Guidelines

## Project Overview
MacroLab (`1.12.0+10` / `v1.13.0` track) is an offline-first, bilingual (EN/ES) calorie, macronutrient, and body recomposition tracking application built with Flutter. All user profiles, food catalogs (including the official **ICBF TCAC 2018** dataset and curated Colombian supermarket staples), daily logs, recipes, weight/hydration records, supplements, body measurements, clinical biomarkers, and imported workouts are stored locally in SQLite using Drift (`schemaVersion = 13`). Source code is MIT-licensed ([`LICENSE`](LICENSE)); third-party nutritional datasets (**ICBF TCAC**, **USDA**, **Open Food Facts**) are excluded from MIT and governed by their own terms.

## Tech Stack
- **Framework:** Flutter (Material 3, `material_ui`)
- **Local Database:** `drift` + `drift_flutter` + `sqlite3_flutter_libs` (`schemaVersion = 13`: 14 tables, 11 reactive DAOs)
- **State Management:** `flutter_riverpod`
- **Navigation:** `go_router` (`StatefulShellRoute` + onboarding guard + deep-link routes)
- **Localization:** `flutter_localizations` + `intl` (ARB files in `lib/l10n/`)
- **Charts:** `fl_chart`
- **Scanning, Optional BYOK AI & Ecosystem:** `mobile_scanner`, `google_mlkit_text_recognition`, `image_picker`, `flutter_secure_storage`, `http`, `app_links`, `url_launcher`, `health`, `home_widget`, `local_auth`, `speech_to_text`, `flutter_local_notifications`, `pdf`, `printing`, `file_picker`, `share_plus`

## Directory Structure (Feature-First)
```text
assets/
└── data/
    ├── colombia_foods.json        # 232 curated bilingual supermarket & household foods
    └── icbf_tcac.json             # 773 official ICBF TCAC 2018 foods (normalized per 100 g)
scripts/
├── parse_icbf_tcac.py             # Reproducible ICBF TCAC normalizer, OCR extractor & validator
└── test_parse_icbf_tcac.py        # Python unittest regression suite (run in CI)
lib/
├── core/
│   ├── database/                  # AppDatabase (schema v13), DatabaseSeeder, 14 tables/, 11 daos/
│   ├── domain/                    # Pure Dart core domain engines (AdaptiveEnergyEngine)
│   ├── router/                    # GoRouter configuration, redirect guards & deep-link routes
│   ├── services/                  # DeepLinkService, WearOsBridgeService, HealthConnectService,
│   │                              # AiCredentialsStore, BiometricLockService, backup/ modules
│   ├── theme/                     # AppTheme, MacroColors extension, AppPreferencesProvider
│   ├── utils/                     # Pure Dart helpers (NutritionCalculator, PhysiologyEngine,
│   │                              # DateFormatter, AppLogger, StringNormalizer)
│   └── widgets/                   # Shared reusable UI components
├── l10n/                          # app_en.arb (template) and app_es.arb
├── features/
│   ├── onboarding/                # Initial user profile setup & live calorie/macro target preview
│   ├── dashboard/                 # Today view: calorie ring, weekly carousel, meals, hydration, fasting
│   ├── food_log/                  # Log view: offline/online search, barcode/OCR/voice/AI meal review,
│   │                              # portion selector, custom food & recipe creators, nutrition badges
│   ├── smart_plan/                # Offline 4-meal Smart Planner, shopping list & ChefLab handoff
│   ├── workouts/                  # FormLab workout JSON import & outbound biometric profile sync
│   ├── progress/                  # Weight projection, unified AdaptiveEnergyCard, Top Contributors,
│   │                              # clinical biomarkers, PDF reports & SettingsScreen orchestrator
│   └── settings/                  # Modularized settings widgets (goals, fasting, appearance,
│                                  # notifications, ecosystem/privacy, backup/sync, attributions)
└── main.dart
```

## Strict Rules
1. **Offline-First Core:** Keep all core tracking, analytics, and food lookup 100% functional offline. Optional network integrations (Open Food Facts, USDA FoodData Central, BYOK Gemini AI) must degrade gracefully, surface clear HTTP `429` warnings (including when USDA uses the default `DEMO_KEY`), and never require cloud accounts.
2. **Zero Hardcoded Strings:** Every UI label, button, tooltip, `Semantics` description, and validation message must use `AppLocalizations` (`AppLocalizations.of(context)!`). Always update both `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb` and run `flutter gen-l10n`.
3. **Database Conventions (Drift — `schemaVersion = 13`):**
   - Store all nutritional values in `Foods` normalized per **100 g** (or 100 ml), preserving unknown optional nutrients/micronutrients as `null` (rendered as `—` in UI, never coerced to `0.0`), and tag erratum-adjusted ICBF records (e.g. `A011` cooked brown rice) as `icbf_estimated` (`ICBF (Estimated)` / `ICBF (Estimado)`) rather than unaltered `icbf_official`.
   - Store dates in `DailyLogs`, `WeightLogs`, `WaterLogs`, and `WorkoutLogs` as ISO-8601 date strings (`YYYY-MM-DD`) in local time to prevent timezone drift across days.
   - Preserve full backwards compatibility across Drift migrations (`v1 → v13`) and never break JSON/deep-link contracts with sister apps **FormLab** (`macrolab://sync`, `formlab://profile`) and **ChefLab** (`macrolab://add-food`, `cheflab://recipes`).
   - Always run `dart run build_runner build --delete-conflicting-outputs` after modifying Drift tables or DAOs.
4. **Deep Link & Logging Safety:**
   - Every external URI (`macrolab://add-food`, `macrolab://sync`, `macrolab://quick-log`) must require explicit user confirmation before persisting data; never trust URI query parameters such as `source=widget|shortcut|wearos` to bypass consent.
   - Avoid silent `catch (_)` blocks; log diagnostics via `AppLogger` without leaking API keys or sensitive tokens.
5. **Domain Purity:** Keep BMR (Mifflin-St Jeor), TDEE, `AdaptiveEnergyEngine`, `PhysiologyEngine`, and macro calculations in pure Dart files under `lib/core/domain/`, `lib/core/utils/`, or `lib/features/*/domain/` without Flutter UI imports.
6. **Code Quality:** Prefer small, composable widgets, `const` constructors wherever possible, explicit types, and localized `Semantics` labels on key visual metrics and icon-only controls.
