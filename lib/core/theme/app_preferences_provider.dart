import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:macrolab/core/services/ai_credentials_store.dart';
import 'package:macrolab/core/utils/app_logger.dart';

/// Persisted local reminder toggles and schedules for offline notifications.
@immutable
class NotificationPreferences {
  const NotificationPreferences({
    this.mealRemindersEnabled = false,
    this.breakfastHour = 8,
    this.breakfastMinute = 0,
    this.lunchHour = 13,
    this.lunchMinute = 0,
    this.dinnerHour = 20,
    this.dinnerMinute = 0,
    this.waterRemindersEnabled = false,
    this.weeklyWeighInEnabled = false,
    this.weighInHour = 8,
    this.weighInMinute = 0,
  });

  final bool mealRemindersEnabled;
  final int breakfastHour;
  final int breakfastMinute;
  final int lunchHour;
  final int lunchMinute;
  final int dinnerHour;
  final int dinnerMinute;
  final bool waterRemindersEnabled;
  final bool weeklyWeighInEnabled;
  final int weighInHour;
  final int weighInMinute;

  TimeOfDay get breakfastTime =>
      TimeOfDay(hour: breakfastHour, minute: breakfastMinute);
  TimeOfDay get lunchTime => TimeOfDay(hour: lunchHour, minute: lunchMinute);
  TimeOfDay get dinnerTime => TimeOfDay(hour: dinnerHour, minute: dinnerMinute);
  TimeOfDay get weighInTime =>
      TimeOfDay(hour: weighInHour, minute: weighInMinute);

  NotificationPreferences copyWith({
    bool? mealRemindersEnabled,
    int? breakfastHour,
    int? breakfastMinute,
    int? lunchHour,
    int? lunchMinute,
    int? dinnerHour,
    int? dinnerMinute,
    bool? waterRemindersEnabled,
    bool? weeklyWeighInEnabled,
    int? weighInHour,
    int? weighInMinute,
  }) {
    return NotificationPreferences(
      mealRemindersEnabled: mealRemindersEnabled ?? this.mealRemindersEnabled,
      breakfastHour: breakfastHour ?? this.breakfastHour,
      breakfastMinute: breakfastMinute ?? this.breakfastMinute,
      lunchHour: lunchHour ?? this.lunchHour,
      lunchMinute: lunchMinute ?? this.lunchMinute,
      dinnerHour: dinnerHour ?? this.dinnerHour,
      dinnerMinute: dinnerMinute ?? this.dinnerMinute,
      waterRemindersEnabled:
          waterRemindersEnabled ?? this.waterRemindersEnabled,
      weeklyWeighInEnabled: weeklyWeighInEnabled ?? this.weeklyWeighInEnabled,
      weighInHour: weighInHour ?? this.weighInHour,
      weighInMinute: weighInMinute ?? this.weighInMinute,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'mealRemindersEnabled': mealRemindersEnabled,
      'breakfastHour': breakfastHour,
      'breakfastMinute': breakfastMinute,
      'lunchHour': lunchHour,
      'lunchMinute': lunchMinute,
      'dinnerHour': dinnerHour,
      'dinnerMinute': dinnerMinute,
      'waterRemindersEnabled': waterRemindersEnabled,
      'weeklyWeighInEnabled': weeklyWeighInEnabled,
      'weighInHour': weighInHour,
      'weighInMinute': weighInMinute,
    };
  }

  static NotificationPreferences fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      mealRemindersEnabled: json['mealRemindersEnabled'] == true,
      breakfastHour: _readInt(json['breakfastHour'], 8, 0, 23),
      breakfastMinute: _readInt(json['breakfastMinute'], 0, 0, 59),
      lunchHour: _readInt(json['lunchHour'], 13, 0, 23),
      lunchMinute: _readInt(json['lunchMinute'], 0, 0, 59),
      dinnerHour: _readInt(json['dinnerHour'], 20, 0, 23),
      dinnerMinute: _readInt(json['dinnerMinute'], 0, 0, 59),
      waterRemindersEnabled: json['waterRemindersEnabled'] == true,
      weeklyWeighInEnabled: json['weeklyWeighInEnabled'] == true,
      weighInHour: _readInt(json['weighInHour'], 8, 0, 23),
      weighInMinute: _readInt(json['weighInMinute'], 0, 0, 59),
    );
  }

  static int _readInt(Object? raw, int fallback, int min, int max) {
    if (raw is int && raw >= min && raw <= max) {
      return raw;
    }
    return fallback;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is NotificationPreferences &&
        other.mealRemindersEnabled == mealRemindersEnabled &&
        other.breakfastHour == breakfastHour &&
        other.breakfastMinute == breakfastMinute &&
        other.lunchHour == lunchHour &&
        other.lunchMinute == lunchMinute &&
        other.dinnerHour == dinnerHour &&
        other.dinnerMinute == dinnerMinute &&
        other.waterRemindersEnabled == waterRemindersEnabled &&
        other.weeklyWeighInEnabled == weeklyWeighInEnabled &&
        other.weighInHour == weighInHour &&
        other.weighInMinute == weighInMinute;
  }

  @override
  int get hashCode => Object.hash(
        mealRemindersEnabled,
        breakfastHour,
        breakfastMinute,
        lunchHour,
        lunchMinute,
        dinnerHour,
        dinnerMinute,
        waterRemindersEnabled,
        weeklyWeighInEnabled,
        weighInHour,
        weighInMinute,
      );
}

