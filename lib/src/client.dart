import 'breadcrumbs.dart';
import 'scope.dart';
import 'serializer.dart';
import 'transport.dart';
import 'types.dart';
import 'utils/environment.dart';
import 'integrations/flutter_integration.dart';

/// Main Keplog SDK client for error tracking
///
/// Example:
/// ```dart
/// final keplog = KeplogClient(
///   config: KeplogConfig(
///     ingestKey: 'kep_ingest_your-ingest-key',
///     environment: 'production',
///   ),
/// );
///
/// try {
///   riskyOperation();
/// } catch (error, stackTrace) {
///   await keplog.captureError(error, stackTrace: stackTrace);
/// }
/// ```
class KeplogClient {
  final KeplogConfig config;
  final BreadcrumbManager _breadcrumbs;
  final Scope _scope;
  final Transport _transport;
  bool _enabled;
  FlutterIntegration? _flutterIntegration;

  /// Recursion guard to prevent infinite loops
  /// If SDK throws error while capturing error, don't capture it again
  bool _isCapturing = false;

  KeplogClient({required this.config})
      : assert(config.ingestKey.isNotEmpty, 'Ingest key cannot be empty'),
        _breadcrumbs = BreadcrumbManager(config.maxBreadcrumbs),
        _scope = Scope(),
        _transport = Transport(
          TransportConfig(
            baseUrl: config.baseUrl,
            ingestKey: config.ingestKey,
            timeout: config.timeout,
            debug: config.debug,
          ),
        ),
        _enabled = config.enabled {
    if (config.debug) {
      _debugLog('Client initialized: '
          'environment=${config.environment}, '
          'serverName=${config.serverName}, '
          'release=${config.release}');
    }

    // Install automatic error handlers if enabled
    if (config.autoHandleFlutterErrors) {
      _flutterIntegration = FlutterIntegration(this);
      _flutterIntegration!.install();
    }
  }

  /// Capture an error
  ///
  /// Returns event ID if successful, null if failed
  ///
  /// Example:
  /// ```dart
  /// try {
  ///   throw Exception('Something went wrong');
  /// } catch (error, stackTrace) {
  ///   await keplog.captureError(
  ///     error,
  ///     stackTrace: stackTrace,
  ///     context: {'userId': '123'},
  ///   );
  /// }
  /// ```
  Future<String?> captureError(
    dynamic error, {
    StackTrace? stackTrace,
    Level level = Level.error,
    Map<String, dynamic>? context,
  }) async {
    if (!_enabled) {
      return null;
    }

    // ⚠️ RECURSION GUARD: Prevent infinite loop
    // If SDK is already capturing an error, don't capture again
    if (_isCapturing) {
      if (config.debug) {
        _debugLog('Recursion detected: SDK error will not be captured to prevent infinite loop');
      }
      return null;
    }

    _isCapturing = true;

    try {
      // Serialize error
      final event = ErrorSerializer.serialize(
        error,
        stackTrace,
        level,
        _scope,
        _breadcrumbs,
        context,
        config.environment,
        config.serverName,
        config.release,
      );

      // Apply beforeSend callback if provided
      ErrorEvent? finalEvent = event;
      if (config.beforeSend != null) {
        try {
          finalEvent = config.beforeSend!(event);
          if (finalEvent == null) {
            if (config.debug) {
              _debugLog('Event dropped by beforeSend callback');
            }
            return null;
          }
        } catch (e) {
          // beforeSend callback threw error - log but don't capture
          _logError('beforeSend callback threw error: $e');
          return null;
        }
      }

      // Send event
      final eventId = await _transport.send(finalEvent);

      if (eventId != null && config.debug) {
        _debugLog('Error captured successfully: $eventId');
      }

      return eventId;
    } catch (e) {
      // SDK internal error - log but don't try to capture
      _logError('Failed to capture error: $e');
      return null;
    } finally {
      // Always reset guard
      _isCapturing = false;
    }
  }

  /// Capture an exception (alias for captureError)
  Future<String?> captureException(
    dynamic exception, {
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    return captureError(
      exception,
      stackTrace: stackTrace,
      level: Level.error,
      context: context,
    );
  }

  /// Capture a message
  ///
  /// Example:
  /// ```dart
  /// await keplog.captureMessage(
  ///   'User completed checkout',
  ///   level: Level.info,
  ///   context: {'orderId': '12345'},
  /// );
  /// ```
  Future<String?> captureMessage(
    String message, {
    Level level = Level.info,
    Map<String, dynamic>? context,
  }) {
    return captureError(
      message,
      level: level,
      context: context,
    );
  }

  /// Add a breadcrumb
  ///
  /// Example:
  /// ```dart
  /// keplog.addBreadcrumb(
  ///   Breadcrumb(
  ///     category: 'navigation',
  ///     message: 'User clicked checkout button',
  ///     level: Level.info,
  ///     data: {'screen': 'cart'},
  ///   ),
  /// );
  /// ```
  void addBreadcrumb(Breadcrumb breadcrumb) {
    _breadcrumbs.add(breadcrumb);

    if (config.debug) {
      _debugLog(
        'Breadcrumb added: ${breadcrumb.category} - ${breadcrumb.message}',
      );
    }
  }

  /// Set a context value
  ///
  /// Throws [ArgumentError] if key is reserved
  void setContext(String key, dynamic value) {
    _scope.setContext(key, value);
  }

  /// Set multiple context values
  void setContexts(Map<String, dynamic> contexts) {
    _scope.setContexts(contexts);
  }

  /// Get a context value
  dynamic getContext(String key) {
    return _scope.getContext(key);
  }

  /// Remove a context value
  void removeContext(String key) {
    _scope.removeContext(key);
  }

  /// Clear all context
  void clearContext() {
    _scope.clearContext();
  }

  /// Set user information
  ///
  /// Example:
  /// ```dart
  /// keplog.setUser(User(
  ///   id: '123',
  ///   email: 'user@example.com',
  ///   username: 'john_doe',
  /// ));
  /// ```
  void setUser(User user) {
    _scope.setUser(user);

    if (config.debug) {
      _debugLog('User set: ${user.id}');
    }
  }

  /// Clear user information
  void clearUser() {
    _scope.clearUser();
  }

  /// Get current user
  User? getUser() {
    return _scope.getUser();
  }

  /// Clear all scope data (context, user, breadcrumbs)
  void clearScope() {
    _scope.clear();
    _breadcrumbs.clear();

    if (config.debug) {
      _debugLog('Scope cleared');
    }
  }

  /// Enable or disable the SDK
  void setEnabled(bool enabled) {
    _enabled = enabled;

    if (config.debug) {
      _debugLog('SDK ${enabled ? 'enabled' : 'disabled'}');
    }
  }

  /// Check if SDK is enabled
  bool get isEnabled => _enabled;

  /// Get reserved context keys
  static List<String> getReservedKeys() {
    return Scope.getReservedKeys();
  }

  /// Close the client and cleanup resources
  void close() {
    _transport.close();
    _flutterIntegration?.uninstall();

    if (config.debug) {
      _debugLog('Client closed');
    }
  }

  void _debugLog(String message) {
    if (config.debug) {
      print('[Keplog] $message');
    }
  }

  void _logError(String message) {
    print('[Keplog Error] $message');
  }
}
