class LocaleKeys {
  LocaleKeys._();

  // Chung
  static const String appName = 'Dự báo thời tiết';
  static const String notification = 'Thông báo';
  static const String commonError = 'Đã xảy ra lỗi, vui lòng thử lại.';
  static const String noData = 'Không có dữ liệu';
  static const String retry = 'Thử lại';
  static const String loading = 'Đang tải...';
  static const String comingSoon = 'Tính năng đang được phát triển.';

  // Vị trí
  static const String noDataWeather = 'Không có dữ liệu thời tiết';
  static const String locationPermissionDenied =
      'Ứng dụng cần quyền truy cập vị trí để dự báo thời tiết.';
  static const String locationServiceDisabled =
      'Vui lòng bật dịch vụ định vị trên thiết bị.';
  static const String locationFailed = 'Không xác định được vị trí của bạn.';

  // Dự báo
  static const String now = 'Bây giờ';
  static const String hourlyTitle = 'DỰ BÁO THEO GIỜ';
  static const String hourlyDetailTitle = 'Dự báo theo giờ';
  static const String hourlyChartTitle = 'Nhiệt độ theo giờ';
  static const String highLabel = 'Cao';
  static const String lowLabel = 'Thấp';
  static const String dailyDetailTitle = 'Dự báo 7 ngày';
  static const String dailyColumnDay = 'Ngày';
  static const String dailyColumnTemp = 'Nhiệt độ';
  static const String highlightTitle = 'CHỈ SỐ NỔI BẬT';
  static const String updatedAt = 'Cập nhật';
  static const String uvLevelLow = 'Thấp';
  static const String uvLevelModerate = 'TB';
  static const String uvLevelHigh = 'Cao';
  static const String uvLevelVeryHigh = 'Rất cao';
  static const String uvLevelExtreme = 'Cực cao';
  static const String dailyTitle = 'DỰ BÁO 7 NGÀY';
  static const String today = 'Hôm nay';
  static const String metricUv = 'UV';
  static const String metricWind = 'Gió';
  static const String metricHumidity = 'Độ ẩm';
  static const String metricPressure = 'Áp suất';

