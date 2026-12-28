import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:macrolab/core/utils/app_logger.dart';
import 'package:macrolab/l10n/app_localizations.dart';

/// Wraps `local_auth` to provide optional biometric authentication on Android
/// and iOS while degrading cleanly on Linux/Desktop and web.
class BiometricLockService {
  BiometricLockService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  bool get isSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<bool> canAuthenticate() async {
    if (!isSupported) {
      return false;
    }
    try {
      final bool deviceSupported = await _auth.isDeviceSupported();
      final bool canCheck = await _auth.canCheckBiometrics;
      return deviceSupported || canCheck;
    } catch (e, st) {
      AppLogger.error(
        'BiometricLockService',
        e,
        st,
        'canAuthenticate check failed',
      );
      return false;
    }
  }

  Future<bool> authenticate({required String localizedReason}) async {
    if (!isSupported) {
      return false;
    }
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (e, st) {
      AppLogger.error(
        'BiometricLockService',
        e,
        st,
        'Biometric authentication failed',
      );
      return false;
    }
  }
}

final Provider<BiometricLockService> biometricLockServiceProvider =
    Provider<BiometricLockService>((Ref ref) => BiometricLockService());

/// Overlay lock gate that blocks access until biometric authentication
/// succeeds whenever [enabled] is `true`.
class BiometricLockGate extends ConsumerStatefulWidget {
  const BiometricLockGate({
    super.key,
    required this.enabled,
    required this.child,
    this.onAuthenticateOverride,
  });

  final bool enabled;
  final Widget child;

  /// Optional test hook overriding native `local_auth` calls.
  final Future<bool> Function()? onAuthenticateOverride;

  @override
  ConsumerState<BiometricLockGate> createState() => _BiometricLockGateState();
}

class _BiometricLockGateState extends ConsumerState<BiometricLockGate>
    with WidgetsBindingObserver {
  bool _unlocked = false;
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _unlocked = !widget.enabled;
  }

  @override
  void didUpdateWidget(covariant BiometricLockGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _unlocked = true;
    } else if (!oldWidget.enabled && widget.enabled) {
      // Newly enabled from Settings inside an active session: stay unlocked
      // until the app is paused/restarted.
      _unlocked = true;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.enabled && state == AppLifecycleState.paused) {
      setState(() => _unlocked = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_isAuthenticating) {
      return;
    }
    final AppLocalizations? l10n = AppLocalizations.of(context);
    setState(() => _isAuthenticating = true);
    try {
      final bool ok = widget.onAuthenticateOverride != null
          ? await widget.onAuthenticateOverride!()
          : await ref.read(biometricLockServiceProvider).authenticate(
                localizedReason:
                    l10n?.biometricPromptReason ?? 'Authenticate to unlock',
              );
      if (mounted && ok) {
        setState(() => _unlocked = true);
      }
    } finally {
      if (mounted) {
        setState(() => _isAuthenticating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _unlocked) {
      return widget.child;
    }

    final AppLocalizations? l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Stack(
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: Material(
            color: theme.scaffoldBackgroundColor,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Icon(
                      Icons.fingerprint_rounded,
                      size: 72,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n?.biometricLockedTitle ?? 'MacroLab',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isAuthenticating ? null : _unlock,
                      icon: const Icon(Icons.lock_open_rounded),
                      label: Text(
                        l10n?.biometricUnlockButton ?? 'Unlock',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
