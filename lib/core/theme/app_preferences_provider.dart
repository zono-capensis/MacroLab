import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

/// Immutable user preferences for theme mode, language, reminders, and optional API keys.
@immutable
class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.locale,
    this.notifications = const NotificationPreferences(),
    this.usdaApiKey,
  });

  final ThemeMode themeMode;

  /// `null` follows the operating system locale; otherwise `Locale('en')` or `Locale('es')`.
  final Locale? locale;

  final NotificationPreferences notifications;

  /// Optional USDA FoodData Central API key (defaults to `DEMO_KEY` when null/empty).
  final String? usdaApiKey;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    Locale? Function()? locale,
    NotificationPreferences? notifications,
    String? Function()? usdaApiKey,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      locale: locale != null ? locale() : this.locale,
      notifications: notifications ?? this.notifications,
      usdaApiKey: usdaApiKey != null ? usdaApiKey() : this.usdaApiKey,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode.name,
      'localeCode': locale?.languageCode,
      'notifications': notifications.toJson(),
      'usdaApiKey': usdaApiKey,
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

    final String? rawUsdaKey = json['usdaApiKey'] as String?;
    final String? usdaApiKey =
        rawUsdaKey != null && rawUsdaKey.trim().isNotEmpty
            ? rawUsdaKey.trim()
            : null;

    return AppPreferences(
      themeMode: mode,
      locale: locale,
      notifications: notifications,
      usdaApiKey: usdaApiKey,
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
        other.usdaApiKey == usdaApiKey;
  }

  @override
  int get hashCode => Object.hash(themeMode, locale, notifications, usdaApiKey);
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
    } catch (_) {
      return const AppPreferences();
    }
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    try {
      final File file = await _resolveFile();
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(preferences.toJson()));
    } catch (_) {
      // Keep in-memory state intact even if storage is unavailable.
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
}

final NotifierProvider<AppPreferencesNotifier, AppPreferences>
    appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferences>(
  AppPreferencesNotifier.new,
);
