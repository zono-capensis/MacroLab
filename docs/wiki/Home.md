# Welcome to the MacroLab Wiki

**MacroLab** is an offline-first, bilingual (EN/ES) calorie, macronutrient, and body recomposition tracker built with Flutter and SQLite (Drift). It is designed for speed in the kitchen, scientific metabolic tracking, and complete data ownership — with zero cloud accounts or subscriptions.

---

## Why MacroLab?

- **Local-First by Design:** Your biometrics, daily food logs, custom foods, recipes, weight history, hydration, and imported workouts are stored locally in SQLite and can be backed up or restored anytime as portable JSON.
- **Built for Real-World Nutrition:** Ships with a pre-seeded Colombian & international catalog, cascading barcode scanning (Open Food Facts + USDA), offline ML Kit OCR for printed labels, raw-vs-cooked conversions, and batch meal prep by cooked weight.
- **Adaptive Body Recomposition:** Pairs Mifflin-St Jeor energy targets with weekly calorie/carb cycling, 14-day adaptive coaching, weight goal projection charts, and training sync from **FormLab** and recipe imports from **ChefLab**.

---

## Documentation Index

| Guide | What You Will Learn |
| --- | --- |
| [**Quick Start Tutorial**](Quick-Start-Tutorial.md) | Set up your profile and macro targets, log your first meal, scan a Colombian/international barcode, track water & sodium, and interpret the Target Weight Projection chart. |
| [**FormLab Sync Guide**](FormLab-Sync-Guide.md) | Import workouts exported from **FormLab** using the `schemaVersion: 1` JSON contract, one-tap `macrolab://sync?payload=...` deep links, clipboard paste, and optional Android Health Connect sync. |

---

## Companion Ecosystem

- **FormLab → MacroLab (`macrolab://sync?payload=...`):** Syncs workout sessions, estimated calories burned, lifting volume, and readiness score directly into your daily calorie budget.
- **ChefLab → MacroLab (`macrolab://add-food?...`):** Sends recipe nutrition straight into MacroLab's prefilled food logging form under the **Complete Meals** (`Comidas completas`) category.

---

## Useful Links

- [Repository README](../../README.md)
- [Releases](https://github.com/zono-capensis/MacroLab/releases)
- [Issue Tracker](https://github.com/zono-capensis/MacroLab/issues)
