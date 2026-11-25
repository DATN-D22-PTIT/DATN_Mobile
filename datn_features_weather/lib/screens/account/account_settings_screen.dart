import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'service/account_settings_service.dart';
import 'widgets/account_select_field.dart';
import 'widgets/app_time_wheel_sheet.dart';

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
          'quietHours': <String, dynamic>{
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
    final selected = await showAppTimeWheelSheet(context,
        initial:
            TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])));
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('Đã lưu thay đổi', 'Changes saved'))));
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) setState(() => error = LocaleKeys.commonError);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget timeField(Map<String, dynamic> w, String key, String label) =>
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(label,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ColorApp.accountTextMuted))),
              Opacity(
                opacity: saving ? 0.5 : 1,
                child: InkWell(
                  onTap: saving ? null : () => time(w, key),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: ColorApp.accountPopupIconBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: ColorApp.accountAccent
                                .withValues(alpha: 0.25))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.schedule_rounded,
                          size: 16, color: ColorApp.accountAccent),
                      const SizedBox(width: 7),
                      Text('${w[key]}',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ColorApp.accountTextStrong)),
                    ]),
                  ),
                ),
              ),
            ]),
      );

  Widget window(Map<String, dynamic> w) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: ColorApp.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ColorApp.accountBorder)),
        child: Row(children: [
          timeField(w, 'start', tr('Bắt đầu', 'Start')),
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(Icons.arrow_forward_rounded,
                  size: 18, color: ColorApp.accountHint)),
          timeField(w, 'end', tr('Kết thúc', 'End')),
          if (widget.commute)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                  tooltip: tr('Xóa', 'Remove'),
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                      backgroundColor: ColorApp.accountCloseBg,
                      foregroundColor: ColorApp.accountCloseIcon,
                      shape: const CircleBorder()),
                  onPressed: saving || windows.length <= 1
                      ? null
                      : () => setState(() => windows.remove(w)),
                  icon: const Icon(Icons.close_rounded, size: 16)),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: PersonalPreferences.instance,
      builder: (context, _) => Scaffold(
            backgroundColor: ColorApp.accountBackground,
            appBar: AppBar(
                backgroundColor: ColorApp.accountBackground,
                foregroundColor: ColorApp.accountAccent,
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
                          tileColor: ColorApp.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          title:
                              Text(tr('Bật thông báo', 'Enable notifications')),
                          value: settings!['enabled'] == true,
                          onChanged: saving
                              ? null
                              : (v) =>
                                  setState(() => settings!['enabled'] = v)),
                      for (final type in notificationTypes) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                            tileColor: ColorApp.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            title: Text(settingLabel(type)),
                            value: settings!['types'][type] == true,
                            onChanged: saving
                                ? null
                                : (v) => setState(
                                    () => settings!['types'][type] = v)),
                      ],
                      const SizedBox(height: 20),
                      AccountSelectField(
                          value: settings!['minLevel'],
                          label: tr('Mức tối thiểu', 'Minimum severity'),
                          items: ['INFO', 'WARNING', 'DANGER']
                              .map((v) => DropdownMenuItem(
                                  value: v, child: Text(settingLabel(v))))
                              .toList(),
                          onChanged: saving
                              ? null
                              : (v) =>
                                  setState(() => settings!['minLevel'] = v)),
                      const SizedBox(height: 20),
                      SwitchListTile(
                          tileColor: ColorApp.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          title: Text(tr('Giờ yên lặng', 'Quiet hours')),
                          subtitle: Text(tr(
                              'Tạm ngưng thông báo trong khung giờ đã chọn.',
                              'Pause notifications during these hours.')),
                          secondary: const Icon(Icons.bedtime_outlined),
                          value: settings!['quietHours']['enabled'] == true,
                          onChanged: saving
                              ? null
                              : (v) => setState(() =>
                                  settings!['quietHours']['enabled'] = v)),
                      if (settings!['quietHours']['enabled'] == true) ...[
                        window(settings!['quietHours'] as Map<String, dynamic>),
                        Text(tr('Khung giờ có thể kéo dài qua nửa đêm.',
                            'The time window can extend past midnight.')),
                      ],
                    ],
                    if (widget.commute && windows.isNotEmpty ||
                        settings != null)
                      Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: FilledButton(
                              style: FilledButton.styleFrom(
                                  backgroundColor: ColorApp.accountAccent,
                                  minimumSize: const Size.fromHeight(52),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16))),
                              onPressed: saving ? null : save,
                              child: Text(saving
                                  ? LocaleKeys.loading
                                  : LocaleKeys.accountSave)))
                    else
                      TextButton(
                          onPressed: load, child: Text(LocaleKeys.retry)),
                  ]),
          ));
}
