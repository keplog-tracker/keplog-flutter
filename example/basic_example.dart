import 'package:keplog_flutter/keplog_flutter.dart';

/// Basic error tracking example
void main() async {
  // Initialize Keplog client
  final keplog = KeplogClient(
    config: KeplogConfig(
      ingestKey: 'kep_ingest_your-api-key',
      baseUrl: 'http://localhost:8080',
      environment: 'development',
      debug: true,
    ),
  );

  // Set user information
  keplog.setUser(User(
    id: '123',
    email: 'user@example.com',
    username: 'john_doe',
  ));

  // Set custom context
  keplog.setContext('app_version', '1.0.0');
  keplog.setContext('feature_flags', {
    'new_ui': true,
    'beta_features': false,
  });

  // Add breadcrumbs for tracking user actions
  keplog.addBreadcrumb(Breadcrumb(
    category: 'navigation',
    message: 'User opened settings',
    level: Level.info,
  ));

  // Capture an error
  try {
    // Simulate an error
    throw Exception('Something went wrong!');
  } catch (error, stackTrace) {
    final eventId = await keplog.captureError(
      error,
      stackTrace: stackTrace,
      context: {
        'action': 'save_settings',
        'user_input': 'invalid_data',
      },
    );
    print('Error captured with event ID: $eventId');
  }

  // Capture a message
  await keplog.captureMessage(
    'User completed onboarding',
    level: Level.info,
    context: {
      'onboarding_steps': 5,
      'time_taken': '2 minutes',
    },
  );

  // Clean up
  keplog.close();
}
