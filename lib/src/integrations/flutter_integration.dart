import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../client.dart';
import '../types.dart';

/// Flutter-specific integration for automatic error handling
class FlutterIntegration {
  final KeplogClient client;
  FlutterExceptionHandler? _originalOnError;

  FlutterIntegration(this.client);

  /// Install automatic error handlers
  void install() {
    // Save original error handler
    _originalOnError = FlutterError.onError;

    // Set up Flutter error handler
    FlutterError.onError = (FlutterErrorDetails details) {
      // Call original handler first
      _originalOnError?.call(details);

      // Capture error with Keplog
      _handleFlutterError(details);
    };

    // Set up uncaught error handler for errors outside Flutter
    PlatformDispatcher.instance.onError = (error, stack) {
      _handleUncaughtError(error, stack);
      return true; // Return true to prevent crash
    };
  }

  /// Uninstall error handlers
  void uninstall() {
    if (_originalOnError != null) {
      FlutterError.onError = _originalOnError;
      _originalOnError = null;
    }
  }

  /// Handle Flutter framework errors
  void _handleFlutterError(FlutterErrorDetails details) {
    try {
      // ⚠️ Don't capture SDK's own errors to prevent infinite loop
      if (_isKeplogError(details.exception)) {
        if (kDebugMode) {
          print('[Keplog] Skipping SDK internal error to prevent recursion');
        }
        return;
      }

      final context = <String, dynamic>{
        'flutter_error': true,
        'context': details.context?.toString(),
        'library': details.library,
        'information_collector':
            details.informationCollector?.call().toString(),
      };

      // Remove null values
      context.removeWhere((key, value) => value == null);

      client.captureError(
        details.exception,
        stackTrace: details.stack,
        level: Level.error,
        context: context,
      );
    } catch (e) {
      if (kDebugMode) {
        print('[Keplog] Failed to capture Flutter error: $e');
      }
    }
  }

  /// Check if error is from Keplog SDK itself
  bool _isKeplogError(dynamic exception) {
    if (exception == null) return false;

    final errorString = exception.toString();

    // Check if error comes from Keplog code
    return errorString.contains('keplog_flutter') ||
           errorString.contains('Keplog') ||
           errorString.contains('[Keplog]');
  }

  /// Handle uncaught errors
  void _handleUncaughtError(Object error, StackTrace stackTrace) {
    try {
      // ⚠️ Don't capture SDK's own errors to prevent infinite loop
      if (_isKeplogError(error)) {
        if (kDebugMode) {
          print('[Keplog] Skipping SDK internal error to prevent recursion');
        }
        return;
      }

      client.captureError(
        error,
        stackTrace: stackTrace,
        level: Level.fatal,
        context: {'uncaught': true},
      );
    } catch (e) {
      if (kDebugMode) {
        print('[Keplog] Failed to capture uncaught error: $e');
      }
    }
  }
}

/// Run app in a Keplog error zone
///
/// This is a convenience function that wraps your app in an error zone
/// and automatically captures all uncaught errors.
///
/// Example:
/// ```dart
/// void main() {
///   final keplog = KeplogClient(
///     config: KeplogConfig(apiKey: 'your-api-key'),
///   );
///
///   runKeplogApp(
///     keplog: keplog,
///     app: MyApp(),
///   );
/// }
/// ```
void runKeplogApp({
  required KeplogClient keplog,
  required Widget app,
}) {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      runApp(app);
    },
    (error, stackTrace) {
      keplog.captureError(
        error,
        stackTrace: stackTrace,
        level: Level.fatal,
        context: {'zone_error': true},
      );
    },
  );
}
