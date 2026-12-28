import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:macrolab/core/services/ai_credentials_store.dart';
import 'package:macrolab/core/utils/app_logger.dart';

/// Typed failure categories for optional BYOK Gemini meal photo analysis.
enum AiMealPhotoErrorType {
  missingApiKey,
  invalidApiKey,
  quotaExceeded,
  serviceUnavailable,
  modelNotFound,
  networkError,
  emptyResponse,
  malformedResponse,
}

/// Structured exception thrown by [AiMealPhotoService].
class AiMealPhotoException implements Exception {
  const AiMealPhotoException(
    this.type, {
    this.statusCode,
    this.detail,
    this.attemptedModels = const <String>[],
    this.responseBody,
  });

  final AiMealPhotoErrorType type;
  final int? statusCode;
  final String? detail;
  final List<String> attemptedModels;
  final String? responseBody;

  @override
  String toString() => 'AiMealPhotoException($type, statusCode: $statusCode, '
      'attemptedModels: $attemptedModels, detail: $detail)';
}

/// Single food item returned by Gemini multimodal analysis before user review.
@immutable
class AiDetectedFoodItem {
  const AiDetectedFoodItem({
    required this.id,
    required this.name,
    required this.estimatedGrams,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    this.fiberGrams = 0.0,
  });

  final String id;
  final String name;
  final double estimatedGrams;
  final double calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final double fiberGrams;

  AiDetectedFoodItem copyWith({
    String? id,
    String? name,
    double? estimatedGrams,
    double? calories,
    double? proteinGrams,
    double? carbsGrams,
    double? fatsGrams,
    double? fiberGrams,
  }) {
    return AiDetectedFoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      estimatedGrams: estimatedGrams ?? this.estimatedGrams,
      calories: calories ?? this.calories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatsGrams: fatsGrams ?? this.fatsGrams,
      fiberGrams: fiberGrams ?? this.fiberGrams,
    );
  }

  /// Proportionally rescales calories and macros when the user adjusts grams.
  AiDetectedFoodItem scaleToGrams(double newGrams) {
    final double safeNewGrams = newGrams < 0 ? 0.0 : newGrams;
    if (estimatedGrams <= 0 || safeNewGrams <= 0) {
      return copyWith(estimatedGrams: safeNewGrams);
    }
    final double factor = safeNewGrams / estimatedGrams;
    return copyWith(
      estimatedGrams: _round1(safeNewGrams),
      calories: _round1(calories * factor),
      proteinGrams: _round1(proteinGrams * factor),
      carbsGrams: _round1(carbsGrams * factor),
      fatsGrams: _round1(fatsGrams * factor),
      fiberGrams: _round1(fiberGrams * factor),
    );
  }

  static double _round1(double value) => (value * 10.0).round() / 10.0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AiDetectedFoodItem &&
        other.id == id &&
        other.name == name &&
        other.estimatedGrams == estimatedGrams &&
        other.calories == calories &&
        other.proteinGrams == proteinGrams &&
        other.carbsGrams == carbsGrams &&
        other.fatsGrams == fatsGrams &&
        other.fiberGrams == fiberGrams;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        estimatedGrams,
        calories,
        proteinGrams,
        carbsGrams,
        fatsGrams,
        fiberGrams,
      );
}

/// Complete structured analysis result from Gemini for a meal photo.
@immutable
class AiMealAnalysisResult {
  const AiMealAnalysisResult({
    required this.items,
    required this.modelUsed,
    this.usedFallbackModel = false,
    this.notes,
  });

  final List<AiDetectedFoodItem> items;
  final String modelUsed;
  final bool usedFallbackModel;
  final String? notes;

  double get totalGrams => items.fold<double>(
        0.0,
        (double sum, AiDetectedFoodItem i) => sum + i.estimatedGrams,
      );

  double get totalCalories => items.fold<double>(
        0.0,
        (double sum, AiDetectedFoodItem i) => sum + i.calories,
      );

  double get totalProtein => items.fold<double>(
        0.0,
        (double sum, AiDetectedFoodItem i) => sum + i.proteinGrams,
      );

