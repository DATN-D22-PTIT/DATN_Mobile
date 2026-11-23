import 'package:datn_features_weather/screens/weather_map/model/map_advisory_model.dart';
import 'package:datn_features_weather/screens/weather_map/widgets/item_map_advisory.dart';
import 'package:datn_features_weather/screens/weather_map/widgets/map_advisory_filter_widget.dart';
import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:datn_features_weather/screens/weather_map/widgets/map_layer_popup_widget.dart';
import 'package:datn_features_weather/screens/weather_map/model/map_config_model.dart';
import 'package:datn_features_weather/screens/weather_map/repository/weather_map_repositories.dart';
import 'package:datn_features_weather/screens/weather_map/service/weather_map_service.dart';
import 'package:datn_features_weather/screens/weather_map/model/province_boundary_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'filters remain usable on a narrow mobile screen with larger text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    bool today = true, danger = false;
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
      data: const MediaQueryData(
          size: Size(320, 700), textScaler: TextScaler.linear(1.3)),
      child: Material(
          child: StatefulBuilder(
              builder: (context, setState) => Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: MapAdvisoryFilterWidget(
                        todayOnly: today,
                        dangerOnly: danger,
                        onTodayChanged: (value) =>
                            setState(() => today = value),
                        onDangerChanged: (value) =>
                            setState(() => danger = value),
                      ))))),
    )));
    await tester.tap(find.text(LocaleKeys.mapNext48));
    await tester.pumpAndSettle();
    expect(today, isFalse);
    await tester.tap(find.text(LocaleKeys.mapDangerOnly));
    await tester.pumpAndSettle();
    expect(danger, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('region tree expands and collapses its warning details inline',
      (tester) async {
    final items = [
      MapAdvisoryModel.fromJson({
        'regionCode': '40',
        'regionName': 'Nghệ An',
        'title': 'Gió mạnh',
        'type': 'STRONG_WIND',
        'level': 'WARNING',
        'from': '2026-11-23T07:00:00+07:00',
        'to': '2026-11-23T09:00:00+07:00',
      })
    ];
    bool expanded = false;
    await tester.pumpWidget(MaterialApp(
        home: Material(
            child: StatefulBuilder(
      builder: (_, setState) => ItemMapAdvisory(
          items: items,
          expanded: expanded,
          onToggle: () => setState(() => expanded = !expanded)),
    ))));
    expect(
        find.byWidgetPredicate(
            (w) => w is MapWebIcon && w.icon == MapWebIcons.chevronDown),
        findsOneWidget);
    expect(find.textContaining('23/11 07:00'), findsNothing);
    await tester.tap(find.text('Nghệ An'));
    await tester.pumpAndSettle();
    expect(
        find.byWidgetPredicate(
            (w) => w is MapWebIcon && w.icon == MapWebIcons.chevronUp),
        findsOneWidget);
    expect(find.textContaining('23/11 07:00'), findsOneWidget);
    await tester.tap(find.text('Nghệ An'));
    await tester.pumpAndSettle();
    expect(find.textContaining('23/11 07:00'), findsNothing);
  });
  test(
      'native warning markers keep geographic coordinates and share list filters',
      () {
    final repo = WeatherMapRepositories(WeatherMapService(Dio()));
    addTearDown(repo.dispose);
    repo.boundaries = ProvinceBoundariesModel.fromJson({
      'features': [
        {
          'properties': {
            'code': '40',
            'name': 'Nghệ An',
            'centroid': [104.9, 19.3]
          }
        },
        {
          'properties': {
            'code': '20',
            'name': 'Lạng Sơn',
            'centroid': [106.7, 21.8]
          }
        },
      ]
    });
    repo.advisories = MapAdvisoriesModel.fromJson({
      'items': [
        {'regionCode': '40', 'type': 'STRONG_WIND', 'level': 'WARNING'},
        {'regionCode': '40', 'type': 'HEAVY_RAIN', 'level': 'DANGER'},
        {'regionCode': '20', 'type': 'FOG', 'level': 'INFO'},
      ]
    });
    repo.setAdvisoryFilter(todayOnly: false);
    final features = repo.buildAdvisoryGeoJson()['features'] as List;
    expect(features, hasLength(1));
    expect(features.first['geometry']['coordinates'], [104.9, 19.3]);
    expect(features.first['properties']['icon'], 'advisory-HEAVY_RAIN-DANGER');
    repo.updateViewport(zoom: 4, bbox: [98, 3, 122, 25]);
    expect(repo.buildAdvisoryGeoJson()['features'], features);
    repo.setAdvisoryFilter(dangerOnly: true);
    expect(repo.buildAdvisoryGeoJson()['features'], hasLength(1));
    repo.setAdvisoryFilter(todayOnly: true);
    expect(repo.buildAdvisoryGeoJson()['features'], isEmpty);
  });

  testWidgets('native marker image uses the original warning SVG',
      (tester) async {
    final bytes = await tester.runAsync(
        () => mapAdvisoryMarkerImage(MapWebIcons.directions, danger: false));
    expect(bytes!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(bytes.length, greaterThan(100));
  });
  testWidgets('mobile layer menu contains exactly six selectable layers',
      (tester) async {
    String? selected;
    await tester.pumpWidget(MaterialApp(
        home: Material(
            child: Center(
                child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      child: MapLayerPopupWidget(
          layers: MapLayerCatalog.defaults,
          selectedKey: 'temp',
          onSelect: (key) => selected = key),
    )))));
    expect(MapLayerCatalog.defaults.map((layer) => layer.key),
        ['temp', 'rain', 'wind', 'cloud', 'thunder', 'uv']);
    expect(find.byType(InkWell), findsNWidgets(6));
    expect(find.text(LocaleKeys.mapLayerTemp), findsOneWidget);
    expect(find.text(LocaleKeys.mapLayerThunder), findsOneWidget);
    await tester.tap(find.text(LocaleKeys.mapLayerUv));
    expect(selected, 'uv');
    expect(tester.takeException(), isNull);
  });
}
