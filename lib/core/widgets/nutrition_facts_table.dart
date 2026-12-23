import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Pure scaled values and `% Daily Value` reference percentages derived from
/// a per-100g [Food] and a live [totalGrams] serving weight.
class ScaledNutritionFacts {
  const ScaledNutritionFacts({
    required this.totalGrams,
    required this.calories,
    required this.totalFatGrams,
    required this.saturatedFatGrams,
    required this.transFatGrams,
    required this.cholesterolMg,
    required this.sodiumMg,
    required this.totalCarbsGrams,
    required this.fiberGrams,
    required this.totalSugarsGrams,
    required this.addedSugarsGrams,
    required this.proteinGrams,
    required this.vitaminDMcg,
    required this.calciumMg,
    required this.ironMg,
    required this.potassiumMg,
    this.vitaminB12Mcg,
    this.magnesiumMg,
    this.zincMg,
    this.omega3Grams,
  });

  /// Standard 2,000 kcal daily reference values (FDA / INVIMA nutrition facts).
  static const double dvTotalFatGrams = 78.0;
  static const double dvSaturatedFatGrams = 20.0;
  static const double dvCholesterolMg = 300.0;
  static const double dvSodiumMg = 2300.0;
  static const double dvTotalCarbsGrams = 275.0;
  static const double dvFiberGrams = 28.0;
  static const double dvAddedSugarsGrams = 50.0;
  static const double dvProteinGrams = 50.0;
  static const double dvVitaminDMcg = 20.0;
  static const double dvCalciumMg = 1300.0;
  static const double dvIronMg = 18.0;
  static const double dvPotassiumMg = 4700.0;
  static const double dvVitaminB12Mcg = 2.4;
  static const double dvMagnesiumMg = 420.0;
  static const double dvZincMg = 11.0;

  factory ScaledNutritionFacts.fromFood(Food food, double totalGrams) {
    final double factor = totalGrams > 0 ? totalGrams / 100.0 : 0.0;
    return ScaledNutritionFacts(
      totalGrams: totalGrams > 0 ? totalGrams : 0.0,
      calories: food.caloriesPer100g * factor,
      totalFatGrams: food.fatsPer100g * factor,
      saturatedFatGrams: food.saturatedFatPer100g * factor,
      transFatGrams: food.transFatGrams * factor,
      cholesterolMg: food.cholesterolMg * factor,
      sodiumMg: food.sodiumMgPer100g * factor,
      totalCarbsGrams: food.carbsPer100g * factor,
      fiberGrams: food.fiberPer100g * factor,
      totalSugarsGrams: food.sugarPer100g * factor,
      addedSugarsGrams: food.addedSugarGrams * factor,
      proteinGrams: food.proteinPer100g * factor,
      vitaminDMcg: food.vitaminDMcg * factor,
      calciumMg: food.calciumMg * factor,
      ironMg: food.ironMg * factor,
      potassiumMg: food.potassiumMg * factor,
      vitaminB12Mcg:
          food.vitaminB12Mcg != null ? food.vitaminB12Mcg! * factor : null,
      magnesiumMg: food.magnesiumMg != null ? food.magnesiumMg! * factor : null,
      zincMg: food.zincMg != null ? food.zincMg! * factor : null,
      omega3Grams: food.omega3Grams != null ? food.omega3Grams! * factor : null,
    );
  }

  final double totalGrams;
  final double calories;
  final double totalFatGrams;
  final double saturatedFatGrams;
  final double transFatGrams;
  final double cholesterolMg;
  final double sodiumMg;
  final double totalCarbsGrams;
  final double fiberGrams;
  final double totalSugarsGrams;
  final double addedSugarsGrams;
  final double proteinGrams;
  final double vitaminDMcg;
  final double calciumMg;
  final double ironMg;
  final double potassiumMg;
  final double? vitaminB12Mcg;
  final double? magnesiumMg;
  final double? zincMg;
  final double? omega3Grams;

  static int dailyValuePercent(double value, double reference) {
    if (reference <= 0 || value <= 0) {
      return 0;
    }
    return ((value / reference) * 100.0).round();
  }

