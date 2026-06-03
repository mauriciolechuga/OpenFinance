/// One account in a linked connection — from `GET /portfolio/accounts`.
class Account {
  final int accountId;
  final String name;
  final String type; // e.g. Chequing, Savings, Tfsa, Brokerage
  final String? subtype;
  final String currency;
  final double currentBalance;
  final double? availableBalance;

  Account({
    required this.accountId,
    required this.name,
    required this.type,
    this.subtype,
    required this.currency,
    required this.currentBalance,
    this.availableBalance,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      accountId: json['accountId'] as int,
      name: json['name'] as String,
      type: json['type'] as String,
      subtype: json['subtype'] as String?,
      currency: json['currency'] as String,
      currentBalance: (json['currentBalance'] as num).toDouble(),
      availableBalance: (json['availableBalance'] as num?)?.toDouble(),
    );
  }
}
