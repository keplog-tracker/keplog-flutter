import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

/// Live demo test - sends real errors to Keplog.io
///
/// Run this with: flutter test test/live_demo_test.dart
void main() {
  test('Send live errors to Keplog dashboard', () async {
    print('🚀 Starting Keplog Live Demo...\n');

    // Initialize Keplog with your credentials
    final keplog = KeplogClient(
      config: KeplogConfig(
        ingestKey: 'kep_ingest_bf909ee8-ca6d-4f16-a85a-bbae2f22e496',
        baseUrl: 'https://keplog.io',
        environment: 'demo',
        release: '1.0.0',
        debug: true, // Enable debug logging to see what's being sent
        autoHandleFlutterErrors: false,
      ),
    );

    // Set user information
    keplog.setUser(User(
      id: 'demo_user_123',
      email: 'demo@keplog.io',
      username: 'demo_user',
      extra: {
        'subscription': 'premium',
        'region': 'asia',
      },
    ));

    // Set global context
    keplog.setContexts({
      'app_version': '1.0.0',
      'platform': 'flutter',
      'demo_session': DateTime.now().toIso8601String(),
    });

    await Future.delayed(Duration(milliseconds: 500));

    print('📝 Demo 1: Simple Exception with Stack Trace');
    await demo1SimpleError(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 2: Error in Class Method');
    await demo2ClassMethodError(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 3: Error with Custom Context');
    await demo3ErrorWithContext(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 4: Error with Breadcrumbs');
    await demo4ErrorWithBreadcrumbs(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 5: Warning Level Message');
    await demo5WarningMessage(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 6: Multiple Stack Frames');
    await demo6DeepStackTrace(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n✅ All demos completed! Check your Keplog dashboard at https://keplog.io');
    print('You should see 6 error events with detailed information:\n');
    print('   1. Simple exception (file: live_demo_test.dart, function: throwSimpleError)');
    print('   2. Class method error (file: live_demo_test.dart, class: Calculator, function: divide)');
    print('   3. Error with payment context (custom fields: payment_method, amount, currency)');
    print('   4. Error with breadcrumbs trail (navigation → user action → http request)');
    print('   5. Warning message about deprecated API');
    print('   6. Deep stack trace (3 levels: level1 → level2 → level3)\n');

    keplog.close();
  });
}

/// Demo 1: Simple error with automatic stack trace capture
Future<void> demo1SimpleError(KeplogClient keplog) async {
  try {
    throwSimpleError();
  } catch (e, stackTrace) {
    print('   Capturing simple exception...');
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      level: Level.error,
    );
    print('   ✓ Sent! Event ID: $eventId');
  }
}

void throwSimpleError() {
  throw Exception('This is a simple test error from throwSimpleError function');
}

/// Demo 2: Error in a class method
Future<void> demo2ClassMethodError(KeplogClient keplog) async {
  try {
    final calculator = Calculator();
    calculator.divide(100, 0);
  } catch (e, stackTrace) {
    print('   Capturing class method error...');
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      level: Level.error,
    );
    print('   ✓ Sent! Event ID: $eventId');
  }
}

class Calculator {
  double divide(int numerator, int denominator) {
    if (denominator == 0) {
      throw ArgumentError('Cannot divide $numerator by zero');
    }
    return numerator / denominator;
  }
}

/// Demo 3: Error with custom context
Future<void> demo3ErrorWithContext(KeplogClient keplog) async {
  try {
    processPayment('visa_1234', 99.99);
  } catch (e, stackTrace) {
    print('   Capturing error with custom context...');
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      level: Level.error,
      context: {
        'payment_method': 'visa',
        'amount': 99.99,
        'currency': 'USD',
        'transaction_id': 'txn_12345',
      },
    );
    print('   ✓ Sent! Event ID: $eventId');
  }
}

void processPayment(String cardToken, double amount) {
  throw StateError('Payment gateway timeout - transaction failed');
}

/// Demo 4: Error with breadcrumbs trail
Future<void> demo4ErrorWithBreadcrumbs(KeplogClient keplog) async {
  // Add breadcrumbs to track user journey
  keplog.addBreadcrumb(Breadcrumb(
    category: 'navigation',
    message: 'User navigated to profile page',
    level: Level.info,
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'user.action',
    message: 'User clicked edit profile button',
    level: Level.info,
    data: {'button_id': 'edit_profile'},
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'http',
    message: 'Fetching user data from API',
    level: Level.info,
    data: {
      'url': '/api/users/123',
      'method': 'GET',
    },
  ));

  try {
    updateUserProfile({'name': ''});
  } catch (e, stackTrace) {
    print('   Capturing error with breadcrumbs trail...');
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      level: Level.error,
    );
    print('   ✓ Sent! Event ID: $eventId (check breadcrumbs in dashboard)');
  }
}

void updateUserProfile(Map<String, dynamic> data) {
  if (data['name']?.isEmpty ?? true) {
    throw ArgumentError('User name cannot be empty');
  }
}

/// Demo 5: Warning level message
Future<void> demo5WarningMessage(KeplogClient keplog) async {
  print('   Capturing warning message...');
  final eventId = await keplog.captureMessage(
    'Deprecated API endpoint accessed: /api/v1/users (use /api/v2/users instead)',
    level: Level.warning,
    context: {
      'endpoint': '/api/v1/users',
      'suggested_endpoint': '/api/v2/users',
      'deprecation_date': '2026-06-01',
    },
  );
  print('   ✓ Sent! Event ID: $eventId');
}

/// Demo 6: Deep stack trace with multiple function calls
Future<void> demo6DeepStackTrace(KeplogClient keplog) async {
  try {
    level1Function();
  } catch (e, stackTrace) {
    print('   Capturing error with deep stack trace...');
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      level: Level.error,
      context: {
        'test_type': 'deep_stack_trace',
        'call_depth': 3,
      },
    );
    print('   ✓ Sent! Event ID: $eventId (check multiple stack frames)');
  }
}

void level1Function() {
  level2Function();
}

void level2Function() {
  level3Function();
}

void level3Function() {
  throw Exception('Error thrown from level 3 - check the stack trace!');
}
