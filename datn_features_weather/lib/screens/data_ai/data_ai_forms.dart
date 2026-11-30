import 'dart:convert';

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../account/widgets/account_select_field.dart';
import 'data_ai_service.dart';
import 'data_ai_widgets.dart';

class _Row {
  _Row([String key = '', String value = ''])
      : key = TextEditingController(text: key),
        value = TextEditingController(text: value);
  final TextEditingController key;
  final TextEditingController value;

  bool get blank => key.text.trim().isEmpty && value.text.trim().isEmpty;

  void dispose() {
    key.dispose();
    value.dispose();
  }
}

List<_Row> _toRows(Object? obj) => obj is Map
    ? [
        for (final e in obj.entries)
          _Row('${e.key}', e.value is String ? e.value as String : jsonEncode(e.value))
      ]
    : [];

Object? _parseValue(String text) {
  final String s = text.trim();
  if (RegExp(r'^-?\d+,\d+$').hasMatch(s)) return double.parse(s.replaceAll(',', '.'));
  try {
    return jsonDecode(s);
  } catch (_) {
    return s;
  }
}

Map<String, dynamic>? _toObject(List<_Row> rows) {
  final List<_Row> filled = rows.where((r) => !r.blank).toList();
  if (filled.isEmpty) return null;
  return {for (final r in filled) r.key.text.trim(): _parseValue(r.value.text)};
}

String? _rowsError(List<_Row> rows) {
  final Set<String> keys = {};
  for (final r in rows.where((r) => !r.blank)) {
    final String k = r.key.text.trim();
    if (k.isEmpty) return tr('Mỗi dòng cần có tên khóa.', 'Every row needs a key.');
    if (!keys.add(k)) return tr('Khóa "$k" bị trùng.', 'Duplicate key "$k".');
  }
  return null;
}

String? _optional(String v) => v.trim().isEmpty ? null : v.trim();

const List<(String, String)> _types = [
  ('EXTERNAL_API', 'API ngoài'),
  ('SENSOR', 'Cảm biến'),
  ('SATELLITE', 'Vệ tinh'),
  ('RADAR', 'Radar'),
  ('MANUAL', 'Thủ công'),
];
const List<String> _methods = ['REST', 'FTP', 'FILE_UPLOAD', 'STREAM', 'MANUAL'];

Future<bool> showSourceForm(BuildContext context, DataAiService service,
    {Map<String, dynamic>? source}) async =>
    await _sheet(context, _SourceForm(service: service, source: source)) == true;

Future<bool> showModelForm(BuildContext context, DataAiService service,
    {Map<String, dynamic>? model}) async =>
    await _sheet(context, _ModelForm(service: service, model: model)) == true;

Future<bool?> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: ColorApp.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: child),
    );

Map<String, String> _fieldErrors(Object e) {
  final Object? body = e is DioException ? e.response?.data : null;
  final Object? errors = body is Map ? body['errors'] : null;
  return errors is Map ? {for (final x in errors.entries) '${x.key}': '${x.value}'} : {};
}

class _KeyValueEditor extends StatefulWidget {
  const _KeyValueEditor(
      {required this.title, required this.rows, this.error});
  final String title;
  final List<_Row> rows;
  final String? error;

  @override
  State<_KeyValueEditor> createState() => _KeyValueEditorState();
}

class _KeyValueEditorState extends State<_KeyValueEditor> {
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(widget.title,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600))),
          TextButton.icon(
              onPressed: () => setState(() => widget.rows.add(_Row())),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(tr('Thêm dòng', 'Add row'))),
        ]),
        for (final r in widget.rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Expanded(
                  flex: 4,
                  child: TextField(
                      controller: r.key,
                      decoration: InputDecoration(
                          isDense: true,
                          hintText: tr('Khóa', 'Key'),
                          border: const OutlineInputBorder()))),
              const SizedBox(width: 8),
              Expanded(
                  flex: 5,
                  child: TextField(
                      controller: r.value,
                      decoration: InputDecoration(
                          isDense: true,
                          hintText: tr('Giá trị', 'Value'),
                          border: const OutlineInputBorder()))),
              IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() {
                        widget.rows.remove(r);
                        r.dispose();
                      }),
                  icon: const Icon(Icons.close_rounded, size: 18)),
            ]),
          ),
        if (widget.error != null)
          Text(widget.error!,
              style: TextStyle(fontSize: 12, color: Colors.red.shade700)),
      ]);
}

