import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/utils/string_normalizer.dart';
import 'package:macrolab/features/food_log/domain/food_portion_calculator.dart';

/// Basic food groups with curated Colombian estimated household servings.
enum ServingPresetGroup {
  egg,
  arepa,
  cookedRice,
  cookedLegumes,
  tuberOrPlantain,
  meatPoultryFish,
  milkOrYogurt,
  oilOrButter,
}

/// Curated **estimated** household serving equivalent in grams (or ml ≈ g).
///
/// MacroLab keeps all nutritional data strictly normalized per `100 g`.
/// These presets only provide approximate household shortcuts alongside the
/// free grams (`g`) input and are always subtly marked as *Estimated* in UI.
class HouseholdServingPreset {
  const HouseholdServingPreset({
    required this.id,
    required this.group,
    required this.labelEn,
    required this.labelEs,
    required this.grams,
    this.isLiquidMl = false,
  });

  final String id;
  final ServingPresetGroup group;
  final String labelEn;
  final String labelEs;
  final double grams;

  /// True for fluid dairy/beverages where `1 ml ≈ 1 g` (displayed as `ml/g`).
  final bool isLiquidMl;

  String localizedLabel(String languageCode) =>
      languageCode == 'es' ? labelEs : labelEn;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is HouseholdServingPreset &&
        other.id == id &&
        other.group == group &&
        other.grams == grams &&
        other.isLiquidMl == isLiquidMl;
  }

  @override
  int get hashCode => Object.hash(id, group, grams, isLiquidMl);
}

/// Curated offline lookup mapping common Colombian food groups to estimated
/// household serving sizes without modifying any per-100 g nutrition values.
abstract final class ServingSizePresets {
  static const HouseholdServingPreset mediumEgg = HouseholdServingPreset(
    id: 'egg_medium',
    group: ServingPresetGroup.egg,
    labelEn: '1 medium egg',
    labelEs: '1 unidad mediana',
    grams: 50.0,
  );

  static const HouseholdServingPreset mediumArepa = HouseholdServingPreset(
    id: 'arepa_medium',
    group: ServingPresetGroup.arepa,
    labelEn: '1 medium arepa',
    labelEs: '1 unidad mediana',
    grams: 90.0,
  );

  static const HouseholdServingPreset cookedRiceCup = HouseholdServingPreset(
    id: 'rice_cooked_cup',
    group: ServingPresetGroup.cookedRice,
    labelEn: '1 cup',
    labelEs: '1 taza',
    grams: 160.0,
  );

  static const HouseholdServingPreset cookedRiceHalfCup =
      HouseholdServingPreset(
    id: 'rice_cooked_half_cup',
    group: ServingPresetGroup.cookedRice,
    labelEn: '½ cup',
    labelEs: '½ taza',
    grams: 80.0,
  );

  static const HouseholdServingPreset cookedLegumesCup = HouseholdServingPreset(
    id: 'legumes_cooked_cup',
    group: ServingPresetGroup.cookedLegumes,
    labelEn: '1 cup',
    labelEs: '1 taza',
    grams: 180.0,
  );

  static const HouseholdServingPreset mediumPotato = HouseholdServingPreset(
    id: 'tuber_potato_medium',
    group: ServingPresetGroup.tuberOrPlantain,
    labelEn: '1 medium unit',
    labelEs: '1 unidad mediana',
    grams: 110.0,
  );

  static const HouseholdServingPreset mediumTuberPortion =
      HouseholdServingPreset(
    id: 'tuber_plantain_medium',
    group: ServingPresetGroup.tuberOrPlantain,
    labelEn: '1 medium portion',
    labelEs: '1 porción mediana',
    grams: 120.0,
  );

  static const HouseholdServingPreset mediumMeatFillet = HouseholdServingPreset(
    id: 'meat_fillet_medium',
    group: ServingPresetGroup.meatPoultryFish,
    labelEn: '1 medium fillet',
    labelEs: '1 filete / porción mediana',
    grams: 120.0,
  );

  static const HouseholdServingPreset milkOrYogurtGlass =
      HouseholdServingPreset(
    id: 'dairy_glass',
    group: ServingPresetGroup.milkOrYogurt,
    labelEn: '1 glass',
    labelEs: '1 vaso',
    grams: 240.0,
    isLiquidMl: true,
  );

