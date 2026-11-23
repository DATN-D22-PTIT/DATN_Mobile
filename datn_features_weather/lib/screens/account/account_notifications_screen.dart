import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: PersonalPreferences.instance,
      builder: (context, _) => Scaffold(
            backgroundColor: ColorApp.accountBackground,
            appBar: AppBar(
                backgroundColor: ColorApp.accountAccent,
                title: Text('${LocaleKeys.notification} ($unread)'),
                actions: [
                  IconButton(
                      tooltip: tr('Cài đặt thông báo', 'Notification settings'),
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const AccountSettingsScreen())))
                ]),
            body: RefreshIndicator(
                onRefresh: load,
                child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      DropdownButton<String>(
                          isExpanded: true,
                          value: status,
                          items: [
                            DropdownMenuItem(
                                value: 'all', child: Text(tr('Tất cả', 'All'))),
                            DropdownMenuItem(
                                value: 'unread',
                                child: Text(tr('Chưa đọc', 'Unread')))
                          ],
                          onChanged: busy
                              ? null
                              : (v) {
                                  status = v!;
                                  load();
                                }),
                      DropdownButton<String>(
                          isExpanded: true,
                          value: type ?? '',
                          items: [
                            DropdownMenuItem(
                                value: '',
                                child: Text(tr('Mọi loại', 'All types'))),
                            for (final t in notificationTypes)
                              DropdownMenuItem(
                                  value: t, child: Text(settingLabel(t)))
                          ],
                          onChanged: busy
                              ? null
                              : (v) {
                                  type = v == '' ? null : v;
                                  load();
                                }),
                      TextButton(
                          onPressed: busy || unread == 0
                              ? null
                              : () => action('/notifications/read-all', 'POST'),
                          child: Text(tr(
                              'Đánh dấu tất cả đã đọc', 'Mark all as read'))),
                      if (error != null) ...[
                        Text(error!, style: const TextStyle(color: Colors.red)),
                        TextButton(
                            onPressed: busy ? null : load,
                            child: Text(LocaleKeys.retry))
                      ],
                      if (busy) const LinearProgressIndicator(),
                      if (!busy && error == null && items.isEmpty)
                        Padding(
                            padding: const EdgeInsets.all(30),
                            child: Text(
                                tr('Chưa có thông báo', 'No notifications'))),
                      for (final item in items)
                        Card(
                            child: ListTile(
                          leading: Icon(
                              item['isRead'] == true
                                  ? Icons.notifications_none
                                  : Icons.notifications_active,
                              color: item['severity'] == 'DANGER'
                                  ? Colors.red
                                  : item['severity'] == 'WARNING'
                                      ? Colors.orange
                                      : ColorApp.accountAccent),
                          title: Text(item['title'] as String? ?? '',
                              style: TextStyle(
                                  fontWeight: item['isRead'] == true
                                      ? FontWeight.normal
                                      : FontWeight.bold)),
                          subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item['content'] as String? ?? ''),
                                Text(
                                    '${settingLabel(item['type'] as String? ?? '')} · ${item['regionName'] ?? ''}'),
                                Text(item['createdAt']?.toString() ?? '')
                              ]),
                          onTap: busy
                              ? null
                              : () async {
                                  if (item['isRead'] != true)
                                    await action(
                                        '/notifications/${Uri.encodeComponent(item['id'].toString())}/read',
                                        'POST');
                                  if (!mounted) return;
                                  await showDialog<void>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                              title: Text(
                                                  item['title'] as String? ??
                                                      ''),
                                              content: SingleChildScrollView(
                                                  child: Text(item['content']
                                                          as String? ??
                                                      '')),
                                              actions: [
                                                TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: Text(LocaleKeys
                                                        .accountClose))
                                              ]));
                                },
                          trailing: IconButton(
                              tooltip: tr('Xóa', 'Remove'),
                              icon: const Icon(Icons.delete_outline),
                              onPressed: busy
                                  ? null
                                  : () => action(
                                      '/notifications/${Uri.encodeComponent(item['id'].toString())}',
                                      'DELETE')),
                        )),
                      if (items.length < total)
                        TextButton(
                            onPressed: busy ? null : () => load(more: true),
                            child: Text(tr('Tải thêm', 'Load more'))),
                    ])),
          ));
}
