import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trading_provider.dart';
import '../models/stock.dart';

class TradeScreen extends StatefulWidget {
  const TradeScreen({super.key});

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _quantityController = TextEditingController();
  Stock? _selectedStock;
  bool _isMarketOrder = true;
  final _limitPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _quantityController.dispose();
    _limitPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trade'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Buy'),
            Tab(text: 'Sell'),
          ],
        ),
      ),
      body: Consumer<TradingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildTradeForm(provider, true),
              _buildTradeForm(provider, false),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTradeForm(TradingProvider provider, bool isBuy) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStockSelector(provider),
          const SizedBox(height: 20),
          if (_selectedStock != null) ...[
            _buildStockInfo(_selectedStock!),
            const SizedBox(height: 20),
            _buildOrderTypeSelector(),
            const SizedBox(height: 20),
            _buildQuantityInput(),
            const SizedBox(height: 20),
            if (!_isMarketOrder) ...[
              _buildLimitPriceInput(),
              const SizedBox(height: 20),
            ],
            _buildOrderSummary(isBuy),
            const SizedBox(height: 20),
            if (!isBuy) _buildPortfolioInfo(provider),
            const SizedBox(height: 20),
            _buildTradeButton(provider, isBuy),
          ],
        ],
      ),
    );
  }

  Widget _buildStockSelector(TradingProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Stock',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<Stock>(
              value: _selectedStock,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Choose a stock to trade',
              ),
              items: provider.stocks.map((stock) {
                return DropdownMenuItem<Stock>(
                  value: stock,
                  child: Row(
                    children: [
                      Text(
                        stock.symbol,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(stock.name, overflow: TextOverflow.ellipsis)),
                      Text(
                        '\$${stock.currentPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (stock) {
                setState(() {
                  _selectedStock = stock;
                  _limitPriceController.text = stock?.currentPrice.toStringAsFixed(2) ?? '';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockInfo(Stock stock) {
    final formatter = NumberFormat.currency(symbol: '\$');
    final isPositive = stock.isPositive;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock.symbol,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  stock.name,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatter.format(stock.currentPrice),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Icon(
                      isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isPositive ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    Text(
                      '${formatter.format(stock.change)} (${stock.changePercent.toStringAsFixed(2)}%)',
                      style: TextStyle(
                        color: isPositive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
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

  Widget _buildOrderTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<bool>(
                    title: const Text('Market Order'),
                    subtitle: const Text('Execute immediately at current price'),
                    value: true,
                    groupValue: _isMarketOrder,
                    onChanged: (value) {
                      setState(() {
                        _isMarketOrder = value!;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<bool>(
                    title: const Text('Limit Order'),
                    subtitle: const Text('Execute at specified price or better'),
                    value: false,
                    groupValue: _isMarketOrder,
                    onChanged: (value) {
                      setState(() {
                        _isMarketOrder = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityInput() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quantity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter number of shares',
                suffixText: 'shares',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLimitPriceInput() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Limit Price',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _limitPriceController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter limit price',
                prefixText: '\$',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(bool isBuy) {
    if (_selectedStock == null || _quantityController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final price = _isMarketOrder 
        ? _selectedStock!.currentPrice 
        : double.tryParse(_limitPriceController.text) ?? 0;
    final total = quantity * price;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildSummaryRow('Quantity', '$quantity shares'),
            _buildSummaryRow('Price', '\$${price.toStringAsFixed(2)}'),
            _buildSummaryRow('Order Type', _isMarketOrder ? 'Market' : 'Limit'),
            const Divider(),
            _buildSummaryRow(
              'Total ${isBuy ? 'Cost' : 'Proceeds'}',
              '\$${total.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioInfo(TradingProvider provider) {
    if (_selectedStock == null) return const SizedBox.shrink();

    final portfolioItem = provider.portfolio
        .where((item) => item.symbol == _selectedStock!.symbol)
        .firstOrNull;

    if (portfolioItem == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'You don\'t own any ${_selectedStock!.symbol} shares',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Holdings',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildSummaryRow('Shares Owned', '${portfolioItem.shares}'),
            _buildSummaryRow('Average Price', '\$${portfolioItem.averagePrice.toStringAsFixed(2)}'),
            _buildSummaryRow('Current Value', '\$${portfolioItem.totalValue.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildTradeButton(TradingProvider provider, bool isBuy) {
    final canTrade = _selectedStock != null && 
                    _quantityController.text.isNotEmpty &&
                    int.tryParse(_quantityController.text) != null &&
                    int.parse(_quantityController.text) > 0;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isBuy ? Colors.green : Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: canTrade ? () => _executeTrade(provider, isBuy) : null,
        child: Text(
          '${isBuy ? 'Buy' : 'Sell'} ${_selectedStock?.symbol ?? 'Stock'}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _executeTrade(TradingProvider provider, bool isBuy) {
    final quantity = int.parse(_quantityController.text);
    final symbol = _selectedStock!.symbol;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${isBuy ? 'Buy' : 'Sell'} Order'),
          content: Text(
            'Are you sure you want to ${isBuy ? 'buy' : 'sell'} $quantity shares of $symbol?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isBuy ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (isBuy) {
                  provider.buyStock(symbol, quantity);
                } else {
                  provider.sellStock(symbol, quantity);
                }
                
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${isBuy ? 'Bought' : 'Sold'} $quantity shares of $symbol',
                    ),
                    backgroundColor: isBuy ? Colors.green : Colors.orange,
                  ),
                );
                
                setState(() {
                  _quantityController.clear();
                  _limitPriceController.clear();
                });
              },
              child: Text('Confirm ${isBuy ? 'Buy' : 'Sell'}'),
            ),
          ],
        );
      },
    );
  }
}