import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  group('BreadcrumbManager', () {
    late BreadcrumbManager manager;

    setUp(() {
      manager = BreadcrumbManager(5);
    });

    group('add', () {
      test('should add a breadcrumb', () {
        final breadcrumb = Breadcrumb(
          category: 'navigation',
          message: 'Test breadcrumb',
        );

        manager.add(breadcrumb);

        final all = manager.getAll();
        expect(all.length, 1);
        expect(all[0].message, 'Test breadcrumb');
      });

      test('should maintain FIFO order when exceeding max limit', () {
        for (var i = 0; i < 10; i++) {
          manager.add(Breadcrumb(
            category: 'test',
            message: 'Breadcrumb $i',
          ));
        }

        final all = manager.getAll();
        expect(all.length, 5); // Max is 5
        expect(all[0].message, 'Breadcrumb 5'); // Oldest should be removed
        expect(all[4].message, 'Breadcrumb 9');
      });

      test('should add all breadcrumb properties', () {
        final breadcrumb = Breadcrumb(
          category: 'http',
          message: 'GET /api/users',
          level: Level.info,
          data: {
            'status': 200,
            'duration': 150,
          },
        );

        manager.add(breadcrumb);

        final all = manager.getAll();
        expect(all[0].category, 'http');
        expect(all[0].message, 'GET /api/users');
        expect(all[0].level, Level.info);
        expect(all[0].data!['status'], 200);
        expect(all[0].data!['duration'], 150);
      });
    });

    group('getAll', () {
      test('should return empty list when no breadcrumbs', () {
        expect(manager.getAll(), []);
      });

      test('should return a list of breadcrumbs', () {
        manager.add(Breadcrumb(category: 'test', message: 'Test 1'));
        manager.add(Breadcrumb(category: 'test', message: 'Test 2'));

        final all = manager.getAll();
        expect(all.length, 2);
      });
    });

    group('clear', () {
      test('should remove all breadcrumbs', () {
        manager.add(Breadcrumb(category: 'test', message: 'Test 1'));
        manager.add(Breadcrumb(category: 'test', message: 'Test 2'));

        expect(manager.getAll().length, 2);

        manager.clear();

        expect(manager.getAll().length, 0);
      });
    });

    group('count', () {
      test('should return the number of breadcrumbs', () {
        expect(manager.count, 0);

        manager.add(Breadcrumb(category: 'test', message: 'Test 1'));
        expect(manager.count, 1);

        manager.add(Breadcrumb(category: 'test', message: 'Test 2'));
        expect(manager.count, 2);
      });

      test('should not exceed max breadcrumbs', () {
        for (var i = 0; i < 10; i++) {
          manager.add(Breadcrumb(category: 'test', message: 'Test $i'));
        }

        expect(manager.count, 5);
      });
    });

    group('isEmpty/isNotEmpty', () {
      test('should return true when empty', () {
        expect(manager.isEmpty, true);
        expect(manager.isNotEmpty, false);
      });

      test('should return false when not empty', () {
        manager.add(Breadcrumb(category: 'test', message: 'Test'));

        expect(manager.isEmpty, false);
        expect(manager.isNotEmpty, true);
      });
    });
  });
}
