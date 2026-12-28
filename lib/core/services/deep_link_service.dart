import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';

/// Parsed nutritional payload received from ChefLab via a
/// `macrolab://add-food?...` deep link.
class DeepLinkFoodPayload {
  const DeepLinkFoodPayload({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.serving,
    this.weight,
    this.category = DeepLinkService.defaultFoodCategory,
    this.sourceUri = '',
  });

  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final String serving;
  final double? weight;
  final String category;
  final String sourceUri;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is DeepLinkFoodPayload &&
            other.name == name &&
            other.calories == calories &&
            other.protein == protein &&
            other.carbs == carbs &&
            other.fat == fat &&
            other.serving == serving &&
            other.weight == weight &&
            other.category == category &&
            other.sourceUri == sourceUri);
  }

  @override
  int get hashCode => Object.hash(
        name,
        calories,
        protein,
        carbs,
        fat,
        serving,
        weight,
        category,
        sourceUri,
      );
}

/// Action type carried by a `macrolab://quick-log?...` deep link, home widget
/// button, launcher shortcut, or Wear OS watch tile.
enum QuickLogActionType {
  addWater,
  quickCalories,
}

/// Parsed payload received from `macrolab://quick-log?...` or Wear OS companion
/// actions (`+250 ml`, `+500 ml`, or Quick Add calories).
class DeepLinkQuickLogPayload {
  const DeepLinkQuickLogPayload({
    required this.type,
    this.waterMl,
    this.calories,
    this.protein,
    this.carbs,
    this.fats,
    this.title,
    this.mealType,
    this.autoSave = false,
    this.source = 'deeplink',
    this.sourceUri = '',
  });

  final QuickLogActionType type;
  final int? waterMl;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fats;
  final String? title;
  final String? mealType;
  final bool autoSave;
  final String source;
  final String sourceUri;

  /// Only locally initiated OS surfaces (home widget, launcher shortcuts,
  /// paired Wear OS watch) are trusted for immediate logging with Undo.
  /// Arbitrary external `deeplink` URIs always require explicit user consent.
  bool get isTrustedLocalSource =>
      source == 'widget' || source == 'shortcut' || source == 'wearos';

  /// Effective auto-save flag: external untrusted deep links can never bypass
  /// user confirmation or the prefilled review sheet.
  bool get allowImmediateAutoSave => autoSave && isTrustedLocalSource;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is DeepLinkQuickLogPayload &&
            other.type == type &&
            other.waterMl == waterMl &&
            other.calories == calories &&
            other.protein == protein &&
            other.carbs == carbs &&
            other.fats == fats &&
            other.title == title &&
            other.mealType == mealType &&
            other.autoSave == autoSave &&
            other.source == source &&
            other.sourceUri == sourceUri);
  }

  @override
  int get hashCode => Object.hash(
        type,
        waterMl,
        calories,
        protein,
        carbs,
        fats,
        title,
        mealType,
        autoSave,
        source,
        sourceUri,
      );
}

/// Handles incoming `macrolab://add-food`, `macrolab://sync`, and
/// `macrolab://quick-log` deep links on cold start (`getInitialLink`) and while
/// running in the background (`uriLinkStream`), safely parsing parameters and
/// deduplicating repeated deliveries.
class DeepLinkService {
  DeepLinkService({
    this.appLinks,
    this.getInitialLinkOverride,
    this.uriLinkStreamOverride,
    DateTime Function()? nowProvider,
  }) : _now = nowProvider ?? DateTime.now;

  static const String scheme = 'macrolab';
  static const String addFoodHost = 'add-food';
  static const String syncHost = 'sync';
  static const String quickLogHost = 'quick-log';
  static const String defaultFoodCategory = 'complete_meals';
  static const Duration _duplicateWindow = Duration(seconds: 2);

  AppLinks? appLinks;
  final Future<Uri?> Function()? getInitialLinkOverride;
  final Stream<Uri>? uriLinkStreamOverride;
  final DateTime Function() _now;

  StreamSubscription<Uri>? _subscription;
  bool _started = false;
  bool _initialLinkChecked = false;
  String? _lastHandledUri;
  DateTime? _lastHandledAt;

