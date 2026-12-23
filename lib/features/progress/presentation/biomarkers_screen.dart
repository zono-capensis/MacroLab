import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/features/progress/domain/biomarker_analytics.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/progress/presentation/widgets/biomarkers_summary_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Dedicated offline-first screen for logging clinical laboratory biomarkers,
/// inspecting Low / In Range / High reference badges, and cross-charting lab
/// evolution against daily nutrition or body weight over the same date span.
class BiomarkersScreen extends ConsumerStatefulWidget {
  const BiomarkersScreen({super.key});

  @override
  ConsumerState<BiomarkersScreen> createState() => _BiomarkersScreenState();
}

class _BiomarkersScreenState extends ConsumerState<BiomarkersScreen> {
  String? _selectedSeriesKey;
  CorrelationMetric _selectedMetric = CorrelationMetric.saturatedFatGrams;
  bool _userPickedMetric = false;

  String _presetLabel(AppLocalizations l10n, BiomarkerPreset preset) {
    return switch (preset) {
      BiomarkerPreset.fastingGlucose => l10n.biomarkerPresetFastingGlucose,
      BiomarkerPreset.hba1c => l10n.biomarkerPresetHba1c,
      BiomarkerPreset.totalCholesterol => l10n.biomarkerPresetTotalCholesterol,
      BiomarkerPreset.ldl => l10n.biomarkerPresetLdl,
      BiomarkerPreset.hdl => l10n.biomarkerPresetHdl,
      BiomarkerPreset.triglycerides => l10n.biomarkerPresetTriglycerides,
      BiomarkerPreset.vitaminD => l10n.biomarkerPresetVitaminD,
      BiomarkerPreset.ferritin => l10n.biomarkerPresetFerritin,
      BiomarkerPreset.custom => l10n.biomarkerPresetCustom,
    };
  }

  String _metricLabel(AppLocalizations l10n, CorrelationMetric metric) {
    return switch (metric) {
      CorrelationMetric.weightKg => l10n.currentWeight,
      CorrelationMetric.saturatedFatGrams => l10n.saturatedFat,
      CorrelationMetric.carbsGrams => l10n.carbs,
      CorrelationMetric.fiberGrams => l10n.fiber,
      CorrelationMetric.sodiumMg => l10n.sodium,
      CorrelationMetric.calories => l10n.calories,
      CorrelationMetric.vitaminDMcg => l10n.vitaminD,
      CorrelationMetric.ironMg => l10n.iron,
    };
  }

  String _fmtValue(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);

