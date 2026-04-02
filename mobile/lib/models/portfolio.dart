class Portfolio {
  final int id;
  final String name;
  final String? description;
  final String currency;
  final String createdAt;
  final double? totalValue;
  final double? totalCost;
  final double? totalGainLoss;
  final double? totalGainLossPct;
  final int? holdingCount;

  const Portfolio({
    required this.id,
    required this.name,
    this.description,
    required this.currency,
    required this.createdAt,
    this.totalValue,
    this.totalCost,
    this.totalGainLoss,
    this.totalGainLossPct,
    this.holdingCount,
  });

  factory Portfolio.fromJson(Map<String, dynamic> json) => Portfolio(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        currency: json['currency'] ?? 'USD',
        createdAt: json['created_at'],
        totalValue: (json['total_value'] as num?)?.toDouble(),
        totalCost: (json['total_cost'] as num?)?.toDouble(),
        totalGainLoss: (json['total_gain_loss'] as num?)?.toDouble(),
        totalGainLossPct: (json['total_gain_loss_pct'] as num?)?.toDouble(),
        holdingCount: json['holding_count'],
      );
}

class Holding {
  final int id;
  final String symbol;
  final String? name;
  final String assetType;
  final double quantity;
  final double avgBuyPrice;
  final double currentPrice;
  final double currentValue;
  final double costBasis;
  final double gainLoss;
  final double gainLossPct;
  final double dayChangePct;

  const Holding({
    required this.id,
    required this.symbol,
    this.name,
    required this.assetType,
    required this.quantity,
    required this.avgBuyPrice,
    required this.currentPrice,
    required this.currentValue,
    required this.costBasis,
    required this.gainLoss,
    required this.gainLossPct,
    required this.dayChangePct,
  });

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
        id: json['id'],
        symbol: json['symbol'],
        name: json['name'],
        assetType: json['asset_type'],
        quantity: (json['quantity'] as num).toDouble(),
        avgBuyPrice: (json['avg_buy_price'] as num).toDouble(),
        currentPrice: (json['current_price'] as num?)?.toDouble() ?? 0,
        currentValue: (json['current_value'] as num?)?.toDouble() ?? 0,
        costBasis: (json['cost_basis'] as num?)?.toDouble() ?? 0,
        gainLoss: (json['gain_loss'] as num?)?.toDouble() ?? 0,
        gainLossPct: (json['gain_loss_pct'] as num?)?.toDouble() ?? 0,
        dayChangePct: (json['day_change_pct'] as num?)?.toDouble() ?? 0,
      );
}

class PerformanceData {
  final double totalValue;
  final double totalCost;
  final double totalGainLoss;
  final double totalGainLossPct;
  final int holdingCount;
  final Map<String, double> allocationBySymbol;
  final Map<String, double> allocationByType;

  const PerformanceData({
    required this.totalValue,
    required this.totalCost,
    required this.totalGainLoss,
    required this.totalGainLossPct,
    required this.holdingCount,
    required this.allocationBySymbol,
    required this.allocationByType,
  });

  factory PerformanceData.fromJson(Map<String, dynamic> json) => PerformanceData(
        totalValue: (json['total_value'] as num).toDouble(),
        totalCost: (json['total_cost'] as num).toDouble(),
        totalGainLoss: (json['total_gain_loss'] as num).toDouble(),
        totalGainLossPct: (json['total_gain_loss_pct'] as num).toDouble(),
        holdingCount: json['holding_count'],
        allocationBySymbol: Map<String, double>.from(
          (json['allocation_by_symbol'] as Map).map((k, v) => MapEntry(k, (v as num).toDouble())),
        ),
        allocationByType: Map<String, double>.from(
          (json['allocation_by_type'] as Map).map((k, v) => MapEntry(k, (v as num).toDouble())),
        ),
      );
}
