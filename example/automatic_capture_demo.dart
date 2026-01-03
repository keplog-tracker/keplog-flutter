import 'package:flutter/material.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

/// Demonstration of automatic error capture
///
/// This example shows that errors are captured automatically
/// WITHOUT needing try-catch blocks everywhere!
void main() {
  // Initialize Keplog with automatic error handling
  final keplog = KeplogClient(
    config: KeplogConfig(
      ingestKey: 'kep_ingest_demo_key',
      baseUrl: 'http://localhost:8080',
      environment: 'demo',
      debug: true,
      autoHandleFlutterErrors: true, // ✅ Automatic capture enabled!
    ),
  );

  // Set user context (optional but recommended)
  keplog.setUser(User(
    id: 'demo_user',
    email: 'demo@example.com',
    username: 'demo',
  ));

  // Run app with Keplog error zone
  runKeplogApp(
    keplog: keplog,
    app: AutoCaptureDemo(keplog: keplog),
  );
}

class AutoCaptureDemo extends StatelessWidget {
  final KeplogClient keplog;

  const AutoCaptureDemo({super.key, required this.keplog});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keplog Auto Capture Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: ErrorTestScreen(keplog: keplog),
    );
  }
}

class ErrorTestScreen extends StatefulWidget {
  final KeplogClient keplog;

  const ErrorTestScreen({super.key, required this.keplog});

  @override
  State<ErrorTestScreen> createState() => _ErrorTestScreenState();
}

