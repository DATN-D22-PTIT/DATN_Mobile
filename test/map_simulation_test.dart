import 'package:datn_features_weather/screens/weather_map/model/map_simulation_model.dart';
import 'package:datn_features_weather/screens/weather_map/model/map_weather_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const SimulationParamSpec temp = SimulationParamSpec(
      key: 'temperature', unit: '°C', kind: 'DELTA', min: -10, max: 10, step: 0.5);
  const SimulationParamSpec rain = SimulationParamSpec(
      key: 'precipitation', unit: '%', kind: 'PERCENT', min: -100, max: 200, step: 5);

  test('spec snaps to step and clamps to range', () {
    expect(temp.snap(2.3), 2.5);
    expect(temp.snap(42), 10);
    expect(rain.snap(-130), -100);
    expect(temp.contains(10.0), isTrue);
    expect(temp.contains(10.5), isFalse);
    expect(temp.formatAdjust(2), '+2.0 °C');
    expect(rain.formatAdjust(-15), '-15 %');
  });

  test('applied value: DELTA adds, PERCENT scales, physical clamps', () {
    expect(SimulationParam.temp.applied(23, temp, 2), 25);
    expect(SimulationParam.rain.applied(4, rain, 50), 6);
    expect(SimulationParam.rain.applied(4, rain, -100), 0);
    const SimulationParamSpec hum = SimulationParamSpec(
        key: 'humidity', unit: '%', kind: 'DELTA', min: -30, max: 30, step: 1);
    expect(SimulationParam.humidity.applied(97, hum, 10), 100);
  });

  test('draft keeps only non-zero adjustments', () {
    MapSimulationModel m = const MapSimulationModel(
        selectionToken: 1, regionCode: '25', placeName: 'Phú Thọ',
        base: WeatherMetricsModel());
    m = m.withAdjust(SimulationParam.temp, 2).withAdjust(SimulationParam.rain, 0);
    expect(m.toAdjustedParams(), {'temperature': 2.0});
    expect(m.cleared().hasChanges, isFalse);
  });

  test('series parsing sorts hours and converts wind to km/h for layers', () {
    final SimulationSeriesModel s = SimulationSeriesModel.fromJson({
      'regionCode': '25',
      'hours': [
        {'time': '2026-12-03T16:00:00Z', 'baseline': {'temp': 22}, 'predicted': {'temp': 24, 'windSpeed': 2}},
        {'time': '2026-12-03T15:00:00Z', 'baseline': {'temp': 23}, 'predicted': {'temp': 25}},
        {'time': 'bad'},
      ],
    });
    expect(s.hours.length, 2);
    expect(s.hours.first.predicted.temp, 25);
    expect(s.hours.last.predicted.byLayerField('windSpeed'), closeTo(7.2, 1e-9));
    expect(s.hours.last.predicted.byLayerField('uvIndex'), isNull);
  });

  test('session status helpers', () {
    final SimulationSessionModel s = SimulationSessionModel.fromJson(
        {'id': 'a', 'status': 'RUNNING', 'progress': 140});
    expect(s.isActive, isTrue);
    expect(s.progress, 100);
    expect(SimulationSessionModel.fromJson({'id': 'b', 'status': 'CANCELLED'}).isFailed, isTrue);
  });
}
