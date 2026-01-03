import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

/// Final live demo with correct endpoint - sends real errors to Keplog.io
void main() {
  test('Send live errors to Keplog.io', () async {
    print('🚀 Sending errors to Keplog.io...\n');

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

    keplog.setUser(User(
      id: 'demo_user_123',
      email: 'demo@keplog.io',
      username: 'demo_user',
      extra: {'subscription': 'premium', 'region': 'asia'},
    ));

    keplog.setContexts({
      'app_version': '1.0.0',
      'platform': 'flutter',
      'demo_session': DateTime.now().toIso8601String(),
    });

    await Future.delayed(Duration(milliseconds: 500));

    print('📤 Demo 1: Simple Exception');
    await demo1(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📤 Demo 2: Class Method Error (Calculator.divide)');
    await demo2(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📤 Demo 3: Payment Error with Context');
    await demo3(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📤 Demo 4: Error with Breadcrumbs Trail');
    await demo4(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📤 Demo 5: Warning Message');
    await demo5(keplog);
    await Future.delayed(Duration(seconds: 1));

    print('\n📤 Demo 6: Deep Stack Trace');
    await demo6(keplog);
    await Future.delayed(Duration(seconds: 2));

    print('\n✅ Complete! Check https://keplog.io dashboard');
    print('\n📊 Expected 6 events with:');
    print('   • File paths & line numbers');
    print('   • Function & class names');
    print('   • Code snippets');
    print('   • User context & custom fields');
    print('   • Breadcrumbs trail');
    print('   • Stack traces\n');

    keplog.close();
  });
}

Future<void> demo1(KeplogClient keplog) async {
  try {
    throwError();
  } catch (e, stackTrace) {
    final eventId = await keplog.captureError(e, stackTrace: stackTrace);
    print('   ✓ Event ID: $eventId');
  }
}

void throwError() {
  throw Exception('Test error from throwError function');
}

Future<void> demo2(KeplogClient keplog) async {
  try {
    Calculator().divide(100, 0);
  } catch (e, stackTrace) {
    final eventId = await keplog.captureError(e, stackTrace: stackTrace);
    print('   ✓ Event ID: $eventId');
  }
}

class Calculator {
  double divide(int a, int b) {
    if (b == 0) throw ArgumentError('Cannot divide $a by zero');
    return a / b;
  }
}

Future<void> demo3(KeplogClient keplog) async {
  try {
    processPayment('visa_1234', 99.99);
  } catch (e, stackTrace) {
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

void processPayment(String card, double amount) {
  throw StateError('Payment gateway timeout');
}

Future<void> demo4(KeplogClient keplog) async {
  keplog.addBreadcrumb(Breadcrumb(
    category: 'navigation',
    message: 'User navigated to profile',
    level: Level.info,
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'user.action',
    message: 'Clicked edit button',
    data: {'button_id': 'edit_profile'},
  ));

  keplog.addBreadcrumb(Breadcrumb(
    category: 'http',
    message: 'GET /api/users/123',
    data: {'method': 'GET', 'url': '/api/users/123'},
  ));

  try {
    updateProfile({'name': ''});
  } catch (e, stackTrace) {
    final eventId = await keplog.captureError(e, stackTrace: stackTrace);
    print('   ✓ Event ID: $eventId (with 3 breadcrumbs)');
  }
}

void updateProfile(Map<String, dynamic> data) {
  if (data['name']?.isEmpty ?? true) {
    throw ArgumentError('Name cannot be empty');
  }
}

Future<void> demo5(KeplogClient keplog) async {
  final eventId = await keplog.captureMessage(
    'Deprecated API: /api/v1/users',
    level: Level.warning,
    context: {
      'endpoint': '/api/v1/users',
      'suggested': '/api/v2/users',
    },
  );
  print('   ✓ Event ID: $eventId');
}

Future<void> demo6(KeplogClient keplog) async {
  try {
    level1();
  } catch (e, stackTrace) {
    final eventId = await keplog.captureError(
      e,
      stackTrace: stackTrace,
      context: {'depth': 3},
    );
    print('   ✓ Event ID: $eventId (3 stack frames)');
  }
}

void level1() => level2();
void level2() => level3();
void level3() => throw Exception('Error from level 3!');
