import 'dart:convert';

import 'package:macrolab/core/database/app_database.dart';

/// Canonical goal enum expected by **FormLab** (`v1.3` profile sync contract).
enum FormLabGoal {
  fatLoss('fat_loss'),
  recomposition('recomposition'),
  muscleGain('muscle_gain'),
  maintenance('maintenance');

  const FormLabGoal(this.wireValue);

  final String wireValue;

  /// Maps MacroLab's internal goal string (`lose`, `recomp`, `gain`, `maintain`)
  /// — or already-mapped FormLab values — into [FormLabGoal].
  static FormLabGoal fromMacroLabGoal(String? raw) {
    final String normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'lose' || 'fat_loss' => FormLabGoal.fatLoss,
      'recomp' || 'recomposition' => FormLabGoal.recomposition,
      'gain' || 'muscle_gain' => FormLabGoal.muscleGain,
      _ => FormLabGoal.maintenance,
    };
  }
}

/// Optional training experience level shared with **FormLab**.
enum FormLabMuscleLevel {
  beginner('beginner'),
  intermediate('intermediate'),
  advanced('advanced');

  const FormLabMuscleLevel(this.wireValue);

  final String wireValue;

  static FormLabMuscleLevel? fromStorage(String? raw) {
    if (raw == null) {
      return null;
    }
    final String normalized = raw.trim().toLowerCase();
    for (final FormLabMuscleLevel level in FormLabMuscleLevel.values) {
      if (level.wireValue == normalized) {
        return level;
      }
    }
    return null;
  }
}

/// Pure Dart biometric profile payload exported from **MacroLab** to **FormLab**
/// via JSON or the `formlab://profile?...` deep link (`v1.3` sync contract).
///
/// Canonical JSON format:
/// ```json
/// {
///   "source": "macrolab",
///   "schemaVersion": 1,
///   "bodyWeightKg": 78.4,
///   "heightCm": 178.0,
///   "bodyFatPercent": 15.2,
///   "goal": "recomposition",
///   "muscleLevel": "intermediate",
///   "updatedAt": "2026-12-23T14:45:00.000Z"
/// }
/// ```
class FormLabProfileSync {
  const FormLabProfileSync({
    required this.bodyWeightKg,
    required this.heightCm,
    this.bodyFatPercent,
    required this.goal,
    this.muscleLevel,
    required this.updatedAt,
    this.source = defaultSource,
    this.schemaVersion = currentSchemaVersion,
  });

  static const String defaultSource = 'macrolab';
  static const int currentSchemaVersion = 1;
  static const String deepLinkScheme = 'formlab';
  static const String deepLinkHost = 'profile';

  final double bodyWeightKg;
  final double heightCm;
  final double? bodyFatPercent;
  final FormLabGoal goal;
  final FormLabMuscleLevel? muscleLevel;
  final DateTime updatedAt;
  final String source;
  final int schemaVersion;

  /// Builds a [FormLabProfileSync] from MacroLab's persisted [UserProfile],
  /// optional [weightHistory] (uses the latest logged weight when available),
  /// optional [measurements] (extracts the latest non-null U.S. Navy
  /// `estimatedBodyFatPct`), and optional [muscleLevel].
  factory FormLabProfileSync.fromUserData({
    required UserProfile profile,
    List<WeightLog> weightHistory = const <WeightLog>[],
    List<BodyMeasurement> measurements = const <BodyMeasurement>[],
    FormLabMuscleLevel? muscleLevel,
    DateTime? exportedAt,
  }) {
    final double resolvedWeight = weightHistory.isNotEmpty
        ? weightHistory.last.weightKg
        : profile.currentWeightKg;

    double? latestBodyFat;
    for (int i = measurements.length - 1; i >= 0; i--) {
      final double? pct = measurements[i].estimatedBodyFatPct;
      if (pct != null && pct > 0 && pct < 75) {
        latestBodyFat = pct;
        break;
      }
    }

    return FormLabProfileSync(
      bodyWeightKg: resolvedWeight,
      heightCm: profile.heightCm,
      bodyFatPercent: latestBodyFat,
      goal: FormLabGoal.fromMacroLabGoal(profile.goal),
      muscleLevel: muscleLevel,
      updatedAt: (exportedAt ?? DateTime.now()).toUtc(),
    );
  }

  /// Serializes this biometric profile into the JSON contract expected by
  /// FormLab, omitting optional fields when unset (`null`).
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'source': source,
      'schemaVersion': schemaVersion,
      'bodyWeightKg': _round1(bodyWeightKg),
      'heightCm': _round1(heightCm),
      if (bodyFatPercent != null) 'bodyFatPercent': _round1(bodyFatPercent!),
      'goal': goal.wireValue,
      if (muscleLevel != null) 'muscleLevel': muscleLevel!.wireValue,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  /// Formats [toJson] as human-readable indented JSON for clipboard export.
  String toPrettyJson() {
    return const JsonEncoder.withIndent('  ').convert(toJson());
  }

  /// Builds the `formlab://profile?...` deep link URI for one-tap launch into
  /// FormLab:
  /// `formlab://profile?weight=<kg>&height=<cm>&bf=<pct>&goal=<goal>&updatedAt=<iso>`
  Uri toDeepLinkUri() {
    final Map<String, String> queryParameters = <String, String>{
      'weight': _formatNumericParam(bodyWeightKg),
      'height': _formatNumericParam(heightCm),
      if (bodyFatPercent != null) 'bf': _formatNumericParam(bodyFatPercent!),
      'goal': goal.wireValue,
      if (muscleLevel != null) 'muscleLevel': muscleLevel!.wireValue,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };

    return Uri(
      scheme: deepLinkScheme,
      host: deepLinkHost,
      queryParameters: queryParameters,
    );
  }

  static double _round1(double value) => (value * 10.0).round() / 10.0;

  static String _formatNumericParam(double value) {
    final double rounded = _round1(value);
    if (rounded == rounded.roundToDouble()) {
      return rounded.round().toString();
    }
    return rounded.toStringAsFixed(1);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is FormLabProfileSync &&
            other.bodyWeightKg == bodyWeightKg &&
            other.heightCm == heightCm &&
            other.bodyFatPercent == bodyFatPercent &&
            other.goal == goal &&
            other.muscleLevel == muscleLevel &&
            other.updatedAt == updatedAt &&
            other.source == source &&
            other.schemaVersion == schemaVersion);
  }

  @override
  int get hashCode => Object.hash(
        bodyWeightKg,
        heightCm,
        bodyFatPercent,
        goal,
        muscleLevel,
        updatedAt,
        source,
        schemaVersion,
      );
}
