import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

/// Live demo with corrected endpoint - sends real errors to Keplog.io
void main() {
  test('Send live errors to Keplog with correct endpoint', () async {
    print('🚀 Starting Keplog Live Demo with corrected endpoint...\n');

    // Initialize Keplog with correct baseUrl
    final keplog = KeplogClient(
      config: KeplogConfig(
        ingestKey: 'kep_ingest_bf909ee8-ca6d-4f16-a85a-bbae2f22e496',
        baseUrl: 'https://keplog.io', // SDK will append /api/ingest/v1/events
        environment: 'demo',
        release: '1.0.0',
        debug: true,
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

    print('📝 Demo 1: Simple Exception with Full Details');
    await demo1SimpleError(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 2: Class Method Error');
    await demo2ClassMethodError(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 3: Error with Custom Payment Context');
    await demo3ErrorWithContext(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 4: Error with Breadcrumbs Trail');
    await demo4ErrorWithBreadcrumbs(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 5: Warning Level Message');
    await demo5WarningMessage(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📝 Demo 6: Deep Stack Trace (3 Levels)');
    await demo6DeepStackTrace(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n✅ All demos completed! Check https://keplog.io dashboard');
    print('📊 You should see 6 error events with:');
    print('   ✓ File paths and line numbers');
    print('   ✓ Function and class names');
    print('   ✓ Code snippets around errors');
    print('   ✓ User context and custom fields');
    print('   ✓ Breadcrumbs trail');
    print('   ✓ Stack traces with multiple frames\n');

    keplog.close();
  });
}

Future<void> demo1SimpleError(KeplogClient keplog) async {
  try {
    throwSimpleError();
  } catch (e, stackTrace) {
    print('   Capturing exception...');
    final eventId = await keplog.captureError(e, stackTrace: stackTrace);
    print('   ✓ Event ID: $eventId');
  }
}

void throwSimpleError() {
  throw Exception('Simple test error from throwSimpleError function');
}

Future<void> demo2ClassMethodError(KeplogClient keplog) async {
  try {
    final calculator = Calculator();
    calculator.divide(100, 0);
  } catch (e, stackTrace) {
    print('   Capturing class error...');
    final eventId = await keplog.captureError(e, stackTrace: stackTrace);
    print('   ✓ Event ID: $eventId');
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

Future<void> demo3ErrorWithContext(KeplogClient keplog) async {
  try {
    processPayment('visa_1234', 99.99);
  } catch (e, stackTrace) {
    print('   Capturing with custom context...');
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      context: {
        'payment_method': 'visa',
        'amount': 99.99,
        'currency': 'USD',
        'transaction_id': 'txn_12345',
      },
    );
    print('   ✓ Event ID: $eventId');
  }
}

void processPayment(String cardToken, double amount) {
  throw StateError('Payment gateway timeout');
}

Future<void> demo4ErrorWithBreadcrumbs(KeplogClient keplog) async {
  keplog.addBreadcrumb(Breadcrumb(
    category: 'navigation',
    message: 'User navigated to profile page',
    level: Level.info,
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'user.action',
    message: 'User clicked edit profile',
    level: Level.info,
    data: {'button_id': 'edit_profile'},
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'http',
    message: 'Fetching user data',
    level: Level.info,
    data: {'url': '/api/users/123', 'method': 'GET'},
  ));

  try {
    updateUserProfile({'name': ''});
  } catch (e, stackTrace) {
    print('   Capturing with breadcrumbs...');
    final eventId = await keplog.captureError(e, stackTrace: stackTrace);
    print('   ✓ Event ID: $eventId (with 3 breadcrumbs)');
  }
}

void updateUserProfile(Map<String, dynamic> data) {
  if (data['name']?.isEmpty ?? true) {
    throw ArgumentError('User name cannot be empty');
  }
}

Future<void> demo5WarningMessage(KeplogClient keplog) async {
  print('   Capturing warning...');
  final eventId = await keplog.captureMessage(
    'Deprecated API endpoint: /api/v1/users',
    level: Level.warning,
    context: {
      'endpoint': '/api/v1/users',
      'suggested': '/api/v2/users',
    },
  );
  print('   ✓ Event ID: $eventId');
}

Future<void> demo6DeepStackTrace(KeplogClient keplog) async {
  try {
    level1Function();
  } catch (e, stackTrace) {
    print('   Capturing deep stack...');
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      context: {'call_depth': 3},
    );
    print('   ✓ Event ID: $eventId (3 stack frames)');
  }
}

void level1Function() => level2Function();
void level2Function() => level3Function();
void level3Function() {
  throw Exception('Error from level 3!');
}
