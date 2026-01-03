import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  group('Error Details Capture', () {
    test('should capture file, line, and function details', () {
      try {
        // This will throw an error on line 9
        throwTestError();
      } catch (e, stackTrace) {
        // Extract stack trace to verify it contains details
        final stackTraceStr = stackTrace.toString();

        // Verify stack trace contains file name
        expect(stackTraceStr, contains('error_details_test.dart'));

        // Parse enhanced frames to check details
        final frames = parseEnhancedFrames(stackTrace);

        // Should have at least one frame
        expect(frames.isNotEmpty, true);

        // First frame should be the throwTestError function
        final firstFrame = frames.first;

        // Check file is captured
        expect(firstFrame.file, isNotNull);
        expect(firstFrame.file, contains('error_details_test.dart'));

        // Check line number is captured
        expect(firstFrame.line, greaterThan(0));

        // Check function name is captured
        expect(firstFrame.function, isNotNull);
        expect(firstFrame.function, contains('throwTestError'));

        // Check it's marked as application code (not vendor)
        expect(firstFrame.isApplication, true);
        expect(firstFrame.isVendor, false);
      }
    });

    test('should capture class and method details', () {
      try {
        final calculator = TestCalculator();
        calculator.divideByZero();
      } catch (e, stackTrace) {
        final frames = parseEnhancedFrames(stackTrace);
        expect(frames.isNotEmpty, true);

        // Find frame with the divideByZero method
        final methodFrame = frames.firstWhere(
          (frame) => frame.function?.contains('divideByZero') ?? false,
          orElse: () => frames.first,
        );

        // Should capture function name
        expect(methodFrame.function, isNotNull);

        // Should capture class name
        expect(methodFrame.className, isNotNull);
        expect(methodFrame.className, contains('TestCalculator'));
      }
    });

    test('should distinguish vendor code from application code', () {
      try {
        // Create error that will have both app and vendor frames
        throw Exception('Test error');
      } catch (e, stackTrace) {
        final frames = parseEnhancedFrames(stackTrace);

        // Should have at least some frames
        expect(frames.isNotEmpty, true);

        // Find frames from our test file - should be marked as application
        final appFrames = frames.where(
          (f) => f.file?.contains('error_details_test.dart') ?? false,
        );

        // Should have at least one application frame
        expect(appFrames.isNotEmpty, true);

        // Our app frames should be marked as application code
        for (final frame in appFrames) {
          expect(frame.isApplication, true,
              reason: 'File ${frame.file} should be marked as application');
          expect(frame.isVendor, false,
              reason: 'File ${frame.file} should not be marked as vendor');
        }

        // Verify that each frame has both flags set properly
        // (isApplication and isVendor are opposite)
        for (final frame in frames) {
          expect(frame.isApplication != frame.isVendor, true,
              reason: 'Frame should be either application OR vendor, not both');
        }
      }
    });

    test('full error serialization includes all details', () {
      final client = KeplogClient(
        config: KeplogConfig(
          ingestKey: 'test_key',
          debug: false,
        ),
      );

      try {
        throwTestError();
      } catch (e, stackTrace) {
        // Serialize the error
        final event = ErrorSerializer.serialize(
          e,
          stackTrace,
          Level.error,
          Scope(),
          BreadcrumbManager(100),
          {'custom': 'context'},
          'production',
          'test-server',
          '1.0.0',
        );

        // Verify event has all the details
        expect(event.message, contains('Test error'));
        expect(event.stackTrace, isNotEmpty);

        // Check context has frames
        expect(event.context['frames'], isNotNull);
        expect(event.context['frames'], isA<List>());

        final frames = event.context['frames'] as List;
        expect(frames.isNotEmpty, true);

        // First frame should have all the details
        final firstFrame = frames.first as Map<String, dynamic>;
        expect(firstFrame['file'], isNotNull);
        expect(firstFrame['line'], isNotNull);
        expect(firstFrame['function'], isNotNull);
        expect(firstFrame['is_application'], isNotNull);
        expect(firstFrame['is_vendor'], isNotNull);

        // Check exception class is captured
        expect(event.context['exception_class'], isNotNull);
      }

      client.close();
    });
  });
}

/// Helper function to throw an error
void throwTestError() {
  throw Exception('Test error from throwTestError');
}

/// Helper class to test method errors
class TestCalculator {
  void divideByZero() {
    throw ArgumentError('Cannot divide by zero');
  }
}
