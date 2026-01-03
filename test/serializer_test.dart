import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  group('ErrorSerializer', () {
    late BreadcrumbManager breadcrumbs;
    late Scope scope;

    setUp(() {
      breadcrumbs = BreadcrumbManager(100);
      scope = Scope();
    });

    group('serialize', () {
      test('should serialize basic error', () {
        final error = Exception('Test error');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          'production',
          'test-server',
          'v1.0.0',
        );

        expect(event.message, contains('Test error'));
        expect(event.level, Level.error);
        expect(event.stackTrace, isNotEmpty);
        expect(event.environment, 'production');
        expect(event.serverName, 'test-server');
        expect(event.release, 'v1.0.0');
      });

      test('should include exception class in context', () {
        final error = StateError('Invalid state');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        expect(event.context['exception_class'], 'StateError');
      });

      test('should include enhanced frames in context', () {
        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        expect(event.context['frames'], isList);
        expect(event.context['frames'], isNotEmpty);
      });

      test('should initialize empty queries array', () {
        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        expect(event.context['queries'], []);
      });

      test('should separate system and user context', () {
        scope.setContext('custom_key', 'custom_value');
        scope.setContext('order_id', 12345);

        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        // System context should have SDK-generated fields
        expect(event.context['exception_class'], isNotNull);
        expect(event.context['frames'], isNotNull);
        expect(event.context['queries'], isNotNull);

        // User context should be in extra_context
        expect(event.extraContext?['custom_key'], 'custom_value');
        expect(event.extraContext?['order_id'], 12345);
      });

      test('should omit extra_context if empty', () {
        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        expect(event.extraContext, null);
      });

      test('should include breadcrumbs if present', () {
        breadcrumbs.add(Breadcrumb(
          category: 'navigation',
          message: 'User clicked button',
        ));

        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        expect(event.context['breadcrumbs'], isList);
        expect(event.context['breadcrumbs'], hasLength(1));
      });

      test('should merge local context', () {
        scope.setContext('global', 'value');

        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          {'local': 'local_value'},
          null,
          null,
          null,
        );

        expect(event.extraContext?['global'], 'value');
        expect(event.extraContext?['local'], 'local_value');
      });

      test('should allow queries in local context', () {
        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          {
            'queries': [
              {'sql': 'SELECT *', 'time': 10.5},
            ],
          },
          null,
          null,
          null,
        );

        expect(event.context['queries'], hasLength(1));
        expect(event.context['queries'][0]['sql'], 'SELECT *');
      });

      test('should handle string errors', () {
        const error = 'String error message';
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        expect(event.message, 'String error message');
        expect(event.context['exception_class'], 'String');
      });

      test('should handle null error', () {
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          null,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        expect(event.message, 'Unknown error');
        expect(event.context['exception_class'], 'UnknownError');
      });
    });

    group('toJson', () {
      test('should serialize event to JSON', () {
        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          'production',
          'test-server',
          'v1.0.0',
        );

        final json = event.toJson();

        expect(json['message'], isNotEmpty);
        expect(json['level'], 'error');
        expect(json['stack_trace'], isNotEmpty);
        expect(json['context'], isMap);
        expect(json['timestamp'], isNotEmpty);
        expect(json['environment'], 'production');
        expect(json['server_name'], 'test-server');
        expect(json['release'], 'v1.0.0');
      });

      test('should omit extra_context if empty', () {
        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        final json = event.toJson();

        expect(json.containsKey('extra_context'), false);
      });

      test('should include extra_context if not empty', () {
        scope.setContext('custom', 'value');

        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final event = ErrorSerializer.serialize(
          error,
          stackTrace,
          Level.error,
          scope,
          breadcrumbs,
          null,
          null,
          null,
          null,
        );

        final json = event.toJson();

        expect(json['extra_context'], isMap);
        expect(json['extra_context']['custom'], 'value');
      });
    });
  });
}
