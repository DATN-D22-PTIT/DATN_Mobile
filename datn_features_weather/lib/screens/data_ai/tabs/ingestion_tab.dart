import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../account/widgets/account_select_field.dart';
import '../data_ai_service.dart';
import '../data_ai_widgets.dart';

class IngestionTab extends StatefulWidget {
  const IngestionTab(
      {super.key, required this.service, required this.onExportCreated});
  final DataAiService service;
  final VoidCallback onExportCreated;

  @override
  State<IngestionTab> createState() => _IngestionTabState();
}

class _IngestionTabState extends State<IngestionTab> {
  static const List<String> _statuses = [
    'PENDING',
    'PROCESSING',
    'PROCESSED',
    'FAILED'
  ];

  late final Pager _pager = Pager((page, size) => widget.service.ingestions({
        ..._query,
        'page': page,
        'size': size,
      }));
  Map<String, dynamic> _summary = {};
  Object? _summaryError;
  List<Map<String, dynamic>> _sources = [];
  String? _status;
  String? _source;
  DateTimeRange? _range;
  bool _exporting = false;

  Map<String, dynamic> get _query => {
        ...DataAiService.rangeParams(_range),
        if (_status != null) 'status': _status,
        if (_source != null) 'sourceCode': _source,
      };

  @override
  void initState() {
    super.initState();
    _reload();
    widget.service
        .sources()
        .then((s) => mounted ? setState(() => _sources = s) : null)
        .catchError((_) {});
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final Future<void> list = _pager.reload();
    try {
      final Map<String, dynamic> summary = await widget.service
          .ingestionSummary(DataAiService.rangeParams(_range));
      if (mounted) setState(() => _summary = summary);
      _summaryError = null;
    } catch (e) {
      if (mounted) setState(() => _summaryError = e);
    }
    await list;
  }

