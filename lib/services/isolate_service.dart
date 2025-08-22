import 'dart:isolate';
import 'dart:async';
import 'dart:math';
import '../models/stock.dart';
import '../models/portfolio_item.dart';
import '../models/chart_data.dart';

class IsolateService {
  static Future<double> calculatePortfolioValue(List<PortfolioItem> items) async {
    final receivePort = ReceivePort();
    
    await Isolate.spawn(_calculatePortfolioValueIsolate, {
      'sendPort': receivePort.sendPort,
      'items': items,
    });
    
    final result = await receivePort.first as double;
    return result;
  }

  static void _calculatePortfolioValueIsolate(Map<String, dynamic> data) {
    final SendPort sendPort = data['sendPort'];
    final List<PortfolioItem> items = data['items'];
    
    double totalValue = 0.0;
    for (final item in items) {
      totalValue += item.shares * item.currentPrice;
    }
    
    sendPort.send(totalValue);
  }

  static Future<List<ChartData>> processChartData(List<Map<String, dynamic>> rawData) async {
    final receivePort = ReceivePort();
    
    await Isolate.spawn(_processChartDataIsolate, {
      'sendPort': receivePort.sendPort,
      'rawData': rawData,
    });
    
    final result = await receivePort.first as List<ChartData>;
    return result;
  }

  static void _processChartDataIsolate(Map<String, dynamic> data) {
    final SendPort sendPort = data['sendPort'];
    final List<Map<String, dynamic>> rawData = data['rawData'];
    
    final List<ChartData> processedData = [];
    
    for (int i = 0; i < rawData.length; i++) {
      final raw = rawData[i];
      
      double movingAverage = 0;
      if (i >= 4) {
        double sum = 0;
        for (int j = i - 4; j <= i; j++) {
          sum += rawData[j]['price'] as double;
        }
        movingAverage = sum / 5;
      } else {
        movingAverage = raw['price'] as double;
      }
      
      processedData.add(ChartData(
        time: DateTime.parse(raw['timestamp']),
        price: raw['price'],
        volume: raw['volume'],
        movingAverage: movingAverage,
      ));
    }
    
    sendPort.send(processedData);
  }

  static Future<Map<String, double>> calculateTechnicalIndicators(
    List<double> prices,
    int period,
  ) async {
    final receivePort = ReceivePort();
    
    await Isolate.spawn(_calculateTechnicalIndicatorsIsolate, {
      'sendPort': receivePort.sendPort,
      'prices': prices,
      'period': period,
    });
    
    final result = await receivePort.first as Map<String, double>;
    return result;
  }

  static void _calculateTechnicalIndicatorsIsolate(Map<String, dynamic> data) {
    final SendPort sendPort = data['sendPort'];
    final List<double> prices = data['prices'];
    final int period = data['period'];
    
    if (prices.length < period) {
      sendPort.send(<String, double>{});
      return;
    }
    
    double sma = 0;
    for (int i = prices.length - period; i < prices.length; i++) {
      sma += prices[i];
    }
    sma = sma / period;
    
    double variance = 0;
    for (int i = prices.length - period; i < prices.length; i++) {
      variance += (prices[i] - sma) * (prices[i] - sma);
    }
    variance = variance / period;
    
    final standardDeviation = sqrt(variance);
    
    final bollingerUpper = sma + (2 * standardDeviation);
    final bollingerLower = sma - (2 * standardDeviation);
    
    double ema = prices.first;
    final multiplier = 2.0 / (period + 1);
    for (int i = 1; i < prices.length; i++) {
      ema = (prices[i] * multiplier) + (ema * (1 - multiplier));
    }
    
    sendPort.send({
      'sma': sma,
      'ema': ema,
      'bollingerUpper': bollingerUpper,
      'bollingerLower': bollingerLower,
      'standardDeviation': standardDeviation,
    });
  }

  static Future<List<Stock>> sortStocksByPerformance(List<Stock> stocks) async {
    if (stocks.length < 100) {
      return stocks..sort((a, b) => b.changePercent.compareTo(a.changePercent));
    }
    
    final receivePort = ReceivePort();
    
    await Isolate.spawn(_sortStocksByPerformanceIsolate, {
      'sendPort': receivePort.sendPort,
      'stocks': stocks,
    });
    
    final result = await receivePort.first as List<Stock>;
    return result;
  }

  static void _sortStocksByPerformanceIsolate(Map<String, dynamic> data) {
    final SendPort sendPort = data['sendPort'];
    final List<Stock> stocks = data['stocks'];
    
    stocks.sort((a, b) => b.changePercent.compareTo(a.changePercent));
    
    sendPort.send(stocks);
  }
}