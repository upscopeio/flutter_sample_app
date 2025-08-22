import 'package:flutter/material.dart';
import '../services/isolate_service.dart';
import '../models/portfolio_item.dart';
import '../models/stock.dart';
import '../models/chart_data.dart';

class IsolateExamplesScreen extends StatefulWidget {
  const IsolateExamplesScreen({super.key});

  @override
  State<IsolateExamplesScreen> createState() => _IsolateExamplesScreenState();
}

class _IsolateExamplesScreenState extends State<IsolateExamplesScreen> {
  String _portfolioResult = 'Not calculated';
  String _chartDataResult = 'Not processed';
  String _technicalIndicatorsResult = 'Not calculated';
  String _sortingResult = 'Not sorted';
  bool _isLoading = false;

  final List<PortfolioItem> _samplePortfolio = [
    PortfolioItem(
      symbol: 'AAPL',
      name: 'Apple Inc.',
      shares: 100,
      currentPrice: 150.0,
      averagePrice: 140.0,
      purchaseDate: DateTime.now().subtract(const Duration(days: 30)),
    ),
    PortfolioItem(
      symbol: 'GOOGL',
      name: 'Alphabet Inc.',
      shares: 50,
      currentPrice: 2800.0,
      averagePrice: 2700.0,
      purchaseDate: DateTime.now().subtract(const Duration(days: 20)),
    ),
    PortfolioItem(
      symbol: 'TSLA',
      name: 'Tesla Inc.',
      shares: 25,
      currentPrice: 800.0,
      averagePrice: 750.0,
      purchaseDate: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  final List<Stock> _sampleStocks = List.generate(1000, (index) => 
    Stock(
      symbol: 'STOCK$index',
      name: 'Company $index',
      currentPrice: 100.0 + (index % 100),
      change: (index % 10) - 5.0,
      changePercent: ((index % 10) - 5.0) / 100.0,
      volume: 1000000 + (index * 1000),
      marketCap: (100.0 + (index % 100)) * (1000000 + (index * 1000)),
      sector: 'Technology',
    )
  );

  Future<void> _calculatePortfolioValue() async {
    setState(() {
      _isLoading = true;
      _portfolioResult = 'Calculating...';
    });

    try {
      final startTime = DateTime.now();
      final totalValue = await IsolateService.calculatePortfolioValue(_samplePortfolio);
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inMilliseconds;

      setState(() {
        _portfolioResult = 'Total Value: \$${totalValue.toStringAsFixed(2)} (${duration}ms)';
      });
    } catch (e) {
      setState(() {
        _portfolioResult = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _processChartData() async {
    setState(() {
      _isLoading = true;
      _chartDataResult = 'Processing...';
    });

    try {
      final rawData = List.generate(100, (index) => {
        'timestamp': DateTime.now().subtract(Duration(minutes: 100 - index)).toIso8601String(),
        'price': 100.0 + (index * 0.5) + (index % 10) - 5,
        'volume': 1000 + (index * 10),
      });

      final startTime = DateTime.now();
      final processedData = await IsolateService.processChartData(rawData);
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inMilliseconds;

      setState(() {
        _chartDataResult = 'Processed ${processedData.length} data points with moving averages (${duration}ms)';
      });
    } catch (e) {
      setState(() {
        _chartDataResult = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _calculateTechnicalIndicators() async {
    setState(() {
      _isLoading = true;
      _technicalIndicatorsResult = 'Calculating...';
    });

    try {
      final prices = List.generate(50, (index) => 100.0 + (index * 0.5) + (index % 10) - 5);
      
      final startTime = DateTime.now();
      final indicators = await IsolateService.calculateTechnicalIndicators(prices, 20);
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inMilliseconds;

      setState(() {
        _technicalIndicatorsResult = 'SMA: ${indicators['sma']?.toStringAsFixed(2)}, '
            'EMA: ${indicators['ema']?.toStringAsFixed(2)}, '
            'BB Upper: ${indicators['bollingerUpper']?.toStringAsFixed(2)} (${duration}ms)';
      });
    } catch (e) {
      setState(() {
        _technicalIndicatorsResult = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sortStocks() async {
    setState(() {
      _isLoading = true;
      _sortingResult = 'Sorting...';
    });

    try {
      final startTime = DateTime.now();
      final sortedStocks = await IsolateService.sortStocksByPerformance([..._sampleStocks]);
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inMilliseconds;

      setState(() {
        _sortingResult = 'Sorted ${sortedStocks.length} stocks by performance. '
            'Top performer: ${sortedStocks.first.symbol} (${sortedStocks.first.changePercent.toStringAsFixed(2)}%) (${duration}ms)';
      });
    } catch (e) {
      setState(() {
        _sortingResult = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Isolate Examples'),
        backgroundColor: const Color(0xFF2D2D2D),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Flutter Isolates Examples',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Isolates allow you to run Dart code in parallel without blocking the UI thread.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  _buildExampleCard(
                    'Portfolio Value Calculation',
                    'Calculate total portfolio value using isolate for heavy computation',
                    _portfolioResult,
                    _calculatePortfolioValue,
                  ),
                  const SizedBox(height: 16),
                  _buildExampleCard(
                    'Chart Data Processing',
                    'Process raw chart data and calculate moving averages in isolate',
                    _chartDataResult,
                    _processChartData,
                  ),
                  const SizedBox(height: 16),
                  _buildExampleCard(
                    'Technical Indicators',
                    'Calculate SMA, EMA, and Bollinger Bands using isolate',
                    _technicalIndicatorsResult,
                    _calculateTechnicalIndicators,
                  ),
                  const SizedBox(height: 16),
                  _buildExampleCard(
                    'Stock Sorting',
                    'Sort large dataset of stocks by performance using isolate',
                    _sortingResult,
                    _sortStocks,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExampleCard(
    String title,
    String description,
    String result,
    VoidCallback onPressed,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Text(
              'Result: $result',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isLoading ? null : onPressed,
              child: Text(_isLoading ? 'Processing...' : 'Run Example'),
            ),
          ],
        ),
      ),
    );
  }
}