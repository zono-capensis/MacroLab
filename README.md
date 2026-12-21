# MacroLab

**Offline-first nutrition, body recomposition, and metabolic tracking app built with Flutter.**

[![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.14.3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![SQLite / Drift](https://img.shields.io/badge/SQLite-Drift%20v8-003B57?logo=sqlite&logoColor=white)](https://drift.simonbinder.eu)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-00B4AB)](https://riverpod.dev)
[![Offline-First](https://img.shields.io/badge/Architecture-Offline--First-10B981)](#architecture--tech-stack)
[![Bilingual](https://img.shields.io/badge/i18n-EN%20%7C%20ES-6366F1)](#ecosystem-privacy--portability)

MacroLab keeps all user biometrics, food catalogs, daily diaries, recipes, hydration, supplements, and anthropometric records locally in SQLite using [Drift](https://drift.simonbinder.eu) — zero cloud accounts, zero telemetry, and instant responsiveness on both Android and Linux desktop.

---

## Core Features

### Offline-First Colombian & International Food Catalog
- **Pre-seeded Local SQLite Database:** Ships with **146 bilingual (EN/ES) foods** in [`assets/data/colombia_foods.json`](assets/data/colombia_foods.json) — including **48 Colombian EAN-13 commercial products** (Alpina, Alquería, Colanta, Bimbo, Noel, Zenú, Diana, Roa, Quaker, Doria, Van Camp's) with household units, micronutrients (fiber, sodium, sugar, saturated fat), nutritional roles, and cooking yield ratios.
- **Instant Diacritic-Insensitive & Online Catalog Search:** Searches across English names, Spanish names, and brands with prefix-priority ranking and zero network dependency, displays active-locale-only names with brand subtitles, and offers on-demand Open Food Facts online search with responsive full-width result cards.
- **Full Official Nutrition Facts Table (`NutritionFactsTable`):** Stores complete per-100 g nutrition label data (total/saturated/trans fat, cholesterol, sodium, total carbs, fiber, total & added sugars, protein, Vitamin D, calcium, iron, and potassium), renders a live-scaled official Nutrition Facts panel with `% Daily Value` inside both `PortionSelectorSheet` and logged-meal editors, and exposes structured optional label fields in `CreateFoodScreen`.
- **Cascading Barcode Scanner (`mobile_scanner`):** Resolves scanned EAN/UPC barcodes in priority order: **Local SQLite (`FoodDao`) → Open Food Facts Colombia → Open Food Facts World → USDA FoodData Central (Branded Foods)**, automatically converting `kJ → kcal` and `g → mg` sodium and caching remote hits locally for permanent offline reuse.
- **Offline Nutrition Label OCR (`google_mlkit_text_recognition`):** Captures or imports a photo of a printed nutrition facts table (Colombian INVIMA or US FDA formats), extracts serving size, calories, macros, fiber, sugars, saturated fat, and sodium with a pure-Dart bilingual regex parser, and autofills `CreateFoodScreen` with automatic per-serving-to-100g normalization.

### High-Speed Logging & Kitchen Ergonomics
- **4-Tab Fast Diary Search:** Dedicated **Recent**, **Frequent**, **My Foods**, and **My Meals** tabs with one-tap `+` logging (1 default serving) and instant **Undo** SnackBars.
- **Quick Add Macros:** Log standalone calories, protein, carbs, fats, and sodium directly into any meal (with automatic `P×4 + C×4 + F×9` calorie calculation when calories are left blank) without polluting the main food catalog.
- **Copy Meals & Full Days:** Duplicate any single meal from yesterday or any past date, or copy an entire day's diary inside a single Drift transaction.
- **Composite Recipes & Batch Meal Prep:** Create multi-ingredient recipes (*My Meals*) with live per-serving macro previews and optional **final cooked batch weight (`totalCookedWeightGrams`)** so you can weigh out cooked portions in grams (`servedGrams / totalCookedWeightGrams`) and log exact raw-ingredient fractions automatically.
- **Raw vs. Cooked Converter:** Foods with significant cooking weight change (`rawToCookedRatio != 1.0`, e.g., rice `2.5`, pasta `2.2`, lentils `2.4`, chicken breast `0.75`) display a live **Raw / Cooked** toggle in `PortionSelectorSheet` that converts weighed grams to their exact nutritional equivalent.
- **Offline Voice Meal Logging (`speech_to_text`):** Dictate (Android/iOS) or type natural phrases in Spanish or English (e.g., *"2 huevos, 1 arepa y 150 gramos de pollo"*), parse quantities/units offline via `VoiceMealParser`, review matches, and log them in one transaction.
- **Reverse Macro Gap Matcher (*"What can I eat?"*):** Ranks catalog foods and saved recipes by how closely an automatically calculated gram/serving portion fills remaining daily protein, carb, and fat deficits without exceeding remaining calories.

### Smart Meal Planner & Shopping List
- **Offline 4-Meal Optimizer:** Deterministic pure-Dart planner (`SmartMealPlanner`) that builds a 4-meal daily plan (Breakfast 25%, Lunch 35%, Dinner 25%, Snacks 15%) within **±5%** of daily calorie and macro targets using practical portion rounding.
- **Per-Item Lock & Swap:** Pin favorite foods with **Lock** or replace individual items with **Swap** while recalculating remaining portions, then apply the full day's plan to `DailyLogs` in one tap.
- **Multi-Day Shopping List:** Aggregates a generated plan across **1 to 7 days** by `foodId`, summing total weights (`g` / `kg`) and household unit equivalents into an interactive checklist with one-tap clipboard export.

### Adaptive Physiology & Predictive Analytics
- **Mifflin-St Jeor Energy Engine:** Supports **Lose**, **Maintain**, **Gain**, and **Body Recomposition** (`TDEE × 0.88`, `2.2 g/kg` protein, `35 ml/kg` hydration) with safe minimum calorie and carbohydrate floors.
- **Weekly Calorie & Carb Cycling:** Configure training weekdays (`trainingDaysMask`) with automatic calorie and carbohydrate bonuses reflected across both the daily dashboard and the 7-day adherence calendar strip.
- **Adaptive Weekly Coaching:** Evaluates 14-day smoothed weight trends and calorie logging adherence (`≥80%` required) to suggest safe `-150` to `+150 kcal/day` adjustments with one-tap **Apply** or **Dismiss**.
- **Dedicated Target Weight Projection Chart & What-If Simulator:** Combines exponential moving average smoothing, recency-weighted linear regression, and real energy-balance fallback (logged calories vs. Mifflin-St Jeor TDEE when fewer than 2 weigh-ins exist) inside a dedicated `fl_chart` projection card showing current weight, target weight, weekly pace (`kg/wk`), estimated arrival date, weeks remaining, a dotted projected curve intercepting `targetWeightKg`, and interactive `±200 kcal/day` simulation controls.
- **Nutrition Quality Index (0–100) & Local Pattern Insights:** Scores each day on protein density (`g / 100 kcal`), fiber adequacy, and sodium/sugar control; analyzes 30-day local history to surface correlations (high-sodium water retention, late-dinner scale fluctuations, and protein-to-adherence lift).
- **Intermittent Fasting, Body Composition, Hydration & Supplements:** Optional `14:10` / `16:8` / `18:6` fasting timer card, U.S. Navy body fat % and lean mass tracking (`BodyMeasurements`), quick-tap hydration tracker (`+250 ml` / `+500 ml`), daily supplement checklist (`Supplements`), and 7/30-day adherence analytics with logging streaks and Top food/calorie/sodium rankings.

### Ecosystem, Privacy & Portability
- **Full Offline JSON Backup & Restore:** Atomically exports and restores user profile (including cycling & coaching settings), custom foods with household units, daily logs (including Quick Adds), weight history, recipes, body measurements, and supplements via versioned JSON files.
- **1-Page Clinical & Athletic PDF Report (`pdf`, `printing`):** Generates a clean A4 summary PDF with biometrics, 30-day adherence averages, weight trajectory, and anthropometric measurements for saving or sharing.
- **Android Health Connect Sync (`health`):** Optional Android-only integration to read daily steps and active calories into the dashboard and write logged weight, hydration (`ml → L`), and nutrition entries to Health Connect.
- **Android Home Screen Widget (`home_widget`):** Native Kotlin `AppWidgetProvider` (`MacroLabWidgetProvider.kt`) showing remaining daily calories and live P / C / G progress bars directly on the Android launcher.
- **Biometric App Lock & Offline Reminders:** Optional fingerprint/biometric gate (`local_auth` + `FlutterFragmentActivity`) and local offline meal, hydration, and weekly weigh-in notifications (`flutter_local_notifications`).
- **ChefLab Deep Link Integration (`app_links`):** Receives recipes and nutrition data directly from the sister app **ChefLab** via `macrolab://add-food`, prefilling the food logging form in one tap.
- **FormLab Workout Sync (JSON, Deep Link & Health Connect):** Imports training summaries from **FormLab** via clipboard/manual JSON or `macrolab://sync?payload=...`, deduplicates sessions in SQLite (`WorkoutLogs`), reflects training expenditure & goal-aware daily calorie budget adjustments alongside a discrete **Readiness** badge, and optionally writes sessions to Android Health Connect.
- **Bilingual & Fitia-Inspired Material 3 UI:** Zero hardcoded UI strings (`lib/l10n/app_en.arb` & `lib/l10n/app_es.arb`), instant language switching, high-contrast Light/Dark palettes with semantic `MacroColors`, and tabular numeric figures (`FontFeature.tabularFigures()`).

---

## ChefLab Integration (Deep Link)

MacroLab integrates directly with its sister app **ChefLab** through the custom Android URI scheme `macrolab://add-food`, allowing users to send recipes together with their nutritional breakdown (scaled per serving or per 100 g) straight into MacroLab's food logging form in a single tap. Once opened, the form comes prefilled with the recipe's macros and serving weight — automatically assigned to the **Complete Meals** (`Comidas completas`) category — ready to pick the meal (**Breakfast**, **Lunch**, **Dinner**, or **Snack**) and confirm.

### URI Scheme & Query Parameters

```text
macrolab://add-food?name=<title>&calories=<kcal>&protein=<g>&carbs=<g>&fat=<g>&serving=<label>&weight=<grams>
```

| Parameter | Type | Required | Description |
| --- | --- | --- | --- |
| `name` | `String` (URL-encoded) | No | Recipe or food name (e.g. `Ajiaco`). |
| `calories` | `double` | No | Energy in kcal (accepts `.` or `,`; defaults to `0`). |
| `protein` | `double` | No | Protein in grams (accepts `.` or `,`; defaults to `0`). |
| `carbs` | `double` | No | Carbohydrates in grams (accepts `.` or `,`; defaults to `0`). |
| `fat` | `double` | No | Fats in grams (accepts `.` or `,`; defaults to `0`). |
| `serving` | `String` (URL-encoded) | No | Serving label (e.g. `1 porcion` or `100 g`). |
| `weight` | `double` (grams) | No | Optional serving weight in grams used for per-100 g normalization and household unit creation. |

### Quick Test via `adb`

```bash
adb shell am start -a android.intent.action.VIEW -d "macrolab://add-food?name=Ajiaco&calories=420&protein=28&carbs=45&fat=12&serving=1%20porcion&weight=350" com.zonocapensis.macrolab
```

---

## FormLab Workout Sync (JSON & Deep Link)

MacroLab imports daily training summaries exported from **FormLab** so workout energy expenditure and readiness context are reflected directly inside the daily calorie budget — with optional synchronization to Android **Health Connect** (`WORKOUT`).

### Supported JSON Format (`schemaVersion: 1`)

```json
{
  "source": "formlab",
  "schemaVersion": 1,
  "fecha": "2026-12-19",
  "tipoEntreno": "fuerza",
  "duracionMinutos": 55,
  "volumenKg": 4200,
  "caloriasEstimadas": 350,
  "readinessScore": 82
}
```

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `source` | `String` | No | Optional contract origin identifier. When present, must be `"formlab"` (defaults to `"formlab"` for backwards compatibility). |
| `schemaVersion` | `int` | No | Optional integration contract version. When present, must be `1` (defaults to `1` for backwards compatibility). |
| `fecha` | `String` (`YYYY-MM-DD`) | Yes | Local ISO-8601 workout date. |
| `tipoEntreno` | `String` | No | Workout modality (e.g. `fuerza`, `hipertrofia`, `cardio`; defaults to `fuerza`). |
| `duracionMinutos` | `int` | No | Session duration in minutes (defaults to `0`). |
| `volumenKg` | `double` | No | Optional total lifted volume in kg. |
| `caloriasEstimadas` | `double` | Yes | Estimated calories burned (`>= 0`). |
| `readinessScore` | `int` (`0–100`) | No | Optional readiness score displayed as a discrete badge on the day's summary. |

### How to Import from FormLab
1. **From Dashboard or Settings:** Tap the dumbbell icon in the **Dashboard** AppBar or open **Settings → Import FormLab workout**, then tap **Paste from clipboard** (or paste the JSON manually) and confirm. Duplicate imports of the exact same session are automatically detected and skipped.
2. **Goal-Aware Calorie Budget:** Imported training expenditure is surfaced directly in `CalorieAndMacrosCard`, adding a conservative **50%** recovery buffer during **Deficit / Body Recomposition**, **75%** during **Maintenance**, and **100%** during **Muscle Gain**, alongside the optional **Readiness** badge.
3. **Via Deep Link (`macrolab://sync?payload=...`):** Accepts URL-encoded or Base64URL-encoded FormLab JSON payloads directly via `app_links` and GoRouter (`/sync`):

```bash
adb shell am start -a android.intent.action.VIEW -d "macrolab://sync?payload=%7B%22source%22%3A%22formlab%22%2C%22schemaVersion%22%3A1%2C%22fecha%22%3A%222026-12-19%22%2C%22tipoEntreno%22%3A%22fuerza%22%2C%22duracionMinutos%22%3A55%2C%22volumenKg%22%3A4200%2C%22caloriasEstimadas%22%3A350%2C%22readinessScore%22%3A82%7D" com.zonocapensis.macrolab
```

---

## Architecture & Tech Stack

MacroLab follows a **Feature-First** layered architecture with strict domain purity:

```text
Presentation (Flutter Material 3 + Riverpod Providers + GoRouter)
        │
        ▼
Domain (Pure Dart engines — zero Flutter UI imports)
  • NutritionCalculator      • PhysiologyEngine
  • SmartMealPlanner         • ShoppingListGenerator
  • FoodPortionCalculator    • MacroGapMatcher
  • VoiceMealParser          • AdherenceAnalyticsEngine
  • PredictiveAnalyticsEngine
        │
        ▼
Data (Drift SQLite v8 + Reactive DAOs + Offline Services)
  • 12 Tables, 9 DAOs        • BackupService (JSON)
  • BarcodeLookupService     • NutritionLabelOcrService
  • FormLabImportService     • DeepLinkService (ChefLab & FormLab)
  • PdfReportGenerator       • HealthConnectService / HomeWidgetService
```

### Directory Layout

```text
lib/
├── core/
│   ├── database/
│   │   ├── tables/          # 12 Drift tables (UserProfiles, Foods, FoodUnits, DailyLogs,
│   │   │                    # WeightLogs, WaterLogs, Recipes, RecipeItems,
│   │   │                    # BodyMeasurements, Supplements, SupplementLogs, WorkoutLogs)
│   │   ├── daos/            # 9 reactive Drift DAOs
│   │   ├── app_database.dart
│   │   ├── backup_service.dart
│   │   ├── database_provider.dart
│   │   └── database_seeder.dart
│   ├── router/              # GoRouter StatefulShellRoute & onboarding guard
│   ├── services/            # HealthConnectService, BiometricLockService, DeepLinkService
│   ├── theme/               # AppTheme, MacroColors ThemeExtension, AppPreferencesNotifier
│   ├── utils/               # NutritionCalculator, PhysiologyEngine, NotificationService,
│   │                        # HomeWidgetService, date & string helpers
│   └── widgets/             # Reusable NutritionFactsTable (live scaled label + % Daily Value)
├── features/
│   ├── onboarding/          # Biometrics form & live Mifflin-St Jeor target preview
│   ├── dashboard/           # 7-day weekly strip, hero ring, hydration, supplements,
│   │                        # fasting timer, nutrition quality card, meal sections
│   ├── food_log/            # 4-tab search, portion selector, custom food + OCR,
│   │                        # recipes + batch meal prep, barcode scanner, voice & gap matcher
│   ├── smart_plan/          # Offline 4-meal optimizer & multi-day shopping list
│   ├── workouts/            # FormLab JSON workout model, import service, sheet & card
│   └── progress/            # Weight chart + projection, adaptive coaching, body measurements,
│                            # 7/30d analytics, pattern insights, PDF export, settings & backup
├── l10n/                    # app_en.arb (template), app_es.arb, generated AppLocalizations
└── main.dart
```

### Key Dependencies (`pubspec.yaml`)

| Category | Packages |
| --- | --- |
| **UI & Charts** | `material_ui`, `fl_chart`, `intl`, `flutter_localizations` |
| **State & Routing** | `flutter_riverpod`, `go_router` |
| **Local Database & Storage** | `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `path_provider`, `path` |
| **Scanning, OCR & Voice** | `mobile_scanner`, `google_mlkit_text_recognition`, `image_picker`, `speech_to_text`, `http` |
| **Android Ecosystem & Export** | `app_links`, `health`, `home_widget`, `local_auth`, `flutter_local_notifications`, `timezone`, `pdf`, `printing` |
| **Codegen & Linting** | `build_runner`, `drift_dev`, `flutter_lints` |

---

## Getting Started (Linux & Android)

### Prerequisites
- **Flutter SDK** with **Dart `^3.14.3`**
- **Linux Desktop:** GTK 3 / CMake / Ninja toolchain (`flutter doctor` passing for Linux)
- **Android:** Android SDK (`minSdk 26` / Android 8.0+, target API 34+), JDK 17, and an Android device or emulator for native camera, ML Kit OCR, speech recognition, Health Connect, biometrics, and home screen widget features. Release builds include R8/ProGuard rules in [`android/app/proguard-rules.pro`](android/app/proguard-rules.pro) for ML Kit and WorkManager/Room compatibility.

### Setup & Code Generation

```bash
git clone https://github.com/zono-capensis/macrolab.git
cd macrolab

# 1. Install Dart & Flutter dependencies
flutter pub get

# 2. Generate Drift database & DAO code
dart run build_runner build --delete-conflicting-outputs

# 3. Generate EN/ES localization classes from lib/l10n/*.arb
flutter gen-l10n
```

### Running on Linux Desktop

```bash
flutter run -d linux
```

> Desktop-unsupported mobile hardware APIs (camera barcode scanner, ML Kit OCR, microphone speech capture, Health Connect, biometric lock, and Android home widget) automatically degrade to clean manual fallbacks or no-ops on Linux.

### Building for Android

```bash
# Run on a connected Android device/emulator
flutter run -d android

# Build a release Android App Bundle (.aab) for Google Play
flutter build appbundle --release

# Build a universal release APK (or ABI-split APKs)
flutter build apk --release
flutter build apk --split-per-abi
```

Generated artifacts are written to `build/app/outputs/bundle/release/` and `build/app/outputs/flutter-apk/`.

#### Release Signing Setup (`android/key.properties`)

1. Generate an upload keystore (store it outside the repository; `*.jks`, `*.keystore`, and `android/key.properties` are gitignored):

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Copy [`android/key.properties.example`](android/key.properties.example) to `android/key.properties` and fill in `storePassword`, `keyPassword`, `keyAlias`, and `storeFile`.
3. Run `flutter build appbundle --release` or `flutter build apk --release`. When `android/key.properties` is absent, Gradle safely falls back to the `debug` signing config so local builds keep working.

---

## Testing & Quality

All domain engines, Drift v1→v8 schema migrations, DAOs, JSON backup/restore round-trips, live Nutrition Facts scaling, ChefLab & FormLab deep-link/JSON sync, OCR/voice parsers, PDF generation, and widget flows are covered by **19 test files (118 tests)** using in-memory SQLite (`NativeDatabase.memory()`).

```bash
# Static analysis (must report zero issues)
flutter analyze

# Full unit & widget test suite
flutter test

# Verbose expanded test output
flutter test --reporter expanded
```

### Engineering Conventions
- **Normalized Nutrition Storage:** All `Foods` rows store nutritional values strictly per **100 g** (or 100 ml).
- **Timezone-Safe Local Dates:** Daily diary, weight, water, measurement, and supplement logs store local ISO-8601 date strings (`YYYY-MM-DD`).
- **Zero Hardcoded Strings:** Every UI label, button, tooltip, and validation message lives in `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`.
- **Database Schema Safety:** Always run `dart run build_runner build --delete-conflicting-outputs` after modifying Drift tables or DAOs.
