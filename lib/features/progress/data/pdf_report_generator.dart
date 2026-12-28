import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/features/progress/domain/adherence_analytics.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';

/// Localized strings supplied to [PdfReportGenerator] so PDF rendering remains
/// pure Dart and bilingual without hardcoded language assumptions.
class PdfReportLabels {
  const PdfReportLabels({
    required this.reportTitle,
    required this.generatedOn,
    required this.biometricsSection,
    required this.adherenceSection,
    required this.weightSection,
    required this.measurementsSection,
    required this.goalLabel,
    required this.currentWeightLabel,
    required this.targetWeightLabel,
    required this.dailyTargetsLabel,
    required this.streakLabel,
    required this.avgCaloriesLabel,
    required this.avgMacrosLabel,
    required this.avgSodiumLabel,
    required this.estimatedGoalDateLabel,
    required this.dateHeader,
    required this.weightHeader,
    required this.waistHeader,
    required this.neckHeader,
    required this.bodyFatHeader,
    required this.noDataLabel,
  });

  factory PdfReportLabels.forLanguage(String languageCode) {
    if (languageCode == 'es') {
      return const PdfReportLabels(
        reportTitle: 'MacroLab — Reporte Clínico y Deportivo',
        generatedOn: 'Generado el',
        biometricsSection: 'Perfil Biométrico y Metas Diarias',
        adherenceSection: 'Adherencia Nutricional (Últimos 30 días)',
        weightSection: 'Evolución de Peso y Proyección',
        measurementsSection: 'Medidas Corporales (Fórmula Marina EE. UU.)',
        goalLabel: 'Objetivo',
        currentWeightLabel: 'Peso actual',
        targetWeightLabel: 'Peso meta',
        dailyTargetsLabel: 'Metas diarias',
        streakLabel: 'Racha actual',
        avgCaloriesLabel: 'Promedio calórico',
        avgMacrosLabel: 'Promedio P / C / G',
        avgSodiumLabel: 'Promedio sodio',
        estimatedGoalDateLabel: 'Fecha meta estimada',
        dateHeader: 'Fecha',
        weightHeader: 'Peso (kg)',
        waistHeader: 'Cintura (cm)',
        neckHeader: 'Cuello (cm)',
        bodyFatHeader: '% Grasa est.',
        noDataLabel: 'Sin registros suficientes todavía.',
      );
    }
    return const PdfReportLabels(
      reportTitle: 'MacroLab — Clinical & Athletic Progress Report',
      generatedOn: 'Generated on',
      biometricsSection: 'Biometrics & Daily Targets',
      adherenceSection: 'Nutrition Adherence (Last 30 Days)',
      weightSection: 'Weight Progression & Projection',
      measurementsSection: 'Body Measurements (U.S. Navy Formula)',
      goalLabel: 'Goal',
      currentWeightLabel: 'Current weight',
      targetWeightLabel: 'Target weight',
      dailyTargetsLabel: 'Daily targets',
      streakLabel: 'Current streak',
      avgCaloriesLabel: 'Avg daily calories',
      avgMacrosLabel: 'Avg P / C / F',
      avgSodiumLabel: 'Avg daily sodium',
      estimatedGoalDateLabel: 'Estimated target date',
      dateHeader: 'Date',
      weightHeader: 'Weight (kg)',
      waistHeader: 'Waist (cm)',
      neckHeader: 'Neck (cm)',
      bodyFatHeader: 'Est. Body Fat',
      noDataLabel: 'Not enough records yet.',
    );
  }

  final String reportTitle;
  final String generatedOn;
  final String biometricsSection;
  final String adherenceSection;
  final String weightSection;
  final String measurementsSection;
  final String goalLabel;
  final String currentWeightLabel;
  final String targetWeightLabel;
  final String dailyTargetsLabel;
  final String streakLabel;
  final String avgCaloriesLabel;
  final String avgMacrosLabel;
  final String avgSodiumLabel;
  final String estimatedGoalDateLabel;
  final String dateHeader;
  final String weightHeader;
  final String waistHeader;
  final String neckHeader;
  final String bodyFatHeader;
  final String noDataLabel;
}

