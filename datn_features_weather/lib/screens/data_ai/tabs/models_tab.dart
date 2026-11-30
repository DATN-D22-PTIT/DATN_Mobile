import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../data_ai_forms.dart';
import '../data_ai_service.dart';
import '../data_ai_widgets.dart';

class ModelsTab extends StatefulWidget {
  const ModelsTab({super.key, required this.service, required this.isAdmin});
  final DataAiService service;
  final bool isAdmin;

  @override
  State<ModelsTab> createState() => _ModelsTabState();
}

class _ModelsTabState extends State<ModelsTab> {
  static const List<String> _targets = ['TESTING', 'DEPLOYED', 'RETIRED'];
  static const List<String> _deletable = ['DRAFT', 'RETIRED'];

  Map<String, dynamic>? _engine;
  Object? _engineError;
  List<Map<String, dynamic>>? _models;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _engineError = null;
    });
    final Future<void> engine = widget.service
        .engine()
        .then((e) => _engine = e)
        .catchError((Object e) {
      _engineError = e;
      return <String, dynamic>{};
    });
    try {
      _models = await widget.service.models();
    } catch (e) {
      _error = e;
    }
    await engine;
    if (mounted) setState(() => _loading = false);
  }

  String _statusName(String s) => switch (s) {
        'TESTING' => tr('Chuyển sang Kiểm thử', 'Move to Testing'),
        'DEPLOYED' => tr('Triển khai', 'Deploy'),
        _ => tr('Ngừng sử dụng', 'Retire'),
      };

  Future<void> _changeStatus(Map<String, dynamic> m, String next) async {
    final String name = '${m['name']} ${m['version']}';
    String message = tr('Chuyển $name sang "${statusLabel(next)}"?',
        'Move $name to "${statusLabel(next)}"?');
    if (next == 'DEPLOYED') {
      message = tr(
          'Triển khai $name? Model đang triển khai cùng mục đích sẽ chuyển sang Ngừng sử dụng và ai-engine nạp lại model.',
          'Deploy $name? The currently deployed model for the same purpose will be retired and the engine will reload.');
    }
    if (!await confirm(context,
        title: _statusName(next),
        message: message,
        accept: _statusName(next),
        danger: next == 'RETIRED')) {
      return;
    }
    try {
      await widget.service.updateModelStatus('${m['id']}', next);
      if (mounted) toast(context, tr('Đã cập nhật $name', 'Updated $name'));
      _load();
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> _delete(Map<String, dynamic> m) async {
    final String name = '${m['name']} ${m['version']}';
    if (!await confirm(context,
        title: tr('Xóa model', 'Delete model'),
        message: tr('Xóa $name? Không thể hoàn tác.',
            'Delete $name? This cannot be undone.'),
        accept: tr('Xóa', 'Delete'),
        danger: true)) {
      return;
    }
    try {
      await widget.service.deleteModel('${m['id']}');
      if (mounted) toast(context, tr('Đã xóa $name', 'Deleted $name'));
      _load();
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  Future<void> _openForm([Map<String, dynamic>? model]) async {
    final bool saved =
        await showModelForm(context, widget.service, model: model);
    if (saved && mounted) {
      toast(context, tr('Đã lưu model', 'Model saved'));
      _load();
    }
  }

  void _details(Map<String, dynamic> m) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: ColorApp.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text('${m['name']} · ${m['version']}',
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Align(
                alignment: Alignment.centerLeft,
                child: StatusPill('${m['status']}')),
            const SizedBox(height: 16),
            _kv(tr('Mục đích', 'Purpose'), _purpose(m['purpose'])),
            _kv('Framework', dash(m['framework'])),
            _kv('Artifact', dash(m['artifactPath']), mono: true),
            _kv(tr('Triển khai lúc', 'Deployed at'), fmtDateTime(m['deployedAt'])),
            _kv(tr('Tạo lúc', 'Created at'), fmtDateTime(m['createdAt'])),
            _kv(tr('Engine đã nạp', 'Loaded in engine'),
                m['loaded'] == true ? tr('Có', 'Yes') : tr('Không', 'No')),
            _section(tr('Chỉ số', 'Metrics'), m['metrics']),
            _section(tr('Thông tin huấn luyện', 'Training info'),
                m['trainingInfo']),
            _kv(tr('Ghi chú phiên bản', 'Changelog'), dash(m['changelog'])),
          ],
        ),
      ),
    );
  }

  String _purpose(Object? p) =>
      p == 'SIMULATION' ? tr('Mô phỏng', 'Simulation') : dash(p);

  Widget _kv(String k, String v, {bool mono = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k,
              style: const TextStyle(
                  fontSize: 11, color: ColorApp.navInactive)),
          const SizedBox(height: 3),
          Text(v,
              style: TextStyle(
                  fontSize: 13,
                  fontFamily: mono ? 'monospace' : null,
                  height: 1.4)),
        ]),
      );

  Widget _section(String title, Object? value) {
    final Map map = value is Map ? value : {};
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 11, color: ColorApp.navInactive)),
        const SizedBox(height: 6),
        if (map.isEmpty)
          const Text('—')
        else
          for (final e in map.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                Expanded(
                    child: Text('${e.key}',
                        style: const TextStyle(fontSize: 12))),
                Text(
                    e.value is num
                        ? fmtNum(e.value as num, 4)
                        : '${e.value}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          _engineCard(),
          SectionTitle(tr('Phiên bản model', 'Model versions'),
              trailing: widget.isAdmin
                  ? TextButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(tr('Đăng ký', 'Register')))
                  : null),
          if (_loading && _models == null)
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            EmptyMessage(Icons.cloud_off_rounded, errorText(_error!),
                onRetry: _load)
          else if ((_models ?? []).isEmpty)
            EmptyMessage(
                Icons.memory_rounded,
                tr('Chưa có model nào', 'No models yet'),
                subtitle: tr(
                    'Model được đăng ký từ pipeline huấn luyện (ai-training).',
                    'Models are registered from the training pipeline.'))
          else
            for (final m in _models!) _modelCard(m),
        ],
      ),
    );
  }

  Widget _engineCard() {
    final Map<String, dynamic> e = _engine ?? {};
    final bool online = e['reachable'] == true;
    final List loaded = e['loadedModels'] as List? ?? [];
    return panel(Padding(
        padding: const EdgeInsets.all(16),
        child: _engineError != null
            ? Text(errorText(_engineError!))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.memory_rounded,
                      color: ColorApp.accountAccent),
                  const SizedBox(width: 12),
                  const Expanded(
                      child: Text('AI Engine',
                          style: TextStyle(fontWeight: FontWeight.w700))),
                  if (_engine != null)
                    StatusPill(online ? 'ACTIVE' : 'ERROR')
                  else
                    const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                ]),
                if (_engine != null) ...[
                  const SizedBox(height: 10),
                  Text(
                      '${online ? tr('Đã kết nối', 'Connected') : tr('Chưa kết nối', 'Disconnected')}'
                      ' · ${tr('Phiên bản', 'Version')} ${dash(e['version'])}',
                      style: const TextStyle(
                          fontSize: 12, color: ColorApp.navInactive)),
                  const SizedBox(height: 4),
                  Text(
                      loaded.isEmpty
                          ? (online
                              ? tr('Chưa nạp model nào', 'No model loaded')
                              : tr('Bật ai-engine để nạp model',
                                  'Start the AI engine to load models'))
                          : '${tr('Đang nạp', 'Loaded')}: ${loaded.whereType<Map>().map((m) => '${m['name']} ${m['version']}').join(', ')}',
                      style: const TextStyle(
                          fontSize: 12, color: ColorApp.navInactive)),
                ],
              ])));
  }

  Widget _modelCard(Map<String, dynamic> m) {
    final String status = '${m['status']}';
    final Map metrics = m['metrics'] is Map ? m['metrics'] as Map : {};
    return panel(
        margin: const EdgeInsets.only(bottom: 12),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _details(m),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text('${m['name']} · ${m['version']}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700))),
                if (widget.isAdmin)
                  PopupMenuButton<String>(
                    onSelected: (v) => switch (v) {
                      'delete' => _delete(m),
                      'edit' => _openForm(m),
                      _ => _changeStatus(m, v),
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                          value: 'edit', child: Text(tr('Sửa', 'Edit'))),
                      for (final s in _targets.where((s) => s != status))
                        PopupMenuItem(value: s, child: Text(_statusName(s))),
                      PopupMenuItem(
                          value: 'delete',
                          enabled: _deletable.contains(status),
                          child: Text(tr('Xóa', 'Delete'))),
                    ],
                  ),
              ]),
              const SizedBox(height: 6),
              Text(
                  '${dash(m['framework'])} · ${_purpose(m['purpose'])}'
                  '${metrics.isEmpty ? '' : '\n${metrics.entries.take(2).map((e) => '${e.key}: ${e.value is num ? fmtNum(e.value as num, 4) : e.value}').join(' · ')}'}',
                  style: const TextStyle(
                      fontSize: 12, height: 1.5, color: ColorApp.navInactive)),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: Text(
                        fmtDateTime(m['deployedAt'] ?? m['createdAt']),
                        style: const TextStyle(
                            fontSize: 11, color: ColorApp.navInactive))),
                if (m['loaded'] == true) ...[
                  const Icon(Icons.bolt_rounded,
                      size: 16, color: ColorApp.accountAccent),
                  const SizedBox(width: 8),
                ],
                StatusPill(status),
              ]),
            ]),
          ),
        ));
  }
}