  Future<void> _openEditorSheet({Biomarker? existing}) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final BiomarkersCompanion? companion =
        await showModalBottomSheet<BiomarkersCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return _BiomarkerEditorSheet(
          existing: existing,
          presetLabelBuilder: (BiomarkerPreset p) => _presetLabel(l10n, p),
        );
      },
    );

    if (companion == null) {
      return;
    }

    final dao = ref.read(biomarkerDaoProvider);
    if (existing != null) {
      await dao.updateBiomarker(existing.id, companion);
    } else {
      await dao.addBiomarker(companion);
    }

    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.biomarkerSavedMessage)));
    }
  }

  Future<void> _confirmDelete(Biomarker entry) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteBiomarkerTitle),
          content: Text(l10n.deleteBiomarkerConfirm),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(biomarkerDaoProvider).deleteBiomarker(entry.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.biomarkerDeletedMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final AsyncValue<List<Biomarker>> biomarkersAsync =
        ref.watch(biomarkersProvider);
    final List<DailyLogWithFood> nutritionLogs =
        ref.watch(biomarkerNutritionLogsProvider).valueOrNull ??
            const <DailyLogWithFood>[];
    final List<WeightLog> weightLogs =
        ref.watch(weightHistoryProvider).valueOrNull ?? const <WeightLog>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.clinicalBiomarkersTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditorSheet(),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addBiomarker),
      ),
      body: biomarkersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.dashboardError, textAlign: TextAlign.center),
          ),
        ),
        data: (List<Biomarker> allBiomarkers) {
          if (allBiomarkers.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.biotech_outlined,
                      size: 52,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.noBiomarkersYet,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          // Group distinct biomarker series for the cross-chart selector.
          final Map<String, List<Biomarker>> grouped =
              <String, List<Biomarker>>{};
          for (final Biomarker entry in allBiomarkers) {
            final String key = BiomarkerAnalytics.seriesKeyFor(entry);
            grouped.putIfAbsent(key, () => <Biomarker>[]).add(entry);
          }

          final List<String> seriesKeys = grouped.keys.toList();
          final String activeSeriesKey =
              (_selectedSeriesKey != null && grouped.containsKey(_selectedSeriesKey))
                  ? _selectedSeriesKey!
                  : seriesKeys.first;

          final List<Biomarker> activeSeries = grouped[activeSeriesKey]!;
          final CorrelationMetric activeMetric = _userPickedMetric
              ? _selectedMetric
              : BiomarkerPreset.fromTypeKey(activeSeries.first.type)
                  .suggestedMetric;

          final BiomarkerCrossChartData? chartData =
              BiomarkerAnalytics.buildCrossMetricSeries(
            biomarkerSeries: activeSeries,
            metric: activeMetric,
            dailyLogs: nutritionLogs,
            weightLogs: weightLogs,
          );

          // Latest status summary across distinct markers.
          int inRangeCount = 0;
          int lowCount = 0;
          int highCount = 0;
          for (final List<Biomarker> series in grouped.values) {
            final BiomarkerRangeStatus status =
                BiomarkerAnalytics.classifyBiomarker(series.first);
            switch (status) {
              case BiomarkerRangeStatus.inRange:
                inRangeCount++;
              case BiomarkerRangeStatus.low:
                lowCount++;
              case BiomarkerRangeStatus.high:
                highCount++;
              case BiomarkerRangeStatus.unclassified:
                break;
            }
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatusCountTile(
                          label: l10n.biomarkerStatusInRange,
                          count: inRangeCount,
                          color: macroColors.calories,
                        ),
                      ),
                      Expanded(
                        child: _StatusCountTile(
                          label: l10n.biomarkerStatusLow,
                          count: lowCount,
                          color: macroColors.carbs,
                        ),
                      ),
                      Expanded(
                        child: _StatusCountTile(
                          label: l10n.biomarkerStatusHigh,
                          count: highCount,
                          color: macroColors.excess,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (chartData != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l10n.biomarkerCrossChartTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.biomarkerCrossChartHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: ValueKey<String>('bio_$activeSeriesKey'),
                                initialValue: activeSeriesKey,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.biomarkerSelectSeriesLabel,
                                  isDense: true,
                                ),
                                items: seriesKeys.map((String key) {
                                  final Biomarker sample = grouped[key]!.first;
                                  return DropdownMenuItem<String>(
                                    value: key,
                                    child: Text(
                                      sample.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (String? nextKey) {
                                  if (nextKey == null) {
                                    return;
                                  }
                                  setState(() {
                                    _selectedSeriesKey = nextKey;
                                    _userPickedMetric = false;
                                    _selectedMetric =
                                        BiomarkerPreset.fromTypeKey(
                                      grouped[nextKey]!.first.type,
                                    ).suggestedMetric;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<CorrelationMetric>(
                                key: ValueKey<CorrelationMetric>(activeMetric),
                                initialValue: activeMetric,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.biomarkerCompareMetricLabel,
                                  isDense: true,
                                ),
                                items: CorrelationMetric.values
                                    .map(
                                      (CorrelationMetric m) =>
                                          DropdownMenuItem<CorrelationMetric>(
                                        value: m,
                                        child: Text(
                                          _metricLabel(l10n, m),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (CorrelationMetric? nextMetric) {
                                  if (nextMetric == null) {
                                    return;
                                  }
                                  setState(() {
                                    _selectedMetric = nextMetric;
                                    _userPickedMetric = true;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: <Widget>[
                            _LegendChip(
                              color: macroColors.protein,
                              label:
                                  '${chartData.seriesLabel} · ${l10n.biomarkerLatestValueLabel(_fmtValue(chartData.latestBiomarker!.value), chartData.biomarkerUnit)}',
                            ),
                            if (chartData.averageMetricInPeriod != null)
                              _LegendChip(
                                color: macroColors.carbs,
                                dashed: true,
                                label:
                                    '${_metricLabel(l10n, activeMetric)} · ${l10n.biomarkerPeriodAvgLabel(_fmtValue(chartData.averageMetricInPeriod!), activeMetric.unitLabel)}',
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 190,
                          child: _CrossMetricLineChart(
                            data: chartData,
                            biomarkerColor: macroColors.protein,
                            metricColor: macroColors.carbs,
                            metricLabel: _metricLabel(l10n, activeMetric),
                          ),
                        ),
                        if (chartData.metricPoints.isEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            l10n.biomarkerNoMetricLogsInPeriod(
                              _metricLabel(l10n, activeMetric),
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              for (final Biomarker entry in allBiomarkers) ...<Widget>[
                _BiomarkerHistoryCard(
                  biomarker: entry,
                  onEdit: () => _openEditorSheet(existing: entry),
                  onDelete: () => _confirmDelete(entry),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatusCountTile extends StatelessWidget {
  const _StatusCountTile({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '$count',
          style: theme.textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
            fontFeatures: kTabularFigures,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 12,
          height: dashed ? 3 : 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontFeatures: kTabularFigures,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

class _CrossMetricLineChart extends StatelessWidget {
  const _CrossMetricLineChart({
    required this.data,
    required this.biomarkerColor,
    required this.metricColor,
    required this.metricLabel,
  });

  final BiomarkerCrossChartData data;
  final Color biomarkerColor;
  final Color metricColor;
  final String metricLabel;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final List<FlSpot> bioSpots = data.biomarkerPoints
        .map(
          (DatedMetricPoint p) => FlSpot(
            data.dayOffset(p.date),
            data.normalizeBiomarker(p.value),
          ),
        )
        .toList();

    final List<FlSpot> metricSpots = data.metricPoints
        .map(
          (DatedMetricPoint p) => FlSpot(
            data.dayOffset(p.date),
            data.normalizeMetric(p.value),
          ),
        )
        .toList();

    final double maxX = data.totalSpanDays;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: 0,
        maxY: 100,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (_) => FlLine(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: maxX,
              getTitlesWidget: (double value, TitleMeta meta) {
                if ((value - 0).abs() < 0.01) {
                  return Text(
                    formatIsoDate(data.startDate).substring(5),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: kTabularFigures,
                        ),
                  );
                }
                if ((value - maxX).abs() < 0.01) {
                  return Text(
                    formatIsoDate(data.endDate).substring(5),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: kTabularFigures,
                        ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (List<LineBarSpot> spots) {
              return spots.map((LineBarSpot spot) {
                if (spot.barIndex == 0 &&
                    spot.spotIndex < data.biomarkerPoints.length) {
                  final DatedMetricPoint pt =
                      data.biomarkerPoints[spot.spotIndex];
                  return LineTooltipItem(
                    '${pt.dateIso}\n${data.seriesLabel}: ${_fmt(pt.value)} ${data.biomarkerUnit}',
                    TextStyle(
                      color: biomarkerColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  );
                }
                if (spot.barIndex == 1 &&
                    spot.spotIndex < data.metricPoints.length) {
                  final DatedMetricPoint pt = data.metricPoints[spot.spotIndex];
                  return LineTooltipItem(
                    '${pt.dateIso}\n$metricLabel: ${_fmt(pt.value)} ${data.metric.unitLabel}',
                    TextStyle(
                      color: metricColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  );
                }
                return null;
              }).toList();
            },
          ),
        ),
        lineBarsData: <LineChartBarData>[
          LineChartBarData(
            spots: bioSpots,
            isCurved: bioSpots.length > 2,
            color: biomarkerColor,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: biomarkerColor.withValues(alpha: 0.10),
            ),
          ),
          if (metricSpots.isNotEmpty)
            LineChartBarData(
              spots: metricSpots,
              isCurved: metricSpots.length > 2,
              color: metricColor,
              barWidth: 2,
              dashArray: <int>[6, 4],
              dotData: FlDotData(show: metricSpots.length <= 12),
            ),
        ],
      ),
    );
  }
}

class _BiomarkerHistoryCard extends StatelessWidget {
  const _BiomarkerHistoryCard({
    required this.biomarker,
    required this.onEdit,
    required this.onDelete,
  });

  final Biomarker biomarker;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final BiomarkerRangeStatus status =
        BiomarkerAnalytics.classifyBiomarker(biomarker);
    final String refRange = BiomarkerAnalytics.formatReferenceRange(
      referenceMin: biomarker.referenceMin,
      referenceMax: biomarker.referenceMax,
      unit: biomarker.unit,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        biomarker.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        refRange.isNotEmpty
                            ? '${biomarker.measuredAt} · ${l10n.biomarkerReferenceRangeLabel(refRange)}'
                            : biomarker.measuredAt,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_fmt(biomarker.value)} ${biomarker.unit}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                const SizedBox(width: 8),
                BiomarkerStatusBadge(status: status),
                IconButton(
                  tooltip: l10n.editBiomarker,
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: l10n.delete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: colorScheme.error,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
            if (biomarker.notes != null &&
                biomarker.notes!.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                biomarker.notes!.trim(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BiomarkerEditorSheet extends StatefulWidget {
  const _BiomarkerEditorSheet({
    this.existing,
    required this.presetLabelBuilder,
  });

  final Biomarker? existing;
  final String Function(BiomarkerPreset) presetLabelBuilder;

  @override
  State<_BiomarkerEditorSheet> createState() => _BiomarkerEditorSheetState();
}

class _BiomarkerEditorSheetState extends State<_BiomarkerEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late BiomarkerPreset _preset;
  late TextEditingController _nameController;
  late TextEditingController _valueController;
  late TextEditingController _unitController;
  late TextEditingController _refMinController;
  late TextEditingController _refMaxController;
  late TextEditingController _notesController;
  late DateTime _measuredDate;

  String _fmt(double? v) {
    if (v == null) {
      return '';
    }
    return v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
  }

  @override
  void initState() {
    super.initState();
    final Biomarker? existing = widget.existing;
    if (existing != null) {
      _preset = BiomarkerPreset.fromTypeKey(existing.type);
      _nameController = TextEditingController(text: existing.name);
      _valueController = TextEditingController(text: _fmt(existing.value));
      _unitController = TextEditingController(text: existing.unit);
      _refMinController =
          TextEditingController(text: _fmt(existing.referenceMin));
      _refMaxController =
          TextEditingController(text: _fmt(existing.referenceMax));
      _notesController = TextEditingController(text: existing.notes ?? '');
      _measuredDate =
          DateTime.tryParse(existing.measuredAt) ?? DateTime.now();
    } else {
      _preset = BiomarkerPreset.fastingGlucose;
      _nameController = TextEditingController(
        text: widget.presetLabelBuilder(_preset),
      );
      _valueController = TextEditingController();
      _unitController = TextEditingController(text: _preset.defaultUnit);
      _refMinController =
          TextEditingController(text: _fmt(_preset.defaultMin));
      _refMaxController =
          TextEditingController(text: _fmt(_preset.defaultMax));
      _notesController = TextEditingController();
      _measuredDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    _unitController.dispose();
    _refMinController.dispose();
    _refMaxController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _applyPreset(BiomarkerPreset preset) {
    setState(() {
      _preset = preset;
      if (preset != BiomarkerPreset.custom) {
        _nameController.text = widget.presetLabelBuilder(preset);
      } else {
        _nameController.clear();
      }
      _unitController.text = preset.defaultUnit;
      _refMinController.text = _fmt(preset.defaultMin);
      _refMaxController.text = _fmt(preset.defaultMax);
    });
  }

  double? _parseOptionalDouble(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return double.tryParse(trimmed.replaceAll(',', '.'));
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _measuredDate,
      firstDate: DateTime(2015),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _measuredDate = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final double value = _parseOptionalDouble(_valueController.text)!;
    final double? refMin = _parseOptionalDouble(_refMinController.text);
    final double? refMax = _parseOptionalDouble(_refMaxController.text);
    final String notes = _notesController.text.trim();

    Navigator.of(context).pop(
      BiomarkersCompanion(
        type: Value<String>(_preset.typeKey),
        name: Value<String>(_nameController.text.trim()),
        value: Value<double>(value),
        unit: Value<String>(_unitController.text.trim()),
        referenceMin: Value<double?>(refMin),
        referenceMax: Value<double?>(refMax),
        measuredAt: Value<String>(formatIsoDate(_measuredDate)),
        notes: Value<String?>(notes.isNotEmpty ? notes : null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final EdgeInsets viewInsets = MediaQuery.of(context).viewInsets;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, viewInsets.bottom + 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                widget.existing == null
                    ? l10n.addBiomarker
                    : l10n.editBiomarker,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<BiomarkerPreset>(
                key: ValueKey<BiomarkerPreset>(_preset),
                initialValue: _preset,
                decoration: InputDecoration(
                  labelText: l10n.biomarkerTypeLabel,
                ),
                items: BiomarkerPreset.values
                    .map(
                      (BiomarkerPreset p) => DropdownMenuItem<BiomarkerPreset>(
                        value: p,
                        child: Text(widget.presetLabelBuilder(p)),
                      ),
                    )
                    .toList(),
                onChanged: (BiomarkerPreset? next) {
                  if (next != null) {
                    _applyPreset(next);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.biomarkerNameLabel,
                ),
                validator: (String? v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.validationRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _valueController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.biomarkerValueLabel,
                      ),
                      validator: (String? v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.validationRequired;
                        }
                        final double? parsed = _parseOptionalDouble(v);
                        if (parsed == null) {
                          return l10n.validationInvalidNumber;
                        }
                        if (parsed < 0) {
                          return l10n.validationNonNegativeNumber;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _unitController,
                      decoration: InputDecoration(
                        labelText: l10n.biomarkerUnitLabel,
                      ),
                      validator: (String? v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.validationRequired;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _refMinController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.biomarkerRefMinLabel,
                      ),
                      validator: (String? v) {
                        if (v == null || v.trim().isEmpty) {
                          return null;
                        }
                        return _parseOptionalDouble(v) == null
                            ? l10n.validationInvalidNumber
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _refMaxController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.biomarkerRefMaxLabel,
                      ),
                      validator: (String? v) {
                        if (v == null || v.trim().isEmpty) {
                          return null;
                        }
                        return _parseOptionalDouble(v) == null
                            ? l10n.validationInvalidNumber
                            : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  '${l10n.biomarkerDateLabel}: ${formatIsoDate(_measuredDate)}',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: l10n.biomarkerNotesLabel,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submit,
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
