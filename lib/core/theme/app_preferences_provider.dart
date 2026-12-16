import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Immutable user preferences for theme mode and language override.
@immutable
class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.locale,
  });

  final ThemeMode themeMode;

  /// `null` follows the operating system locale; otherwise `Locale('en')` or `Locale('es')`.
  final Locale? locale;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    Locale? Function()? locale,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      locale: locale != null ? locale() : this.locale,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode.name,
      'localeCode': locale?.languageCode,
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

    return AppPreferences(
      themeMode: mode,
      locale: locale,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppPreferences &&
        other.themeMode == themeMode &&
        other.locale == locale;
  }

  @override
  int get hashCode => Object.hash(themeMode, locale);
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

/// Manages app-wide [ThemeMode] and [Locale] preferences with instant updates
/// and background local persistence.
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
}

final NotifierProvider<AppPreferencesNotifier, AppPreferences>
    appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferences>(
  AppPreferencesNotifier.new,
);
