import 'dart:io';
import '../types.dart';

/// Extracts stack trace as a formatted string
String extractStackTrace(dynamic error, StackTrace? stackTrace) {
  if (stackTrace != null) {
    return stackTrace.toString();
  }

  if (error is Error && error.stackTrace != null) {
    return error.stackTrace.toString();
  }

  return StackTrace.current.toString();
}

/// Parses stack frames from a stack trace
List<StackFrame> parseStackFrames(StackTrace stackTrace) {
  final frames = <StackFrame>[];
  final lines = stackTrace.toString().split('\n');

  for (final line in lines) {
    if (line.trim().isEmpty) continue;

    final frame = _parseStackLine(line);
    if (frame != null) {
      frames.add(frame);
    }
  }

  return frames;
}

/// Parses enhanced stack frames with code snippets and vendor detection
List<EnhancedStackFrame> parseEnhancedFrames(
  StackTrace stackTrace, {
  int contextLines = 3,
}) {
  final frames = <EnhancedStackFrame>[];
  final lines = stackTrace.toString().split('\n');

  for (final line in lines) {
    if (line.trim().isEmpty) continue;

    final frame = _parseEnhancedStackLine(line, contextLines);
    if (frame != null) {
      frames.add(frame);
    }
  }

  return frames;
}

/// Parse a single stack trace line into a StackFrame
StackFrame? _parseStackLine(String line) {
  // Try to match Dart stack trace format:
  // #0      functionName (package:name/file.dart:line:column)
  // #1      ClassName.methodName (file:///path/to/file.dart:line:column)

  final match = RegExp(
    r'#\d+\s+(.+?)\s+\((.+?):(\d+)(?::\d+)?\)',
  ).firstMatch(line);

  if (match == null) return null;

  final functionPart = match.group(1)?.trim();
  final filePath = match.group(2);
  final lineNumber = int.tryParse(match.group(3) ?? '0') ?? 0;

  String? className;
  String? functionName = functionPart;
  String? type;

  // Parse class and method if present (e.g., "ClassName.methodName")
  if (functionPart != null && functionPart.contains('.')) {
    final parts = functionPart.split('.');
    if (parts.length >= 2) {
      className = parts.sublist(0, parts.length - 1).join('.');
      functionName = parts.last;
      type = '.';
    }
  }

  return StackFrame(
    file: filePath,
    line: lineNumber,
    function: functionName,
    className: className,
    type: type,
  );
}

/// Parse a single stack trace line into an EnhancedStackFrame
EnhancedStackFrame? _parseEnhancedStackLine(String line, int contextLines) {
  final basicFrame = _parseStackLine(line);
  if (basicFrame == null) return null;

  final file = basicFrame.file;
  final lineNumber = basicFrame.line;

  // Extract code snippet and detect vendor
  final codeSnippet = file != null
      ? extractCodeSnippet(file, lineNumber, contextLines)
      : <int, String>{};

  final isVendor = file != null ? _isVendorFrame(file) : false;

  return EnhancedStackFrame(
    file: file,
    line: lineNumber,
    function: basicFrame.function,
    className: basicFrame.className,
    type: basicFrame.type,
    codeSnippet: codeSnippet,
    isVendor: isVendor,
    isApplication: !isVendor,
  );
}

/// Extract code snippet from file around the specified line
Map<int, String> extractCodeSnippet(
  String filePath,
  int line, [
  int contextLines = 3,
]) {
  try {
    // Convert package URIs to file paths if needed
    final file = _resolveFilePath(filePath);
    if (file == null || !File(file).existsSync()) {
      return {};
    }

    final content = File(file).readAsLinesSync();
    if (content.isEmpty) return {};

    final startLine = (line - contextLines - 1).clamp(0, content.length);
    final endLine = (line + contextLines).clamp(0, content.length);

    final snippet = <int, String>{};
    for (var i = startLine; i < endLine; i++) {
      snippet[i + 1] = content[i];
    }

    return snippet;
  } catch (e) {
    // Silently fail and return empty snippet
    return {};
  }
}

/// Detect if a file path is from vendor/package code
bool _isVendorFrame(String filePath) {
  final normalizedPath = filePath.replaceAll('\\', '/');

  // Dart/Flutter vendor patterns
  const vendorPatterns = [
    '/packages/',
    '/.pub-cache/',
    '/flutter/packages/',
    '/flutter/bin/',
    'package:flutter/',
    'dart:',
  ];

  return vendorPatterns.any((pattern) => normalizedPath.contains(pattern));
}

/// Resolve package URI to file path
String? _resolveFilePath(String path) {
  // If it's already a file path, return it
  if (path.startsWith('/') || path.startsWith('file:///')) {
    return path.replaceFirst('file:///', '/');
  }

  // For package URIs, we can't reliably resolve them without pub's package config
  // In a real scenario, you'd use package_config package to resolve these
  if (path.startsWith('package:')) {
    // Return null for package URIs - we can't read them directly
    return null;
  }

  return path;
}
