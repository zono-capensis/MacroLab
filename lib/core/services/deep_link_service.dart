import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Parsed nutritional payload received from ChefIA via a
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

/// Handles incoming `macrolab://add-food` deep links on cold start
/// (`getInitialLink`) and while running in the background (`uriLinkStream`),
/// safely parsing parameters and deduplicating repeated deliveries.
class DeepLinkService {
  DeepLinkService({
    this.appLinks,
    this.getInitialLinkOverride,
    this.uriLinkStreamOverride,
    DateTime Function()? nowProvider,
  }) : _now = nowProvider ?? DateTime.now;

  static const String scheme = 'macrolab';
  static const String addFoodHost = 'add-food';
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

  static Map<String, String> _safeQueryParameters(Uri uri) {
    try {
      return uri.queryParameters;
    } catch (_) {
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
    } catch (_) {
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
    void Function(DeepLinkFoodPayload payload) onAddFood,
  ) async {
    if (_started) {
      return;
    }
    _started = true;

    // 1. Subscribe to warm/background incoming links first so none are missed.
    try {
      final Stream<Uri> stream =
          uriLinkStreamOverride ?? _resolveAppLinks().uriLinkStream;
      _subscription = stream.listen(
        (Uri uri) => _handleIncomingUri(uri, onAddFood),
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
        _handleIncomingUri(initialUri, onAddFood);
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
    Uri uri,
    void Function(DeepLinkFoodPayload payload) onAddFood,
  ) {
    final DeepLinkFoodPayload? payload = parseAddFoodUri(uri);
    if (payload == null) {
      return;
    }

    final DateTime now = _now();
    if (_lastHandledUri == payload.sourceUri &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!) < _duplicateWindow) {
      return;
    }

    _lastHandledUri = payload.sourceUri;
    _lastHandledAt = now;
    onAddFood(payload);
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

/// Holds a pending ChefIA deep-link payload until the router is ready
/// (e.g. after onboarding completes) and is cleared immediately once opened.
final StateProvider<DeepLinkFoodPayload?> pendingDeepLinkFoodProvider =
    StateProvider<DeepLinkFoodPayload?>((Ref ref) => null);
