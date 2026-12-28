import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/features/workouts/domain/formlab_profile_sync.dart';

/// Service handling outbound biometric profile export from MacroLab to FormLab
/// via `formlab://profile?...` deep links (`url_launcher`) or clipboard JSON.
class FormLabProfileSyncService {
  const FormLabProfileSyncService({
    this.launchUriOverride,
    this.copyToClipboardOverride,
  });

  /// Optional test hook overriding `url_launcher.launchUrl`.
  final Future<bool> Function(Uri uri)? launchUriOverride;

  /// Optional test hook overriding `Clipboard.setData`.
  final Future<void> Function(String text)? copyToClipboardOverride;

  /// Attempts to launch FormLab directly via `formlab://profile?...`.
  /// Returns `true` if the OS handled the URI, or `false` if FormLab is not
  /// installed or cannot handle the deep link.
  Future<bool> openInFormLab(FormLabProfileSync payload) async {
    final Uri uri = payload.toDeepLinkUri();
    if (launchUriOverride != null) {
      return launchUriOverride!(uri);
    }

    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException catch (e, st) {
      AppLogger.error(
        'FormLabProfileSyncService',
        e,
        st,
        'Platform error launching FormLab deep link',
      );
      return false;
    } on MissingPluginException {
      return false;
    } catch (e, st) {
      AppLogger.error(
        'FormLabProfileSyncService',
        e,
        st,
        'Unexpected error launching FormLab deep link',
      );
      return false;
    }
  }

  /// Copies the formatted JSON representation of [payload] to the system
  /// clipboard and returns the copied JSON string.
  Future<String> copyProfileJson(FormLabProfileSync payload) async {
    final String jsonText = payload.toPrettyJson();
    if (copyToClipboardOverride != null) {
      await copyToClipboardOverride!(jsonText);
    } else {
      await Clipboard.setData(ClipboardData(text: jsonText));
    }
    return jsonText;
  }
}

/// Riverpod provider exposing [FormLabProfileSyncService].
final Provider<FormLabProfileSyncService> formLabProfileSyncServiceProvider =
    Provider<FormLabProfileSyncService>(
  (Ref ref) => const FormLabProfileSyncService(),
);
