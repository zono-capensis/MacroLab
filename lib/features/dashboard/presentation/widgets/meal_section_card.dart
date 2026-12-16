import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/dashboard/domain/daily_dashboard_summary.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Card representing a single meal category (breakfast, lunch, dinner, or snack)
/// with logged food rows, quick quantity editing, deletion, and add action.
class MealSectionCard extends StatelessWidget {
  const MealSectionCard({
    super.key,
    required this.section,
    required this.onAddFood,
    required this.onUpdateQuantity,
    required this.onDeleteLog,
  });

  final MealSectionSummary section;
  final VoidCallback onAddFood;
  final Future<void> Function(
    LoggedFoodItem item,
    double newQuantity,
    double newTotalGrams,
  ) onUpdateQuantity;
  final Future<void> Function(int logId) onDeleteLog;

  String _mealTitle(AppLocalizations l10n) {
    return switch (section.mealType) {
      MealType.breakfast => l10n.breakfast,
      MealType.lunch => l10n.lunch,
      MealType.dinner => l10n.dinner,
      MealType.snack => l10n.snack,
    };
  }

  IconData _mealIcon() {
    return switch (section.mealType) {
      MealType.breakfast => Icons.wb_sunny_outlined,
      MealType.lunch => Icons.lunch_dining_outlined,
      MealType.dinner => Icons.nights_stay_outlined,
      MealType.snack => Icons.cookie_outlined,
    };
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteLogTitle),
          content: Text(l10n.deleteLogConfirm),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  Future<void> _showEditQuantitySheet(
    BuildContext context,
    LoggedFoodItem item,
  ) async {
    final double? updatedQuantity = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return _EditQuantitySheet(item: item);
      },
    );

    if (updatedQuantity != null && updatedQuantity > 0) {
      final double newTotalGrams = updatedQuantity * item.gramsPerUnit;
      await onUpdateQuantity(item, updatedQuantity, newTotalGrams);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: <Widget>[
                Icon(
                  _mealIcon(),
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _mealTitle(l10n),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${section.totals.calories.round()} ${l10n.kcalUnit}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: macroColors.calories,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          if (section.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                l10n.noFoodsLogged,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            Column(
              children: <Widget>[
                for (int i = 0; i < section.items.length; i++) ...<Widget>[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colorScheme.outlineVariant,
                    ),
                  _LoggedFoodRow(
                    item: section.items[i],
                    languageCode: languageCode,
                    onTap: () =>
                        _showEditQuantitySheet(context, section.items[i]),
                    onConfirmDelete: () => _confirmDelete(context),
                    onDelete: () => onDeleteLog(section.items[i].log.id),
                  ),
                ],
              ],
            ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: TextButton.icon(
                onPressed: onAddFood,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.addFood),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoggedFoodRow extends StatelessWidget {
  const _LoggedFoodRow({
    required this.item,
    required this.languageCode,
    required this.onTap,
    required this.onConfirmDelete,
    required this.onDelete,
  });

  final LoggedFoodItem item;
  final String languageCode;
  final VoidCallback onTap;
  final Future<bool> Function() onConfirmDelete;
  final Future<void> Function() onDelete;

  String _formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final String quantityText = _formatQuantity(item.log.quantity);
    final String unitLabel = item.localizedUnit(languageCode);
    final String gramsText = '${item.log.totalGrams.round()} ${l10n.gramsShort}';
    final String sodiumSuffix = item.sodiumMg > 0
        ? ' · ${item.sodiumMg.round()} ${l10n.mgUnit} ${l10n.sodium}'
        : '';

    return Dismissible(
      key: ValueKey<int>(item.log.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onConfirmDelete(),
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline_rounded,
          color: colorScheme.onErrorContainer,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.localizedName(languageCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$quantityText × $unitLabel · $gramsText$sodiumSuffix',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${item.calories.round()} ${l10n.kcalUnit}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                tooltip: l10n.delete,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
                onPressed: () async {
                  final bool confirmed = await onConfirmDelete();
                  if (confirmed) {
                    await onDelete();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditQuantitySheet extends StatefulWidget {
  const _EditQuantitySheet({required this.item});

  final LoggedFoodItem item;

  @override
  State<_EditQuantitySheet> createState() => _EditQuantitySheetState();
}

class _EditQuantitySheetState extends State<_EditQuantitySheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  double? _previewQuantity;

  @override
  void initState() {
    super.initState();
    final double initial = widget.item.log.quantity;
    _previewQuantity = initial;
    _controller = TextEditingController(
      text: initial == initial.roundToDouble()
          ? initial.round().toString()
          : initial.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? _parseQuantity(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final MacroColors macroColors = MacroColors.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;

    final double? validQty =
        (_previewQuantity != null && _previewQuantity! > 0)
            ? _previewQuantity
            : null;
    final double previewGrams =
        validQty != null ? validQty * widget.item.gramsPerUnit : 0.0;
    final double previewKcal =
        widget.item.food.caloriesPer100g * (previewGrams / 100.0);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.editQuantity,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.item.localizedName(languageCode)} · '
              '${widget.item.localizedUnit(languageCode)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.quantity),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.validationRequired;
                }
                final double? parsed = _parseQuantity(value);
                if (parsed == null) {
                  return l10n.validationInvalidNumber;
                }
                if (parsed <= 0) {
                  return l10n.validationPositiveNumber;
                }
                return null;
              },
              onChanged: (String value) {
                setState(() {
                  _previewQuantity = _parseQuantity(value);
                });
              },
            ),
            if (validQty != null) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '${previewGrams.round()} ${l10n.gramsShort}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${previewKcal.round()} ${l10n.kcalUnit}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: macroColors.calories,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) {
                        return;
                      }
                      Navigator.of(context).pop(
                        _parseQuantity(_controller.text),
                      );
                    },
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
