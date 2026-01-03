/// Keplog Flutter SDK - Official error tracking and monitoring for Flutter applications
///
/// Example usage:
/// ```dart
/// import 'package:keplog_flutter/keplog_flutter.dart';
///
/// void main() {
///   final keplog = KeplogClient(
///     config: KeplogConfig(
///       apiKey: 'kep_your-api-key',
///       environment: 'production',
///     ),
///   );
///
///   runKeplogApp(
///     keplog: keplog,
///     app: MyApp(),
///   );
/// }
/// ```
library keplog_flutter;

// Export main client
export 'src/client.dart';

// Export types
export 'src/types.dart';

// Export components (for advanced usage)
export 'src/breadcrumbs.dart';
export 'src/scope.dart';
export 'src/transport.dart';
export 'src/serializer.dart';

// Export integrations
export 'src/integrations/flutter_integration.dart';

// Export utilities
export 'src/utils/stack_trace.dart';
export 'src/utils/environment.dart';
