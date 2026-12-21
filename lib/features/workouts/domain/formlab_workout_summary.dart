import 'dart:convert';

import 'package:macrolab/core/utils/nutrition_calculator.dart';

/// Exception thrown when a FormLab workout JSON payload is malformed or missing
/// required fields such as a valid ISO-8601 `fecha` (`YYYY-MM-DD`).
class FormLabFormatException implements Exception {
  const FormLabFormatException(this.message);

  final String message;

  @override
  String toString() => 'FormLabFormatException: $message';
}

/// Pure Dart representation of a workout summary exported from **FormLab**.
///
/// Expected JSON schema (`schemaVersion: 1`):
/// ```json
/// {
///   "source": "formlab",
///   "schemaVersion": 1,
///   "fecha": "2026-12-19",
///   "tipoEntreno": "fuerza",
///   "duracionMinutos": 55,
///   "volumenKg": 4200,
///   "caloriasEstimadas": 350,
///   "readinessScore": 82
/// }
/// ```
class FormLabWorkoutSummary {
  const FormLabWorkoutSummary({
    this.id,
    required this.fecha,
    required this.tipoEntreno,
    required this.duracionMinutos,
    this.volumenKg,
    required this.caloriasEstimadas,
    this.readinessScore,
    this.source = defaultSource,
    this.schemaVersion = currentSchemaVersion,
  });

  static const String defaultSource = 'formlab';
  static const int currentSchemaVersion = 1;

  /// Optional local SQLite row id once persisted.
  final int? id;

  /// Local ISO-8601 date (`YYYY-MM-DD`).
  final String fecha;

  /// Workout modality exported by FormLab (e.g. `fuerza`, `hipertrofia`, `cardio`).
  final String tipoEntreno;

  /// Session duration in minutes (`>= 0`).
  final int duracionMinutos;

  /// Optional total lifted volume in kilograms (`>= 0`).
  final double? volumenKg;

  /// Estimated energy expenditure in kilocalories (`>= 0`).
  final double caloriasEstimadas;

  /// Optional readiness score (`0–100`).
  final int? readinessScore;

  /// Origin tag (`formlab`, `health_connect`, etc.).
  final String source;

  /// Contract schema version exported by FormLab (currently `1`).
  final int schemaVersion;

  static final RegExp _isoDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Deterministic fingerprint used to prevent duplicate imports of the exact
  /// same workout session while allowing distinct sessions on the same day.
  String get fingerprint {
    final String normalizedType = tipoEntreno.trim().toLowerCase();
    final String volKey =
        volumenKg == null ? 'none' : volumenKg!.toStringAsFixed(1);
    final String calKey = caloriasEstimadas.toStringAsFixed(1);
    final String readyKey = readinessScore?.toString() ?? 'none';
    return '$fecha|$normalizedType|$duracionMinutos|$volKey|$calKey|$readyKey';
  }

  /// Parses and safely validates a FormLab JSON map.
  ///
  /// Accepts and validates optional contract metadata (`"source": "formlab"`
  /// and `"schemaVersion": 1`) when present while remaining backwards-compatible
  /// with payloads that omit them.
  factory FormLabWorkoutSummary.fromJson(Map<String, dynamic> json) {
    final String source = _parseAndValidateSource(json['source']);
    final int schemaVersion =
        _parseAndValidateSchemaVersion(json['schemaVersion']);

    final String? rawDate = _readString(json['fecha'] ?? json['date']);
    if (rawDate == null || !_isValidIsoDate(rawDate)) {
      throw const FormLabFormatException(
        'Missing or invalid "fecha" (expected YYYY-MM-DD).',
      );
    }

    final String tipoEntreno =
        _readString(json['tipoEntreno'] ?? json['workoutType']) ?? 'fuerza';

    final double? rawDuration =
        _readDouble(json['duracionMinutos'] ?? json['durationMinutes']);
    final int duracionMinutos =
        rawDuration != null && rawDuration >= 0 ? rawDuration.round() : 0;

    final double? rawCalories =
        _readDouble(json['caloriasEstimadas'] ?? json['estimatedCalories']);
    if (rawCalories == null || rawCalories < 0) {
      throw const FormLabFormatException(
        'Missing or invalid "caloriasEstimadas" (expected >= 0).',
      );
    }

    final double? rawVolume =
        _readDouble(json['volumenKg'] ?? json['volumeKg']);
    final double? volumenKg =
        (rawVolume != null && rawVolume >= 0) ? rawVolume : null;

    final double? rawReadiness = _readDouble(json['readinessScore']);
    final int? readinessScore = rawReadiness?.round().clamp(0, 100);

    return FormLabWorkoutSummary(
      fecha: rawDate,
      tipoEntreno: tipoEntreno,
      duracionMinutos: duracionMinutos,
      volumenKg: volumenKg,
      caloriasEstimadas: rawCalories,
      readinessScore: readinessScore,
      source: source,
      schemaVersion: schemaVersion,
    );
  }

