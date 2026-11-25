import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'account_settings_screen.dart';
import 'service/account_settings_service.dart';

class AccountNotificationsScreen extends StatefulWidget {
  const AccountNotificationsScreen({super.key});
  @override
  State<AccountNotificationsScreen> createState() =>
      _AccountNotificationsScreenState();
}

class _AccountNotificationsScreenState
    extends State<AccountNotificationsScreen> {
  final dio = DioClient.createDio();
  late final service = AccountSettingsService(dio);
  final List<Map<String, dynamic>> items = [];
  String status = 'all';
  String? type, error;
  int page = 0, total = 0, unread = 0;
  bool busy = false;
  String tr(String vi, String en) => PersonalPreferences.instance.text(vi, en);
  @override
  void initState() {
    super.initState();
    load();
    PersonalPreferences.instance.addListener(languageChanged);
  }

  void languageChanged() {
    load();
  }

  @override
  void dispose() {
    PersonalPreferences.instance.removeListener(languageChanged);
    dio.close();
    super.dispose();
  }

  int generation = 0;
  Future<void> load({bool more = false}) async {
    final request = ++generation;
    setState(() {
      busy = true;
      error = null;
    });
    final next = more ? page + 1 : 0;
    try {
      final data = await service.request('/notifications', query: {
        'status': status,
        if (type != null) 'type': type,
        'page': next,
        'size': 20
      });
      if (!mounted || request != generation) return;
      setState(() {
        if (!more) items.clear();
        items.addAll((data['items'] as List? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map)));
        page = next;
        total = (data['total'] as num?)?.toInt() ?? items.length;
        unread = (data['unreadCount'] as num?)?.toInt() ?? 0;
      });
    } catch (_) {
      if (mounted && request == generation)
        setState(() => error = LocaleKeys.commonError);
    } finally {
      if (mounted && request == generation) setState(() => busy = false);
    }
  }

  Future<void> action(String path, String method) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await service.request(path, method: method);
      if (mounted) await load();
    } catch (_) {
      if (mounted)
        setState(() {
          error = LocaleKeys.commonError;
          busy = false;
        });
    }
  }

  Color severityColor(Map<String, dynamic> item) => item['severity'] == 'DANGER'
      ? Colors.red.shade700
      : item['severity'] == 'WARNING'
          ? Colors.orange.shade800
          : ColorApp.accountAccent;

  IconData severityIcon(Map<String, dynamic> item) =>
      item['severity'] == 'DANGER'
          ? Icons.warning_amber_rounded
          : Icons.notifications_outlined;

  Future<void> openNotification(Map<String, dynamic> item) async {
    if (item['isRead'] != true) {
      await action(
          '/notifications/${Uri.encodeComponent(item['id'].toString())}/read',
          'POST');
    }
    if (!mounted) return;
    final color = severityColor(item);
    final region = item['regionName']?.toString() ?? '';
    final meta = [if (region.isNotEmpty) region, dateLabel(item['createdAt'])]
        .where((v) => v.isNotEmpty)
        .join(' · ');
    await showDialog<void>(
      context: context,
      barrierColor: ColorApp.accountScrim,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        backgroundColor: ColorApp.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 560),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.09),
                                      borderRadius: BorderRadius.circular(16)),
                                  child: Icon(severityIcon(item),
                                      color: color, size: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(
                                        settingLabel(
                                            item['type'] as String? ?? ''),
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: color)),
                                    const SizedBox(height: 3),
                                    Text(meta,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600)),
                                  ])),
                            ]),
                            const SizedBox(height: 20),
                            Text(item['title'] as String? ?? '',
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    height: 1.3,
                                    color: ColorApp.accountTextStrong)),
                            const SizedBox(height: 14),
                            const Divider(
                                height: 1, color: ColorApp.accountBorder),
                            const SizedBox(height: 16),
                            Text(item['content'] as String? ?? '',
                                style: TextStyle(
                                    fontSize: 16,
                                    height: 1.6,
                                    color: ColorApp.accountTextStrong
                                        .withValues(alpha: 0.85))),
                          ]),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: ColorApp.accountAccent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14)),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: Text(tr('Đóng', 'Close')))),
                ]),
          ),
        ),
      ),
    );
  }

  String dateLabel(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.hour)}:${two(date.minute)} · ${two(date.day)}/${two(date.month)}/${date.year}';
  }

  Widget notificationCard(Map<String, dynamic> item) {
    final read = item['isRead'] == true;
    final color = severityColor(item);
    final region = item['regionName']?.toString() ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: ColorApp.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
                color: read
                    ? ColorApp.accountBorder
                    : ColorApp.accountAccent.withValues(alpha: 0.3))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : () => openNotification(item),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(14)),
                  child: Icon(severityIcon(item), color: color, size: 22)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Expanded(
                          child: Text(
                              settingLabel(item['type'] as String? ?? ''),
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: color))),
                      if (!read)
                        Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                                color: ColorApp.accountAccent,
                                shape: BoxShape.circle)),
                    ]),
                    const SizedBox(height: 7),
                    Text(item['title'] as String? ?? '',
                        style: TextStyle(
                            fontSize: 16,
                            height: 1.35,
                            fontWeight:
                                read ? FontWeight.w500 : FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(item['content'] as String? ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: Colors.grey.shade600)),
                    const SizedBox(height: 12),
                    Text(
                        [
                          if (region.isNotEmpty) region,
                          dateLabel(item['createdAt'])
                        ].where((v) => v.isNotEmpty).join(' · '),
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600)),
                  ])),
              SizedBox(
                  width: 32,
                  height: 32,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    tooltip: tr('Tùy chọn', 'Options'),
                    enabled: !busy,
                    icon: Icon(Icons.more_horiz,
                        size: 20, color: Colors.grey.shade500),
                    onSelected: (_) => action(
                        '/notifications/${Uri.encodeComponent(item['id'].toString())}',
                        'DELETE'),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                          value: 'delete',
                          child:
                              Text(tr('Xóa thông báo', 'Delete notification')))
                    ],
                  )),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: PersonalPreferences.instance,
        builder: (context, _) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: ColorApp.accountBackground,
            appBar: AppBar(
              backgroundColor: ColorApp.white,
              foregroundColor: ColorApp.accountTextStrong,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              shape: const Border(
                  bottom: BorderSide(color: ColorApp.accountBorder, width: 1)),
              title: Text(LocaleKeys.notification,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ColorApp.accountTextStrong)),
              actions: [
                IconButton(
                    tooltip: tr('Cài đặt thông báo', 'Notification settings'),
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const AccountSettingsScreen()))),
                const SizedBox(width: 8),
              ],
            ),
            body: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          unread > 0
                              ? tr('Bạn có $unread thông báo chưa đọc',
                                  'You have $unread unread notifications')
                              : tr('Cập nhật thời tiết và hoạt động của bạn',
                                  'Your weather and activity updates'),
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 14)),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                            color:
                                ColorApp.accountBorder.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          for (final entry in [
                            ('all', tr('Tất cả', 'All')),
                            ('unread', tr('Chưa đọc', 'Unread'))
                          ])
                            Expanded(
                                child: Semantics(
                                    selected: status == entry.$1,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                          backgroundColor: status == entry.$1
                                              ? ColorApp.white
                                              : Colors.transparent,
                                          foregroundColor: status == entry.$1
                                              ? ColorApp.accountAccent
                                              : Colors.grey.shade600,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 13)),
                                      onPressed: () {
                                        if (status == entry.$1) return;
                                        status = entry.$1;
                                        load();
                                      },
                                      child: Text(entry.$2,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                    ))),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          for (final code in ['', ...notificationTypes])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(code.isEmpty
                                    ? tr('Mọi loại', 'All types')
                                    : settingLabel(code)),
                                selected: (type ?? '') == code,
                                showCheckmark: false,
                                selectedColor: ColorApp.accountIconTealBg,
                                backgroundColor: ColorApp.white,
                                side: BorderSide(
                                    color: (type ?? '') == code
                                        ? ColorApp.accountAccent
                                        : ColorApp.accountBorder),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24)),
                                onSelected: busy
                                    ? null
                                    : (_) {
                                        type = code.isEmpty ? null : code;
                                        load();
                                      },
                              ),
                            ),
                        ]),
                      ),
                      Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                              style: TextButton.styleFrom(
                                  foregroundColor: ColorApp.accountAccent),
                              icon:
                                  const Icon(Icons.done_all_rounded, size: 18),
                              onPressed: busy || unread == 0
                                  ? null
                                  : () =>
                                      action('/notifications/read-all', 'POST'),
                              label: Text(tr('Đọc tất cả', 'Read all')))),
                    ]),
              ),
              if (busy)
                const LinearProgressIndicator(
                    minHeight: 2,
                    color: ColorApp.accountAccent,
                    backgroundColor: ColorApp.accountBorder),
              Expanded(
                  child: RefreshIndicator(
                onRefresh: load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    if (error != null)
                      Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(children: [
                            Text(error!, textAlign: TextAlign.center),
                            TextButton(
                                onPressed: busy ? null : load,
                                child: Text(LocaleKeys.retry)),
                          ])),
                    if (!busy && error == null && items.isEmpty)
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 64, horizontal: 24),
                          child: Column(children: [
                            Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                    color: ColorApp.accountIconTealBg,
                                    shape: BoxShape.circle),
                                child: Icon(Icons.notifications_none_rounded,
                                    color: ColorApp.accountAccent, size: 40)),
                            const SizedBox(height: 20),
                            Text(
                                tr('Chưa có thông báo', 'No notifications yet'),
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Text(
                                tr('Thông báo mới sẽ xuất hiện tại đây.',
                                    'New notifications will appear here.'),
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey.shade600)),
                          ])),
                    for (final item in items) notificationCard(item),
                    if (items.length < total)
                      TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: ColorApp.accountAccent),
                          onPressed: busy ? null : () => load(more: true),
                          child: Text(tr('Tải thêm', 'Load more'))),
                  ],
                ),
              )),
            ]),
          ),
        ),
      );
}
