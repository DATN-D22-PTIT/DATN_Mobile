import 'dart:async';

import 'package:datn_utilities/index.dart';

import '../model/news_model.dart';
import '../service/news_service.dart';

enum NewsErrorKind { network, server }

/// GET /news/weather
class NewsRepositories extends BaseRepository<NewsService> {
  NewsRepositories(super.service);

  static const int limit = 60;

  static const Duration refreshInterval = Duration(minutes: 5);

  Status statusList = Status.none;
  NewsErrorKind errorKind = NewsErrorKind.server;

  bool refreshing = false;

  DateTime? fetchedAt;
  List<String> sources = const [];

  List<NewsEntry> entries = const [];

  CancelToken? _cancelToken;
  Timer? _timer;
  DateTime? _lastSuccess;
  bool _disposed = false;

  bool get hasData => statusList == Status.loaded;

  Future<bool> load({bool silent = false}) async {
    _cancelToken?.cancel();
    final CancelToken token = CancelToken();
    _cancelToken = token;

    final bool keepContent =
        silent && (statusList == Status.loaded || statusList == Status.noData);
    if (keepContent) {
      refreshing = true;
      notifyListeners();
    } else {
      startLoading(() => statusList = Status.loading);
    }

    try {
      final NewsListModel data =
          await service.getWeatherNews(limit: limit, cancelToken: token);
      if (token.isCancelled || _disposed) return false;
      _apply(data);
      refreshing = false;
      _lastSuccess = DateTime.now();
      entries.isEmpty
          ? receivedNoData(() => statusList = Status.noData)
          : finishLoading(() => statusList = Status.loaded);
      return true;
    } catch (e) {
      if (token.isCancelled || _disposed) return false;
      if (e is DioException && e.type == DioExceptionType.cancel) return false;
      refreshing = false;
      if (keepContent) {
        notifyListeners();
        return false;
      }
      errorKind = _isNetwork(e) ? NewsErrorKind.network : NewsErrorKind.server;
      errorMessage = _message(e);
      receivedError(() => statusList = Status.error);
      return false;
    }
  }

  void startAutoRefresh() {
    _timer?.cancel();
    _timer = Timer.periodic(refreshInterval, (_) {
      if (statusList == Status.loaded || statusList == Status.noData) {
        load(silent: true);
      }
    });
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  void onResumed() {
    final DateTime? last = _lastSuccess;
    if (statusList == Status.error) {
      load();
    } else if (statusList != Status.loading &&
        (last == null || DateTime.now().difference(last) >= refreshInterval)) {
      load(silent: true);
    }
    startAutoRefresh();
  }

  void _apply(NewsListModel data) {
    fetchedAt = data.fetchedAt;
    sources = data.sources;
    entries = _flatten(data.items);
  }

  static List<NewsEntry> _flatten(List<NewsArticleModel> items) {
    final List<NewsEntry> out = [];
    int headerIndex = -1;
    DateTime? currentDay;
    int count = 0;
    void closeGroup() {
      if (headerIndex >= 0) out[headerIndex] = NewsDayEntry(currentDay, count);
    }

    for (final NewsArticleModel a in items) {
      final DateTime? t = a.publishedAt;
      final DateTime? day = t == null ? null : DateTime(t.year, t.month, t.day);
      if (headerIndex < 0 || day != currentDay) {
        closeGroup();
        currentDay = day;
        count = 0;
        headerIndex = out.length;
        out.add(NewsDayEntry(day, 0));
      }
      out.add(NewsArticleEntry(a));
      count++;
    }
    closeGroup();
    return out;
  }

  static bool _isNetwork(Object e) =>
      e is DioException &&
      e.response == null &&
      (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.unknown);

  static String _message(Object e) {
    if (_isNetwork(e)) return LocaleKeys.newsOfflineHint;
    if (e is DioException) {
      final dynamic data = e.response?.data;
      if (data is Map && data['message'] is String) {
        final String text = (data['message'] as String).trim();
        if (text.isNotEmpty) return text;
      }
    }
    return LocaleKeys.commonError;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _cancelToken?.cancel();
    super.dispose();
  }
}
