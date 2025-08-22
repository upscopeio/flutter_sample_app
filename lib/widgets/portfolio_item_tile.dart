import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/portfolio_item.dart';

class PortfolioItemTile extends StatelessWidget {
  final PortfolioItem portfolioItem;

  const PortfolioItemTile({
    super.key,
    required this.portfolioItem,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '\$');
    final isProfit = portfolioItem.isProfit;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      portfolioItem.symbol,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      portfolioItem.name,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatter.format(portfolioItem.totalValue),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          isProfit ? Icons.arrow_upward : Icons.arrow_downward,
                          color: isProfit ? Colors.green : Colors.red,
                          size: 16,
                        ),
                        Text(
                          '${formatter.format(portfolioItem.gainLoss)} (${portfolioItem.gainLossPercent.toStringAsFixed(2)}%)',
                          style: TextStyle(
                            color: isProfit ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoColumn('Shares', portfolioItem.shares.toString()),
                _buildInfoColumn('Avg Price', formatter.format(portfolioItem.averagePrice)),
                _buildInfoColumn('Current Price', formatter.format(portfolioItem.currentPrice)),
                _buildInfoColumn('Purchase Date', DateFormat('MMM dd, yyyy').format(portfolioItem.purchaseDate)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}