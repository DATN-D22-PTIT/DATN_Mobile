import 'package:flutter/material.dart';

import '../theme/color_app.dart';
import '../utils/personal_preferences.dart';

Future<DateTimeRange?> showAppDateRangePicker(
  BuildContext context, {
  DateTimeRange? initialRange,
  DateTime? firstDate,
  DateTime? lastDate,
  int? maxDays,
  bool single = false,
}) {
  return showModalBottomSheet<DateTimeRange>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _DateRangeSheet(
      initialRange: initialRange,
      firstDate: firstDate,
      lastDate: lastDate,
      maxDays: maxDays,
      single: single,
    ),
  );
}

class AppDateRangeField extends StatelessWidget {
  const AppDateRangeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hintText = '',
    this.firstDate,
    this.lastDate,
    this.maxDays,
    this.single = false,
    this.clearable = false,
  });

  final String label;
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange?> onChanged;
  final String hintText;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final int? maxDays;
  final bool single;

  /// Hiện nút xoá lựa chọn (onChanged(null)).
  final bool clearable;

  static String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String format(DateTimeRange? r) {
    if (r == null) return '';
    final DateTime s = r.start, e = r.end;
    return s.year == e.year && s.month == e.month && s.day == e.day
        ? formatDate(s)
        : '${formatDate(s)} – ${formatDate(e)}';
  }

  Future<void> _open(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final DateTimeRange? picked = await showAppDateRangePicker(
      context,
      initialRange: value,
      firstDate: firstDate,
      lastDate: lastDate,
      maxDays: maxDays,
      single: single,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final String text = format(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ColorApp.accountTextMuted,
            ),
          ),
        ),
        InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 48,
            padding: const EdgeInsets.only(left: 14, right: 8),
            decoration: BoxDecoration(
              color: ColorApp.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorApp.accountBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text.isNotEmpty
                        ? text
                        : (hintText.isNotEmpty ? hintText : '—'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: text.isNotEmpty
                          ? ColorApp.accountTextStrong
                          : ColorApp.accountHint,
                    ),
                  ),
                ),
                if (clearable && value != null)
                  InkWell(
                    onTap: () => onChanged(null),
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.close_rounded,
                          size: 18, color: ColorApp.accountHint),
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.calendar_today_outlined,
                        size: 18, color: ColorApp.accountHint),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum _Mode { day, year, month }

class _DateRangeSheet extends StatefulWidget {
  const _DateRangeSheet({
    this.initialRange,
    this.firstDate,
    this.lastDate,
    this.maxDays,
    this.single = false,
  });

  final DateTimeRange? initialRange;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final int? maxDays;
  final bool single;

  @override
  State<_DateRangeSheet> createState() => _DateRangeSheetState();
}