  int get totalFatDv => dailyValuePercent(totalFatGrams, dvTotalFatGrams);
  int get saturatedFatDv =>
      dailyValuePercent(saturatedFatGrams, dvSaturatedFatGrams);
  int get cholesterolDv => dailyValuePercent(cholesterolMg, dvCholesterolMg);
  int get sodiumDv => dailyValuePercent(sodiumMg, dvSodiumMg);
  int get totalCarbsDv => dailyValuePercent(totalCarbsGrams, dvTotalCarbsGrams);
  int get fiberDv => dailyValuePercent(fiberGrams, dvFiberGrams);
  int get addedSugarsDv =>
      dailyValuePercent(addedSugarsGrams, dvAddedSugarsGrams);
  int get proteinDv => dailyValuePercent(proteinGrams, dvProteinGrams);
  int get vitaminDDv => dailyValuePercent(vitaminDMcg, dvVitaminDMcg);
  int get calciumDv => dailyValuePercent(calciumMg, dvCalciumMg);
  int get ironDv => dailyValuePercent(ironMg, dvIronMg);
  int get potassiumDv => dailyValuePercent(potassiumMg, dvPotassiumMg);
  int? get vitaminB12Dv => vitaminB12Mcg != null
      ? dailyValuePercent(vitaminB12Mcg!, dvVitaminB12Mcg)
      : null;
  int? get magnesiumDv => magnesiumMg != null
      ? dailyValuePercent(magnesiumMg!, dvMagnesiumMg)
      : null;
  int? get zincDv =>
      zincMg != null ? dailyValuePercent(zincMg!, dvZincMg) : null;

  bool get hasAdvancedMicronutrients =>
      (vitaminB12Mcg != null && vitaminB12Mcg! > 0) ||
      (magnesiumMg != null && magnesiumMg! > 0) ||
      (zincMg != null && zincMg! > 0) ||
      (omega3Grams != null && omega3Grams! > 0);
}

/// Official-style Nutrition Facts label widget scaling all values in real time
/// from [food] (stored per 100 g) to [totalGrams].
class NutritionFactsTable extends StatelessWidget {
  const NutritionFactsTable({
    super.key,
    required this.food,
    required this.totalGrams,
    this.showDailyValue = true,
  });

  final Food food;
  final double totalGrams;
  final bool showDailyValue;

  String _fmtGrams(double value, String unit) {
    if (value == 0) {
      return '0 $unit';
    }
    if (value >= 10 || value == value.roundToDouble()) {
      return '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)} $unit';
    }
    return '${value.toStringAsFixed(1)} $unit';
  }

