/// Lowercases and removes common Spanish/Latin diacritics for accent-insensitive
/// offline search matching.
String normalizeSearchText(String input) {
  final String lower = input.trim().toLowerCase();
  if (lower.isEmpty) {
    return '';
  }

  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < lower.length; i++) {
    final String char = lower[i];
    buffer.write(_diacriticMap[char] ?? char);
  }
  return buffer.toString();
}

const Map<String, String> _diacriticMap = <String, String>{
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
};
