import 'package:open_finance_app/api/api_endpoints.dart';
import 'package:open_finance_app/models/auth_response.dart';
import 'package:open_finance_app/services/api_client.dart';
import 'package:open_finance_app/services/auth_storage.dart';

/// Handles login / signup against the anonymous auth endpoints and stores the
/// resulting session (JWT + client identity) via [AuthStorage]. Throws
/// [ApiException] on rejected credentials/validation so the UI can show the
/// backend's message.
class AuthService {
  AuthService({ApiClient? apiClient, AuthStorage? storage})
      : _api = apiClient ?? ApiClient.instance,
        _storage = storage ?? AuthStorage.instance;

  final ApiClient _api;
  final AuthStorage _storage;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final json = await _api.post(
      ApiEndpoints.login,
      body: {'email': email, 'password': password},
    );
    return _persist(AuthResponse.fromJson(json as Map<String, dynamic>));
  }

  Future<AuthResponse> signup({
    required String name,
    required String address,
    required String email,
    required String password,
  }) async {
    final json = await _api.post(
      ApiEndpoints.signup,
      body: {
        'name': name,
        'address': address,
        'email': email,
        'password': password,
      },
    );
    return _persist(AuthResponse.fromJson(json as Map<String, dynamic>));
  }

  void logout() => _storage.clear();

  AuthResponse _persist(AuthResponse auth) {
    _storage.saveSession(
      token: auth.token,
      clientId: auth.clientId,
      clientName: auth.clientName,
    );
    return auth;
  }
}
