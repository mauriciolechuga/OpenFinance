/// One day's net-worth value — from `GET /portfolio/networth/history`.
class NetWorthPoint {
  final DateTime date;
  final double netWorth;
  final String currency;

  NetWorthPoint({
    required this.date,
    required this.netWorth,
    required this.currency,
  });

  factory NetWorthPoint.fromJson(Map<String, dynamic> json) {
    return NetWorthPoint(
      date: DateTime.parse(json['date'] as String),
      netWorth: (json['netWorth'] as num).toDouble(),
      currency: json['currency'] as String,
    );
  }
}

/// Net-worth-over-time series powering the analysis/charts screen — from
/// `GET /portfolio/networth/history`. Points are one-per-calendar-day, ascending.
class NetWorthHistory {
  final int clientId;
  final List<NetWorthPoint> points;
  final DateTime timestamp;

  NetWorthHistory({
    required this.clientId,
    required this.points,
    required this.timestamp,
  });

  factory NetWorthHistory.fromJson(Map<String, dynamic> json) {
    final rawPoints = (json['points'] as List<dynamic>?) ?? const [];
    return NetWorthHistory(
      clientId: json['clientId'] as int,
      points: rawPoints
          .map((e) => NetWorthPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  /// Currency of the series (taken from the latest point), defaulting to CAD
  /// when the series is empty.
  String get currency => points.isEmpty ? 'CAD' : points.last.currency;
}
