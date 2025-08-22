class ChartData {
  final DateTime time;
  final double price;
  final double volume;
  final double? movingAverage;

  ChartData({
    required this.time,
    required this.price,
    required this.volume,
    this.movingAverage,
  });

  factory ChartData.fromJson(Map<String, dynamic> json) {
    return ChartData(
      time: DateTime.parse(json['time'] ?? DateTime.now().toIso8601String()),
      price: (json['price'] ?? 0.0).toDouble(),
      volume: (json['volume'] ?? 0.0).toDouble(),
      movingAverage: json['movingAverage']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time.toIso8601String(),
      'price': price,
      'volume': volume,
      'movingAverage': movingAverage,
    };
  }
}