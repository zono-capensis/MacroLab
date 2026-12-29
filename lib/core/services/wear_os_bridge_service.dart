import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/services/deep_link_service.dart';
import 'package:macrolab/core/utils/app_logger.dart';

/// Compact daily summary payload published to the native Android Wear OS
/// bridge (`com.zonocapensis.macrolab/wear_os`) for Wearable Data Layer
/// synchronization (`/macrolab/daily_summary`).
@immutable
class WearDailySummaryPayload {
  const WearDailySummaryPayload({
    required this.dateIso,
    required this.caloriesRemaining,
    required this.caloriesConsumed,
    required this.caloriesGoal,
    required this.proteinConsumedGrams,
    required this.proteinGoalGrams,
    required this.waterConsumedMl,
    required this.waterGoalMl,
    required this.updatedAtIso,
  });

  final String dateIso;
  final int caloriesRemaining;
  final int caloriesConsumed;
  final int caloriesGoal;
  final int proteinConsumedGrams;
  final int proteinGoalGrams;
  final int waterConsumedMl;
  final int waterGoalMl;
  final String updatedAtIso;

  Map<String, Object> toMap() {
    return <String, Object>{
      'dateIso': dateIso,
      'caloriesRemaining': caloriesRemaining,
      'caloriesConsumed': caloriesConsumed,
      'caloriesGoal': caloriesGoal,
      'proteinConsumedGrams': proteinConsumedGrams,
      'proteinGoalGrams': proteinGoalGrams,
      'waterConsumedMl': waterConsumedMl,
      'waterGoalMl': waterGoalMl,
      'updatedAtIso': updatedAtIso,
    };
  }
}

/// MethodChannel bridge between MacroLab Flutter and the Android Wear OS
/// companion layer (Galaxy Watch 7 / Wear OS 4+ Wearable Data Layer).
///
/// Channel contract (`com.zonocapensis.macrolab/wear_os`):
/// - Dart → Android:
///   - `syncDailySummary(Map)` → stores & broadcasts `/macrolab/daily_summary`
///   - `getBridgeStatus()` → returns `{ available: bool, channel: String, dataPath: String }`
/// - Android → Dart:
///   - `onWearAction(Map)` → forwards `/macrolab/quick_action` watch events
///     (`water` or `quick_calories`) into [DeepLinkQuickLogPayload].
class WearOsBridgeService {
  WearOsBridgeService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.zonocapensis.macrolab/wear_os';
  static const String summaryDataPath = '/macrolab/daily_summary';
  static const String quickActionMessagePath = '/macrolab/quick_action';

  final MethodChannel _channel;
  bool _listening = false;

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  /// Publishes the latest daily calories, protein, and water totals to the
  /// native Android Wear OS bridge. Safely no-ops on Linux/Desktop or tests.
  Future<bool> syncDailySummary(WearDailySummaryPayload payload) async {
    if (!isSupported) {
      return false;
    }
    try {
      await _channel.invokeMethod<void>('syncDailySummary', payload.toMap());
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e, st) {
      AppLogger.error(
        'WearOsBridgeService',
        e,
        st,
        'Platform error syncing daily summary to Wear OS',
      );
      return false;
    } catch (e, st) {
      AppLogger.error(
        'WearOsBridgeService',
        e,
        st,
        'Unexpected error syncing daily summary to Wear OS',
      );
      return false;
    }
  }

  /// Registers the inbound handler for quick actions emitted from a paired
  /// Wear OS watch (`onWearAction`).
  void startListening(
    void Function(DeepLinkQuickLogPayload payload) onQuickLog,
  ) {
    if (_listening || !isSupported) {
      return;
    }
    _listening = true;
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'onWearAction' && call.arguments is Map) {
        final Map<Object?, Object?> rawMap =
            call.arguments as Map<Object?, Object?>;
        final DeepLinkQuickLogPayload? payload = parseWearActionMap(rawMap);
        if (payload != null) {
          onQuickLog(payload);
        }
      }
    });
  }

  /// Pure parser converting an incoming Wear OS `onWearAction` map into a
  /// unified [DeepLinkQuickLogPayload] (`source: 'wearos'`).
  static DeepLinkQuickLogPayload? parseWearActionMap(
    Map<Object?, Object?> raw,
  ) {
    final String action = (raw['action']?.toString() ?? '').trim().toLowerCase();
    if (action == 'water' || action == 'hydration') {
      final Object? rawMl = raw['amountMl'] ?? raw['ml'];
      final int? parsedMl = rawMl is num
          ? rawMl.round()
          : int.tryParse(rawMl?.toString() ?? '');
      final int ml = (parsedMl != null && parsedMl > 0)
          ? parsedMl.clamp(1, 5000)
          : 250;
      return DeepLinkQuickLogPayload(
        type: QuickLogActionType.addWater,
        waterMl: ml,
        source: 'wearos',
        isInternalNativeChannel: true,
      );
    }

    if (action == 'quick_calories' || action == 'calories') {
      double? readNum(Object? value) {
        if (value is num && value.isFinite && value >= 0) {
          return value.toDouble();
        }
        final double? parsed =
            double.tryParse((value?.toString() ?? '').replaceAll(',', '.'));
        return (parsed != null && parsed.isFinite && parsed >= 0)
            ? parsed
            : null;
      }

      final double? calories = readNum(raw['calories'] ?? raw['kcal']);
      final double? protein = readNum(raw['protein']);
      final double? carbs = readNum(raw['carbs']);
      final double? fats = readNum(raw['fats'] ?? raw['fat']);
      final String title = (raw['title']?.toString() ?? '').trim();
      final String meal = (raw['mealType']?.toString() ?? '').trim().toLowerCase();

      return DeepLinkQuickLogPayload(
        type: QuickLogActionType.quickCalories,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fats: fats,
        title: title.isNotEmpty ? title : null,
        mealType: const <String>{'breakfast', 'lunch', 'dinner', 'snack'}
                .contains(meal)
            ? meal
            : null,
        autoSave: raw['autoSave'] == true ||
            (calories != null && calories > 0 && raw['autoSave'] != false),
        source: 'wearos',
        isInternalNativeChannel: true,
      );
    }

    return null;
  }
}

final Provider<WearOsBridgeService> wearOsBridgeServiceProvider =
    Provider<WearOsBridgeService>((Ref ref) => WearOsBridgeService());
