/// Cảnh báo KTTV từ cùng API mà bản web sử dụng.
class MapAdvisoryModel {
  final String regionCode, regionName, title, type, level, unit;
  final DateTime? from, to;
  final num? peakValue;

  const MapAdvisoryModel(
      {required this.regionCode,
      required this.regionName,
      required this.title,
      required this.type,
      required this.level,
      required this.unit,
      this.from,
      this.to,
      this.peakValue});

  factory MapAdvisoryModel.fromJson(Map<String, dynamic> json) =>
      MapAdvisoryModel(
          regionCode: json['regionCode'] as String? ?? '',
          regionName: json['regionName'] as String? ?? '',
          title: json['title'] as String? ?? json['type'] as String? ?? '',
          type: json['type'] as String? ?? '',
          level: json['level'] as String? ?? '',
          unit: json['unit'] as String? ?? '',
          peakValue: json['peakValue'] as num?,
          from: DateTime.tryParse(json['from']?.toString() ?? '')?.toLocal(),
          to: DateTime.tryParse(json['to']?.toString() ?? '')?.toLocal());

  int get rank => level == 'DANGER'
      ? 3
      : level == 'WARNING'
          ? 2
          : 1;

  bool overlapsToday(DateTime now) {
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    return from != null &&
        from!.isBefore(end) &&
        (to == null || to!.isAfter(start));
  }
}

class MapAdvisoriesModel {
  final DateTime? issuedAt;
  final List<MapAdvisoryModel> items;
  const MapAdvisoriesModel({this.issuedAt, this.items = const []});
  factory MapAdvisoriesModel.fromJson(Map<String, dynamic> json) =>
      MapAdvisoriesModel(
          issuedAt:
              DateTime.tryParse(json['issuedAt']?.toString() ?? '')?.toLocal(),
          items: (json['items'] as List? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(MapAdvisoryModel.fromJson)
              .where((item) => item.regionCode.isNotEmpty)
              .toList());

  Map<String, List<MapAdvisoryModel>> groups(
      {required bool todayOnly, required bool dangerOnly, DateTime? now}) {
    final filtered = items
        .where((item) =>
            (!todayOnly || item.overlapsToday(now ?? DateTime.now())) &&
            (!dangerOnly || item.level == 'DANGER'))
        .toList();
    filtered.sort((a, b) {
      final rank = b.rank.compareTo(a.rank);
      if (rank != 0) return rank;
      if (a.from == null) return b.from == null ? 0 : 1;
      if (b.from == null) return -1;
      return a.from!.compareTo(b.from!);
    });
    final result = <String, List<MapAdvisoryModel>>{};
    for (final item in filtered) {
      result.putIfAbsent(item.regionCode, () => []).add(item);
    }
    return result;
  }
}