class _ErrorTestScreenState extends State<ErrorTestScreen> {
  int _testCounter = 0;
  String _lastError = 'None';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Automatic Error Capture Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '✅ Automatic Error Capture Enabled',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All errors below are captured automatically WITHOUT try-catch!',
                    style: TextStyle(color: Colors.green.shade700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Last error display
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Last Error:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _lastError,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Error test buttons
          _buildTestSection(
            'Synchronous Errors',
            'These errors happen immediately and are caught by Flutter',
            [
              _buildTestButton(
                'Null Error',
                'Trigger null check error',
                Colors.red,
                _triggerNullError,
              ),
              _buildTestButton(
                'Index Error',
                'Array index out of bounds',
                Colors.red,
                _triggerIndexError,
              ),
              _buildTestButton(
                'State Error',
                'Invalid state exception',
                Colors.red,
                _triggerStateError,
              ),
              _buildTestButton(
                'Type Error',
                'Type casting error',
                Colors.red,
                _triggerTypeError,
              ),
            ],
          ),

          _buildTestSection(
            'Asynchronous Errors',
            'These errors happen in async operations',
            [
              _buildTestButton(
                'Async Exception',
                'Error in Future',
                Colors.orange,
                _triggerAsyncError,
              ),
              _buildTestButton(
                'Timer Error',
                'Error in delayed timer',
                Colors.orange,
                _triggerTimerError,
              ),
              _buildTestButton(
                'Stream Error',
                'Error in stream',
                Colors.orange,
                _triggerStreamError,
              ),
            ],
          ),

          _buildTestSection(
            'Widget Errors',
            'These errors happen during widget build',
            [
              _buildTestButton(
                'Widget Build Error',
                'Navigate to broken widget',
                Colors.purple,
                () => _navigateToBrokenWidget(context),
              ),
              _buildTestButton(
                'Layout Error',
                'Trigger overflow error',
                Colors.purple,
                () => _navigateToOverflowWidget(context),
              ),
            ],
          ),

          _buildTestSection(
            'Business Logic Errors',
            'Real-world error scenarios',
            [
              _buildTestButton(
                'Payment Failed',
                'Simulate payment error',
                Colors.blue,
                _simulatePaymentError,
              ),
              _buildTestButton(
                'API Timeout',
                'Simulate network timeout',
                Colors.blue,
                _simulateNetworkError,
              ),
              _buildTestButton(
                'Validation Error',
                'Form validation failure',
                Colors.blue,
                _simulateValidationError,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Manual capture example
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manual Capture (with custom context)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use manual capture when you need to add business context',
                    style: TextStyle(color: Colors.blue.shade700),
                  ),
                  const SizedBox(height: 8),
                  _buildTestButton(
                    'Checkout Error (with context)',
                    'Error with order details',
                    Colors.blue,
                    _captureWithContext,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
          Text(
            'Tests run: $_testCounter',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTestSection(String title, String description, List<Widget> buttons) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            ...buttons,
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton(
    String label,
    String subtitle,
    Color color,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: () {
          setState(() {
            _testCounter++;
            _lastError = label;
          });
          widget.keplog.addBreadcrumb(Breadcrumb(
            category: 'test',
            message: 'User triggered: $label',
          ));
          onPressed();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(subtitle, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // ============================================
  // ERROR TRIGGERS - NO TRY-CATCH NEEDED!
  // All these errors are captured automatically
  // ============================================

  void _triggerNullError() {
    String? nullValue;
    // This throws immediately - captured automatically!
    print(nullValue!.length);
  }

  void _triggerIndexError() {
    final list = <String>[];
    // Index error - captured automatically!
    print(list[5]);
  }

  void _triggerStateError() {
    // State error - captured automatically!
    throw StateError('Invalid application state');
  }

  void _triggerTypeError() {
    dynamic value = 'string';
    // Type error - captured automatically!
    int number = value as int;
    print(number);
  }

  void _triggerAsyncError() async {
    // Add breadcrumb
    widget.keplog.addBreadcrumb(Breadcrumb(
      category: 'async',
      message: 'Starting async operation',
    ));

    // Wait a bit then throw - captured automatically!
    await Future.delayed(const Duration(seconds: 1));
    throw Exception('Async operation failed');
  }

  void _triggerTimerError() {
    Future.delayed(const Duration(milliseconds: 500), () {
      // Timer error - captured automatically!
      throw Exception('Timer callback failed');
    });
  }

  void _triggerStreamError() async {
    final stream = Stream.periodic(
      const Duration(milliseconds: 100),
      (count) {
        if (count > 2) {
          throw Exception('Stream error at count $count');
        }
        return count;
      },
    );

    // Stream error - captured automatically!
    await for (final _ in stream) {
      // Error happens here
    }
  }

  void _navigateToBrokenWidget(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BrokenWidget(),
      ),
    );
  }

  void _navigateToOverflowWidget(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OverflowWidget(),
      ),
    );
  }

  void _simulatePaymentError() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Simulate payment processing error - captured automatically!
    throw Exception('Payment gateway timeout');
  }

  void _simulateNetworkError() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Simulate network error - captured automatically!
    throw Exception('Network request timeout after 30s');
  }

  void _simulateValidationError() {
    // Simulate validation error - captured automatically!
    throw ArgumentError('Email address is invalid');
  }

  void _captureWithContext() async {
    // This demonstrates MANUAL capture with custom context
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      throw Exception('Checkout failed');
    } catch (error, stackTrace) {
      // Manual capture with business context
      await widget.keplog.captureError(
        error,
        stackTrace: stackTrace,
        context: {
          'order_id': 'ORD-12345',
          'cart_total': 299.99,
          'payment_method': 'credit_card',
          'shipping_address': {
            'city': 'San Francisco',
            'country': 'US',
          },
          'items_count': 3,
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error captured with custom context!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}

// Broken widget that throws error during build
class BrokenWidget extends StatelessWidget {
  const BrokenWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // This error is captured automatically!
    throw StateError('Widget build failed - this error is captured automatically!');
  }
}

// Widget with layout overflow
class OverflowWidget extends StatelessWidget {
  const OverflowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Overflow Test')),
      body: Row(
        children: [
          Container(
            width: 1000, // Too wide! - This error is captured automatically!
            height: 100,
            color: Colors.red,
            child: const Text('This will overflow'),
          ),
        ],
      ),
    );
  }
}
