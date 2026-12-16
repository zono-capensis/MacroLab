/// Structured nutritional values extracted offline from a printed label via OCR.
class ParsedNutritionLabel {
  const ParsedNutritionLabel({
    this.servingSizeGrams,
    this.calories,
    this.proteinGrams,
    this.carbsGrams,
    this.sugarGrams,
    this.fatsGrams,
    this.saturatedFatGrams,
    this.fiberGrams,
    this.sodiumMg,
  });

  final double? servingSizeGrams;
  final double? calories;
  final double? proteinGrams;
  final double? carbsGrams;
  final double? sugarGrams;
  final double? fatsGrams;
  final double? saturatedFatGrams;
  final double? fiberGrams;
  final double? sodiumMg;

  int get matchedFieldCount {
    int count = 0;
    if (servingSizeGrams != null) count++;
    if (calories != null) count++;
    if (proteinGrams != null) count++;
    if (carbsGrams != null) count++;
    if (sugarGrams != null) count++;
    if (fatsGrams != null) count++;
    if (saturatedFatGrams != null) count++;
    if (fiberGrams != null) count++;
    if (sodiumMg != null) count++;
    return count;
  }

  bool get hasAnyValue => matchedFieldCount > 0;
}

/// Pure Dart bilingual (ES/EN) parser that extracts nutrition facts from raw
/// OCR text captured off packaged food labels (Colombian INVIMA & US FDA formats).
abstract final class NutritionLabelOcrParser {
  static double? _parseNum(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return double.tryParse(raw.replaceAll(',', '.'));
  }

