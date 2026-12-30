<p align="center">
  <img src="assets/icon/app_icon.png" alt="MacroLab App Icon" width="96" height="96" />
</p>

<h1 align="center">MacroLab</h1>

<p align="center">
  <strong>Local-first calorie, macronutrient, and body recomposition tracker built with Flutter.</strong>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://drift.simonbinder.eu"><img src="https://img.shields.io/badge/Drift-SQLite%20v13-003B57?logo=sqlite&logoColor=white" alt="Drift" /></a>
  <a href="https://riverpod.dev"><img src="https://img.shields.io/badge/State-Riverpod-00B4AB" alt="Riverpod" /></a>
  <a href="https://pub.dev/packages/go_router"><img src="https://img.shields.io/badge/Routing-GoRouter-6366F1" alt="GoRouter" /></a>
  <a href="https://github.com/zono-capensis/MacroLab/actions/workflows/ci.yml"><img src="https://github.com/zono-capensis/MacroLab/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="https://github.com/zono-capensis/MacroLab/releases"><img src="https://img.shields.io/badge/Version-v1.12.0%2B10%20%2F%20v1.13-10B981" alt="Version v1.12.0+10 / v1.13" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT%20(Code)-blue" alt="MIT License (Code)" /></a>
</p>

<p align="center">
  <a href="#overview">Overview</a> •
  <a href="#key-features">Key Features</a> •
  <a href="#screenshots">Screenshots</a> •
  <a href="#tech-stack--architecture">Architecture</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#testing">Testing</a> •
  <a href="#release-signing">Release Signing</a> •
  <a href="https://github.com/zono-capensis/MacroLab/wiki">Wiki</a>
</p>

---

## Overview

**MacroLab** is an offline-first nutrition and metabolic tracking application designed for athletes, lifters, and everyday users focused on **calorie control, macronutrient accuracy, and body recomposition**.

Every user profile, food item, daily diary entry, recipe, hydration log, supplement check-off, body measurement, and imported workout lives locally in SQLite via **Drift** — with **zero cloud accounts, zero telemetry, and zero paywalls**. Optional network lookups (Open Food Facts / USDA FoodData Central) and ecosystem integrations (FormLab, ChefLab, Android Health Connect) enhance speed while caching everything permanently offline.

