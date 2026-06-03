import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:open_finance_app/services/auth_storage.dart';

/// Thrown when the backend rejects the JWT (HTTP 401). Callers should route the
/// user back to the login screen.
class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException([this.message = 'Your session expired. Please log in again.']);
  @override
  String toString() => message;
}

/// Thrown for non-success responses other than 401. [message] is the backend's
/// error text when available (the API returns `{ "error": "..." }` or a
/// ProblemDetails `title`).
class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => message;
}

/// Single authenticated HTTP entry point for the whole app.
///
/// Injects `Authorization: Bearer <token>` (when a session exists) plus JSON
/// headers on every request, decodes JSON bodies, and converts a 401 into an
/// [UnauthorizedException] — clearing the stored session and invoking
/// [onUnauthorized] so the UI can bounce to login. No screen or service should
/// call `http` directly; everything goes through here.
class ApiClient {
  ApiClient({http.Client? client, AuthStorage? storage})
      : _client = client ?? http.Client(),
        _storage = storage ?? AuthStorage.instance;

  /// Shared singleton used by the app's services.
  static final ApiClient instance = ApiClient();

  final http.Client _client;
  final AuthStorage _storage;

  /// Invoked when any request returns 401 (after the session is cleared).
  /// Wired in `main.dart` to navigate to the login screen.
  void Function()? onUnauthorized;

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = _storage.token;
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String url) async {
    final response = await _client.get(Uri.parse(url), headers: _headers());
    return _decode(response);
  }

  Future<dynamic> post(String url, {Object? body}) async {
    final response = await _client.post(
      Uri.parse(url),
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode == 401) {
      _storage.clear();
      onUnauthorized?.call();
      throw UnauthorizedException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, _extractError(response));
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  String _extractError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        final value = decoded['error'] ?? decoded['title'] ?? decoded['detail'];
        if (value != null) return value.toString();
      }
    } catch (_) {
      // Fall through to the raw body / generic message.
    }
    return response.body.isNotEmpty
        ? response.body
        : 'Request failed (${response.statusCode})';
  }
}
