class PortfolioItem {
  final String symbol;
  final String name;
  final int shares;
  final double averagePrice;
  final double currentPrice;
  final DateTime purchaseDate;

  PortfolioItem({
    required this.symbol,
    required this.name,
    required this.shares,
    required this.averagePrice,
    required this.currentPrice,
    required this.purchaseDate,
  });

  double get totalValue => shares * currentPrice;
  double get totalCost => shares * averagePrice;
  double get gainLoss => totalValue - totalCost;
  double get gainLossPercent => ((currentPrice - averagePrice) / averagePrice) * 100;
  bool get isProfit => gainLoss >= 0;

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      shares: json['shares'] ?? 0,
      averagePrice: (json['averagePrice'] ?? 0.0).toDouble(),
      currentPrice: (json['currentPrice'] ?? 0.0).toDouble(),
      purchaseDate: DateTime.parse(json['purchaseDate'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'shares': shares,
      'averagePrice': averagePrice,
      'currentPrice': currentPrice,
      'purchaseDate': purchaseDate.toIso8601String(),
    };
  }
}