import 'package:material_ui/material_ui.dart';

import 'package:macrolab/l10n/app_localizations.dart';

/// Settings card documenting MacroLab's offline-first nutritional data sources
/// and open-data attributions: ICBF TCAC (Colombia), USDA FoodData Central
/// (CC0), and Open Food Facts (ODbL).
class AboutAndAttributionsSection extends StatelessWidget {
  const AboutAndAttributionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              l10n.dataSourcesSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colorScheme.outlineVariant,
          ),
          _AttributionTile(
            icon: Icons.verified_rounded,
            title: l10n.attributionIcbfTitle,
            description: l10n.attributionIcbfDesc,
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colorScheme.outlineVariant,
          ),
          _AttributionTile(
            icon: Icons.account_balance_outlined,
            title: l10n.attributionUsdaTitle,
            description: l10n.attributionUsdaDesc,
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colorScheme.outlineVariant,
          ),
          _AttributionTile(
            icon: Icons.public_rounded,
            title: l10n.attributionOffTitle,
            description: l10n.attributionOffDesc,
          ),
        ],
      ),
    );
  }
}

class _AttributionTile extends StatelessWidget {
  const _AttributionTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    return Semantics(
      label: '$title. $description',
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
