import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../account/widgets/account_select_field.dart';
import '../../weather_map/model/province_boundary_model.dart';
import '../data_ai_service.dart';
import '../data_ai_widgets.dart';
import '../widgets/app_line_chart.dart';

class _Metric {
  const _Metric(this.key, this.color);
  final String key;
  final Color color;

  String get label => switch (key) {
        'temp' => tr('Nhiệt độ', 'Temperature'),
        'humidity' => tr('Độ ẩm', 'Humidity'),
        'precipitation' => tr('Lượng mưa', 'Precipitation'),
        'windSpeed' => tr('Gió', 'Wind'),
        'pressure' => tr('Áp suất', 'Pressure'),
        _ => tr('Mây', 'Cloud cover'),
      };

  /// Giá trị hiển thị (đổi đơn vị theo tùy chọn người dùng) hoặc null.
  double? value(Map<String, dynamic> row) {
    final num? v = row[key] as num?;
    if (v == null) return null;
    final PersonalPreferences p = PersonalPreferences.instance;
    return switch (key) {
      'temp' => p.temperature(v),
      'windSpeed' => p.windFromMs(v),
      _ => v.toDouble(),
    };
  }

  String get unit => switch (key) {
        'temp' => PersonalPreferences.instance.temperatureUnit,
        'humidity' || 'cloudCover' => '%',
        'precipitation' => 'mm',
        'windSpeed' => PersonalPreferences.instance.windLabel,
        _ => 'hPa',
      };

  int get digits => key == 'humidity' || key == 'cloudCover' ? 0 : 1;

  String text(Map<String, dynamic> row) {
    final double? v = value(row);
    return v == null ? '—' : '${fmtNum(v, digits)} $unit';
  }
}

const List<_Metric> _metrics = [
  _Metric('temp', Color(0xFFE5732F)),
  _Metric('humidity', Color(0xFF2B8CBE)),
  _Metric('precipitation', Color(0xFF3F51B5)),
  _Metric('windSpeed', Color(0xFF2E9E8F)),
  _Metric('pressure', Color(0xFF8E5BB8)),
  _Metric('cloudCover', Color(0xFF7A8794)),
];

const int _maxDays = 31;

class ObservationsTab extends StatefulWidget {
  const ObservationsTab(
      {super.key,
      required this.service,
      required this.provinces,
      required this.onExportCreated});
  final DataAiService service;
  final List<ProvinceModel> provinces;
  final VoidCallback onExportCreated;

  @override
  State<ObservationsTab> createState() => _ObservationsTabState();
}

class _ObservationsTabState extends State<ObservationsTab> {
  String? _region;
  late DateTimeRange _range = _defaultRange();
  String _granularity = 'HOURLY';
  _Metric _metric = _metrics.first;
  List<Map<String, dynamic>> _series = [];
  bool _seriesLoading = false;
  Object? _seriesError;
  int? _active;
  bool _exporting = false;
  late final Pager _pager = Pager((page, size) => widget.service
      .observations({..._query, 'page': page, 'size': size}));