  String _fmtWhole(double value, String unit) {
    return '${value.round()} $unit';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final ScaledNutritionFacts facts = ScaledNutritionFacts.fromFood(
      food,
      totalGrams,
    );

    final Color borderColor = colorScheme.onSurface.withValues(alpha: 0.72);
    final Color dividerColor = colorScheme.outlineVariant;
    final String g = l10n.gramsShort;
    final String mg = l10n.mgUnit;
    final String mcg = l10n.mcgUnit;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.nutritionFactsTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.amountPerPortion(facts.totalGrams.round().toString()),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontFeatures: kTabularFigures,
            ),
          ),
          const SizedBox(height: 6),
          Container(height: 6, color: borderColor),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                l10n.calories,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '${facts.calories.round()} ${l10n.kcalUnit}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontFeatures: kTabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(height: 4, color: borderColor),
          if (showDailyValue) ...<Widget>[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                l10n.dailyValueHeader,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          _NutrientRow(
            label: l10n.totalFat,
            amount: _fmtGrams(facts.totalFatGrams, g),
            dvPercent: showDailyValue ? facts.totalFatDv : null,
            boldLabel: true,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.saturatedFat,
            amount: _fmtGrams(facts.saturatedFatGrams, g),
            dvPercent: showDailyValue ? facts.saturatedFatDv : null,
            indent: 16,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.transFat,
            amount: _fmtGrams(facts.transFatGrams, g),
            indent: 16,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.cholesterol,
            amount: _fmtWhole(facts.cholesterolMg, mg),
            dvPercent: showDailyValue ? facts.cholesterolDv : null,
            boldLabel: true,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.sodium,
            amount: _fmtWhole(facts.sodiumMg, mg),
            dvPercent: showDailyValue ? facts.sodiumDv : null,
            boldLabel: true,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.totalCarbohydrate,
            amount: _fmtGrams(facts.totalCarbsGrams, g),
            dvPercent: showDailyValue ? facts.totalCarbsDv : null,
            boldLabel: true,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.fiber,
            amount: _fmtGrams(facts.fiberGrams, g),
            dvPercent: showDailyValue ? facts.fiberDv : null,
            indent: 16,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.sugar,
            amount: _fmtGrams(facts.totalSugarsGrams, g),
            indent: 16,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.addedSugars,
            amount: _fmtGrams(facts.addedSugarsGrams, g),
            dvPercent: showDailyValue ? facts.addedSugarsDv : null,
            indent: 28,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.protein,
            amount: _fmtGrams(facts.proteinGrams, g),
            dvPercent: showDailyValue ? facts.proteinDv : null,
            boldLabel: true,
            dividerColor: dividerColor,
            showBottomDivider: false,
          ),
          const SizedBox(height: 4),
          Container(height: 6, color: borderColor),
          _NutrientRow(
            label: l10n.vitaminD,
            amount: _fmtGrams(facts.vitaminDMcg, mcg),
            dvPercent: showDailyValue ? facts.vitaminDDv : null,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.calcium,
            amount: _fmtWhole(facts.calciumMg, mg),
            dvPercent: showDailyValue ? facts.calciumDv : null,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.iron,
            amount: _fmtGrams(facts.ironMg, mg),
            dvPercent: showDailyValue ? facts.ironDv : null,
            dividerColor: dividerColor,
          ),
          _NutrientRow(
            label: l10n.potassium,
            amount: _fmtWhole(facts.potassiumMg, mg),
            dvPercent: showDailyValue ? facts.potassiumDv : null,
            dividerColor: dividerColor,
            showBottomDivider: facts.hasAdvancedMicronutrients,
          ),
          if (facts.vitaminB12Mcg != null && facts.vitaminB12Mcg! > 0)
            _NutrientRow(
              label: l10n.vitaminB12,
              amount: _fmtGrams(facts.vitaminB12Mcg!, mcg),
              dvPercent: showDailyValue ? facts.vitaminB12Dv : null,
              dividerColor: dividerColor,
              showBottomDivider:
                  (facts.magnesiumMg != null && facts.magnesiumMg! > 0) ||
                      (facts.zincMg != null && facts.zincMg! > 0) ||
                      (facts.omega3Grams != null && facts.omega3Grams! > 0),
            ),
          if (facts.magnesiumMg != null && facts.magnesiumMg! > 0)
            _NutrientRow(
              label: l10n.magnesium,
              amount: _fmtWhole(facts.magnesiumMg!, mg),
              dvPercent: showDailyValue ? facts.magnesiumDv : null,
              dividerColor: dividerColor,
              showBottomDivider:
                  (facts.zincMg != null && facts.zincMg! > 0) ||
                      (facts.omega3Grams != null && facts.omega3Grams! > 0),
            ),
          if (facts.zincMg != null && facts.zincMg! > 0)
            _NutrientRow(
              label: l10n.zinc,
              amount: _fmtGrams(facts.zincMg!, mg),
              dvPercent: showDailyValue ? facts.zincDv : null,
              dividerColor: dividerColor,
              showBottomDivider:
                  facts.omega3Grams != null && facts.omega3Grams! > 0,
            ),
          if (facts.omega3Grams != null && facts.omega3Grams! > 0)
            _NutrientRow(
              label: l10n.omega3,
              amount: _fmtGrams(facts.omega3Grams!, g),
              dividerColor: dividerColor,
              showBottomDivider: false,
            ),
          if (showDailyValue) ...<Widget>[
            const SizedBox(height: 6),
            Container(height: 2, color: borderColor),
            const SizedBox(height: 6),
            Text(
              l10n.dailyValueFootnote,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NutrientRow extends StatelessWidget {
  const _NutrientRow({
    required this.label,
    required this.amount,
    required this.dividerColor,
    this.dvPercent,
    this.boldLabel = false,
    this.indent = 0,
    this.showBottomDivider = true,
  });

  final String label;
  final String amount;
  final Color dividerColor;
  final int? dvPercent;
  final bool boldLabel;
  final double indent;
  final bool showBottomDivider;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.fromLTRB(indent, 6, 0, 6),
          child: Row(
            children: <Widget>[
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontFeatures: kTabularFigures,
                    ),
                    children: <InlineSpan>[
                      TextSpan(
                        text: label,
                        style: TextStyle(
                          fontWeight:
                              boldLabel ? FontWeight.w800 : FontWeight.w500,
                        ),
                      ),
                      TextSpan(
                        text: ' $amount',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (dvPercent != null)
                Text(
                  '$dvPercent%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: kTabularFigures,
                  ),
                ),
            ],
          ),
        ),
        if (showBottomDivider) Divider(height: 1, color: dividerColor),
      ],
    );
  }
}