  static const HouseholdServingPreset oilTablespoon = HouseholdServingPreset(
    id: 'oil_tbsp',
    group: ServingPresetGroup.oilOrButter,
    labelEn: '1 tbsp',
    labelEs: '1 cucharada',
    grams: 14.0,
  );

  static const HouseholdServingPreset oilTeaspoon = HouseholdServingPreset(
    id: 'oil_tsp',
    group: ServingPresetGroup.oilOrButter,
    labelEn: '1 tsp',
    labelEs: '1 cucharadita',
    grams: 5.0,
  );

  /// Curated map of presets keyed by [ServingPresetGroup].
  static const Map<ServingPresetGroup, List<HouseholdServingPreset>> byGroup =
      <ServingPresetGroup, List<HouseholdServingPreset>>{
    ServingPresetGroup.egg: <HouseholdServingPreset>[mediumEgg],
    ServingPresetGroup.arepa: <HouseholdServingPreset>[mediumArepa],
    ServingPresetGroup.cookedRice: <HouseholdServingPreset>[
      cookedRiceCup,
      cookedRiceHalfCup,
    ],
    ServingPresetGroup.cookedLegumes: <HouseholdServingPreset>[
      cookedLegumesCup,
    ],
    ServingPresetGroup.tuberOrPlantain: <HouseholdServingPreset>[
      mediumPotato,
      mediumTuberPortion,
    ],
    ServingPresetGroup.meatPoultryFish: <HouseholdServingPreset>[
      mediumMeatFillet,
    ],
    ServingPresetGroup.milkOrYogurt: <HouseholdServingPreset>[
      milkOrYogurtGlass,
    ],
    ServingPresetGroup.oilOrButter: <HouseholdServingPreset>[
      oilTablespoon,
      oilTeaspoon,
    ],
  };

  /// Returns curated estimated household presets matching [food], or an empty
  /// list when no basic group applies.
  ///
  /// When [preparationState] is provided (for foods supporting Raw vs. Cooked
  /// conversion), cooked-only presets (cooked rice / cooked legumes) adapt
  /// accordingly so raw grains are not suggested cooked cup weights.
  static List<HouseholdServingPreset> forFood(
    Food food, {
    PreparationState? preparationState,
  }) {
    return forFoodDetails(
      nameEn: food.nameEn,
      nameEs: food.nameEs,
      category: food.category,
      preparationState: preparationState,
    );
  }

  /// Pure helper resolving estimated presets from bilingual names and category.
  static List<HouseholdServingPreset> forFoodDetails({
    required String nameEn,
    required String nameEs,
    required String category,
    PreparationState? preparationState,
  }) {
    final String text = normalizeSearchText('$nameEs $nameEn');
    if (text.isEmpty) {
      return const <HouseholdServingPreset>[];
    }

    final Set<String> tokens = _tokenize(text);
    final String normalizedCategory = category.trim().toLowerCase();
    final bool isExplicitlyRaw = preparationState == PreparationState.raw ||
        (preparationState == null && _containsAnyToken(tokens, _rawTokens));

    // 1. Oil / butter (check before fish/meat/dairy to avoid false positives;
    //    exclude canned fish in oil or baked goods).
    if (_matchesOilOrButter(tokens, text, normalizedCategory)) {
      return byGroup[ServingPresetGroup.oilOrButter]!;
    }

    // 2. Egg (whole egg; exclude egg whites/yolks and bakery/pasta items).
    if (_matchesEgg(tokens, text, normalizedCategory)) {
      return byGroup[ServingPresetGroup.egg]!;
    }

    // 3. Arepa (exclude corn flour / dry mixes).
    if (_matchesArepa(tokens)) {
      return byGroup[ServingPresetGroup.arepa]!;
    }

    // 4. Cooked rice (1 cup ≈ 160 g, ½ cup ≈ 80 g).
    if (_matchesCookedRice(tokens, text, isExplicitlyRaw: isExplicitlyRaw)) {
      return byGroup[ServingPresetGroup.cookedRice]!;
    }

    // 5. Cooked beans / legumes (1 cup ≈ 180 g).
    if (_matchesCookedLegumes(
      tokens,
      text,
      isExplicitlyRaw: isExplicitlyRaw,
    )) {
      return byGroup[ServingPresetGroup.cookedLegumes]!;
    }

    // 6. Potato / cassava (yuca) / plantain (1 unit or medium portion ≈ 110–120 g).
    final HouseholdServingPreset? tuberPreset = _matchTuberOrPlantain(
      tokens,
      text,
    );
    if (tuberPreset != null) {
      return <HouseholdServingPreset>[tuberPreset];
    }

    // 7. Milk / yogurt (1 glass ≈ 240 ml/g).
    if (_matchesMilkOrYogurt(tokens, text, normalizedCategory)) {
      return byGroup[ServingPresetGroup.milkOrYogurt]!;
    }

    // 8. Chicken / beef / pork / fish (1 medium fillet/portion ≈ 120 g).
    if (_matchesMeatPoultryFish(tokens, text, normalizedCategory)) {
      return byGroup[ServingPresetGroup.meatPoultryFish]!;
    }

    return const <HouseholdServingPreset>[];
  }

