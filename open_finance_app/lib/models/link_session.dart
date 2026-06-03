/// Response from `POST /connections/link` — used to launch the provider flow.
///
/// With the backend's MockProvider the link is not a real external redirect; the
/// app proceeds straight to exchange. These fields are retained so a real
/// provider (Flinks/Plaid/SnapTrade) can drop in later.
class LinkSession {
  final String linkToken;
  final String linkUrl;
  final String provider;

  LinkSession({
    required this.linkToken,
    required this.linkUrl,
    required this.provider,
  });

  factory LinkSession.fromJson(Map<String, dynamic> json) {
    return LinkSession(
      linkToken: json['linkToken'] as String,
      linkUrl: json['linkUrl'] as String,
      provider: json['provider'] as String,
    );
  }
}
