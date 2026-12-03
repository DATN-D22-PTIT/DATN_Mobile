import 'package:datn_utilities/index.dart';

class NewsFormat {
  NewsFormat._();

  static const Duration relativeWindow = Duration(hours: 24);

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String clock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

  static String date(DateTime t) => '${_two(t.day)}/${_two(t.month)}/${t.year}';

  static String published(DateTime? t, DateTime now) {
    if (t == null) return '';
    final Duration diff = now.difference(t);
    if (diff.isNegative || diff >= relativeWindow) {
      return '${date(t)} ${clock(t)}';
    }
    if (diff.inMinutes < 1) return LocaleKeys.newsJustNow;
    if (diff.inHours < 1) return LocaleKeys.newsMinutesAgo(diff.inMinutes);
    return LocaleKeys.newsHoursAgo(diff.inHours);
  }

  static String day(DateTime? day, DateTime now) {
    if (day == null) return LocaleKeys.newsUnknownDay;
    final DateTime today = DateTime(now.year, now.month, now.day);
    final int diff = today.difference(day).inDays;
    if (diff == 0) return LocaleKeys.today;
    if (diff == 1) return LocaleKeys.newsYesterday;
    return '${LocaleKeys.weekdays[day.weekday - 1]}, ${date(day)}';
  }

  static String updated(DateTime t, DateTime now) {
    final bool sameDay =
        t.year == now.year && t.month == now.month && t.day == now.day;
    return LocaleKeys.newsUpdatedAt(
        sameDay ? clock(t) : '${date(t)} ${clock(t)}');
  }
}
