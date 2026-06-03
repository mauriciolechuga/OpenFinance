/// Result of a connection sync — from `POST /connections/exchange` and
/// `POST /connections/{id}/sync`.
class SyncResult {
  final int connectionId;
  final int accounts;
  final int holdings;
  final int transactions;
  final DateTime syncedAt;

  SyncResult({
    required this.connectionId,
    required this.accounts,
    required this.holdings,
    required this.transactions,
    required this.syncedAt,
  });

  factory SyncResult.fromJson(Map<String, dynamic> json) {
    return SyncResult(
      connectionId: json['connectionId'] as int,
      accounts: json['accounts'] as int,
      holdings: json['holdings'] as int,
      transactions: json['transactions'] as int,
      syncedAt: DateTime.parse(json['syncedAt'] as String),
    );
  }
}
