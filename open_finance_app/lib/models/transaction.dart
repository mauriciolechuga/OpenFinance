/// A normalized transaction — from `GET /portfolio/transactions`.
class Transaction {
  final int transactionId;
  final DateTime date;
  final double amount;
  final String currency;
  final String description;
  final String? category;
  final String type; // "Debit" or "Credit"

  Transaction({
    required this.transactionId,
    required this.date,
    required this.amount,
    required this.currency,
    required this.description,
    this.category,
    required this.type,
  });

  bool get isCredit => type.toLowerCase() == 'credit';

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      transactionId: json['transactionId'] as int,
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      description: json['description'] as String,
      category: json['category'] as String?,
      type: json['type'] as String,
    );
  }
}
