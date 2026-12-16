import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/database/daos/food_dao.dart';

/// Single food clause extracted from a natural spoken/typed phrase before
/// database matching (e.g. `"150 gramos de pollo"` -> qty 150, isGramUnit true,
/// query `"pollo"`).
class ParsedVoiceClause {
  const ParsedVoiceClause({
    required this.rawClause,
    required this.quantity,
    required this.isGramUnit,
    required this.foodQuery,
    this.unitHint,
  });

  final String rawClause;
  final double quantity;
  final bool isGramUnit;
  final String foodQuery;
  final String? unitHint;
}

/// Resolved meal item ready for user preview/editing prior to inserting into
/// `DailyLogs`.
class VoiceMealMatch {
  const VoiceMealMatch({
    required this.clause,
    required this.food,
    required this.quantity,
    required this.unitLabelEn,
    required this.unitLabelEs,
    required this.totalGrams,
  });

  final ParsedVoiceClause clause;
  final Food food;
  final double quantity;
  final String unitLabelEn;
  final String unitLabelEs;
  final double totalGrams;

  double get calories => food.caloriesPer100g * (totalGrams / 100.0);
  double get proteinGrams => food.proteinPer100g * (totalGrams / 100.0);
  double get carbsGrams => food.carbsPer100g * (totalGrams / 100.0);
  double get fatsGrams => food.fatsPer100g * (totalGrams / 100.0);

  VoiceMealMatch copyWith({
    double? quantity,
    double? totalGrams,
  }) {
    return VoiceMealMatch(
      clause: clause,
      food: food,
      quantity: quantity ?? this.quantity,
      unitLabelEn: unitLabelEn,
      unitLabelEs: unitLabelEs,
      totalGrams: totalGrams ?? this.totalGrams,
    );
  }
}

/// Pure Dart bilingual (ES/EN) parser converting natural spoken meal phrases
/// into structured food queries and resolving them offline against [FoodDao].
abstract final class VoiceMealParser {
  static const Map<String, double> _numberWords = <String, double>{
    // Spanish
    'medio': 0.5,
    'media': 0.5,
    'un': 1.0,
    'una': 1.0,
    'uno': 1.0,
    'dos': 2.0,
    'tres': 3.0,
    'cuatro': 4.0,
    'cinco': 5.0,
    'seis': 6.0,
    'siete': 7.0,
    'ocho': 8.0,
    'nueve': 9.0,
    'diez': 10.0,
    // English
    'half': 0.5,
    'a': 1.0,
    'an': 1.0,
    'one': 1.0,
    'two': 2.0,
    'three': 3.0,
    'four': 4.0,
    'five': 5.0,
    'six': 6.0,
    'seven': 7.0,
    'eight': 8.0,
    'nine': 9.0,
    'ten': 10.0,
  };

  static const Set<String> _gramUnits = <String>{
    'g',
    'gr',
    'grs',
    'gramo',
    'gramos',
    'gram',
    'grams',
    'ml',
    'mililitro',
    'mililitros',
    'milliliter',
    'milliliters',
  };

  static const Map<String, String> _householdUnitKeywords = <String, String>{
    'taza': 'cup',
    'tazas': 'cup',
    'cup': 'cup',
    'cups': 'cup',
    'cucharada': 'tbsp',
    'cucharadas': 'tbsp',
    'tbsp': 'tbsp',
    'tablespoon': 'tbsp',
    'tablespoons': 'tbsp',
    'cucharadita': 'tsp',
    'cucharaditas': 'tsp',
    'tsp': 'tsp',
    'teaspoon': 'tsp',
    'teaspoons': 'tsp',
    'tajada': 'slice',
    'tajadas': 'slice',
    'rebanada': 'slice',
    'rebanadas': 'slice',
    'slice': 'slice',
    'slices': 'slice',
    'vaso': 'glass',
    'vasos': 'glass',
    'glass': 'glass',
    'glasses': 'glass',
    'lata': 'can',
    'latas': 'can',
    'can': 'can',
    'cans': 'can',
    'scoop': 'scoop',
    'scoops': 'scoop',
    'medida': 'scoop',
    'medidas': 'scoop',
    'unidad': 'unit',
    'unidades': 'unit',
    'porcion': 'serving',
    'porciones': 'serving',
    'serving': 'serving',
    'servings': 'serving',
  };

  static const Set<String> _connectorStopWords = <String>{
    'de',
    'del',
    'la',
    'el',
    'los',
    'las',
    'of',
    'the',
  };

  static String _stripDiacritics(String input) {
    const Map<String, String> map = <String, String>{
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
    final StringBuffer sb = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final String ch = input[i];
      sb.write(map[ch] ?? ch.toLowerCase());
    }
    return sb.toString();
  }

  /// Splits a spoken transcript into structured [ParsedVoiceClause]s.
  static List<ParsedVoiceClause> parseTranscript(String transcript) {
    final String normalized = _stripDiacritics(transcript)
        .replaceAll(RegExp(r'[\n;+]'), ',')
        .replaceAll(RegExp(r'\s+(?:y|e|con|mas|and|with)\s+'), ',')
        .trim();

    if (normalized.isEmpty) {
      return const <ParsedVoiceClause>[];
    }

    final List<String> rawParts = normalized
        .split(',')
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toList();

    final List<ParsedVoiceClause> results = <ParsedVoiceClause>[];
    for (final String part in rawParts) {
      final ParsedVoiceClause? clause = _parseSingleClause(part);
      if (clause != null) {
        results.add(clause);
      }
    }
    return List<ParsedVoiceClause>.unmodifiable(results);
  }

