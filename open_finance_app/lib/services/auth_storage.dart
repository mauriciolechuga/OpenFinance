/// Holds the authenticated session (JWT + client identity) for the app's lifetime.
///
/// NOTE: this is intentionally **in-memory only** — the session is lost when the
/// app process restarts, so the user logs in again on a cold start. Persisting the
/// token across restarts needs a native storage plugin (e.g. flutter_secure_storage),
/// which on Windows requires Developer Mode to build. The API here is deliberately
/// shaped so a persistent implementation can be dropped in later without changing
/// any callers.
class AuthStorage {
  AuthStorage._();

  /// Shared singleton used across the app.
  static final AuthStorage instance = AuthStorage._();

  String? _token;
  int? _clientId;
  String? _clientName;

  String? get token => _token;
  int? get clientId => _clientId;
  String? get clientName => _clientName;

  bool get isAuthenticated => _token != null;

  void saveSession({
    required String token,
    required int clientId,
    required String clientName,
  }) {
    _token = token;
    _clientId = clientId;
    _clientName = clientName;
  }

  void clear() {
    _token = null;
    _clientId = null;
    _clientName = null;
  }
}
