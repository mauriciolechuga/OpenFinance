/// A security position — from `GET /portfolio/holdings`.
class Holding {
  final int holdingId;
  final String symbol;
  final String securityName;
  final double quantity;
  final double lastPrice;
  final double marketValue;
  final double? costBasis;

  Holding({
    required this.holdingId,
    required this.symbol,
    required this.securityName,
    required this.quantity,
    required this.lastPrice,
    required this.marketValue,
    this.costBasis,
  });

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      holdingId: json['holdingId'] as int,
      symbol: json['symbol'] as String,
      securityName: json['securityName'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      lastPrice: (json['lastPrice'] as num).toDouble(),
      marketValue: (json['marketValue'] as num).toDouble(),
      costBasis: (json['costBasis'] as num?)?.toDouble(),
    );
  }
}
