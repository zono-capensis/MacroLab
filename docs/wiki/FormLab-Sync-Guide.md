# FormLab Sync Guide

**MacroLab** integrates natively with **FormLab** so your training sessions, estimated energy expenditure, lifting volume, and readiness score flow directly into your daily nutrition dashboard — completely offline, with optional write-through to Android **Health Connect**.

---

## 1. Supported JSON Contract (`schemaVersion: 1`)

FormLab exports workout summaries using the following JSON schema:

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

### Field Reference

| Field | Type | Required | Validation & Defaults |
| --- | --- | --- | --- |
| `source` | `String` | Optional | Must be `"formlab"` (case-insensitive) when present. Defaults to `"formlab"` for backwards compatibility. |
| `schemaVersion` | `int` | Optional | Must be `1` when present. Defaults to `1` for backwards compatibility. |
| `fecha` | `String` | **Required** | Strict local ISO-8601 date (`YYYY-MM-DD`). |
| `tipoEntreno` | `String` | Optional | Workout modality (e.g., `fuerza`, `hipertrofia`, `cardio`, `hiit`). Defaults to `"fuerza"`. |
| `duracionMinutos` | `int` | Optional | Duration in minutes (`>= 0`). Defaults to `0`. |
| `volumenKg` | `double` | Optional | Total lifted volume in kg (`>= 0`). Omitted if unavailable. |
| `caloriasEstimadas` | `double` | **Required** | Estimated calories burned (`>= 0`; accepts `.` or `,` decimal separators). |
| `readinessScore` | `int` | Optional | Readiness score clamped to `0–100`. Displayed as a discrete badge on the day's summary. |

> **Duplicate Protection:** MacroLab computes a deterministic fingerprint from `fecha`, `tipoEntreno`, `duracionMinutos`, `volumenKg`, `caloriasEstimadas`, and `readinessScore`. Re-importing the exact same session is detected and skipped automatically, while distinct sessions on the same day (e.g., morning cardio + evening strength) are both preserved.

---

## 2. Importing via Deep Link (`macrolab://sync?payload=...`)

FormLab can send a workout straight into MacroLab in one tap using Android's custom URI scheme `macrolab://sync?payload=...`. MacroLab listens to both cold starts (`getInitialLink`) and background resumes (`uriLinkStream`) via `app_links` and the GoRouter `/sync` route.

`payload` accepts **either**:
1. **URL-encoded JSON** (recommended for quick debugging), or
2. **Base64URL-encoded JSON** (recommended for compact, encoding-safe transport).

### Test via `adb` (URL-encoded JSON)

```bash
adb shell am start -a android.intent.action.VIEW \
  -d "macrolab://sync?payload=%7B%22source%22%3A%22formlab%22%2C%22schemaVersion%22%3A1%2C%22fecha%22%3A%222026-12-19%22%2C%22tipoEntreno%22%3A%22fuerza%22%2C%22duracionMinutos%22%3A55%2C%22volumenKg%22%3A4200%2C%22caloriasEstimadas%22%3A350%2C%22readinessScore%22%3A82%7D" \
  com.zonocapensis.macrolab
```

### Test via `adb` (Base64URL JSON)

```bash
PAYLOAD=$(printf '{"source":"formlab","schemaVersion":1,"fecha":"2026-12-19","tipoEntreno":"fuerza","duracionMinutos":55,"volumenKg":4200,"caloriasEstimadas":350,"readinessScore":82}' | base64 -w0 | tr '+/' '-_' | tr -d '=')
adb shell am start -a android.intent.action.VIEW \
  -d "macrolab://sync?payload=${PAYLOAD}" \
  com.zonocapensis.macrolab
```

When received, MacroLab validates the JSON, persists the workout into SQLite (`WorkoutLogs`), switches the dashboard date to `fecha`, and updates your daily calorie budget immediately.

---

## 3. Importing via Clipboard or Manual JSON

If you prefer manual export/import (or are testing on Linux desktop):

1. Export/copy the workout JSON in **FormLab**.
2. In **MacroLab**, tap the **dumbbell icon** in the **Dashboard** top bar — or navigate to **Settings → Ecosystem & Privacy → Import FormLab workout**.
3. Tap **Paste from clipboard** (or paste the JSON directly into the text field).
4. Review the live preview card showing the parsed date, workout type, calories, duration, lifted volume, and **Readiness** badge.
5. Tap **Import workout**. MacroLab automatically switches to the workout's date so you can inspect the updated budget right away.

> **Batch Import:** You can also paste a JSON array `[{...}, {...}]` to import multiple FormLab sessions at once.

---

## 4. How Workouts Affect Your Daily Calorie Budget

Because estimated workout expenditure can overestimate real net burn, MacroLab adjusts your daily calorie budget according to your active **Fitness Goal**:

| Active Goal | Eat-Back Factor | Example (`350 kcal` FormLab Burn) | Why |
| --- | :---: | :---: | --- |
| **Lose Weight / Body Recomposition** | **50%** | `+175 kcal` added to daily budget | Supports post-workout recovery while protecting your fat-loss / recomposition deficit. |
| **Maintain Weight** | **75%** | `+263 kcal` added to daily budget | Preserves weight stability while buffering estimation variance. |
| **Gain Muscle** | **100%** | `+350 kcal` added to daily budget | Protects your lean-mass surplus on high-output training days. |

On days with an imported FormLab workout:
- The hero **Calories & Macros** card displays **Adjusted budget**, the total **Training burn**, a goal-specific explanation, and a discrete **`Readiness`** pill badge (green `≥75`, amber `50–74`, coral `<50`).
- A compact **FormLab Training** card appears on the Dashboard listing each session's modality, duration, lifted volume, calories, readiness badge, and a delete action.
- If **Health Connect Sync** is enabled in **Settings** on Android, MacroLab also optionally writes the imported session to Health Connect (`WORKOUT`).

---

← Back to [Wiki Home](Home.md) · Previous: [Quick Start Tutorial](Quick-Start-Tutorial.md)