  static String _parseAndValidateSource(Object? rawSource) {
    if (rawSource == null) {
      return defaultSource;
    }
    if (rawSource is! String) {
      throw const FormLabFormatException(
        'Invalid "source" (expected string "formlab").',
      );
    }
    final String normalized = rawSource.trim().toLowerCase();
    if (normalized != defaultSource) {
      throw FormLabFormatException(
        'Unsupported "source": "$rawSource" (expected "$defaultSource").',
      );
    }
    return normalized;
  }

  static int _parseAndValidateSchemaVersion(Object? rawVersion) {
    if (rawVersion == null) {
      return currentSchemaVersion;
    }
    final int? version;
    if (rawVersion is int) {
      version = rawVersion;
    } else if (rawVersion is num && rawVersion == rawVersion.roundToDouble()) {
      version = rawVersion.toInt();
    } else if (rawVersion is String) {
      version = int.tryParse(rawVersion.trim());
    } else {
      version = null;
    }
    if (version == null || version != currentSchemaVersion) {
      throw FormLabFormatException(
        'Unsupported "schemaVersion": "$rawVersion" '
        '(expected $currentSchemaVersion).',
      );
    }
    return version;
  }

  /// Parses a raw JSON string representing a single FormLab workout object.
  static FormLabWorkoutSummary parseJsonString(String rawJson) {
    final List<FormLabWorkoutSummary> items = parseJsonBatch(rawJson);
    if (items.isEmpty) {
      throw const FormLabFormatException('Empty FormLab JSON payload.');
    }
    return items.first;
  }

  /// Parses a raw JSON string representing either a single FormLab workout
  /// object `{...}` or a JSON array of workout objects `[{...}, ...]`.
  static List<FormLabWorkoutSummary> parseJsonBatch(String rawJson) {
    final String trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const FormLabFormatException('Empty FormLab JSON payload.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException catch (e) {
      throw FormLabFormatException('Invalid JSON syntax: ${e.message}');
    }

    if (decoded is Map<String, dynamic>) {
      return <FormLabWorkoutSummary>[FormLabWorkoutSummary.fromJson(decoded)];
    }

    if (decoded is List<dynamic>) {
      if (decoded.isEmpty) {
        throw const FormLabFormatException('Workout list is empty.');
      }
      final List<FormLabWorkoutSummary> parsed = <FormLabWorkoutSummary>[];
      for (final dynamic item in decoded) {
        if (item is! Map<String, dynamic>) {
          throw const FormLabFormatException(
            'Every element in the JSON array must be an object.',
          );
        }
        parsed.add(FormLabWorkoutSummary.fromJson(item));
      }
      return parsed;
    }

    throw const FormLabFormatException(
      'Expected a FormLab JSON object or array of workout objects.',
    );
  }

