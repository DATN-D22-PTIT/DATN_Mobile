import 'package:datn_utilities/index.dart';

import '../model/account_activity_model.dart';
import '../model/account_request_model.dart';
import '../service/account_service.dart';
import 'account_api_error.dart';

/// Khoảng thời gian lọc nhật ký.
enum AccountActivityRange { all, today, days7, days30 }

extension AccountActivityRangeLabel on AccountActivityRange {
  String get label => switch (this) {
        AccountActivityRange.all => LocaleKeys.accountRangeAll,
        AccountActivityRange.today => LocaleKeys.accountRangeToday,
        AccountActivityRange.days7 => LocaleKeys.accountRange7Days,
        AccountActivityRange.days30 => LocaleKeys.accountRange30Days,
      };

  /// Thời điểm bắt đầu (0h giờ địa phương); null = không giới hạn.
  DateTime? from(DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      AccountActivityRange.all => null,
      AccountActivityRange.today => today,
      AccountActivityRange.days7 => today.subtract(const Duration(days: 6)),
      AccountActivityRange.days30 => today.subtract(const Duration(days: 29)),
    };
  }
}

/// Lịch sử hoạt động (UC6.6, GET /auth/me/audit-logs): phân trang phía server,
/// cuộn tới cuối thì tải trang tiếp; lọc theo khoảng thời gian và hành động.
class AccountActivityRepositories extends BaseRepository<AccountService> {
  AccountActivityRepositories(super.service);

  static const int pageSize = 20;

  /// Hành động người dùng tự thực hiện được (lọc); các hành động quản trị khác
  /// vẫn hiện trong danh sách nếu có.
  static List<String> actions = [
    'LOGIN',
    'LOGOUT',
    'REGISTER',
    'PASSWORD_CHANGE',
    'PROFILE_UPDATE',
  ];

  Status statusList = Status.none;
  List<AccountActivityModel> items = [];
  int _page = 0;
  int total = 0;
  bool loadingMore = false;

  AccountActivityRange range = AccountActivityRange.all;

  /// null = tất cả hành động.
  String? action;

  bool get hasMore => items.length < total;

  Future<void> setRange(AccountActivityRange value) async {
    if (value == range) return;
    range = value;
    await load();
  }

  Future<void> setAction(String? value) async {
    if (value == action) return;
    action = value;
    await load();
  }

  /// Tải lại từ trang đầu.
  Future<void> load({bool silent = false}) async {
    if (!silent) startLoading(() => statusList = Status.loading);
    try {
      final AccountActivityPageModel page =
          await service.getActivities(_query(0));
      items = page.items;
      total = page.total;
      _page = 0;
      items.isEmpty
          ? finishLoading(() => statusList = Status.noData)
          : finishLoading(() => statusList = Status.loaded);
    } catch (e) {
      errorMessage =
          AccountApiError.isSession(e) ? null : AccountApiError.from(e).message;
      receivedError(() => statusList = Status.error);
    }
  }

  Future<void> loadMore() async {
    if (loadingMore || !hasMore || statusList != Status.loaded) return;
    loadingMore = true;
    notifyListeners();
    try {
      final AccountActivityPageModel page =
          await service.getActivities(_query(_page + 1));
      items = [...items, ...page.items];
      total = page.total;
      _page = page.page;
    } catch (_) {
      // Giữ danh sách hiện có; cuộn lại sẽ thử tải tiếp.
    }
    loadingMore = false;
    notifyListeners();
  }

  AccountActivityQuery _query(int page) => AccountActivityQuery(
        action: action,
        from: range.from(DateTime.now()),
        page: page,
        size: pageSize,
      );
}
