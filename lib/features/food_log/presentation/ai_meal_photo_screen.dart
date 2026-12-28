import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/database_provider.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/core/services/ai_credentials_store.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/features/dashboard/presentation/dashboard_providers.dart';
import 'package:macrolab/features/food_log/data/ai_meal_photo_service.dart';
import 'package:macrolab/features/food_log/domain/food_nutrition_source.dart';
import 'package:macrolab/features/food_log/presentation/widgets/nutrition_source_badge.dart';
import 'package:macrolab/features/progress/presentation/widgets/ai_gemini_settings_card.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Input mode supported by [AiMealPhotoScreen]: meal photo or plain-language
/// text description, both sharing the same BYOK Gemini 3.5 service and
/// editable review flow.
enum AiMealInputMode {
  photo,
  text,
}

/// Optional BYOK meal photo & text estimation + editable review screen.
///
/// If no Gemini API key is configured, cleanly guides the user to Settings
/// without affecting offline-first functionality. Once an image or text
/// description is analyzed, displays an editable list of detected foods (grams,
/// calories, protein, carbs, fats, fiber, item removal, and meal selection)
/// before logging to Drift's `DailyLogs`.
class AiMealPhotoScreen extends ConsumerStatefulWidget {
  const AiMealPhotoScreen({
    super.key,
    this.initialMealType,
    this.initialDateIso,
    this.initialResult,
    this.initialMode = AiMealInputMode.photo,
  });

  final String? initialMealType;
  final String? initialDateIso;

  /// Optional preloaded analysis result (useful for resuming review or tests).
  final AiMealAnalysisResult? initialResult;

  /// Starts in photo capture mode by default, or text description mode when
  /// opened from the "Describe meal (AI)" action.
  final AiMealInputMode initialMode;

  @override
  ConsumerState<AiMealPhotoScreen> createState() => _AiMealPhotoScreenState();
}

