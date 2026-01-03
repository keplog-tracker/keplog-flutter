import 'package:keplog_flutter/keplog_flutter.dart';

/// Demo showing what error details are captured by Keplog
void main() async {
  // Initialize Keplog
  final keplog = KeplogClient(
    config: KeplogConfig(
      ingestKey: 'kep_ingest_your_key',
      baseUrl: 'http://localhost:8080',
      debug: true, // Enable debug to see what's being sent
    ),
  );

  // Add some context
  keplog.setUser(User(id: '123', email: 'user@example.com'));
  keplog.setContext('screen', 'error_demo');

  // Example 1: Simple error with automatic stack trace
  try {
    causeError();
  } catch (e, stackTrace) {
    await keplog.captureError(e, stackTrace: stackTrace);
  }

  // Example 2: Error in a class method
  try {
    final calculator = Calculator();
    calculator.divide(10, 0);
  } catch (e, stackTrace) {
    await keplog.captureError(
      e,
      stackTrace: stackTrace,
      context: {
        'operation': 'division',
        'dividend': 10,
        'divisor': 0,
      },
    );
  }

  keplog.close();
}

/// Function that causes an error
void causeError() {
  throw Exception('This is a test error from causeError function');
}

/// Example class with error
class Calculator {
  double divide(int a, int b) {
    if (b == 0) {
      throw ArgumentError('Cannot divide by zero');
    }
    return a / b;
  }
}

/*
EXAMPLE OUTPUT - What Keplog captures:

{
  "message": "This is a test error from causeError function",
  "level": "error",
  "stack_trace": "...",
  "context": {
    "exception_class": "_Exception",
    "frames": [
      {
        "file": "file:///path/to/error_details_demo.dart",
        "line": 35,
        "function": "causeError",
        "class": null,
        "type": null,
        "code_snippet": {
          "32": "/// Function that causes an error",
          "33": "void causeError() {",
          "34": "  throw Exception('This is a test error from causeError function');",
          "35": "}",
          "36": "",
          "37": "/// Example class with error"
        },
        "is_vendor": false,
        "is_application": true
      },
      {
        "file": "file:///path/to/error_details_demo.dart",
        "line": 16,
        "function": "main",
        "class": null,
        "type": null,
        "code_snippet": {
          "13": "  // Example 1: Simple error with automatic stack trace",
          "14": "  try {",
          "15": "    causeError();",
          "16": "  } catch (e, stackTrace) {",
          "17": "    await keplog.captureError(e, stackTrace: stackTrace);",
          "18": "  }"
        },
        "is_vendor": false,
        "is_application": true
      }
    ],
    "queries": [],
    "breadcrumbs": [],
    "screen": "error_demo"
  },
  "extra_context": {
    "screen": "error_demo"
  },
  "timestamp": "2026-01-03T09:30:00.000Z",
  "user": {
    "id": "123",
    "email": "user@example.com"
  }
}

Each frame contains:
✅ file: The exact file where error occurred
✅ line: Line number in the file
✅ function: Function name (e.g., "causeError", "divide")
✅ class: Class name if inside a class (e.g., "Calculator")
✅ code_snippet: Actual code lines around the error
✅ is_application: true for your code, false for vendor/package code
*/
