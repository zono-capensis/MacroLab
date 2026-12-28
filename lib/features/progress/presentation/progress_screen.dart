import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/daily_log_dao.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/domain/adaptive_energy_engine.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/health_connect_service.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/features/onboarding/onboarding_controller.dart';
import 'package:macrolab/features/progress/data/pdf_report_generator.dart';
import 'package:macrolab/features/progress/domain/adherence_analytics.dart';
import 'package:macrolab/features/progress/domain/predictive_analytics_engine.dart';
import 'package:macrolab/features/progress/presentation/progress_providers.dart';
import 'package:macrolab/features/progress/presentation/widgets/adaptive_coaching_card.dart';
import 'package:macrolab/features/progress/presentation/widgets/adaptive_energy_card.dart';
import 'package:macrolab/features/progress/presentation/widgets/adherence_analytics_section.dart';
import 'package:macrolab/features/progress/presentation/widgets/biomarkers_summary_card.dart';
import 'package:macrolab/features/progress/presentation/widgets/body_measurements_section.dart';
import 'package:macrolab/features/progress/presentation/widgets/goal_projection_card.dart';
import 'package:macrolab/features/progress/presentation/widgets/pattern_insights_card.dart';
import 'package:macrolab/features/progress/presentation/widgets/top_contributors_card.dart';
import 'package:macrolab/features/workouts/presentation/widgets/formlab_profile_sync_sheet.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Progress tracking screen with weight summary, interactive `fl_chart` trend,
/// quick weight logging, and deletable history list.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  Future<void> _openLogWeightSheet(
    BuildContext context,
    WidgetRef ref,
    double? suggestedWeight,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ({double weightKg, String? note})? result =
        await showModalBottomSheet<({double weightKg, String? note})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return _LogWeightSheet(initialWeightKg: suggestedWeight);
      },
    );

    if (result == null) {
      return;
    }

    final String todayIso = formatIsoDate(DateTime.now());
    await ref.read(weightLogDaoProvider).addWeightLog(
          WeightLogsCompanion.insert(
            logDate: todayIso,
            weightKg: result.weightKg,
            note: result.note != null && result.note!.isNotEmpty
                ? Value<String>(result.note!)
                : const Value<String>.absent(),
          ),
        );

    final UserProfile? profile = await ref.read(userProfileDaoProvider).getProfile();
    if (profile != null) {
      await ref.read(userProfileDaoProvider).upsertProfile(
            UserProfilesCompanion(
              id: Value<int>(profile.id),
              currentWeightKg: Value<double>(result.weightKg),
            ),
          );
    }

    if (ref.read(appPreferencesProvider).healthConnectEnabled) {
      unawaited(
        ref
            .read(healthConnectServiceProvider)
            .writeWeightKg(result.weightKg, DateTime.now()),
      );
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.weightLoggedMessage)),
        );
    }
  }

  Future<void> _confirmDeleteWeight(
    BuildContext context,
    WidgetRef ref,
    WeightLog entry,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteWeightTitle),
          content: Text(l10n.deleteWeightConfirm),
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
      await ref.read(weightLogDaoProvider).deleteWeightLog(entry.id);
    }
  }

  Future<void> _exportPdfReport(
    BuildContext context,
    WidgetRef ref, {
    required UserProfile? profile,
    required AdherenceAnalyticsReport analytics,
    required List<WeightLog> history,
    required List<BodyMeasurement> measurements,
    required GoalProjectionResult? projection,
  }) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String languageCode = Localizations.localeOf(context).languageCode;

    try {
      final Uint8List bytes = await PdfReportGenerator.generateReportBytes(
        profile: profile,
        analytics: analytics,
        weightHistory: history,
        measurements: measurements,
        projection: projection,
        languageCode: languageCode,
      );

      final String fileName =
          'macrolab_report_${formatIsoDate(DateTime.now())}.pdf';
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        await Printing.sharePdf(bytes: bytes, filename: fileName);
      } else {
        final File saved = await PdfReportGenerator.saveReportToFile(bytes);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('${l10n.pdfReportSavedMessage}: ${saved.path}'),
              ),
            );
        }
      }
    } catch (e, st) {
      AppLogger.error(
        'ProgressScreen',
        e,
        st,
        'Failed exporting PDF progress report',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.pdfReportError)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AsyncValue<UserProfile?> profileAsync = ref.watch(userProfileProvider);
    final AsyncValue<List<WeightLog>> historyAsync =
        ref.watch(weightHistoryProvider);
    final List<BodyMeasurement> measurements =
        ref.watch(bodyMeasurementsProvider).valueOrNull ??
            const <BodyMeasurement>[];
    final List<Biomarker> biomarkers =
        ref.watch(biomarkersProvider).valueOrNull ?? const <Biomarker>[];
    final AdaptiveCoachingRecommendation? coaching =
        ref.watch(adaptiveCoachingProvider);
    final AdaptiveEnergyEstimate? adaptiveEnergy =
        ref.watch(adaptiveEnergyProvider);
    final AdherenceAnalyticsReport analyticsReport =
        ref.watch(adherenceAnalyticsProvider);
    final GoalProjectionResult? projection = ref.watch(goalProjectionProvider);
    final int simulatedDelta = ref.watch(simulatedCalorieDeltaProvider);
    final List<LocalPatternInsight> patternInsights =
        ref.watch(localPatternInsightsProvider);
    final DateTime? lastFormLabProfileSyncAt = ref.watch(
      appPreferencesProvider.select(
        (AppPreferences prefs) => prefs.lastFormLabProfileSyncAt,
      ),
    );
    final bool useNetCarbs = ref.watch(
      appPreferencesProvider.select((AppPreferences prefs) => prefs.useNetCarbs),
    );
    final int contributorsWindow = ref.watch(topContributorsWindowProvider);
    final ContributorNutrient contributorsNutrient =
        ref.watch(topContributorsNutrientProvider);
    final TopNutrientContributorsReport? contributorsReport =
        ref.watch(topContributorsProvider).valueOrNull;
    final UserProfile? profile = profileAsync.valueOrNull;

    final List<WeightLog> currentList =
        historyAsync.valueOrNull ?? const <WeightLog>[];
    final double? suggestedWeight = currentList.isNotEmpty
        ? currentList.last.weightKg
        : profile?.currentWeightKg;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.progress),
        actions: <Widget>[
          Semantics(
            button: true,
            label: l10n.exportPdfReport,
            child: IconButton(
              tooltip: l10n.exportPdfReport,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _exportPdfReport(
                context,
                ref,
                profile: profile,
                analytics: analyticsReport,
                history: currentList,
                measurements: measurements,
                projection: projection,
              ),
            ),
          ),
          Semantics(
            button: true,
            label: l10n.settings,
            child: IconButton(
              tooltip: l10n.settings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.go(AppRoutes.settings),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openLogWeightSheet(context, ref, suggestedWeight),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.logWeight),
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.dashboardError, textAlign: TextAlign.center),
          ),
        ),
        data: (List<WeightLog> history) {
          final List<WeightLog> reversedHistory = history.reversed.toList();

          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: _WeightSummaryCard(
                    profile: profile,
                    history: history,
                  ),
                ),
              ),
              if (profile != null && coaching != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: AdaptiveCoachingCard(
                      profile: profile,
                      recommendation: coaching,
                    ),
                  ),
                ),
              if (profile != null && adaptiveEnergy != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: AdaptiveEnergyCard(
                      profile: profile,
                      estimate: adaptiveEnergy,
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: _WeightTrendChartCard(
                    history: history,
                    targetWeightKg: profile?.targetWeightKg,
                    projectedPoints: projection?.futurePoints ??
                        const <ProjectedWeightPoint>[],
                  ),
                ),
              ),
              if (projection != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverToBoxAdapter(
                    child: GoalProjectionCard(
                      projection: projection,
                      history: history,
                      simulatedDelta: simulatedDelta,
                      onSimulatedDeltaChanged: (int value) {
                        ref.read(simulatedCalorieDeltaProvider.notifier).state =
                            value;
                      },
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: PatternInsightsCard(insights: patternInsights),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: BodyMeasurementsSection(
                    profile: profile,
                    measurements: measurements,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: BiomarkersSummaryCard(
                    biomarkers: biomarkers,
                    onOpenBiomarkers: () => context.push(AppRoutes.biomarkers),
                  ),
                ),
              ),
              if (profile != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverToBoxAdapter(
                    child: FormLabProfileSyncCard(
                      lastSyncedAt: lastFormLabProfileSyncAt,
                      onSendTap: () {
                        showFormLabProfileSyncSheet(
                          context,
                          profile: profile,
                          weightHistory: history,
                          measurements: measurements,
                        );
                      },
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: AdherenceAnalyticsSection(
                    report: analyticsReport,
                    profile: profile,
                    useNetCarbs: useNetCarbs,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: TopContributorsCard(
                    windowDays: contributorsWindow,
                    selectedNutrient: contributorsNutrient,
                    report: contributorsReport,
                    onWindowChanged: (int days) {
                      ref.read(topContributorsWindowProvider.notifier).state =
                          days;
                    },
                    onNutrientChanged: (ContributorNutrient nutrient) {
                      ref.read(topContributorsNutrientProvider.notifier).state =
                          nutrient;
                    },
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.weightHistory,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              if (reversedHistory.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverToBoxAdapter(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          l10n.noWeightLogsYet,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverToBoxAdapter(
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: <Widget>[
                          for (int i = 0;
                              i < reversedHistory.length;
                              i++) ...<Widget>[
                            if (i > 0)
                              Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant,
                              ),
                            _WeightHistoryTile(
                              entry: reversedHistory[i],
                              onDelete: () => _confirmDeleteWeight(
                                context,
                                ref,
                                reversedHistory[i],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _WeightSummaryCard extends StatelessWidget {
  const _WeightSummaryCard({
    required this.profile,
    required this.history,
  });

  final UserProfile? profile;
  final List<WeightLog> history;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    final double? startWeight = history.isNotEmpty
        ? history.first.weightKg
        : profile?.currentWeightKg;
    final double? currentWeight = history.isNotEmpty
        ? history.last.weightKg
        : profile?.currentWeightKg;
    final double? targetWeight = profile?.targetWeightKg;

    final double? delta = (startWeight != null && currentWeight != null)
        ? currentWeight - startWeight
        : null;

    double? progress;
    if (startWeight != null && currentWeight != null && targetWeight != null) {
      final double totalDistance = (targetWeight - startWeight).abs();
      if (totalDistance < 0.05) {
        progress = (currentWeight - targetWeight).abs() < 0.2 ? 1.0 : 0.0;
      } else {
        final bool losing = targetWeight < startWeight;
        final double moved =
            losing ? (startWeight - currentWeight) : (currentWeight - startWeight);
        progress = (moved / totalDistance).clamp(0.0, 1.0);
      }
    }

    String formatWeight(double? value) =>
        value == null ? '—' : '${value.toStringAsFixed(1)} ${l10n.kgUnit}';

    String formatDelta(double? value) {
      if (value == null) {
        return '—';
      }
      final String sign = value > 0 ? '+' : '';
      return '$sign${value.toStringAsFixed(1)} ${l10n.kgUnit}';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: _WeightMetric(
                    label: l10n.startingWeight,
                    value: formatWeight(startWeight),
                  ),
                ),
                Expanded(
                  child: _WeightMetric(
                    label: l10n.currentWeight,
                    value: formatWeight(currentWeight),
                    valueColor: colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _WeightMetric(
                    label: l10n.targetWeight,
                    value: formatWeight(targetWeight),
                  ),
                ),
                Expanded(
                  child: _WeightMetric(
                    label: l10n.weightChange,
                    value: formatDelta(delta),
                    valueColor: macroColors.calories,
                  ),
                ),
              ],
            ),
            if (progress != null) ...<Widget>[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    l10n.weightProgressLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeightMetric extends StatelessWidget {
  const _WeightMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeightTrendChartCard extends StatelessWidget {
  const _WeightTrendChartCard({
    required this.history,
    required this.targetWeightKg,
    this.projectedPoints = const <ProjectedWeightPoint>[],
  });

  final List<WeightLog> history;
  final double? targetWeightKg;
  final List<ProjectedWeightPoint> projectedPoints;

  String _shortDate(String isoDate, String localeTag) {
    final DateTime? parsed = DateTime.tryParse(isoDate);
    if (parsed == null) {
      return isoDate;
    }
    return DateFormat.MMMd(localeTag).format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String localeTag = Localizations.localeOf(context).toLanguageTag();

    if (history.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              Icon(
                Icons.show_chart_rounded,
                size: 44,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noWeightLogsYet,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final List<FlSpot> spots = <FlSpot>[
      for (int i = 0; i < history.length; i++)
        FlSpot(i.toDouble(), history[i].weightKg),
    ];
    final List<FlSpot> projectedSpots = projectedPoints.isEmpty
        ? const <FlSpot>[]
        : <FlSpot>[
            FlSpot((history.length - 1).toDouble(), history.last.weightKg),
            for (int i = 0; i < projectedPoints.length; i++)
              FlSpot(
                (history.length + i).toDouble(),
                projectedPoints[i].weightKg,
              ),
          ];

    double minWeight = history.first.weightKg;
    double maxWeight = history.first.weightKg;
    for (final WeightLog entry in history) {
      minWeight = math.min(minWeight, entry.weightKg);
      maxWeight = math.max(maxWeight, entry.weightKg);
    }
    for (final ProjectedWeightPoint pt in projectedPoints) {
      minWeight = math.min(minWeight, pt.weightKg);
      maxWeight = math.max(maxWeight, pt.weightKg);
    }
    if (targetWeightKg != null) {
      minWeight = math.min(minWeight, targetWeightKg!);
      maxWeight = math.max(maxWeight, targetWeightKg!);
    }

    final double span = math.max(maxWeight - minWeight, 2.0);
    final double padding = math.max(span * 0.18, 0.8);
    final double minY = (minWeight - padding).floorToDouble();
    final double maxY = (maxWeight + padding).ceilToDouble();
    final double yInterval = math.max(((maxY - minY) / 4).ceilToDouble(), 1.0);

    final int totalPointCount = history.length + projectedPoints.length;
    final double minX = totalPointCount == 1 ? -0.5 : 0.0;
    final double maxX =
        totalPointCount == 1 ? 0.5 : (totalPointCount - 1).toDouble();
    final double xInterval =
        math.max((totalPointCount / 4).ceilToDouble(), 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.weightTrend,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              label: l10n.semanticsWeightChart(
                history.length,
                history.last.weightKg.toStringAsFixed(1),
                (targetWeightKg ?? history.last.weightKg).toStringAsFixed(1),
              ),
              child: SizedBox(
                height: 220,
                child: LineChart(
                LineChartData(
                  minX: minX,
                  maxX: maxX,
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: yInterval,
                    getDrawingHorizontalLine: (double value) => FlLine(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        interval: yInterval,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              value.toStringAsFixed(0),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: xInterval,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final int idx = value.round();
                          if (value != idx.toDouble() ||
                              idx < 0 ||
                              idx >= totalPointCount) {
                            return const SizedBox.shrink();
                          }
                          final String label = idx < history.length
                              ? _shortDate(history[idx].logDate, localeTag)
                              : DateFormat.MMMd(localeTag).format(
                                  projectedPoints[idx - history.length].date,
                                );
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: idx < history.length
                                    ? colorScheme.onSurfaceVariant
                                    : macroColors.carbs,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  extraLinesData: targetWeightKg == null
                      ? const ExtraLinesData()
                      : ExtraLinesData(
                          horizontalLines: <HorizontalLine>[
                            HorizontalLine(
                              y: targetWeightKg!,
                              color: macroColors.calories,
                              strokeWidth: 1.5,
                              dashArray: <int>[6, 4],
                              label: HorizontalLineLabel(
                                show: true,
                                alignment: Alignment.topRight,
                                padding: const EdgeInsets.only(bottom: 2),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: macroColors.calories,
                                  fontWeight: FontWeight.w700,
                                ),
                                labelResolver: (_) =>
                                    '${l10n.targetWeight}: ${targetWeightKg!.toStringAsFixed(1)} ${l10n.kgUnit}',
                              ),
                            ),
                          ],
                        ),
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => colorScheme.inverseSurface,
                      getTooltipItems: (List<LineBarSpot> touchedSpots) {
                        return touchedSpots.map((LineBarSpot spot) {
                          final int idx = spot.x.round();
                          final String dateLabel;
                          if (idx >= 0 && idx < history.length) {
                            dateLabel =
                                _shortDate(history[idx].logDate, localeTag);
                          } else if (idx >= history.length &&
                              idx < totalPointCount) {
                            dateLabel = DateFormat.MMMd(localeTag).format(
                              projectedPoints[idx - history.length].date,
                            );
                          } else {
                            dateLabel = '';
                          }
                          return LineTooltipItem(
                            '${spot.y.toStringAsFixed(1)} ${l10n.kgUnit}\n$dateLabel',
                            theme.textTheme.labelSmall!.copyWith(
                              color: colorScheme.onInverseSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: <LineChartBarData>[
                    LineChartBarData(
                      spots: spots,
                      isCurved: history.length > 2,
                      preventCurveOverShooting: true,
                      color: colorScheme.primary,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: colorScheme.primary.withValues(alpha: 0.12),
                      ),
                    ),
                    if (projectedSpots.length >= 2)
                      LineChartBarData(
                        spots: projectedSpots,
                        isCurved: false,
                        color: macroColors.carbs,
                        barWidth: 2.5,
                        dashArray: <int>[6, 4],
                        dotData: const FlDotData(show: true),
                      ),
                  ],
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightHistoryTile extends StatelessWidget {
  const _WeightHistoryTile({
    required this.entry,
    required this.onDelete,
  });

  final WeightLog entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final String localeTag = Localizations.localeOf(context).toLanguageTag();

    final DateTime? parsedDate = DateTime.tryParse(entry.logDate);
    final String formattedDate = parsedDate != null
        ? DateFormat.yMMMd(localeTag).format(parsedDate)
        : entry.logDate;

    return ListTile(
      title: Text(
        '${entry.weightKg.toStringAsFixed(1)} ${l10n.kgUnit}',
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        entry.note != null && entry.note!.trim().isNotEmpty
            ? '$formattedDate · ${entry.note!.trim()}'
            : formattedDate,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Semantics(
        button: true,
        label: l10n.semanticsDeleteEntry(formattedDate),
        child: IconButton(
          tooltip: l10n.delete,
          icon: Icon(
            Icons.delete_outline_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class _LogWeightSheet extends StatefulWidget {
  const _LogWeightSheet({this.initialWeightKg});

  final double? initialWeightKg;

  @override
  State<_LogWeightSheet> createState() => _LogWeightSheetState();
}

class _LogWeightSheetState extends State<_LogWeightSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightController;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.initialWeightKg != null
          ? widget.initialWeightKg!.toStringAsFixed(1)
          : '',
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double? _parseDecimal(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.logWeight,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.currentWeightKg,
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.validationRequired;
                }
                final double? parsed = _parseDecimal(value);
                if (parsed == null) {
                  return l10n.validationInvalidNumber;
                }
                if (!OnboardingState.isValidWeight(parsed)) {
                  return l10n.validationWeightRange;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.noteOptional,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) {
                        return;
                      }
                      final double weight =
                          _parseDecimal(_weightController.text)!;
                      final String note = _noteController.text.trim();
                      Navigator.of(context).pop((
                        weightKg: weight,
                        note: note.isEmpty ? null : note,
                      ));
                    },
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
