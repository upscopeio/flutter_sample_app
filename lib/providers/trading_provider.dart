import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/stock.dart';
import '../models/portfolio_item.dart';
import '../models/chart_data.dart';
import '../services/fake_data_service.dart';
import '../services/isolate_service.dart';

class TradingProvider with ChangeNotifier {
  List<Stock> _stocks = [];
  List<PortfolioItem> _portfolio = [];
  List<Stock> _watchlist = [];
  List<ChartData> _chartData = [];
  String _selectedTimeframe = '1D';
  Stock? _selectedStock;
  Timer? _updateTimer;
  bool _isLoading = false;

  List<Stock> get stocks => _stocks;
  List<PortfolioItem> get portfolio => _portfolio;
  List<Stock> get watchlist => _watchlist;
  List<ChartData> get chartData => _chartData;
  String get selectedTimeframe => _selectedTimeframe;
  Stock? get selectedStock => _selectedStock;
  bool get isLoading => _isLoading;

  double get totalPortfolioValue {
    return _portfolio.fold(0.0, (sum, item) => sum + item.totalValue);
  }

  Future<double> get totalPortfolioValueIsolate async {
    if (_portfolio.isEmpty) return 0.0;
    return await IsolateService.calculatePortfolioValue(_portfolio);
  }

  double get totalPortfolioGainLoss {
    return _portfolio.fold(0.0, (sum, item) => sum + item.gainLoss);
  }

  double get totalPortfolioGainLossPercent {
    final totalCost = _portfolio.fold(0.0, (sum, item) => sum + item.totalCost);
    if (totalCost == 0) return 0;
    return (totalPortfolioGainLoss / totalCost) * 100;
  }

  TradingProvider() {
    _initializeData();
    _startRealTimeUpdates();
  }

  void _initializeData() {
    _isLoading = true;
    notifyListeners();
    
    _stocks = FakeDataService.generateStocks(count: 20);
    _portfolio = FakeDataService.generatePortfolio(count: 8);
    _watchlist = _stocks.take(5).toList();
    
    if (_stocks.isNotEmpty) {
      _selectedStock = _stocks.first;
      _updateChartData();
    }
    
    _isLoading = false;
    notifyListeners();
  }

  void _startRealTimeUpdates() {
    _updateTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _updateStockPrices();
    });
  }

  void _updateStockPrices() {
    for (int i = 0; i < _stocks.length; i++) {
      _stocks[i] = FakeDataService.updateStockPrice(_stocks[i]);
    }
    
    for (int i = 0; i < _portfolio.length; i++) {
      final stock = _stocks.firstWhere(
        (s) => s.symbol == _portfolio[i].symbol,
        orElse: () => _stocks.first,
      );
      _portfolio[i] = PortfolioItem(
        symbol: _portfolio[i].symbol,
        name: _portfolio[i].name,
        shares: _portfolio[i].shares,
        averagePrice: _portfolio[i].averagePrice,
        currentPrice: stock.currentPrice,
        purchaseDate: _portfolio[i].purchaseDate,
      );
    }
    
    for (int i = 0; i < _watchlist.length; i++) {
      _watchlist[i] = FakeDataService.updateStockPrice(_watchlist[i]);
    }
    
    if (_selectedStock != null) {
      _selectedStock = FakeDataService.updateStockPrice(_selectedStock!);
      _addNewChartDataPoint();
    }
    
    notifyListeners();
  }

  void _addNewChartDataPoint() {
    if (_selectedStock != null && _chartData.isNotEmpty) {
      final lastDataPoint = _chartData.last;
      final newDataPoint = ChartData(
        time: DateTime.now(),
        price: _selectedStock!.currentPrice,
        volume: lastDataPoint.volume + (Random().nextDouble() * 10000),
      );
      
      _chartData.add(newDataPoint);
      
      if (_chartData.length > 200) {
        _chartData.removeAt(0);
      }
    }
  }

  void selectStock(Stock stock) {
    _selectedStock = stock;
    _updateChartData();
    notifyListeners();
  }

  void selectTimeframe(String timeframe) {
    _selectedTimeframe = timeframe;
    _updateChartData();
    notifyListeners();
  }

  void _updateChartData() {
    if (_selectedStock != null) {
      _chartData = FakeDataService.generateChartData(
        timeframe: _selectedTimeframe,
        basePrice: _selectedStock!.currentPrice,
      );
    }
  }

  Future<void> updateChartDataWithIsolate() async {
    if (_selectedStock == null) return;
    
    final rawData = List.generate(100, (index) => {
      'timestamp': DateTime.now().subtract(Duration(minutes: 100 - index)).toIso8601String(),
      'price': _selectedStock!.currentPrice + (Random().nextDouble() - 0.5) * 10,
      'volume': 1000 + (index * 10).toDouble(),
    });

    _chartData = await IsolateService.processChartData(rawData);
    notifyListeners();
  }

  void addToWatchlist(Stock stock) {
    if (!_watchlist.any((s) => s.symbol == stock.symbol)) {
      _watchlist.add(stock);
      notifyListeners();
    }
  }

  void removeFromWatchlist(String symbol) {
    _watchlist.removeWhere((stock) => stock.symbol == symbol);
    notifyListeners();
  }

  void buyStock(String symbol, int shares) {
    final stock = _stocks.firstWhere((s) => s.symbol == symbol);
    final existingItem = _portfolio.firstWhere(
      (item) => item.symbol == symbol,
      orElse: () => PortfolioItem(
        symbol: symbol,
        name: stock.name,
        shares: 0,
        averagePrice: 0,
        currentPrice: stock.currentPrice,
        purchaseDate: DateTime.now(),
      ),
    );

    if (existingItem.shares == 0) {
      _portfolio.add(PortfolioItem(
        symbol: symbol,
        name: stock.name,
        shares: shares,
        averagePrice: stock.currentPrice,
        currentPrice: stock.currentPrice,
        purchaseDate: DateTime.now(),
      ));
    } else {
      final totalShares = existingItem.shares + shares;
      final totalCost = (existingItem.shares * existingItem.averagePrice) + 
                       (shares * stock.currentPrice);
      final newAveragePrice = totalCost / totalShares;
      
      final index = _portfolio.indexOf(existingItem);
      _portfolio[index] = PortfolioItem(
        symbol: symbol,
        name: stock.name,
        shares: totalShares,
        averagePrice: newAveragePrice,
        currentPrice: stock.currentPrice,
        purchaseDate: existingItem.purchaseDate,
      );
    }
    notifyListeners();
  }

  void sellStock(String symbol, int shares) {
    final existingItem = _portfolio.firstWhere((item) => item.symbol == symbol);
    
    if (existingItem.shares <= shares) {
      _portfolio.removeWhere((item) => item.symbol == symbol);
    } else {
      final index = _portfolio.indexOf(existingItem);
      _portfolio[index] = PortfolioItem(
        symbol: existingItem.symbol,
        name: existingItem.name,
        shares: existingItem.shares - shares,
        averagePrice: existingItem.averagePrice,
        currentPrice: existingItem.currentPrice,
        purchaseDate: existingItem.purchaseDate,
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}