/// Supported offline intermittent fasting protocols.
enum FastingProtocol {
  off('off', 0, 24),
  h14_10('14:10', 14, 10),
  h16_8('16:8', 16, 8),
  h18_6('18:6', 18, 6);

  const FastingProtocol(this.storageValue, this.fastingHours, this.eatingHours);

  final String storageValue;
  final int fastingHours;
  final int eatingHours;

  static FastingProtocol fromStorage(String? value) {
    return FastingProtocol.values.firstWhere(
      (FastingProtocol p) => p.storageValue == value,
      orElse: () => FastingProtocol.off,
    );
  }
}

/// Persisted intermittent fasting configuration and active timer start timestamp.
@immutable
class FastingPreferences {
  const FastingPreferences({
    this.protocol = FastingProtocol.off,
    this.fastingStartTimeIso,
  });

  final FastingProtocol protocol;
  final String? fastingStartTimeIso;

  DateTime? get fastingStartTime => fastingStartTimeIso != null
      ? DateTime.tryParse(fastingStartTimeIso!)
      : null;

  bool get isEnabled => protocol != FastingProtocol.off;

  bool get isFasting => isEnabled && fastingStartTime != null;

  Duration get targetDuration => Duration(hours: protocol.fastingHours);

  FastingPreferences copyWith({
    FastingProtocol? protocol,
    String? Function()? fastingStartTimeIso,
  }) {
    return FastingPreferences(
      protocol: protocol ?? this.protocol,
      fastingStartTimeIso: fastingStartTimeIso != null
          ? fastingStartTimeIso()
          : this.fastingStartTimeIso,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'protocol': protocol.storageValue,
      'fastingStartTimeIso': fastingStartTimeIso,
    };
  }