  static DateTimeRange _defaultRange() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return DateTimeRange(
        start: today.subtract(const Duration(days: 6)), end: today);
  }

  Map<String, dynamic> get _query => {
        'regionCode': _region,
        ...DataAiService.rangeParams(_range),
        'granularity': _granularity,
      };

  @override
  void initState() {
    super.initState();
    _pickDefaultRegion();
  }

  @override
  void didUpdateWidget(ObservationsTab old) {
    super.didUpdateWidget(old);
    if (_region == null) _pickDefaultRegion();
  }

  void _pickDefaultRegion() {
    if (widget.provinces.isEmpty || _region != null) return;
    _region = widget.provinces.first.code;
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  String? get _regionName => widget.provinces
      .where((p) => p.code == _region)
      .map((p) => p.name)
      .firstOrNull;

  Future<void> _search() async {
    if (_region == null) return;
    final Future<void> list = _pager.reload();
    setState(() {
      _seriesLoading = true;
      _seriesError = null;
      _active = null;
    });
    try {
      final List<Map<String, dynamic>> series =
          await widget.service.observationSeries(_query);
      if (mounted) setState(() => _series = series);
    } catch (e) {
      if (mounted) setState(() => _seriesError = e);
    } finally {
      if (mounted) setState(() => _seriesLoading = false);
    }
    await list;
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      await widget.service.createExport({
        'dataset': 'OBSERVATIONS',
        'regionCodes': [_region],
        ...DataAiService.rangeParams(_range),
      });
      if (!mounted) return;
      toast(context, tr('Đã tạo yêu cầu xuất', 'Export requested'));
      widget.onExportCreated();
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _label(Map<String, dynamic> row) {
    final DateTime? d =
        DateTime.tryParse('${row['observedAt']}')?.toLocal();
    if (d == null) return '';
    return _granularity == 'DAILY'
        ? '${two(d.day)}/${two(d.month)}'
        : '${two(d.day)}/${two(d.month)} ${two(d.hour)}h';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.provinces.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _search,
      child: ListenableBuilder(
        listenable: _pager,
        builder: (_, __) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: AccountSelectField(
                      label: tr('Tỉnh / thành', 'Province'),
                      value: _region ?? '',
                      items: [
                        for (final p in widget.provinces)
                          DropdownMenuItem(value: p.code, child: Text(p.name)),
                      ],
                      onChanged: (v) {
                        if (v == null || v == _region) return;
                        setState(() => _region = v);
                        _search();
                      })),
              const SizedBox(width: 10),
              Expanded(
                  child: AppDateRangeField(
                      label: tr('Khoảng ngày', 'Date range'),
                      value: _range,
                      lastDate: DateTime.now(),
                      maxDays: _maxDays,
                      onChanged: (r) {
                        if (r == null) return;
                        setState(() => _range = r);
                        _search();
                      })),
            ]),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'HOURLY', label: Text(tr('Theo giờ', 'Hourly'))),
                ButtonSegment(value: 'DAILY', label: Text(tr('Theo ngày', 'Daily'))),
              ],
              selected: {_granularity},
              onSelectionChanged: (s) {
                setState(() => _granularity = s.first);
                _search();
              },
            ),
            const SizedBox(height: 4),
            Text(
                tr('Tối đa $_maxDays ngày mỗi lần tra cứu.',
                    'Up to $_maxDays days per lookup.'),
                style: const TextStyle(
                    fontSize: 11, color: ColorApp.navInactive)),
            const SizedBox(height: 14),
            _chart(),
            SectionTitle(
              '${tr('Bản ghi', 'Records')} (${_pager.total})',
              trailing: TextButton.icon(
                  onPressed: _exporting || _pager.total == 0 ? null : _export,
                  icon: _exporting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.file_download_outlined, size: 18),
                  label: Text(tr('Xuất Excel', 'Export'))),
            ),
            ..._rows(),
          ],
        ),
      ),
    );
  }

  Widget _chart() {
    Widget body;
    if (_seriesLoading) {
      body = const SizedBox(
          height: 190, child: Center(child: CircularProgressIndicator()));
    } else if (_seriesError != null) {
      body = EmptyMessage(Icons.cloud_off_rounded, errorText(_seriesError!),
          onRetry: _search);
    } else if (_series.isEmpty) {
      body = SizedBox(
          height: 190,
          child: Center(
              child: Text(tr('Không có dữ liệu trong khoảng này',
                  'No data in this range'))));
    } else {
      body = AppLineChart(
        labels: [for (final r in _series) _label(r)],
        series: [
          ChartSeries(
              label: '${_metric.label} (${_metric.unit})',
              color: _metric.color,
              values: [for (final r in _series) _metric.value(r)]),
        ],
        activeIndex: _active,
        onSelectIndex: (i) => setState(() => _active = i),
      );
    }
    return panel(Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final m in _metrics)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(m.label),
                  selected: _metric == m,
                  selectedColor: ColorApp.accountIconTealBg,
                  onSelected: (_) => setState(() => _metric = m),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 10),
        body,
      ]),
    ));
  }

  List<Widget> _rows() {
    if (_pager.loading) {
      return const [
        Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()))
      ];
    }
    if (_pager.error != null && _pager.items.isEmpty) {
      return [
        EmptyMessage(Icons.cloud_off_rounded, errorText(_pager.error!),
            onRetry: _search)
      ];
    }
    if (_pager.items.isEmpty) {
      return [
        EmptyMessage(
            Icons.inbox_outlined, tr('Chưa có dữ liệu thực đo', 'No observations'))
      ];
    }
    return [
      for (final o in _pager.items)
        panel(
            margin: const EdgeInsets.only(bottom: 10),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        _granularity == 'DAILY'
                            ? fmtDate(
                                DateTime.parse('${o['observedAt']}').toLocal())
                            : fmtDateTime(o['observedAt']),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 18, runSpacing: 8, children: [
                      for (final m in _metrics)
                        SizedBox(
                          width: 92,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.label,
                                    style: const TextStyle(
                                        fontSize: 10,
                                        color: ColorApp.navInactive)),
                                Text(m.text(o),
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                              ]),
                        ),
                    ]),
                    if (o['sourceCode'] != null) ...[
                      const SizedBox(height: 8),
                      Text('${tr('Nguồn', 'Source')}: ${o['sourceCode']}',
                          style: const TextStyle(
                              fontSize: 11, color: ColorApp.navInactive)),
                    ],
                  ]),
            )),
      PagerFooter(_pager),
    ];
  }
}