  double get totalCarbs => items.fold<double>(
        0.0,
        (double sum, AiDetectedFoodItem i) => sum + i.carbsGrams,
      );

  double get totalFats => items.fold<double>(
        0.0,
        (double sum, AiDetectedFoodItem i) => sum + i.fatsGrams,
      );

  double get totalFiber => items.fold<double>(
        0.0,
        (double sum, AiDetectedFoodItem i) => sum + i.fiberGrams,
      );
}

/// Result of a lightweight zero-token BYOK Gemini API key validation request.
@immutable
class AiKeyValidationResult {
  const AiKeyValidationResult({
    required this.isValid,
    this.errorType,
    this.modelUsed,
    this.detail,
  });

  const AiKeyValidationResult.valid({String? modelUsed})
      : this(isValid: true, modelUsed: modelUsed);

  const AiKeyValidationResult.invalid(
    AiMealPhotoErrorType errorType, {
    String? detail,
  }) : this(isValid: false, errorType: errorType, detail: detail);

  final bool isValid;
  final AiMealPhotoErrorType? errorType;
  final String? modelUsed;
  final String? detail;
}

/// Optional BYOK (Bring Your Own Key) service that sends meal photos or
/// natural-language meal descriptions to the user's own Gemini API key and
/// parses strict JSON food estimates.
///
/// Zero network requests are ever triggered unless the user explicitly invokes
/// key validation, meal photo analysis, or text meal estimation.
typedef AiMealEstimationService = AiMealPhotoService;

