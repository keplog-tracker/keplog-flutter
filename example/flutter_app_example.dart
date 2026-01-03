import 'package:flutter/material.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  // Initialize Keplog
  final keplog = KeplogClient(
    config: KeplogConfig(
      ingestKey: 'kep_ingest_your-api-key',
      environment: 'production',
      autoHandleFlutterErrors: true,
      debug: false,
    ),
  );

  // Set user information
  keplog.setUser(User(
    id: '123',
    email: 'user@example.com',
  ));

  // Run app with Keplog error zone
  runKeplogApp(
    keplog: keplog,
    app: MyApp(keplog: keplog),
  );
}

class MyApp extends StatelessWidget {
  final KeplogClient keplog;

  const MyApp({super.key, required this.keplog});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keplog Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomePage(keplog: keplog),
    );
  }
}

class HomePage extends StatelessWidget {
  final KeplogClient keplog;

  const HomePage({super.key, required this.keplog});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keplog Flutter Example'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                // Add breadcrumb
                keplog.addBreadcrumb(Breadcrumb(
                  category: 'user_action',
                  message: 'Clicked test error button',
                  level: Level.info,
                ));

                // Trigger an error
                try {
                  throw Exception('Test error from button click');
                } catch (error, stackTrace) {
                  keplog.captureError(
                    error,
                    stackTrace: stackTrace,
                    context: {
                      'button': 'test_error',
                      'screen': 'home',
                    },
                  );
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Error captured!')),
                );
              },
              child: const Text('Trigger Test Error'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                // Add breadcrumb
                keplog.addBreadcrumb(Breadcrumb(
                  category: 'user_action',
                  message: 'Sent info message',
                  level: Level.info,
                ));

                // Send info message
                await keplog.captureMessage(
                  'User is viewing home screen',
                  level: Level.info,
                  context: {
                    'screen': 'home',
                    'timestamp': DateTime.now().toIso8601String(),
                  },
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Message sent!')),
                  );
                }
              },
              child: const Text('Send Info Message'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // This will be caught by Flutter error handler
                throw StateError('Uncaught Flutter error');
              },
              child: const Text('Trigger Uncaught Error'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
