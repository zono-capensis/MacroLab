import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:macrolab/core/database/daos/workout_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';

/// Result returned after importing one or more FormLab JSON workout summaries.
class FormLabImportResult {
  const FormLabImportResult({
    required this.imported,
    required this.duplicates,
  });

  final List<FormLabWorkoutSummary> imported;
  final List<FormLabWorkoutSummary> duplicates;

  int get importedCount => imported.length;
  int get duplicateCount => duplicates.length;
  bool get hasImported => imported.isNotEmpty;
  bool get allDuplicates => imported.isEmpty && duplicates.isNotEmpty;

  /// Latest ISO date (`YYYY-MM-DD`) among imported/duplicate summaries so UI
  /// can jump straight to that day on the dashboard.
  String? get primaryDateIso {
    if (imported.isNotEmpty) {
      return imported.last.fecha;
    }
    if (duplicates.isNotEmpty) {
      return duplicates.last.fecha;
    }
    return null;
  }
}

/// Service responsible for parsing FormLab JSON exports (from clipboard,
/// manual text input, or deep link), deduplicating against local Drift storage,
/// and optionally forwarding sessions to Android Health Connect.
class FormLabImportService {
  FormLabImportService({
    required this.workoutLogDao,
    this.healthConnectService,
    this.readClipboardOverride,
  });

  final WorkoutLogDao workoutLogDao;
  final HealthConnectService? healthConnectService;
  final Future<String?> Function()? readClipboardOverride;

  /// Reads plain text from the system clipboard and imports any valid FormLab
  /// JSON workout summary contained in it.
  ///
  /// Throws [FormLabFormatException] if the clipboard is empty or not valid
  /// FormLab JSON.
  Future<FormLabImportResult> importFromClipboard({
    bool syncToHealthConnect = false,
  }) async {
    final String? text;
    if (readClipboardOverride != null) {
      text = await readClipboardOverride!();
    } else {
      final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
      text = data?.text;
    }

    if (text == null || text.trim().isEmpty) {
      throw const FormLabFormatException('Clipboard does not contain text.');
    }

    return importFromJsonString(
      text,
      syncToHealthConnect: syncToHealthConnect,
    );
  }

  /// Parses [rawJson] (single object or JSON array) and persists each unique
  /// workout into [WorkoutLogDao], skipping duplicates cleanly.
  Future<FormLabImportResult> importFromJsonString(
    String rawJson, {
    bool syncToHealthConnect = false,
  }) async {
    final List<FormLabWorkoutSummary> parsed =
        FormLabWorkoutSummary.parseJsonBatch(rawJson);
    return importSummaries(
      parsed,
      syncToHealthConnect: syncToHealthConnect,
    );
  }

  /// Persists a single already-parsed [FormLabWorkoutSummary] (e.g. received
  /// via `macrolab://sync?payload=...` deep link).
  Future<FormLabImportResult> importSummary(
    FormLabWorkoutSummary summary, {
    bool syncToHealthConnect = false,
  }) {
    return importSummaries(
      <FormLabWorkoutSummary>[summary],
      syncToHealthConnect: syncToHealthConnect,
    );
  }

  /// Persists a batch of [FormLabWorkoutSummary] records, skipping duplicates.
  Future<FormLabImportResult> importSummaries(
    List<FormLabWorkoutSummary> summaries, {
    bool syncToHealthConnect = false,
  }) async {
    final List<FormLabWorkoutSummary> imported = <FormLabWorkoutSummary>[];
    final List<FormLabWorkoutSummary> duplicates = <FormLabWorkoutSummary>[];

    for (final FormLabWorkoutSummary summary in summaries) {
      final ({WorkoutImportStatus status, int? id}) outcome =
          await workoutLogDao.importWorkout(summary);
      if (outcome.status == WorkoutImportStatus.imported) {
        imported.add(summary);
        if (syncToHealthConnect && healthConnectService != null) {
          unawaited(healthConnectService!.writeFormLabWorkout(summary));
        }
      } else {
        duplicates.add(summary);
      }
    }

    return FormLabImportResult(
      imported: List<FormLabWorkoutSummary>.unmodifiable(imported),
      duplicates: List<FormLabWorkoutSummary>.unmodifiable(duplicates),
    );
  }
}

/// Riverpod provider exposing [FormLabImportService].
final Provider<FormLabImportService> formLabImportServiceProvider =
    Provider<FormLabImportService>((Ref ref) {
  return FormLabImportService(
    workoutLogDao: ref.watch(workoutLogDaoProvider),
    healthConnectService: ref.watch(healthConnectServiceProvider),
  );
});