  /// Strips Spanish diacritics and normalizes case/spacing while keeping
  /// newlines intact for line-aware matching.
  static String _normalize(String input) {
    const Map<String, String> replacements = <String, String>{
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
      'Á': 'a',
      'É': 'e',
      'Í': 'i',
      'Ó': 'o',
      'Ú': 'u',
      'Ü': 'u',
      'Ñ': 'n',
    };

    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final String ch = input[i];
      buffer.write(replacements[ch] ?? ch.toLowerCase());
    }
    return buffer
        .toString()
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ');
  }

  /// Parses raw OCR [rawText] into a [ParsedNutritionLabel].
  static ParsedNutritionLabel parse(String rawText) {
    if (rawText.trim().isEmpty) {
      return const ParsedNutritionLabel();
    }
    final String text = _normalize(rawText);

    final double? servingSizeGrams = _extractServingSize(text);
    final double? calories = _extractCalories(text);
    final double? saturatedFatGrams = _extractSaturatedFat(text);
    final double? fatsGrams = _extractTotalFat(text);
    final double? sodiumMg = _extractSodiumMg(text);
    final double? carbsGrams = _extractCarbs(text);
    final double? fiberGrams = _extractFiber(text);
    final double? sugarGrams = _extractSugars(text);
    final double? proteinGrams = _extractProtein(text);

    return ParsedNutritionLabel(
      servingSizeGrams: servingSizeGrams,
      calories: calories,
      proteinGrams: proteinGrams,
      carbsGrams: carbsGrams,
      sugarGrams: sugarGrams,
      fatsGrams: fatsGrams,
      saturatedFatGrams: saturatedFatGrams,
      fiberGrams: fiberGrams,
      sodiumMg: sodiumMg,
    );
  }

  static double? _extractServingSize(String text) {
    // 1. Prefer parenthetical weight like "Serving size: 1 cup (240 ml)" or
    //    "Tamaño de porción: 2 tajadas (56 g)".
    final RegExp parenPattern = RegExp(
      r'(?:tamano(?:\s+(?:de\s+la|de|por))?\s+porcion|porcion|serving\s+size)'
      r'[^\n,;]{0,40}\(\s*(\d+(?:[.,]\d+)?)\s*(?:g|gr|gramos|ml)\b',
    );
    final RegExpMatch? parenMatch = parenPattern.firstMatch(text);
    if (parenMatch != null) {
      return _parseNum(parenMatch.group(1));
    }

    // 2. Direct weight right after serving size label: "Tamaño por porción 30g"
    final RegExp directPattern = RegExp(
      r'(?:tamano(?:\s+(?:de\s+la|de|por))?\s+porcion|porcion|serving\s+size)'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr|gramos|ml)\b',
    );
    final RegExpMatch? directMatch = directPattern.firstMatch(text);
    if (directMatch != null) {
      return _parseNum(directMatch.group(1));
    }

    // 3. Explicit "por 100 g" / "per 100 g" header fallback.
    final RegExp per100Pattern = RegExp(
      r'(?:por|per)\s+100\s*(?:g|gr|ml)\b',
    );
    if (per100Pattern.hasMatch(text)) {
      return 100.0;
    }

    return null;
  }

  static double? _extractCalories(String text) {
    // Remove "calories from fat" / "calorias de grasa" segments so we don't
    // accidentally capture fat-only calories instead of total calories.
    final String cleaned = text.replaceAll(
      RegExp(
        r'(?:calorias\s+de\s+(?:la\s+)?grasa|calories\s+from\s+fat)'
        r'[:\s]*\d+(?:[.,]\d+)?\s*(?:kcal|cal)?',
      ),
      ' ',
    );

    // 1. Direct kcal label: "Calorías 120", "Calories: 240 kcal", "Energía 150 kcal"
    //    (skipping values explicitly labeled as kJ).
    final RegExp kcalPattern = RegExp(
      r'(?:calorias|calories|energia|valor\s+energetico|energy)'
      r'(?:\s*\([^)]*\))?[:\s]*(\d+(?:[.,]\d+)?)\b(?![\s]*kj\b)\s*(?:kcal|cal)?',
    );
    final RegExpMatch? kcalMatch = kcalPattern.firstMatch(cleaned);
    if (kcalMatch != null) {
      final double? value = _parseNum(kcalMatch.group(1));
      if (value != null && value <= 1000) {
        return value;
      }
    }

    // 2. Explicit "<num> kcal" anywhere (e.g. "502 kJ / 120 kcal")
    final RegExp explicitKcal = RegExp(r'(\d+(?:[.,]\d+)?)\s*kcal\b');
    final RegExpMatch? explicitMatch = explicitKcal.firstMatch(cleaned);
    if (explicitMatch != null) {
      return _parseNum(explicitMatch.group(1));
    }

    // 3. Fallback: kJ only -> convert to kcal.
    final RegExp kjPattern = RegExp(
      r'(?:energia|valor\s+energetico|energy)?[:\s]*(\d+(?:[.,]\d+)?)\s*kj\b',
    );
    final RegExpMatch? kjMatch = kjPattern.firstMatch(cleaned);
    if (kjMatch != null) {
      final double? kj = _parseNum(kjMatch.group(1));
      if (kj != null) {
        return double.parse((kj / 4.184).toStringAsFixed(1));
      }
    }

    return null;
  }

  static double? _extractSaturatedFat(String text) {
    final RegExp pattern = RegExp(
      r'(?:grasas?\s+saturadas?|saturated\s+fat|sat\.?\s*fat)'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)?\b',
    );
    final RegExpMatch? match = pattern.firstMatch(text);
    return _parseNum(match?.group(1));
  }

  static double? _extractTotalFat(String text) {
    // 1. Prefer explicit "Grasa Total" / "Total Fat" / "Grasas totales".
    final RegExp explicit = RegExp(
      r'(?:grasas?\s+total(?:es)?|total\s+fat)'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)?\b',
    );
    final RegExpMatch? explicitMatch = explicit.firstMatch(text);
    if (explicitMatch != null) {
      return _parseNum(explicitMatch.group(1));
    }

    // 2. Fallback: standalone "Grasa(s)" or "Fat" not qualified as saturated/trans/etc.
    final RegExp generic = RegExp(
      r'(?<!saturated\s)(?<!trans\s)(?<!from\s)(?<!de\s)'
      r'\b(?:grasas?|fat)\b(?!\s+(?:saturad|trans|mono|poli|poly|de\b))'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)\b',
    );
    final RegExpMatch? genericMatch = generic.firstMatch(text);
    return _parseNum(genericMatch?.group(1));
  }

  static double? _extractSodiumMg(String text) {
    final RegExp sodiumPattern = RegExp(
      r'\b(?:sodio|sodium)\b[:\s]*(\d+(?:[.,]\d+)?)\s*(mg|g|gr)?\b',
    );
    final RegExpMatch? match = sodiumPattern.firstMatch(text);
    if (match != null) {
      final double? value = _parseNum(match.group(1));
      if (value == null) {
        return null;
      }
      final String unit = (match.group(2) ?? 'mg').toLowerCase();
      if (unit == 'g' || unit == 'gr') {
        return value * 1000.0;
      }
      return value;
    }

    // Fallback: EU/Colombian labels listing "Sal" / "Salt" in grams (~400 mg sodium/g).
    final RegExp saltPattern = RegExp(
      r'\b(?:sal|salt)\b[:\s]*(\d+(?:[.,]\d+)?)\s*(g|gr)\b',
    );
    final RegExpMatch? saltMatch = saltPattern.firstMatch(text);
    if (saltMatch != null) {
      final double? saltGrams = _parseNum(saltMatch.group(1));
      if (saltGrams != null) {
        return double.parse((saltGrams * 400.0).toStringAsFixed(1));
      }
    }

    return null;
  }

  static double? _extractCarbs(String text) {
    final RegExp pattern = RegExp(
      r'(?:carbohidratos?\s+total(?:es)?|total\s+carbohydrates?|'
      r'hidratos\s+de\s+carbono|carbohidratos?|carbohydrates?|carbs?)'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)?\b',
    );
    final RegExpMatch? match = pattern.firstMatch(text);
    return _parseNum(match?.group(1));
  }

  static double? _extractFiber(String text) {
    final RegExp pattern = RegExp(
      r'(?:fibra\s+(?:dietaria|alimentaria|dietetica)|dietary\s+fiber|'
      r'\bfibra\b|\bfiber\b)'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)?\b',
    );
    final RegExpMatch? match = pattern.firstMatch(text);
    return _parseNum(match?.group(1));
  }

  static double? _extractSugars(String text) {
    // Prefer "Azúcares totales" / "Total Sugars" before generic sugars.
    final RegExp totalPattern = RegExp(
      r'(?:azucares?\s+total(?:es)?|total\s+sugars?)'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)?\b',
    );
    final RegExpMatch? totalMatch = totalPattern.firstMatch(text);
    if (totalMatch != null) {
      return _parseNum(totalMatch.group(1));
    }

    // Generic "Azúcares" / "Sugars" excluding "azucares anadidos" / "added sugars".
    final RegExp genericPattern = RegExp(
      r'(?<!added\s)\b(?:azucares?|sugars?)\b(?!\s+(?:anadid|agregad))'
      r'[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)?\b',
    );
    final RegExpMatch? genericMatch = genericPattern.firstMatch(text);
    return _parseNum(genericMatch?.group(1));
  }

  static double? _extractProtein(String text) {
    final RegExp pattern = RegExp(
      r'\b(?:proteinas?|proteins?)\b[:\s]*(\d+(?:[.,]\d+)?)\s*(?:g|gr)?\b',
    );
    final RegExpMatch? match = pattern.firstMatch(text);
    return _parseNum(match?.group(1));
  }
}