  static Set<String> _tokenize(String normalizedText) {
    final Iterable<RegExpMatch> matches =
        RegExp(r'[a-z0-9]+').allMatches(normalizedText);
    return <String>{for (final RegExpMatch m in matches) m.group(0)!};
  }

  static bool _containsAnyToken(Set<String> tokens, Set<String> candidates) {
    for (final String token in candidates) {
      if (tokens.contains(token)) {
        return true;
      }
    }
    return false;
  }

  static bool _matchesEgg(
    Set<String> tokens,
    String text,
    String category,
  ) {
    if (!_containsAnyToken(tokens, _eggTokens)) {
      return false;
    }
    if (_containsAnyToken(tokens, _eggExcludedTokens)) {
      return false;
    }
    if (category == 'carb' && !tokens.contains('huevo')) {
      return false;
    }
    return !text.contains('pasta al huevo') &&
        !text.contains('pan de huevo') &&
        !text.contains('egg noodle');
  }

  static bool _matchesArepa(Set<String> tokens) {
    if (!_containsAnyToken(tokens, _arepaTokens)) {
      return false;
    }
    return !_containsAnyToken(tokens, _flourAndMixExcludedTokens);
  }

  static bool _matchesCookedRice(
    Set<String> tokens,
    String text, {
    required bool isExplicitlyRaw,
  }) {
    if (isExplicitlyRaw || !_containsAnyToken(tokens, _riceTokens)) {
      return false;
    }
    if (_containsAnyToken(tokens, _riceExcludedTokens)) {
      return false;
    }
    return !text.contains('arroz con leche') && !text.contains('rice pudding');
  }

  static bool _matchesCookedLegumes(
    Set<String> tokens,
    String text, {
    required bool isExplicitlyRaw,
  }) {
    if (isExplicitlyRaw || !_containsAnyToken(tokens, _legumeTokens)) {
      return false;
    }
    if (_containsAnyToken(tokens, _legumeExcludedTokens)) {
      return false;
    }
    return !text.contains('green bean') &&
        !text.contains('string bean') &&
        !text.contains('coffee bean') &&
        !text.contains('cocoa bean') &&
        !text.contains('vanilla bean');
  }

  static HouseholdServingPreset? _matchTuberOrPlantain(
    Set<String> tokens,
    String text,
  ) {
    if (_containsAnyToken(tokens, _flourAndMixExcludedTokens) ||
        _containsAnyToken(tokens, _tuberExcludedTokens)) {
      return null;
    }
    if (_containsAnyToken(tokens, _potatoTokens)) {
      return mediumPotato;
    }
    if (_containsAnyToken(tokens, _yucaAndPlantainTokens) ||
        text.contains('sweet potato')) {
      return mediumTuberPortion;
    }
    return null;
  }

