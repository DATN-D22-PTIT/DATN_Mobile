import 'package:datn_utilities/index.dart';

import 'map_weather_model.dart';

enum MapSelectionKind { province, commune, place, location }

class MapSelectionModel {
  final int token;
  final MapSelectionKind kind;
  final double lat;
  final double lon;
  final String title;
  final String? subtitle;
  final String? provinceCode;

  final String? communeCode;

  final String? specialZone;
  final WeatherMetricsModel? metrics;
  final DateTime? observedAt;
  final String? source;
  final bool loading;
  final bool outsideVietnam;

  const MapSelectionModel({
    required this.token,
    required this.kind,
    required this.lat,
    required this.lon,
    required this.title,
    this.subtitle,
    this.provinceCode,
    this.communeCode,
    this.specialZone,
    this.metrics,
    this.observedAt,
    this.source,
    this.loading = false,
    this.outsideVietnam = false,
  });

  bool get hasWeather => metrics?.temp != null || metrics?.humidity != null;

  MapSelectionModel copyWith({
    String? title,
    String? subtitle,
    String? provinceCode,
    String? communeCode,
    String? specialZone,
    WeatherMetricsModel? metrics,
    DateTime? observedAt,
    String? source,
    bool? loading,
    bool? outsideVietnam,
  }) {
    return MapSelectionModel(
      token: token,
      kind: kind,
      lat: lat,
      lon: lon,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      provinceCode: provinceCode ?? this.provinceCode,
      communeCode: communeCode ?? this.communeCode,
      specialZone: specialZone ?? this.specialZone,
      metrics: metrics ?? this.metrics,
      observedAt: observedAt ?? this.observedAt,
      source: source ?? this.source,
      loading: loading ?? this.loading,
      outsideVietnam: outsideVietnam ?? this.outsideVietnam,
    );
  }
}

class SovereigntyZone {
  final String code;
  final String name;
  final String subtitle;
  final String provinceCode;

  final List<double> bounds;

  final double lat;
  final double lon;

  const SovereigntyZone({
    required this.code,
    required this.name,
    required this.subtitle,
    required this.provinceCode,
    required this.bounds,
    required this.lat,
    required this.lon,
  });

  bool contains(double lat, double lon) =>
      lat >= bounds[0] &&
      lat <= bounds[2] &&
      lon >= bounds[1] &&
      lon <= bounds[3];
}

List<SovereigntyZone> get kSovereigntyZones => [
      SovereigntyZone(
        code: 'HOANG_SA',
        name: LocaleKeys.mapIslandHoangSa,
        subtitle: LocaleKeys.mapZoneHoangSa,
        provinceCode: '48',
        bounds: [15.5, 110.9, 17.4, 113.2],
        lat: 16.6,
        lon: 112.0,
      ),
      SovereigntyZone(
        code: 'TRUONG_SA',
        name: LocaleKeys.mapIslandTruongSa,
        subtitle: LocaleKeys.mapZoneTruongSa,
        provinceCode: '56',
        bounds: [6.5, 111.2, 12.0, 117.0],
        lat: 8.6,
        lon: 111.8,
      ),
    ];

SovereigntyZone? sovereigntyZoneAt(double lat, double lon) {
  for (final SovereigntyZone z in kSovereigntyZones) {
    if (z.contains(lat, lon)) return z;
  }
  return null;
}

SovereigntyZone? sovereigntyZoneByCode(String? code) {
  if (code == null) return null;
  for (final SovereigntyZone z in kSovereigntyZones) {
    if (z.code == code) return z;
  }
  return null;
}
