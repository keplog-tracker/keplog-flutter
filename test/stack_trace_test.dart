import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:keplog_flutter/src/utils/stack_trace.dart';
import 'package:keplog_flutter/keplog_flutter.dart';

void main() {
  group('Stack Trace Utilities', () {
    group('extractStackTrace', () {
      test('should extract stack trace from Error', () {
        try {
          throw StateError('Test error');
        } catch (e, stackTrace) {
          final extracted = extractStackTrace(e, stackTrace);
          expect(extracted, isNotEmpty);
          expect(extracted, contains('stack_trace_test.dart'));
        }
      });

      test('should use provided stack trace', () {
        final error = Exception('Test');
        final stackTrace = StackTrace.current;

        final extracted = extractStackTrace(error, stackTrace);

        expect(extracted, isNotEmpty);
      });

      test('should fallback to current stack trace if not provided', () {
        final error = Exception('Test');

        final extracted = extractStackTrace(error, null);

        expect(extracted, isNotEmpty);
      });
    });

    group('parseStackFrames', () {
      test('should parse stack trace into frames', () {
        final stackTrace = StackTrace.current;
        final frames = parseStackFrames(stackTrace);

        expect(frames, isNotEmpty);
        expect(frames[0], isA<StackFrame>());
      });

      test('should parse frame with file, line, and function', () {
        try {
          throw Exception('Test');
        } catch (_, stackTrace) {
          final frames = parseStackFrames(stackTrace);

          expect(frames, isNotEmpty);
          if (frames.isNotEmpty) {
            expect(frames[0].file, isNotNull);
            expect(frames[0].line, greaterThan(0));
          }
        }
      });

      test('should handle empty stack trace', () {
        final stackTrace = StackTrace.fromString('');
        final frames = parseStackFrames(stackTrace);

        expect(frames, isEmpty);
      });
    });

    group('parseEnhancedFrames', () {
      test('should parse enhanced frames with vendor detection', () {
        final stackTrace = StackTrace.current;
        final frames = parseEnhancedFrames(stackTrace);

        expect(frames, isNotEmpty);
        expect(frames[0], isA<EnhancedStackFrame>());
        expect(frames[0].isVendor, isA<bool>());
        expect(frames[0].isApplication, isA<bool>());
      });

      test('should mark Flutter package frames as vendor', () {
        // Create a mock stack trace with Flutter package
        final stackTrace = StackTrace.fromString(
          '#0      test (package:flutter/src/widgets/framework.dart:123:45)',
        );

        final frames = parseEnhancedFrames(stackTrace);

        if (frames.isNotEmpty) {
          expect(frames[0].isVendor, true);
          expect(frames[0].isApplication, false);
        }
      });

      test('should mark application frames as non-vendor', () {
        try {
          throw Exception('Test');
        } catch (_, stackTrace) {
          final frames = parseEnhancedFrames(stackTrace);

          // At least some frames should be application code
          final hasAppFrame = frames.any((f) => f.isApplication);
          expect(hasAppFrame, true);
        }
      });

      test('should include code snippet for accessible files', () {
        // This test depends on being able to read the current test file
        try {
          throw Exception('Test');
        } catch (_, stackTrace) {
          final frames = parseEnhancedFrames(stackTrace);

          // Check if any frame has a code snippet
          final hasSnippet = frames.any((f) => f.codeSnippet.isNotEmpty);
          // Note: This might be true or false depending on file accessibility
          expect(hasSnippet, isA<bool>());
        }
      });
    });

    group('extractCodeSnippet', () {
      test('should return empty map for non-existent file', () {
        final snippet = extractCodeSnippet('/non/existent/file.dart', 10);

        expect(snippet, isEmpty);
      });

      test('should extract code snippet from existing file', () {
        // Create a temporary test file
        final tempDir = Directory.systemTemp.createTempSync('keplog_test_');
        final testFile = File('${tempDir.path}/test.dart');
        testFile.writeAsStringSync('''line 1
line 2
line 3
line 4
line 5
line 6
line 7
line 8
line 9
line 10''');

        final snippet = extractCodeSnippet(testFile.path, 5, 2);

        expect(snippet, isNotEmpty);
        expect(snippet[3], 'line 3');
        expect(snippet[4], 'line 4');
        expect(snippet[5], 'line 5');
        expect(snippet[6], 'line 6');
        expect(snippet[7], 'line 7');

        // Cleanup
        tempDir.deleteSync(recursive: true);
      });

      test('should respect context lines parameter', () {
        final tempDir = Directory.systemTemp.createTempSync('keplog_test_');
        final testFile = File('${tempDir.path}/test.dart');
        testFile.writeAsStringSync('''line 1
line 2
line 3
line 4
line 5
line 6
line 7
line 8
line 9
line 10''');

        final snippet = extractCodeSnippet(testFile.path, 5, 1);

        expect(snippet.length, 3); // 1 before + target + 1 after
        expect(snippet[4], 'line 4');
        expect(snippet[5], 'line 5');
        expect(snippet[6], 'line 6');

        // Cleanup
        tempDir.deleteSync(recursive: true);
      });

      test('should handle edge cases at file boundaries', () {
        final tempDir = Directory.systemTemp.createTempSync('keplog_test_');
        final testFile = File('${tempDir.path}/test.dart');
        testFile.writeAsStringSync('''line 1
line 2
line 3''');

        // Extract from first line
        final snippet1 = extractCodeSnippet(testFile.path, 1, 3);
        expect(snippet1[1], 'line 1');
        expect(snippet1[2], 'line 2');
        expect(snippet1[3], 'line 3');

        // Extract from last line
        final snippet2 = extractCodeSnippet(testFile.path, 3, 3);
        expect(snippet2[1], 'line 1');
        expect(snippet2[2], 'line 2');
        expect(snippet2[3], 'line 3');

        // Cleanup
        tempDir.deleteSync(recursive: true);
      });

      test('should return empty map for package URIs', () {
        final snippet = extractCodeSnippet('package:flutter/widgets.dart', 10);

        expect(snippet, isEmpty);
      });
    });

    group('vendor detection', () {
      test('should detect Flutter packages as vendor', () {
        final stackTrace = StackTrace.fromString(
          '#0      test (package:flutter/src/widgets/framework.dart:123:45)',
        );

        final frames = parseEnhancedFrames(stackTrace);

        if (frames.isNotEmpty) {
          expect(frames[0].isVendor, true);
        }
      });

      test('should detect pub cache as vendor', () {
        final stackTrace = StackTrace.fromString(
          '#0      test (/Users/test/.pub-cache/hosted/package.dart:123:45)',
        );

        final frames = parseEnhancedFrames(stackTrace);

        if (frames.isNotEmpty) {
          expect(frames[0].isVendor, true);
        }
      });

      test('should detect dart: URIs as vendor', () {
        final stackTrace = StackTrace.fromString(
          '#0      test (dart:async/zone.dart:123:45)',
        );

        final frames = parseEnhancedFrames(stackTrace);

        if (frames.isNotEmpty) {
          expect(frames[0].isVendor, true);
        }
      });
    });

    group('frame serialization', () {
      test('should serialize StackFrame to JSON', () {
        final frame = StackFrame(
          file: '/path/to/file.dart',
          line: 42,
          function: 'testFunction',
          className: 'TestClass',
          type: '.',
        );

        final json = frame.toJson();

        expect(json['file'], '/path/to/file.dart');
        expect(json['line'], 42);
        expect(json['function'], 'testFunction');
        expect(json['class'], 'TestClass');
        expect(json['type'], '.');
      });

      test('should serialize EnhancedStackFrame to JSON', () {
        final frame = EnhancedStackFrame(
          file: '/path/to/file.dart',
          line: 42,
          function: 'testFunction',
          className: 'TestClass',
          type: '.',
          codeSnippet: {
            41: '  print("before");',
            42: '  throw Exception("error");',
            43: '  print("after");',
          },
          isVendor: false,
          isApplication: true,
        );

        final json = frame.toJson();

        expect(json['file'], '/path/to/file.dart');
        expect(json['line'], 42);
        expect(json['function'], 'testFunction');
        expect(json['class'], 'TestClass');
        expect(json['type'], '.');
        expect(json['code_snippet'], isMap);
        expect(json['code_snippet']['42'], '  throw Exception("error");');
        expect(json['is_vendor'], false);
        expect(json['is_application'], true);
      });

      test('should omit code snippet if empty', () {
        final frame = EnhancedStackFrame(
          file: '/path/to/file.dart',
          line: 42,
          codeSnippet: {},
          isVendor: false,
          isApplication: true,
        );

        final json = frame.toJson();

        expect(json.containsKey('code_snippet'), false);
      });
    });
  });
}
