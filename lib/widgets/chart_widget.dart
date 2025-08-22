import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/chart_data.dart';

class ChartWidget extends StatelessWidget {
  final List<ChartData> chartData;
  final String selectedTimeframe;

  const ChartWidget({
    super.key,
    required this.chartData,
    required this.selectedTimeframe,
  });

  @override
  Widget build(BuildContext context) {
    if (chartData.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final spots = chartData.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.price);
    }).toList();

    final minPrice = chartData.map((e) => e.price).reduce((a, b) => a < b ? a : b);
    final maxPrice = chartData.map((e) => e.price).reduce((a, b) => a > b ? a : b);
    final priceRange = maxPrice - minPrice;
    final padding = priceRange * 0.1;

    final isPositive = chartData.last.price >= chartData.first.price;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (chartData.length - 1).toDouble(),
        minY: minPrice - padding,
        maxY: maxPrice + padding,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: priceRange / 4,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.withOpacity(0.3),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              getTitlesWidget: (value, meta) {
                return Text(
                  NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(value),
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: chartData.length / 4,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= chartData.length || value.toInt() < 0) {
                  return const Text('');
                }
                final time = chartData[value.toInt()].time;
                return Text(
                  _getTimeLabel(time),
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: isPositive ? Colors.green : Colors.red,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: (isPositive ? Colors.green : Colors.red).withOpacity(0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                final index = barSpot.x.toInt();
                if (index >= 0 && index < chartData.length) {
                  final data = chartData[index];
                  return LineTooltipItem(
                    '${NumberFormat.currency(symbol: '\$').format(data.price)}\n${DateFormat('MMM dd, HH:mm').format(data.time)}',
                    const TextStyle(color: Colors.white),
                  );
                }
                return null;
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  String _getTimeLabel(DateTime time) {
    switch (selectedTimeframe) {
      case '1D':
        return DateFormat('HH:mm').format(time);
      case '1W':
        return DateFormat('E').format(time);
      case '1M':
      case '3M':
        return DateFormat('MMM dd').format(time);
      case '1Y':
        return DateFormat('MMM').format(time);
      default:
        return DateFormat('HH:mm').format(time);
    }
  }
}