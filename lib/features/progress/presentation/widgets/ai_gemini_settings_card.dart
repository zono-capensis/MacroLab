import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/services/ai_credentials_store.dart';
import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/theme/app_theme.dart';
import 'package:macrolab/features/food_log/data/ai_meal_photo_service.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Maps a typed [AiMealPhotoErrorType] to a localized EN/ES user message.
String localizedAiPhotoError(
  AppLocalizations l10n,
  AiMealPhotoErrorType errorType,
) {
  return switch (errorType) {
    AiMealPhotoErrorType.missingApiKey => l10n.aiErrorMissingKey,
    AiMealPhotoErrorType.invalidApiKey => l10n.aiErrorInvalidKey,
    AiMealPhotoErrorType.quotaExceeded => l10n.aiErrorQuotaExceeded,
    AiMealPhotoErrorType.serviceUnavailable => l10n.aiErrorServiceUnavailable,
    AiMealPhotoErrorType.modelNotFound => l10n.aiErrorModelNotFound,
    AiMealPhotoErrorType.networkError => l10n.aiErrorNetwork,
    AiMealPhotoErrorType.emptyResponse => l10n.aiErrorEmptyResponse,
    AiMealPhotoErrorType.malformedResponse => l10n.aiErrorMalformedResponse,
  };
}

/// Optional BYOK Gemini API Key & Model configuration card rendered inside
/// `SettingsScreen`.
class AiGeminiSettingsCard extends ConsumerStatefulWidget {
  const AiGeminiSettingsCard({super.key});

  @override
  ConsumerState<AiGeminiSettingsCard> createState() =>
      _AiGeminiSettingsCardState();
}

class _AiGeminiSettingsCardState extends ConsumerState<AiGeminiSettingsCard> {
  final TextEditingController _keyController = TextEditingController();
  bool _obscureKey = true;
  bool _isValidating = false;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _saveKey() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String candidate = _keyController.text.trim();
    if (candidate.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.aiErrorMissingKey)));
      return;
    }

    await ref.read(aiCredentialsProvider.notifier).saveApiKey(candidate);
    _keyController.clear();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.aiKeySavedMessage)));
  }

  Future<void> _validateKey() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AiCredentialsState creds = ref.read(aiCredentialsProvider);
    final String typed = _keyController.text.trim();
    final String? effectiveKey = typed.isNotEmpty ? typed : creds.apiKey;

    if (effectiveKey == null || effectiveKey.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.aiErrorMissingKey)));
      return;
    }

    final GeminiModelOption preferredModel = GeminiModelOption.fromModelId(
      ref.read(appPreferencesProvider).geminiModelId,
    );

    setState(() => _isValidating = true);
    final AiKeyValidationResult result = await ref
        .read(aiMealPhotoServiceProvider)
        .validateApiKey(
          apiKey: effectiveKey,
          preferredModel: preferredModel,
        );
    if (!mounted) {
      return;
    }
    setState(() => _isValidating = false);

    final String baseError = localizedAiPhotoError(
      l10n,
      result.errorType ?? AiMealPhotoErrorType.networkError,
    );
    final String message = result.isValid
        ? l10n.aiKeyValidMessage
        : (result.detail != null && result.detail!.trim().isNotEmpty
            ? '$baseError (${result.detail})'
            : baseError);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteKey() async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    await ref.read(aiCredentialsProvider.notifier).clearApiKey();
    _keyController.clear();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.aiKeyDeletedMessage)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final MacroColors macroColors = MacroColors.of(context);
    final AiCredentialsState credentials = ref.watch(aiCredentialsProvider);
    final AppPreferences preferences = ref.watch(appPreferencesProvider);
    final GeminiModelOption selectedModel =
        GeminiModelOption.fromModelId(preferences.geminiModelId);

    final Color statusColor = credentials.hasApiKey
        ? macroColors.calories
        : colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.aiGeminiSectionDesc,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    credentials.hasApiKey
                        ? Icons.verified_user_outlined
                        : Icons.cloud_off_rounded,
                    size: 18,
                    color: statusColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      credentials.hasApiKey
                          ? l10n.aiApiKeyStatusConfigured(
                              credentials.maskedPreview,
                            )
                          : l10n.aiApiKeyStatusNotConfigured,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _keyController,
              obscureText: _obscureKey,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: l10n.aiApiKeyFieldLabel,
                hintText: l10n.aiApiKeyFieldHint,
                prefixIcon: const Icon(Icons.key_rounded),
                suffixIcon: IconButton(
                  tooltip: _obscureKey
                      ? l10n.semanticsShowApiKey
                      : l10n.semanticsHideApiKey,
                  onPressed: () {
                    setState(() => _obscureKey = !_obscureKey);
                  },
                  icon: Icon(
                    _obscureKey
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onPressed: _saveKey,
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: Text(l10n.aiSaveKey),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onPressed: _isValidating ? null : _validateKey,
                  icon: _isValidating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: Text(l10n.aiValidateKey),
                ),
                if (credentials.hasApiKey)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onPressed: _deleteKey,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(l10n.aiDeleteKey),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<GeminiModelOption>(
              key: ValueKey<GeminiModelOption>(selectedModel),
              initialValue: selectedModel,
              decoration: InputDecoration(
                labelText: l10n.aiModelLabel,
                prefixIcon: const Icon(Icons.auto_awesome_rounded),
              ),
              items: GeminiModelOption.values
                  .map(
                    (GeminiModelOption option) =>
                        DropdownMenuItem<GeminiModelOption>(
                      value: option,
                      child: Text(option.displayName),
                    ),
                  )
                  .toList(),
              onChanged: (GeminiModelOption? next) {
                if (next != null) {
                  ref
                      .read(appPreferencesProvider.notifier)
                      .setGeminiModelId(next.modelId);
                }
              },
            ),
            const SizedBox(height: 6),
            Text(
              l10n.aiModelFallbackHint,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.lock_outline_rounded,
                  size: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.aiPrivacyNote,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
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