class _DateRangeSheetState extends State<_DateRangeSheet> {
  static const List<String> _monthsVi = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12',
  ];
  static const List<String> _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const List<String> _weekdaysVi = [
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN'
  ];
  static const List<String> _weekdaysEn = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun'
  ];

  late DateTime _viewMonth;
  DateTime? _start;
  DateTime? _end;
  _Mode _mode = _Mode.day;
  int _pickerYear = DateTime.now().year;
  int _yearPageStart = DateTime.now().year;

  bool get _en => PersonalPreferences.instance.english;
  List<String> get _months => _en ? _monthsEn : _monthsVi;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
  static bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void initState() {
    super.initState();
    _start =
        widget.initialRange == null ? null : _day(widget.initialRange!.start);
    _end = widget.initialRange == null ? null : _day(widget.initialRange!.end);
    final DateTime ref = _start ?? DateTime.now();
    _viewMonth = DateTime(ref.year, ref.month);
  }

  bool _enabled(DateTime day) {
    if (widget.firstDate != null && day.isBefore(_day(widget.firstDate!))) {
      return false;
    }
    if (widget.lastDate != null && day.isAfter(_day(widget.lastDate!))) {
      return false;
    }
    final int? max = widget.maxDays;
    if (max != null && _start != null && _end == null) {
      return day.difference(_start!).inDays.abs() < max;
    }
    return true;
  }

  void _pickDay(DateTime day) {
    if (!_enabled(day)) return;
    if (widget.single) {
      Navigator.of(context).pop(DateTimeRange(start: day, end: day));
      return;
    }
    setState(() {
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _end = _start;
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  void _confirm() {
    final DateTime? s = _start;
    if (s == null) return;
    Navigator.of(context).pop(DateTimeRange(start: s, end: _end ?? s));
  }

  void _onHeaderTap() => setState(() {
        switch (_mode) {
          case _Mode.day:
            _mode = _Mode.year;
            _pickerYear = _viewMonth.year;
            _yearPageStart = (_viewMonth.year ~/ 12) * 12;
          case _Mode.year:
            _mode = _Mode.day;
          case _Mode.month:
            _mode = _Mode.year;
            _yearPageStart = (_pickerYear ~/ 12) * 12;
        }
      });

  void _onNav(int delta) => setState(() {
        switch (_mode) {
          case _Mode.day:
            _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + delta);
          case _Mode.year:
            _yearPageStart += delta * 12;
          case _Mode.month:
            _pickerYear += delta;
            _yearPageStart = (_pickerYear ~/ 12) * 12;
        }
      });

  int get _weekRowCount {
    final DateTime first = DateTime(_viewMonth.year, _viewMonth.month, 1);
    final int days = DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    return (first.weekday - DateTime.monday + days + 6) ~/ 7;
  }

  static const double _rowH = 36;
  static const double _rowGap = 6;
  double get _areaHeight => 20 + 6 + _weekRowCount * (_rowH + _rowGap);

  @override
  Widget build(BuildContext context) {
    final PersonalPreferences p = PersonalPreferences.instance;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Align(
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          decoration: BoxDecoration(
            color: ColorApp.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ColorApp.accountBorder),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                const Divider(height: 8, color: ColorApp.accountBorder),
                const SizedBox(height: 8),
                SizedBox(
                  height: _mode == _Mode.day ? _areaHeight : 220,
                  child: _mode == _Mode.day ? _days() : _yearMonthGrid(),
                ),
                if (widget.maxDays != null && !widget.single)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      p.text('Tối đa ${widget.maxDays} ngày.',
                          'Up to ${widget.maxDays} days.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11, color: ColorApp.accountHint),
                    ),
                  ),
                if (!widget.single) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: FilledButton(
                      onPressed: _start == null ? null : _confirm,
                      style: FilledButton.styleFrom(
                        backgroundColor: ColorApp.accountAccent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(p.text('Xác nhận', 'Confirm'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final String title = switch (_mode) {
      _Mode.day => '${_months[_viewMonth.month - 1]} ${_viewMonth.year}',
      _Mode.year => '$_yearPageStart – ${_yearPageStart + 11}',
      _Mode.month => '$_pickerYear',
    };
    return SizedBox(
      height: 44,
      child: Row(children: [
        Expanded(
          child: InkWell(
            onTap: _onHeaderTap,
            borderRadius: BorderRadius.circular(6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: Text(title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ColorApp.accountTextStrong)),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  size: 20, color: ColorApp.accountTextStrong),
            ]),
          ),
        ),
        _nav(Icons.chevron_left_rounded, () => _onNav(-1)),
        _nav(Icons.chevron_right_rounded, () => _onNav(1)),
      ]),
    );
  }

  Widget _nav(IconData icon, VoidCallback onTap) => IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 24, color: ColorApp.accountTextStrong),
      );

  Widget _days() {
    final DateTime first = DateTime(_viewMonth.year, _viewMonth.month, 1);
    final int days = DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    final List<DateTime?> slots = [
      ...List<DateTime?>.filled(first.weekday - DateTime.monday, null),
      for (int i = 1; i <= days; i++)
        DateTime(_viewMonth.year, _viewMonth.month, i),
    ];
    while (slots.length % 7 != 0) {
      slots.add(null);
    }
    final List<String> weekdays = _en ? _weekdaysEn : _weekdaysVi;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: 20,
        child: Row(children: [
          for (final String w in weekdays)
            Expanded(
              child: Center(
                child: Text(w,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: ColorApp.accountHint)),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 6),
      for (int i = 0; i < slots.length; i += 7) ...[
        SizedBox(
          height: _rowH,
          child: Row(children: [
            for (int j = 0; j < 7; j++) Expanded(child: _slot(slots[i + j])),
          ]),
        ),
        const SizedBox(height: _rowGap),
      ],
    ]);
  }

  Widget _slot(DateTime? day) {
    if (day == null) return const SizedBox.shrink();
    final DateTime? s = _start, e = _end ?? _start;
    final bool isStart = s != null && _same(s, day);
    final bool isEnd = e != null && _same(e, day);
    final bool isEdge = isStart || isEnd;
    final bool between =
        s != null && e != null && day.isAfter(s) && day.isBefore(e);
    final bool enabled = _enabled(day);
    final bool today = _same(day, DateTime.now());
    return Center(
      child: InkWell(
        onTap: enabled ? () => _pickDay(day) : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 36,
          height: _rowH,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: isEdge ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isEdge ? null : BorderRadius.circular(8),
            color: isEdge
                ? ColorApp.accountAccent
                : (between ? ColorApp.accountIconTealBg : Colors.transparent),
          ),
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: isEdge || today ? FontWeight.w700 : FontWeight.w500,
              color: !enabled
                  ? ColorApp.accountHint.withValues(alpha: 0.4)
                  : isEdge
                      ? ColorApp.white
                      : (between || today
                          ? ColorApp.accountAccent
                          : ColorApp.accountTextStrong),
            ),
          ),
        ),
      ),
    );
  }

  Widget _yearMonthGrid() {
    final bool isYear = _mode == _Mode.year;
    final List<String> labels = isYear
        ? [for (int i = 0; i < 12; i++) '${_yearPageStart + i}']
        : [
            for (final String m in _months) m.length > 5 ? m.substring(0, 3) : m
          ];
    final int selected =
        isYear ? _viewMonth.year - _yearPageStart : _viewMonth.month - 1;
    return Column(children: [
      for (int row = 0; row < 4; row++) ...[
        if (row > 0) const SizedBox(height: 8),
        Expanded(
          child: Row(children: [
            for (int col = 0; col < 3; col++) ...[
              if (col > 0) const SizedBox(width: 8),
              Expanded(
                  child: _cell(labels[row * 3 + col], row * 3 + col == selected,
                      () {
                final int idx = row * 3 + col;
                setState(() {
                  if (isYear) {
                    _pickerYear = _yearPageStart + idx;
                    _mode = _Mode.month;
                  } else {
                    _viewMonth = DateTime(_pickerYear, idx + 1);
                    _mode = _Mode.day;
                  }
                });
              })),
            ],
          ]),
        ),
      ],
    ]);
  }

  Widget _cell(String label, bool selected, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:
                selected ? ColorApp.accountAccent : ColorApp.accountIconTealBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      selected ? ColorApp.white : ColorApp.accountTextStrong)),
        ),
      );
}
