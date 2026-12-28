import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/food_log/data/nutrition_label_ocr_parser.dart';

/// Outcome of an offline nutrition-label OCR scan attempt.
enum OcrScanStatus {
  success,
  cancelled,
  unsupportedPlatform,
  noValuesFound,
  error,
}

/// Result returned by [NutritionLabelOcrService].
class OcrScanResult {
  const OcrScanResult({
    required this.status,
    this.parsed,
    this.rawText,
  });

  final OcrScanStatus status;
  final ParsedNutritionLabel? parsed;
  final String? rawText;
}

/// Offline OCR service using `image_picker` + ML Kit `TextRecognizer` on
/// Android and iOS, degrading cleanly without crashing on desktop/web.
class NutritionLabelOcrService {
  NutritionLabelOcrService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  bool get isSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<OcrScanResult> scanFromSource(ImageSource source) async {
    if (!isSupported) {
      return const OcrScanResult(status: OcrScanStatus.unsupportedPlatform);
    }

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1800,
        imageQuality: 90,
      );
      if (file == null) {
        return const OcrScanResult(status: OcrScanStatus.cancelled);
      }

      final InputImage inputImage = InputImage.fromFilePath(file.path);
      final TextRecognizer recognizer = TextRecognizer(
        script: TextRecognitionScript.latin,
      );

      try {
        final RecognizedText recognized = await recognizer.processImage(
          inputImage,
        );
        final String rawText = recognized.text;
        final ParsedNutritionLabel parsed =
            NutritionLabelOcrParser.parse(rawText);

        if (!parsed.hasAnyValue) {
          return OcrScanResult(
            status: OcrScanStatus.noValuesFound,
            parsed: parsed,
            rawText: rawText,
          );
        }

        return OcrScanResult(
          status: OcrScanStatus.success,
          parsed: parsed,
          rawText: rawText,
        );
      } finally {
        await recognizer.close();
      }
    } catch (e, st) {
      AppLogger.error(
        'NutritionLabelOcrService',
        e,
        st,
        'Offline OCR scan failed',
      );
      return const OcrScanResult(status: OcrScanStatus.error);
    }
  }
}

/// Provider exposing the offline nutrition label OCR service.
final Provider<NutritionLabelOcrService> nutritionLabelOcrServiceProvider =
    Provider<NutritionLabelOcrService>((Ref ref) {
  return NutritionLabelOcrService();
});
