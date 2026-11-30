import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

String tr(String vi, String en) => PersonalPreferences.instance.text(vi, en);

String two(int n) => n.toString().padLeft(2, '0');

String dash(dynamic value) =>
    value == null || value.toString().isEmpty ? '—' : value.toString();

String fmtDateTime(dynamic value) {
  final DateTime? d = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
  if (d == null) return '—';
  return '${two(d.day)}/${two(d.month)}/${d.year} · ${two(d.hour)}:${two(d.minute)}';
}

String fmtDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';

String fmtNum(num? value, [int digits = 0]) {
  if (value == null) return '—';
  final String fixed = value.toStringAsFixed(digits);
  final List<String> parts = fixed.split('.');
  final String whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  return parts.length > 1 ? "$whole,${parts[1]}" : whole;
}

String errorText(Object error) {
  if (error is DioException) {
    if (ApiStatusCode.isForbidden(
        error.response?.statusCode, error.response?.data)) {
      return tr('Dành cho Nhà nghiên cứu và Quản trị viên.',
          'Available to researchers and administrators.');
    }
    final Object? body = error.response?.data;
    final Object? message = body is Map ? body['message'] : null;
    if (message is String && message.isNotEmpty) return message;
  }
  return LocaleKeys.commonError;
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String statusLabel(String status) => switch (status) {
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
      _ => dash(status),
    };

Color statusColor(String status) => switch (status) {
      'FAILED' || 'ERROR' => Colors.red.shade700,
      'PENDING' || 'PROCESSING' || 'RUNNING' || 'TRAINING' =>
        Colors.orange.shade800,
      'DRAFT' || 'RETIRED' || 'EXPIRED' || 'INACTIVE' => ColorApp.navInactive,
      _ => ColorApp.accountAccent,
    };

Widget panel(Widget child, {EdgeInsetsGeometry? margin}) => Container(
    margin: margin,
    decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorApp.accountBorder)),
    child: child);

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final Color tone = statusColor(status);
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8)),
        child: Text(statusLabel(status),
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: tone)));
  }
}

class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.icon, this.title,
      {super.key, this.subtitle, this.onRetry});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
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
            Text(subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, height: 1.5, color: ColorApp.navInactive))
          ],
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text(LocaleKeys.retry)),
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Row(children: [
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700))),
          if (trailing != null) trailing!,
        ]),
      );
}

class PickerField extends StatelessWidget {
  const PickerField(
      {super.key,
      required this.label,
      required this.value,
      required this.icon,
      required this.onTap});
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorApp.accountBorder)),
          child: Row(children: [
            Icon(icon, size: 18, color: ColorApp.accountAccent),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 10, color: ColorApp.navInactive)),
                  Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                ])),
            const Icon(Icons.expand_more_rounded,
                size: 18, color: ColorApp.navInactive),
          ]),
        ),
      );
}

Future<List<String>?> pickFromList(
  BuildContext context, {
  required String title,
  required List<(String, String)> options, // (value, label)
  required List<String> selected,
  bool multi = false,
}) =>
    showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: ColorApp.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ListPicker(
          title: title, options: options, selected: selected, multi: multi),
    );

class _ListPicker extends StatefulWidget {
  const _ListPicker(
      {required this.title,
      required this.options,
      required this.selected,
      required this.multi});
  final String title;
  final List<(String, String)> options;
  final List<String> selected;
  final bool multi;

  @override
  State<_ListPicker> createState() => _ListPickerState();
}