  /// Parses a `macrolab://add-food?...` [uri] safely without ever throwing.
  /// Returns `null` when [uri] does not match the expected scheme/host.
  static DeepLinkFoodPayload? parseAddFoodUri(Uri uri) {
    if (uri.scheme.toLowerCase() != scheme) {
      return null;
    }

    final String normalizedHost = uri.host.toLowerCase();
    final String normalizedPath = uri.path.toLowerCase();
    final bool isAddFood = normalizedHost == addFoodHost ||
        (normalizedHost.isEmpty && normalizedPath == '/$addFoodHost');
    if (!isAddFood) {
      return null;
    }

    final Map<String, String> params = _safeQueryParameters(uri);

    final String name = _safeDecodeText(params['name']);
    final double calories = _parseNonNegativeDouble(params['calories']) ?? 0.0;
    final double protein = _parseNonNegativeDouble(params['protein']) ?? 0.0;
    final double carbs = _parseNonNegativeDouble(params['carbs']) ?? 0.0;
    final double fat = _parseNonNegativeDouble(params['fat']) ?? 0.0;
    final String rawServing = _safeDecodeText(params['serving']);
    final double? parsedWeight = _parsePositiveDouble(params['weight']);

    final String serving = rawServing.isNotEmpty
        ? rawServing
        : (parsedWeight != null ? '${_formatGrams(parsedWeight)} g' : '100 g');

    return DeepLinkFoodPayload(
      name: name,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      serving: serving,
      weight: parsedWeight,
      category: defaultFoodCategory,
      sourceUri: uri.toString(),
    );
  }

  /// Parses a FormLab sync deep link (`macrolab://sync?payload=...`) where
  /// `payload` may be URL-encoded JSON or Base64 / Base64URL-encoded JSON.
  /// Returns `null` when [uri] does not match or the payload is invalid.
  static FormLabWorkoutSummary? parseFormLabSyncUri(Uri uri) {
    if (uri.scheme.toLowerCase() != scheme) {
      return null;
    }

    final String normalizedHost = uri.host.toLowerCase();
    final String normalizedPath = uri.path.toLowerCase();
    final bool isSync = normalizedHost == syncHost ||
        (normalizedHost.isEmpty && normalizedPath == '/$syncHost');
    if (!isSync) {
      return null;
    }

    final Map<String, String> params = _safeQueryParameters(uri);
    final String rawPayload = _safeDecodeText(params['payload']);
    if (rawPayload.isEmpty) {
      return null;
    }

    // 1. Direct JSON object string (URL-encoded in query parameter).
    try {
      return FormLabWorkoutSummary.parseJsonString(rawPayload);
    } on FormLabFormatException {
      // 2. Fallback: Base64 / Base64URL encoded JSON string.
      try {
        final String normalizedBase64 = base64Url.normalize(
          rawPayload.replaceAll(' ', '+'),
        );
        final String decodedJson = utf8.decode(base64Url.decode(normalizedBase64));
        return FormLabWorkoutSummary.parseJsonString(decodedJson);
      } catch (e, st) {
        AppLogger.error(
          'DeepLinkService',
          e,
          st,
          'Invalid FormLab sync deep-link payload',
        );
        return null;
      }
    }
  }

  /// Parses a quick-log deep link (`macrolab://quick-log?...`) triggered from
  /// the Android home screen widget, launcher shortcuts, or Wear OS companion.
  ///
  /// Supported shapes:
  /// - `macrolab://quick-log?action=water&ml=250` (or `?water=500`)
  /// - `macrolab://quick-log?action=calories&meal=snack&calories=220&protein=20`
  /// - `macrolab://quick-log` (opens Quick Add calories dialog)
  static DeepLinkQuickLogPayload? parseQuickLogUri(Uri uri) {
    if (uri.scheme.toLowerCase() != scheme) {
      return null;
    }

    final String normalizedHost = uri.host.toLowerCase();
    final String normalizedPath = uri.path.toLowerCase();
    final bool isQuickLog = normalizedHost == quickLogHost ||
        (normalizedHost.isEmpty && normalizedPath == '/$quickLogHost');
    if (!isQuickLog) {
      return null;
    }

    final Map<String, String> params = _safeQueryParameters(uri);
    final String action = (params['action'] ?? params['type'] ?? '')
        .trim()
        .toLowerCase();
    final String rawSource = _safeDecodeText(params['source']);
    final String source = rawSource.isNotEmpty ? rawSource : 'deeplink';

    final double? waterParam = _parsePositiveDouble(
      params['ml'] ?? params['water'] ?? params['amountMl'],
    );

    if (action == 'water' ||
        action == 'hydration' ||
        (action.isEmpty && waterParam != null)) {
      final int ml = (waterParam ?? 250.0).round().clamp(1, 5000);
      return DeepLinkQuickLogPayload(
        type: QuickLogActionType.addWater,
        waterMl: ml,
        source: source,
        sourceUri: uri.toString(),
      );
    }

    final double? calories = _parseNonNegativeDouble(
      params['calories'] ?? params['kcal'],
    );
    final double? protein = _parseNonNegativeDouble(params['protein']);
    final double? carbs = _parseNonNegativeDouble(params['carbs']);
    final double? fats = _parseNonNegativeDouble(
      params['fat'] ?? params['fats'],
    );
    final String title = _safeDecodeText(params['title'] ?? params['name']);
    final String rawMeal = _safeDecodeText(params['meal'] ?? params['mealType'])
        .toLowerCase();
    final String? mealType =
        const <String>{'breakfast', 'lunch', 'dinner', 'snack'}
                .contains(rawMeal)
            ? rawMeal
            : null;
    final bool autoSave =
        (params['autoSave'] ?? params['autosave'] ?? '').toLowerCase() ==
            'true';

    return DeepLinkQuickLogPayload(
      type: QuickLogActionType.quickCalories,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fats: fats,
      title: title.isNotEmpty ? title : null,
      mealType: mealType,
      autoSave: autoSave,
      source: source,
      sourceUri: uri.toString(),
    );
  }