  static const List<String> weekdays = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];

  // Bottom navigation
  static const String tabMap = 'Bản đồ';
  static const String tabForecast = 'Dự báo';
  static const String tabData = 'Dữ liệu';
  static const String tabAccount = 'Tài khoản';

  // Bản đồ thời tiết
  static const String mapTitle = 'Bản đồ thời tiết';
  static const String mapSearchHint = 'Tìm tỉnh, phường/xã...';
  static const String mapSearchEmpty =
      'Không tìm thấy - nhấn Enter để tìm rộng hơn';
  static const String mapLayerTemp = 'Nhiệt độ';
  static const String mapLayerCloud = 'Mây';
  static const String mapLayerWind = 'Gió';
  static const String mapLayerRain = 'Lượng mưa';
  static const String mapMetricTemp = 'Nhiệt độ';
  static const String mapMetricHumidity = 'Độ ẩm';
  static const String mapMetricWind = 'Gió';
  static const String mapMetricUv = 'Chỉ số UV';
  static const String mapMetricPressure = 'Áp suất';
  static const String mapMetricRain = 'Lượng mưa';
  static const String mapFeelsLike = 'Cảm giác như';
  static const String mapDataAt = 'Dữ liệu';
  static const String mapSource = 'Nguồn';
  static const String mapForecastAt = 'Dự báo';
  static const String mapTimelineTitle = 'Dự báo 12 giờ';
  static const String mapTimelineHint = 'Bấm ▶ để xem 12 giờ tới';
  static const String mapTimelinePlaying = 'Đang phát';
  static const String mapTimelinePaused = 'Đang dừng';
  static const String mapTimelineNow = 'Bây giờ';
  static const String mapTimelineToday = 'Hôm nay';
  static const String mapTimelineTomorrow = 'Ngày mai';
  static const String mapTimelinePlay = 'Phát dự báo 12 giờ tới';
  static const String mapTimelinePause = 'Tạm dừng';
  static const String mapDefaultSource = 'Open-Meteo';
  static const String mapSelectedPlace = 'Vị trí đã chọn';
  static const String mapMyLocation = 'Vị trí của tôi';
  static const String mapLocating = 'Đang lấy thông tin vị trí...';
  static const String mapOutsideVietnam = 'Vị trí nằm ngoài lãnh thổ Việt Nam.';
  static const String mapNoPlaceData =
      'Chưa có số liệu thời tiết tại điểm này.';
  static const String mapApproximate =
      'Không kết nối được máy chủ, đang hiển thị thông tin gần đúng theo ranh giới tỉnh.';
  static const String mapBoundaryError =
      'Không tải được ranh giới tỉnh/thành. Vui lòng thử lại.';
  static const String mapZoneHoangSa = 'Đặc khu Hoàng Sa, TP. Đà Nẵng';
  static const String mapIslandHoangSa = 'Quần đảo Hoàng Sa';
  static const String mapIslandTruongSa = 'Quần đảo Trường Sa';
  static const String mapSovereigntyHoangSa = 'Quần đảo Hoàng Sa (TP. Đà Nẵng)';
  static const String mapSovereigntyTruongSa =
      'Quần đảo Trường Sa (tỉnh Khánh Hòa)';
  static const String mapSovereigntyEastSea = 'Biển Đông';
  static const String mapZoneTruongSa = 'Đặc khu Trường Sa, tỉnh Khánh Hòa';
  static const String mapSearchGroupProvince = 'Tỉnh/thành';
  static const String mapSearchGroupCommune = 'Xã/phường';
  static const String mapSearchGroupLandmark = 'Địa danh';
  static const String mapSearchGroupPoi = 'Địa điểm';
  static const String mapSearchGroupAddress = 'Địa chỉ';

  // Mô phỏng What-if trên bản đồ
  static const String mapSimulate = 'Mô phỏng';
  static const String mapSimulationHint =
      'Chế độ mô phỏng · Chạm vào ô để sửa số liệu';
  static const String mapSimulationReset = 'Khôi phục gốc';
  static const String mapSimulationCancel = 'Hủy';
  static const String mapSimulationStart = 'Bắt đầu';
  static const String mapSimulationBase = 'gốc';
  static const String mapSimulationBaseTitle = 'Gốc';
  static const String mapSimulationVsBase = 'so với gốc';
  static const String mapSimulationRestore = 'Về gốc';
  static const String mapSimulationDone = 'Xong';
  static const String mapSimulationRangeFrom = 'Nhập giá trị từ';
  static const String mapSimulationRangeTo = 'đến';
  static const String mapSimulationSuggest = 'Cộng / trừ nhanh';
  static const String mapUnitCelsius = '°C';
  static const String mapUnitPercent = '%';
  static const String mapUnitKmh = 'km/h';
  static const String mapUnitHpa = 'hPa';
  static const String mapUnitMm = 'mm';

  /// Hướng gió viết tắt theo 8 hướng (bắt đầu từ Bắc, theo chiều kim đồng hồ).
  static const List<String> windDirectionsShort = [
    'B',
    'ĐB',
    'Đ',
    'ĐN',
    'N',
    'TN',
    'T',
    'TB',
  ];

  static const String wmoClearDay = 'Nắng';
  static const String wmoUnknown = 'Không rõ';
  static const Map<int, String> wmo = {
    0: 'Trời quang',
    1: 'Ít mây',
    2: 'Có mây rải rác',
    3: 'Nhiều mây',
    45: 'Sương mù',
    48: 'Sương mù đóng băng',
    51: 'Mưa phùn nhẹ',
    53: 'Mưa phùn',
    55: 'Mưa phùn dày',
    56: 'Mưa phùn lạnh',
    57: 'Mưa phùn lạnh dày',
    61: 'Mưa nhỏ',
    63: 'Mưa vừa',
    65: 'Mưa to',
    66: 'Mưa lạnh',
    67: 'Mưa lạnh to',
    71: 'Tuyết nhẹ',
    73: 'Tuyết',
    75: 'Tuyết dày',
    77: 'Mưa tuyết',
    80: 'Mưa rào nhẹ',
    81: 'Mưa rào',
    82: 'Mưa rào rất to',
    85: 'Mưa tuyết nhẹ',
    86: 'Mưa tuyết to',
    95: 'Dông',
    96: 'Dông kèm mưa đá',
    99: 'Dông kèm mưa đá lớn',
  };

  // Màn Tài khoản
  static const String accountTitle = 'Tài khoản';
  static const String accountRole = 'Vai trò';
  static const String accountStatus = 'Trạng thái';
  static const String accountStatusActive = 'Hoạt động';
  static const String accountStatusLocked = 'Bị khóa';
  static const String accountRoleAdmin = 'Quản trị viên';
  static const String accountRoleResearcher = 'Nhà nghiên cứu';
  static const String accountRoleUser = 'Người dùng';
  static const String accountRoleAdminShort = 'Quản trị';
  static const String accountRoleResearcherShort = 'Nghiên cứu';
  static const String accountGuestName = 'Khách';
  static const String accountGuestEmail = 'Chưa đăng nhập';
  static const String accountGuestStatus = 'Chưa đăng nhập';
  static const String accountNoEmail = 'Chưa có email';
  static const String accountMenuProfile = 'Thông tin cá nhân';
  static const String accountMenuProfileDesc = 'Họ tên, email, ảnh đại diện';
  static const String accountMenuPassword = 'Đổi mật khẩu';
  static const String accountMenuPasswordDesc = 'Bảo mật tài khoản';
  static const String accountMenuHistory = 'Lịch sử hoạt động';
  static const String accountMenuHistoryDesc = 'Hoạt động gần đây';
  static const String accountMenuLogout = 'Đăng xuất';
  static const String accountLoginTitle = 'Bạn chưa đăng nhập';
  static const String accountLoginDesc =
      'Đăng nhập để xem hồ sơ, đồng bộ dữ liệu và nhận thông báo thời tiết cá nhân hóa.';
  static const String accountLoginButton = 'Đăng nhập';
  static const String accountLoginLater = 'Để sau';
  static const String accountLoadError = 'Không tải được thông tin tài khoản.';

  // Màn con Tài khoản: dùng chung
  static const String accountSave = 'Lưu thay đổi';
  static const String accountCancelChanges = 'Hủy thay đổi';
  static const String accountClose = 'Đóng';
  static const String accountYes = 'Có';
  static const String accountNo = 'Không';

  // Thông tin cá nhân (UC6.1)
  static const String accountProfileTitle = 'Thông tin cá nhân';
  static const String accountProfileSubtitle =
      'Họ tên, số điện thoại, đơn vị công tác';
  static const String accountJoinedPrefix = 'Tham gia ';
  static const String accountSectionProfile = 'THÔNG TIN CÁ NHÂN';
  static const String accountFullName = 'Họ và tên';
  static const String accountFullNameHint = 'Nhập họ và tên';
  static const String accountEmail = 'Email';
  static const String accountPhone = 'Số điện thoại';
  static const String accountPhoneHint = '0912 345 678';
  static const String accountOrganization = 'Đơn vị công tác';
  static const String accountOrganizationHint =
      'Trung tâm Dự báo KTTV Quốc gia';
  static const String accountSectionRoles = 'VAI TRÒ HỆ THỐNG';
  static const String accountRolesHint =
      'Vai trò do quản trị viên cấp, liên hệ quản trị viên nếu cần thay đổi.';
  static const String accountProfileSaved = 'Đã lưu thông tin cá nhân';
  static const String accountFullNameRequired = 'Vui lòng nhập họ tên';
  static const String accountFullNameTooLong = 'Họ tên tối đa 150 ký tự';
  static const String accountPhoneInvalid = 'Số điện thoại không hợp lệ';
  static const String accountOrganizationTooLong =
      'Đơn vị công tác tối đa 255 ký tự';

  // Đổi mật khẩu (UC6.2)
  static const String accountPasswordTitle = 'Đổi mật khẩu';
  static const String accountPasswordSetTitle = 'Đặt mật khẩu';
  static const String accountPasswordSubtitle = 'Bảo mật tài khoản';
  static const String accountPasswordCurrent = 'Mật khẩu hiện tại';
  static const String accountPasswordCurrentHint = 'Nhập mật khẩu hiện tại';
  static const String accountPasswordNew = 'Mật khẩu mới';
  static const String accountPasswordNewHint = 'Nhập mật khẩu mới';
  static const String accountPasswordConfirm = 'Xác nhận mật khẩu mới';
  static const String accountPasswordConfirmHint = 'Nhập lại mật khẩu mới';
  static const String accountPasswordRules = 'YÊU CẦU MẬT KHẨU';
  static const String accountPasswordRuleLength = 'Tối thiểu 8 ký tự';
  static const String accountPasswordRuleLetter = 'Có ít nhất một chữ cái';
  static const String accountPasswordRuleDigit = 'Có ít nhất một chữ số';
  static const String accountPasswordRuleSpecial =
      'Có ký tự đặc biệt (khuyến nghị)';
  static const String accountPasswordRuleMatch = 'Mật khẩu nhập lại khớp';
  static const String accountPasswordNote =
      'Đổi mật khẩu xong, các thiết bị khác sẽ bị đăng xuất. Thiết bị này vẫn giữ đăng nhập.';
  static const String accountPasswordFirstTime =
      'Tài khoản của bạn đăng nhập bằng Google hoặc mã OTP. Đặt mật khẩu để có thể đăng nhập bằng email / SĐT và mật khẩu.';
  static const String accountPasswordUpdate = 'Cập nhật mật khẩu';
  static const String accountPasswordSetButton = 'Đặt mật khẩu';
  static const String accountPasswordButtonHint =
      'Nút bật khi đủ các yêu cầu bắt buộc';
  static const String accountPasswordChanged =
      'Đổi mật khẩu thành công. Các thiết bị khác đã bị đăng xuất.';
  static const String accountPasswordSetDone = 'Đã đặt mật khẩu';
  static const String accountPasswordCurrentRequired =
      'Vui lòng nhập mật khẩu hiện tại';

  // Lịch sử hoạt động (UC6.6)
  static const String accountActivityTitle = 'Lịch sử hoạt động';
  static const String accountActivitySubtitle =
      'Các thao tác trên tài khoản của bạn';
  static const String accountActivityEmpty = 'Chưa có hoạt động phù hợp';
  static const String accountActivityLoadError =
      'Không tải được lịch sử hoạt động, vui lòng thử lại.';
  static const String accountRangeTitle = 'Khoảng thời gian';
  static const String accountRangeAll = 'Mọi thời gian';
  static const String accountRangeToday = 'Hôm nay';
  static const String accountRange7Days = '7 ngày qua';
  static const String accountRange30Days = '30 ngày qua';
  static const String accountActionTitle = 'Loại hành động';
  static const String accountActionAll = 'Tất cả hành động';
  static const String accountGroupToday = 'HÔM NAY';
  static const String accountGroupYesterday = 'HÔM QUA · ';
  static const String accountResultSuccess = 'Thành công';
  static const String accountResultFailure = 'Thất bại';
  static const String accountDeviceMobile = 'Ứng dụng di động';
  static const String accountDeviceOther = 'Thiết bị khác';
  static const String accountAllDevicesLoggedOut =
      'Mọi thiết bị khác đã đăng xuất';
  static const String accountFirstPassword = 'Đặt mật khẩu lần đầu';
  static const String accountFactTime = 'Thời gian';
  static const String accountFactIp = 'Địa chỉ IP';
  static const String accountFactDevice = 'Thiết bị';
  static const String accountFactTarget = 'Đối tượng';
  static const String accountFactError = 'Lý do';
  static const String accountDiffTitle = 'DỮ LIỆU TRƯỚC / SAU';
  static const String accountDiffField = 'Thông tin';
  static const String accountDiffBefore = 'Trước';
  static const String accountDiffAfter = 'Sau';
  static const String accountDiffNone =
      'Thao tác này không kèm dữ liệu thay đổi.';

  static const Map<String, String> auditActions = {
    'LOGIN': 'Đăng nhập',
    'LOGOUT': 'Đăng xuất',
    'REGISTER': 'Đăng ký',
    'PASSWORD_CHANGE': 'Đổi mật khẩu',
    'PROFILE_UPDATE': 'Cập nhật hồ sơ',
    'ROLE_CHANGE': 'Đổi vai trò người dùng',
    'USER_LOCK': 'Khóa tài khoản',
    'USER_UNLOCK': 'Mở khóa tài khoản',
    'USER_CREATE': 'Thêm người dùng',
  };

  /// Trường trong before / after của nhật ký, trùng web.
  static const Map<String, String> auditFields = {
    'method': 'Cách đăng nhập',
    'identifier': 'Tên đăng nhập',
    'allDevices': 'Mọi thiết bị',
    'firstPassword': 'Đặt mật khẩu lần đầu',
    'roles': 'Vai trò',
    'status': 'Trạng thái',
    'reason': 'Lý do',
    'fullName': 'Họ tên',
    'email': 'Email',
    'phone': 'SĐT',
    'organization': 'Đơn vị',
  };

  static const Map<String, String> auditLoginMethods = {
    'PASSWORD': 'Mật khẩu',
    'OTP': 'Mã OTP',
    'GOOGLE': 'Google',
    'MICROSOFT': 'Microsoft',
  };

  static const Map<String, String> auditUserStatus = {
    'ACTIVE': 'Hoạt động',
    'LOCKED': 'Đã khóa',
  };

  static const Map<String, String> auditRoles = {
    'USER': 'Người dùng',
    'RESEARCHER': 'Nhà nghiên cứu',
    'ADMIN': 'Quản trị viên',
  };

  /// Lý do thất bại theo errorCode của nhật ký (không hiện mã kỹ thuật).
  static const Map<String, String> auditErrors = {
    'auth.credentials.invalid': 'Sai tài khoản hoặc mật khẩu',
    'auth.password.currentInvalid': 'Sai mật khẩu hiện tại',
    'auth.password.changedConcurrently': 'Mật khẩu vừa được đổi ở nơi khác',
    'auth.account.locked': 'Tài khoản bị khóa',
    'auth.user.notFound': 'Không tìm thấy tài khoản',
    'auth.google.idTokenInvalid': 'Đăng nhập Google không hợp lệ',
    'auth.google.idTokenExpired': 'Phiên đăng nhập Google đã hết hạn',
    'auth.social.loginFailed': 'Đăng nhập bằng tài khoản liên kết thất bại',
    'auth.otp.wrong': 'Sai mã OTP',
    'auth.otp.expired': 'Mã OTP đã hết hạn',
    'auth.otp.notFound': 'Mã OTP không hợp lệ',
    'auth.otp.tooManyAttempts': 'Nhập sai mã OTP quá nhiều lần',
  };
  static const String accountFailureUnknown = 'Thao tác không thành công';

  // Màn Đăng nhập / Đăng ký
  static const String authBrand = 'WeatherTwin AI';
  static const String authBrandSub = 'Digital Twin System';
  static const String authLoginTitle = 'Đăng nhập';
  static const String authLoginSubtitle =
      'Chào mừng trở lại! Vui lòng đăng nhập.';
  static const String authEmail = 'Email';
  static const String authEmailHint = 'you@example.com';
  static const String authPassword = 'Mật khẩu';
  static const String authPasswordHint = '••••••••';
  static const String authRemember = 'Ghi nhớ đăng nhập';
  static const String authForgot = 'Quên mật khẩu?';
  static const String authForgotSoon =
      'Chức năng quên mật khẩu đang được phát triển';
  static const String authLoginButton = 'Đăng nhập';
  static const String authOrContinue = 'hoặc tiếp tục với';
  static const String authGoogle = 'Tiếp tục với Google';
  static const String authGoogleFailed =
      'Không đăng nhập được bằng Google, vui lòng thử lại';
  static const String authNoAccount = 'Chưa có tài khoản?';
  static const String authRegisterNow = 'Đăng ký ngay';
  static const String authTerms =
      'Bằng việc đăng nhập, bạn đồng ý với Điều khoản sử dụng và Chính sách bảo mật của WeatherTwin AI.';
  static const String authSecurity = 'Bảo mật bởi WeatherTwin AI';
  static const String authRegisterTitle = 'Tạo tài khoản';
  static const String authRegisterSubtitle =
      'Đăng ký để sử dụng WeatherTwin AI.';
  static const String authFullName = 'Họ và tên';
  static const String authFullNameHint = 'Nguyễn Văn An';
  static const String authConfirmPassword = 'Xác nhận mật khẩu';
  static const String authAcceptTerms =
      'Tôi đồng ý với Điều khoản & Chính sách';
  static const String authRegisterButton = 'Tạo tài khoản';
  static const String authHaveAccount = 'Đã có tài khoản?';
  static const String authLoginLink = ' Đăng nhập';
  static const String authIdentifierRequired =
      'Vui lòng nhập email hoặc số điện thoại';
  static const String authIdentifierInvalid =
      'Email hoặc số điện thoại không hợp lệ';
  static const String authPasswordRequired = 'Vui lòng nhập mật khẩu';
  static const String authFullNameRequired = 'Vui lòng nhập họ tên';
  static const String authEmailRequired = 'Vui lòng nhập email';
  static const String authEmailInvalid = 'Email không hợp lệ';
  static const String authPasswordMinLength = 'Mật khẩu tối thiểu 8 ký tự';
  static const String authPasswordLettersDigits =
      'Mật khẩu phải chứa cả chữ và số';
  static const String authPasswordMismatch = 'Mật khẩu nhập lại không khớp';
  static const String authAcceptTermsRequired =
      'Bạn cần đồng ý với điều khoản sử dụng';
  static const String authNetworkError =
      'Không kết nối được máy chủ, vui lòng kiểm tra mạng và thử lại';
  static const String authTimeout =
      'Máy chủ phản hồi quá lâu, vui lòng thử lại';
  static const String authSessionExpired =
      'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại';

  // Màn Khởi động
  static const String splashTitle = 'Khởi động';
  static const String splashChecking = 'Đang kiểm tra phiên đăng nhập...';
  static const mapAlerts = 'Cảnh báo';
  static const mapToday = 'Hôm nay';
  static const mapNext48 = '48 giờ';
  static const mapDangerOnly = 'Chỉ nguy hiểm';
  static const mapAlertsEmpty = 'Không có cảnh báo trong khoảng đã chọn';
  static const mapAlertsError = 'Không tải được cảnh báo';
  static const mapLayerThunder = 'Dông sét';
  static const mapLayerUv = 'UV';
  static const mapAlertCount = 'cảnh báo';
  static const mapAlertActive = 'đang hiệu lực';
  static const mapAlertUpdated = 'Cập nhật';
  static const mapAlertHorizon = 'Dự báo 48 giờ tới';
}
