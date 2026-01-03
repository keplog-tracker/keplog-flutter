/// Core types for Keplog Flutter SDK

/// Error severity level
enum Level {
  debug('debug'),
  info('info'),
  warning('warning'),
  error('error'),
  fatal('fatal');

  const Level(this.value);
  final String value;
}

/// Configuration for Keplog client
class KeplogConfig {
  /// Ingest Key for authentication
  final String ingestKey;

  /// Base URL for Keplog API
  final String baseUrl;

  /// Environment name (e.g., 'production', 'staging')
  final String? environment;

  /// Application release version
  final String? release;

  /// Server/host name
  final String? serverName;

  /// Maximum number of breadcrumbs to keep
  final int maxBreadcrumbs;

  /// Whether SDK is enabled
  final bool enabled;

  /// Enable debug logging
  final bool debug;

  /// HTTP request timeout in milliseconds
  /// Default: 5000ms (5 seconds)
  /// Maximum recommended: 10000ms (10 seconds)
  ///
  /// This prevents slow network requests from blocking your app.
  /// If the Keplog server is unreachable, the request will timeout
  /// and fail silently without affecting your app's performance.
  final int timeout;

  /// Callback to modify or filter events before sending
  final BeforeSendCallback? beforeSend;

  /// Automatically capture Flutter errors
  final bool autoHandleFlutterErrors;

  const KeplogConfig({
    required this.ingestKey,
    this.baseUrl = 'http://localhost:8080',
    this.environment,
    this.release,
    this.serverName,
    this.maxBreadcrumbs = 100,
    this.enabled = true,
    this.debug = false,
    this.timeout = 5000,
    this.beforeSend,
    this.autoHandleFlutterErrors = true,
  }) : assert(timeout > 0 && timeout <= 10000,
            'Timeout must be between 1ms and 10000ms (10 seconds). '
            'Longer timeouts may block your app if the server is unreachable.');
}

/// Callback to modify events before sending
typedef BeforeSendCallback = ErrorEvent? Function(ErrorEvent event);

/// User information
class User {
  final String? id;
  final String? email;
  final String? username;
  final Map<String, dynamic>? extra;

  const User({
    this.id,
    this.email,
    this.username,
    this.extra,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (id != null) json['id'] = id;
    if (email != null) json['email'] = email;
    if (username != null) json['username'] = username;
    if (extra != null) json.addAll(extra!);
    return json;
  }
}

/// Breadcrumb for tracking user actions
class Breadcrumb {
  final String category;
  final String message;
  final Level level;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  Breadcrumb({
    required this.category,
    required this.message,
    this.level = Level.info,
    DateTime? timestamp,
    this.data,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'message': message,
      'level': level.value,
      'timestamp': timestamp.toUtc().toIso8601String(),
      if (data != null) 'data': data,
    };
  }
}

/// Stack frame information
class StackFrame {
  final String? file;
  final int line;
  final String? function;
  final String? className;
  final String? type;

  const StackFrame({
    this.file,
    required this.line,
    this.function,
    this.className,
    this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'file': file ?? 'unknown',
      'line': line,
      'function': function,
      'class': className,
      'type': type,
    };
  }
}

/// Enhanced stack frame with code snippets
class EnhancedStackFrame {
  final String? file;
  final int line;
  final String? function;
  final String? className;
  final String? type;
  final Map<int, String> codeSnippet;
  final bool isVendor;
  final bool isApplication;

  const EnhancedStackFrame({
    this.file,
    required this.line,
    this.function,
    this.className,
    this.type,
    this.codeSnippet = const {},
    required this.isVendor,
    required this.isApplication,
  });

  Map<String, dynamic> toJson() {
    return {
      'file': file ?? 'unknown',
      'line': line,
      'function': function,
      'class': className,
      'type': type,
      if (codeSnippet.isNotEmpty)
        'code_snippet': codeSnippet.map(
          (key, value) => MapEntry(key.toString(), value),
        ),
      'is_vendor': isVendor,
      'is_application': isApplication,
    };
  }
}

/// Error event payload
class ErrorEvent {
  final String message;
  final Level level;
  final String stackTrace;
  final Map<String, dynamic> context;
  final Map<String, dynamic>? extraContext;
  final DateTime timestamp;
  final String? environment;
  final String? serverName;
  final String? release;

  ErrorEvent({
    required this.message,
    required this.level,
    required this.stackTrace,
    required this.context,
    this.extraContext,
    DateTime? timestamp,
    this.environment,
    this.serverName,
    this.release,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'message': message,
      'level': level.value,
      'stack_trace': stackTrace,
      'context': context,
      'timestamp': timestamp.toUtc().toIso8601String(),
    };

    if (extraContext != null && extraContext!.isNotEmpty) {
      json['extra_context'] = extraContext;
    }

    if (environment != null) json['environment'] = environment;
    if (serverName != null) json['server_name'] = serverName;
    if (release != null) json['release'] = release;

    return json;
  }
}

/// HTTP request information
class RequestInfo {
  final String url;
  final String method;
  final Map<String, String>? headers;
  final Map<String, dynamic>? queryParams;
  final dynamic body;

  const RequestInfo({
    required this.url,
    required this.method,
    this.headers,
    this.queryParams,
    this.body,
  });

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'method': method,
      if (headers != null) 'headers': headers,
      if (queryParams != null) 'query_params': queryParams,
      if (body != null) 'body': body,
    };
  }
}

/// Transport configuration
class TransportConfig {
  final String baseUrl;
  final String ingestKey;
  final int timeout;
  final bool debug;

  const TransportConfig({
    required this.baseUrl,
    required this.ingestKey,
    required this.timeout,
    this.debug = false,
  });
}

/// Response from ingest endpoint
class IngestResponse {
  final String eventId;
  final String message;

  const IngestResponse({
    required this.eventId,
    required this.message,
  });

  factory IngestResponse.fromJson(Map<String, dynamic> json) {
    return IngestResponse(
      eventId: json['event_id'] as String,
      message: json['message'] as String,
    );
  }
}

/// Error response
class ErrorResponse {
  final String error;
  final String? message;

  const ErrorResponse({
    required this.error,
    this.message,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    return ErrorResponse(
      error: json['error'] as String,
      message: json['message'] as String?,
    );
  }
}
