/// Aggregate net worth — from `GET /portfolio/networth`.
class NetWorth {
  final int clientId;
  final double netWorth;
  final String currency;
  final DateTime timestamp;

  NetWorth({
    required this.clientId,
    required this.netWorth,
    required this.currency,
    required this.timestamp,
  });

  factory NetWorth.fromJson(Map<String, dynamic> json) {
    return NetWorth(
      clientId: json['clientId'] as int,
      netWorth: (json['netWorth'] as num).toDouble(),
      currency: json['currency'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
