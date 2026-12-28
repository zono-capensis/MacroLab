import 'package:flutter/foundation.dart';

/// Lightweight local diagnostic logger for MacroLab that redacts sensitive
/// tokens (API keys, bearer headers, query keys) before emitting logs via
/// [debugPrint].
abstract final class AppLogger {
  static void Function(String line)? _sinkOverride;

  /// Replaces the output sink in unit tests to assert logged & redacted output.
  @visibleForTesting
  static void setTestSink(void Function(String line)? sink) {
    _sinkOverride = sink;
  }

  /// Strips API keys, bearer tokens, and `key=` query values from [input].
  static String redact(String input) {
    String sanitized = input;
    sanitized = sanitized.replaceAll(
      RegExp(r'AIza[0-9A-Za-z\-_]{10,}'),
      '[REDACTED_API_KEY]',
    );
    sanitized = sanitized.replaceAll(
      RegExp(
        r'(x-goog-api-key|authorization|api[_-]?key)\s*[:=]\s*[^\s,;}\]]+',
        caseSensitive: false,
      ),
      r'$1=[REDACTED]',
    );
    sanitized = sanitized.replaceAll(
      RegExp(r'Bearer\s+[A-Za-z0-9\-._~+/]+=*', caseSensitive: false),
      'Bearer [REDACTED]',
    );
    return sanitized;
  }

  /// Logs a recoverable warning with context [scope].
  static void warning(
    String scope,
    String message, {
    Object? error,
  }) {
    final String errPart = error != null ? ' | error: $error' : '';
    _emit(redact('[MacroLab][WARN][$scope] $message$errPart'));
  }

  /// Logs a caught exception [error] and optional [stackTrace] under [scope].
  static void error(
    String scope,
    Object error, [
    StackTrace? stackTrace,
    String? message,
  ]) {
    final String msgPart =
        message != null && message.isNotEmpty ? '$message — ' : '';
    final String firstFrame = _firstStackFrame(stackTrace);
    final String framePart = firstFrame.isNotEmpty ? ' ($firstFrame)' : '';
    _emit(redact('[MacroLab][ERROR][$scope] $msgPart$error$framePart'));
  }

  static String _firstStackFrame(StackTrace? stackTrace) {
    if (stackTrace == null) {
      return '';
    }
    final List<String> lines = stackTrace
        .toString()
        .split('\n')
        .map((String l) => l.trim())
        .where((String l) => l.isNotEmpty)
        .toList();
    return lines.isNotEmpty ? lines.first : '';
  }

  static void _emit(String line) {
    final void Function(String)? override = _sinkOverride;
    if (override != null) {
      override(line);
      return;
    }
    debugPrint(line);
  }
}