  static FastingPreferences fromJson(Map<String, dynamic> json) {
    return FastingPreferences(
      protocol: FastingProtocol.fromStorage(json['protocol'] as String?),
      fastingStartTimeIso: json['fastingStartTimeIso'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is FastingPreferences &&
        other.protocol == protocol &&
        other.fastingStartTimeIso == fastingStartTimeIso;
  }

  @override
  int get hashCode => Object.hash(protocol, fastingStartTimeIso);
}

/// Immutable user preferences for theme mode, language, reminders, fasting, and optional API keys.
@immutable
class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.locale,
    this.notifications = const NotificationPreferences(),
    this.fasting = const FastingPreferences(),
    this.usdaApiKey,
    this.healthConnectEnabled = false,
    this.biometricLockEnabled = false,
    this.lastFormLabProfileSyncIso,
    this.formLabMuscleLevel,
    this.useNetCarbs = false,
    this.geminiModelId = GeminiModelOption.defaultModelId,
    this.syncFilePath,
    this.lastLocalSyncIso,
  });

  final ThemeMode themeMode;

  /// `null` follows the operating system locale; otherwise `Locale('en')` or `Locale('es')`.
  final Locale? locale;

  final NotificationPreferences notifications;

  final FastingPreferences fasting;

  /// Optional USDA FoodData Central API key (defaults to `DEMO_KEY` when null/empty).
  final String? usdaApiKey;

  final bool healthConnectEnabled;

  final bool biometricLockEnabled;

  /// Optional ISO-8601 timestamp of the last biometric profile export to FormLab.
  final String? lastFormLabProfileSyncIso;

  /// Optional FormLab training level (`beginner`, `intermediate`, `advanced`).
  final String? formLabMuscleLevel;

  /// When `true`, displays Net Carbs (`max(0, carbs - fiber)`) instead of Total Carbs.
  final bool useNetCarbs;

  /// Selected Gemini model ID for optional BYOK meal photo recognition.
  final String geminiModelId;

  /// Optional user-configured local file or folder path (e.g. Syncthing folder)
  /// for one-tap incremental device synchronization.
  final String? syncFilePath;

  /// Optional ISO-8601 timestamp of the last local file synchronization.
  final String? lastLocalSyncIso;

  DateTime? get lastLocalSyncAt => lastLocalSyncIso != null
      ? DateTime.tryParse(lastLocalSyncIso!)
      : null;

  DateTime? get lastFormLabProfileSyncAt => lastFormLabProfileSyncIso != null
      ? DateTime.tryParse(lastFormLabProfileSyncIso!)
      : null;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    Locale? Function()? locale,
    NotificationPreferences? notifications,
    FastingPreferences? fasting,
    String? Function()? usdaApiKey,
    bool? healthConnectEnabled,
    bool? biometricLockEnabled,
    String? Function()? lastFormLabProfileSyncIso,
    String? Function()? formLabMuscleLevel,
    bool? useNetCarbs,
    String? geminiModelId,
    String? Function()? syncFilePath,
    String? Function()? lastLocalSyncIso,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      locale: locale != null ? locale() : this.locale,
      notifications: notifications ?? this.notifications,
      fasting: fasting ?? this.fasting,
      usdaApiKey: usdaApiKey != null ? usdaApiKey() : this.usdaApiKey,
      healthConnectEnabled: healthConnectEnabled ?? this.healthConnectEnabled,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      lastFormLabProfileSyncIso: lastFormLabProfileSyncIso != null
          ? lastFormLabProfileSyncIso()
          : this.lastFormLabProfileSyncIso,
      formLabMuscleLevel: formLabMuscleLevel != null
          ? formLabMuscleLevel()
          : this.formLabMuscleLevel,
      useNetCarbs: useNetCarbs ?? this.useNetCarbs,
      geminiModelId: geminiModelId ?? this.geminiModelId,
      syncFilePath: syncFilePath != null ? syncFilePath() : this.syncFilePath,
      lastLocalSyncIso: lastLocalSyncIso != null
          ? lastLocalSyncIso()
          : this.lastLocalSyncIso,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode.name,
      'localeCode': locale?.languageCode,
      'notifications': notifications.toJson(),
      'fasting': fasting.toJson(),
      'usdaApiKey': usdaApiKey,
      'healthConnectEnabled': healthConnectEnabled,
      'biometricLockEnabled': biometricLockEnabled,
      'lastFormLabProfileSyncIso': lastFormLabProfileSyncIso,
      'formLabMuscleLevel': formLabMuscleLevel,
      'useNetCarbs': useNetCarbs,
      'geminiModelId': geminiModelId,
      'syncFilePath': syncFilePath,
      'lastLocalSyncIso': lastLocalSyncIso,
    };
  }

  static AppPreferences fromJson(Map<String, dynamic> json) {
    final String? themeName = json['themeMode'] as String?;
    final ThemeMode mode = ThemeMode.values.firstWhere(
      (ThemeMode item) => item.name == themeName,
      orElse: () => ThemeMode.system,
    );

    final String? localeCode = json['localeCode'] as String?;
    final Locale? locale =
        (localeCode == 'en' || localeCode == 'es') ? Locale(localeCode!) : null;

    final Object? rawNotifications = json['notifications'];
    final NotificationPreferences notifications =
        rawNotifications is Map<String, dynamic>
            ? NotificationPreferences.fromJson(rawNotifications)
            : const NotificationPreferences();

    final Object? rawFasting = json['fasting'];
    final FastingPreferences fasting = rawFasting is Map<String, dynamic>
        ? FastingPreferences.fromJson(rawFasting)
        : const FastingPreferences();

    final String? rawUsdaKey = json['usdaApiKey'] as String?;
    final String? usdaApiKey =
        rawUsdaKey != null && rawUsdaKey.trim().isNotEmpty
            ? rawUsdaKey.trim()
            : null;

    final String? rawLastFormLabSync =
        json['lastFormLabProfileSyncIso'] as String?;
    final String? lastFormLabProfileSyncIso =
        rawLastFormLabSync != null && rawLastFormLabSync.trim().isNotEmpty
            ? rawLastFormLabSync.trim()
            : null;

    final String? rawMuscleLevel = json['formLabMuscleLevel'] as String?;
    final String? formLabMuscleLevel =
        rawMuscleLevel != null && rawMuscleLevel.trim().isNotEmpty
            ? rawMuscleLevel.trim()
            : null;

    final String? rawGeminiModel = json['geminiModelId'] as String?;
    final String geminiModelId =
        rawGeminiModel != null && rawGeminiModel.trim().isNotEmpty
            ? GeminiModelOption.fromModelId(rawGeminiModel.trim()).modelId
            : GeminiModelOption.defaultModelId;

    final String? rawSyncPath = json['syncFilePath'] as String?;
    final String? syncFilePath =
        rawSyncPath != null && rawSyncPath.trim().isNotEmpty
            ? rawSyncPath.trim()
            : null;

    final String? rawLastSync = json['lastLocalSyncIso'] as String?;
    final String? lastLocalSyncIso =
        rawLastSync != null && rawLastSync.trim().isNotEmpty
            ? rawLastSync.trim()
            : null;

    return AppPreferences(
      themeMode: mode,
      locale: locale,
      notifications: notifications,
      fasting: fasting,
      usdaApiKey: usdaApiKey,
      healthConnectEnabled: json['healthConnectEnabled'] == true,
      biometricLockEnabled: json['biometricLockEnabled'] == true,
      lastFormLabProfileSyncIso: lastFormLabProfileSyncIso,
      formLabMuscleLevel: formLabMuscleLevel,
      useNetCarbs: json['useNetCarbs'] == true,
      geminiModelId: geminiModelId,
      syncFilePath: syncFilePath,
      lastLocalSyncIso: lastLocalSyncIso,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppPreferences &&
        other.themeMode == themeMode &&
        other.locale == locale &&
        other.notifications == notifications &&
        other.fasting == fasting &&
        other.usdaApiKey == usdaApiKey &&
        other.healthConnectEnabled == healthConnectEnabled &&
        other.biometricLockEnabled == biometricLockEnabled &&
        other.lastFormLabProfileSyncIso == lastFormLabProfileSyncIso &&
        other.formLabMuscleLevel == formLabMuscleLevel &&
        other.useNetCarbs == useNetCarbs &&
        other.geminiModelId == geminiModelId &&
        other.syncFilePath == syncFilePath &&
        other.lastLocalSyncIso == lastLocalSyncIso;
  }

  @override
  int get hashCode => Object.hash(
        themeMode,
        locale,
        notifications,
        fasting,
        usdaApiKey,
        healthConnectEnabled,
        biometricLockEnabled,
        lastFormLabProfileSyncIso,
        formLabMuscleLevel,
        useNetCarbs,
        geminiModelId,
        syncFilePath,
        lastLocalSyncIso,
      );
}