class AiMealPhotoService {
  AiMealPhotoService({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 30),
  }) : _client = httpClient ?? http.Client();

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  final http.Client _client;
  final Duration timeout;

  /// Lightweight validation against the Gemini Models metadata endpoint
  /// (consumes zero generation tokens), aligned with ChefLab (`v1beta` +
  /// `x-goog-api-key` header) with automatic fallback across active models.
  Future<AiKeyValidationResult> validateApiKey({
    required String apiKey,
    GeminiModelOption preferredModel = GeminiModelOption.gemini35FlashLite,
  }) async {
    final String trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      return const AiKeyValidationResult.invalid(
        AiMealPhotoErrorType.missingApiKey,
      );
    }

    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
      'x-goog-api-key': trimmed,
    };

    try {
      final List<String> modelsToCheck = preferredModel.fallbackChain();
      String? lastFailureDetail;

      for (final String modelId in modelsToCheck) {
        final Uri modelUri = Uri.parse('$_baseUrl/$modelId');
        final http.Response response =
            await _client.get(modelUri, headers: headers).timeout(timeout);

        if (response.statusCode == 200) {
          return AiKeyValidationResult.valid(modelUsed: modelId);
        }

        final String snippet = _summarizeApiError(response.body);
        debugPrint(
          '[AiMealPhotoService] Key validation on $modelId failed '
          '(HTTP ${response.statusCode}): $snippet',
        );

        if (response.statusCode == 404 ||
            response.statusCode == 503 ||
            response.statusCode == 500) {
          lastFailureDetail = '$modelId (HTTP ${response.statusCode}): $snippet';
          continue;
        }

        return AiKeyValidationResult.invalid(
          _mapHttpErrorStatus(response.statusCode, response.body),
          detail: '$modelId (HTTP ${response.statusCode}): $snippet',
        );
      }

      // Final fallback: verify the key itself against the models list endpoint.
      final Uri listUri = Uri.parse('$_baseUrl?pageSize=1');
      final http.Response listResp =
          await _client.get(listUri, headers: headers).timeout(timeout);
      if (listResp.statusCode == 200) {
        return const AiKeyValidationResult.valid();
      }
      final String listSnippet = _summarizeApiError(listResp.body);
      debugPrint(
        '[AiMealPhotoService] Key validation models list failed '
        '(HTTP ${listResp.statusCode}): $listSnippet',
      );
      return AiKeyValidationResult.invalid(
        _mapHttpErrorStatus(listResp.statusCode, listResp.body),
        detail: lastFailureDetail ??
            'models?pageSize=1 (HTTP ${listResp.statusCode}): $listSnippet',
      );
    } on TimeoutException {
      return const AiKeyValidationResult.invalid(
        AiMealPhotoErrorType.networkError,
      );
    } on SocketException {
      return const AiKeyValidationResult.invalid(
        AiMealPhotoErrorType.networkError,
      );
    } on http.ClientException {
      return const AiKeyValidationResult.invalid(
        AiMealPhotoErrorType.networkError,
      );
    }
  }

  /// Sends [imageBytes] to Gemini requesting a strict JSON breakdown of
  /// detected foods, estimated grams, calories, protein, carbs, fats, and fiber.
  ///
  /// Uses ChefLab's `v1beta` REST endpoint and `x-goog-api-key` header,
  /// automatically falling back across all active vision-compatible models on
  /// HTTP `404` or `503`.
  Future<AiMealAnalysisResult> analyzeMealImage({
    required Uint8List imageBytes,
    required String mimeType,
    required String apiKey,
    GeminiModelOption preferredModel = GeminiModelOption.gemini35FlashLite,
    String languageCode = 'en',
  }) async {
    final String trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      throw const AiMealPhotoException(AiMealPhotoErrorType.missingApiKey);
    }
    if (imageBytes.isEmpty) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.emptyResponse,
        detail: 'Empty image payload.',
      );
    }

    final String encodedImage = base64Encode(imageBytes);
    final String safeMime = _normalizeMimeType(mimeType);
    final Map<String, dynamic> requestBody = _buildRequestPayload(
      encodedImage: encodedImage,
      mimeType: safeMime,
      languageCode: languageCode,
    );

    return _executeGenerateContent(
      requestBody: requestBody,
      apiKey: trimmedKey,
      preferredModel: preferredModel,
    );
  }

  /// Sends a plain-language [mealDescription] (e.g. *"2 scrambled eggs, 1
  /// cheese arepa, and coffee with milk"*) to Gemini requesting the same strict
  /// JSON breakdown of foods, estimated grams, calories, protein, carbs, fats,
  /// and fiber.
  ///
  /// Reuses the exact same Gemini 3.5 default model, `v1beta` endpoint,
  /// `x-goog-api-key` header, and `404`/`503`/`500` fallback chain as
  /// [analyzeMealImage].
  Future<AiMealAnalysisResult> analyzeMealText({
    required String mealDescription,
    required String apiKey,
    GeminiModelOption preferredModel = GeminiModelOption.gemini35FlashLite,
    String languageCode = 'en',
  }) async {
    final String trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      throw const AiMealPhotoException(AiMealPhotoErrorType.missingApiKey);
    }
    final String cleanDescription = mealDescription.trim();
    if (cleanDescription.isEmpty) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.emptyResponse,
        detail: 'Empty meal description.',
      );
    }

    final Map<String, dynamic> requestBody = _buildTextRequestPayload(
      mealDescription: cleanDescription,
      languageCode: languageCode,
    );

    return _executeGenerateContent(
      requestBody: requestBody,
      apiKey: trimmedKey,
      preferredModel: preferredModel,
    );
  }

  Future<AiMealAnalysisResult> _executeGenerateContent({
    required Map<String, dynamic> requestBody,
    required String apiKey,
    required GeminiModelOption preferredModel,
  }) async {
    final List<String> modelsToTry = preferredModel.fallbackChain();
    final String serializedBody = jsonEncode(requestBody);

    final List<String> attemptedModels = <String>[];
    final List<String> attemptDiagnostics = <String>[];
    AiMealPhotoErrorType lastRetryableType =
        AiMealPhotoErrorType.serviceUnavailable;
    int? lastStatusCode;
    String? lastResponseBody;

    for (int i = 0; i < modelsToTry.length; i++) {
      final String modelId = modelsToTry[i];
      attemptedModels.add(modelId);
      final Uri uri = Uri.parse('$_baseUrl/$modelId:generateContent');

      http.Response response;
      try {
        response = await _client
            .post(
              uri,
              headers: <String, String>{
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: serializedBody,
            )
            .timeout(timeout);
      } on TimeoutException catch (e) {
        throw AiMealPhotoException(
          AiMealPhotoErrorType.networkError,
          detail: 'Model $modelId timeout: ${e.message ?? 'request timed out'}',
          attemptedModels: List<String>.unmodifiable(attemptedModels),
        );
      } on SocketException catch (e) {
        throw AiMealPhotoException(
          AiMealPhotoErrorType.networkError,
          detail: 'Model $modelId network error: ${e.message}',
          attemptedModels: List<String>.unmodifiable(attemptedModels),
        );
      } on http.ClientException catch (e) {
        throw AiMealPhotoException(
          AiMealPhotoErrorType.networkError,
          detail: 'Model $modelId client error: ${e.message}',
          attemptedModels: List<String>.unmodifiable(attemptedModels),
        );
      }

      if (response.statusCode == 200) {
        final ({List<AiDetectedFoodItem> items, String? notes}) parsed =
            parseGeminiResponseBody(response.body);
        return AiMealAnalysisResult(
          items: parsed.items,
          modelUsed: modelId,
          usedFallbackModel: i > 0,
          notes: parsed.notes,
        );
      }

      final String errorSnippet = _summarizeApiError(response.body);
      debugPrint(
        '[AiMealPhotoService] Model $modelId failed '
        '(HTTP ${response.statusCode}): $errorSnippet',
      );

      if (response.statusCode == 404 ||
          response.statusCode == 503 ||
          response.statusCode == 500) {
        lastStatusCode = response.statusCode;
        lastResponseBody = response.body;
        lastRetryableType = response.statusCode == 404
            ? AiMealPhotoErrorType.modelNotFound
            : AiMealPhotoErrorType.serviceUnavailable;
        attemptDiagnostics.add(
          '$modelId (HTTP ${response.statusCode}): $errorSnippet',
        );
        continue;
      }

      throw AiMealPhotoException(
        _mapHttpErrorStatus(response.statusCode, response.body),
        statusCode: response.statusCode,
        detail: '$modelId (HTTP ${response.statusCode}): $errorSnippet',
        attemptedModels: List<String>.unmodifiable(attemptedModels),
        responseBody: response.body,
      );
    }

    final String lastAttemptSummary = attemptDiagnostics.isNotEmpty
        ? attemptDiagnostics.last
        : 'No models succeeded';
    final String summaryDetail =
        'Tried [${attemptedModels.join(', ')}]. Last error: $lastAttemptSummary';
    debugPrint('[AiMealPhotoService] All fallback models failed: $summaryDetail');

    throw AiMealPhotoException(
      lastRetryableType,
      statusCode: lastStatusCode,
      detail: summaryDetail,
      attemptedModels: List<String>.unmodifiable(attemptedModels),
      responseBody: lastResponseBody,
    );
  }

  /// Parses the full HTTP response body from Gemini `generateContent` into
  /// validated [AiDetectedFoodItem] rows.
  static ({List<AiDetectedFoodItem> items, String? notes})
      parseGeminiResponseBody(String responseBody) {
    final Object? decoded;
    try {
      decoded = jsonDecode(responseBody);
    } catch (e, st) {
      AppLogger.error(
        'AiMealPhotoService',
        e,
        st,
        'Gemini response body is not valid JSON',
      );
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.malformedResponse,
        detail: 'Response body is not valid JSON.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.malformedResponse,
        detail: 'Top-level Gemini payload is not a JSON object.',
      );
    }

    final Object? candidates = decoded['candidates'];
    if (candidates is! List<dynamic> || candidates.isEmpty) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.emptyResponse,
        detail: 'No candidates returned by Gemini.',
      );
    }

    final Object? firstCandidate = candidates.first;
    if (firstCandidate is! Map<String, dynamic>) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.malformedResponse,
        detail: 'Candidate entry is not a JSON object.',
      );
    }

    final Object? content = firstCandidate['content'];
    if (content is! Map<String, dynamic>) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.emptyResponse,
        detail: 'Candidate content is missing.',
      );
    }

    final Object? parts = content['parts'];
    if (parts is! List<dynamic> || parts.isEmpty) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.emptyResponse,
        detail: 'Candidate parts are empty.',
      );
    }

    final StringBuffer buffer = StringBuffer();
    for (final Object? part in parts) {
      if (part is Map<String, dynamic> && part['text'] is String) {
        buffer.write(part['text'] as String);
      }
    }

    final String rawText = buffer.toString().trim();
    if (rawText.isEmpty) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.emptyResponse,
        detail: 'Empty text content from Gemini.',
      );
    }

    return parseDetectedItemsJson(rawText);
  }

  /// Parses strict JSON text describing detected meal items (also strips
  /// accidental markdown code fences and accepts resilient field aliases).
  static ({List<AiDetectedFoodItem> items, String? notes})
      parseDetectedItemsJson(String rawText) {
    final String cleaned = _stripCodeFences(rawText).trim();
    if (cleaned.isEmpty) {
      throw const AiMealPhotoException(AiMealPhotoErrorType.emptyResponse);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(cleaned);
    } catch (e, st) {
      AppLogger.error(
        'AiMealPhotoService',
        e,
        st,
        'Gemini model output text is not valid JSON',
      );
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.malformedResponse,
        detail: 'Model text is not valid JSON.',
      );
    }

    List<dynamic>? rawItems;
    String? notes;

    if (decoded is List<dynamic>) {
      rawItems = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final Object? candidateList =
          decoded['items'] ?? decoded['foods'] ?? decoded['alimentos'];
      if (candidateList is List<dynamic>) {
        rawItems = candidateList;
      } else {
        throw const AiMealPhotoException(
          AiMealPhotoErrorType.malformedResponse,
          detail: 'Missing "items" array in JSON response.',
        );
      }
      final Object? rawNotes = decoded['notes'] ?? decoded['notas'];
      if (rawNotes is String && rawNotes.trim().isNotEmpty) {
        notes = rawNotes.trim();
      }
    } else {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.malformedResponse,
        detail: 'Expected JSON object or array.',
      );
    }

    final List<AiDetectedFoodItem> items = <AiDetectedFoodItem>[];
    for (int i = 0; i < rawItems.length; i++) {
      final Object? raw = rawItems[i];
      if (raw is! Map<String, dynamic>) {
        continue;
      }
      final AiDetectedFoodItem? parsed = _parseSingleItem(raw, i);
      if (parsed != null) {
        items.add(parsed);
      }
    }

    if (items.isEmpty) {
      throw const AiMealPhotoException(
        AiMealPhotoErrorType.emptyResponse,
        detail: 'No valid food items found in response.',
      );
    }

    return (items: List<AiDetectedFoodItem>.unmodifiable(items), notes: notes);
  }

  static AiDetectedFoodItem? _parseSingleItem(
    Map<String, dynamic> map,
    int index,
  ) {
    final String? name = _firstNonEmptyString(map, const <String>[
      'name',
      'food',
      'food_name',
      'foodName',
      'item',
      'nombre',
    ]);
    if (name == null) {
      return null;
    }

    final double? parsedGrams = _firstNonNegativeDouble(map, const <String>[
      'estimated_grams',
      'estimatedGrams',
      'grams',
      'portion_grams',
      'portionGrams',
      'weight_grams',
      'weightGrams',
      'gramos',
    ]);
    final double grams =
        (parsedGrams != null && parsedGrams > 0) ? parsedGrams : 100.0;

    final double protein = _firstNonNegativeDouble(map, const <String>[
          'protein_grams',
          'proteinGrams',
          'protein',
          'proteins',
          'proteina',
        ]) ??
        0.0;

    final double carbs = _firstNonNegativeDouble(map, const <String>[
          'carbs_grams',
          'carbsGrams',
          'carbs',
          'carbohydrates',
          'total_carbs',
          'carbohidratos',
        ]) ??
        0.0;

    final double fats = _firstNonNegativeDouble(map, const <String>[
          'fats_grams',
          'fatsGrams',
          'fat_grams',
          'fatGrams',
          'fats',
          'fat',
          'grasas',
        ]) ??
        0.0;

    final double fiber = _firstNonNegativeDouble(map, const <String>[
          'fiber_grams',
          'fiberGrams',
          'fiber',
          'dietary_fiber',
          'fibra',
        ]) ??
        0.0;

    final double? parsedCalories = _firstNonNegativeDouble(map, const <String>[
      'calories',
      'kcal',
      'energy_kcal',
      'energyKcal',
      'calorias',
    ]);

    final double computedMacroCalories =
        (protein * 4.0) + (carbs * 4.0) + (fats * 9.0);
    final double calories = (parsedCalories != null && parsedCalories > 0)
        ? parsedCalories
        : computedMacroCalories;

    return AiDetectedFoodItem(
      id: 'ai_${index}_${name.toLowerCase().hashCode}',
      name: name,
      estimatedGrams: _round1(grams),
      calories: _round1(calories),
      proteinGrams: _round1(protein),
      carbsGrams: _round1(carbs),
      fatsGrams: _round1(fats),
      fiberGrams: _round1(fiber),
    );
  }

  static String? _firstNonEmptyString(
    Map<String, dynamic> map,
    List<String> keys,
  ) {
    for (final String key in keys) {
      final Object? value = map[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  static double? _firstNonNegativeDouble(
    Map<String, dynamic> map,
    List<String> keys,
  ) {
    for (final String key in keys) {
      if (!map.containsKey(key)) {
        continue;
      }
      final double? parsed = _parseDouble(map[key]);
      if (parsed != null) {
        return parsed < 0 ? 0.0 : parsed;
      }
    }
    return null;
  }

  static double? _parseDouble(Object? raw) {
    if (raw == null) {
      return null;
    }
    if (raw is num) {
      final double value = raw.toDouble();
      return value.isFinite ? value : null;
    }
    if (raw is String) {
      final String normalized = raw.trim().replaceAll(',', '.');
      final RegExpMatch? match =
          RegExp(r'-?\d+(?:\.\d+)?').firstMatch(normalized);
      if (match == null) {
        return null;
      }
      final double? value = double.tryParse(match.group(0)!);
      return (value != null && value.isFinite) ? value : null;
    }
    return null;
  }

  static String _stripCodeFences(String raw) {
    final String trimmed = raw.trim();
    if (!trimmed.startsWith('```')) {
      return trimmed;
    }
    final int firstNewline = trimmed.indexOf('\n');
    if (firstNewline == -1) {
      return trimmed;
    }
    String inner = trimmed.substring(firstNewline + 1);
    final int lastFence = inner.lastIndexOf('```');
    if (lastFence != -1) {
      inner = inner.substring(0, lastFence);
    }
    return inner.trim();
  }

  static double _round1(double value) => (value * 10.0).round() / 10.0;

  static String _normalizeMimeType(String mimeType) {
    final String lower = mimeType.trim().toLowerCase();
    if (lower == 'image/png' ||
        lower == 'image/webp' ||
        lower == 'image/heic' ||
        lower == 'image/heif' ||
        lower == 'image/jpeg') {
      return lower;
    }
    if (lower == 'image/jpg') {
      return 'image/jpeg';
    }
    return 'image/jpeg';
  }

  static AiMealPhotoErrorType _mapHttpErrorStatus(
    int statusCode, [
    String? responseBody,
  ]) {
    final String lowerMsg =
        (_extractApiErrorMessage(responseBody ?? '') ?? responseBody ?? '')
            .toLowerCase();
    if (statusCode == 401 ||
        statusCode == 403 ||
        (statusCode == 400 &&
            (lowerMsg.contains('api key') ||
                lowerMsg.contains('api_key_invalid')))) {
      return AiMealPhotoErrorType.invalidApiKey;
    }
    if (statusCode == 404) {
      return AiMealPhotoErrorType.modelNotFound;
    }
    if (statusCode == 429) {
      return AiMealPhotoErrorType.quotaExceeded;
    }
    if (statusCode >= 500) {
      return AiMealPhotoErrorType.serviceUnavailable;
    }
    return AiMealPhotoErrorType.malformedResponse;
  }

  static String _summarizeApiError(String body) {
    final String? extracted = _extractApiErrorMessage(body);
    if (extracted != null && extracted.trim().isNotEmpty) {
      return extracted.trim();
    }
    final String compact = body.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (compact.isEmpty) {
      return 'Empty error body';
    }
    return compact.length <= 220 ? compact : '${compact.substring(0, 220)}…';
  }

  static String? _extractApiErrorMessage(String body) {
    try {
      final Object? decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final Object? err = decoded['error'];
        if (err is Map<String, dynamic> && err['message'] is String) {
          return err['message'] as String;
        }
      }
    } catch (e, st) {
      AppLogger.warning(
        'AiMealPhotoService',
        'Could not parse JSON error payload from Gemini',
        error: e,
      );
      AppLogger.error('AiMealPhotoService', e, st);
    }
    return null;
  }

  static Map<String, dynamic> _buildRequestPayload({
    required String encodedImage,
    required String mimeType,
    required String languageCode,
  }) {
    final String targetLanguage =
        languageCode == 'es' ? 'Spanish' : 'English';

    final String prompt =
        'Analyze this meal photo and identify each distinct visible food item '
        'with realistic nutrition estimates for the visible portion shown on '
        'the plate/bowl/cup. Write every food "name" in $targetLanguage.\n'
        'Return ONLY valid JSON (no markdown fences, no commentary) matching '
        'this exact structure:\n'
        '{\n'
        '  "items": [\n'
        '    {\n'
        '      "name": "Food name",\n'
        '      "estimated_grams": 150,\n'
        '      "calories": 240,\n'
        '      "protein_grams": 32.0,\n'
        '      "carbs_grams": 12.0,\n'
        '      "fats_grams": 6.5,\n'
        '      "fiber_grams": 2.0\n'
        '    }\n'
        '  ],\n'
        '  "notes": "Optional brief portion note"\n'
        '}\n'
        'If no food is visible, return {"items": []}.';

    return <String, dynamic>{
      'contents': <Map<String, dynamic>>[
        <String, dynamic>{
          'parts': <Map<String, dynamic>>[
            <String, dynamic>{'text': prompt},
            <String, dynamic>{
              'inline_data': <String, String>{
                'mime_type': mimeType,
                'data': encodedImage,
              },
            },
          ],
        },
      ],
      'generationConfig': <String, dynamic>{
        'temperature': 0.2,
        'responseMimeType': 'application/json',
      },
    };
  }

  static Map<String, dynamic> _buildTextRequestPayload({
    required String mealDescription,
    required String languageCode,
  }) {
    final String targetLanguage =
        languageCode == 'es' ? 'Spanish' : 'English';

    final String prompt =
        'Analyze this meal description and break it down into each distinct '
        'food item with realistic nutrition estimates for the stated or '
        'typical serving portion. Write every food "name" in $targetLanguage.\n'
        'Meal description: "$mealDescription"\n'
        'Return ONLY valid JSON (no markdown fences, no commentary) matching '
        'this exact structure:\n'
        '{\n'
        '  "items": [\n'
        '    {\n'
        '      "name": "Food name",\n'
        '      "estimated_grams": 150,\n'
        '      "calories": 240,\n'
        '      "protein_grams": 32.0,\n'
        '      "carbs_grams": 12.0,\n'
        '      "fats_grams": 6.5,\n'
        '      "fiber_grams": 2.0\n'
        '    }\n'
        '  ],\n'
        '  "notes": "Optional brief portion assumption"\n'
        '}\n'
        'If the description does not mention any food, return {"items": []}.';

    return <String, dynamic>{
      'contents': <Map<String, dynamic>>[
        <String, dynamic>{
          'parts': <Map<String, dynamic>>[
            <String, dynamic>{'text': prompt},
          ],
        },
      ],
      'generationConfig': <String, dynamic>{
        'temperature': 0.2,
        'responseMimeType': 'application/json',
      },
    };
  }
}

final Provider<AiMealPhotoService> aiMealPhotoServiceProvider =
    Provider<AiMealPhotoService>((Ref ref) => AiMealPhotoService());
