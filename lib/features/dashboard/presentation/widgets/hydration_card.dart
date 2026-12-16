import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Compact Material 3 hydration card with animated progress and one-tap logging.
class HydrationCard extends StatelessWidget {
  const HydrationCard({
    super.key,
    required this.consumedMl,
    required this.goalMl,
    required this.progress,
    required this.onAddWater,
  });

  final int consumedMl;
  final int goalMl;
  final double progress;
  final Future<void> Function(int amountMl) onAddWater;

  Future<void> _openCustomAmountDialog(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final int? customMl = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        return const _CustomWaterDialog();
      },
    );

    if (customMl != null && customMl > 0) {
      await onAddWater(customMl);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.waterAddedMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color waterColor = theme.brightness == Brightness.dark
        ? const Color(0xFF38BDF8)
        : const Color(0xFF0284C7);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.water_drop_rounded, size: 20, color: waterColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.waterIntake,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '$consumedMl / $goalMl ${l10n.mlUnit}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: waterColor,
                    fontWeight: FontWeight.w700,
                    fontFeatures: kTabularFigures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: waterColor.withValues(alpha: 0.16),
                    valueColor: AlwaysStoppedAnimation<Color>(waterColor),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ActionChip(
                  avatar: Icon(Icons.add_rounded, size: 16, color: waterColor),
                  label: Text('+250 ${l10n.mlUnit}'),
                  onPressed: () => onAddWater(250),
                ),
                ActionChip(
                  avatar: Icon(Icons.add_rounded, size: 16, color: waterColor),
                  label: Text('+500 ${l10n.mlUnit}'),
                  onPressed: () => onAddWater(500),
                ),
                ActionChip(
                  avatar: Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                  label: Text(l10n.customWaterAmount),
                  onPressed: () => _openCustomAmountDialog(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomWaterDialog extends StatefulWidget {
  const _CustomWaterDialog();

  @override
  State<_CustomWaterDialog> createState() => _CustomWaterDialogState();
}

class _CustomWaterDialogState extends State<_CustomWaterDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController(text: '300');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.addWaterMl),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.addWaterMl,
            suffixText: l10n.mlUnit,
          ),
          validator: (String? raw) {
            if (raw == null || raw.trim().isEmpty) {
              return l10n.validationRequired;
            }
            final int? parsed = int.tryParse(raw.trim());
            if (parsed == null) {
              return l10n.validationInvalidNumber;
            }
            if (parsed <= 0) {
              return l10n.validationPositiveNumber;
            }
            return null;
          },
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
            Navigator.of(context).pop(int.parse(_controller.text.trim()));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
