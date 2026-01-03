import 'dart:io';
import 'package:flutter/foundation.dart';

/// Detect current environment
String detectEnvironment() {
  // Check for explicit environment variable
  final env = Platform.environment['KEPLOG_ENVIRONMENT'] ??
      Platform.environment['ENVIRONMENT'] ??
      Platform.environment['ENV'];

  if (env != null && env.isNotEmpty) {
    return env;
  }

  // Detect based on build mode
  if (kReleaseMode) {
    return 'production';
  } else if (kProfileMode) {
    return 'staging';
  } else {
    return 'development';
  }
}

/// Detect server/host name
String detectServerName() {
  try {
    // Try to get hostname
    final hostname = Platform.environment['HOSTNAME'] ??
        Platform.environment['COMPUTERNAME'];

    if (hostname != null && hostname.isNotEmpty) {
      return hostname;
    }

    // Try to get local hostname
    return Platform.localHostname;
  } catch (e) {
    return 'unknown';
  }
}

/// Detect release version
String? detectRelease() {
  return Platform.environment['KEPLOG_RELEASE'] ??
      Platform.environment['APP_VERSION'];
}

/// Get platform information
String getPlatformInfo() {
  return '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
}

/// Check if running in debug mode
bool isDebugMode() {
  return kDebugMode;
}

/// Check if running in release mode
bool isReleaseMode() {
  return kReleaseMode;
}

/// Check if running in profile mode
bool isProfileMode() {
  return kProfileMode;
}