Widget _field(String label, TextEditingController c,
        {String? error,
        bool enabled = true,
        int lines = 1,
        int? maxLength,
        TextInputType? type,
        void Function(String)? onChanged}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
          controller: c,
          enabled: enabled,
          maxLines: lines,
          maxLength: maxLength,
          keyboardType: type,
          onChanged: onChanged,
          decoration: InputDecoration(
              labelText: label,
              errorText: error,
              counterText: '',
              border: const OutlineInputBorder())),
    );

Widget _formFrame(
        {required String title,
        required List<Widget> children,
        required bool saving,
        required String submitLabel,
        required VoidCallback onSubmit,
        required BuildContext context}) =>
    SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...children,
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: saving ? null : () => Navigator.pop(context),
                    child: Text(tr('Hủy', 'Cancel')))),
            const SizedBox(width: 10),
            Expanded(
                child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: ColorApp.accountAccent),
                    onPressed: saving ? null : onSubmit,
                    child: saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(submitLabel))),
          ]),
        ]),
      ),
    );

// ---------------------------------------------------------------- Nguồn

class _SourceForm extends StatefulWidget {
  const _SourceForm({required this.service, this.source});
  final DataAiService service;
  final Map<String, dynamic>? source;

  @override
  State<_SourceForm> createState() => _SourceFormState();
}

class _SourceFormState extends State<_SourceForm> {
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _url = TextEditingController();
  final TextEditingController _coverage = TextEditingController();
  List<_Row> _config = [];
  String? _type;
  String? _method;
  Map<String, String> _errors = {};
  bool _loaded = true;
  Object? _loadError;
  bool _saving = false;