/// Persistence contract for lightweight local app preferences.
abstract class PreferencesStore {
  Future<AppPreferences> load();
  Future<void> save(AppPreferences preferences);
}

/// Persists [AppPreferences] as a small JSON file inside
/// `getApplicationSupportDirectory()` with zero extra platform dependencies.
class FilePreferencesStore implements PreferencesStore {
  const FilePreferencesStore({this.directoryResolver});

  static const String fileName = 'macrolab_preferences.json';

  final Future<Directory> Function()? directoryResolver;

  Future<File> _resolveFile() async {
    final Directory dir = directoryResolver != null
        ? await directoryResolver!()
        : await getApplicationSupportDirectory();
    return File(p.join(dir.path, fileName));
  }

  @override
  Future<AppPreferences> load() async {
    try {
      final File file = await _resolveFile();
      if (!await file.exists()) {
        return const AppPreferences();
      }
      final String raw = await file.readAsString();
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppPreferences.fromJson(decoded);
      }
      return const AppPreferences();
    } catch (e, st) {
      AppLogger.error(
        'FilePreferencesStore',
        e,
        st,
        'Failed loading persisted preferences JSON',
      );
      return const AppPreferences();
    }
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    try {
      final File file = await _resolveFile();
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(preferences.toJson()));
    } catch (e, st) {
      AppLogger.error(
        'FilePreferencesStore',
        e,
        st,
        'Failed persisting preferences JSON',
      );
    }
  }
}

/// In-memory [PreferencesStore] implementation ideal for deterministic tests.
class InMemoryPreferencesStore implements PreferencesStore {
  InMemoryPreferencesStore([this._stored = const AppPreferences()]);

  AppPreferences _stored;

  @override
  Future<AppPreferences> load() async => _stored;

