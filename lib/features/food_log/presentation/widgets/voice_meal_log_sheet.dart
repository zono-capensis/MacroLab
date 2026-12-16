import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/food_log/domain/voice_meal_parser.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Opens the offline voice meal logging modal sheet and returns `true` when
/// matched foods were confirmed and inserted into `DailyLogs`.
Future<bool> showVoiceMealLogSheet(
  BuildContext context, {
  required MealType mealType,
  required String dateIso,
}) async {
  final bool? added = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return VoiceMealLogSheet(
        mealType: mealType,
        dateIso: dateIso,
      );
    },
  );
  return added ?? false;
}

/// Interactive sheet that captures spoken meals on Android/iOS via
/// `speech_to_text` (or accepts typed natural phrases on desktop), parses
/// quantities/foods offline via [VoiceMealParser], and previews editable
/// matches before saving to Drift.
class VoiceMealLogSheet extends ConsumerStatefulWidget {
  const VoiceMealLogSheet({
    super.key,
    required this.mealType,
    required this.dateIso,
  });

  final MealType mealType;
  final String dateIso;

  @override
  ConsumerState<VoiceMealLogSheet> createState() => _VoiceMealLogSheetState();
}

class _VoiceMealLogSheetState extends ConsumerState<VoiceMealLogSheet> {
  final TextEditingController _transcriptController = TextEditingController();
  SpeechToText? _speech;
  bool _isListening = false;
  bool _isParsing = false;
  bool _isSaving = false;
  bool _hasParsedOnce = false;
  List<VoiceMealMatch> _matches = <VoiceMealMatch>[];

  bool get _supportsMic => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  void dispose() {
    _speech?.stop();
    _transcriptController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening(String languageCode) async {
    if (!_supportsMic) {
      return;
    }

    if (_isListening) {
      await _speech?.stop();
      if (mounted) {
        setState(() => _isListening = false);
      }
      await _parseTranscript();
      return;
    }

    _speech ??= SpeechToText();
    final bool available = await _speech!.initialize(
      onStatus: (String status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _isListening = false);
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() => _isListening = false);
        }
      },
    );

    if (!available || !mounted) {
      return;
    }

    setState(() => _isListening = true);
    await _speech!.listen(
      listenOptions: SpeechListenOptions(
        localeId: languageCode == 'es' ? 'es_CO' : 'en_US',
      ),
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _transcriptController.text = result.recognizedWords;
        });
        if (result.finalResult) {
          _parseTranscript();
        }
      },
    );
  }

  Future<void> _parseTranscript() async {
    final String text = _transcriptController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _matches = <VoiceMealMatch>[];
        _hasParsedOnce = false;
      });
      return;
    }

    setState(() => _isParsing = true);
    try {
      final List<VoiceMealMatch> resolved =
          await VoiceMealParser.resolveTranscript(
        transcript: text,
        foodDao: ref.read(foodDaoProvider),
      );
      if (mounted) {
        setState(() {
          _matches = List<VoiceMealMatch>.of(resolved);
          _hasParsedOnce = true;
          _isParsing = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isParsing = false);
      }
    }
  }

  Future<void> _saveAll() async {
    if (_matches.isEmpty || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final AppDatabase db = ref.read(appDatabaseProvider);
      await db.transaction(() async {
        for (final VoiceMealMatch item in _matches) {
          await db.dailyLogDao.addLog(
            DailyLogsCompanion.insert(
              logDate: widget.dateIso,
              mealType: widget.mealType.storageValue,
              foodId: Value<int?>(item.food.id),
              quantity: item.quantity,
              unitLabelEn: item.unitLabelEn,
              unitLabelEs: item.unitLabelEs,
              totalGrams: item.totalGrams,
            ),
          );
        }
      });
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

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
                Icon(Icons.mic_rounded, color: colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.voiceLogTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_supportsMic)
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () => _toggleListening(languageCode),
                    icon: Icon(
                      _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                      size: 18,
                    ),
                    label: Text(
                      _isListening
                          ? l10n.voiceStopListening
                          : l10n.voiceTapToSpeak,
                    ),
                  ),
              ],
            ),
            if (!_supportsMic) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                l10n.voiceDesktopFallback,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _transcriptController,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: l10n.voiceLogHint,
                suffixIcon: IconButton(
                  tooltip: l10n.parsePhrase,
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  onPressed: _isParsing ? null : _parseTranscript,
                ),
              ),
              onSubmitted: (_) => _parseTranscript(),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _isParsing ? null : _parseTranscript,
              icon: _isParsing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search_rounded),
              label: Text(
                _isListening ? l10n.voiceListening : l10n.parsePhrase,
              ),
            ),
            if (_hasParsedOnce && _matches.isEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                l10n.voiceNoMatchesFound,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (_matches.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              for (int i = 0; i < _matches.length; i++) ...<Widget>[
                Card(
                  child: ListTile(
                    title: Text(
                      languageCode == 'es'
                          ? _matches[i].food.nameEs
                          : _matches[i].food.nameEn,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${_matches[i].totalGrams.round()} ${l10n.gramsShort} · '
                      '${_matches[i].calories.round()} ${l10n.kcalUnit}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: macroColors.calories,
                        fontWeight: FontWeight.w700,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        setState(() => _matches.removeAt(i));
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _isSaving ? null : _saveAll,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.logAllMatchedFoods(_matches.length)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