  static Map<String, String> _safeQueryParameters(Uri uri) {
    try {
      return uri.queryParameters;
    } catch (e, st) {
      AppLogger.warning(
        'DeepLinkService',
        'Fallback query parsing triggered for malformed URI query',
        error: e,
      );
      AppLogger.error('DeepLinkService', e, st);
      final Map<String, String> fallback = <String, String>{};
      for (final String pair in uri.query.split('&')) {
        if (pair.isEmpty) {
          continue;
        }
        final int idx = pair.indexOf('=');
        if (idx <= 0) {
          continue;
        }
        final String key = _safeDecodeText(pair.substring(0, idx));
        final String value = _safeDecodeText(pair.substring(idx + 1));
        if (key.isNotEmpty) {
          fallback[key] = value;
        }
      }
      return fallback;
    }
  }

  static String _safeDecodeText(String? raw) {
    if (raw == null) {
      return '';
    }
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    try {
      if (trimmed.contains('%')) {
        return Uri.decodeComponent(trimmed).trim();
      }
    } catch (e, st) {
      AppLogger.error(
        'DeepLinkService',
        e,
        st,
        'Malformed percent-encoding in deep link parameter',
      );
      // Keep original text when percent-encoding is malformed.
    }
    return trimmed;
  }

  static double? _parseNonNegativeDouble(String? raw) {
    final double? parsed = _parseFlexibleDouble(raw);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed < 0) {
      return null;
    }
    return parsed;
  }

  static double? _parsePositiveDouble(String? raw) {
    final double? parsed = _parseFlexibleDouble(raw);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed <= 0) {
      return null;
    }
    return parsed;
  }

  static double? _parseFlexibleDouble(String? raw) {
    if (raw == null) {
      return null;
    }
    final String cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) {
      return null;
    }
    final double? direct = double.tryParse(cleaned);
    if (direct != null) {
      return direct;
    }
    final RegExpMatch? match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(cleaned);
    if (match == null) {
      return null;
    }
    return double.tryParse(match.group(0)!);
  }

  static String _formatGrams(double grams) {
    if (grams == grams.roundToDouble()) {
      return grams.round().toString();
    }
    return grams.toStringAsFixed(1);
  }

  AppLinks _resolveAppLinks() {
    return appLinks ??= AppLinks();
  }

  /// Begins listening to both cold-start and warm/background deep links.
  /// Safe to call multiple times; duplicate starts and duplicate initial URIs
  /// are automatically ignored.
  Future<void> start(
    void Function(DeepLinkFoodPayload payload) onAddFood, {
    void Function(FormLabWorkoutSummary summary)? onFormLabSync,
    void Function(DeepLinkQuickLogPayload payload)? onQuickLog,
  }) async {
    if (_started) {
      return;
    }
    _started = true;

    // 1. Subscribe to warm/background incoming links first so none are missed.
    try {
      final Stream<Uri> stream =
          uriLinkStreamOverride ?? _resolveAppLinks().uriLinkStream;
      _subscription = stream.listen(
        (Uri uri) => _handleIncomingUri(
          uri,
          onAddFood: onAddFood,
          onFormLabSync: onFormLabSync,
          onQuickLog: onQuickLog,
        ),
        onError: (Object error) {
          debugPrint('DeepLinkService stream error: $error');
        },
      );
    } on MissingPluginException {
      // Running in tests or unsupported environment.
      return;
    } on PlatformException catch (e) {
      debugPrint('DeepLinkService platform error: $e');
      return;
    } catch (e) {
      debugPrint('DeepLinkService init error: $e');
      return;
    }

    // 2. Check the cold-start initial link exactly once.
    if (_initialLinkChecked) {
      return;
    }
    _initialLinkChecked = true;

    try {
      final Uri? initialUri = getInitialLinkOverride != null
          ? await getInitialLinkOverride!()
          : await _resolveAppLinks().getInitialLink();
      if (initialUri != null) {
        _handleIncomingUri(
          initialUri,
          onAddFood: onAddFood,
          onFormLabSync: onFormLabSync,
          onQuickLog: onQuickLog,
        );
      }
    } on MissingPluginException {
      // Ignore in widget tests without platform channels.
    } on PlatformException catch (e) {
      debugPrint('DeepLinkService initial link error: $e');
    } catch (e) {
      debugPrint('DeepLinkService unexpected initial link error: $e');
    }
  }

  void _handleIncomingUri(
    Uri uri, {
    required void Function(DeepLinkFoodPayload payload) onAddFood,
    void Function(FormLabWorkoutSummary summary)? onFormLabSync,
    void Function(DeepLinkQuickLogPayload payload)? onQuickLog,
  }) {
    final String rawUri = uri.toString();
    final DateTime now = _now();
    if (_lastHandledUri == rawUri &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!) < _duplicateWindow) {
      return;
    }

    final DeepLinkFoodPayload? foodPayload = parseAddFoodUri(uri);
    if (foodPayload != null) {
      _lastHandledUri = rawUri;
      _lastHandledAt = now;
      onAddFood(foodPayload);
      return;
    }

    if (onFormLabSync != null) {
      final FormLabWorkoutSummary? workoutSummary = parseFormLabSyncUri(uri);
      if (workoutSummary != null) {
        _lastHandledUri = rawUri;
        _lastHandledAt = now;
        onFormLabSync(workoutSummary);
        return;
      }
    }

    if (onQuickLog != null) {
      final DeepLinkQuickLogPayload? quickLog = parseQuickLogUri(uri);
      if (quickLog != null) {
        _lastHandledUri = rawUri;
        _lastHandledAt = now;
        onQuickLog(quickLog);
      }
    }
  }

  /// Releases the underlying deep-link stream subscription.
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}