/// Pure Dart 1-page clinical/athletic PDF report builder.
abstract final class PdfReportGenerator {
  static final PdfColor _accent = PdfColor.fromHex('#10B981');
  static final PdfColor _darkText = PdfColor.fromHex('#111827');
  static final PdfColor _mutedText = PdfColor.fromHex('#4B5563');
  static final PdfColor _border = PdfColor.fromHex('#E5E7EB');
  static final PdfColor _surface = PdfColor.fromHex('#F9FAFB');

  /// Builds a clean 1-page A4 PDF report and returns the raw PDF bytes.
  static Future<Uint8List> generateReportBytes({
    required UserProfile? profile,
    required AdherenceAnalyticsReport analytics,
    required List<WeightLog> weightHistory,
    required List<BodyMeasurement> measurements,
    GoalProjectionResult? projection,
    String languageCode = 'en',
    DateTime? generatedAt,
  }) async {
    final PdfReportLabels labels = PdfReportLabels.forLanguage(languageCode);
    final DateTime now = generatedAt ?? DateTime.now();
    final String dateText = DateFormat('yyyy-MM-dd').format(now);

    final pw.Document pdf = pw.Document(
      title: labels.reportTitle,
      author: 'MacroLab',
    );

    final List<WeightLog> recentWeights = weightHistory.length > 8
        ? weightHistory.sublist(weightHistory.length - 8)
        : weightHistory;
    final List<BodyMeasurement> recentMeasurements = measurements.length > 5
        ? measurements.sublist(measurements.length - 5)
        : measurements;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: <pw.Widget>[
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  color: _surface,
                  borderRadius: pw.BorderRadius.circular(10),
                  border: pw.Border.all(color: _border),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: <pw.Widget>[
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Text(
                          labels.reportTitle,
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: _darkText,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          '${labels.generatedOn}: $dateText',
                          style: pw.TextStyle(fontSize: 9, color: _mutedText),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: pw.BoxDecoration(
                        color: _accent,
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Text(
                        'OFFLINE REPORT',
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // Section 1: Biometrics & Daily Targets
              _sectionHeader(labels.biometricsSection),
              pw.SizedBox(height: 6),
              if (profile == null)
                pw.Text(labels.noDataLabel,
                    style: pw.TextStyle(fontSize: 10, color: _mutedText))
              else
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _border),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: <pw.Widget>[
                      _kvBlock(
                        labels.currentWeightLabel,
                        '${profile.currentWeightKg.toStringAsFixed(1)} kg',
                      ),
                      _kvBlock(
                        labels.targetWeightLabel,
                        '${profile.targetWeightKg.toStringAsFixed(1)} kg',
                      ),
                      _kvBlock(
                        labels.goalLabel,
                        '${profile.goal.toUpperCase()} (${profile.heightCm.round()} cm · ${profile.age}y)',
                      ),
                      _kvBlock(
                        labels.dailyTargetsLabel,
                        '${profile.dailyCalories.round()} kcal | '
                        'P ${profile.proteinGrams.round()}g · '
                        'C ${profile.carbsGrams.round()}g · '
                        'F ${profile.fatsGrams.round()}g',
                      ),
                    ],
                  ),
                ),
              pw.SizedBox(height: 14),

              // Section 2: 30-day Adherence & Averages
              _sectionHeader(labels.adherenceSection),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _border),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: <pw.Widget>[
                    _kvBlock(
                      labels.streakLabel,
                      '${analytics.currentStreakDays} d (${analytics.last30Days.loggedDays}/30)',
                    ),
                    _kvBlock(
                      labels.avgCaloriesLabel,
                      '${analytics.last30Days.avgCalories.round()} kcal',
                    ),
                    _kvBlock(
                      labels.avgMacrosLabel,
                      '${analytics.last30Days.avgProteinGrams.round()}g / '
                      '${analytics.last30Days.avgCarbsGrams.round()}g / '
                      '${analytics.last30Days.avgFatsGrams.round()}g',
                    ),
                    _kvBlock(
                      labels.avgSodiumLabel,
                      '${analytics.last30Days.avgSodiumMg.round()} mg',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // Section 3: Weight Curve & Projection
              _sectionHeader(labels.weightSection),
              pw.SizedBox(height: 6),
              if (projection?.estimatedGoalDate != null)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Text(
                    '${labels.estimatedGoalDateLabel}: '
                    '${formatIsoDate(projection!.estimatedGoalDate!)} '
                    '(${projection.weeklyRateKg.toStringAsFixed(2)} kg/wk)',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: _accent,
                    ),
                  ),
                ),
              if (recentWeights.isEmpty)
                pw.Text(labels.noDataLabel,
                    style: pw.TextStyle(fontSize: 10, color: _mutedText))
              else
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: _darkText,
                  ),
                  cellStyle: pw.TextStyle(fontSize: 9, color: _darkText),
                  headerDecoration: pw.BoxDecoration(color: _surface),
                  border: pw.TableBorder.all(color: _border, width: 0.6),
                  headers: <String>[labels.dateHeader, labels.weightHeader],
                  data: recentWeights
                      .map(
                        (WeightLog w) => <String>[
                          w.logDate,
                          w.weightKg.toStringAsFixed(1),
                        ],
                      )
                      .toList(),
                ),
              pw.SizedBox(height: 14),

