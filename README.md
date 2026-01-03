# Keplog Flutter SDK

Official Keplog SDK for Flutter - Error tracking and monitoring for Flutter applications.

[![pub package](https://img.shields.io/pub/v/keplog_flutter.svg)](https://pub.dev/packages/keplog_flutter)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Features

- **✨ Automatic Error Capture**: Captures ALL errors automatically - NO try-catch needed!
  - Flutter framework errors
  - Uncaught async errors
  - Widget build errors
  - Platform/isolate errors
- **Enhanced Stack Frames**: Includes code snippets and vendor detection in stack traces
- **Breadcrumbs**: Track user actions leading up to errors
- **Context Management**: Add custom context to all errors
- **User Tracking**: Associate errors with specific users
- **Flexible Configuration**: Customize behavior with extensive options
- **BeforeSend Hook**: Filter or modify events before sending
- **Zero Dependencies**: Minimal dependencies for small bundle size

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  keplog_flutter: ^1.0.0
```

Run:

```bash
flutter pub get
```

## Quick Start

### Automatic Error Capture (Recommended)

**All errors are captured automatically - no try-catch needed!**

```dart
import 'package:flutter/material.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  // Initialize Keplog
  final keplog = KeplogClient(
    config: KeplogConfig(
      ingestKey: 'kep_ingest_your-ingest-key',
      environment: 'production',
      autoHandleFlutterErrors: true, // ✅ Enabled by default
    ),
  );

  // Run app - all errors captured automatically!
  runKeplogApp(
    keplog: keplog,
    app: MyApp(),
  );
}

// NO try-catch needed! This error is captured automatically:
void riskyOperation() {
  throw Exception('This is captured automatically!');
}
```

### Manual Capture (For Custom Context)

```dart
// Use manual capture when you need custom business context
try {
  await processPayment(orderId);
} catch (error, stackTrace) {
  await keplog.captureError(
    error,
    stackTrace: stackTrace,
    context: {
      'order_id': orderId,
      'amount': 99.99,
    },
  );
}
```

### Flutter App Integration

```dart
import 'package:flutter/material.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  final keplog = KeplogClient(
    config: KeplogConfig(
      ingestKey: 'kep_ingest_your-ingest-key',
      environment: 'production',
      autoHandleFlutterErrors: true,
    ),
  );

  runKeplogApp(
    keplog: keplog,
    app: MyApp(),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      home: HomePage(),
    );
  }
}
```

## Configuration

### KeplogConfig Options

```dart
KeplogConfig(
  apiKey: 'kep_your-api-key',        // Required: Your Keplog API key
  baseUrl: 'http://localhost:8080',  // Optional: API base URL
  environment: 'production',          // Optional: Environment name
  release: 'v1.0.0',                 // Optional: App version
  serverName: 'flutter-app',         // Optional: Server/host name
  maxBreadcrumbs: 100,               // Optional: Max breadcrumbs to keep
  enabled: true,                     // Optional: Enable/disable SDK
  debug: false,                      // Optional: Enable debug logging
  timeout: 5000,                     // Optional: HTTP timeout (ms)
  beforeSend: (event) => event,      // Optional: Event filter/modifier
  autoHandleFlutterErrors: true,     // Optional: Auto-capture Flutter errors
)
```

## Usage Examples

### Setting User Context

```dart
keplog.setUser(User(
  id: '123',
  email: 'user@example.com',
  username: 'john_doe',
  extra: {
    'subscription': 'premium',
    'account_age': 365,
  },
));
```

### Adding Custom Context

```dart
// Set single context
keplog.setContext('app_version', '1.0.0');

// Set multiple contexts
keplog.setContexts({
  'feature_flags': {
    'new_ui': true,
    'beta_features': false,
  },
  'device_info': {
    'model': 'iPhone 15',
    'os_version': 'iOS 17.2',
  },
});

// Get context
final version = keplog.getContext('app_version');

// Remove context
keplog.removeContext('app_version');

// Clear all context
keplog.clearContext();
```

### Adding Breadcrumbs

```dart
keplog.addBreadcrumb(Breadcrumb(
  category: 'navigation',
  message: 'User opened settings',
  level: Level.info,
  data: {
    'screen': 'settings',
    'timestamp': DateTime.now().toIso8601String(),
  },
));

keplog.addBreadcrumb(Breadcrumb(
  category: 'user_action',
  message: 'User clicked save button',
  level: Level.info,
));
```

### Capturing Errors

```dart
// Capture exception with context
try {
  await fetchData();
} catch (error, stackTrace) {
  await keplog.captureError(
    error,
    stackTrace: stackTrace,
    level: Level.error,
    context: {
      'endpoint': 'https://api.example.com/data',
      'user_id': '123',
    },
  );
}

// Capture exception (alias)
await keplog.captureException(exception, stackTrace: stackTrace);
```

### Capturing Messages

```dart
// Info message
await keplog.captureMessage(
  'User completed checkout',
  level: Level.info,
  context: {
    'order_id': '12345',
    'amount': 99.99,
  },
);

