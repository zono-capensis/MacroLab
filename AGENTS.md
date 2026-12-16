# MacroLab — Architecture & Coding Guidelines

## Project Overview
MacroLab is an offline-first, bilingual (EN/ES) calorie and macronutrient tracking application built with Flutter. All user data, food databases, daily logs, and weight records are stored locally in SQLite using Drift.

## Tech Stack
- **Framework:** Flutter (Material 3)
- **Local Database:** `drift` + `drift_flutter` + `sqlite3_flutter_libs`
- **State Management:** `flutter_riverpod`
- **Navigation:** `go_router`
- **Localization:** `flutter_localizations` + `intl` (ARB files in `lib/l10n/`)
- **Charts:** `fl_chart`

## Directory Structure (Feature-First)
lib/
├── core/
│   ├── database/          # Drift database, tables, DAOs, and initial seeders
│   ├── router/            # GoRouter configuration and redirect guards
│   ├── theme/             # AppTheme, semantic macro colors, Light/Dark palettes
│   └── utils/             # Pure mathematical helpers (TDEE/BMR, macro splits, formatters)
├── l10n/                  # app_en.arb (template) and app_es.arb
├── features/
│   ├── onboarding/        # Initial user profile setup and calorie target preview
│   ├── dashboard/         # Daily calorie ring, macro progress bars, meal sections
│   ├── food_log/          # Offline food search, portion selector, custom food creator
│   └── progress/          # Weight logging, progress charts, settings & backup
└── main.dart

## Strict Rules
1. **Offline-First:** Do not introduce network calls, cloud auth, or external API dependencies for core functionality.
2. **Zero Hardcoded Strings:** Every UI label, button, tooltip, and validation message must use `AppLocalizations` (`AppLocalizations.of(context)!`). Always update both `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`.
3. **Database Conventions (Drift):**
   - Store all nutritional values in `Foods` normalized per **100g** (or 100ml).
   - Store dates in `DailyLogs` as ISO-8601 date strings (`YYYY-MM-DD`) in local time to prevent timezone drift across days.
   - Always run `dart run build_runner build --delete-conflicting-outputs` after modifying Drift tables or DAOs.
4. **Domain Purity:** Keep BMR (Mifflin-St Jeor), TDEE, and macro calculations in pure Dart functions inside `lib/core/utils/nutrition_calculator.dart` without Flutter UI imports.
5. **Code Quality:** Prefer small, composable widgets, `const` constructors wherever possible, and explicit types.
