import 'package:material_ui/material_ui.dart';

import 'package:macrolab/l10n/app_localizations.dart';

/// Placeholder screen for offline food search and diary logging.
class FoodSearchScreen extends StatelessWidget {
  const FoodSearchScreen({
    super.key,
    this.initialMealType,
    this.initialDateIso,
  });

  final String? initialMealType;
  final String? initialDateIso;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.foodSearch),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.search_rounded,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.foodSearchPlaceholder,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
