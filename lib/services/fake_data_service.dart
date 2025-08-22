import 'dart:math' as math;
import 'dart:math';
import '../models/stock.dart';
import '../models/portfolio_item.dart';
import '../models/chart_data.dart';

class FakeDataService {
  static final Random _random = Random();
  
  static final List<String> _stockSymbols = [
    'AAPL', 'GOOGL', 'MSFT', 'AMZN', 'TSLA', 'META', 'NFLX', 'NVDA', 
    'AMD', 'INTC', 'ORCL', 'CRM', 'ADBE', 'PYPL', 'UBER', 'SPOT'
  ];
  
  static final List<String> _stockNames = [
    'Apple Inc.', 'Alphabet Inc.', 'Microsoft Corp.', 'Amazon.com Inc.', 
    'Tesla Inc.', 'Meta Platforms Inc.', 'Netflix Inc.', 'NVIDIA Corp.',
    'Advanced Micro Devices', 'Intel Corp.', 'Oracle Corp.', 'Salesforce Inc.',
    'Adobe Inc.', 'PayPal Holdings', 'Uber Technologies', 'Spotify Technology'
  ];
  
  static final List<String> _sectors = [
    'Technology', 'Consumer Discretionary', 'Communication Services', 
    'Healthcare', 'Financials', 'Energy'
  ];

  static List<Stock> generateStocks({int count = 20}) {
    final stocks = <Stock>[];
    
    for (int i = 0; i < count; i++) {
      final basePrice = 50 + (_random.nextDouble() * 300);
      final change = (_random.nextDouble() - 0.5) * 20;
      final changePercent = (change / basePrice) * 100;
      
      stocks.add(Stock(
        symbol: _stockSymbols[i % _stockSymbols.length],
        name: _stockNames[i % _stockNames.length],
        currentPrice: basePrice + change,
        change: change,
        changePercent: changePercent,
        volume: (_random.nextDouble() * 10000000) + 1000000,
        marketCap: (_random.nextDouble() * 1000000000000) + 10000000000,
        sector: _sectors[_random.nextInt(_sectors.length)],
      ));
    }
    
    return stocks;
  }

  static List<PortfolioItem> generatePortfolio({int count = 5}) {
    final portfolio = <PortfolioItem>[];
    final stocks = generateStocks(count: count);
    
    for (int i = 0; i < count; i++) {
      final stock = stocks[i];
      final shares = _random.nextInt(100) + 1;
      final averagePrice = stock.currentPrice + (_random.nextDouble() - 0.5) * 20;
      
      portfolio.add(PortfolioItem(
        symbol: stock.symbol,
        name: stock.name,
        shares: shares,
        averagePrice: averagePrice,
        currentPrice: stock.currentPrice,
        purchaseDate: DateTime.now().subtract(Duration(days: _random.nextInt(365))),
      ));
    }
    
    return portfolio;
  }

  static List<ChartData> generateChartData({
    required String timeframe,
    double? basePrice,
  }) {
    final data = <ChartData>[];
    final now = DateTime.now();
    final price = basePrice ?? (100 + _random.nextDouble() * 200);
    
    int dataPoints;
    Duration interval;
    
    switch (timeframe) {
      case '1D':
        dataPoints = 100;
        interval = const Duration(minutes: 5);
        break;
      case '1W':
        dataPoints = 70;
        interval = const Duration(hours: 2);
        break;
      case '1M':
        dataPoints = 30;
        interval = const Duration(days: 1);
        break;
      case '3M':
        dataPoints = 90;
        interval = const Duration(days: 1);
        break;
      case '1Y':
        dataPoints = 365;
        interval = const Duration(days: 1);
        break;
      default:
        dataPoints = 100;
        interval = const Duration(minutes: 5);
    }
    
    double currentPrice = price;
    
    for (int i = dataPoints; i >= 0; i--) {
      final change = (_random.nextDouble() - 0.5) * 5;
      currentPrice += change;
      currentPrice = math.max(currentPrice, 1.0);
      
      data.add(ChartData(
        time: now.subtract(interval * i),
        price: currentPrice,
        volume: (_random.nextDouble() * 1000000) + 100000,
      ));
    }
    
    return data;
  }

  static Stock updateStockPrice(Stock stock) {
    final change = (_random.nextDouble() - 0.5) * 2;
    final newPrice = math.max(stock.currentPrice + change, 1.0);
    final priceChange = newPrice - stock.currentPrice;
    final percentChange = (priceChange / stock.currentPrice) * 100;
    
    return Stock(
      symbol: stock.symbol,
      name: stock.name,
      currentPrice: newPrice,
      change: stock.change + priceChange,
      changePercent: stock.changePercent + percentChange,
      volume: stock.volume + (_random.nextDouble() * 10000),
      marketCap: stock.marketCap,
      sector: stock.sector,
    );
  }
}