  static ParsedVoiceClause? _parseSingleClause(String rawClause) {
    // Separate glued number+unit tokens like "150g" or "200ml" -> "150 g"
    final String spaced = rawClause
        .replaceAllMapped(
          RegExp(r'(\d+(?:[.,]\d+)?)(g|gr|grs|ml)\b'),
          (Match m) => '${m.group(1)} ${m.group(2)}',
        )
        .replaceAll(RegExp(r'[^\w\s.,]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (spaced.isEmpty) {
      return null;
    }

    final List<String> tokens = spaced.split(' ');
    int cursor = 0;

    // 1. Parse optional leading quantity (number or word).
    double quantity = 1.0;
    final double? numericLead = double.tryParse(
      tokens[cursor].replaceAll(',', '.'),
    );
    if (numericLead != null && numericLead > 0) {
      quantity = numericLead;
      cursor++;
    } else if (_numberWords.containsKey(tokens[cursor])) {
      quantity = _numberWords[tokens[cursor]]!;
      cursor++;
    }

    if (cursor >= tokens.length) {
      return null;
    }

    // 2. Parse optional unit right after quantity.
    bool isGramUnit = false;
    String? unitHint;
    if (_gramUnits.contains(tokens[cursor])) {
      isGramUnit = true;
      cursor++;
    } else if (_householdUnitKeywords.containsKey(tokens[cursor])) {
      unitHint = _householdUnitKeywords[tokens[cursor]];
      cursor++;
    }

    // 3. Skip connectors ("de", "of", "the", ...).
    while (cursor < tokens.length &&
        _connectorStopWords.contains(tokens[cursor])) {
      cursor++;
    }

    if (cursor >= tokens.length) {
      return null;
    }

    final String foodQuery = tokens.sublist(cursor).join(' ').trim();
    if (foodQuery.isEmpty) {
      return null;
    }

    return ParsedVoiceClause(
      rawClause: rawClause,
      quantity: quantity,
      isGramUnit: isGramUnit,
      foodQuery: foodQuery,
      unitHint: unitHint,
    );
  }

  /// Resolves a spoken transcript against Drift's offline [FoodDao], returning
  /// matched items ready for preview and confirmation.
  static Future<List<VoiceMealMatch>> resolveTranscript({
    required String transcript,
    required FoodDao foodDao,
  }) async {
    final List<ParsedVoiceClause> clauses = parseTranscript(transcript);
    final List<VoiceMealMatch> matches = <VoiceMealMatch>[];

    for (final ParsedVoiceClause clause in clauses) {
      final Food? matchedFood = await _findBestFood(clause.foodQuery, foodDao);
      if (matchedFood == null) {
        continue;
      }

      if (clause.isGramUnit) {
        matches.add(
          VoiceMealMatch(
            clause: clause,
            food: matchedFood,
            quantity: clause.quantity,
            unitLabelEn: '1 g',
            unitLabelEs: '1 g',
            totalGrams: clause.quantity,
          ),
        );
        continue;
      }

      final List<FoodUnit> units = await foodDao.getUnitsForFood(matchedFood.id);
      FoodUnit? chosenUnit;
      if (clause.unitHint != null && units.isNotEmpty) {
        for (final FoodUnit u in units) {
          final String combined =
              '${u.unitNameEn} ${u.unitNameEs}'.toLowerCase();
          if (combined.contains(clause.unitHint!)) {
            chosenUnit = u;
            break;
          }
        }
      }
      chosenUnit ??= units.isNotEmpty ? units.first : null;

      if (chosenUnit != null) {
        matches.add(
          VoiceMealMatch(
            clause: clause,
            food: matchedFood,
            quantity: clause.quantity,
            unitLabelEn: chosenUnit.unitNameEn,
            unitLabelEs: chosenUnit.unitNameEs,
            totalGrams: clause.quantity * chosenUnit.gramsEquivalent,
          ),
        );
      } else {
        matches.add(
          VoiceMealMatch(
            clause: clause,
            food: matchedFood,
            quantity: clause.quantity,
            unitLabelEn: '100 g',
            unitLabelEs: '100 g',
            totalGrams: clause.quantity * 100.0,
          ),
        );
      }
    }

    return matches;
  }

  static Future<Food?> _findBestFood(String query, FoodDao foodDao) async {
    final List<Food> direct = await foodDao.searchFoods(query);
    if (direct.isNotEmpty) {
      return direct.first;
    }

    // Try singularizing plural Spanish/English words (e.g. "huevos" -> "huevo",
    // "arepas" -> "arepa", "eggs" -> "egg").
    final List<String> words = query.split(' ');
    final String singularized = words
        .map((String w) {
          if (w.length > 3 && w.endsWith('es') && !w.endsWith('tes')) {
            return w.substring(0, w.length - 1);
          }
          if (w.length > 2 && w.endsWith('s')) {
            return w.substring(0, w.length - 1);
          }
          return w;
        })
        .join(' ');

    if (singularized != query) {
      final List<Food> singularMatches = await foodDao.searchFoods(singularized);
      if (singularMatches.isNotEmpty) {
        return singularMatches.first;
      }
    }

    // Fallback: search by first meaningful word (e.g. "pollo asado" -> "pollo").
    for (final String token in words) {
      if (token.length < 3) continue;
      final String stem = token.endsWith('s') && token.length > 3
          ? token.substring(0, token.length - 1)
          : token;
      final List<Food> tokenMatches = await foodDao.searchFoods(stem);
      if (tokenMatches.isNotEmpty) {
        return tokenMatches.first;
      }
    }

    return null;
  }
}
