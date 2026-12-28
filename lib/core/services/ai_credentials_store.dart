import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:macrolab/core/utils/app_logger.dart';

/// Supported Gemini multimodal models for optional BYOK meal photo recognition,
/// aligned with ChefLab's active Gemini 3.5 & 2.5 vision configuration.
enum GeminiModelOption {
  gemini35FlashLite('gemini-3.5-flash-lite', 'Gemini 3.5 Flash-Lite'),
  gemini35Flash('gemini-3.5-flash', 'Gemini 3.5 Flash'),
  gemini25Flash('gemini-2.5-flash', 'Gemini 2.5 Flash'),
  gemini25Pro('gemini-2.5-pro', 'Gemini 2.5 Pro');

  const GeminiModelOption(this.modelId, this.displayName);

  /// Default Gemini model ID matching ChefLab (`DEFAULT_GEMINI_MODEL`).
  static const String defaultModelId = 'gemini-3.5-flash-lite';

  final String modelId;
  final String displayName;

  static GeminiModelOption fromModelId(String? modelId) {
    return GeminiModelOption.values.firstWhere(
      (GeminiModelOption option) => option.modelId == modelId,
      orElse: () => GeminiModelOption.gemini35FlashLite,
    );
  }

  /// Ordered fallback chain attempted automatically when Gemini responds with
  /// HTTP `404` (model unavailable) or `503` (transient service overload).
  List<String> fallbackChain() {
    const List<String> defaults = <String>[
      'gemini-3.5-flash-lite',
      'gemini-3.5-flash',
      'gemini-2.5-flash',
      'gemini-2.5-flash-lite',
      'gemini-2.5-pro',
      'gemini-2.0-flash',
    ];
    final List<String> ordered = <String>[modelId];
    for (final String candidate in defaults) {
      if (!ordered.contains(candidate)) {
        ordered.add(candidate);
      }
    }
    return List<String>.unmodifiable(ordered);
  }
}

/// Abstract encrypted key-value storage contract for sensitive BYOK secrets.
abstract class SecureKeyStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Production [SecureKeyStore] backed by `flutter_secure_storage` (Android
/// Keystore / Linux libsecret / macOS Keychain), degrading safely when native
/// keyring services are unavailable in headless or test environments.
class FlutterSecureKeyStore implements SecureKeyStore {
  FlutterSecureKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e, st) {
      AppLogger.error(
        'FlutterSecureKeyStore',
        e,
        st,
        'Platform error reading secure storage key',
      );
      return null;
    } catch (e, st) {
      AppLogger.error(
        'FlutterSecureKeyStore',
        e,
        st,
        'Unexpected error reading secure storage key',
      );
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      // Ignore in unsupported test/headless environments.
    } on PlatformException {
      // Ignore when native keyring is locked/unavailable.
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on MissingPluginException {
      // Ignore in unsupported test/headless environments.
    } on PlatformException {
      // Ignore when native keyring is locked/unavailable.
    }
  }
}

/// Deterministic in-memory [SecureKeyStore] for unit and widget tests.
class InMemorySecureKeyStore implements SecureKeyStore {
  InMemorySecureKeyStore([Map<String, String>? initialValues])
      : _values = Map<String, String>.from(
          initialValues ?? const <String, String>{},
        );

  final Map<String, String> _values;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}

/// Immutable state for the locally stored BYOK Gemini API key.
@immutable
class AiCredentialsState {
  const AiCredentialsState({
    this.apiKey,
    this.isLoaded = false,
  });

  final String? apiKey;
  final bool isLoaded;

  bool get hasApiKey => apiKey != null && apiKey!.trim().isNotEmpty;

  /// Returns a masked preview like `AIza••••1234` for safe UI display.
  String get maskedPreview {
    final String trimmed = apiKey?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '';
    }
    if (trimmed.length <= 8) {
      return '••••••••';
    }
    return '${trimmed.substring(0, 4)}••••${trimmed.substring(trimmed.length - 4)}';
  }

  AiCredentialsState copyWith({
    String? Function()? apiKey,
    bool? isLoaded,
  }) {
    return AiCredentialsState(
      apiKey: apiKey != null ? apiKey() : this.apiKey,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AiCredentialsState &&
        other.apiKey == apiKey &&
        other.isLoaded == isLoaded;
  }

  @override
  int get hashCode => Object.hash(apiKey, isLoaded);
}

final Provider<SecureKeyStore> secureKeyStoreProvider =
    Provider<SecureKeyStore>((Ref ref) => FlutterSecureKeyStore());

/// Manages local encrypted persistence of the optional BYOK Gemini API key.
class AiCredentialsNotifier extends Notifier<AiCredentialsState> {
  static const String geminiApiKeyStorageKey = 'macrolab_gemini_api_key_v1';

  bool _hasLocalWrite = false;

  @override
  AiCredentialsState build() {
    _hasLocalWrite = false;
    unawaited(_hydrate());
    return const AiCredentialsState();
  }

  Future<void> _hydrate() async {
    final String? stored =
        await ref.read(secureKeyStoreProvider).read(geminiApiKeyStorageKey);
    if (!_hasLocalWrite) {
      final String? normalized =
          stored != null && stored.trim().isNotEmpty ? stored.trim() : null;
      state = AiCredentialsState(apiKey: normalized, isLoaded: true);
    }
  }

  Future<void> saveApiKey(String rawKey) async {
    _hasLocalWrite = true;
    final String trimmed = rawKey.trim();
    if (trimmed.isEmpty) {
      await clearApiKey();
      return;
    }
    state = AiCredentialsState(apiKey: trimmed, isLoaded: true);
    await ref
        .read(secureKeyStoreProvider)
        .write(geminiApiKeyStorageKey, trimmed);
  }

  Future<void> clearApiKey() async {
    _hasLocalWrite = true;
    state = const AiCredentialsState(apiKey: null, isLoaded: true);
    await ref.read(secureKeyStoreProvider).delete(geminiApiKeyStorageKey);
  }
}

final NotifierProvider<AiCredentialsNotifier, AiCredentialsState>
    aiCredentialsProvider =
    NotifierProvider<AiCredentialsNotifier, AiCredentialsState>(
  AiCredentialsNotifier.new,
);
