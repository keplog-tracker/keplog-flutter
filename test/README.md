# Keplog Flutter SDK Tests

Comprehensive test suite for the Keplog Flutter SDK.

## Test Coverage

### 1. Breadcrumbs Tests (`breadcrumbs_test.dart`)

Tests for the `BreadcrumbManager` class:

- ✅ Adding breadcrumbs
- ✅ FIFO queue behavior when exceeding max limit
- ✅ Breadcrumb properties and serialization
- ✅ Getting all breadcrumbs
- ✅ Clearing breadcrumbs
- ✅ Count and empty state checks

### 2. Scope Tests (`scope_test.dart`)

Tests for the `Scope` class:

- ✅ Setting and getting context values
- ✅ Setting multiple contexts
- ✅ Removing and clearing context
- ✅ User management
- ✅ Context merging with local overrides
- ✅ Reserved key protection
- ✅ Error handling for forbidden keys

### 3. Serializer Tests (`serializer_test.dart`)

Tests for the `ErrorSerializer` class:

- ✅ Basic error serialization
- ✅ Exception class extraction
- ✅ Enhanced stack frames inclusion
- ✅ Context separation (system vs user-defined)
- ✅ Empty extra_context omission
- ✅ Breadcrumb inclusion
- ✅ Local context merging
- ✅ Allowed reserved keys in local context
- ✅ JSON serialization
- ✅ Handling different error types

### 4. Stack Trace Tests (`stack_trace_test.dart`)

Tests for stack trace utilities:

- ✅ Stack trace extraction from errors
- ✅ Parsing stack frames
- ✅ Enhanced frame parsing with vendor detection
- ✅ Code snippet extraction
- ✅ File boundary handling
- ✅ Vendor detection (Flutter packages, pub cache, dart:)
- ✅ Frame serialization to JSON
- ✅ Package URI handling

### 5. Client Tests (`client_test.dart`)

Tests for the `KeplogClient` class:

- ✅ Client initialization
- ✅ API key validation
- ✅ Default configuration values
- ✅ Error capturing with/without stack traces
- ✅ Custom context and error levels
- ✅ Message capturing
- ✅ Breadcrumb management
- ✅ Context management
- ✅ User management
- ✅ Scope clearing
- ✅ SDK enable/disable
- ✅ Reserved keys validation
- ✅ BeforeSend callback (modification and filtering)

### 6. Types Tests (`types_test.dart`)

Tests for core type definitions:

- ✅ Level enum values
- ✅ User serialization
- ✅ Breadcrumb serialization and auto-timestamp
- ✅ RequestInfo serialization
- ✅ ErrorEvent serialization
- ✅ IngestResponse parsing
- ✅ ErrorResponse parsing
- ✅ StackFrame serialization
- ✅ EnhancedStackFrame serialization

## Running Tests

### Run all tests

```bash
flutter test
```

### Run specific test file

```bash
flutter test test/breadcrumbs_test.dart
flutter test test/scope_test.dart
flutter test test/serializer_test.dart
flutter test test/stack_trace_test.dart
flutter test test/client_test.dart
flutter test test/types_test.dart
```

### Run with coverage

```bash
flutter test --coverage
```

### Generate coverage report

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## Test Organization

Tests are organized following Flutter's testing best practices:

- **Unit Tests**: All tests are unit tests focusing on individual components
- **Test Structure**: Using `group()` and `test()` for clear organization
- **Setup/Teardown**: Using `setUp()` and `tearDown()` for test isolation
- **Descriptive Names**: Clear, descriptive test names following "should..." pattern

## Test Dependencies

All test dependencies are managed in `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^5.4.4
  build_runner: ^2.4.7
```

## Coverage Goals

Target coverage: **>90%** for all core components

Current coverage areas:
- Core SDK functionality
- Context management and validation
- Error serialization
- Stack trace parsing
- Breadcrumb management
- User management
- Type serialization

## Notes

- Some tests may require file system access (for code snippet extraction)
- Network-related tests expect failures (no actual server running)
- Tests are designed to be fast and independent
- No external dependencies or mocking required for most tests

## Future Test Additions

- Integration tests with mock HTTP server
- Performance benchmarks
- Widget tests for Flutter integration
- End-to-end tests
