import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

/// Quick test to send one error and see the correct endpoint
void main() {
  test('Send test error to Keplog - check endpoint', () async {
    print('🔍 Testing Keplog endpoint...\n');

    // Try without /api/v1 prefix - maybe the backend handles this
    final keplog = KeplogClient(
      config: KeplogConfig(
        ingestKey: 'kep_ingest_bf909ee8-ca6d-4f16-a85a-bbae2f22e496',
        baseUrl: 'https://keplog.io', // SDK will add /api/v1/ingest
        environment: 'demo',
        debug: true,
      ),
    );

    keplog.setUser(User(id: 'test_user', email: 'test@keplog.io'));

    print('📤 Sending test error...\n');

    try {
      throw Exception('Test error to check endpoint configuration');
    } catch (e, stackTrace) {
      final eventId = await keplog.captureError(
        e,
        stackTrace: stackTrace,
        context: {
          'test': 'endpoint_check',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      print('\n📊 Result: ${eventId != null ? "✅ SUCCESS! Event ID: $eventId" : "❌ FAILED - Check error above"}');
    }

    keplog.close();

    print('\n💡 If you see a 404 error, please check:');
    print('   1. Is the ingest endpoint at /api/v1/ingest?');
    print('   2. Or should it be /ingest or /v1/ingest?');
    print('   3. Is the ingest key correct and activated?');
  });
}
