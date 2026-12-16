import 'package:drift/drift.dart';

import 'package:macrolab/core/database/app_database.dart';

class _SeedUnit {
  const _SeedUnit({
    required this.unitNameEn,
    required this.unitNameEs,
    required this.gramsEquivalent,
  });

  final String unitNameEn;
  final String unitNameEs;
  final double gramsEquivalent;
}

class _SeedFood {
  const _SeedFood({
    required this.nameEn,
    required this.nameEs,
    this.brand,
    this.barcode,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    this.fiberPer100g = 0.0,
    this.sodiumMgPer100g = 0.0,
    this.sugarPer100g = 0.0,
    this.saturatedFatPer100g = 0.0,
    required this.units,
  });

  final String nameEn;
  final String nameEs;
  final String? brand;
  final String? barcode;
  final String category;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double fiberPer100g;
  final double sodiumMgPer100g;
  final double sugarPer100g;
  final double saturatedFatPer100g;
  final List<_SeedUnit> units;
}

/// Populates the local SQLite database with curated bilingual staple foods,
/// common Colombian commercial products with EAN-13 barcodes, and household
/// measurement units on first launch.
class DatabaseSeeder {
  const DatabaseSeeder(this.db);

  final AppDatabase db;

  static const List<_SeedFood> _initialFoods = <_SeedFood>[
    _SeedFood(
      nameEn: 'Whole Egg',
      nameEs: 'Huevo entero',
      category: 'protein',
      caloriesPer100g: 143.0,
      proteinPer100g: 12.6,
      carbsPer100g: 0.7,
      fatsPer100g: 9.5,
      sodiumMgPer100g: 142.0,
      sugarPer100g: 0.4,
      saturatedFatPer100g: 3.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 large egg',
          unitNameEs: '1 huevo grande',
          gramsEquivalent: 60.0,
        ),
        _SeedUnit(
          unitNameEn: '1 medium egg',
          unitNameEs: '1 huevo mediano',
          gramsEquivalent: 50.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Chicken Breast (cooked)',
      nameEs: 'Pechuga de pollo (cocida)',
      category: 'protein',
      caloriesPer100g: 165.0,
      proteinPer100g: 31.0,
      carbsPer100g: 0.0,
      fatsPer100g: 3.6,
      sodiumMgPer100g: 74.0,
      saturatedFatPer100g: 1.0,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 fillet',
          unitNameEs: '1 filete',
          gramsEquivalent: 150.0,
        ),
        _SeedUnit(
          unitNameEn: '1 cup diced',
          unitNameEs: '1 taza picada',
          gramsEquivalent: 140.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'White Rice (cooked)',
      nameEs: 'Arroz blanco (cocido)',
      category: 'grains',
      caloriesPer100g: 130.0,
      proteinPer100g: 2.7,
      carbsPer100g: 28.2,
      fatsPer100g: 0.3,
      fiberPer100g: 0.4,
      sodiumMgPer100g: 1.0,
      sugarPer100g: 0.1,
      saturatedFatPer100g: 0.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup',
          unitNameEs: '1 taza',
          gramsEquivalent: 158.0,
        ),
        _SeedUnit(
          unitNameEn: '1 tbsp',
          unitNameEs: '1 cucharada',
          gramsEquivalent: 15.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Rolled Oats',
      nameEs: 'Avena en hojuelas',
      category: 'grains',
      caloriesPer100g: 389.0,
      proteinPer100g: 16.9,
      carbsPer100g: 66.3,
      fatsPer100g: 6.9,
      fiberPer100g: 10.6,
      sodiumMgPer100g: 2.0,
      sugarPer100g: 0.9,
      saturatedFatPer100g: 1.2,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup',
          unitNameEs: '1 taza',
          gramsEquivalent: 81.0,
        ),
        _SeedUnit(
          unitNameEn: '1 tbsp',
          unitNameEs: '1 cucharada',
          gramsEquivalent: 10.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Banana',
      nameEs: 'Banano',
      category: 'fruits',
      caloriesPer100g: 89.0,
      proteinPer100g: 1.1,
      carbsPer100g: 22.8,
      fatsPer100g: 0.3,
      fiberPer100g: 2.6,
      sodiumMgPer100g: 1.0,
      sugarPer100g: 12.2,
      saturatedFatPer100g: 0.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 medium banana',
          unitNameEs: '1 banano mediano',
          gramsEquivalent: 118.0,
        ),
        _SeedUnit(
          unitNameEn: '1 large banana',
          unitNameEs: '1 banano grande',
          gramsEquivalent: 136.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Avocado',
      nameEs: 'Aguacate',
      category: 'fats',
      caloriesPer100g: 160.0,
      proteinPer100g: 2.0,
      carbsPer100g: 8.5,
      fatsPer100g: 14.7,
      fiberPer100g: 6.7,
      sodiumMgPer100g: 7.0,
      sugarPer100g: 0.7,
      saturatedFatPer100g: 2.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1/2 medium avocado',
          unitNameEs: '1/2 aguacate mediano',
          gramsEquivalent: 75.0,
        ),
        _SeedUnit(
          unitNameEn: '1 tbsp',
          unitNameEs: '1 cucharada',
          gramsEquivalent: 15.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Whole Milk',
      nameEs: 'Leche entera',
      category: 'dairy',
      caloriesPer100g: 61.0,
      proteinPer100g: 3.2,
      carbsPer100g: 4.8,
      fatsPer100g: 3.3,
      sodiumMgPer100g: 43.0,
      sugarPer100g: 5.0,
      saturatedFatPer100g: 1.9,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup (240 ml)',
          unitNameEs: '1 taza (240 ml)',
          gramsEquivalent: 244.0,
        ),
        _SeedUnit(
          unitNameEn: '1 glass (200 ml)',
          unitNameEs: '1 vaso (200 ml)',
          gramsEquivalent: 206.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Olive Oil',
      nameEs: 'Aceite de oliva',
      category: 'fats',
      caloriesPer100g: 884.0,
      proteinPer100g: 0.0,
      carbsPer100g: 0.0,
      fatsPer100g: 100.0,
      sodiumMgPer100g: 2.0,
      saturatedFatPer100g: 13.8,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 tbsp',
          unitNameEs: '1 cucharada',
          gramsEquivalent: 13.5,
        ),
        _SeedUnit(
          unitNameEn: '1 tsp',
          unitNameEs: '1 cucharadita',
          gramsEquivalent: 4.5,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Whole Wheat Bread',
      nameEs: 'Pan integral',
      category: 'grains',
      caloriesPer100g: 247.0,
      proteinPer100g: 13.0,
      carbsPer100g: 41.3,
      fatsPer100g: 3.4,
      fiberPer100g: 7.0,
      sodiumMgPer100g: 450.0,
      sugarPer100g: 4.3,
      saturatedFatPer100g: 0.7,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 slice',
          unitNameEs: '1 tajada',
          gramsEquivalent: 32.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Fresh White Cheese',
      nameEs: 'Queso campesino',
      category: 'dairy',
      caloriesPer100g: 264.0,
      proteinPer100g: 17.5,
      carbsPer100g: 3.1,
      fatsPer100g: 20.3,
      sodiumMgPer100g: 510.0,
      sugarPer100g: 1.5,
      saturatedFatPer100g: 12.8,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 slice',
          unitNameEs: '1 porción',
          gramsEquivalent: 30.0,
        ),
        _SeedUnit(
          unitNameEn: '1 cup crumbled',
          unitNameEs: '1 taza rallado',
          gramsEquivalent: 115.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Corn Arepa',
      nameEs: 'Arepa de maíz',
      category: 'grains',
      caloriesPer100g: 218.0,
      proteinPer100g: 4.8,
      carbsPer100g: 45.6,
      fatsPer100g: 1.8,
      fiberPer100g: 3.2,
      sodiumMgPer100g: 180.0,
      sugarPer100g: 1.2,
      saturatedFatPer100g: 0.3,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 medium arepa',
          unitNameEs: '1 arepa mediana',
          gramsEquivalent: 100.0,
        ),
        _SeedUnit(
          unitNameEn: '1 small arepa',
          unitNameEs: '1 arepa pequeña',
          gramsEquivalent: 70.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Lentils (cooked)',
      nameEs: 'Lentejas (cocidas)',
      category: 'legumes',
      caloriesPer100g: 116.0,
      proteinPer100g: 9.0,
      carbsPer100g: 20.1,
      fatsPer100g: 0.4,
      fiberPer100g: 7.9,
      sodiumMgPer100g: 2.0,
      sugarPer100g: 1.8,
      saturatedFatPer100g: 0.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup',
          unitNameEs: '1 taza',
          gramsEquivalent: 198.0,
        ),
        _SeedUnit(
          unitNameEn: '1 ladle',
          unitNameEs: '1 cucharón',
          gramsEquivalent: 100.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Canned Tuna in Water',
      nameEs: 'Atún en agua',
      category: 'protein',
      caloriesPer100g: 116.0,
      proteinPer100g: 25.5,
      carbsPer100g: 0.0,
      fatsPer100g: 0.8,
      sodiumMgPer100g: 338.0,
      saturatedFatPer100g: 0.2,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 drained can',
          unitNameEs: '1 lata escurrida',
          gramsEquivalent: 120.0,
        ),
        _SeedUnit(
          unitNameEn: '1 tbsp',
          unitNameEs: '1 cucharada',
          gramsEquivalent: 15.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Almonds',
      nameEs: 'Almendras',
      category: 'fats',
      caloriesPer100g: 579.0,
      proteinPer100g: 21.2,
      carbsPer100g: 21.6,
      fatsPer100g: 49.9,
      fiberPer100g: 12.5,
      sodiumMgPer100g: 1.0,
      sugarPer100g: 4.4,
      saturatedFatPer100g: 3.8,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 handful (oz)',
          unitNameEs: '1 puñado',
          gramsEquivalent: 28.0,
        ),
        _SeedUnit(
          unitNameEn: '10 almonds',
          unitNameEs: '10 almendras',
          gramsEquivalent: 12.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Plain Greek Yogurt',
      nameEs: 'Yogur griego natural',
      category: 'dairy',
      caloriesPer100g: 59.0,
      proteinPer100g: 10.2,
      carbsPer100g: 3.6,
      fatsPer100g: 0.4,
      sodiumMgPer100g: 36.0,
      sugarPer100g: 3.2,
      saturatedFatPer100g: 0.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup',
          unitNameEs: '1 taza',
          gramsEquivalent: 245.0,
        ),
        _SeedUnit(
          unitNameEn: '1 container',
          unitNameEs: '1 envase',
          gramsEquivalent: 150.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Boiled Potato',
      nameEs: 'Papa cocida',
      category: 'vegetables',
      caloriesPer100g: 87.0,
      proteinPer100g: 1.9,
      carbsPer100g: 20.1,
      fatsPer100g: 0.1,
      fiberPer100g: 1.8,
      sodiumMgPer100g: 4.0,
      sugarPer100g: 0.9,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 medium potato',
          unitNameEs: '1 papa mediana',
          gramsEquivalent: 150.0,
        ),
        _SeedUnit(
          unitNameEn: '1 cup diced',
          unitNameEs: '1 taza picada',
          gramsEquivalent: 156.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Broccoli (steamed)',
      nameEs: 'Brócoli (al vapor)',
      category: 'vegetables',
      caloriesPer100g: 35.0,
      proteinPer100g: 2.4,
      carbsPer100g: 7.2,
      fatsPer100g: 0.4,
      fiberPer100g: 3.3,
      sodiumMgPer100g: 41.0,
      sugarPer100g: 1.4,
      saturatedFatPer100g: 0.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup florets',
          unitNameEs: '1 taza de arbolitos',
          gramsEquivalent: 91.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Apple',
      nameEs: 'Manzana',
      category: 'fruits',
      caloriesPer100g: 52.0,
      proteinPer100g: 0.3,
      carbsPer100g: 13.8,
      fatsPer100g: 0.2,
      fiberPer100g: 2.4,
      sodiumMgPer100g: 1.0,
      sugarPer100g: 10.4,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 medium apple',
          unitNameEs: '1 manzana mediana',
          gramsEquivalent: 182.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Lean Ground Beef (cooked)',
      nameEs: 'Carne molida magra (cocida)',
      category: 'protein',
      caloriesPer100g: 217.0,
      proteinPer100g: 26.1,
      carbsPer100g: 0.0,
      fatsPer100g: 11.8,
      sodiumMgPer100g: 66.0,
      saturatedFatPer100g: 4.5,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 serving',
          unitNameEs: '1 porción',
          gramsEquivalent: 120.0,
        ),
        _SeedUnit(
          unitNameEn: '1 cup',
          unitNameEs: '1 taza',
          gramsEquivalent: 135.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Salmon Fillet (cooked)',
      nameEs: 'Filete de salmón (cocido)',
      category: 'protein',
      caloriesPer100g: 208.0,
      proteinPer100g: 20.4,
      carbsPer100g: 0.0,
      fatsPer100g: 13.4,
      sodiumMgPer100g: 59.0,
      saturatedFatPer100g: 3.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 fillet',
          unitNameEs: '1 filete',
          gramsEquivalent: 150.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Black Beans (cooked)',
      nameEs: 'Frijoles negros (cocidos)',
      category: 'legumes',
      caloriesPer100g: 132.0,
      proteinPer100g: 8.9,
      carbsPer100g: 23.7,
      fatsPer100g: 0.5,
      fiberPer100g: 8.7,
      sodiumMgPer100g: 1.0,
      sugarPer100g: 0.3,
      saturatedFatPer100g: 0.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup',
          unitNameEs: '1 taza',
          gramsEquivalent: 172.0,
        ),
        _SeedUnit(
          unitNameEn: '1 ladle',
          unitNameEs: '1 cucharón',
          gramsEquivalent: 100.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Pasta (cooked)',
      nameEs: 'Pasta (cocida)',
      category: 'grains',
      caloriesPer100g: 158.0,
      proteinPer100g: 5.8,
      carbsPer100g: 30.9,
      fatsPer100g: 0.9,
      fiberPer100g: 1.8,
      sodiumMgPer100g: 1.0,
      sugarPer100g: 0.6,
      saturatedFatPer100g: 0.2,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup',
          unitNameEs: '1 taza',
          gramsEquivalent: 140.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Sweet Potato (baked)',
      nameEs: 'Batata (horneada)',
      category: 'vegetables',
      caloriesPer100g: 90.0,
      proteinPer100g: 2.0,
      carbsPer100g: 20.7,
      fatsPer100g: 0.2,
      fiberPer100g: 3.3,
      sodiumMgPer100g: 36.0,
      sugarPer100g: 6.5,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 medium sweet potato',
          unitNameEs: '1 batata mediana',
          gramsEquivalent: 130.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Peanut Butter',
      nameEs: 'Mantequilla de maní',
      category: 'fats',
      caloriesPer100g: 588.0,
      proteinPer100g: 25.1,
      carbsPer100g: 20.0,
      fatsPer100g: 50.4,
      fiberPer100g: 6.0,
      sodiumMgPer100g: 17.0,
      sugarPer100g: 9.2,
      saturatedFatPer100g: 10.3,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 tbsp',
          unitNameEs: '1 cucharada',
          gramsEquivalent: 16.0,
        ),
        _SeedUnit(
          unitNameEn: '1 tsp',
          unitNameEs: '1 cucharadita',
          gramsEquivalent: 5.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Spinach (raw)',
      nameEs: 'Espinaca (cruda)',
      category: 'vegetables',
      caloriesPer100g: 23.0,
      proteinPer100g: 2.9,
      carbsPer100g: 3.6,
      fatsPer100g: 0.4,
      fiberPer100g: 2.2,
      sodiumMgPer100g: 79.0,
      sugarPer100g: 0.4,
      saturatedFatPer100g: 0.1,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup raw',
          unitNameEs: '1 taza cruda',
          gramsEquivalent: 30.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Tomato',
      nameEs: 'Tomate',
      category: 'vegetables',
      caloriesPer100g: 18.0,
      proteinPer100g: 0.9,
      carbsPer100g: 3.9,
      fatsPer100g: 0.2,
      fiberPer100g: 1.2,
      sodiumMgPer100g: 5.0,
      sugarPer100g: 2.6,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 medium tomato',
          unitNameEs: '1 tomate mediano',
          gramsEquivalent: 123.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Orange',
      nameEs: 'Naranja',
      category: 'fruits',
      caloriesPer100g: 47.0,
      proteinPer100g: 0.9,
      carbsPer100g: 11.8,
      fatsPer100g: 0.1,
      fiberPer100g: 2.4,
      sugarPer100g: 9.4,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 medium orange',
          unitNameEs: '1 naranja mediana',
          gramsEquivalent: 131.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Strawberries',
      nameEs: 'Fresas',
      category: 'fruits',
      caloriesPer100g: 32.0,
      proteinPer100g: 0.7,
      carbsPer100g: 7.7,
      fatsPer100g: 0.3,
      fiberPer100g: 2.0,
      sodiumMgPer100g: 1.0,
      sugarPer100g: 4.9,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 cup whole',
          unitNameEs: '1 taza enteras',
          gramsEquivalent: 144.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Whey Protein Powder',
      nameEs: 'Proteína de suero en polvo',
      category: 'protein',
      caloriesPer100g: 390.0,
      proteinPer100g: 78.0,
      carbsPer100g: 8.0,
      fatsPer100g: 5.0,
      sodiumMgPer100g: 210.0,
      sugarPer100g: 4.0,
      saturatedFatPer100g: 2.5,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 scoop',
          unitNameEs: '1 medida (scoop)',
          gramsEquivalent: 30.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Ripe Plantain (cooked)',
      nameEs: 'Plátano maduro (cocido)',
      category: 'fruits',
      caloriesPer100g: 116.0,
      proteinPer100g: 0.8,
      carbsPer100g: 31.2,
      fatsPer100g: 0.2,
      fiberPer100g: 2.3,
      sodiumMgPer100g: 5.0,
      sugarPer100g: 14.0,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1/2 medium plantain',
          unitNameEs: '1/2 plátano mediano',
          gramsEquivalent: 100.0,
        ),
      ],
    ),
    // Common Colombian commercial reference products (EAN-13 770 prefix)
    _SeedFood(
      nameEn: 'Alquería Whole Milk',
      nameEs: 'Leche Entera Alquería',
      brand: 'Alquería',
      barcode: '7702177000018',
      category: 'dairy',
      caloriesPer100g: 60.0,
      proteinPer100g: 3.0,
      carbsPer100g: 4.5,
      fatsPer100g: 3.3,
      sodiumMgPer100g: 45.0,
      sugarPer100g: 4.5,
      saturatedFatPer100g: 2.0,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 glass (200 ml)',
          unitNameEs: '1 vaso (200 ml)',
          gramsEquivalent: 206.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Quaker Rolled Oats',
      nameEs: 'Avena en Hojuelas Quaker',
      brand: 'Quaker',
      barcode: '7702004000156',
      category: 'grains',
      caloriesPer100g: 375.0,
      proteinPer100g: 13.0,
      carbsPer100g: 67.0,
      fatsPer100g: 7.0,
      fiberPer100g: 10.0,
      sodiumMgPer100g: 5.0,
      sugarPer100g: 1.0,
      saturatedFatPer100g: 1.2,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 serving (30 g)',
          unitNameEs: '1 porción (30 g)',
          gramsEquivalent: 30.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Alpina Plain Greek Yogurt',
      nameEs: 'Yogur Griego Natural Alpina',
      brand: 'Alpina',
      barcode: '7702001053964',
      category: 'dairy',
      caloriesPer100g: 80.0,
      proteinPer100g: 8.0,
      carbsPer100g: 6.0,
      fatsPer100g: 2.7,
      sodiumMgPer100g: 55.0,
      sugarPer100g: 4.7,
      saturatedFatPer100g: 1.7,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 container (150 g)',
          unitNameEs: '1 vaso (150 g)',
          gramsEquivalent: 150.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: "Van Camp's Tuna in Water",
      nameEs: "Atún en Agua Van Camp's",
      brand: "Van Camp's",
      barcode: '7702024010012',
      category: 'protein',
      caloriesPer100g: 112.0,
      proteinPer100g: 25.0,
      carbsPer100g: 0.0,
      fatsPer100g: 1.2,
      sodiumMgPer100g: 360.0,
      saturatedFatPer100g: 0.3,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 drained can (112 g)',
          unitNameEs: '1 lata escurrida (112 g)',
          gramsEquivalent: 112.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Bimbo Whole Wheat Sliced Bread',
      nameEs: 'Pan Integral Tajado Bimbo',
      brand: 'Bimbo',
      barcode: '7702004004017',
      category: 'grains',
      caloriesPer100g: 250.0,
      proteinPer100g: 10.0,
      carbsPer100g: 44.0,
      fatsPer100g: 3.5,
      fiberPer100g: 6.5,
      sodiumMgPer100g: 420.0,
      sugarPer100g: 5.0,
      saturatedFatPer100g: 0.8,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 slice (26 g)',
          unitNameEs: '1 tajada (26 g)',
          gramsEquivalent: 26.0,
        ),
      ],
    ),
    _SeedFood(
      nameEn: 'Colanta Fresh White Cheese',
      nameEs: 'Queso Campesino Colanta',
      brand: 'Colanta',
      barcode: '7702129000127',
      category: 'dairy',
      caloriesPer100g: 270.0,
      proteinPer100g: 18.0,
      carbsPer100g: 2.5,
      fatsPer100g: 21.0,
      sodiumMgPer100g: 520.0,
      sugarPer100g: 1.0,
      saturatedFatPer100g: 13.0,
      units: <_SeedUnit>[
        _SeedUnit(
          unitNameEn: '1 portion (30 g)',
          unitNameEs: '1 porción (30 g)',
          gramsEquivalent: 30.0,
        ),
      ],
    ),
  ];

  /// Inserts all initial staple foods and Colombian reference products with
  /// their household units inside a single transaction.
  Future<void> seed() async {
    await db.transaction(() async {
      for (final _SeedFood seedFood in _initialFoods) {
        final int foodId = await db.into(db.foods).insert(
              FoodsCompanion.insert(
                nameEn: seedFood.nameEn,
                nameEs: seedFood.nameEs,
                brand: seedFood.brand != null
                    ? Value<String>(seedFood.brand!)
                    : const Value<String>.absent(),
                barcode: seedFood.barcode != null
                    ? Value<String>(seedFood.barcode!)
                    : const Value<String>.absent(),
                category: seedFood.category,
                caloriesPer100g: seedFood.caloriesPer100g,
                proteinPer100g: seedFood.proteinPer100g,
                carbsPer100g: seedFood.carbsPer100g,
                fatsPer100g: seedFood.fatsPer100g,
                fiberPer100g: Value<double>(seedFood.fiberPer100g),
                sodiumMgPer100g: Value<double>(seedFood.sodiumMgPer100g),
                sugarPer100g: Value<double>(seedFood.sugarPer100g),
                saturatedFatPer100g: Value<double>(seedFood.saturatedFatPer100g),
              ),
            );

        for (final _SeedUnit unit in seedFood.units) {
          await db.into(db.foodUnits).insert(
                FoodUnitsCompanion.insert(
                  foodId: foodId,
                  unitNameEn: unit.unitNameEn,
                  unitNameEs: unit.unitNameEs,
                  gramsEquivalent: unit.gramsEquivalent,
                ),
              );
        }
      }
    });
  }
}
