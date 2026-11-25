import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../weather/widgets/weather_bottom_nav.dart';

class DataAiScreen extends StatefulWidget {
  const DataAiScreen({super.key});

  @override
  State<DataAiScreen> createState() => _DataAiScreenState();
}

class _DataAiScreenState extends State<DataAiScreen> {
  final Dio _dio = DioClient.createDio();
  final Map<int, List<Map<String, dynamic>>> _cache = {};
  int _tab = 0;
  int _generation = 0;
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _summary = {};
  Map<String, dynamic> _engine = {};

  String tr(String vi, String en) => PersonalPreferences.instance.text(vi, en);
  List<String> get _tabs => [
        tr('Đầu vào', 'Input'),
        tr('Thực đo', 'Observed'),
        tr('Xuất file', 'Exports'),
        'Model AI',
        tr('Nguồn', 'Sources'),
      ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _dio.close();
    super.dispose();
  }

  Future<dynamic> _get(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(path);
    return response.data?['data'];
  }

  Future<void> _load() async {
    final tab = _tab;
    final generation = ++_generation;
    setState(() {
      _loading = tab != 1;
      _error = null;
    });
    if (tab == 1) return;
    try {
      final path = switch (tab) {
        0 => '/data/ingestions?page=0&size=20',
        2 => '/data/exports?page=0&size=20',
        3 => '/data/models',
        _ => '/data/sources',
      };
      final results = await Future.wait([
        _get(path),
        if (tab == 0) _get('/data/ingestions/summary'),
        if (tab == 3) _get('/data/models/engine'),
      ]);
      if (!mounted || generation != _generation) return;
      final data = results.first;
      final rows =
          data is List ? data : (data as Map?)?['items'] as List? ?? [];
      setState(() {
        _cache[tab] = rows
            .whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row))
            .toList();
        if (tab == 0)
          _summary = Map<String, dynamic>.from(results.last as Map? ?? {});
        if (tab == 3)
          _engine = Map<String, dynamic>.from(results.last as Map? ?? {});
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = e is DioException && e.response?.statusCode == 401
            ? tr('Dành cho Nhà nghiên cứu và Quản trị viên.',
                'Available to researchers and administrators.')
            : LocaleKeys.commonError;
      });
    } finally {
      if (mounted && generation == _generation)
        setState(() => _loading = false);
    }
  }

  void _later() => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('Phần thao tác chi tiết sẽ được bổ sung sau.',
            'Detailed actions will be added later.')),
      ));

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Scaffold(
      backgroundColor: ColorApp.accountBackground,
      bottomNavigationBar:
          const WeatherBottomNav(activeIndex: WeatherBottomNav.dataIndex),
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(tr('Dữ liệu & AI', 'Data & AI'),
                        style: OneUiText.accountTitle),
                    const SizedBox(height: 4),
                    Text(
                        tr('Tra cứu dữ liệu khí tượng', 'Explore weather data'),
                        style: const TextStyle(
                            fontSize: 12, color: ColorApp.navInactive)),
                  ])),
              IconButton(
                tooltip: tr('Làm mới', 'Refresh'),
                onPressed: _loading ? null : _load,
                icon:
                    const Icon(Icons.refresh_rounded, color: ColorApp.accountAccent),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _panel(Padding(
              padding: const EdgeInsets.all(4),
              child: Row(children: [
                for (int i = 0; i < _tabs.length; i++)
                  Expanded(
                      child: Semantics(
                    selected: _tab == i,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () {
                        if (_tab == i) return;
                        setState(() => _tab = i);
                        _load();
                      },
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 2, vertical: 10),
                        decoration: BoxDecoration(
                            color: _tab == i
                                ? ColorApp.accountIconTealBg
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11)),
                        child: Text(_tabs[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: _tab == i
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _tab == i
                                    ? ColorApp.accountAccent
                                    : ColorApp.navInactive)),
                      ),
                    ),
                  )),
              ]),
            )),
          ),
          const SizedBox(height: 8),
          Expanded(
              child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                if (_tab == 0 || _tab == 1)
                  Row(children: [
                    Expanded(
                        child: Text(tr('Tất cả khu vực', 'All regions'),
                            style: const TextStyle(
                                fontSize: 12, color: ColorApp.navInactive))),
                    TextButton.icon(
                        onPressed: _later,
                        icon: const Icon(Icons.tune_rounded, size: 17),
                        label: Text(tr('Bộ lọc', 'Filters'))),
                  ]),
                if (_tab == 2) ...[
                  FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: ColorApp.accountAccent,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                      onPressed: _later,
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: Text(
                          tr('Tạo yêu cầu xuất Excel', 'Create Excel export'))),
                  const SizedBox(height: 20),
                ],
                if (_loading)
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator())),
                if (!_loading && _error != null)
                  _message(Icons.cloud_off_rounded, _error!, retry: true),
                if (!_loading && _error == null) ...[
                  if (_tab == 0) _statistics(),
                  if (_tab == 3)
                    _panel(Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(children: [
                          const Icon(Icons.memory_rounded,
                              color: ColorApp.accountAccent),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                const Text('AI Engine',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 5),
                                Text(
                                    _engine['reachable'] == true
                                        ? tr('Đã kết nối', 'Connected')
                                        : tr('Chưa kết nối', 'Disconnected'),
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: ColorApp.navInactive)),
                              ])),
                        ]))),
                  const SizedBox(height: 20),
                  Text(
                      switch (_tab) {
                        0 => tr('Bản ghi thu thập', 'Ingestion records'),
                        1 => tr('Dữ liệu thực đo', 'Observations'),
                        2 => tr('Tệp xuất gần đây', 'Recent exports'),
                        3 => tr('Phiên bản model', 'Model versions'),
                        _ => tr('Nguồn dữ liệu', 'Data sources')
                      },
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  if (_tab == 1)
                    _message(
                        Icons.query_stats_rounded,
                        tr('Chọn khu vực và khoảng ngày để tra cứu',
                            'Choose a region and date range'),
                        subtitle: tr(
                            'Bộ lọc và biểu đồ sẽ được bổ sung ở phần chi tiết.',
                            'Filters and charts will be added in the detailed flow.'))
                  else if ((_cache[_tab] ?? []).isEmpty)
                    _message(Icons.inbox_outlined,
                        tr('Chưa có dữ liệu', 'No data yet'))
                  else
                    for (final item in _cache[_tab]!) ...[
                      _record(item),
                      const SizedBox(height: 12)
                    ],
                ],
              ],
            ),
          )),
        ]),
      ),
    );
  }

  Widget _panel(Widget child) => Container(
      decoration: BoxDecoration(
          color: ColorApp.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorApp.accountBorder)),
      child: child);

  Widget _statistics() {
    final states = _summary['byStatus'] as Map? ?? {};
    return _panel(Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        child: Row(children: [
          for (final entry in [
            (tr('Tổng', 'Total'), _summary['total']),
            (tr('Đã xử lý', 'Processed'), states['PROCESSED']),
            (tr('Thất bại', 'Failed'), states['FAILED'])
          ])
            Expanded(
                child: Column(children: [
              Text(entry.$1,
                  style: const TextStyle(fontSize: 11, color: ColorApp.navInactive)),
              const SizedBox(height: 8),
              Text('${entry.$2 ?? '—'}',
                  style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: ColorApp.accountAccent))
            ])),
        ])));
  }

  Widget _message(IconData icon, String title,
          {String? subtitle, bool retry = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Column(children: [
          Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                  color: ColorApp.accountIconTealBg, shape: BoxShape.circle),
              child: Icon(icon, size: 32, color: ColorApp.accountAccent)),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, height: 1.5, color: ColorApp.navInactive))
          ],
          if (retry)
            TextButton(onPressed: _load, child: Text(LocaleKeys.retry)),
        ]),
      );

  String _value(dynamic value) =>
      value == null || value.toString().isEmpty ? '—' : value.toString();
  String _date(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '—';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} · ${two(date.hour)}:${two(date.minute)}';
  }

  String _status(String status) => switch (status) {
        'PROCESSED' => tr('Đã xử lý', 'Processed'),
        'PROCESSING' || 'RUNNING' => tr('Đang xử lý', 'Processing'),
        'PENDING' => tr('Đang chờ', 'Pending'),
        'FAILED' || 'ERROR' => tr('Thất bại', 'Failed'),
        'COMPLETED' => tr('Hoàn tất', 'Completed'),
        'EXPIRED' => tr('Hết hạn', 'Expired'),
        'DEPLOYED' => tr('Đang triển khai', 'Deployed'),
        'DRAFT' => tr('Bản nháp', 'Draft'),
        'RETIRED' => tr('Đã ngừng', 'Retired'),
        'TESTING' => tr('Kiểm thử', 'Testing'),
        'TRAINING' => tr('Huấn luyện', 'Training'),
        'ACTIVE' => tr('Hoạt động', 'Active'),
        'INACTIVE' => tr('Tạm dừng', 'Inactive'),
        _ => _value(status),
      };

  Widget _record(Map<String, dynamic> item) {
    final criteria = item['criteria'] as Map? ?? {};
    final title = switch (_tab) {
      0 => _value(item['sourceName'] ?? item['sourceCode']),
      2 => switch (item['dataset'] ?? criteria['dataset']) {
          'OBSERVATIONS' => tr('Dữ liệu thực đo', 'Observations'),
          'INGESTIONS' => tr('Dữ liệu đầu vào', 'Ingestions'),
          'SIMULATION_RESULTS' => tr('Kết quả mô phỏng', 'Simulation results'),
          _ => tr('Tệp Excel', 'Excel export')
        },
      3 => '${_value(item['name'])} · ${_value(item['version'])}',
      _ => _value(item['name'] ?? item['code']),
    };
    final subtitle = switch (_tab) {
      0 => '${_value(item['regionName'])} · ${_value(item['dataType'])}',
      2 => '${tr('Số dòng', 'Rows')}: ${_value(item['rowCount'])}',
      3 =>
        '${_value(item['framework'])} · ${item['purpose'] == 'SIMULATION' ? tr('Mô phỏng', 'Simulation') : _value(item['purpose'])}',
      _ =>
        '${_value(item['connectionMethod'])} · ${_value(item['coverageArea'])}',
    };
    final status = item['status']?.toString() ?? '';
    final failed = ['FAILED', 'ERROR'].contains(status);
    final tone = failed ? Colors.red.shade700 : ColorApp.accountAccent;
    return _panel(Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 12, height: 1.5, color: ColorApp.navInactive)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: Text(
                    _date(item['collectedAt'] ??
                        item['createdAt'] ??
                        item['lastSyncAt']),
                    style:
                      const TextStyle(fontSize: 11, color: ColorApp.navInactive))),
            const SizedBox(width: 8),
            Flexible(
                child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: tone.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(_status(status),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tone)))),
          ]),
        ])));
  }
}
