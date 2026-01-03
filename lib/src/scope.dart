import 'types.dart';

/// Manages SDK context and user information
class Scope {
  final Map<String, dynamic> _context = {};
  User? _user;

  /// Reserved context keys that SDK manages internally
  static const List<String> reservedKeys = [
    'exception_class',
    'frames',
    'queries',
    'request',
    'breadcrumbs',
  ];

  /// Get reserved context keys
  static List<String> getReservedKeys() => reservedKeys;

  /// Set a context value
  ///
  /// Throws [ArgumentError] if key is reserved
  void setContext(String key, dynamic value) {
    if (reservedKeys.contains(key)) {
      throw ArgumentError(
        'Cannot set reserved context key \'$key\'. '
        'Reserved keys are: ${reservedKeys.join(', ')}',
      );
    }
    _context[key] = value;
  }

  /// Set multiple context values
  ///
  /// Throws [ArgumentError] if any key is reserved
  void setContexts(Map<String, dynamic> contexts) {
    for (final entry in contexts.entries) {
      setContext(entry.key, entry.value);
    }
  }

  /// Get a context value
  dynamic getContext(String key) {
    return _context[key];
  }

  /// Get all context
  Map<String, dynamic> getAllContext() {
    return Map.unmodifiable(_context);
  }

  /// Remove a context value
  void removeContext(String key) {
    _context.remove(key);
  }

  /// Clear all context
  void clearContext() {
    _context.clear();
  }

  /// Set user information
  void setUser(User user) {
    _user = user;
  }

  /// Get user information
  User? getUser() {
    return _user;
  }

  /// Clear user information
  void clearUser() {
    _user = null;
  }

  /// Merge scope context with local context
  ///
  /// Local context takes precedence over scope context.
  /// Validates that reserved keys are only allowed if they're in the allowed list.
  ///
  /// Throws [ArgumentError] if local context contains forbidden reserved keys
  Map<String, dynamic> merge([Map<String, dynamic>? localContext]) {
    if (localContext == null || localContext.isEmpty) {
      final merged = Map<String, dynamic>.from(_context);
      if (_user != null) {
        merged['user'] = _user!.toJson();
      }
      return merged;
    }

    // Allowed reserved keys that can be passed in captureError
    const allowedReservedKeys = ['user', 'request', 'queries'];

    // Validate local context doesn't contain forbidden reserved keys
    for (final key in localContext.keys) {
      if (reservedKeys.contains(key) && !allowedReservedKeys.contains(key)) {
        throw ArgumentError(
          'Cannot set reserved context key \'$key\'. '
          'Use SDK methods to set this field.',
        );
      }
    }

    // Merge contexts (local overrides scope)
    final merged = Map<String, dynamic>.from(_context);
    merged.addAll(localContext);

    // Add user if present and not overridden
    if (_user != null && !merged.containsKey('user')) {
      merged['user'] = _user!.toJson();
    }

    return merged;
  }

  /// Clear all scope data
  void clear() {
    _context.clear();
    _user = null;
  }
}
