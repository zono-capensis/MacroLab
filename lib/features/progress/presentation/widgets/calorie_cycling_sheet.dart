import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/utils/physiology_engine.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Modal sheet letting the user choose training weekdays (`1..7`) and extra
/// training-day calorie/carb bonuses persisted in [UserProfiles].
class CalorieCyclingSheet extends StatefulWidget {
  const CalorieCyclingSheet({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<CalorieCyclingSheet> createState() => _CalorieCyclingSheetState();
}

class _CalorieCyclingSheetState extends State<CalorieCyclingSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late Set<int> _trainingWeekdays;
  late final TextEditingController _calorieBonusController;
  late final TextEditingController _carbBonusController;

  @override
  void initState() {
    super.initState();
    _trainingWeekdays = PhysiologyEngine.parseTrainingDaysMask(
      widget.profile.trainingDaysMask,
    );
    _calorieBonusController = TextEditingController(
      text: widget.profile.trainingDayCalorieBonus.round().toString(),
    );
    _carbBonusController = TextEditingController(
      text: widget.profile.trainingDayCarbBonusGrams.round().toString(),
    );
  }

  @override
  void dispose() {
    _calorieBonusController.dispose();
    _carbBonusController.dispose();
    super.dispose();
  }

  double? _parse(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    return normalized.isEmpty ? 0.0 : double.tryParse(normalized);
  }

  String _weekdayLabel(int weekday, AppLocalizations l10n) {
    return switch (weekday) {
      DateTime.monday => l10n.weekdayMon,
      DateTime.tuesday => l10n.weekdayTue,
      DateTime.wednesday => l10n.weekdayWed,
      DateTime.thursday => l10n.weekdayThu,
      DateTime.friday => l10n.weekdayFri,
      DateTime.saturday => l10n.weekdaySat,
      _ => l10n.weekdaySun,
    };
  }

  String? _validateNonNegative(String? raw, AppLocalizations l10n) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final double? value = _parse(raw);
    if (value == null) {
      return l10n.validationInvalidNumber;
    }
    if (value < 0) {
      return l10n.validationNonNegativeNumber;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.calorieCycling,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.calorieCyclingDesc,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.trainingDays,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List<Widget>.generate(7, (int index) {
                  final int weekday = index + 1;
                  final bool selected = _trainingWeekdays.contains(weekday);
                  return FilterChip(
                    label: Text(_weekdayLabel(weekday, l10n)),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (bool value) {
                      setState(() {
                        if (value) {
                          _trainingWeekdays.add(weekday);
                        } else {
                          _trainingWeekdays.remove(weekday);
                        }
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _calorieBonusController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.trainingCalorieBonusLabel,
                  suffixText: l10n.kcalUnit,
                ),
                validator: (String? v) => _validateNonNegative(v, l10n),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _carbBonusController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.trainingCarbBonusLabel,
                  suffixText: l10n.gramsShort,
                ),
                validator: (String? v) => _validateNonNegative(v, l10n),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) {
                    return;
                  }
                  final double calBonus =
                      _parse(_calorieBonusController.text) ?? 0.0;
                  final double carbBonus =
                      _parse(_carbBonusController.text) ?? 0.0;
                  final String mask = PhysiologyEngine.formatTrainingDaysMask(
                    _trainingWeekdays,
                  );

                  Navigator.of(context).pop(
                    UserProfilesCompanion(
                      id: Value<int>(widget.profile.id),
                      trainingDaysMask: Value<String>(mask),
                      trainingDayCalorieBonus: Value<double>(calBonus),
                      trainingDayCarbBonusGrams: Value<double>(carbBonus),
                    ),
                  );
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