// Warning message
await keplog.captureMessage(
  'API response time is high',
  level: Level.warning,
  context: {
    'response_time_ms': 3500,
  },
);
```

### Advanced Context

```dart
await keplog.captureError(
  error,
  stackTrace: stackTrace,
  context: {
    // HTTP request information
    'request': {
      'url': 'https://api.example.com/checkout',
      'method': 'POST',
      'headers': {'Content-Type': 'application/json'},
    },

    // User information
    'user': {
      'id': '456',
      'email': 'user@example.com',
    },

    // Database queries
    'queries': [
      {
        'sql': 'SELECT * FROM users WHERE id = ?',
        'bindings': ['456'],
        'time': 12.5,
      },
    ],

    // Custom context
    'order_id': '789',
    'cart_total': 99.99,
  },
);
```

### BeforeSend Hook

```dart
final keplog = KeplogClient(
  config: KeplogConfig(
    apiKey: 'kep_your-api-key',
    beforeSend: (event) {
      // Filter out debug events in production
      if (event.level == Level.debug) {
        return null; // Drop event
      }

      // Modify event
      final modifiedContext = Map<String, dynamic>.from(event.context);
      modifiedContext['processed_at'] = DateTime.now().toIso8601String();

      return ErrorEvent(
        message: event.message,
        level: event.level,
        stackTrace: event.stackTrace,
        context: modifiedContext,
        extraContext: event.extraContext,
        timestamp: event.timestamp,
        environment: event.environment,
        serverName: event.serverName,
        release: event.release,
      );
    },
  ),
);
```

### Managing SDK State

```dart
// Disable SDK temporarily
keplog.setEnabled(false);

// Enable SDK
keplog.setEnabled(true);

// Check if enabled
if (keplog.isEnabled) {
  // Send error
}

// Clear all scope data
keplog.clearScope();

// Close and cleanup
keplog.close();
```

## Reserved Context Keys

The following context keys are managed by the SDK and cannot be set manually:

- `exception_class` - Automatically extracted from errors
- `frames` - Enhanced stack frames with code snippets
- `queries` - Database queries (can be set in `captureError` context)
- `request` - HTTP request data (can be set in `captureError` context)
- `breadcrumbs` - Managed via `addBreadcrumb()`

To get the list programmatically:

```dart
final reservedKeys = KeplogClient.getReservedKeys();
```

## Enhanced Stack Frames

The SDK automatically enhances stack frames with:

- **Code Snippets**: 3 lines before and after error line
- **Vendor Detection**: Marks frames from packages vs application code
- **Complete Metadata**: File, line, function, class information

Example enhanced frame:

```json
{
  "file": "/path/to/app.dart",
  "line": 42,
  "function": "processOrder",
  "class": "OrderController",
  "type": ".",
  "code_snippet": {
    "39": "  final order = await fetchOrder(id);",
    "40": "  ",
    "41": "  // Process payment",
    "42": "  final result = await paymentService.charge(amount);",
    "43": "  ",
    "44": "  return result;",
    "45": "}"
  },
  "is_vendor": false,
  "is_application": true
}
```

## Error Levels

Available error levels:

- `Level.debug` - Debug information
- `Level.info` - Informational messages
- `Level.warning` - Warning messages
- `Level.error` - Error messages (default)
- `Level.fatal` - Fatal errors

## Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ macOS
- ✅ Windows
- ✅ Linux

## Best Practices

1. **Initialize Early**: Initialize Keplog as early as possible in your app
2. **Use Breadcrumbs**: Add breadcrumbs to track user journey
3. **Set User Context**: Associate errors with users for better debugging
4. **Add Custom Context**: Include relevant app state in errors
5. **Use Levels Appropriately**: Use correct severity levels
6. **Filter Sensitive Data**: Use `beforeSend` to remove sensitive information
7. **Clean Up**: Call `close()` when shutting down

## Examples

See the [example](example/) directory for complete examples:

- [basic_example.dart](example/basic_example.dart) - Basic usage
- [flutter_app_example.dart](example/flutter_app_example.dart) - Flutter app integration
- [advanced_example.dart](example/advanced_example.dart) - Advanced features

## API Reference

### KeplogClient

Main SDK client class.

#### Methods

- `captureError(error, {stackTrace, level, context})` - Capture an error
- `captureException(exception, {stackTrace, context})` - Capture an exception (alias)
- `captureMessage(message, {level, context})` - Capture a message
- `addBreadcrumb(breadcrumb)` - Add a breadcrumb
- `setUser(user)` - Set user information
- `clearUser()` - Clear user information
- `setContext(key, value)` - Set context value
- `setContexts(contexts)` - Set multiple context values
- `getContext(key)` - Get context value
- `removeContext(key)` - Remove context value
- `clearContext()` - Clear all context
- `clearScope()` - Clear all scope data
- `setEnabled(enabled)` - Enable/disable SDK
- `close()` - Close and cleanup

#### Static Methods

- `getReservedKeys()` - Get list of reserved context keys

## Troubleshooting

### Errors Not Being Captured

1. Check that SDK is enabled: `keplog.isEnabled`
2. Verify API key is correct
3. Enable debug mode: `debug: true` in config
4. Check network connectivity

### Missing Stack Frames

- Ensure you're passing the `stackTrace` parameter
- Check that source files are accessible

### Context Not Showing

- Verify you're not using reserved keys
- Check that context is set before capturing error

## License

MIT License - see [LICENSE](LICENSE) file for details

## Support

- Documentation: https://keplog.io/docs
- Issues: https://github.com/keplog/keplog/issues
- Email: support@keplog.io

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting PRs.