  static bool _matchesMilkOrYogurt(
    Set<String> tokens,
    String text,
    String category,
  ) {
    if (!_containsAnyToken(tokens, _milkYogurtTokens)) {
      return false;
    }
    if (_containsAnyToken(tokens, _milkExcludedTokens)) {
      return false;
    }
    if (text.contains('dulce de leche') ||
        text.contains('crema de leche') ||
        text.contains('leche condensada') ||
        text.contains('leche en polvo') ||
        text.contains('condensed milk') ||
        text.contains('evaporated milk') ||
        text.contains('powdered milk') ||
        text.contains('milk powder') ||
        text.contains('ice cream') ||
        text.contains('tres leches') ||
        text.contains('chocolate con leche') ||
        text.contains('milk chocolate') ||
        text.contains('pan de leche')) {
      return false;
    }
    // Exclude pure fat creams that happen to mention milk in EN/ES.
    if (category == 'fat') {
      return false;
    }
    return true;
  }

  static bool _matchesOilOrButter(
    Set<String> tokens,
    String text,
    String category,
  ) {
    if (!_containsAnyToken(tokens, _oilButterTokens)) {
      return false;
    }
    if (category == 'protein' ||
        _containsAnyToken(tokens, _oilExcludedTokens)) {
      return false;
    }
    if (text.contains('en aceite') ||
        text.contains('in oil') ||
        text.contains('con mantequilla') ||
        text.contains('with butter') ||
        text.contains('butter cookie') ||
        text.contains('buttermilk')) {
      return false;
    }
    return true;
  }

  static bool _matchesMeatPoultryFish(
    Set<String> tokens,
    String text,
    String category,
  ) {
    if (!_containsAnyToken(tokens, _meatPoultryFishTokens)) {
      return false;
    }
    if (_containsAnyToken(tokens, _meatExcludedTokens)) {
      return false;
    }
    if (category == 'carb' || category == 'fat' || category == 'veggie_fruit') {
      return false;
    }
    return !text.contains('caldo de') &&
        !text.contains('sopa de') &&
        !text.contains('empanada de') &&
        !text.contains('arroz con');
  }

  static const Set<String> _rawTokens = <String>{
    'crudo',
    'cruda',
    'crudos',
    'crudas',
    'raw',
    'uncooked',
    'dry',
    'seco',
    'seca',
    'secos',
    'secas',
  };

  static const Set<String> _flourAndMixExcludedTokens = <String>{
    'harina',
    'flour',
    'almidon',
    'starch',
    'fecula',
    'mezcla',
    'mix',
    'polvo',
    'powder',
  };

  static const Set<String> _eggTokens = <String>{
    'huevo',
    'huevos',
    'egg',
    'eggs',
  };

  static const Set<String> _eggExcludedTokens = <String>{
    'clara',
    'claras',
    'white',
    'whites',
    'yema',
    'yemas',
    'yolk',
    'yolks',
    'pasta',
    'fideo',
    'fideos',
    'noodle',
    'noodles',
    'pan',
    'bread',
    'galleta',
    'galletas',
    'cookie',
    'torta',
    'cake',
    'ponque',
    'bizcocho',
    'mayonesa',
    'mayonnaise',
    'salsa',
    'sauce',
    'polvo',
    'powder',
  };

  static const Set<String> _arepaTokens = <String>{
    'arepa',
    'arepas',
  };

  static const Set<String> _riceTokens = <String>{
    'arroz',
    'rice',
  };

  static const Set<String> _riceExcludedTokens = <String>{
    'harina',
    'flour',
    'leche',
    'milk',
    'bebida',
    'drink',
    'galleta',
    'galletas',
    'tortita',
    'tortitas',
    'cake',
    'cracker',
    'crackers',
    'vinagre',
    'vinegar',
    'fideo',
    'fideos',
    'noodle',
    'noodles',
    'papel',
    'paper',
    'inflado',
    'puffed',
    'cereal',
    'salvado',
    'bran',
    'aceite',
    'oil',
  };

  static const Set<String> _legumeTokens = <String>{
    'frijol',
    'frijoles',
    'frisol',
    'frisoles',
    'caraota',
    'caraotas',
    'blanquillo',
    'blanquillos',
    'lenteja',
    'lentejas',
    'garbanzo',
    'garbanzos',
    'arveja',
    'arvejas',
    'alubia',
    'alubias',
    'judia',
    'judias',
    'legumbre',
    'legumbres',
    'bean',
    'beans',
    'lentil',
    'lentils',
    'chickpea',
    'chickpeas',
    'pea',
    'peas',
    'legume',
    'legumes',
  };