  void _apply(VoidCallback change) {
    setState(change);
    _reload();
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      await widget.service.createExport({
        'dataset': 'INGESTIONS',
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

  List<Map<String, dynamic>> get _bySource => [
        for (final Map s in (_summary['bySource'] as List? ?? []).whereType<Map>())
          if (_source == null || s['sourceCode'] == _source)
            Map<String, dynamic>.from(s)
      ];

  /// Dòng `bySource` của nguồn đang lọc (null: không lọc nguồn). Nguồn không có
  /// bản ghi nào trong khoảng ngày -> dòng rỗng. API tổng hợp chỉ lọc theo ngày
  /// nên khi chọn nguồn, số liệu phải lấy từ đây thay vì tổng của mọi nguồn.
  Map<String, dynamic>? get _scope {
    if (_source == null) return null;
    for (final Map s in (_summary['bySource'] as List? ?? []).whereType<Map>()) {
      if (s['sourceCode'] == _source) return Map<String, dynamic>.from(s);
    }
    return {'total': 0, 'failed': 0};
  }

  int? _count(String? status) {
    if (_summary.isEmpty) return null;
    final Map<String, dynamic>? scope = _scope;
    if (scope == null) {
      return status == null ? (_summary['total'] as num?)?.toInt() : _sum([status]);
    }
    return switch (status) {
      null => (scope['total'] as num?)?.toInt(),
      'FAILED' => (scope['failed'] as num?)?.toInt(),
      _ => (scope['total'] as num?)?.toInt() == 0 ? 0 : null,
    };
  }

  /// Như [_count] cho nhóm trạng thái.
  int? _scopedCount(List<String> statuses) {
    if (_summary.isEmpty) return null;
    if (_scope == null) return _sum(statuses);
    return _count(statuses.first);
  }

  int _sum(List<String> keys) {
    final Map by = _summary['byStatus'] as Map? ?? {};
    return keys.fold(0, (a, k) => a + ((by[k] as num?)?.toInt() ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListenableBuilder(
        listenable: _pager,
        builder: (_, __) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _filters(),
            const SizedBox(height: 14),
            _stats(),
            if (_bySource.isNotEmpty) ...[
              SectionTitle(tr('Theo nguồn', 'By source')),
              for (final s in _bySource) _sourceRow(s),
            ],
            SectionTitle(
              tr('Bản ghi thu thập (${_pager.total})',
                  'Ingestion records (${_pager.total})'),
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
            _statusChips(),
            const SizedBox(height: 12),
            ..._records(),
          ],
        ),
      ),
    );
  }

  Widget _filters() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: AppDateRangeField(
                  label: tr('Khoảng ngày', 'Date range'),
                  hintText: tr('Mọi ngày', 'All dates'),
                  value: _range,
                  lastDate: DateTime.now(),
                  onChanged: (r) => _apply(() => _range = r))),
          const SizedBox(width: 10),
          Expanded(
              child: AccountSelectField(
                  label: tr('Nguồn', 'Source'),
                  value: _source ?? '',
                  items: [
                    DropdownMenuItem(
                        value: '', child: Text(tr('Tất cả nguồn', 'All sources'))),
                    for (final s in _sources)
                      DropdownMenuItem(
                          value: '${s['code']}',
                          child: Text('${s['name'] ?? s['code']}')),
                  ],
                  onChanged: _sources.isEmpty
                      ? null
                      : (v) =>
                          _apply(() => _source = (v ?? '').isEmpty ? null : v))),
        ]),
        if (_range != null || _source != null || _status != null)
          Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: () => _apply(() {
                        _range = null;
                        _source = null;
                        _status = null;
                      }),
                  child: Text(tr('Xóa bộ lọc', 'Clear filters')))),
      ]);

  Widget _statusChips() => SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _statuses.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final String? status = i == 0 ? null : _statuses[i - 1];
            final int? count = _count(status);
            final String label = status == null
                ? tr('Tất cả', 'All')
                : statusLabel(status);
            return ChoiceChip(
              label: Text(count == null ? label : '$label ($count)'),
              selected: _status == status,
              selectedColor: ColorApp.accountIconTealBg,
              onSelected: (_) => _apply(() => _status = status),
            );
          },
        ),
      );

  Widget _stats() {
    if (_summaryError != null && _summary.isEmpty) {
      return EmptyMessage(Icons.cloud_off_rounded, errorText(_summaryError!),
          onRetry: _reload);
    }
    final List<(String, int?, Color)> cards = [
      (tr('Tổng', 'Total'), _count(null), ColorApp.accountAccent),
      (tr('Đã xử lý', 'Processed'), _scopedCount(['PROCESSED']),
          ColorApp.accountAccent),
      (tr('Thất bại', 'Failed'), _count('FAILED'), Colors.red.shade700),
      (tr('Đang chờ', 'Pending'), _scopedCount(['PENDING', 'PROCESSING']),
          Colors.orange.shade800),
    ];
    return panel(Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        child: Row(children: [
          for (final c in cards)
            Expanded(
                child: Column(children: [
              Text(c.$1,
                  style: const TextStyle(
                      fontSize: 11, color: ColorApp.navInactive)),
              const SizedBox(height: 8),
              Text(c.$2 == null ? '—' : fmtNum(c.$2),
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: c.$3)),
            ])),
        ])));
  }

  Widget _sourceRow(Map<String, dynamic> s) {
    final num total = (s['total'] as num?) ?? 0;
    final num failed = (s['failed'] as num?) ?? 0;
    return panel(
        margin: const EdgeInsets.only(bottom: 10),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('${s['sourceName'] ?? s['sourceCode']}',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                      '${tr('Lần gần nhất', 'Last')}: ${fmtDateTime(s['lastCollectedAt'])}',
                      style: const TextStyle(
                          fontSize: 11, color: ColorApp.navInactive)),
                ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(fmtNum(total),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              Text(
                  total == 0
                      ? '—'
                      : '${tr('Lỗi', 'Failed')} ${fmtNum(failed)} (${fmtNum(failed / total * 100, 1)}%)',
                  style: TextStyle(
                      fontSize: 11,
                      color: failed > 0
                          ? Colors.red.shade700
                          : ColorApp.navInactive)),
            ]),
          ]),
        ));
  }

  List<Widget> _records() {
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
            onRetry: _reload)
      ];
    }
    if (_pager.items.isEmpty) {
      return [
        EmptyMessage(Icons.inbox_outlined,
            tr('Chưa có bản ghi thu thập', 'No ingestion records'))
      ];
    }
    return [
      for (final r in _pager.items)
        panel(
            margin: const EdgeInsets.only(bottom: 12),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dash(r['sourceName'] ?? r['sourceCode']),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                        '${r['regionName'] ?? r['regionCode'] ?? tr('Toàn quốc', 'All regions')} · ${dash(r['dataType'])}',
                        style: const TextStyle(
                            fontSize: 12, color: ColorApp.navInactive)),
                    if ((r['errorMessage'] as String?)?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 6),
                      Text(r['errorMessage'] as String,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12, color: Colors.red.shade700)),
                    ],
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: Text(
                              '${tr('Thu thập', 'Collected')}: ${fmtDateTime(r['collectedAt'])}'
                              '${r['processedAt'] != null ? '\n${tr('Xử lý', 'Processed')}: ${fmtDateTime(r['processedAt'])}' : ''}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.5,
                                  color: ColorApp.navInactive))),
                      StatusPill('${r['status'] ?? ''}'),
                    ]),
                  ]),
            )),
      PagerFooter(_pager),
    ];
  }
}
