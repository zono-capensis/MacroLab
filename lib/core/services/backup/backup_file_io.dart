import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/utils/date_formatter.dart';

/// Handles filesystem, Android SAF (`FilePicker`), and native share sheet
/// (`SharePlus`) I/O for MacroLab JSON backups and local sync files.
class BackupFileIo {
  const BackupFileIo({this.defaultSyncFileName = 'macrolab_sync.json'});

  final String defaultSyncFileName;

  /// Resolves the default user-accessible backup directory (Downloads when
  /// available, falling back to Application Documents).
  Future<Directory> resolveBackupDirectory() async {
    try {
      final Directory? downloads = await getDownloadsDirectory();
      if (downloads != null) {
        return downloads;
      }
    } catch (e, st) {
      AppLogger.error(
        'BackupService',
        e,
        st,
        'Downloads directory unavailable; falling back to app documents',
      );
    }
    return getApplicationDocumentsDirectory();
  }

  /// Writes [jsonContent] to `macrolab_backup_YYYY-MM-DD.json` inside
  /// [directory] (or the default backup directory) and returns the saved [File].
  Future<File> writeBackupFile(
    String jsonContent, {
    Directory? directory,
  }) async {
    final Directory targetDir = directory ?? await resolveBackupDirectory();
    await targetDir.create(recursive: true);

    final String fileName =
        'macrolab_backup_${formatIsoDate(DateTime.now())}.json';
    final File file = File(p.join(targetDir.path, fileName));
    await file.writeAsString(jsonContent);
    return file;
  }

  /// Exports [jsonContent] outside app-private storage using the OS file picker
  /// (Android Storage Access Framework / Linux & Desktop save dialog).
  ///
  /// Returns the destination URI/path string, or `null` if cancelled.
  Future<String?> exportWithSystemPicker(
    String jsonContent, {
    String? dialogTitle,
  }) async {
    final String fileName =
        'macrolab_backup_${formatIsoDate(DateTime.now())}.json';
    final Uint8List bytes = Uint8List.fromList(utf8.encode(jsonContent));

    final Uri? savedUri = await FilePicker.saveFile(
      dialogTitle: dialogTitle ?? fileName,
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
    );
    return savedUri?.toString();
  }

  /// Writes [jsonContent] to a temporary shareable file and opens the OS share
  /// sheet (`SharePlus`).
  Future<ShareResult> shareBackupJson(
    String jsonContent, {
    String? subject,
  }) async {
    final Directory tempDir = await getTemporaryDirectory();
    final String fileName =
        'macrolab_backup_${formatIsoDate(DateTime.now())}.json';
    final File tempFile = File(p.join(tempDir.path, fileName));
    await tempFile.writeAsString(jsonContent);

    return SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile(tempFile.path, mimeType: 'application/json', name: fileName),
        ],
        subject: subject ?? fileName,
      ),
    );
  }

  /// Opens the system file picker (SAF / desktop dialog) to select a `.json`
  /// backup or sync file and returns its decoded UTF-8 content, or `null` if
  /// cancelled.
  Future<String?> pickJsonContentWithSystemPicker({String? dialogTitle}) async {
    final List<PlatformFile> files = await FilePicker.pickFiles(
      dialogTitle: dialogTitle,
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (files.isEmpty) {
      return null;
    }
    final Uint8List bytes = await files.first.readAsBytes();
    return utf8.decode(bytes);
  }

  /// Lists existing MacroLab JSON backups in [directory] (newest first).
  Future<List<File>> listBackupFiles({Directory? directory}) async {
    try {
      final Directory targetDir = directory ?? await resolveBackupDirectory();
      if (!await targetDir.exists()) {
        return const <File>[];
      }
      final List<File> files = targetDir
          .listSync()
          .whereType<File>()
          .where(
            (File file) =>
                p.basename(file.path).startsWith('macrolab_backup_') &&
                file.path.toLowerCase().endsWith('.json'),
          )
          .toList();
      files.sort(
        (File a, File b) =>
            b.lastModifiedSync().compareTo(a.lastModifiedSync()),
      );
      return files;
    } catch (e, st) {
      AppLogger.error(
        'BackupService',
        e,
        st,
        'Failed listing local backup files',
      );
      return const <File>[];
    }
  }

  /// Resolves the local sync file (`macrolab_sync.json`) inside the
  /// user-accessible backup directory (or [customPath] when configured).
  Future<File> resolveSyncFile({String? customPath}) async {
    final String trimmed = customPath?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      if (trimmed.toLowerCase().endsWith('.json')) {
        return File(trimmed);
      }
      return File(p.join(trimmed, defaultSyncFileName));
    }
    final Directory dir = await resolveBackupDirectory();
    return File(p.join(dir.path, defaultSyncFileName));
  }
}