class _AiMealPhotoScreenState extends ConsumerState<AiMealPhotoScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _descriptionController = TextEditingController();

  late MealType _selectedMealType;
  late AiMealInputMode _inputMode;
  Uint8List? _imageBytes;
  String _imageMimeType = 'image/jpeg';

  bool _isAnalyzing = false;
  bool _isSaving = false;
  bool _autoScaleMacros = true;
  bool _lastAnalysisWasText = false;
  AiMealPhotoErrorType? _errorType;
  String? _errorDetail;
  String? _textValidationError;

  String? _modelUsed;
  bool _usedFallbackModel = false;
  String? _analysisNotes;
  List<AiDetectedFoodItem> _items = <AiDetectedFoodItem>[];
  int _manualCounter = 0;

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.initialMealType != null
        ? MealType.fromStorage(widget.initialMealType!)
        : MealType.lunch;
    _inputMode = widget.initialMode;
    _lastAnalysisWasText = widget.initialMode == AiMealInputMode.text;

    if (widget.initialResult != null) {
      _items = List<AiDetectedFoodItem>.from(widget.initialResult!.items);
      _modelUsed = widget.initialResult!.modelUsed;
      _usedFallbackModel = widget.initialResult!.usedFallbackModel;
      _analysisNotes = widget.initialResult!.notes;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _supportsCamera => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  String _mealLabel(MealType meal, AppLocalizations l10n) {
    return switch (meal) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

  String _inferMimeType(String path) {
    final String lower = path.toLowerCase();
    if (lower.endsWith('.png')) {
      return 'image/png';
    }
    if (lower.endsWith('.webp')) {
      return 'image/webp';
    }
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) {
      return 'image/heic';
    }
    return 'image/jpeg';
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (source == ImageSource.camera && !_supportsCamera) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.aiCameraUnavailable)));
      return;
    }

    XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
    } on MissingPluginException {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.aiCameraUnavailable)));
      }
      return;
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.aiCameraUnavailable)));
      }
      return;
    }

    if (picked == null || !mounted) {
      return;
    }

    final Uint8List bytes = await picked.readAsBytes();
    if (!mounted) {
      return;
    }

    setState(() {
      _imageBytes = bytes;
      _imageMimeType = _inferMimeType(picked!.path);
      _errorType = null;
      _errorDetail = null;
    });

    await _analyzeCurrentImage();
  }

  Future<void> _analyzeCurrentImage() async {
    final Uint8List? bytes = _imageBytes;
    if (bytes == null || bytes.isEmpty) {
      return;
    }

    final AiCredentialsState credentials = ref.read(aiCredentialsProvider);
    final String? apiKey = credentials.apiKey;
    if (apiKey == null || apiKey.trim().isEmpty) {
      setState(() => _errorType = AiMealPhotoErrorType.missingApiKey);
      return;
    }

    final GeminiModelOption preferredModel = GeminiModelOption.fromModelId(
      ref.read(appPreferencesProvider).geminiModelId,
    );
    final String languageCode = Localizations.localeOf(context).languageCode;

    setState(() {
      _isAnalyzing = true;
      _errorType = null;
      _errorDetail = null;
    });

    try {
      final AiMealAnalysisResult result = await ref
          .read(aiMealPhotoServiceProvider)
          .analyzeMealImage(
            imageBytes: bytes,
            mimeType: _imageMimeType,
            apiKey: apiKey,
            preferredModel: preferredModel,
            languageCode: languageCode,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _items = List<AiDetectedFoodItem>.from(result.items);
        _modelUsed = result.modelUsed;
        _usedFallbackModel = result.usedFallbackModel;
        _analysisNotes = result.notes;
        _lastAnalysisWasText = false;
        _isAnalyzing = false;
        _errorType = null;
        _errorDetail = null;
      });
    } on AiMealPhotoException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isAnalyzing = false;
        _errorType = e.type;
        _errorDetail = e.detail;
      });
    } catch (e, st) {
      AppLogger.error(
        'AiMealPhotoScreen',
        e,
        st,
        'Unexpected error analyzing meal photo',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isAnalyzing = false;
        _errorType = AiMealPhotoErrorType.malformedResponse;
        _errorDetail = null;
      });
    }
  }

  Future<void> _analyzeCurrentText() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String description = _descriptionController.text.trim();
    if (description.isEmpty) {
      setState(() => _textValidationError = l10n.aiDescribeMealEmptyError);
      return;
    }

    final AiCredentialsState credentials = ref.read(aiCredentialsProvider);
    final String? apiKey = credentials.apiKey;
    if (apiKey == null || apiKey.trim().isEmpty) {
      setState(() => _errorType = AiMealPhotoErrorType.missingApiKey);
      return;
    }

    final GeminiModelOption preferredModel = GeminiModelOption.fromModelId(
      ref.read(appPreferencesProvider).geminiModelId,
    );
    final String languageCode = Localizations.localeOf(context).languageCode;

    setState(() {
      _isAnalyzing = true;
      _errorType = null;
      _errorDetail = null;
      _textValidationError = null;
    });

    try {
      final AiMealAnalysisResult result = await ref
          .read(aiMealPhotoServiceProvider)
          .analyzeMealText(
            mealDescription: description,
            apiKey: apiKey,
            preferredModel: preferredModel,
            languageCode: languageCode,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _items = List<AiDetectedFoodItem>.from(result.items);
        _modelUsed = result.modelUsed;
        _usedFallbackModel = result.usedFallbackModel;
        _analysisNotes = result.notes;
        _lastAnalysisWasText = true;
        _isAnalyzing = false;
        _errorType = null;
        _errorDetail = null;
      });
    } on AiMealPhotoException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isAnalyzing = false;
        _errorType = e.type;
        _errorDetail = e.detail;
      });
    } catch (e, st) {
      AppLogger.error(
        'AiMealPhotoScreen',
        e,
        st,
        'Unexpected error analyzing meal description text',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isAnalyzing = false;
        _errorType = AiMealPhotoErrorType.malformedResponse;
        _errorDetail = null;
      });
    }
  }

  void _updateItem(int index, AiDetectedFoodItem updated) {
    setState(() {
      _items[index] = updated;
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _addManualItem(AppLocalizations l10n) {
    setState(() {
      _manualCounter += 1;
      _items.add(
        AiDetectedFoodItem(
          id: 'manual_$_manualCounter',
          name: l10n.aiNewPhotoItemDefault,
          estimatedGrams: 100.0,
          calories: 0.0,
          proteinGrams: 0.0,
          carbsGrams: 0.0,
          fatsGrams: 0.0,
          fiberGrams: 0.0,
        ),
      );
    });
  }

  Future<void> _saveAllToDiary(String targetDateIso) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final List<AiDetectedFoodItem> validItems = _items
        .where((AiDetectedFoodItem item) => item.name.trim().isNotEmpty)
        .toList();

    if (validItems.isEmpty || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final dailyLogDao = ref.read(dailyLogDaoProvider);
      for (final AiDetectedFoodItem item in validItems) {
        final String cleanName = item.name.trim();
        final String gramsText = item.estimatedGrams.round().toString();
        await dailyLogDao.addQuickMacroLog(
          logDate: targetDateIso,
          mealType: _selectedMealType.storageValue,
          titleEn: cleanName,
          titleEs: cleanName,
          calories: item.calories,
          proteinGrams: item.proteinGrams,
          carbsGrams: item.carbsGrams,
          fatsGrams: item.fatsGrams,
          fiberGrams: item.fiberGrams,
          totalGrams: item.estimatedGrams,
          unitLabelEn: _lastAnalysisWasText
              ? '$gramsText g (AI Text)'
              : '$gramsText g (AI Photo)',
          unitLabelEs: _lastAnalysisWasText
              ? '$gramsText g (Texto IA)'
              : '$gramsText g (Foto IA)',
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.aiSavedToDiaryMessage(validItems.length)),
          ),
        );

      final GoRouter? router = GoRouter.maybeOf(context);
      if (router != null) {
        if (router.canPop()) {
          router.pop(true);
        } else {
          router.go(AppRoutes.dashboard);
        }
      } else if (Navigator.of(context).canPop()) {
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
    final AiCredentialsState credentials = ref.watch(aiCredentialsProvider);
    final String targetDateIso =
        widget.initialDateIso ?? ref.watch(selectedDateIsoProvider);

    final bool showSetupRequired = !credentials.hasApiKey && _items.isEmpty;

    final double totalCalories = _items.fold<double>(
      0.0,
      (double s, AiDetectedFoodItem i) => s + i.calories,
    );
    final double totalProtein = _items.fold<double>(
      0.0,
      (double s, AiDetectedFoodItem i) => s + i.proteinGrams,
    );
    final double totalCarbs = _items.fold<double>(
      0.0,
      (double s, AiDetectedFoodItem i) => s + i.carbsGrams,
    );
    final double totalFats = _items.fold<double>(
      0.0,
      (double s, AiDetectedFoodItem i) => s + i.fatsGrams,
    );
    final double totalFiber = _items.fold<double>(
      0.0,
      (double s, AiDetectedFoodItem i) => s + i.fiberGrams,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _inputMode == AiMealInputMode.text
              ? l10n.aiDescribeMealTitle
              : l10n.aiMealPhotoTitle,
        ),
      ),
      bottomNavigationBar: _items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: _isSaving
                      ? null
                      : () => _saveAllToDiary(targetDateIso),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(l10n.aiSaveToDiary(_items.length)),
                ),
              ),
            ),
      body: showSetupRequired
          ? _SetupRequiredBody(
              onGoToSettings: () {
                GoRouter.maybeOf(context)?.go(AppRoutes.settings);
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: <Widget>[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: MealType.values.map((MealType meal) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_mealLabel(meal, l10n)),
                          selected: _selectedMealType == meal,
                          onSelected: (_) {
                            setState(() => _selectedMealType = meal);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SegmentedButton<AiMealInputMode>(
                          showSelectedIcon: false,
                          segments: <ButtonSegment<AiMealInputMode>>[
                            ButtonSegment<AiMealInputMode>(
                              value: AiMealInputMode.photo,
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.aiModePhotoTab),
                            ),
                            ButtonSegment<AiMealInputMode>(
                              value: AiMealInputMode.text,
                              icon: const Icon(
                                Icons.edit_note_rounded,
                                size: 18,
                              ),
                              label: Text(l10n.aiModeTextTab),
                            ),
                          ],
                          selected: <AiMealInputMode>{_inputMode},
                          onSelectionChanged: (Set<AiMealInputMode> selection) {
                            setState(() {
                              _inputMode = selection.first;
                              _errorType = null;
                              _errorDetail = null;
                              _textValidationError = null;
                            });
                          },
                        ),
                        const SizedBox(height: 14),
                        if (_inputMode == AiMealInputMode.photo) ...<Widget>[
                          if (_imageBytes != null) ...<Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.memory(
                                _imageBytes!,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ] else ...<Widget>[
                            Text(
                              l10n.aiMealPhotoSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _isAnalyzing
                                      ? null
                                      : () =>
                                          _pickAndAnalyze(ImageSource.camera),
                                  icon: const Icon(
                                    Icons.photo_camera_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.aiTakePhoto),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 48),
                                  ),
                                  onPressed: _isAnalyzing
                                      ? null
                                      : () =>
                                          _pickAndAnalyze(ImageSource.gallery),
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 18,
                                  ),
                                  label: Text(l10n.aiChooseFromGallery),
                                ),
                              ),
                            ],
                          ),
                        ] else ...<Widget>[
                          Text(
                            l10n.aiDescribeMealSubtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _descriptionController,
                            maxLines: 3,
                            minLines: 2,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              hintText: l10n.aiDescribeMealHint,
                              errorText: _textValidationError,
                            ),
                            onChanged: (_) {
                              if (_textValidationError != null) {
                                setState(() => _textValidationError = null);
                              }
                            },
                            onSubmitted: (_) {
                              if (!_isAnalyzing) {
                                _analyzeCurrentText();
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _isAnalyzing ? null : _analyzeCurrentText,
                            icon: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 18,
                            ),
                            label: Text(l10n.aiEstimateMealButton),
                          ),
                        ],
                        if (_isAnalyzing) ...<Widget>[
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  _inputMode == AiMealInputMode.text
                                      ? l10n.aiAnalyzingText
                                      : l10n.aiAnalyzingPhoto,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (_errorType != null) ...<Widget>[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer
                                  .withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Icon(
                                      Icons.error_outline_rounded,
                                      size: 18,
                                      color: colorScheme.error,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            localizedAiPhotoError(
                                              l10n,
                                              _errorType!,
                                            ),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          if (_errorDetail != null &&
                                              _errorDetail!.trim().isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 6),
                                              child: Text(
                                                _errorDetail!,
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (_inputMode == AiMealInputMode.text ||
                                    _imageBytes != null) ...<Widget>[
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: _isAnalyzing
                                          ? null
                                          : (_inputMode == AiMealInputMode.text
                                              ? _analyzeCurrentText
                                              : _analyzeCurrentImage),
                                      icon: const Icon(
                                        Icons.refresh_rounded,
                                        size: 16,
                                      ),
                                      label: Text(l10n.aiRetryAnalysis),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_items.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        l10n.aiDetectedFoodsTitle(_items.length),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const NutritionSourceBadge(
                        source: FoodNutritionSource.aiEstimate,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      const Spacer(),
                      if (_modelUsed != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _usedFallbackModel
                                ? l10n.aiFallbackUsedBadge(_modelUsed!)
                                : l10n.aiModelUsedBadge(_modelUsed!),
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.aiReviewEditableHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_analysisNotes != null &&
                      _analysisNotes!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      _analysisNotes!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: <Widget>[
                          _TotalPill(
                            label:
                                '${totalCalories.round()} ${l10n.kcalUnit}',
                            color: macroColors.calories,
                          ),
                          _TotalPill(
                            label:
                                '${l10n.macroProteinShort} ${totalProtein.toStringAsFixed(1)}${l10n.gramsShort}',
                            color: macroColors.protein,
                          ),
                          _TotalPill(
                            label:
                                '${l10n.macroCarbsShort} ${totalCarbs.toStringAsFixed(1)}${l10n.gramsShort}',
                            color: macroColors.carbs,
                          ),
                          _TotalPill(
                            label:
                                '${l10n.macroFatsShort} ${totalFats.toStringAsFixed(1)}${l10n.gramsShort}',
                            color: macroColors.fats,
                          ),
                          _TotalPill(
                            label:
                                '${l10n.fiber} ${totalFiber.toStringAsFixed(1)}${l10n.gramsShort}',
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      l10n.aiAutoScaleMacros,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: _autoScaleMacros,
                    onChanged: (bool value) {
                      setState(() => _autoScaleMacros = value);
                    },
                  ),
                  const SizedBox(height: 4),
                  for (int i = 0; i < _items.length; i++) ...<Widget>[
                    _EditableDetectedFoodCard(
                      key: ValueKey<String>(_items[i].id),
                      item: _items[i],
                      autoScaleMacros: _autoScaleMacros,
                      onChanged: (AiDetectedFoodItem next) =>
                          _updateItem(i, next),
                      onRemove: () => _removeItem(i),
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton.icon(
                    onPressed: () => _addManualItem(l10n),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.aiAddDetectedItem),
                  ),
                ],
              ],
            ),
    );
  }
}

class _SetupRequiredBody extends StatelessWidget {
  const _SetupRequiredBody({required this.onGoToSettings});

  final VoidCallback onGoToSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.auto_awesome_outlined,
                  size: 48,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.aiSetupRequiredTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.aiSetupRequiredBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onGoToSettings,
                  icon: const Icon(Icons.settings_outlined),
                  label: Text(l10n.aiGoToSettings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TotalPill extends StatelessWidget {
  const _TotalPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontFeatures: kTabularFigures,
            ),
      ),
    );
  }
}

class _EditableDetectedFoodCard extends StatefulWidget {
  const _EditableDetectedFoodCard({
    super.key,
    required this.item,
    required this.autoScaleMacros,
    required this.onChanged,
    required this.onRemove,
  });

  final AiDetectedFoodItem item;
  final bool autoScaleMacros;
  final ValueChanged<AiDetectedFoodItem> onChanged;
  final VoidCallback onRemove;

  @override
  State<_EditableDetectedFoodCard> createState() =>
      _EditableDetectedFoodCardState();
}

class _EditableDetectedFoodCardState extends State<_EditableDetectedFoodCard> {
  late final TextEditingController _nameController;
  late final TextEditingController _gramsController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatsController;
  late final TextEditingController _fiberController;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _gramsController =
        TextEditingController(text: _fmt(widget.item.estimatedGrams));
    _caloriesController =
        TextEditingController(text: _fmt(widget.item.calories));
    _proteinController =
        TextEditingController(text: _fmt(widget.item.proteinGrams));
    _carbsController =
        TextEditingController(text: _fmt(widget.item.carbsGrams));
    _fatsController = TextEditingController(text: _fmt(widget.item.fatsGrams));
    _fiberController =
        TextEditingController(text: _fmt(widget.item.fiberGrams));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gramsController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _fiberController.dispose();
    super.dispose();
  }

  double _parse(String text) {
    final double? value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite || value < 0) {
      return 0.0;
    }
    return value;
  }

  void _onGramsChanged(String raw) {
    final double nextGrams = _parse(raw);
    if (widget.autoScaleMacros &&
        nextGrams > 0 &&
        widget.item.estimatedGrams > 0) {
      final AiDetectedFoodItem scaled = widget.item.scaleToGrams(nextGrams);
      _caloriesController.text = _fmt(scaled.calories);
      _proteinController.text = _fmt(scaled.proteinGrams);
      _carbsController.text = _fmt(scaled.carbsGrams);
      _fatsController.text = _fmt(scaled.fatsGrams);
      _fiberController.text = _fmt(scaled.fiberGrams);
      widget.onChanged(scaled);
    } else {
      widget.onChanged(widget.item.copyWith(estimatedGrams: nextGrams));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.aiFoodNameLabel,
                      isDense: true,
                    ),
                    onChanged: (String value) {
                      widget.onChanged(widget.item.copyWith(name: value));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: l10n.aiRemoveItem,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: colorScheme.error,
                  ),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _gramsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.aiEstimatedGramsLabel,
                      isDense: true,
                    ),
                    onChanged: _onGramsChanged,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _caloriesController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.calories,
                      isDense: true,
                    ),
                    onChanged: (String value) {
                      widget.onChanged(
                        widget.item.copyWith(calories: _parse(value)),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _proteinController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.protein} (${l10n.gramsShort})',
                      isDense: true,
                    ),
                    onChanged: (String value) {
                      widget.onChanged(
                        widget.item.copyWith(proteinGrams: _parse(value)),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _carbsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.carbs} (${l10n.gramsShort})',
                      isDense: true,
                    ),
                    onChanged: (String value) {
                      widget.onChanged(
                        widget.item.copyWith(carbsGrams: _parse(value)),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _fatsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.fats} (${l10n.gramsShort})',
                      isDense: true,
                    ),
                    onChanged: (String value) {
                      widget.onChanged(
                        widget.item.copyWith(fatsGrams: _parse(value)),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _fiberController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.fiber} (${l10n.gramsShort})',
                      isDense: true,
                    ),
                    onChanged: (String value) {
                      widget.onChanged(
                        widget.item.copyWith(fiberGrams: _parse(value)),
                      );
                    },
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
