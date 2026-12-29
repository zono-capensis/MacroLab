import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/database/app_database.dart';
import 'package:macrolab/core/router/app_router.dart';
import 'package:macrolab/features/progress/presentation/widgets/ai_gemini_settings_card.dart';
import 'package:macrolab/features/settings/presentation/widgets/about_and_attributions_section.dart';
import 'package:macrolab/features/settings/presentation/widgets/backup_and_sync_section.dart';
import 'package:macrolab/features/settings/presentation/widgets/ecosystem_privacy_section.dart';
import 'package:macrolab/features/settings/presentation/widgets/fasting_and_appearance_section.dart';
import 'package:macrolab/features/settings/presentation/widgets/notifications_section.dart';
import 'package:macrolab/features/settings/presentation/widgets/profile_goals_section.dart';
import 'package:macrolab/features/settings/presentation/widgets/settings_common_widgets.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Settings screen orchestrating modular profile/goal, fasting, appearance,
/// notification, ecosystem/privacy, optional AI BYOK, and backup/sync sections.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final UserProfile? profile = ref.watch(userProfileProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          SettingsSectionTitle(title: l10n.profileAndGoals),
          const SizedBox(height: 8),
          ProfileGoalsSection(profile: profile),
          const SizedBox(height: 20),
          SettingsSectionTitle(title: l10n.intermittentFasting),
          const SizedBox(height: 8),
          const FastingProtocolSection(),
          const SizedBox(height: 20),
          SettingsSectionTitle(title: l10n.appearanceAndLanguage),
          const SizedBox(height: 8),
          const AppearanceAndLanguageSection(),
          const SizedBox(height: 20),
          SettingsSectionTitle(title: l10n.notifications),
          const SizedBox(height: 8),
          const NotificationsSettingsSection(),
          const SizedBox(height: 20),
          SettingsSectionTitle(title: l10n.ecosystemAndPrivacy),
          const SizedBox(height: 8),
          EcosystemPrivacySection(profile: profile),
          const SizedBox(height: 20),
          SettingsSectionTitle(title: l10n.aiGeminiSectionTitle),
          const SizedBox(height: 8),
          const AiGeminiSettingsCard(),
          const SizedBox(height: 20),
          SettingsSectionTitle(title: l10n.backupAndRestore),
          const SizedBox(height: 8),
          const BackupAndSyncSection(),
          const SizedBox(height: 20),
          SettingsSectionTitle(title: l10n.aboutAndAttributionsTitle),
          const SizedBox(height: 8),
          const AboutAndAttributionsSection(),
        ],
      ),
    );
  }
}
