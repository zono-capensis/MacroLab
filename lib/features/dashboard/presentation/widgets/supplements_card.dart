import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/daos/supplement_dao.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Compact daily supplement checklist card for DashboardScreen allowing
/// one-tap check-offs and quick creation/deletion of supplements.
class SupplementsCard extends StatelessWidget {
  const SupplementsCard({
    super.key,
    required this.items,
    required this.onToggle,
    required this.onAddSupplement,
    required this.onDeleteSupplement,
  });

  final List<SupplementDailyStatus> items;
  final Future<void> Function(int supplementId) onToggle;
  final Future<void> Function(String name, String doseLabel) onAddSupplement;
  final Future<void> Function(int supplementId) onDeleteSupplement;

  Future<void> _openAddDialog(BuildContext context) async {
    final ({String name, String dose})? created =
        await showDialog<({String name, String dose})>(
      context: context,
      builder: (BuildContext dialogContext) => const _AddSupplementDialog(),
    );
    if (created != null) {
      await onAddSupplement(created.name, created.dose);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SupplementDailyStatus item,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteSupplementTitle),
          content: Text(l10n.deleteSupplementConfirm),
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

    if (confirmed == true) {
      await onDeleteSupplement(item.supplement.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final int takenCount =
        items.where((SupplementDailyStatus e) => e.taken).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: macroColors.fats.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.medication_outlined,
                    size: 18,
                    color: macroColors.fats,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.supplementsTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (items.isNotEmpty)
                        Text(
                          '$takenCount / ${items.length}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: takenCount == items.length
                                ? macroColors.calories
                                : colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            fontFeatures: kTabularFigures,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.addSupplement,
                  onPressed: () => _openAddDialog(context),
                  style: IconButton.styleFrom(
                    backgroundColor: macroColors.fats.withValues(alpha: 0.16),
                    foregroundColor: macroColors.fats,
                    minimumSize: const Size(36, 36),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              Text(
                l10n.noSupplementsYet,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: items.map((SupplementDailyStatus item) {
                  final String label = item.supplement.doseLabel.isNotEmpty
                      ? '${item.supplement.name} · ${item.supplement.doseLabel}'
                      : item.supplement.name;
                  return InputChip(
                    selected: item.taken,
                    label: Text(label),
                    avatar: Icon(
                      item.taken
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: item.taken
                          ? macroColors.calories
                          : colorScheme.onSurfaceVariant,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => onToggle(item.supplement.id),
                    onDeleted: () => _confirmDelete(context, item),
                    deleteIcon: const Icon(Icons.close_rounded, size: 16),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddSupplementDialog extends StatefulWidget {
  const _AddSupplementDialog();

  @override
  State<_AddSupplementDialog> createState() => _AddSupplementDialogState();
}

class _AddSupplementDialogState extends State<_AddSupplementDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _doseController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.addSupplement),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.supplementName,
                hintText: l10n.supplementNameHint,
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.validationRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _doseController,
              decoration: InputDecoration(
                labelText: l10n.supplementDose,
                hintText: l10n.supplementDoseHint,
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.validationRequired;
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) {
              return;
            }
            Navigator.of(context).pop((
              name: _nameController.text.trim(),
              dose: _doseController.text.trim(),
            ));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
