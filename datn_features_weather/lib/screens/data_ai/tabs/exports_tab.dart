import 'dart:async';

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../weather_map/model/province_boundary_model.dart';
import '../data_ai_service.dart';
import '../data_ai_widgets.dart';

const List<String> _activeStatuses = ['PENDING', 'RUNNING'];
const List<(String, String Function())> _metricOptions = [
  ('temp', _tTemp),
  ('humidity', _tHumidity),
  ('precipitation', _tRain),
  ('windSpeed', _tWind),
  ('pressure', _tPressure),
  ('cloudCover', _tCloud),
];
String _tTemp() => tr('Nhiệt độ', 'Temperature');
String _tHumidity() => tr('Độ ẩm', 'Humidity');
String _tRain() => tr('Lượng mưa', 'Precipitation');
String _tWind() => tr('Gió', 'Wind');
String _tPressure() => tr('Áp suất', 'Pressure');
String _tCloud() => tr('Mây', 'Cloud cover');

class ExportsTab extends StatefulWidget {
  const ExportsTab(
      {super.key,
      required this.service,
      required this.provinces,
      required this.isAdmin,
      required this.reloadSignal});
  final DataAiService service;
  final List<ProvinceModel> provinces;
  final bool isAdmin;

  final ValueNotifier<int> reloadSignal;

  @override
  State<ExportsTab> createState() => _ExportsTabState();
}

class _ExportsTabState extends State<ExportsTab> {
  static const Duration _poll = Duration(seconds: 3);

  late final Pager _pager = Pager((page, size) => widget.service.exports({
        'page': page,
        'size': size,
        if (widget.isAdmin && _all) 'all': true,
      }));
  Timer? _timer;
  bool _all = false;
  Set<String> _activeIds = {};
  String? _downloading;

  // Biểu mẫu tạo yêu cầu.
  String _dataset = 'OBSERVATIONS';
  List<String> _regions = [];
  DateTimeRange? _range;
  List<String> _metrics = [];
  bool _submitting = false;
  bool _formOpen = false;

  @override
  void initState() {
    super.initState();
    widget.reloadSignal.addListener(_reload);
    _pager.addListener(_afterLoad);
    _pager.reload();
  }

  @override
  void dispose() {
    widget.reloadSignal.removeListener(_reload);
    _pager.removeListener(_afterLoad);
    _timer?.cancel();
    _pager.dispose();
    super.dispose();
  }

  void _reload() {
    if (mounted) _pager.reload();
  }

  bool _isActive(Map<String, dynamic> job) =>
      _activeStatuses.contains(job['status']);

  void _afterLoad() {
    if (_pager.loading || !mounted) return;
    for (final job in _pager.items) {
      if (job['status'] == 'COMPLETED' && _activeIds.contains(job['id'])) {
        toast(
            context,
            tr('File ${datasetLabel(exportCriteria(job)['dataset'])} đã sẵn sàng.',
                '${datasetLabel(exportCriteria(job)['dataset'])} file is ready.'));
      }
    }
    _activeIds = {
      for (final job in _pager.items)
        if (_isActive(job)) '${job['id']}'
    };
    _timer?.cancel();
    if (_activeIds.isNotEmpty) {
      _timer = Timer(_poll, () {
        if (mounted) _pager.reload();
      });
    }
  }

  Future<void> _pickRegions() async {
    final List<String>? picked = await pickFromList(context,
        title: tr('Tỉnh / thành', 'Provinces'),
        options: [for (final p in widget.provinces) (p.code, p.name)],
        selected: _regions,
        multi: true);
    if (picked != null) setState(() => _regions = picked);
  }