  @override
  Future<void> save(AppPreferences preferences) async {
    _stored = preferences;
  }
}

final Provider<PreferencesStore> preferencesStoreProvider =
    Provider<PreferencesStore>((Ref ref) => const FilePreferencesStore());

/// Manages app-wide [ThemeMode], [Locale], and [NotificationPreferences] with
/// instant updates and background local persistence.
class AppPreferencesNotifier extends Notifier<AppPreferences> {
  bool _hasLocalOverride = false;

  @override
  AppPreferences build() {
    _hasLocalOverride = false;
    unawaited(_hydrate());
    return const AppPreferences();
  }

  Future<void> _hydrate() async {
    final AppPreferences loaded =
        await ref.read(preferencesStoreProvider).load();
    if (!_hasLocalOverride) {
      state = loaded;
    }
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    _hasLocalOverride = true;
    final AppPreferences next = state.copyWith(themeMode: themeMode);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setLocale(Locale? locale) async {
    _hasLocalOverride = true;
    final AppPreferences next = state.copyWith(locale: () => locale);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setNotifications(NotificationPreferences notifications) async {
    _hasLocalOverride = true;
    final AppPreferences next = state.copyWith(notifications: notifications);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setUsdaApiKey(String? apiKey) async {
    _hasLocalOverride = true;
    final String? normalized =
        apiKey != null && apiKey.trim().isNotEmpty ? apiKey.trim() : null;
    final AppPreferences next = state.copyWith(usdaApiKey: () => normalized);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setFastingProtocol(FastingProtocol protocol) async {
    _hasLocalOverride = true;
    final FastingPreferences nextFasting = protocol == FastingProtocol.off
        ? const FastingPreferences(protocol: FastingProtocol.off)
        : state.fasting.copyWith(protocol: protocol);
    final AppPreferences next = state.copyWith(fasting: nextFasting);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> startFast([DateTime? startTime]) async {
    _hasLocalOverride = true;
    final DateTime start = startTime ?? DateTime.now();
    final FastingPreferences nextFasting = state.fasting.copyWith(
      fastingStartTimeIso: () => start.toIso8601String(),
    );
    final AppPreferences next = state.copyWith(fasting: nextFasting);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> endFast() async {
    _hasLocalOverride = true;
    final FastingPreferences nextFasting = state.fasting.copyWith(
      fastingStartTimeIso: () => null,
    );
    final AppPreferences next = state.copyWith(fasting: nextFasting);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setHealthConnectEnabled(bool enabled) async {
    _hasLocalOverride = true;
    final AppPreferences next = state.copyWith(healthConnectEnabled: enabled);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setBiometricLockEnabled(bool enabled) async {
    _hasLocalOverride = true;
    final AppPreferences next = state.copyWith(biometricLockEnabled: enabled);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> recordFormLabProfileSync([DateTime? syncedAt]) async {
    _hasLocalOverride = true;
    final String iso = (syncedAt ?? DateTime.now()).toIso8601String();
    final AppPreferences next = state.copyWith(
      lastFormLabProfileSyncIso: () => iso,
    );
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setFormLabMuscleLevel(String? level) async {
    _hasLocalOverride = true;
    final String? normalized =
        level != null && level.trim().isNotEmpty ? level.trim() : null;
    final AppPreferences next = state.copyWith(
      formLabMuscleLevel: () => normalized,
    );
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setUseNetCarbs(bool enabled) async {
    _hasLocalOverride = true;
    final AppPreferences next = state.copyWith(useNetCarbs: enabled);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setGeminiModelId(String modelId) async {
    _hasLocalOverride = true;
    final String normalized = modelId.trim().isNotEmpty
        ? GeminiModelOption.fromModelId(modelId.trim()).modelId
        : GeminiModelOption.defaultModelId;
    final AppPreferences next = state.copyWith(geminiModelId: normalized);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setSyncFilePath(String? path) async {
    _hasLocalOverride = true;
    final String? normalized =
        path != null && path.trim().isNotEmpty ? path.trim() : null;
    final AppPreferences next = state.copyWith(syncFilePath: () => normalized);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> recordLocalFileSync([DateTime? syncedAt]) async {
    _hasLocalOverride = true;
    final String iso = (syncedAt ?? DateTime.now()).toIso8601String();
    final AppPreferences next = state.copyWith(
      lastLocalSyncIso: () => iso,
    );
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }
}

final NotifierProvider<AppPreferencesNotifier, AppPreferences>
    appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferences>(
  AppPreferencesNotifier.new,
);