/// Singleton Riverpod provider for [DeepLinkService].
final Provider<DeepLinkService> deepLinkServiceProvider =
    Provider<DeepLinkService>((Ref ref) {
  final DeepLinkService service = DeepLinkService();
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});

/// Holds a pending ChefLab deep-link payload until the router is ready
/// (e.g. after onboarding completes) and is cleared immediately once opened.
final StateProvider<DeepLinkFoodPayload?> pendingDeepLinkFoodProvider =
    StateProvider<DeepLinkFoodPayload?>((Ref ref) => null);

/// Holds a pending FormLab workout deep-link payload (`macrolab://sync?payload=...`)
/// until it is imported and acknowledged on the dashboard.
final StateProvider<FormLabWorkoutSummary?> pendingFormLabSyncProvider =
    StateProvider<FormLabWorkoutSummary?>((Ref ref) => null);

/// Holds a pending quick-log payload (`macrolab://quick-log?...`, widget
/// buttons, launcher shortcuts, or Wear OS actions) until processed on the
/// dashboard.
final StateProvider<DeepLinkQuickLogPayload?> pendingQuickLogProvider =
    StateProvider<DeepLinkQuickLogPayload?>((Ref ref) => null);

/// Undoable feedback event emitted after a trusted quick action (widget,
/// shortcut, Wear OS) or confirmed external deep link persists a record.
@immutable
class DeepLinkUndoEvent {
  const DeepLinkUndoEvent.water({
    required this.logId,
    required this.waterMl,
  })  : kind = DeepLinkUndoKind.water,
        title = null,
        calories = null;

  const DeepLinkUndoEvent.quickCalories({
    required this.logId,
    required this.title,
    required this.calories,
  })  : kind = DeepLinkUndoKind.quickCalories,
        waterMl = null;

  final DeepLinkUndoKind kind;
  final int logId;
  final int? waterMl;
  final String? title;
  final double? calories;
}

enum DeepLinkUndoKind {
  water,
  quickCalories,
}

/// Emitted so `DashboardScreen` displays a localized SnackBar with an **Undo**
/// button that reverts the newly inserted record in Drift.
final StateProvider<DeepLinkUndoEvent?> pendingDeepLinkUndoProvider =
    StateProvider<DeepLinkUndoEvent?>((Ref ref) => null);