  Future<void> _pickMetrics() async {
    final List<String>? picked = await pickFromList(context,
        title: tr('Chỉ số', 'Metrics'),
        options: [for (final m in _metricOptions) (m.$1, m.$2())],
        selected: _metrics,
        multi: true);
    if (picked != null) setState(() => _metrics = picked);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await widget.service.createExport({
        'dataset': _dataset,
        if (_regions.isNotEmpty) 'regionCodes': _regions,
        ...DataAiService.rangeParams(_range),
        if (_dataset == 'OBSERVATIONS' && _metrics.isNotEmpty)
          'metrics': _metrics,
      });
      if (!mounted) return;
      toast(context, tr('Đã tạo yêu cầu xuất', 'Export requested'));
      setState(() => _formOpen = false);
      _pager.reload();
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _download(Map<String, dynamic> job) async {
    final String id = '${job['id']}';
    setState(() => _downloading = id);
    try {
      final file = await widget.service
          .downloadExport(id, dataset: '${exportCriteria(job)['dataset']}');
      final String? saved = await DownloadSaver.save(
          file, file.uri.pathSegments.last,
          mime:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      if (saved == null) {
        await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
      } else if (mounted) {
        toast(context, tr('Đã lưu vào Tải xuống: $saved', 'Saved to Downloads: $saved'));
      }
    } catch (e) {
      if (mounted) {
        toast(context, errorText(e));
        _pager.reload();
      }
    } finally {
      if (mounted) setState(() => _downloading = null);
    }
  }

  String _regionsText(List codes) {
    if (codes.isEmpty) return tr('Tất cả tỉnh / thành', 'All provinces');
    if (codes.length > 1) {
      return tr('${codes.length} tỉnh / thành', '${codes.length} provinces');
    }
    return widget.provinces
            .where((p) => p.code == codes.first)
            .map((p) => p.name)
            .firstOrNull ??
        '${codes.first}';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _pager.reload,
      child: ListenableBuilder(
        listenable: _pager,
        builder: (_, __) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            if (!_formOpen)
              FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: ColorApp.accountAccent,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  onPressed: () => setState(() => _formOpen = true),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(
                      tr('Tạo yêu cầu xuất Excel', 'Create Excel export')))
            else
              _form(),
            SectionTitle(tr('Tệp xuất gần đây', 'Recent exports')),
            if (widget.isAdmin)
              SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: ColorApp.accountAccent,
                  title: Text(tr('Của mọi người dùng', 'Everyone\'s exports'),
                      style: const TextStyle(fontSize: 13)),
                  value: _all,
                  onChanged: (v) {
                    setState(() => _all = v);
                    _pager.reload();
                  }),
            ..._jobs(),
          ],
        ),
      ),
    );
  }

  Widget _form() => panel(Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('Yêu cầu xuất mới', 'New export'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                  value: 'OBSERVATIONS',
                  label: Text(datasetLabel('OBSERVATIONS'),
                      style: const TextStyle(fontSize: 12))),
              ButtonSegment(
                  value: 'INGESTIONS',
                  label: Text(datasetLabel('INGESTIONS'),
                      style: const TextStyle(fontSize: 12))),
            ],
            selected: {_dataset},
            onSelectionChanged: (s) => setState(() => _dataset = s.first),
          ),
          const SizedBox(height: 12),
          PickerField(
              label: tr('Tỉnh / thành (bỏ trống = tất cả)',
                  'Provinces (empty = all)'),
              value: _regionsText(_regions),
              icon: Icons.location_on_outlined,
              onTap: widget.provinces.isEmpty ? null : _pickRegions),
          const SizedBox(height: 10),
          AppDateRangeField(
              label: tr('Khoảng ngày (bỏ trống = toàn bộ)',
                  'Date range (empty = all)'),
              hintText: tr('Toàn bộ', 'All dates'),
              value: _range,
              lastDate: DateTime.now(),
              onChanged: (r) => setState(() => _range = r)),
          if (_range != null)
            Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: () => setState(() => _range = null),
                    child: Text(tr('Bỏ chọn ngày', 'Clear dates')))),
          if (_dataset == 'OBSERVATIONS') ...[
            const SizedBox(height: 10),
            PickerField(
                label: tr('Chỉ số (bỏ trống = tất cả)', 'Metrics (empty = all)'),
                value: _metrics.isEmpty
                    ? tr('Tất cả chỉ số', 'All metrics')
                    : _metricOptions
                        .where((m) => _metrics.contains(m.$1))
                        .map((m) => m.$2())
                        .join(', '),
                icon: Icons.tune_rounded,
                onTap: _pickMetrics),
          ],
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed:
                        _submitting ? null : () => setState(() => _formOpen = false),
                    child: Text(tr('Hủy', 'Cancel')))),
            const SizedBox(width: 10),
            Expanded(
                child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: ColorApp.accountAccent),
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(tr('Tạo yêu cầu', 'Create')))),
          ]),
        ]),
      ));

  List<Widget> _jobs() {
    if (_pager.loading && _pager.items.isEmpty) {
      return const [
        Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()))
      ];
    }
    if (_pager.error != null && _pager.items.isEmpty) {
      return [
        EmptyMessage(Icons.cloud_off_rounded, errorText(_pager.error!),
            onRetry: _pager.reload)
      ];
    }
    if (_pager.items.isEmpty) {
      return [
        EmptyMessage(Icons.inbox_outlined,
            tr('Chưa có yêu cầu xuất nào', 'No exports yet'))
      ];
    }
    return [
      for (final job in _pager.items) _jobCard(job),
      PagerFooter(_pager),
    ];
  }

  Widget _jobCard(Map<String, dynamic> job) {
    final Map<String, dynamic> c = exportCriteria(job);
    final String status = '${job['status'] ?? ''}';
    final DateTime? from = DateTime.tryParse('${c['from']}')?.toLocal();
    final DateTime? to = DateTime.tryParse('${c['to']}')?.toLocal();
    final String range = from == null && to == null
        ? tr('Mọi ngày', 'All dates')
        : '${from == null ? '…' : fmtDate(from)} – ${to == null ? '…' : fmtDate(to)}';
    final String detail = c['sessionId'] != null
        ? '${tr('Phiên', 'Session')} ${c['sessionId']}'
        : '${_regionsText(c['regionCodes'] as List? ?? [])} · $range';
    return panel(
        margin: const EdgeInsets.only(bottom: 12),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(datasetLabel(c['dataset']),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(detail,
                style: const TextStyle(
                    fontSize: 12, height: 1.5, color: ColorApp.navInactive)),
            if (_all && (job['requestedByName'] ?? job['requestedBy']) != null)
              Text('${tr('Người yêu cầu', 'Requested by')}: ${job['requestedByName'] ?? job['requestedBy']}',
                  style: const TextStyle(
                      fontSize: 12, color: ColorApp.navInactive)),
            if (job['rowCount'] != null)
              Text('${tr('Số dòng', 'Rows')}: ${fmtNum(job['rowCount'] as num?)}',
                  style: const TextStyle(
                      fontSize: 12, color: ColorApp.navInactive)),
            if ((job['errorMessage'] as String?)?.isNotEmpty ?? false)
              Text(job['errorMessage'] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Colors.red.shade700)),
            if (status == 'COMPLETED' && job['expiresAt'] != null)
              Text('${tr('Hết hạn', 'Expires')}: ${fmtDateTime(job['expiresAt'])}',
                  style: const TextStyle(
                      fontSize: 11, color: ColorApp.navInactive)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: Text(fmtDateTime(job['createdAt']),
                      style: const TextStyle(
                          fontSize: 11, color: ColorApp.navInactive))),
              if (status == 'COMPLETED')
                IconButton(
                    tooltip: tr('Tải về', 'Download'),
                    visualDensity: VisualDensity.compact,
                    onPressed: _downloading != null ? null : () => _download(job),
                    icon: _downloading == '${job['id']}'
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.download_rounded,
                            color: ColorApp.accountAccent)),
              StatusPill(status),
            ]),
          ]),
        ));
  }
}
