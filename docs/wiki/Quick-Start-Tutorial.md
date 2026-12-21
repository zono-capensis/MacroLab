# Quick Start Tutorial

This walkthrough covers your first 5 minutes with **MacroLab**: setting up your metabolic goals, logging meals, scanning your first barcode, tracking hydration & sodium, and reading your weight projection chart.

---

## 1. Configure Your Goals & Meals

When you open MacroLab for the first time, the **Onboarding** screen calculates your daily energy and macronutrient targets locally using the **Mifflin-St Jeor** formula:

1. Enter your **Sex**, **Age**, **Height (cm)**, **Current Weight (kg)**, and **Target Weight (kg)**.
2. Choose your **Activity Level** (`Sedentary` to `Very Active`).
3. Select your **Goal**:
   - **Lose Weight:** `TDEE − 500 kcal` with `2.0 g/kg` protein and safe calorie floors.
   - **Body Recomposition:** `TDEE × 0.88` (moderate 12% deficit) with `2.2 g/kg` protein to support lean mass while losing fat.
   - **Maintain Weight:** `TDEE` with `1.8 g/kg` protein.
   - **Gain Muscle:** `TDEE + 300 kcal` with `1.8 g/kg` protein.
4. Review the live BMR, TDEE, and macro preview, then tap **Save and continue**.

### Logging Your First Meal
- On the **Dashboard**, tap the **`+`** button on any meal card (**Breakfast**, **Lunch**, **Dinner**, or **Snack**).
- Use the search bar or switch across **Recent**, **Frequent**, **My Foods**, and **My Meals** tabs:
  - Tap the **`+`** button on a row to log **1 default serving** in a single tap (with an instant **Undo** SnackBar).
  - Tap the food row itself to open the live **Portion Selector**, switch units or **Raw / Cooked** state, and expand **View full nutrition facts** to inspect the scaled official Nutrition Facts label (`% Daily Value`).
- Need to log a restaurant meal quickly? Tap the **`⋮`** menu on any meal card and choose **Quick Add macros**, or use **Copy from yesterday** to repeat routine meals in one tap.

> **Tip:** Want different calories on lifting days vs. rest days? Open **Settings → Calorie & Carb Cycling** to pick your training weekdays and add an automatic calorie/carb bonus.

---

## 2. Scan Your First Barcode

MacroLab uses a **cascading hybrid barcode lookup** optimized for Colombia and international products:

1. Open the **Diary / Food Search** screen and tap the **Barcode Scanner** icon (`QR/barcode`) in the top bar (on Linux desktop, a manual barcode input screen opens automatically).
2. Point your camera at any **EAN-13 / UPC** barcode (for example, a Colombian `770...` product).
3. MacroLab resolves the product in priority order:
   1. **Local SQLite Catalog (`0 ms`, offline):** Checks the 146 pre-seeded foods (including 48 common Colombian commercial products) and any previously scanned items.
   2. **Open Food Facts Colombia (`co.openfoodfacts.org`) → World:** Automatically converts `kJ → kcal` and `g → mg` sodium.
   3. **USDA FoodData Central (Branded Foods):** Covers imported supplements, whey proteins, and specialty items.
4. Any product resolved online is **cached automatically in Drift SQLite** so future scans work 100% offline.
5. If a brand-new product is not found anywhere, MacroLab opens **Create Custom Food** with the barcode prefilled — tap **Scan nutrition label (Offline)** to autofill macros directly from a photo of the package using on-device Google ML Kit OCR.

---

## 3. Track Hydration & Sodium

MacroLab tracks hydration and key micronutrients right alongside your macros:

- **Water Intake:** Your daily target defaults to `35 ml/kg` of body weight. Use the **Hydration** card on the **Dashboard** to log **`+250 ml`**, **`+500 ml`**, or a custom volume in one tap.
- **Sodium & Micronutrients:** Inside the top **Calories & Macros** hero card, tap **Micronutrients** to expand the daily breakdown:
  - Monitor **Sodium (`mg`)** against your daily ceiling (default `2,300 mg`; turns coral red if exceeded).
  - Review daily **Fiber**, **Sugars**, and **Saturated Fat**.
- **Offline Reminders:** Enable daily meal, hydration, and weekly weigh-in notifications in **Settings → Reminders & Notifications** (100% local, no cloud push required).

---

## 4. Read the Target Weight Projection Chart

Open the **Progress** tab and tap **`+ Log weight`** regularly (e.g., 2–3 times per week under consistent morning conditions):

1. **Weight Summary Card:** Shows Starting Weight, Current Weight, Target Weight, total change, and progress bar.
2. **Target Weight Projection Card (`fl_chart`):**
   - **Solid Primary Line:** Your recent recorded weight history.
   - **Horizontal Dashed Green Line:** Your `targetWeightKg`.
   - **Dotted Amber Projected Curve:** Extends from today to the estimated arrival date where your trajectory intercepts `targetWeightKg`, displaying your weekly pace (`kg/wk`), estimated date, and **weeks remaining**.
   - **Smart Fallback:** If you have fewer than 2 weigh-ins logged, MacroLab estimates your pace from your logged calorie balance vs. Mifflin-St Jeor TDEE once at least 3 days of food are recorded.
   - **What-If Simulator (`-200` / `0` / `+200`):** Tap any delta segment to preview live how adjusting daily intake by `±200 kcal/day` shifts your projected target date.
3. **Adaptive Coaching & Pattern Insights:** When your 14-day logging adherence reaches `≥80%` and your real scale trend diverges from your goal, MacroLab suggests a safe `-150` to `+150 kcal/day` adjustment you can apply or dismiss in one tap.

---

← Back to [Wiki Home](Home.md) · Next: [FormLab Sync Guide](FormLab-Sync-Guide.md) →
