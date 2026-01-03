import 'breadcrumbs.dart';
import 'scope.dart';
import 'types.dart';
import 'utils/stack_trace.dart';

/// Serializes errors into Keplog event format
class ErrorSerializer {
  /// Reserved context keys managed by SDK
  static const List<String> reservedContextKeys = [
    'exception_class',
    'frames',
    'queries',
    'request',
    'breadcrumbs',
  ];

  /// Serialize an error into an ErrorEvent
  static ErrorEvent serialize(
    dynamic error,
    StackTrace? stackTrace,
    Level level,
    Scope scope,
    BreadcrumbManager breadcrumbs,
    Map<String, dynamic>? localContext,
    String? environment,
    String? serverName,
    String? release,
  ) {
    // Extract error message and stack trace
    final message = _extractMessage(error);
    final stackTraceStr = extractStackTrace(error, stackTrace);

    // Merge scope and local context
    final mergedContext = scope.merge(localContext);

    // Separate system context and extra context
    final systemContext = <String, dynamic>{};
    final extraContext = <String, dynamic>{};

    for (final entry in mergedContext.entries) {
      if (reservedContextKeys.contains(entry.key)) {
        systemContext[entry.key] = entry.value;
      } else {
        extraContext[entry.key] = entry.value;
      }
    }

    // Add SDK-generated context
    systemContext['exception_class'] = _getExceptionClass(error);

    // Parse enhanced stack frames
    final enhancedFrames = stackTrace != null
        ? parseEnhancedFrames(stackTrace)
        : <EnhancedStackFrame>[];

    systemContext['frames'] = enhancedFrames.map((f) => f.toJson()).toList();

    // Initialize queries if not present
    if (!systemContext.containsKey('queries')) {
      systemContext['queries'] = [];
    }

    // Add breadcrumbs if present
    final breadcrumbList = breadcrumbs.getAll();
    if (breadcrumbList.isNotEmpty) {
      systemContext['breadcrumbs'] =
          breadcrumbList.map((b) => b.toJson()).toList();
    }

    // Create error event
    return ErrorEvent(
      message: message,
      level: level,
      stackTrace: stackTraceStr,
      context: systemContext,
      extraContext: extraContext.isNotEmpty ? extraContext : null,
      environment: environment,
      serverName: serverName,
      release: release,
    );
  }

  /// Extract error message from various error types
  static String _extractMessage(dynamic error) {
    if (error == null) {
      return 'Unknown error';
    }

    if (error is Exception) {
      return error.toString().replaceFirst('Exception: ', '');
    }

    if (error is Error) {
      return error.toString();
    }

    if (error is String) {
      return error;
    }

    return error.toString();
  }

  /// Get exception class name
  static String _getExceptionClass(dynamic error) {
    if (error == null) {
      return 'UnknownError';
    }

    return error.runtimeType.toString();
  }
}
