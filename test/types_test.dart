import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  group('Types', () {
    group('Level', () {
      test('should have correct string values', () {
        expect(Level.debug.value, 'debug');
        expect(Level.info.value, 'info');
        expect(Level.warning.value, 'warning');
        expect(Level.error.value, 'error');
        expect(Level.fatal.value, 'fatal');
      });
    });

    group('User', () {
      test('should serialize to JSON with all fields', () {
        final user = User(
          id: '123',
          email: 'test@example.com',
          username: 'testuser',
          extra: {
            'subscription': 'premium',
            'account_age': 365,
          },
        );

        final json = user.toJson();

        expect(json['id'], '123');
        expect(json['email'], 'test@example.com');
        expect(json['username'], 'testuser');
        expect(json['subscription'], 'premium');
        expect(json['account_age'], 365);
      });

      test('should serialize to JSON with only id', () {
        final user = User(id: '123');

        final json = user.toJson();

        expect(json['id'], '123');
        expect(json.containsKey('email'), false);
        expect(json.containsKey('username'), false);
      });

      test('should handle null extra', () {
        final user = User(id: '123', email: 'test@example.com');

        final json = user.toJson();

        expect(json['id'], '123');
        expect(json['email'], 'test@example.com');
      });
    });

    group('Breadcrumb', () {
      test('should serialize to JSON', () {
        final timestamp = DateTime.now();
        final breadcrumb = Breadcrumb(
          category: 'navigation',
          message: 'User clicked button',
          level: Level.info,
          timestamp: timestamp,
          data: {
            'button_id': 'submit',
            'screen': 'checkout',
          },
        );

        final json = breadcrumb.toJson();

        expect(json['category'], 'navigation');
        expect(json['message'], 'User clicked button');
        expect(json['level'], 'info');
        expect(json['timestamp'], timestamp.toUtc().toIso8601String());
        expect(json['data']['button_id'], 'submit');
        expect(json['data']['screen'], 'checkout');
      });

      test('should auto-generate timestamp if not provided', () {
        final before = DateTime.now();
        final breadcrumb = Breadcrumb(
          category: 'test',
          message: 'Test',
        );
        final after = DateTime.now();

        expect(
          breadcrumb.timestamp.isAfter(before.subtract(Duration(seconds: 1))),
          true,
        );
        expect(
          breadcrumb.timestamp.isBefore(after.add(Duration(seconds: 1))),
          true,
        );
      });

      test('should omit data if not provided', () {
        final breadcrumb = Breadcrumb(
          category: 'test',
          message: 'Test',
        );

        final json = breadcrumb.toJson();

        expect(json.containsKey('data'), false);
      });
    });

    group('RequestInfo', () {
      test('should serialize to JSON with all fields', () {
        final request = RequestInfo(
          url: 'https://api.example.com/users',
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer token',
          },
          queryParams: {
            'page': 1,
            'limit': 10,
          },
          body: {'name': 'John Doe'},
        );

        final json = request.toJson();

        expect(json['url'], 'https://api.example.com/users');
        expect(json['method'], 'POST');
        expect(json['headers']['Content-Type'], 'application/json');
        expect(json['query_params']['page'], 1);
        expect(json['body']['name'], 'John Doe');
      });

      test('should omit optional fields', () {
        final request = RequestInfo(
          url: 'https://api.example.com/users',
          method: 'GET',
        );

        final json = request.toJson();

        expect(json['url'], 'https://api.example.com/users');
        expect(json['method'], 'GET');
        expect(json.containsKey('headers'), false);
        expect(json.containsKey('query_params'), false);
        expect(json.containsKey('body'), false);
      });
    });

    group('ErrorEvent', () {
      test('should serialize to JSON with all fields', () {
        final timestamp = DateTime.now();
        final event = ErrorEvent(
          message: 'Test error',
          level: Level.error,
          stackTrace: 'Stack trace here',
          context: {
            'exception_class': 'Exception',
            'frames': [],
          },
          extraContext: {
            'user_id': '123',
            'action': 'checkout',
          },
          timestamp: timestamp,
          environment: 'production',
          serverName: 'web-01',
          release: 'v1.0.0',
        );

        final json = event.toJson();

        expect(json['message'], 'Test error');
        expect(json['level'], 'error');
        expect(json['stack_trace'], 'Stack trace here');
        expect(json['context']['exception_class'], 'Exception');
        expect(json['extra_context']['user_id'], '123');
        expect(json['timestamp'], timestamp.toUtc().toIso8601String());
        expect(json['environment'], 'production');
        expect(json['server_name'], 'web-01');
        expect(json['release'], 'v1.0.0');
      });

      test('should omit empty extra_context', () {
        final event = ErrorEvent(
          message: 'Test error',
          level: Level.error,
          stackTrace: 'Stack trace',
          context: {},
        );

        final json = event.toJson();

        expect(json.containsKey('extra_context'), false);
      });

      test('should omit optional fields', () {
        final event = ErrorEvent(
          message: 'Test error',
          level: Level.error,
          stackTrace: 'Stack trace',
          context: {},
        );

        final json = event.toJson();

        expect(json.containsKey('environment'), false);
        expect(json.containsKey('server_name'), false);
        expect(json.containsKey('release'), false);
      });

      test('should auto-generate timestamp if not provided', () {
        final before = DateTime.now();
        final event = ErrorEvent(
          message: 'Test',
          level: Level.error,
          stackTrace: 'trace',
          context: {},
        );
        final after = DateTime.now();

        expect(
          event.timestamp.isAfter(before.subtract(Duration(seconds: 1))),
          true,
        );
        expect(
          event.timestamp.isBefore(after.add(Duration(seconds: 1))),
          true,
        );
      });
    });

    group('IngestResponse', () {
      test('should parse from JSON', () {
        final json = {
          'event_id': 'evt_123456',
          'message': 'Event received',
        };

        final response = IngestResponse.fromJson(json);

        expect(response.eventId, 'evt_123456');
        expect(response.message, 'Event received');
      });
    });

    group('ErrorResponse', () {
      test('should parse from JSON with message', () {
        final json = {
          'error': 'invalid_request',
          'message': 'Invalid API key',
        };

        final response = ErrorResponse.fromJson(json);

        expect(response.error, 'invalid_request');
        expect(response.message, 'Invalid API key');
      });

      test('should parse from JSON without message', () {
        final json = {
          'error': 'server_error',
        };

        final response = ErrorResponse.fromJson(json);

        expect(response.error, 'server_error');
        expect(response.message, null);
      });
    });

    group('StackFrame', () {
      test('should serialize to JSON', () {
        final frame = StackFrame(
          file: '/path/to/file.dart',
          line: 42,
          function: 'testFunction',
          className: 'TestClass',
          type: '.',
        );

        final json = frame.toJson();

        expect(json['file'], '/path/to/file.dart');
        expect(json['line'], 42);
        expect(json['function'], 'testFunction');
        expect(json['class'], 'TestClass');
        expect(json['type'], '.');
      });

      test('should handle null file', () {
        final frame = StackFrame(
          line: 42,
        );

        final json = frame.toJson();

        expect(json['file'], 'unknown');
        expect(json['line'], 42);
      });
    });

    group('EnhancedStackFrame', () {
      test('should serialize to JSON with code snippet', () {
        final frame = EnhancedStackFrame(
          file: '/path/to/file.dart',
          line: 42,
          function: 'testFunction',
          codeSnippet: {
            40: 'line 40',
            41: 'line 41',
            42: 'line 42',
            43: 'line 43',
            44: 'line 44',
          },
          isVendor: false,
          isApplication: true,
        );

        final json = frame.toJson();

        expect(json['file'], '/path/to/file.dart');
        expect(json['line'], 42);
        expect(json['function'], 'testFunction');
        expect(json['code_snippet']['42'], 'line 42');
        expect(json['is_vendor'], false);
        expect(json['is_application'], true);
      });

      test('should omit empty code snippet', () {
        final frame = EnhancedStackFrame(
          file: '/path/to/file.dart',
          line: 42,
          codeSnippet: {},
          isVendor: false,
          isApplication: true,
        );

        final json = frame.toJson();

        expect(json.containsKey('code_snippet'), false);
      });
    });
  });
}
