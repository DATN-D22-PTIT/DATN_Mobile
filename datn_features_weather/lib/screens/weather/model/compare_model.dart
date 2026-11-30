class CompareMetricModel {
  final String metric;
  final double? yesterday;
  final double? today;
  final double? delta;

  const CompareMetricModel({
    required this.metric,
    this.yesterday,
    this.today,
    this.delta,
  });

  factory CompareMetricModel.fromJson(Map<String, dynamic> json) =>
      CompareMetricModel(
        metric: json['metric'] as String? ?? '',
        yesterday: (json['yesterday'] as num?)?.toDouble(),
        today: (json['today'] as num?)?.toDouble(),
        delta: (json['delta'] as num?)?.toDouble(),
      );
}

/// GET /forecast/compare-yesterday
class CompareModel {
  static const List<String> metricOrder = [
    'TEMP_AVG',
    'HUMIDITY_AVG',
    'PRECIP_TOTAL',
    'WIND_SPEED_AVG',
  ];

  final bool available;
  final List<CompareMetricModel> metrics;

  const CompareModel({required this.available, required this.metrics});

  factory CompareModel.fromJson(Map<String, dynamic> json) {
    final all = [
      for (final dynamic e in (json['metrics'] as List? ?? const []))
        CompareMetricModel.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
    return CompareModel(
      available: json['available'] as bool? ?? false,
      metrics: [
        for (final String code in metricOrder)
          ...all.where((m) => m.metric == code),
      ],
    );
  }

  bool get hasData => available && metrics.isNotEmpty;
}