  bool get _editing => widget.source != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      _loaded = false;
      _loadDetail();
    }
  }

  @override
  void dispose() {
    for (final c in [_code, _name, _url, _coverage]) {
      c.dispose();
    }
    for (final r in _config) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() => _loadError = null);
    try {
      final Map<String, dynamic> s =
          await widget.service.getSource('${widget.source!['code']}');
      if (!mounted) return;
      setState(() {
        _code.text = '${s['code']}';
        _name.text = '${s['name'] ?? ''}';
        _url.text = '${s['endpointUrl'] ?? ''}';
        _coverage.text = '${s['coverageArea'] ?? ''}';
        _type = s['type'] as String?;
        _method = s['connectionMethod'] as String?;
        _config = _toRows(s['config']);
        _loaded = true;
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Map<String, String> _validate() {
    final Map<String, String> e = {};
    final String required = tr('Bắt buộc', 'Required');
    if (!_editing) {
      if (_code.text.trim().isEmpty) {
        e['code'] = required;
      } else if (!RegExp(r'^[A-Z0-9_]+$').hasMatch(_code.text.trim())) {
        e['code'] = tr('Chỉ gồm chữ in hoa, số và gạch dưới.',
            'Use uppercase letters, digits and underscores only.');
      }
    }
    if (_name.text.trim().isEmpty) e['name'] = required;
    if (_type == null) e['type'] = required;
    if (_method == null) e['connectionMethod'] = required;
    if (_url.text.trim().isNotEmpty &&
        !RegExp(r'^(https?|ftp|wss?):\/\/\S+$', caseSensitive: false)
            .hasMatch(_url.text.trim())) {
      e['endpointUrl'] = tr('Địa chỉ không hợp lệ (http, https, ftp, ws, wss).',
          'Invalid address (http, https, ftp, ws, wss).');
    }
    final String? config = _rowsError(_config);
    if (config != null) e['config'] = config;
    return e;
  }

  Future<void> _submit() async {
    final Map<String, String> errors = _validate();
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    final Map<String, dynamic> payload = {
      'name': _name.text.trim(),
      'type': _type,
      'connectionMethod': _method,
      'endpointUrl': _optional(_url.text),
      'coverageArea': _optional(_coverage.text),
      'config': _toObject(_config),
    };
    setState(() => _saving = true);
    try {
      if (_editing) {
        await widget.service.updateSource('${widget.source!['code']}', payload);
      } else {
        await widget.service
            .createSource({'code': _code.text.trim(), ...payload});
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final String message = errorText(e);
      final bool conflict =
          !_editing && e is DioException && e.response?.statusCode == 409;
      setState(() =>
          _errors = {..._fieldErrors(e), if (conflict) 'code': message});
      toast(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return SizedBox(
          height: 220,
          child: _loadError != null
              ? EmptyMessage(Icons.cloud_off_rounded, errorText(_loadError!),
                  onRetry: _loadDetail)
              : const Center(child: CircularProgressIndicator()));
    }
    return _formFrame(
      context: context,
      title: _editing
          ? tr('Sửa nguồn ${_code.text}', 'Edit source ${_code.text}')
          : tr('Thêm nguồn dữ liệu', 'Add data source'),
      saving: _saving,
      submitLabel: _editing ? tr('Lưu', 'Save') : tr('Thêm nguồn', 'Add source'),
      onSubmit: _submit,
      children: [
        _field(tr('Mã nguồn', 'Source code'), _code,
            enabled: !_editing,
            maxLength: 50,
            error: _errors['code'],
            onChanged: (v) {
              final String up = v.toUpperCase();
              if (up != v) {
                _code.value = TextEditingValue(
                    text: up,
                    selection: TextSelection.collapsed(offset: up.length));
              }
            }),
        _field(tr('Tên nguồn', 'Name'), _name,
            maxLength: 120, error: _errors['name']),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AccountSelectField(
                label: tr('Loại nguồn', 'Type'),
                value: _type ?? '',
                hintText: tr('Chọn', 'Select'),
                items: [
                  for (final t in _types)
                    DropdownMenuItem(value: t.$1, child: Text(t.$2)),
                ],
                onChanged: (v) => setState(() => _type = v)),
            if (_errors['type'] != null)
              Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(_errors['type']!,
                      style: TextStyle(fontSize: 12, color: Colors.red.shade700))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AccountSelectField(
                label: tr('Cách kết nối', 'Connection'),
                value: _method ?? '',
                hintText: tr('Chọn', 'Select'),
                items: [
                  for (final m in _methods)
                    DropdownMenuItem(value: m, child: Text(m)),
                ],
                onChanged: (v) => setState(() => _method = v)),
            if (_errors['connectionMethod'] != null)
              Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(_errors['connectionMethod']!,
                      style: TextStyle(fontSize: 12, color: Colors.red.shade700))),
          ]),
        ),
        _field(tr('Địa chỉ kết nối', 'Endpoint URL'), _url,
            type: TextInputType.url, error: _errors['endpointUrl']),
        _field(tr('Vùng phủ', 'Coverage area'), _coverage,
            maxLength: 500, error: _errors['coverageArea']),
        _KeyValueEditor(
            title: tr('Cấu hình', 'Config'),
            rows: _config,
            error: _errors['config']),
      ],
    );
  }
}

// Model

class _ModelForm extends StatefulWidget {
  const _ModelForm({required this.service, this.model});
  final DataAiService service;
  final Map<String, dynamic>? model;

  @override
  State<_ModelForm> createState() => _ModelFormState();
}

class _ModelFormState extends State<_ModelForm> {
  late final TextEditingController _name =
      TextEditingController(text: '${widget.model?['name'] ?? ''}');
  late final TextEditingController _version =
      TextEditingController(text: '${widget.model?['version'] ?? ''}');
  late final TextEditingController _framework =
      TextEditingController(text: '${widget.model?['framework'] ?? ''}');
  late final TextEditingController _artifact =
      TextEditingController(text: '${widget.model?['artifactPath'] ?? ''}');
  late final TextEditingController _changelog =
      TextEditingController(text: '${widget.model?['changelog'] ?? ''}');
  late final List<_Row> _metrics = _toRows(widget.model?['metrics']);
  Map<String, String> _errors = {};
  bool _saving = false;