  /// Serializes this summary back to FormLab's canonical JSON format.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'source': source,
      'schemaVersion': schemaVersion,
      'fecha': fecha,
      'tipoEntreno': tipoEntreno,
      'duracionMinutos': duracionMinutos,
      if (volumenKg != null)
        'volumenKg': volumenKg == volumenKg!.roundToDouble()
            ? volumenKg!.round()
            : volumenKg,
      'caloriasEstimadas':
          caloriasEstimadas == caloriasEstimadas.roundToDouble()
              ? caloriasEstimadas.round()
              : caloriasEstimadas,
      if (readinessScore != null) 'readinessScore': readinessScore,
    };
  }

  static bool _isValidIsoDate(String value) {
    if (!_isoDatePattern.hasMatch(value)) {
      return false;
    }
    final List<String> parts = value.split('-');
    final int? year = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    final int? day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return false;
    }
    final DateTime parsed = DateTime(year, month, day);
    return parsed.year == year && parsed.month == month && parsed.day == day;
  }

  static String? _readString(Object? value) {
    if (value == null) {
      return null;
    }
    final String text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _readDouble(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      final double d = value.toDouble();
      return (d.isNaN || d.isInfinite) ? null : d;
    }
    final String cleaned = value.toString().trim().replaceAll(',', '.');
    if (cleaned.isEmpty) {
      return null;
    }
    final double? parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return null;
    }
    return parsed;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is FormLabWorkoutSummary &&
            other.id == id &&
            other.fecha == fecha &&
            other.tipoEntreno == tipoEntreno &&
            other.duracionMinutos == duracionMinutos &&
            other.volumenKg == volumenKg &&
            other.caloriasEstimadas == caloriasEstimadas &&
            other.readinessScore == readinessScore &&
            other.source == source &&
            other.schemaVersion == schemaVersion);
  }

  @override
  int get hashCode => Object.hash(
        id,
        fecha,
        tipoEntreno,
        duracionMinutos,
        volumenKg,
        caloriasEstimadas,
        readinessScore,
        source,
        schemaVersion,
      );
}

/// Explains how estimated training expenditure from FormLab adjusts the daily
/// calorie budget according to the user's [FitnessGoal].
class WorkoutBudgetImpact {
  const WorkoutBudgetImpact({
    required this.goal,
    required this.burnedCalories,
    required this.eatBackRatio,
    required this.budgetBonusCalories,
  });

  final FitnessGoal goal;
  final double burnedCalories;

  /// Fraction (`0.0..1.0`) of estimated training calories added back to the
  /// daily calorie budget:
  /// - `lose` / `recomp`: `0.50` (conservative 50% recovery buffer to protect
  ///   the fat-loss / body-recomposition deficit).
  /// - `maintain`: `0.75` (supports weight stability while accounting for
  ///   estimation variance).
  /// - `gain`: `1.00` (100% added to protect lean-mass surplus).
  final double eatBackRatio;

  /// Net calories added to the day's calorie budget.
  final double budgetBonusCalories;

  int get eatBackPercent => (eatBackRatio * 100).round();

  static WorkoutBudgetImpact calculate({
    required double burnedCalories,
    required String? goalStorageValue,
  }) {
    final FitnessGoal goal = _parseGoal(goalStorageValue);
    if (burnedCalories <= 0) {
      return WorkoutBudgetImpact(
        goal: goal,
        burnedCalories: 0.0,
        eatBackRatio: _ratioForGoal(goal),
        budgetBonusCalories: 0.0,
      );
    }

    final double ratio = _ratioForGoal(goal);
    return WorkoutBudgetImpact(
      goal: goal,
      burnedCalories: burnedCalories,
      eatBackRatio: ratio,
      budgetBonusCalories: burnedCalories * ratio,
    );
  }

  static FitnessGoal _parseGoal(String? raw) {
    return switch (raw) {
      'lose' => FitnessGoal.lose,
      'recomp' => FitnessGoal.recomp,
      'gain' => FitnessGoal.gain,
      _ => FitnessGoal.maintain,
    };
  }

  static double _ratioForGoal(FitnessGoal goal) {
    return switch (goal) {
      FitnessGoal.lose => 0.50,
      FitnessGoal.recomp => 0.50,
      FitnessGoal.maintain => 0.75,
      FitnessGoal.gain => 1.00,
    };
  }
}
