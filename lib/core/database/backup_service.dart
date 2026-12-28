import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/services/backup/backup_file_io.dart';
import 'package:macrolab/core/services/backup/backup_merge_engine.dart';
import 'package:macrolab/core/services/backup/backup_models.dart';
import 'package:macrolab/core/services/backup/backup_schema_serializer.dart';
import 'package:macrolab/core/services/backup/backup_validator.dart';

export 'package:macrolab/core/services/backup/backup_models.dart'
    show BackupFormatException, LocalFileSyncResult, SyncMergeReport;

/// Offline JSON export/import & incremental sync facade for MacroLab's local
/// Drift database.
///
/// Delegates schema serialization, payload validation, conflict-resolving
/// merges, and SAF/share file I/O to dedicated modules under
/// `lib/core/services/backup/` while preserving full API compatibility.
class BackupService {
  const BackupService(
    this.db, {
    BackupSchemaSerializer? serializer,
    BackupValidator? validator,
    BackupMergeEngine? mergeEngine,
    BackupFileIo? fileIo,
  })  : _serializer = serializer ??
            const BackupSchemaSerializer(currentVersion: currentVersion),
        _validator =
            validator ?? const BackupValidator(supportedVersion: currentVersion),
        _mergeEngine = mergeEngine ?? const BackupMergeEngine(),
        _fileIo = fileIo ??
            const BackupFileIo(defaultSyncFileName: defaultSyncFileName);

  static const int currentVersion = 1;
  static const String defaultSyncFileName = 'macrolab_sync.json';

  final AppDatabase db;
  final BackupSchemaSerializer _serializer;
  final BackupValidator _validator;
  final BackupMergeEngine _mergeEngine;
  final BackupFileIo _fileIo;

  /// Serializes the active user profile, custom foods (with their household
  /// units), daily food logs, and weight history into a versioned JSON string.
  Future<String> exportToJson() => _serializer.exportToJson(db);

  /// Validates and restores a MacroLab JSON backup atomically inside a Drift
  /// transaction. Throws [BackupFormatException] without mutating data if the
  /// payload is malformed or unsupported.
  Future<void> importFromJson(String jsonContent) async {
    final ParsedBackup parsed = _validator.parseAndValidate(jsonContent);
    await _serializer.restoreAtomically(db, parsed);
  }

  /// Resolves the default user-accessible backup directory (Downloads when
  /// available, falling back to Application Documents).
  Future<Directory> resolveBackupDirectory() =>
      _fileIo.resolveBackupDirectory();

  /// Exports the database to `macrolab_backup_YYYY-MM-DD.json` inside
  /// [directory] (or the default backup directory) and returns the saved [File].
  Future<File> exportToFile({Directory? directory}) async {
    final String jsonContent = await exportToJson();
    return _fileIo.writeBackupFile(jsonContent, directory: directory);
  }

  /// Exports a JSON backup outside app-private storage using the OS file
  /// picker (Android Storage Access Framework / Linux & Desktop save dialog).
  ///
  /// Returns the destination URI/path string, or `null` if the user cancelled.
  Future<String?> exportWithSystemPicker({String? dialogTitle}) async {
    final String jsonContent = await exportToJson();
    return _fileIo.exportWithSystemPicker(
      jsonContent,
      dialogTitle: dialogTitle,
    );
  }

  /// Writes the current JSON backup to a temporary shareable file and opens
  /// the OS share sheet (`SharePlus`) so users can back up to Google Drive,
  /// Files, Nextcloud, email, or another device.
  Future<ShareResult> shareBackupJson({String? subject}) async {
    final String jsonContent = await exportToJson();
    return _fileIo.shareBackupJson(jsonContent, subject: subject);
  }

  /// Opens the system file picker (SAF / desktop dialog) to select a `.json`
  /// backup or sync file and returns its decoded UTF-8 JSON content, or `null`
  /// if cancelled.
  Future<String?> pickJsonContentWithSystemPicker({String? dialogTitle}) =>
      _fileIo.pickJsonContentWithSystemPicker(dialogTitle: dialogTitle);

  /// Lists existing MacroLab JSON backups in [directory] (newest first).
  Future<List<File>> listBackupFiles({Directory? directory}) =>
      _fileIo.listBackupFiles(directory: directory);

  /// Reads UTF-8 JSON content from [file] and restores it via [importFromJson].
  Future<void> importFromFile(File file) async {
    final String content = await file.readAsString();
    await importFromJson(content);
  }

  /// Resolves the default local sync file (`macrolab_sync.json`) inside the
  /// user-accessible backup directory (or inside [customPath] when configured).
  Future<File> resolveSyncFile({String? customPath}) =>
      _fileIo.resolveSyncFile(customPath: customPath);

  /// Performs a one-tap bidirectional incremental sync against [syncFile]:
  /// 1. If [syncFile] already exists, merges incoming records using `id` and
  ///    `updatedAt` conflict resolution (newer timestamp wins, zero duplicates).
  /// 2. Writes the freshly merged local snapshot back to [syncFile] so the
  ///    peer device (e.g. ThinkPad ↔ Redmi via Syncthing) receives all updates.
  Future<LocalFileSyncResult> syncWithFile(File syncFile) async {
    SyncMergeReport report = const SyncMergeReport();
    bool mergedRemote = false;

    if (await syncFile.exists()) {
      final String raw = await syncFile.readAsString();
      if (raw.trim().isNotEmpty) {
        report = await mergeFromJson(raw);
        mergedRemote = true;
      }
    }

    await syncFile.parent.create(recursive: true);
    final String mergedSnapshot = await exportToJson();
    await syncFile.writeAsString(mergedSnapshot);

    return LocalFileSyncResult(
      filePath: syncFile.path,
      mergeReport: report,
      syncedAt: DateTime.now(),
      mergedRemoteFile: mergedRemote,
    );
  }

  /// Incrementally merges an exported MacroLab JSON snapshot into the local
  /// Drift database without wiping existing local records.
  ///
  /// Resolves conflicts by `id` / natural key and `updatedAt` timestamp so the
  /// newer record always wins and repeated syncs remain 100% idempotent.
  /// Fully backwards-compatible with v1 JSON backups.
  Future<SyncMergeReport> mergeFromJson(String jsonContent) async {
    final ParsedBackup parsed = _validator.parseAndValidate(jsonContent);
    return _mergeEngine.merge(db, parsed);
  }
}

final Provider<BackupService> backupServiceProvider = Provider<BackupService>(
  (Ref ref) => BackupService(ref.watch(appDatabaseProvider)),
);
