import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/core/utils/nutrition_calculator.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Anthropometric body measurements & U.S. Navy body composition card displayed
/// inside `ProgressScreen`.
class BodyMeasurementsSection extends ConsumerWidget {
  const BodyMeasurementsSection({
    super.key,
    required this.profile,
    required this.measurements,
  });

  final UserProfile? profile;
  final List<BodyMeasurement> measurements;

  Future<void> _openLogSheet(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfile? activeProfile = profile;
    if (activeProfile == null) {
      return;
    }

    final BodyMeasurement? latest =
        measurements.isNotEmpty ? measurements.last : null;

    final BodyMeasurementsCompanion? companion =
        await showModalBottomSheet<BodyMeasurementsCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return _LogMeasurementSheet(
          profile: activeProfile,
          previous: latest,
        );
      },
    );

    if (companion == null) {
      return;
    }

    await ref.read(bodyMeasurementDaoProvider).addMeasurement(companion);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.measurementSavedMessage)));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    BodyMeasurement entry,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteMeasurementTitle),
          content: Text(l10n.deleteMeasurementConfirm),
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
      await ref.read(bodyMeasurementDaoProvider).deleteMeasurement(entry.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String localeTag = Localizations.localeOf(context).toLanguageTag();

    final BodyMeasurement? latest =
        measurements.isNotEmpty ? measurements.last : null;
    final double? latestBf = latest?.estimatedBodyFatPct;
    final double? latestLbm = (latestBf != null && profile != null)
        ? profile!.currentWeightKg * (1.0 - (latestBf / 100.0))
        : null;
    final List<BodyMeasurement> recent =
        measurements.reversed.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.bodyMeasurements,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onPressed: profile == null
                      ? null
                      : () => _openLogSheet(context, ref),
                  icon: const Icon(Icons.straighten_rounded, size: 18),
                  label: Text(l10n.logMeasurement),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (latest == null)
              Text(
                l10n.noMeasurementsYet,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else ...<Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MetricTile(
                      label: l10n.estimatedBodyFat,
                      value: latestBf != null
                          ? '${latestBf.toStringAsFixed(1)}%'
                          : '--',
                      color: macroColors.fats,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MetricTile(
                      label: l10n.leanBodyMass,
                      value: latestLbm != null
                          ? '${latestLbm.toStringAsFixed(1)} ${l10n.kgUnit}'
                          : '--',
                      color: macroColors.protein,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MetricTile(
                      label: l10n.waistCm,
                      value: latest.waistCm != null
                          ? '${latest.waistCm!.toStringAsFixed(1)} cm'
                          : '--',
                      color: macroColors.carbs,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: colorScheme.outlineVariant),
              for (int i = 0; i < recent.length; i++) ...<Widget>[
                if (i > 0)
                  Divider(height: 1, color: colorScheme.outlineVariant),
                _MeasurementRow(
                  entry: recent[i],
                  localeTag: localeTag,
                  onDelete: () => _confirmDelete(context, ref, recent[i]),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementRow extends StatelessWidget {
  const _MeasurementRow({
    required this.entry,
    required this.localeTag,
    required this.onDelete,
  });

  final BodyMeasurement entry;
  final String localeTag;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final DateTime? parsed = DateTime.tryParse(entry.logDate);
    final String dateLabel =
        parsed != null ? DateFormat.yMMMd(localeTag).format(parsed) : entry.logDate;

    final List<String> parts = <String>[];
    if (entry.waistCm != null) {
      parts.add('${l10n.waistCm}: ${entry.waistCm!.toStringAsFixed(1)}');
    }
    if (entry.neckCm != null) {
      parts.add('${l10n.neckCm}: ${entry.neckCm!.toStringAsFixed(1)}');
    }
    if (entry.hipCm != null) {
      parts.add('${l10n.hipCm}: ${entry.hipCm!.toStringAsFixed(1)}');
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.estimatedBodyFatPct != null
                      ? '${entry.estimatedBodyFatPct!.toStringAsFixed(1)}% · $dateLabel'
                      : dateLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                if (parts.isNotEmpty)
                  Text(
                    parts.join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: l10n.semanticsDeleteEntry(dateLabel),
            child: IconButton(
              tooltip: l10n.delete,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogMeasurementSheet extends StatefulWidget {
  const _LogMeasurementSheet({
    required this.profile,
    this.previous,
  });

  final UserProfile profile;
  final BodyMeasurement? previous;

  @override
  State<_LogMeasurementSheet> createState() => _LogMeasurementSheetState();
}

class _LogMeasurementSheetState extends State<_LogMeasurementSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _waistController;
  late final TextEditingController _neckController;
  late final TextEditingController _hipController;

  bool get _isFemale => widget.profile.sex == 'female';

  @override
  void initState() {
    super.initState();
    _waistController = TextEditingController(
      text: widget.previous?.waistCm?.toStringAsFixed(1) ?? '',
    );
    _neckController = TextEditingController(
      text: widget.previous?.neckCm?.toStringAsFixed(1) ?? '',
    );
    _hipController = TextEditingController(
      text: widget.previous?.hipCm?.toStringAsFixed(1) ?? '',
    );
  }

  @override
  void dispose() {
    _waistController.dispose();
    _neckController.dispose();
    _hipController.dispose();
    super.dispose();
  }

  double? _parse(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    return normalized.isEmpty ? null : double.tryParse(normalized);
  }

  BodyCompositionEstimate? _liveEstimate() {
    final double? waist = _parse(_waistController.text);
    final double? neck = _parse(_neckController.text);
    final double? hip = _parse(_hipController.text);
    if (waist == null || neck == null) {
      return null;
    }
    return PhysiologyEngine.estimateBodyComposition(
      sex: _isFemale ? Sex.female : Sex.male,
      heightCm: widget.profile.heightCm,
      weightKg: widget.profile.currentWeightKg,
      waistCm: waist,
      neckCm: neck,
      hipCm: hip,
    );
  }

  String? _validatePositive(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return l10n.validationRequired;
    }
    final double? value = _parse(raw);
    if (value == null) {
      return l10n.validationInvalidNumber;
    }
    if (value <= 0) {
      return l10n.validationPositiveNumber;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final BodyCompositionEstimate? preview = _liveEstimate();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.logMeasurement,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _waistController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.waistCm),
                validator: (String? v) => _validatePositive(v, l10n),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _neckController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.neckCm),
                validator: (String? v) => _validatePositive(v, l10n),
                onChanged: (_) => setState(() {}),
              ),
              if (_isFemale) ...<Widget>[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hipController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: l10n.hipCm),
                  validator: (String? v) => _validatePositive(v, l10n),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              if (preview != null) ...<Widget>[
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _MetricTile(
                        label: l10n.estimatedBodyFat,
                        value: '${preview.bodyFatPercent.toStringAsFixed(1)}%',
                        color: macroColors.fats,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: l10n.leanBodyMass,
                        value:
                            '${preview.leanBodyMassKg.toStringAsFixed(1)} ${l10n.kgUnit}',
                        color: macroColors.protein,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) {
                    return;
                  }
                  final double? waist = _parse(_waistController.text);
                  final double? neck = _parse(_neckController.text);
                  final double? hip = _parse(_hipController.text);
                  final BodyCompositionEstimate? est = _liveEstimate();

                  Navigator.of(context).pop(
                    BodyMeasurementsCompanion.insert(
                      logDate: formatIsoDate(DateTime.now()),
                      waistCm: Value<double?>(waist),
                      neckCm: Value<double?>(neck),
                      hipCm: Value<double?>(hip),
                      estimatedBodyFatPct:
                          Value<double?>(est?.bodyFatPercent),
                    ),
                  );
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
