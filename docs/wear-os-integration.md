# MacroLab Wear OS Companion & Quick-Action Integration

MacroLab exposes a lightweight, offline-first bridge designed for Android home screen widgets, launcher app shortcuts, and **Wear OS 4+** smartwatches (such as the **Galaxy Watch 7**).

## 1. Quick-Log Deep Link Contract (`macrolab://quick-log`)

Registered in `android/app/src/main/AndroidManifest.xml` and parsed by `DeepLinkService.parseQuickLogUri(Uri)`:

| Action | URI Example | Behavior |
| --- | --- | --- |
| **Add +250 ml water** | `macrolab://quick-log?action=water&ml=250&source=widget` | Immediately logs `250 ml` in `WaterLogDao`, syncs home widget & Health Connect, and opens Dashboard |
| **Add +500 ml water** | `macrolab://quick-log?action=water&ml=500&source=shortcut` | Immediately logs `500 ml` in `WaterLogDao` and updates daily totals |
| **Open Quick Add Calories** | `macrolab://quick-log?action=calories&source=widget` | Navigates to Dashboard and opens `QuickAddMacrosSheet` |
| **Prefilled / Auto-Save Quick Calories** | `macrolab://quick-log?action=calories&meal=snack&calories=220&protein=20&title=Shake&autoSave=true&source=wearos` | Prefills (or immediately logs when `autoSave=true`) a standalone Quick Add macro entry |

### ADB Verification

```bash
adb shell am start -a android.intent.action.VIEW \
  -d "macrolab://quick-log?action=water&ml=250&source=widget" \
  com.zonocapensis.macrolab

adb shell am start -a android.intent.action.VIEW \
  -d "macrolab://quick-log?action=calories&meal=snack&calories=200&source=widget" \
  com.zonocapensis.macrolab
```

## 2. Wear OS MethodChannel & Wearable Data Layer Contract

MacroLab registers `MethodChannel("com.zonocapensis.macrolab/wear_os")` in `MainActivity.kt` and `lib/core/services/wear_os_bridge_service.dart`:

### Outbound: Phone → Watch (`/macrolab/daily_summary`)
Triggered automatically whenever today's dashboard or hydration totals update:
- Method: `syncDailySummary(Map<String, Object>)`
- Persisted locally in Android `SharedPreferences` (`macrolab_wear_os_bridge` → `daily_summary_json`) and broadcast via local intent `com.zonocapensis.macrolab.WEAR_SUMMARY_UPDATED` so an optional Wear OS `WearableListenerService` / `DataClient` companion module can push `PutDataMapRequest.create("/macrolab/daily_summary")` without requiring Google Play Services on FOSS/Linux desktop builds.

```json
{
  "dateIso": "2026-12-23",
  "caloriesRemaining": 640,
  "caloriesConsumed": 1560,
  "caloriesGoal": 2200,
  "proteinConsumedGrams": 124,
  "proteinGoalGrams": 160,
  "waterConsumedMl": 1750,
  "waterGoalMl": 2800,
  "updatedAtIso": "2026-12-23T15:00:00.000"
}
```

### Inbound: Watch → Phone (`/macrolab/quick_action`)
When a watch Tile or Complication sends a message to `/macrolab/quick_action`, the companion receiver calls `MainActivity.dispatchWearAction(payload)` which invokes `onWearAction` on `com.zonocapensis.macrolab/wear_os`:

```json
{ "action": "water", "amountMl": 250 }
```

```json
{
  "action": "quick_calories",
  "calories": 250,
  "protein": 25,
  "mealType": "snack",
  "title": "Whey Shake",
  "autoSave": true
}
```

`WearOsBridgeService.parseWearActionMap` converts both into a unified `DeepLinkQuickLogPayload(source: 'wearos')` and routes it straight into Drift DAOs.
