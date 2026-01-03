import 'dart:collection';
import 'types.dart';

/// Manages breadcrumbs with a maximum size limit
class BreadcrumbManager {
  final int _maxBreadcrumbs;
  final Queue<Breadcrumb> _breadcrumbs = Queue<Breadcrumb>();

  BreadcrumbManager(this._maxBreadcrumbs);

  /// Add a breadcrumb
  void add(Breadcrumb breadcrumb) {
    _breadcrumbs.add(breadcrumb);

    // Remove oldest if exceeds max
    while (_breadcrumbs.length > _maxBreadcrumbs) {
      _breadcrumbs.removeFirst();
    }
  }

  /// Get all breadcrumbs
  List<Breadcrumb> getAll() {
    return _breadcrumbs.toList();
  }

  /// Clear all breadcrumbs
  void clear() {
    _breadcrumbs.clear();
  }

  /// Get count of breadcrumbs
  int get count => _breadcrumbs.length;

  /// Check if empty
  bool get isEmpty => _breadcrumbs.isEmpty;

  /// Check if not empty
  bool get isNotEmpty => _breadcrumbs.isNotEmpty;
}
