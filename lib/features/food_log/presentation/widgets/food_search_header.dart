import 'package:material_ui/material_ui.dart';

import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Builds the localized AppBar quick-action icon buttons (macro-gap matcher,
/// offline voice logging, quick macro entry, AI meal photo, barcode scanner)
/// with explicit semantic labels for screen readers.
List<Widget> buildFoodSearchAppBarActions({
  required AppLocalizations l10n,
  required VoidCallback onMacroGap,
  required VoidCallback onVoiceLog,
  required VoidCallback onQuickAddMacros,
  required VoidCallback onAiMealText,
  required VoidCallback onAiMealPhoto,
  required VoidCallback onScanBarcode,
}) {
  return <Widget>[
    Semantics(
      button: true,
      label: l10n.whatCanIEatTitle,
      child: IconButton(
        tooltip: l10n.whatCanIEatTitle,
        icon: const Icon(Icons.auto_awesome_mosaic_outlined),
        onPressed: onMacroGap,
      ),
    ),
    Semantics(
      button: true,
      label: l10n.voiceLogTitle,
      child: IconButton(
        tooltip: l10n.voiceLogTitle,
        icon: const Icon(Icons.mic_rounded),
        onPressed: onVoiceLog,
      ),
    ),
    Semantics(
      button: true,
      label: l10n.quickAddMacros,
      child: IconButton(
        tooltip: l10n.quickAddMacros,
        icon: const Icon(Icons.bolt_rounded),
        onPressed: onQuickAddMacros,
      ),
    ),
    Semantics(
      button: true,
      label: l10n.aiDescribeMealTitle,
      child: IconButton(
        tooltip: l10n.aiDescribeMealTitle,
        icon: const Icon(Icons.edit_note_rounded),
        onPressed: onAiMealText,
      ),
    ),
    Semantics(
      button: true,
      label: l10n.aiMealPhotoTitle,
      child: IconButton(
        tooltip: l10n.aiMealPhotoTitle,
        icon: const Icon(Icons.photo_camera_outlined),
        onPressed: onAiMealPhoto,
      ),
    ),
    Semantics(
      button: true,
      label: l10n.scanBarcode,
      child: IconButton(
        tooltip: l10n.scanBarcode,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        onPressed: onScanBarcode,
      ),
    ),
  ];
}

/// Top controls for [FoodSearchScreen]: meal-type choice chips and instant
/// search bar with clear button.
class FoodSearchControls extends StatelessWidget {
  const FoodSearchControls({
    super.key,
    required this.selectedMealType,
    required this.onMealSelected,
    required this.searchController,
    required this.query,
    required this.onQueryChanged,
    required this.onClearQuery,
  });

  final MealType selectedMealType;
  final ValueChanged<MealType> onMealSelected;
  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;

  String _mealLabel(MealType meal, AppLocalizations l10n) {
    return switch (meal) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: MealType.values.map((MealType meal) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_mealLabel(meal, l10n)),
                    selected: selectedMealType == meal,
                    onSelected: (_) => onMealSelected(meal),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: searchController,
            autofocus: false,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchFoodHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      tooltip: l10n.clearSearch,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: onClearQuery,
                    )
                  : null,
            ),
            onChanged: onQueryChanged,
          ),
        ),
      ],
    );
  }
}