class _ListPickerState extends State<_ListPicker> {
  late final Set<String> _picked = {...widget.selected};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final String q = _query.trim().toLowerCase();
    final List<(String, String)> shown = [
      for (final o in widget.options)
        if (q.isEmpty || o.$2.toLowerCase().contains(q)) o
    ];
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (_, controller) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
          child: Row(children: [
            Expanded(
                child: Text(widget.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700))),
            if (widget.multi)
              TextButton(
                  onPressed: () =>
                      Navigator.pop(context, _picked.toList()),
                  child: Text(tr('Xong', 'Done'))),
          ]),
        ),
        if (widget.options.length > 8)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: tr('Tìm kiếm', 'Search'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)))),
          ),
        Expanded(
          child: ListView(controller: controller, children: [
            for (final o in shown)
              widget.multi
                  ? CheckboxListTile(
                      value: _picked.contains(o.$1),
                      activeColor: ColorApp.accountAccent,
                      title: Text(o.$2),
                      onChanged: (on) => setState(() =>
                          on == true ? _picked.add(o.$1) : _picked.remove(o.$1)))
                  : ListTile(
                      title: Text(o.$2),
                      trailing: widget.selected.contains(o.$1)
                          ? const Icon(Icons.check_rounded,
                              color: ColorApp.accountAccent)
                          : null,
                      onTap: () => Navigator.pop(context, [o.$1])),
          ]),
        ),
      ]),
    );
  }
}

class Pager extends ChangeNotifier {
  Pager(this._fetch);

  static const int pageSize = 20;

  final Future<Map<String, dynamic>> Function(int page, int size) _fetch;
  List<Map<String, dynamic>> items = [];
  int total = 0;
  int _page = 0;
  int _generation = 0;
  bool loading = false;
  bool loadingMore = false;
  bool _disposed = false;
  Object? error;

  bool get hasMore => items.length < total;

  Future<void> reload() => _run(0);

  Future<void> loadMore() {
    if (loading || loadingMore || !hasMore) return Future.value();
    return _run(_page + 1);
  }

  Future<void> _run(int page) async {
    final int generation = ++_generation;
    final bool more = page > 0;
    loading = !more;
    loadingMore = more;
    error = null;
    _notify();
    try {
      final Map<String, dynamic> res = await _fetch(page, pageSize);
      if (generation != _generation) return;
      final List<Map<String, dynamic>> rows = (res['items'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      items = more ? [...items, ...rows] : rows;
      total = (res['total'] as num?)?.toInt() ?? items.length;
      _page = page;
    } catch (e) {
      if (generation != _generation) return;
      error = e;
    } finally {
      if (generation == _generation) {
        loading = false;
        loadingMore = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Chân danh sách: nút "Tải thêm" / vòng tải / lỗi khi tải trang tiếp.
class PagerFooter extends StatelessWidget {
  const PagerFooter(this.pager, {super.key});
  final Pager pager;

  @override
  Widget build(BuildContext context) {
    if (pager.loadingMore) {
      return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()));
    }
    if (pager.error != null && pager.items.isNotEmpty) {
      return TextButton(
          onPressed: pager.loadMore, child: Text(errorText(pager.error!)));
    }
    if (!pager.hasMore) return const SizedBox.shrink();
    return Center(
        child: TextButton(
            onPressed: pager.loadMore,
            child: Text(tr('Tải thêm (${pager.items.length}/${pager.total})',
                'Load more (${pager.items.length}/${pager.total})'))));
  }
}

/// Hộp xác nhận; trả true khi đồng ý.
Future<bool> confirm(BuildContext context,
    {required String title,
    required String message,
    required String accept,
    bool danger = false}) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('Hủy', 'Cancel'))),
        TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(accept,
                style: TextStyle(
                    color: danger ? Colors.red.shade700 : null))),
      ],
    ),
  );
  return ok == true;
}

Map<String, dynamic> exportCriteria(Map<String, dynamic> job) {
  final Map c = job['filterCriteria'] is Map ? job['filterCriteria'] as Map : {};
  return {
    for (final k in ['dataset', 'regionCodes', 'from', 'to', 'metrics', 'sessionId'])
      k: job[k] ?? c[k],
  };
}

String datasetLabel(Object? dataset) => switch (dataset) {
      'OBSERVATIONS' => tr('Dữ liệu thực đo', 'Observations'),
      'INGESTIONS' => tr('Dữ liệu đầu vào', 'Ingestions'),
      'SIMULATION_RESULTS' => tr('Kết quả mô phỏng', 'Simulation results'),
      _ => tr('Tệp Excel', 'Excel export'),
    };
