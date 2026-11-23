import 'package:flutter_test/flutter_test.dart';
import 'package:datn_features_weather/screens/weather_map/model/map_advisory_model.dart';

void main() {
  test('advisories match web grouping, severity and time filters', () {
    final data = MapAdvisoriesModel.fromJson({
      'issuedAt': '2026-11-23T08:00:00+07:00',
      'items': [
        {
          'regionCode': '01',
          'regionName': 'Hà Nội',
          'level': 'WARNING',
          'from': '2026-11-22T20:00:00+07:00',
          'to': '2026-11-23T12:00:00+07:00'
        },
        {
          'regionCode': '01',
          'regionName': 'Hà Nội',
          'level': 'DANGER',
          'from': '2026-11-23T10:00:00+07:00',
          'to': '2026-11-23T14:00:00+07:00'
        },
        {
          'regionCode': '48',
          'level': 'DANGER',
          'from': '2026-11-24T10:00:00+07:00',
          'to': '2026-11-24T14:00:00+07:00'
        },
        {
          'regionCode': '99',
          'level': 'WARNING',
          'from': '2026-11-22T10:00:00+07:00',
          'to': '2026-11-23T00:00:00+07:00'
        },
      ]
    });
    final now = DateTime(2026, 11, 23, 11);
    final today = data.groups(todayOnly: true, dangerOnly: false, now: now);
    if (today.length != 1 ||
        today['01']!.length != 2 ||
        today['01']!.first.level != 'DANGER')
      throw StateError('today/group/sort');
    if (data
            .groups(todayOnly: true, dangerOnly: true, now: now)['01']!
            .length !=
        1) throw StateError('danger');
    if (data.groups(todayOnly: false, dangerOnly: true, now: now).length != 2)
      throw StateError('48 hours');
    if (MapAdvisoriesModel.fromJson({}).items.isNotEmpty)
      throw StateError('empty');
  });
}
