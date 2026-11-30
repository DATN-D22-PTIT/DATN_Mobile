import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../data_ai_forms.dart';
import '../data_ai_service.dart';
import '../data_ai_widgets.dart';

class SourcesTab extends StatefulWidget {
  const SourcesTab({super.key, required this.service, required this.isAdmin});
  final DataAiService service;
  final bool isAdmin;

  @override
  State<SourcesTab> createState() => _SourcesTabState();
}

class _SourcesTabState extends State<SourcesTab> {
  List<Map<String, dynamic>>? _sources;
  Object? _error;
  bool _loading = true;
  String? _busy;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _sources = await widget.service.sources();
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _run(String code, Future<String> Function() action) async {
    setState(() => _busy = code);
    try {
      final String message = await action();
      if (mounted) toast(context, message);
      await _load();
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _toggle(Map<String, dynamic> s, bool active) async {
    final String name = '${s['name'] ?? s['code']}';
    if (!active &&
        !await confirm(context,
            title: tr('Tạm dừng nguồn', 'Pause source'),
            message: tr('Job thu thập sẽ bỏ qua "$name" cho tới khi bật lại.',
                'The collection job will skip "$name" until re-enabled.'),
            accept: tr('Tạm dừng', 'Pause'))) {
      return;
    }
    await _run('${s['code']}', () async {
      await widget.service
          .updateSourceStatus('${s['code']}', active ? 'ACTIVE' : 'INACTIVE');
      return active
          ? tr('Đã bật $name', '$name enabled')
          : tr('Đã tạm dừng $name', '$name paused');
    });
  }

  Future<void> _sync(Map<String, dynamic> s) => _run('${s['code']}', () async {
        final bool started = await widget.service.syncSource('${s['code']}');
        final String name = '${s['name'] ?? s['code']}';
        return started
            ? tr('Đang đồng bộ $name', 'Syncing $name')
            : tr('$name đang được đồng bộ', '$name is already syncing');
      });

  Future<void> _openForm([Map<String, dynamic>? source]) async {
    final bool saved =
        await showSourceForm(context, widget.service, source: source);
    if (saved && mounted) {
      toast(context, tr('Đã lưu nguồn', 'Source saved'));
      _load();
    }
  }

  bool _deletable(Map<String, dynamic> s) =>
      s['syncSupported'] != true && s['lastIngestion'] == null;

  Future<void> _delete(Map<String, dynamic> s) async {
    final String name = '${s['name'] ?? s['code']}';
    if (!await confirm(context,
        title: tr('Xóa nguồn', 'Delete source'),
        message: tr('Xóa "$name"? Không thể hoàn tác.',
            'Delete "$name"? This cannot be undone.'),
        accept: tr('Xóa', 'Delete'),
        danger: true)) {
      return;
    }
    await _run('${s['code']}', () async {
      await widget.service.deleteSource('${s['code']}');
      return tr('Đã xóa $name', 'Deleted $name');
    });
  }

  String _type(Object? v) => switch (v) {
        'EXTERNAL_API' => tr('API ngoài', 'External API'),
        'SENSOR' => tr('Cảm biến', 'Sensor'),
        'SATELLITE' => tr('Vệ tinh', 'Satellite'),
        'RADAR' => 'Radar',
        'MANUAL' => tr('Thủ công', 'Manual'),
        _ => dash(v),
      };

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          SectionTitle(tr('Nguồn dữ liệu', 'Data sources'),
              trailing: widget.isAdmin
                  ? TextButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(tr('Thêm nguồn', 'Add')))
                  : null),
          if (_loading && _sources == null)
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            EmptyMessage(Icons.cloud_off_rounded, errorText(_error!),
                onRetry: _load)
          else if ((_sources ?? []).isEmpty)
            EmptyMessage(
                Icons.inbox_outlined, tr('Chưa có nguồn dữ liệu', 'No data sources'))
          else
            for (final s in _sources!) _card(s),
        ],
      ),
    );
  }

  Widget _card(Map<String, dynamic> s) {
    final String code = '${s['code']}';
    final String status = '${s['status']}';
    final Map? last = s['lastIngestion'] as Map?;
    final bool busy = _busy == code;
    return panel(
        margin: const EdgeInsets.only(bottom: 12),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(dash(s['name'] ?? code),
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700))),
              StatusPill(status),
            ]),
            const SizedBox(height: 6),
            Text(
                '$code · ${_type(s['type'])} · ${dash(s['connectionMethod'])}'
                '${(s['coverageArea'] as String?)?.isNotEmpty ?? false ? '\n${s['coverageArea']}' : ''}',
                style: const TextStyle(
                    fontSize: 12, height: 1.5, color: ColorApp.navInactive)),
            if ((s['endpointUrl'] as String?)?.isNotEmpty ?? false)
              Text('${s['endpointUrl']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11, color: ColorApp.navInactive)),
            const SizedBox(height: 10),
            Text(
                '${tr('Đồng bộ gần nhất', 'Last sync')}: ${fmtDateTime(s['lastSyncAt'])}'
                '\n${tr('Thu thập gần nhất', 'Last ingestion')}: ${last == null ? tr('chưa có', 'none') : '${fmtDateTime(last['collectedAt'])} (${statusLabel('${last['status']}')})'}',
                style: const TextStyle(
                    fontSize: 11, height: 1.6, color: ColorApp.navInactive)),
            if (widget.isAdmin) ...[
              const Divider(height: 24),
              Row(children: [
                Switch.adaptive(
                    value: status != 'INACTIVE',
                    activeTrackColor: ColorApp.accountAccent,
                    onChanged: busy ? null : (v) => _toggle(s, v)),
                Expanded(
                    child: Text(
                        status == 'INACTIVE'
                            ? tr('Tạm dừng', 'Paused')
                            : tr('Đang bật', 'Enabled'),
                        style: const TextStyle(fontSize: 12))),
                if (s['syncSupported'] == true)
                  TextButton.icon(
                      onPressed: busy ? null : () => _sync(s),
                      icon: busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.sync_rounded, size: 18),
                      label: Text(tr('Đồng bộ', 'Sync'))),
                IconButton(
                    tooltip: tr('Sửa', 'Edit'),
                    onPressed: busy ? null : () => _openForm(s),
                    icon: const Icon(Icons.edit_outlined,
                        color: ColorApp.accountAccent)),
                if (_deletable(s))
                  IconButton(
                      tooltip: tr('Xóa', 'Delete'),
                      onPressed: busy ? null : () => _delete(s),
                      icon: Icon(Icons.delete_outline_rounded,
                          color: Colors.red.shade700)),
              ]),
            ],
          ]),
        ));
  }
}
