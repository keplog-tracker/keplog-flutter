import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'types.dart';

/// HTTP transport for sending events to Keplog API
class Transport {
  final TransportConfig config;
  final http.Client _client;

  Transport(this.config) : _client = http.Client();

  /// Send an event to Keplog ingest endpoint
  ///
  /// Returns the event ID if successful, null otherwise
  ///
  /// This method fails silently to prevent SDK errors from affecting your app.
  /// Network errors, timeouts, and server issues are logged but don't throw.
  Future<String?> send(ErrorEvent event) async {
    try {
      final url = Uri.parse('${config.baseUrl}/api/ingest/v1/events');
      final headers = {
        'Content-Type': 'application/json',
        'X-Ingest-Key': config.ingestKey,
      };

      if (config.debug) {
        _debugLog('Sending event to $url (timeout: ${config.timeout}ms)');
        _debugLog('Payload: ${jsonEncode(event.toJson())}');
      }

      final response = await _client
          .post(
            url,
            headers: headers,
            body: jsonEncode(event.toJson()),
          )
          .timeout(
            Duration(milliseconds: config.timeout),
            onTimeout: () {
              throw TimeoutException(
                'Request timed out after ${config.timeout}ms',
                Duration(milliseconds: config.timeout),
              );
            },
          );

      if (config.debug) {
        _debugLog('Response status: ${response.statusCode}');
        _debugLog('Response body: ${response.body}');
      }

      if (response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 202) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;

        // Handle 202 (queued) response
        if (response.statusCode == 202) {
          if (config.debug) {
            _debugLog('Event queued successfully');
          }
          // Generate a temporary ID for queued events
          return 'queued_${DateTime.now().millisecondsSinceEpoch}';
        }

        final ingestResponse = IngestResponse.fromJson(responseData);

        if (config.debug) {
          _debugLog('Event sent successfully: ${ingestResponse.eventId}');
        }

        return ingestResponse.eventId;
      } else {
        _logError(
          'Failed to send event. Status: ${response.statusCode}, '
          'Body: ${response.body}',
        );
        return null;
      }
    } on TimeoutException catch (e) {
      _logError(
        'Timeout: Request to Keplog API exceeded ${config.timeout}ms. '
        'Check your network connection and server status.',
      );
      if (config.debug) {
        _debugLog('Timeout details: $e');
      }
      return null;
    } on http.ClientException catch (e) {
      _logError('Network error: ${e.message}');
      if (config.debug) {
        _debugLog('ClientException details: $e');
      }
      return null;
    } catch (e) {
      _logError('Error sending event: $e');
      if (config.debug) {
        _debugLog('Stack trace: ${StackTrace.current}');
      }
      return null;
    }
  }

  /// Close the HTTP client
  void close() {
    _client.close();
  }

  void _debugLog(String message) {
    if (config.debug) {
      print('[Keplog Transport] $message');
    }
  }

  void _logError(String message) {
    print('[Keplog Transport Error] $message');
  }
}
