import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/daos/recipe_dao.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/presentation/widgets/food_result_cards.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Bottom sheet allowing the user to log a saved recipe by servings or by
/// served cooked weight (Meal Prep mode), or to edit/delete the recipe.
class RecipeActionSheet extends StatefulWidget {
  const RecipeActionSheet({
    super.key,
    required this.recipeWithItems,
    required this.onEdit,
    required this.onDelete,
  });

  final RecipeWithItems recipeWithItems;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<RecipeActionSheet> createState() => _RecipeActionSheetState();
}

class _RecipeActionSheetState extends State<RecipeActionSheet> {
  final TextEditingController _multiplierController =
      TextEditingController(text: '1');
  final TextEditingController _cookedGramsController =
      TextEditingController(text: '250');
  double _multiplier = 1.0;
  double _cookedGrams = 250.0;
  bool _logByCookedGrams = false;

  static const List<double> _presets = <double>[0.5, 1.0, 1.5, 2.0];
  static const List<double> _gramPresets = <double>[150, 200, 250, 350];

  @override
  void initState() {
    super.initState();
    _logByCookedGrams = widget.recipeWithItems.supportsCookedWeightLogging;
  }

  @override
  void dispose() {
    _multiplierController.dispose();
    _cookedGramsController.dispose();
    super.dispose();
  }

  void _setMultiplier(double value) {
    setState(() {
      _multiplier = value;
      _multiplierController.text = value == value.roundToDouble()
          ? value.round().toString()
          : value.toString();
    });
  }

  void _setCookedGrams(double value) {
    setState(() {
      _cookedGrams = value;
      _cookedGramsController.text = value.round().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final RecipeWithItems r = widget.recipeWithItems;
    final double previewCalories;
    final double previewProtein;
    final double previewCarbs;
    final double previewFats;
    if (_logByCookedGrams && r.supportsCookedWeightLogging) {
      final double fraction = r.fractionForCookedGrams(_cookedGrams);
      previewCalories = r.totalCalories * fraction;
      previewProtein = r.totalProteinGrams * fraction;
      previewCarbs = r.totalCarbsGrams * fraction;
      previewFats = r.totalFatsGrams * fraction;
    } else {
      final double factor = _multiplier > 0 ? _multiplier : 0.0;
      previewCalories = r.caloriesPerServing * factor;
      previewProtein = r.proteinPerServing * factor;
      previewCarbs = r.carbsPerServing * factor;
      previewFats = r.fatsPerServing * factor;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  r.localizedName(languageCode),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: l10n.editRecipe,
                child: IconButton(
                  tooltip: l10n.editRecipe,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: widget.onEdit,
                ),
              ),
              Semantics(
                button: true,
                label: l10n.delete,
                child: IconButton(
                  tooltip: l10n.delete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.error,
                  ),
                  onPressed: widget.onDelete,
                ),
              ),
            ],
          ),
          if (r.supportsCookedWeightLogging) ...<Widget>[
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: <ButtonSegment<bool>>[
                ButtonSegment<bool>(
                  value: false,
                  label: Text(l10n.logByServings),
                ),
                ButtonSegment<bool>(
                  value: true,
                  label: Text(l10n.logByCookedGrams),
                ),
              ],
              selected: <bool>{_logByCookedGrams},
              onSelectionChanged: (Set<bool> selection) {
                setState(() => _logByCookedGrams = selection.first);
              },
            ),
          ],
          const SizedBox(height: 12),
          if (_logByCookedGrams && r.supportsCookedWeightLogging) ...<Widget>[
            TextField(
              controller: _cookedGramsController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.servedCookedGrams,
                suffixText: l10n.gramsShort,
              ),
              onChanged: (String raw) {
                final double? parsed =
                    double.tryParse(raw.trim().replaceAll(',', '.'));
                setState(() => _cookedGrams = parsed ?? 0.0);
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: _gramPresets.map((double preset) {
                return ActionChip(
                  label: Text('${preset.round()} ${l10n.gramsShort}'),
                  onPressed: () => _setCookedGrams(preset),
                );
              }).toList(),
            ),
          ] else ...<Widget>[
            TextField(
              controller: _multiplierController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l10n.servingsToLog),
              onChanged: (String raw) {
                final double? parsed =
                    double.tryParse(raw.trim().replaceAll(',', '.'));
                setState(() => _multiplier = parsed ?? 0.0);
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: _presets.map((double preset) {
                return ActionChip(
                  label: Text(
                    preset == preset.roundToDouble()
                        ? '${preset.round()}×'
                        : '$preset×',
                  ),
                  onPressed: () => _setMultiplier(preset),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${previewCalories.round()} ${l10n.kcalUnit}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: macroColors.calories,
                  fontWeight: FontWeight.w800,
                  fontFeatures: kTabularFigures,
                ),
              ),
              Wrap(
                spacing: 10,
                children: <Widget>[
                  CompactMacroTag(
                    prefix: l10n.macroProteinShort,
                    grams: previewProtein,
                    unit: l10n.gramsShort,
                    color: macroColors.protein,
                  ),
                  CompactMacroTag(
                    prefix: l10n.macroCarbsShort,
                    grams: previewCarbs,
                    unit: l10n.gramsShort,
                    color: macroColors.carbs,
                  ),
                  CompactMacroTag(
                    prefix: l10n.macroFatsShort,
                    grams: previewFats,
                    unit: l10n.gramsShort,
                    color: macroColors.fats,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: (_logByCookedGrams && r.supportsCookedWeightLogging)
                ? (_cookedGrams > 0
                    ? () => Navigator.of(context).pop(
                          (byCookedGrams: true, value: _cookedGrams),
                        )
                    : null)
                : (_multiplier > 0
                    ? () => Navigator.of(context).pop(
                          (byCookedGrams: false, value: _multiplier),
                        )
                    : null),
            child: Text(l10n.logMeal),
          ),
        ],
      ),
    );
  }
}
