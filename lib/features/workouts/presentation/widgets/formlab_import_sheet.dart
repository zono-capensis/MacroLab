import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/date_formatter.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/workouts/data/formlab_import_service.dart';
import 'package:macrolab/features/workouts/domain/formlab_workout_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Opens the FormLab JSON import bottom sheet and returns the
/// [FormLabImportResult] if an import was attempted and succeeded.
Future<FormLabImportResult?> showFormLabImportSheet(
  BuildContext context,
) {
  return showModalBottomSheet<FormLabImportResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return const FormLabImportSheet();
    },
  );
}

/// Modal sheet letting the user import a FormLab workout JSON summary either
/// with one tap from the system clipboard or by pasting JSON manually, showing
/// a live parsed preview before saving.
class FormLabImportSheet extends ConsumerStatefulWidget {
  const FormLabImportSheet({
    super.key,
    this.onImportJson,
    this.readClipboardOverride,
  });

  /// Optional import hook for isolated widget tests.
  final Future<FormLabImportResult> Function(String rawJson)? onImportJson;

  /// Optional clipboard reader hook for isolated widget tests.
  final Future<String?> Function()? readClipboardOverride;

  @override
  ConsumerState<FormLabImportSheet> createState() => _FormLabImportSheetState();
}

class _FormLabImportSheetState extends ConsumerState<FormLabImportSheet> {
  final TextEditingController _jsonController = TextEditingController();

  FormLabWorkoutSummary? _preview;
  String? _errorText;
  bool _isImporting = false;

  static const String _exampleHint =
      '{"source":"formlab","schemaVersion":1,"fecha":"2026-12-19",'
      '"tipoEntreno":"fuerza","duracionMinutos":55,"volumenKg":4200,'
      '"caloriasEstimadas":350,"readinessScore":82}';

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  void _updatePreview(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _preview = null;
        _errorText = null;
      });
      return;
    }

    try {
      final FormLabWorkoutSummary parsed =
          FormLabWorkoutSummary.parseJsonString(trimmed);
      setState(() {
        _preview = parsed;
        _errorText = null;
      });
    } on FormLabFormatException {
      setState(() {
        _preview = null;
        _errorText = null;
      });
    }
  }

  Future<void> _onPasteFromClipboard() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String? text;
    if (widget.readClipboardOverride != null) {
      text = await widget.readClipboardOverride!();
    } else {
      final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
      text = data?.text;
    }

    if (!mounted) {
      return;
    }

    if (text == null || text.trim().isEmpty) {
      setState(() => _errorText = l10n.formLabEmptyClipboard);
      return;
    }

    _jsonController.text = text.trim();
    _updatePreview(text.trim());
    if (_preview == null) {
      setState(() => _errorText = l10n.formLabInvalidJson);
    }
  }

  Future<void> _onImportPressed() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String raw = _jsonController.text.trim();
    if (raw.isEmpty) {
      setState(() => _errorText = l10n.formLabInvalidJson);
      return;
    }

    setState(() {
      _isImporting = true;
      _errorText = null;
    });

    try {
      final FormLabImportResult result;
      if (widget.onImportJson != null) {
        result = await widget.onImportJson!(raw);
      } else {
        final bool syncHc =
            ref.read(appPreferencesProvider).healthConnectEnabled;
        result = await ref
            .read(formLabImportServiceProvider)
            .importFromJsonString(raw, syncToHealthConnect: syncHc);
      }

      if (!mounted) {
        return;
      }

      final String? targetIso = result.primaryDateIso;
      if (targetIso != null) {
        final DateTime? parsedDate = DateTime.tryParse(targetIso);
        if (parsedDate != null) {
          ref.read(selectedDateProvider.notifier).state =
              normalizeLocalDate(parsedDate);
        }
      }

      Navigator.of(context).pop(result);
    } on FormLabFormatException {
      if (mounted) {
        setState(() => _errorText = l10n.formLabInvalidJson);
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: macroColors.carbs.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.fitness_center_rounded,
                    color: macroColors.carbs,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.importFormLabWorkout,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.importFormLabDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isImporting ? null : _onPasteFromClipboard,
              icon: const Icon(Icons.content_paste_rounded, size: 18),
              label: Text(l10n.pasteFromClipboard),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _jsonController,
              maxLines: 6,
              minLines: 4,
              decoration: InputDecoration(
                labelText: l10n.formLabJsonInputLabel,
                hintText: _exampleHint,
                alignLabelWithHint: true,
                errorText: _errorText,
              ),
              onChanged: _updatePreview,
            ),
            if (_preview != null) ...<Widget>[
              const SizedBox(height: 12),
              _FormLabPreviewCard(preview: _preview!),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _isImporting ? null : _onImportPressed,
              child: _isImporting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.formLabImportButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormLabPreviewCard extends StatelessWidget {
  const _FormLabPreviewCard({required this.preview});

  final FormLabWorkoutSummary preview;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${preview.fecha} · ${preview.tipoEntreno}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (preview.readinessScore != null)
                ReadinessBadge(score: preview.readinessScore!),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: <Widget>[
              Text(
                '${preview.caloriasEstimadas.round()} ${l10n.kcalUnit}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: macroColors.carbs,
                  fontWeight: FontWeight.w800,
                  fontFeatures: kTabularFigures,
                ),
              ),
              if (preview.duracionMinutos > 0)
                Text(
                  '${preview.duracionMinutos} ${l10n.minutesShort}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              if (preview.volumenKg != null)
                Text(
                  '${l10n.volumeLabel} ${preview.volumenKg!.round()} ${l10n.kgUnit}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: kTabularFigures,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Discrete pill badge displaying a FormLab `readinessScore` (`0–100`).
class ReadinessBadge extends StatelessWidget {
  const ReadinessBadge({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);

    final Color badgeColor = score >= 75
        ? macroColors.calories
        : (score >= 50 ? macroColors.carbs : macroColors.excess);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.bolt_rounded, size: 13, color: badgeColor),
          const SizedBox(width: 3),
          Text(
            l10n.readinessBadgeLabel(score),
            style: theme.textTheme.labelSmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w700,
              fontFeatures: kTabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
