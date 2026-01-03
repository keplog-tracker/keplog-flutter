import 'package:keplog_flutter/keplog_flutter.dart';

/// Advanced usage example with custom contexts and filtering
void main() async {
  // Initialize with advanced configuration
  final keplog = KeplogClient(
    config: KeplogConfig(
      ingestKey: 'kep_ingest_your-api-key',
      baseUrl: 'http://localhost:8080',
      environment: 'production',
      release: 'v1.2.3',
      serverName: 'flutter-app',
      maxBreadcrumbs: 50,
      debug: false,
      timeout: 10000,
      // Filter events before sending
      beforeSend: (event) {
        // Don't send debug level events in production
        if (event.level == Level.debug) {
          return null; // Return null to drop the event
        }

        // Modify event before sending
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

  // Set user with extra data
  keplog.setUser(User(
    id: '456',
    email: 'premium@example.com',
    username: 'premium_user',
    extra: {
      'subscription_tier': 'premium',
      'account_age_days': 365,
    },
  ));

  // Set multiple contexts
  keplog.setContexts({
    'device_info': {
      'model': 'iPhone 15 Pro',
      'os_version': 'iOS 17.2',
      'app_version': '1.2.3',
    },
    'feature_flags': {
      'new_checkout': true,
      'beta_ui': false,
    },
  });

  // Add breadcrumbs for user journey
  keplog.addBreadcrumb(Breadcrumb(
    category: 'navigation',
    message: 'User opened app',
    level: Level.info,
    data: {'timestamp': DateTime.now().toIso8601String()},
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'navigation',
    message: 'User viewed product catalog',
    level: Level.info,
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'user_action',
    message: 'User added item to cart',
    level: Level.info,
    data: {'product_id': '12345', 'quantity': 2},
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'navigation',
    message: 'User navigated to checkout',
    level: Level.info,
  ));

  // Simulate checkout error with full context
  try {
    await processCheckout();
  } catch (error, stackTrace) {
    await keplog.captureError(
      error,
      stackTrace: stackTrace,
      level: Level.error,
      context: {
        'request': {
          'url': 'https://api.example.com/checkout',
          'method': 'POST',
          'headers': {
            'Content-Type': 'application/json',
          },
        },
        'user': {
          'id': '456',
          'email': 'premium@example.com',
        },
        'queries': [
          {
            'sql': 'SELECT * FROM orders WHERE user_id = ?',
            'bindings': ['456'],
            'time': 12.5,
          },
          {
            'sql': 'INSERT INTO transactions (order_id, amount) VALUES (?, ?)',
            'bindings': ['789', 99.99],
            'time': 8.3,
          },
        ],
        // Custom context
        'order_id': '789',
        'cart_total': 99.99,
        'payment_method': 'credit_card',
        'shipping_address': {
          'city': 'San Francisco',
          'country': 'US',
        },
      },
    );
  }

  // Capture warning level message
  await keplog.captureMessage(
    'Payment processing is slower than expected',
    level: Level.warning,
    context: {
      'processing_time_ms': 3500,
      'threshold_ms': 2000,
    },
  );

  // Clean up when app is closing
  keplog.close();
}

Future<void> processCheckout() async {
  // Simulate async operation that fails
  await Future.delayed(Duration(seconds: 1));
  throw Exception('Payment gateway timeout');
}
