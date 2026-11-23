import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'service/account_settings_service.dart';

const notificationTypes = [
  'SEVERE_WEATHER',
  'TEMPERATURE_ALERT',
  'RAIN_ALERT',
  'DAILY_SUMMARY',
  'SYSTEM'
];
String settingLabel(String code) {
  final p = PersonalPreferences.instance;
  switch (code) {
    case 'SEVERE_WEATHER':
      return p.text('Thời tiết nguy hiểm', 'Severe weather');
    case 'TEMPERATURE_ALERT':
      return p.text('Cảnh báo nhiệt độ', 'Temperature alerts');
    case 'RAIN_ALERT':
      return p.text('Cảnh báo mưa', 'Rain alerts');
    case 'DAILY_SUMMARY':
      return p.text('Bản tin hằng ngày', 'Daily summary');
    case 'SYSTEM':
      return p.text('Hệ thống', 'System');
    case 'INFO':
      return p.text('Thông tin', 'Information');
    case 'WARNING':
      return p.text('Cảnh báo', 'Warning');
    case 'DANGER':
      return p.text('Nguy hiểm', 'Danger');
    default:
      return code;
  }
}

class AccountSettingsScreen extends StatefulWidget {
  final bool commute;
  const AccountSettingsScreen({super.key, this.commute = false});
  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _dio = DioClient.createDio();
  late final service = AccountSettingsService(_dio);
  Map<String, dynamic>? settings;
  List<Map<String, dynamic>> windows = [];
  bool loading = true, saving = false;
  String? error;
  String tr(String vi, String en) => PersonalPreferences.instance.text(vi, en);
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    _dio.close();
    super.dispose();
  }

  void defaults() {
    windows = [
      {'start': '07:00', 'end': '09:00'},
      {'start': '17:00', 'end': '19:00'}
    ];
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await service.request(
          widget.commute ? '/geo/favorites' : '/notifications/settings');
      if (!mounted) return;
      if (widget.commute) {
        windows = (data['commuteWindows'] as List? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        if (windows.isEmpty) defaults();
      } else {
        settings = {
          ...data,
          'enabled': data['enabled'] ?? true,
          'types': {
            'SEVERE_WEATHER': true,
            'TEMPERATURE_ALERT': true,
            'RAIN_ALERT': true,
            'DAILY_SUMMARY': false,
            'SYSTEM': true,
            ...?data['types'] as Map?
          },
          'minLevel': data['minLevel'] ?? 'WARNING',
          'scope': data['scope'] ?? 'FAVORITES',
          'quietHours': {
            'enabled': false,
            'start': '22:00',
            'end': '06:00',
            ...?data['quietHours'] as Map?
          }
        };
      }
    } catch (_) {
      if (mounted) error = LocaleKeys.commonError;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> time(Map<String, dynamic> target, String key) async {
    final parts = (target[key] as String).split(':');
    final selected = await showTimePicker(
        context: context,
        initialTime:
            TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!));
    if (selected != null && mounted)
      setState(() => target[key] =
          '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}');
  }

  Future<void> save() async {
    if (saving) return;
    final quiet = settings?['quietHours'] as Map?;
    if (widget.commute
        ? windows.isEmpty ||
            windows.length > 3 ||
            windows.any((w) =>
                (w['start'] as String).compareTo(w['end'] as String) >= 0)
        : quiet?['enabled'] == true && quiet?['start'] == quiet?['end']) {
      setState(() => error = tr(
          'Khung giờ không hợp lệ. Giờ bắt đầu phải trước giờ kết thúc; giờ yên lặng phải khác nhau.',
          'Invalid time window. Commute start must precede end; quiet hours must have different times.'));
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await service.request(
          widget.commute ? '/geo/favorites/commute' : '/notifications/settings',
          method: 'PUT',
          data: widget.commute ? {'windows': windows} : settings);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('Đã lưu thay đổi', 'Changes saved'))));
    } catch (_) {
      if (mounted) setState(() => error = LocaleKeys.commonError);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget window(Map<String, dynamic> w) => Row(children: [
        Expanded(
            child: TextButton(
                onPressed: saving ? null : () => time(w, 'start'),
                child: Text('${tr('Từ', 'From')} ${w['start']}'))),
        Expanded(
            child: TextButton(
                onPressed: saving ? null : () => time(w, 'end'),
                child: Text('${tr('Đến', 'Until')} ${w['end']}'))),
        if (widget.commute)
          IconButton(
              tooltip: tr('Xóa', 'Remove'),
              onPressed: saving || windows.length <= 1
                  ? null
                  : () => setState(() => windows.remove(w)),
              icon: const Icon(Icons.delete_outline)),
      ]);
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: PersonalPreferences.instance,
      builder: (context, _) => Scaffold(
            backgroundColor: ColorApp.accountBackground,
            appBar: AppBar(
                backgroundColor: ColorApp.accountAccent,
                title: Text(widget.commute
                    ? tr('Giờ đi làm / tan làm', 'Commute hours')
                    : tr('Cài đặt thông báo', 'Notification settings'))),
            body: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(padding: const EdgeInsets.all(20), children: [
                    if (error != null)
                      Text(error!, style: const TextStyle(color: Colors.red)),
                    if (widget.commute) ...[
                      ...windows.map(window),
                      TextButton.icon(
                          onPressed: saving || windows.length >= 3
                              ? null
                              : () => setState(() => windows
                                  .add({'start': '12:00', 'end': '13:00'})),
                          icon: const Icon(Icons.add),
                          label: Text(tr('Thêm khung giờ', 'Add time window'))),
                      TextButton(
                          onPressed: saving ? null : () => setState(defaults),
                          child: Text(tr('Về mặc định', 'Restore defaults'))),
                    ] else if (settings != null) ...[
                      SwitchListTile(
                          title:
                              Text(tr('Bật thông báo', 'Enable notifications')),
                          value: settings!['enabled'] == true,
                          onChanged: saving
                              ? null
                              : (v) =>
                                  setState(() => settings!['enabled'] = v)),
                      for (final type in notificationTypes)
                        SwitchListTile(
                            title: Text(settingLabel(type)),
                            value: settings!['types'][type] == true,
                            onChanged: saving
                                ? null
                                : (v) => setState(
                                    () => settings!['types'][type] = v)),
                      DropdownButtonFormField<String>(
                          value: settings!['minLevel'],
                          decoration: InputDecoration(
                              labelText:
                                  tr('Mức tối thiểu', 'Minimum severity')),
                          items: ['INFO', 'WARNING', 'DANGER']
                              .map((v) => DropdownMenuItem(
                                  value: v, child: Text(settingLabel(v))))
                              .toList(),
                          onChanged: saving
                              ? null
                              : (v) =>
                                  setState(() => settings!['minLevel'] = v)),
                      SwitchListTile(
                          title: Text(tr('Giờ yên lặng', 'Quiet hours')),
                          value: settings!['quietHours']['enabled'] == true,
                          onChanged: saving
                              ? null
                              : (v) => setState(() =>
                                  settings!['quietHours']['enabled'] = v)),
                      if (settings!['quietHours']['enabled'] == true)
                        window(settings!['quietHours'] as Map<String, dynamic>),
                    ],
                    if (widget.commute && windows.isNotEmpty ||
                        settings != null)
                      ElevatedButton(
                          onPressed: saving ? null : save,
                          child: Text(saving
                              ? LocaleKeys.loading
                              : LocaleKeys.accountSave))
                    else
                      TextButton(
                          onPressed: load, child: Text(LocaleKeys.retry)),
                  ]),
          ));
}
