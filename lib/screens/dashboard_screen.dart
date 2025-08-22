import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/trading_provider.dart';
import '../widgets/stock_tile.dart';
import '../widgets/chart_widget.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trading Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh handled by provider timer
            },
          ),
        ],
      ),
      body: Consumer<TradingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPortfolioSummary(provider),
                const SizedBox(height: 20),
                _buildChartSection(provider),
                const SizedBox(height: 20),
                _buildMarketOverview(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPortfolioSummary(TradingProvider provider) {
    final formatter = NumberFormat.currency(symbol: '\$');
    final isPositive = provider.totalPortfolioGainLoss >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Portfolio Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Value', style: TextStyle(color: Colors.grey)),
                    Text(
                      formatter.format(provider.totalPortfolioValue),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Today\'s Change', style: TextStyle(color: Colors.grey)),
                    Text(
                      '${formatter.format(provider.totalPortfolioGainLoss)} (${provider.totalPortfolioGainLossPercent.toStringAsFixed(2)}%)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isPositive ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection(TradingProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  provider.selectedStock?.symbol ?? 'Select Stock',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (provider.selectedStock != null)
                  Text(
                    NumberFormat.currency(symbol: '\$').format(provider.selectedStock!.currentPrice),
                    style: const TextStyle(fontSize: 16),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _buildTimeframeSelector(provider),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: ChartWidget(
                chartData: provider.chartData,
                selectedTimeframe: provider.selectedTimeframe,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeframeSelector(TradingProvider provider) {
    final timeframes = ['1D', '1W', '1M', '3M', '1Y'];
    
    return Row(
      children: timeframes.map((timeframe) {
        final isSelected = provider.selectedTimeframe == timeframe;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelected ? Colors.blue : Colors.grey[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
            ),
            onPressed: () => provider.selectTimeframe(timeframe),
            child: Text(timeframe),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMarketOverview(TradingProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Market Overview',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.stocks.take(10).length,
          itemBuilder: (context, index) {
            final stock = provider.stocks[index];
            return StockTile(
              stock: stock,
              onTap: () => provider.selectStock(stock),
            );
          },
        ),
      ],
    );
  }
}