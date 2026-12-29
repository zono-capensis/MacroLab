import 'package:material_ui/material_ui.dart';

import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Builds a clean, uncluttered AppBar action set for [FoodSearchScreen]:
/// only the quick barcode scanner icon and a prominent thumb-friendly `+ Add`
/// trigger that opens [showAddFoodMethodsSheet] containing all secondary tools.
List<Widget> buildFoodSearchAppBarActions({
  required AppLocalizations l10n,
  required VoidCallback onScanBarcode,
  required VoidCallback onOpenAddMethods,
}) {
  return <Widget>[
    Semantics(
      button: true,
      label: l10n.scanBarcode,
      child: IconButton(
        tooltip: l10n.scanBarcode,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        onPressed: onScanBarcode,
      ),
    ),
    Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        label: l10n.addMethodsSheetTitle,
        child: FilledButton.tonalIcon(
          style: FilledButton.styleFrom(
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onOpenAddMethods,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(l10n.moreLoggingMethods),
        ),
      ),
    ),
  ];
}

/// Opens a clean, thumb-friendly bottom sheet grouping all quick food logging
/// tools (AI Meal Photo, Describe Meal AI, Barcode/QR Scanner, Nutrition Label
/// OCR, Offline Voice Log, Quick Add Macros, and Macro Gap Matcher) with
/// localized [Semantics] labels.
Future<void> showAddFoodMethodsSheet(
  BuildContext context, {
  required VoidCallback onAiMealPhoto,
  required VoidCallback onAiMealText,
  required VoidCallback onScanBarcode,
  required VoidCallback onScanNutritionLabel,
  required VoidCallback onVoiceLog,
  required VoidCallback onQuickAddMacros,
  required VoidCallback onMacroGap,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context)!;
  final ThemeData theme = Theme.of(context);
  final ColorScheme colorScheme = theme.colorScheme;

  void runAfterClose(BuildContext sheetContext, VoidCallback action) {
    Navigator.of(sheetContext).pop();
    action();
  }

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(
                  l10n.addMethodsSheetTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _LoggingMethodTile(
                icon: Icons.photo_camera_outlined,
                title: l10n.aiMealPhotoTitle,
                subtitle: l10n.aiModePhotoTab,
                accent: colorScheme.primary,
                onTap: () => runAfterClose(sheetContext, onAiMealPhoto),
              ),
              const SizedBox(height: 8),
              _LoggingMethodTile(
                icon: Icons.edit_note_rounded,
                title: l10n.aiDescribeMealTitle,
                subtitle: l10n.aiModeTextTab,
                accent: colorScheme.primary,
                onTap: () => runAfterClose(sheetContext, onAiMealText),
              ),
              const SizedBox(height: 8),
              _LoggingMethodTile(
                icon: Icons.qr_code_scanner_rounded,
                title: l10n.scanBarcode,
                accent: colorScheme.secondary,
                onTap: () => runAfterClose(sheetContext, onScanBarcode),
              ),
              const SizedBox(height: 8),
              _LoggingMethodTile(
                icon: Icons.document_scanner_outlined,
                title: l10n.scanNutritionLabel,
                accent: colorScheme.secondary,
                onTap: () => runAfterClose(sheetContext, onScanNutritionLabel),
              ),
              const SizedBox(height: 8),
              _LoggingMethodTile(
                icon: Icons.mic_rounded,
                title: l10n.voiceLogTitle,
                accent: colorScheme.tertiary,
                onTap: () => runAfterClose(sheetContext, onVoiceLog),
              ),
              const SizedBox(height: 8),
              _LoggingMethodTile(
                icon: Icons.bolt_rounded,
                title: l10n.quickAddMacros,
                accent: colorScheme.tertiary,
                onTap: () => runAfterClose(sheetContext, onQuickAddMacros),
              ),
              const SizedBox(height: 8),
              _LoggingMethodTile(
                icon: Icons.auto_awesome_mosaic_outlined,
                title: l10n.whatCanIEatTitle,
                accent: colorScheme.primary,
                onTap: () => runAfterClose(sheetContext, onMacroGap),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _LoggingMethodTile extends StatelessWidget {
  const _LoggingMethodTile({
    required this.icon,
    required this.title,
    required this.accent,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      button: true,
      label: title,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: accent.withValues(alpha: 0.14),
            foregroundColor: accent,
            child: Icon(icon, size: 20),
          ),
          title: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: subtitle != null ? Text(subtitle!) : null,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      ),
    );
  }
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
