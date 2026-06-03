/// Response from `POST /authentication/login` and `/signup`.
///
/// The backend serializes camelCase, so the JSON keys are `clientId`,
/// `clientName`, and `token` (the JWT used for all subsequent requests).
class AuthResponse {
  final int clientId;
  final String clientName;
  final String token;

  AuthResponse({
    required this.clientId,
    required this.clientName,
    required this.token,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      clientId: json['clientId'] as int,
      clientName: json['clientName'] as String,
      token: json['token'] as String,
    );
  }
}
