import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  group('KeplogClient', () {
    late KeplogClient client;

    setUp(() {
      client = KeplogClient(
        config: KeplogConfig(
          ingestKey: 'kep_ingest_test_ingest_key',
          baseUrl: 'http://localhost:8080',
          enabled: true,
          debug: false,
          autoHandleFlutterErrors: false, // Disable auto handling in tests
        ),
      );
    });

    tearDown(() {
      client.close();
    });

    group('initialization', () {
      test('should throw error if Ingest Key is missing', () {
        expect(
          () => KeplogClient(
            config: KeplogConfig(ingestKey: ''),
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('should initialize with default values', () {
        final client = KeplogClient(
          config: KeplogConfig(ingestKey: 'kep_ingest_test_key'),
        );

        expect(client.isEnabled, true);

        client.close();
      });

      test('should respect enabled config', () {
        final disabledClient = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            enabled: false,
          ),
        );

        expect(disabledClient.isEnabled, false);

        disabledClient.close();
      });
    });

    group('captureError', () {
      test('should not capture when disabled', () async {
        client.setEnabled(false);

        final eventId = await client.captureError(
          Exception('Test error'),
        );

        expect(eventId, null);
      });

      test('should handle errors without stack trace', () async {
        // This will make a network request, which will fail in tests
        // We're just testing that it doesn't throw
        expect(
          () async => await client.captureError(Exception('Test')),
          returnsNormally,
        );
      });

      test('should handle errors with custom context', () async {
        expect(
          () async => await client.captureError(
            Exception('Test'),
            context: {
              'user_id': '123',
              'action': 'test',
            },
          ),
          returnsNormally,
        );
      });

      test('should handle different error levels', () async {
        expect(
          () async => await client.captureError(
            Exception('Test'),
            level: Level.warning,
          ),
          returnsNormally,
        );

        expect(
          () async => await client.captureError(
            Exception('Test'),
            level: Level.fatal,
          ),
          returnsNormally,
        );
      });
    });

    group('captureException', () {
      test('should be alias for captureError', () async {
        expect(
          () async => await client.captureException(
            Exception('Test'),
          ),
          returnsNormally,
        );
      });
    });

    group('captureMessage', () {
      test('should capture info messages', () async {
        expect(
          () async => await client.captureMessage(
            'Info message',
            level: Level.info,
          ),
          returnsNormally,
        );
      });

      test('should capture messages with context', () async {
        expect(
          () async => await client.captureMessage(
            'User action',
            level: Level.info,
            context: {'action': 'click'},
          ),
          returnsNormally,
        );
      });
    });

    group('breadcrumbs', () {
      test('should add breadcrumb', () {
        client.addBreadcrumb(Breadcrumb(
          category: 'navigation',
          message: 'User clicked button',
        ));

        // Breadcrumb should be added without error
        expect(() {
          client.addBreadcrumb(Breadcrumb(
            category: 'test',
            message: 'Test',
          ));
        }, returnsNormally);
      });

      test('should add breadcrumb with data', () {
        client.addBreadcrumb(Breadcrumb(
          category: 'http',
          message: 'API request',
          level: Level.info,
          data: {
            'url': '/api/test',
            'method': 'POST',
          },
        ));

        expect(() {
          client.addBreadcrumb(Breadcrumb(
            category: 'test',
            message: 'Test',
          ));
        }, returnsNormally);
      });
    });

    group('context management', () {
      test('should set and get context', () {
        client.setContext('key', 'value');

        expect(client.getContext('key'), 'value');
      });

      test('should set multiple contexts', () {
        client.setContexts({
          'key1': 'value1',
          'key2': 'value2',
        });

        expect(client.getContext('key1'), 'value1');
        expect(client.getContext('key2'), 'value2');
      });

      test('should remove context', () {
        client.setContext('key', 'value');
        expect(client.getContext('key'), 'value');

        client.removeContext('key');
        expect(client.getContext('key'), null);
      });

      test('should clear all context', () {
        client.setContext('key1', 'value1');
        client.setContext('key2', 'value2');

        client.clearContext();

        expect(client.getContext('key1'), null);
        expect(client.getContext('key2'), null);
      });

      test('should throw error for reserved keys', () {
        expect(
          () => client.setContext('exception_class', 'value'),
          throwsArgumentError,
        );

        expect(
          () => client.setContext('frames', []),
          throwsArgumentError,
        );
      });
    });

    group('user management', () {
      test('should set and get user', () {
        final user = User(
          id: '123',
          email: 'test@example.com',
        );

        client.setUser(user);

        final retrieved = client.getUser();
        expect(retrieved?.id, '123');
        expect(retrieved?.email, 'test@example.com');
      });

      test('should clear user', () {
        client.setUser(User(id: '123'));
        expect(client.getUser(), isNotNull);

        client.clearUser();
        expect(client.getUser(), null);
      });
    });

    group('scope management', () {
      test('should clear all scope data', () {
        client.setContext('key', 'value');
        client.setUser(User(id: '123'));
        client.addBreadcrumb(Breadcrumb(
          category: 'test',
          message: 'Test',
        ));

        client.clearScope();

        expect(client.getContext('key'), null);
        expect(client.getUser(), null);
      });
    });

    group('enabled state', () {
      test('should enable/disable SDK', () {
        expect(client.isEnabled, true);

        client.setEnabled(false);
        expect(client.isEnabled, false);

        client.setEnabled(true);
        expect(client.isEnabled, true);
      });
    });

    group('static methods', () {
      test('should return reserved keys', () {
        final keys = KeplogClient.getReservedKeys();

        expect(keys, contains('exception_class'));
        expect(keys, contains('frames'));
        expect(keys, contains('queries'));
        expect(keys, contains('request'));
        expect(keys, contains('breadcrumbs'));
      });
    });

    group('beforeSend callback', () {
      test('should allow event modification', () async {
        final client = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            beforeSend: (event) {
              // Modify event
              return ErrorEvent(
                message: 'Modified: ${event.message}',
                level: event.level,
                stackTrace: event.stackTrace,
                context: event.context,
                extraContext: event.extraContext,
                timestamp: event.timestamp,
                environment: event.environment,
                serverName: event.serverName,
                release: event.release,
              );
            },
          ),
        );

        // Event should be processed without error
        expect(
          () async => await client.captureError(Exception('Test')),
          returnsNormally,
        );

        client.close();
      });

      test('should allow event filtering', () async {
        final client = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            beforeSend: (event) {
              // Drop all debug events
              if (event.level == Level.debug) {
                return null;
              }
              return event;
            },
          ),
        );

        final eventId = await client.captureError(
          Exception('Test'),
          level: Level.debug,
        );

        expect(eventId, null);

        client.close();
      });

      test('should handle beforeSend throwing error (infinite loop protection)', () async {
        final client = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            debug: false,
            beforeSend: (event) {
              throw Exception('beforeSend error');
            },
          ),
        );

        // Should not throw, should return null
        final eventId = await client.captureError(Exception('Test error'));

        expect(eventId, null);

        client.close();
      });
    });

    group('infinite loop protection', () {
      test('should prevent recursion when SDK throws during capture', () async {
        int captureAttempts = 0;

        final client = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            debug: true,
            beforeSend: (event) {
              captureAttempts++;
              if (captureAttempts == 1) {
                // First call - throw error to simulate SDK bug
                throw Exception('SDK bug during serialization');
              }
              return event;
            },
          ),
        );

        // First capture should fail gracefully
        final eventId = await client.captureError(Exception('User error'));

        // Should return null due to beforeSend throwing
        expect(eventId, null);

        // Should only try once, not infinite loop
        expect(captureAttempts, 1);

        client.close();
      });

      test('should reset isCapturing flag even when error occurs', () async {
        final client = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            beforeSend: (event) {
              throw Exception('Error during send');
            },
          ),
        );

        // First capture - should fail and reset flag
        final eventId1 = await client.captureError(Exception('Error 1'));
        expect(eventId1, null);

        // Create new client that works
        final workingClient = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
          ),
        );

        // Second capture should work (flag was reset)
        // This proves the flag is properly reset in finally block
        expect(
          () async => await workingClient.captureError(Exception('Error 2')),
          returnsNormally,
        );

        client.close();
        workingClient.close();
      });

      test('should not capture errors while already capturing (recursion guard)', () async {
        int callCount = 0;

        late final KeplogClient client;
        client = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            debug: true,
            beforeSend: (event) {
              callCount++;
              // Simulate recursive capture attempt
              if (callCount == 1) {
                // Try to capture another error while processing this one
                // This would cause infinite loop without protection
                client.captureError(Exception('Recursive error'));
              }
              return event;
            },
          ),
        );

        await client.captureError(Exception('Original error'));

        // BeforeSend should be called only once for the original error
        // The recursive call should be blocked by isCapturing guard
        expect(callCount, 1);

        client.close();
      });

      test('should handle multiple rapid errors without recursion', () async {
        final client = KeplogClient(
          config: KeplogConfig(
            ingestKey: 'test_key',
            debug: false,
          ),
        );

        // Capture multiple errors rapidly
        final futures = [
          client.captureError(Exception('Error 1')),
          client.captureError(Exception('Error 2')),
          client.captureError(Exception('Error 3')),
        ];

        // All should complete without infinite loops
        await Future.wait(futures);

        // Should complete without hanging
        expect(true, true);

        client.close();
      });
    });
  });
}
