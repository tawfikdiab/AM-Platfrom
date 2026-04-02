class Transaction {
  final int id;
  final String symbol;
  final String? name;
  final String assetType;
  final String transactionType;
  final double quantity;
  final double price;
  final double totalValue;
  final String timestamp;
  final String? notes;

  const Transaction({
    required this.id,
    required this.symbol,
    this.name,
    required this.assetType,
    required this.transactionType,
    required this.quantity,
    required this.price,
    required this.totalValue,
    required this.timestamp,
    this.notes,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'],
        symbol: json['symbol'],
        name: json['name'],
        assetType: json['asset_type'],
        transactionType: json['transaction_type'],
        quantity: (json['quantity'] as num).toDouble(),
        price: (json['price'] as num).toDouble(),
        totalValue: (json['total_value'] as num).toDouble(),
        timestamp: json['timestamp'],
        notes: json['notes'],
      );
}