              // Section 4: Body Measurements
              _sectionHeader(labels.measurementsSection),
              pw.SizedBox(height: 6),
              if (recentMeasurements.isEmpty)
                pw.Text(labels.noDataLabel,
                    style: pw.TextStyle(fontSize: 10, color: _mutedText))
              else
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: _darkText,
                  ),
                  cellStyle: pw.TextStyle(fontSize: 9, color: _darkText),
                  headerDecoration: pw.BoxDecoration(color: _surface),
                  border: pw.TableBorder.all(color: _border, width: 0.6),
                  headers: <String>[
                    labels.dateHeader,
                    labels.waistHeader,
                    labels.neckHeader,
                    labels.bodyFatHeader,
                  ],
                  data: recentMeasurements
                      .map(
                        (BodyMeasurement m) => <String>[
                          m.logDate,
                          m.waistCm?.toStringAsFixed(1) ?? '--',
                          m.neckCm?.toStringAsFixed(1) ?? '--',
                          m.estimatedBodyFatPct != null
                              ? '${m.estimatedBodyFatPct!.toStringAsFixed(1)}%'
                              : '--',
                        ],
                      )
                      .toList(),
                ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Writes [bytes] to `macrolab_report_YYYY-MM-DD.pdf` in Downloads or
  /// Documents and returns the resulting [File].
  static Future<File> saveReportToFile(
    Uint8List bytes, {
    Directory? directory,
  }) async {
    Directory targetDir;
    if (directory != null) {
      targetDir = directory;
    } else {
      Directory? downloads;
      try {
        downloads = await getDownloadsDirectory();
      } catch (e, st) {
        AppLogger.warning(
          'PdfReportGenerator',
          'Downloads directory unavailable; falling back to app documents',
          error: e,
        );
        AppLogger.error('PdfReportGenerator', e, st);
        downloads = null;
      }
      targetDir = downloads ?? await getApplicationDocumentsDirectory();
    }

    await targetDir.create(recursive: true);
    final String fileName =
        'macrolab_report_${formatIsoDate(DateTime.now())}.pdf';
    final File file = File(p.join(targetDir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static pw.Widget _sectionHeader(String title) {
    return pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
        color: _darkText,
      ),
    );
  }

  static pw.Widget _kvBlock(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text(label, style: pw.TextStyle(fontSize: 8, color: _mutedText)),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: pw.FontWeight.bold,
            color: _darkText,
          ),
        ),
      ],
    );
  }
}