  static const Set<String> _legumeExcludedTokens = <String>{
    'harina',
    'flour',
    'leche',
    'milk',
    'salsa',
    'sauce',
    'brote',
    'brotes',
    'sprout',
    'sprouts',
    'cacao',
    'cafe',
    'coffee',
    'vainilla',
    'vanilla',
    'jelly',
    'proteina',
    'protein',
    'aislado',
    'isolate',
    'habichuela',
    'habichuelas',
  };

  static const Set<String> _potatoTokens = <String>{
    'papa',
    'papas',
    'patata',
    'patatas',
    'potato',
    'potatoes',
  };

  static const Set<String> _yucaAndPlantainTokens = <String>{
    'yuca',
    'cassava',
    'manioc',
    'platano',
    'platanos',
    'plantain',
    'plantains',
    'patacon',
    'patacones',
    'name',
    'yam',
    'arracacha',
    'batata',
    'camote',
  };

  static const Set<String> _tuberExcludedTokens = <String>{
    'chip',
    'chips',
    'paquete',
    'snack',
    'tajada',
    'pure',
    'sopa',
    'crema',
  };

  static const Set<String> _milkYogurtTokens = <String>{
    'leche',
    'milk',
    'yogur',
    'yogurt',
    'yoghurt',
    'kumis',
    'kefir',
  };

  static const Set<String> _milkExcludedTokens = <String>{
    'polvo',
    'powder',
    'powdered',
    'condensada',
    'condensed',
    'evaporada',
    'evaporated',
    'arequipe',
    'cajeta',
    'crema',
    'cream',
    'mantequilla',
    'butter',
    'queso',
    'cheese',
    'helado',
    'chocolate',
    'galleta',
    'galletas',
    'pan',
    'bread',
    'torta',
    'cake',
    'flan',
    'postre',
    'arroz',
  };

  static const Set<String> _oilButterTokens = <String>{
    'aceite',
    'oil',
    'mantequilla',
    'butter',
    'margarina',
    'margarine',
    'ghee',
    'manteca',
    'lard',
  };

  static const Set<String> _oilExcludedTokens = <String>{
    'atun',
    'tuna',
    'sardina',
    'sardinas',
    'sardine',
    'sardines',
    'pescado',
    'fish',
    'pollo',
    'chicken',
    'carne',
    'beef',
    'cerdo',
    'pork',
    'galleta',
    'galletas',
    'cookie',
    'cookies',
    'pan',
    'bread',
    'torta',
    'cake',
    'palomita',
    'palomitas',
    'popcorn',
    'papa',
    'papas',
  };

  static const Set<String> _meatPoultryFishTokens = <String>{
    'pollo',
    'pechuga',
    'contramuslo',
    'muslo',
    'pavo',
    'chicken',
    'turkey',
    'carne',
    'res',
    'lomo',
    'sobrebarriga',
    'bistec',
    'solomillo',
    'chuleta',
    'cerdo',
    'ternera',
    'cordero',
    'beef',
    'pork',
    'steak',
    'sirloin',
    'veal',
    'lamb',
    'pescado',
    'tilapia',
    'mojarra',
    'trucha',
    'salmon',
    'bagre',
    'robalo',
    'pargo',
    'merluza',
    'corvina',
    'bacalao',
    'atun',
    'sardina',
    'sardinas',
    'filete',
    'fish',
    'trout',
    'catfish',
    'cod',
    'tuna',
    'fillet',
    'higado',
    'liver',
    'camaron',
    'camarones',
    'shrimp',
  };

  static const Set<String> _meatExcludedTokens = <String>{
    'caldo',
    'broth',
    'sopa',
    'soup',
    'empanada',
    'empanadas',
    'salchicha',
    'salchichas',
    'sausage',
    'jamon',
    'ham',
    'chorizo',
    'tocino',
    'bacon',
    'mortadela',
    'salami',
    'salsa',
    'sauce',
    'pate',
    'hueso',
    'bone',
    'piel',
    'skin',
    'manteca',
    'grasa',
    'arepa',
    'tamal',
    'arroz',
  };
}
