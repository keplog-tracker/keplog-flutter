import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  group('Scope', () {
    late Scope scope;

    setUp(() {
      scope = Scope();
    });

    group('context', () {
      test('should set and get context', () {
        scope.setContext('key1', 'value1');
        scope.setContext('key2', {'nested': 'value'});

        final context = scope.getAllContext();

        expect(context['key1'], 'value1');
        expect(context['key2'], {'nested': 'value'});
      });

      test('should get a single context value', () {
        scope.setContext('key', 'value');

        expect(scope.getContext('key'), 'value');
      });

      test('should set multiple contexts at once', () {
        scope.setContexts({
          'key1': 'value1',
          'key2': 'value2',
        });

        expect(scope.getContext('key1'), 'value1');
        expect(scope.getContext('key2'), 'value2');
      });

      test('should remove context value', () {
        scope.setContext('key', 'value');
        expect(scope.getContext('key'), 'value');

        scope.removeContext('key');
        expect(scope.getContext('key'), null);
      });

      test('should clear all context', () {
        scope.setContext('key1', 'value1');
        scope.setContext('key2', 'value2');

        scope.clearContext();

        expect(scope.getAllContext().isEmpty, true);
      });
    });

    group('user', () {
      test('should set and get user', () {
        final user = User(
          id: '123',
          email: 'test@example.com',
          username: 'testuser',
        );

        scope.setUser(user);

        final retrievedUser = scope.getUser();

        expect(retrievedUser?.id, '123');
        expect(retrievedUser?.email, 'test@example.com');
        expect(retrievedUser?.username, 'testuser');
      });

      test('should return null when no user is set', () {
        expect(scope.getUser(), null);
      });

      test('should clear user', () {
        scope.setUser(User(id: '123'));
        expect(scope.getUser(), isNotNull);

        scope.clearUser();
        expect(scope.getUser(), null);
      });

      test('should handle user with extra data', () {
        final user = User(
          id: '123',
          extra: {
            'subscription': 'premium',
            'account_age': 365,
          },
        );

        scope.setUser(user);
        final retrieved = scope.getUser();

        expect(retrieved?.extra?['subscription'], 'premium');
        expect(retrieved?.extra?['account_age'], 365);
      });
    });

    group('clear', () {
      test('should clear all scope data', () {
        scope.setContext('key', 'value');
        scope.setUser(User(id: '123'));

        scope.clear();

        expect(scope.getAllContext().isEmpty, true);
        expect(scope.getUser(), null);
      });
    });

    group('merge', () {
      test('should merge global scope with local context', () {
        scope.setContext('global1', 'value1');
        scope.setContext('global2', 'value2');

        final merged = scope.merge({
          'local1': 'localValue1',
          'local2': 'localValue2',
        });

        expect(merged['global1'], 'value1');
        expect(merged['global2'], 'value2');
        expect(merged['local1'], 'localValue1');
        expect(merged['local2'], 'localValue2');
      });

      test('should let local context override global', () {
        scope.setContext('key', 'globalValue');

        final merged = scope.merge({
          'key': 'localValue',
        });

        expect(merged['key'], 'localValue');
      });

      test('should merge user data', () {
        scope.setUser(User(id: '123', email: 'test@example.com'));

        final merged = scope.merge();

        expect(merged['user']['id'], '123');
        expect(merged['user']['email'], 'test@example.com');
      });

      test('should work with no local context', () {
        scope.setContext('key', 'value');

        final merged = scope.merge();

        expect(merged['key'], 'value');
      });

      test('should include user only if it exists', () {
        scope.setContext('key', 'value');

        final merged = scope.merge();

        expect(merged.containsKey('user'), false);
      });

      test('should allow local user to override scope user', () {
        scope.setUser(User(id: '123'));

        final merged = scope.merge({
          'user': {'id': '456', 'email': 'new@example.com'},
        });

        expect(merged['user']['id'], '456');
        expect(merged['user']['email'], 'new@example.com');
      });
    });

    group('reserved keys protection', () {
      test('should throw error when setting reserved key via setContext', () {
        final reservedKeys = [
          'exception_class',
          'frames',
          'queries',
          'request',
          'breadcrumbs',
        ];

        for (final key in reservedKeys) {
          expect(
            () => scope.setContext(key, 'value'),
            throwsArgumentError,
          );
        }
      });

      test('should allow setting non-reserved keys via setContext', () {
        expect(() {
          scope.setContext('custom_key', 'value');
          scope.setContext('user_id', 123);
          scope.setContext('order_id', 'abc');
        }, returnsNormally);
      });

      test('should throw error when merging forbidden reserved keys', () {
        expect(
          () => scope.merge({'exception_class': 'CustomError'}),
          throwsArgumentError,
        );

        expect(
          () => scope.merge({'frames': []}),
          throwsArgumentError,
        );

        expect(
          () => scope.merge({'breadcrumbs': []}),
          throwsArgumentError,
        );
      });

      test('should allow merging allowed reserved keys', () {
        expect(() {
          scope.merge({
            'user': {'id': '123'},
            'request': {'url': '/api/test'},
            'queries': [
              {'sql': 'SELECT *'}
            ],
          });
        }, returnsNormally);
      });

      test('should return list of reserved keys', () {
        final reservedKeys = Scope.getReservedKeys();

        expect(reservedKeys, [
          'exception_class',
          'frames',
          'queries',
          'request',
          'breadcrumbs',
        ]);
      });
    });
  });
}