  bool get _editing => widget.model != null;
  bool get _lockArtifact => widget.model?['status'] == 'DEPLOYED';

  @override
  void dispose() {
    for (final c in [_name, _version, _framework, _artifact, _changelog]) {
      c.dispose();
    }
    for (final r in _metrics) {
      r.dispose();
    }
    super.dispose();
  }

  Map<String, String> _validate() {
    final Map<String, String> e = {};
    final String required = tr('Bắt buộc', 'Required');
    if (_name.text.trim().isEmpty) e['name'] = required;
    if (_version.text.trim().isEmpty) e['version'] = required;
    if (_artifact.text.trim().isEmpty) e['artifactPath'] = required;
    final String? metrics = _rowsError(_metrics);
    if (metrics != null) e['metrics'] = metrics;
    return e;
  }

  Future<void> _submit() async {
    final Map<String, String> errors = _validate();
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    final Map<String, dynamic> payload = {
      'name': _name.text.trim(),
      'version': _version.text.trim(),
      'purpose': widget.model?['purpose'] ?? 'SIMULATION',
      'framework': _optional(_framework.text),
      'artifactPath': _artifact.text.trim(),
      'metrics': _toObject(_metrics),
      'changelog': _optional(_changelog.text),
      // trainingInfo do script huấn luyện ghi: giữ nguyên khi sửa.
      if (_editing && widget.model!['trainingInfo'] != null)
        'trainingInfo': widget.model!['trainingInfo'],
    };
    setState(() => _saving = true);
    try {
      if (_editing) {
        await widget.service.updateModel('${widget.model!['id']}', payload);
      } else {
        await widget.service.createModel(payload);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final String message = errorText(e);
      final bool duplicate = e is DioException &&
          ApiStatusCode.errorCode(e.response?.data) == 'data.model.duplicate';
      setState(() =>
          _errors = {..._fieldErrors(e), if (duplicate) 'version': message});
      toast(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => _formFrame(
        context: context,
        title: _editing
            ? tr('Sửa model', 'Edit model')
            : tr('Đăng ký phiên bản model', 'Register model version'),
        saving: _saving,
        submitLabel: _editing ? tr('Lưu', 'Save') : tr('Đăng ký', 'Register'),
        onSubmit: _submit,
        children: [
          if (!_editing)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                  tr('Model mới ở trạng thái Bản nháp; chuyển sang Triển khai để dùng cho mô phỏng.',
                      'New models start as Draft; deploy one to use it in simulations.'),
                  style: const TextStyle(
                      fontSize: 12, color: ColorApp.navInactive)),
            ),
          _field(tr('Tên model', 'Name'), _name,
              maxLength: 120, error: _errors['name']),
          _field(tr('Phiên bản', 'Version'), _version,
              maxLength: 50, error: _errors['version']),
          _field('Framework', _framework,
              maxLength: 120, error: _errors['framework']),
          _field(tr('Đường dẫn artifact', 'Artifact path'), _artifact,
              enabled: !_lockArtifact,
              maxLength: 500,
              error: _errors['artifactPath']),
          if (_lockArtifact)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                  tr('Model đang triển khai không đổi được đường dẫn artifact.',
                      'A deployed model cannot change its artifact path.'),
                  style: const TextStyle(
                      fontSize: 11, color: ColorApp.navInactive)),
            ),
          _KeyValueEditor(
              title: tr('Chỉ số', 'Metrics'),
              rows: _metrics,
              error: _errors['metrics']),
          const SizedBox(height: 12),
          _field(tr('Ghi chú phiên bản', 'Changelog'), _changelog,
              lines: 3, maxLength: 2000, error: _errors['changelog']),
        ],
      );
}
