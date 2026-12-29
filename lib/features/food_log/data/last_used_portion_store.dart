import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/food_log/domain/last_used_portion.dart';

/// Persistence contract for remembering the last used portion per `foodId`
/// without requiring a Drift schema migration.
abstract class LastUsedPortionStore {
  Future<LastUsedPortion?> getForFood(int foodId);
  Future<void> save(LastUsedPortion portion);
  Future<void> removeForFood(int foodId);
  Future<Map<int, LastUsedPortion>> loadAll();
}

/// Persists per-food last-used portions as a lightweight JSON map inside
/// `getApplicationSupportDirectory()`, with an in-memory cache for instant
/// lookups across repeated opens.
class FileLastUsedPortionStore implements LastUsedPortionStore {
  FileLastUsedPortionStore({this.directoryResolver});

  static const String fileName = 'macrolab_last_portions.json';

  final Future<Directory> Function()? directoryResolver;
  Map<int, LastUsedPortion>? _cache;

  Future<File> _resolveFile() async {
    final Directory dir = directoryResolver != null
        ? await directoryResolver!()
        : await getApplicationSupportDirectory();
    return File(p.join(dir.path, fileName));
  }

  Future<Map<int, LastUsedPortion>> _ensureLoaded() async {
    if (_cache != null) {
      return _cache!;
    }
    final Map<int, LastUsedPortion> parsed = <int, LastUsedPortion>{};
    try {
      final File file = await _resolveFile();
      if (await file.exists()) {
        final String raw = await file.readAsString();
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          for (final MapEntry<String, dynamic> entry in decoded.entries) {
            if (entry.value is Map<String, dynamic>) {
              final LastUsedPortion? item = LastUsedPortion.fromJson(
                entry.value as Map<String, dynamic>,
              );
              if (item != null && item.isValid) {
                parsed[item.foodId] = item;
              }
            }
          }
        }
      }
    } on MissingPluginException {
      // Expected in headless widget tests without path_provider binding.
      AppLogger.warning(
        'FileLastUsedPortionStore',
        'Storage plugin unavailable; returning empty portion history.',
      );
    } catch (e, st) {
      AppLogger.error(
        'FileLastUsedPortionStore',
        e,
        st,
        'Failed loading persisted last-used portions JSON',
      );
    }
    _cache = parsed;
    return parsed;
  }

  Future<void> _persist(Map<int, LastUsedPortion> data) async {
    try {
      final File file = await _resolveFile();
      await file.parent.create(recursive: true);
      final Map<String, dynamic> payload = <String, dynamic>{
        for (final MapEntry<int, LastUsedPortion> entry in data.entries)
          entry.key.toString(): entry.value.toJson(),
      };
      await file.writeAsString(jsonEncode(payload));
    } on MissingPluginException {
      AppLogger.warning(
        'FileLastUsedPortionStore',
        'Storage plugin unavailable; keeping portion history in memory only.',
      );
    } catch (e, st) {
      AppLogger.error(
        'FileLastUsedPortionStore',
        e,
        st,
        'Failed persisting last-used portions JSON',
      );
    }
  }

  @override
  Future<Map<int, LastUsedPortion>> loadAll() async {
    final Map<int, LastUsedPortion> data = await _ensureLoaded();
    return Map<int, LastUsedPortion>.unmodifiable(data);
  }

  @override
  Future<LastUsedPortion?> getForFood(int foodId) async {
    final Map<int, LastUsedPortion> data = await _ensureLoaded();
    return data[foodId];
  }

  @override
  Future<void> save(LastUsedPortion portion) async {
    if (!portion.isValid) {
      return;
    }
    final Map<int, LastUsedPortion> data = await _ensureLoaded();
    data[portion.foodId] = portion;
    await _persist(data);
  }

  @override
  Future<void> removeForFood(int foodId) async {
    final Map<int, LastUsedPortion> data = await _ensureLoaded();
    if (data.remove(foodId) != null) {
      await _persist(data);
    }
  }
}

/// Deterministic in-memory [LastUsedPortionStore] ideal for unit & widget tests.
class InMemoryLastUsedPortionStore implements LastUsedPortionStore {
  InMemoryLastUsedPortionStore([
    Map<int, LastUsedPortion>? initialEntries,
  ]) : _entries = <int, LastUsedPortion>{...?initialEntries};

  final Map<int, LastUsedPortion> _entries;

  @override
  Future<LastUsedPortion?> getForFood(int foodId) async => _entries[foodId];

  @override
  Future<void> save(LastUsedPortion portion) async {
    if (!portion.isValid) {
      return;
    }
    _entries[portion.foodId] = portion;
  }

  @override
  Future<void> removeForFood(int foodId) async {
    _entries.remove(foodId);
  }

  @override
  Future<Map<int, LastUsedPortion>> loadAll() async =>
      Map<int, LastUsedPortion>.unmodifiable(_entries);
}

final Provider<LastUsedPortionStore> lastUsedPortionStoreProvider =
    Provider<LastUsedPortionStore>(
  (Ref ref) => FileLastUsedPortionStore(),
);