> New to MacroLab? Read the step-by-step guides in the [**MacroLab GitHub Wiki**](https://github.com/zono-capensis/MacroLab/wiki) (mirrored in [`docs/wiki/`](docs/wiki/Home.md)).

---

## Key Features

### Nutrition & Macro Tracking
- **High-Contrast Daily Dashboard:** Animated hero calorie ring, 7-day weekly adherence carousel with mini-rings, tabular numeric figures (`FontFeature.tabularFigures()`), structured **Breakfast / Lunch / Dinner / Snack** cards with optional **Per-Meal Calorie & Min-Protein Goals** (subtle header progress bars), and a local **Total vs. Net Carbs** (`carbs − fiber`, floored at `0 g`) display toggle.
- **High-Speed Food Logging:** 4-tab diary search (**Recent**, **Frequent**, **My Foods**, **My Meals**), one-tap `+` quick logging with Undo SnackBars, **Quick Add** standalone macros (auto-calculating `P×4 + C×4 + F×9`), transactional meal/day copy, offline voice meal logging (`speech_to_text`), and reverse **Macro Gap Matcher** (*"What can I eat?"*).
- **Full Official Nutrition Facts & Kitchen Ergonomics:** Live-scaled `NutritionFactsTable` with `% Daily Value` (saturated/trans fat, cholesterol, sodium, fiber, total & added sugars, Vitamin D, calcium, iron, potassium, plus optional nullable advanced micronutrients **Vitamin B12**, **Magnesium**, **Zinc**, and **Omega-3**), **Raw vs. Cooked** yield conversion, composite recipes with **Batch Meal Prep** by final cooked weight, and an offline 4-meal **Smart Planner** with 1–7 day shopping lists.

### Colombian Food Catalog (ICBF TCAC 2018) & Barcode Scanning
- **Official ICBF TCAC 2018 Offline Database (773 Foods):** Integrates the complete **Tabla de Composición de Alimentos Colombianos (ICBF TCAC, 2018)** across all 16 official food groups (`A`–`T`, normalized per 100 g edible portion with raw/cooked preparation metadata and nullable micronutrients) in [`assets/data/icbf_tcac.json`](assets/data/icbf_tcac.json), extracted and validated via [`scripts/parse_icbf_tcac.py`](scripts/parse_icbf_tcac.py). Seeded idempotently into Drift alongside the **232 curated bilingual supermarket staples** in [`assets/data/colombia_foods.json`](assets/data/colombia_foods.json) and badged as **`ICBF (Oficial)`** / **`ICBF (Official)`** — while erratum-adjusted entries such as **`A011`** (*Arroz integral, cocido, sin sal*, scaled by 1:3 cooked hydration yield from the PDF p. 42 dry-grain erratum) are explicitly badged as **`ICBF (Estimado)`** / **`ICBF (Estimated)`** with an explanatory note. Because `DatabaseSeeder` deduplicates case-insensitively by `nameEs` across the two catalogs (4 exact name overlaps: *aceite de girasol*, *aceite de oliva*, *mantequilla de maní*, and *panela*), a clean database seeds **`1,001` unique offline foods** (`232 + 773 − 4 = 1,001`).
- **Pre-Seeded Supermarket & Household Catalog:** [`assets/data/colombia_foods.json`](assets/data/colombia_foods.json) provides 232 bilingual foods with household units (`egg`, `cup`, `tbsp`, `arepa`, `slice`) covering **Colombian fruits, tubers, grains, meats, cheeses, sugar-free drinks/snacks, and D1 / Ara / Éxito / Alpina / Colanta / Alquería / Bimbo / Noel / Zenú / Diana / Roa staples**.
- **Data Source Attributions:** Transparent credits for **ICBF TCAC (Colombia)**, **USDA FoodData Central (CC0)**, and **Open Food Facts (ODbL)** live in **Settings → About & Data Sources**.
- **Cascading Barcode & Online Name Lookup (`mobile_scanner`):** Resolves EAN/UPC scans and online name searches in order: **Local SQLite (`FoodDao`) → Open Food Facts Colombia (`co.openfoodfacts.org`) → Open Food Facts World → USDA FoodData Central**, using compliant `User-Agent` headers and typed error diagnostics (distinguishing real offline errors from HTTP `429`/`404`/`5xx`, timeouts, JSON parse failures, and surfacing an explicit warning when USDA's default `DEMO_KEY` hits HTTP `429`) while caching every hit locally.
- **Offline Nutrition Label OCR (`google_mlkit_text_recognition`):** Captures printed Colombian INVIMA or US FDA nutrition tables on-device and autofills `CreateFoodScreen` with per-serving-to-100 g normalization.

### Optional AI Meal Photo Recognition (BYOK Gemini)
- **Bring Your Own Key (100% Offline-First Core):** Configure your own Gemini API key optionally in **Settings → AI / Gemini API Key (Optional)**. Keys are persisted locally in encrypted device storage (`flutter_secure_storage`), are never included in JSON backups, and require zero cloud accounts. Without a key, MacroLab runs completely offline and guides users to Settings if they tap the photo analyzer.
- **Model Selector, Key Validation & Automatic Fallback:** Pick your default Gemini model (`Gemini 3.5 Flash-Lite` by default—aligned with **ChefLab**—plus `Gemini 3.5 Flash`, `Gemini 2.5 Flash`, and `Gemini 2.5 Pro`), validate or delete your key anytime, and rely on automatic fallback across available vision-compatible Gemini models on HTTP `404` or `503` errors with diagnostic error reporting.
- **Strict JSON Analysis & Editable Review:** Capture a photo via camera or gallery (`image_picker`) to detect foods, estimated grams, calories, protein, carbs, fats, and fiber with clear EN/ES error handling (`429` quota, `503` unavailable, network, empty/malformed responses). Every detected item can be edited (with optional proportional macro rescaling when adjusting grams), removed, or reassigned to **Breakfast / Lunch / Dinner / Snack** before saving into Drift (`DailyLogs`).

### Body Recomposition & Weight Projection
- **Mifflin-St Jeor Metabolic Engine:** Supports **Lose**, **Maintain**, **Gain**, and **Body Recomposition** (`TDEE × 0.88`, `2.2 g/kg` protein, `35 ml/kg` hydration) alongside weekly **Calorie & Carb Cycling** for training vs. rest days.
- **Dedicated Target Weight Projection Chart (`fl_chart`):** Combines exponential smoothing, recency-weighted linear regression, and a TDEE calorie-balance fallback to plot historical weight (solid), target weight (horizontal dashed), and a dotted projected curve intercepting `targetWeightKg` with estimated arrival date, weeks remaining, and live `±200 kcal/day` what-if simulation.
- **Adaptive Energy Expenditure Engine (`AdaptiveEnergyEngine`, `v1.9`):** Pure Dart longitudinal TDEE estimator (`lib/core/domain/adaptive_energy_engine.dart`) combining EWMA-smoothed weight trends (`α = 0.30`) with daily logged calorie intake via `TDEE = mean_intake − (daily_weight_trend × 7,700 kcal/kg)`. Surfaces an explicit **Calibrating · Insufficient data** state when fewer than 14 consistent intake days or 6 weigh-ins exist, grades estimate confidence (**Low / Medium / High**) based on duration and scale noise, compares observed TDEE against static **Mifflin-St Jeor**, enforces safe adjustment caps (`±200 kcal` per cycle plus `1,200 / 1,500 kcal` sex floors), includes a non-medical informational disclaimer, and offers confirmed one-tap goal updates in **Progress**.
  - *Assumptions & Limitations:* Uses the standard `~7,700 kcal/kg` tissue energy density approximation, requires plausibly logged days (`≥ 600 kcal/day`), and filters transient water/sodium fluctuations via EWMA; extreme metabolic conditions, menstrual-cycle fluid shifts, or under-reported portions reduce confidence and are strictly informational (not medical advice).
- **Adaptive Coaching, Top Contributors & Analytics:** 14-day adaptive weekly calorie recommendations, SQL-aggregated **Top 5 Contributors by Nutrient** (Protein, Carbs, Fats, Sodium, Fiber, Sugar over 7/30 days with share %), U.S. Navy body fat % and lean mass tracking, daily Nutrition Quality Index (`0–100`), 30-day local correlation insights, intermittent fasting timer (`14:10` / `16:8` / `18:6`), 7/30-day adherence stats, and 1-page A4 **PDF report export**.

### Clinical Biomarkers & Advanced Micronutrients (100% Local)
- **Local Laboratory Logbook (`Biomarkers`):** Log, edit, and delete clinical lab results directly from **Progress → Clinical Biomarkers** (or **Settings → Ecosystem & Privacy**), with adult presets for **Fasting Glucose**, **HbA1c**, **Total Cholesterol**, **LDL**, **HDL**, **Triglycerides**, **Vitamin D (25-OH)**, **Ferritin**, or any custom marker.
- **Reference Range Indicators:** Automatically classifies every reading as **Low**, **In range**, or **High** against user-editable `[referenceMin, referenceMax]` bounds (supporting both two-sided and one-sided clinical bounds like `LDL ≤ 100 mg/dL` or `HDL ≥ 40 mg/dL`).
- **Biomarker vs. Nutrition / Weight Overlay Chart (`fl_chart`):** Cross-plot any biomarker series against daily **Weight**, **Saturated Fat**, **Carbs**, **Fiber**, **Sodium**, **Calories**, **Vitamin D**, or **Iron** over the same period to inspect dietary and metabolic trends offline.
- **Nullable Advanced Food Micronutrients:** Optional `vitaminB12Mcg`, `magnesiumMg`, `zincMg`, and `omega3Grams` columns on `Foods` (per 100 g) rendered live in `NutritionFactsTable` and editable in `CreateFoodScreen` without breaking legacy foods or JSON backups.

### Hydration & Sodium Tracking
- **One-Tap Hydration Tracker:** Weight-based daily water goal (`35 ml/kg`) with `+250 ml`, `+500 ml`, and custom intake buttons directly on the dashboard.
- **Sodium & Micronutrient Monitor:** Expandable daily micronutrients panel inside `CalorieAndMacrosCard` tracking sodium intake against a configurable `2,300 mg` limit alongside fiber, sugars, and saturated fat, plus daily supplement check-offs and local offline reminders (`flutter_local_notifications`).

### FormLab Sync (`macrolab://sync?payload=...` & `formlab://profile?...`) & ChefLab (`macrolab://add-food`)
- **Inbound FormLab Workout JSON & Deep Link:** Receives training summaries exported from **FormLab** using the shared JSON contract (`"source": "formlab"`, `"schemaVersion": 1`, `fecha`, `tipoEntreno`, `duracionMinutos`, optional `volumenKg`, `caloriasEstimadas`, optional `readinessScore`) via `macrolab://sync?payload=...` (URL-encoded or Base64URL JSON), system clipboard, or manual JSON paste, with deterministic deduplication in SQLite (`WorkoutLogs`).
- **Outbound Biometric Profile Export (`v1.3`):** From **Progress** or **Settings → Ecosystem & Privacy → Send profile to FormLab**, exports your latest weight (`bodyWeightKg`), height (`heightCm`), optional U.S. Navy body fat (`bodyFatPercent`), mapped goal (`fat_loss`, `recomposition`, `muscle_gain`, `maintenance`), optional training level (`muscleLevel`), and ISO-8601 `updatedAt` via `formlab://profile?...` (`url_launcher`) or clipboard JSON — showing the timestamp of the last sync and gracefully falling back to JSON copy if FormLab is not installed.
- **Goal-Aware Calorie Budget & Readiness:** Surfaces workout energy expenditure (`caloriasEstimadas`) inside the daily calorie budget — applying a conservative **50%** recovery buffer for Deficit/Recomposition, **75%** for Maintenance, and **100%** for Muscle Gain — displays a discrete **`Readiness`** badge when `readinessScore` is included, and optionally writes sessions to Android **Health Connect**.
- **ChefLab Integration (`cheflab://recipes` ↔ `macrolab://add-food`):** From **Macro Gap Matcher** (*"What can I eat?"*) and **Smart Meal Planner**, tap **Find / suggest recipe in ChefLab** to launch the sister app with remaining calorie/macro targets (`cheflab://recipes?source=macrolab&calories=...&protein=...`), or receive prefilled recipe nutrition (`name`, `calories`, `protein`, `carbs`, `fat`, `serving`, `weight`) back from **ChefLab** via `macrolab://add-food`, automatically categorized under **Complete Meals** (`Comidas completas`) and badged as **ChefLab**.
- **BYOK AI Text & Photo Meal Estimation (`v1.8`):** Alongside meal photos, describe any meal in plain language (**Describe meal (AI)** in Food Search and meal menus) using the same **Gemini 3.5** BYOK service, automatic `404`/`503` fallback chain, and editable review screen before saving to Drift.
- **Nutrition Data Source Badges (`Foods.source`, Drift v12):** Subtle localized provenance pills on food cards, portion details, and food creation distinguish **Official / Label** (curated catalog / OCR), **USDA**, **Open Food Facts**, **User**, **AI Estimate**, and **ChefLab**.

### Ecosystem Scope Boundaries
- **MacroLab:** Offline-first nutrition logging, macro targets, body recomposition analytics, hydration, and clinical biomarkers.
- **ChefLab:** Recipe discovery, cooking workflows, and pantry management (hands nutrition back to MacroLab via `macrolab://add-food`).
- **FormLab:** Strength/cardio training, workout volume, readiness, and sleep tracking (syncs via `macrolab://sync` and `formlab://profile`).

### EN/ES Localization
- **100% Bilingual Architecture:** Zero hardcoded UI strings (`lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`), instant in-app switching between System, English, and Spanish, active-locale-only food listings, Light/Dark Material 3 themes, biometric app lock (`local_auth`), and full versioned offline JSON backup & restore.

### Local Device File Sync (ThinkPad ↔ Redmi) & Wear OS / Widget Quick Actions
- **Incremental File Sync & Safe External Backups (`BackupService`, SAF & Share):** Syncs your local SQLite database across desktop and mobile using any shared local folder or file (e.g. **Syncthing**, local storage, or manual Drive sync) configured in **Settings → Backup & Restore → Device File Sync**, resolving conflicts by `id` and newest `updatedAt` without duplicates. Manual backups use the system file picker (**Android Storage Access Framework / `file_picker`**) and native **OS Share Sheet (`share_plus`)** so backups live safely outside app-private storage and survive uninstalls, while staying 100% compatible with v1 JSON backups.
- **Hardened Quick Actions (`macrolab://quick-log`) & Consent/Undo Guardrails:** **Every external URI** (`macrolab://quick-log`, `macrolab://sync`, `macrolab://add-food`) requires explicit user confirmation (dialog or prefilled review sheet) before persisting data — query parameters like `source=widget|shortcut|wearos` or `autoSave=true` are never trusted to bypass consent. Direct immediate logging with an **Undo SnackBar** is strictly reserved for non-exported internal native bridges (such as the private Wear OS `MethodChannel`).
- **Wear OS Companion Bridge (Galaxy Watch 7 / Wear OS 4+):** `WearOsBridgeService` (`MethodChannel("com.zonocapensis.macrolab/wear_os")`) exposes daily calories, protein, and hydration summaries (`/macrolab/daily_summary`) and ingests watch quick actions (`/macrolab/quick_action`). See [`docs/wear-os-integration.md`](docs/wear-os-integration.md) for the complete channel and ADB testing contract.

---

## Completed Roadmap (`v1.3` → `v1.13`)

| Milestone | Key Highlights |
| --- | --- |
| **`v1.3`** | Outbound **FormLab** biometric profile export (`formlab://profile` + JSON), SQL **Top 5 Nutrient Contributors**, **Per-Meal Goals** (calories & min protein), and **Total vs. Net Carbs** display toggle |
| **`v1.4`** | Optional **BYOK Gemini AI Meal Photo Recognition** (`flutter_secure_storage`, model selector with `404`/`503` fallback, strict JSON extraction, editable review screen, `quickFiber` in Drift v10) |
| **`v1.5`** | **Clinical Biomarkers** local logbook (Low / In range / High reference badges, dual-series `fl_chart` vs. nutrition/weight) & nullable advanced micronutrients (**Vitamin B12**, **Magnesium**, **Zinc**, **Omega-3** in Drift v11) |
| **`v1.6`** | **Incremental Local File Sync** (Desktop ↔ Mobile merge by `id` & `updatedAt`), **Home Widget & Launcher Quick Actions** (`+250 ml`, `+500 ml`, `macrolab://quick-log`), and **Wear OS** companion bridge |
| **`v1.7`** | **Hardening, Refactoring & CI:** External deep-link consent dialogs & **Undo SnackBars**, safe external JSON backups via **SAF (`file_picker`) & `share_plus`**, privacy-redacting `AppLogger` (zero silent `catch (_)`), modularized settings/search/backup architecture, localized `Semantics` accessibility labels, automated Drift migration tests, and **GitHub Actions CI** |
| **`v1.8`** | **Text Meal Logging, Provenance & ChefLab Handoff:** Optional **BYOK Gemini 3.5 text meal estimation** sharing the editable review flow, nullable `Foods.source` (Drift v12) with localized reliability badges (**Official / Label**, **USDA**, **Open Food Facts**, **User**, **AI Estimate**, **ChefLab**), and **ChefLab** recipe handoff (`cheflab://recipes` ↔ `macrolab://add-food`) |
| **`v1.9`** | **Adaptive Energy Expenditure (`AdaptiveEnergyEngine`):** Pure Dart EWMA longitudinal TDEE estimator vs. Mifflin-St Jeor, 14-day calibration gate, Low/Medium/High confidence grading, `±200 kcal` safety step caps & sex calorie floors, informational non-medical disclaimer, and confirmed one-tap target updates in **Progress** |
| **`v1.10`** | **UX, Search & Catalog Polish:** Typed online search error diagnostics + Open Food Facts/USDA fallback, proportional gram/portion editing for AI-logged entries, simplified **Log** AppBar + thumb-friendly **Logging Methods** bottom sheet, renamed **Today / Log** (**Hoy / Registro**) tabs, enhanced **ChefLab** preparation form/unit deep links with deduplication, and expanded **232-item** Colombia + D1/Ara/Éxito local food catalog |
| **`v1.11`** | **Official ICBF TCAC 2018 Seed & Attributions:** Full **773-food** Colombian Food Composition Table (`assets/data/icbf_tcac.json`, reproducible pipeline in `scripts/parse_icbf_tcac.py`), batched idempotent Drift seeding tagged **`ICBF (Oficial)`** (**1,001 unique offline foods** = `232 + 773 − 4` deduplicated overlaps), and **About & Data Sources** attributions (**ICBF TCAC**, **USDA CC0**, **Open Food Facts ODbL**) in Settings |
| **`v1.12`** | **Deep-Link Security, Drift v13 Nullable Nutrients & Portion UX (`1.12.0+10`):** Removed query-param trust in `source=widget\|shortcut\|wearos` so all external URIs require explicit confirmation, merged weekly coaching check-ins into `AdaptiveEnergyCard`, migrated Drift to **`schemaVersion = 13`** (nullable optional nutrients rendered as `—`, merged odd/even ICBF pages, `A011` erratum fix, in-place repair of pre-seeded ICBF rows), and added last-used portion memory & estimated household presets |
| **`v1.13`** | **Permissions, Provenance Clarity, CI Pinning & License (`v1.13.0`):** Added Android `RECORD_AUDIO` + `RecognitionService` `<queries>` and iOS camera/microphone/speech `UsageDescription` keys, tagged `A011` explicitly as **`ICBF (Estimated)`** (`icbf_estimated`) with explanatory note, added clear USDA `DEMO_KEY` HTTP `429` warnings, pinned CI Flutter SDK (`3.50.4`) + Python parser unit tests, added MIT [`LICENSE`](LICENSE) excluding third-party nutritional data, and synced documentation |

---

## Screenshots

| Daily Dashboard | Barcode & Food Scanner | Progress & Weight Projection |
| :---: | :---: | :---: |
| ![MacroLab Daily Dashboard](docs/screenshots/dashboard.png) | ![MacroLab Barcode Scanner](docs/screenshots/scanner.png) | ![MacroLab Progress and Weight Projection](docs/screenshots/progress.png) |

> Screenshots are stored in [`docs/screenshots/`](docs/screenshots/) (`dashboard.png`, `scanner.png`, `progress.png`).

---

## Tech Stack & Architecture

MacroLab follows a **Feature-First** layered architecture with strict domain purity (all nutritional, physiological, and predictive engines live in pure Dart with zero Flutter UI imports):

```text
Presentation  →  Flutter (Material 3) · flutter_riverpod · go_router · fl_chart
     │
Domain        →  core/domain (AdaptiveEnergyEngine) · NutritionCalculator · PhysiologyEngine
                 SmartMealPlanner · FoodPortionCalculator · MacroGapMatcher · VoiceMealParser
                 AdherenceAnalyticsEngine · PredictiveAnalyticsEngine · BiomarkerAnalytics
                 FormLabWorkoutSummary · FormLabProfileSync · WorkoutBudgetImpact
     │
Data          →  Drift SQLite (schema v13: 14 tables, 11 reactive DAOs)
                 BarcodeLookupService · NutritionLabelOcrService · AiMealPhotoService
                 AiCredentialsStore (flutter_secure_storage)
                 FormLabImportService · FormLabProfileSyncService · DeepLinkService
                 BackupService (Incremental Merge) · WearOsBridgeService · HealthConnectService
                 PdfReportGenerator · HomeWidgetService
```

| Layer | Key Packages & Details |
| --- | --- |
| **Framework & UI** | Flutter (Material 3, `material_ui`), `fl_chart`, `intl`, `flutter_localizations` |
| **State & Navigation** | `flutter_riverpod`, `go_router` (`StatefulShellRoute` + onboarding guard + `/add-food`, `/sync`, `/quick-log`, `/ai-meal-photo` & `/biomarkers` routes) |
| **Local Database** | `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `path_provider` (schema v13: normalized per 100 g, local ISO `YYYY-MM-DD` dates, SQL Top Contributors, per-meal goals, quick fiber, clinical biomarkers, nullable optional/advanced micronutrients & nullable `Foods.source` provenance) |
| **Scanning, AI (BYOK) & Ecosystem** | `mobile_scanner`, `google_mlkit_text_recognition`, `image_picker`, `flutter_secure_storage`, `http`, `app_links`, `url_launcher`, `health`, `home_widget`, `local_auth`, `speech_to_text`, `flutter_local_notifications`, `pdf`, `printing` |
| **Android Release Hardening** | `minSdk 26` (Android 8.0+), JDK 17, and custom R8/ProGuard keep rules in [`android/app/proguard-rules.pro`](android/app/proguard-rules.pro) for **Google ML Kit** text recognition and **WorkManager / Room** compatibility |

---

## Getting Started

### Prerequisites
- **Flutter SDK** with **Dart `^3.14.3`**
- **Android:** Android SDK (`minSdk 26+`, target API 34+) and JDK 17
- **Linux Desktop (optional):** GTK 3 / CMake / Ninja toolchain (mobile-only hardware APIs degrade cleanly on desktop)

### Setup & Run

```bash
git clone https://github.com/zono-capensis/MacroLab.git
cd MacroLab

# 1. Install dependencies
flutter pub get

# 2. Generate Drift database & DAO code
dart run build_runner build --delete-conflicting-outputs

# 3. Generate EN/ES localization classes from lib/l10n/*.arb
flutter gen-l10n

# 4. Run on Android or Linux desktop
flutter run -d android
flutter run -d linux
```

---

## Testing & Continuous Integration

Every push and pull request to `main` runs the automated **GitHub Actions CI** workflow ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) pinned to **Flutter `3.50.4`**, executing `flutter pub get`, `flutter gen-l10n`, `flutter analyze`, `flutter test --reporter expanded`, and `python3 -m unittest scripts/test_parse_icbf_tcac.py`.

MacroLab includes an automated suite of **31 test files (195 unit and widget tests)** plus **5 Python parser regression tests** (`scripts/test_parse_icbf_tcac.py`) using in-memory SQLite (`NativeDatabase.memory()`) covering full Drift `v1/v3/v11/v12→v13` schema migrations (including the manual `daily_logs` and nullable `foods` rebuilds, in-place repair of pre-seeded ICBF rows including `A011` marked `icbf_estimated`, nullable `Foods.source`, and `PRAGMA integrity_check` / `foreign_key_check`), DAOs, **ICBF TCAC 2018** JSON integrity (773 foods), `—` rendering for `null` nutrients, idempotent Drift seeding (`232 + 773 − 4 = 1,001` unique foods) & `ICBF (Oficial)` / `ICBF (Estimado)` / **About & Data Sources** attributions, typed online search error diagnostics (including USDA `DEMO_KEY` HTTP `429` warnings) & fallback, AI portion editing & macro rescaling, simplified Log AppBar & unified logging sheet, enhanced ChefLab form/unit deep links, 232-item idempotent Colombia catalog seeding, longitudinal `AdaptiveEnergyEngine` TDEE estimation & unified weekly coaching UI, BYOK Gemini 3.5 text & photo meal estimation, nutrition provenance badges, ChefLab recipe handoff (`cheflab://recipes` ↔ `macrolab://add-food`), strict external deep-link confirmation (including spoofed `source=widget|shortcut|wearos`) & Undo safety, `AppLogger` secret redaction, incremental JSON merge & bidirectional file sync conflict resolution, `macrolab://quick-log` deep links & Wear OS bridge payloads, clinical biomarkers CRUD, reference range classification & cross-metric charting, nullable advanced micronutrients, SQL Top Contributors by Nutrient, per-meal goals, Total vs. Net Carbs, Mifflin-St Jeor & physiology engines, live `NutritionFactsTable` scaling, FormLab workout import & biometric profile export (`formlab://profile`), OCR/voice parsers, smart meal planning, JSON backup round-trips, PDF export, and core UI widgets.

```bash
# Static analysis (must pass with zero issues)
flutter analyze

# Run the full automated test suite
flutter test

# Expanded test report
flutter test --reporter expanded
```

---

## Release Signing

MacroLab is configured for safe Android release signing without committing secrets to version control (`android/key.properties`, `*.jks`, and `*.keystore` are ignored in [`.gitignore`](.gitignore)).

1. **Generate an upload keystore** (keep it outside the repository):

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. **Configure `android/key.properties`:** Copy [`android/key.properties.example`](android/key.properties.example) to `android/key.properties` and set `storePassword`, `keyPassword`, `keyAlias`, and `storeFile`.
3. **Build signed release artifacts:**

```bash
# Google Play Android App Bundle (.aab)
flutter build appbundle --release

# Universal or ABI-split release APKs
flutter build apk --release
flutter build apk --split-per-abi
```

> When `android/key.properties` is not present, [`android/app/build.gradle.kts`](android/app/build.gradle.kts) automatically falls back to debug keys so local release builds and CI checks never break.

---

## Documentation & Wiki

Explore the full guides on the [**GitHub Wiki**](https://github.com/zono-capensis/MacroLab/wiki) or browse the source pages in [`docs/wiki/`](docs/wiki/):

- [**Home**](docs/wiki/Home.md) — Overview, offline-first principles, and guide index.
- [**Quick Start Tutorial**](docs/wiki/Quick-Start-Tutorial.md) — Setting goals & meals, scanning your first barcode, tracking hydration/sodium, and reading the weight projection chart.
- [**FormLab Sync Guide**](docs/wiki/FormLab-Sync-Guide.md) — Importing FormLab workouts via `macrolab://sync?payload=...` deep link or JSON (`source` & `schemaVersion: 1`).

---

## License

MacroLab's source code is licensed under the **MIT License** — see [`LICENSE`](LICENSE).

> **Third-Party Nutritional Data:** The MIT License covers only the application source code and scripts, and **does not** cover third-party nutritional datasets (**ICBF TCAC 2018**, **USDA FoodData Central (CC0 1.0)**, and **Open Food Facts (ODbL 1.0)**), which remain governed by their respective terms and attributions.
