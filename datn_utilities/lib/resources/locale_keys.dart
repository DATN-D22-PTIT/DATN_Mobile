import '../utils/personal_preferences.dart';

class LocaleKeys {
  LocaleKeys._();

  // Chung
  static String get appName =>
      PersonalPreferences.instance.text("Dự báo thời tiết", "Weather forecast");
  static String get notification =>
      PersonalPreferences.instance.text("Thông báo", "Notifications");
  static String get commonError => PersonalPreferences.instance.text(
      "Đã xảy ra lỗi, vui lòng thử lại.",
      "Something went wrong. Please try again.");
  static String get noData =>
      PersonalPreferences.instance.text("Không có dữ liệu", "No data");
  static String get retry =>
      PersonalPreferences.instance.text("Thử lại", "Retry");
  static String get loading =>
      PersonalPreferences.instance.text("Đang tải...", "Loading...");
  static String get comingSoon => PersonalPreferences.instance.text(
      "Tính năng đang được phát triển.", "This feature is under development.");

  // Vị trí
  static String get noDataWeather => PersonalPreferences.instance
      .text("Không có dữ liệu thời tiết", "No weather data");
  static String get locationPermissionDenied =>
      PersonalPreferences.instance.text(
          "Ứng dụng cần quyền truy cập vị trí để dự báo thời tiết.",
          "Allow location access to see your local weather forecast.");
  static String get locationServiceDisabled =>
      PersonalPreferences.instance.text(
          "Vui lòng bật dịch vụ định vị trên thiết bị.",
          "Please enable location services on your device.");
  static String get locationFailed => PersonalPreferences.instance.text(
      "Không xác định được vị trí của bạn.",
      "Could not determine your location.");

  // Dự báo
  static String get now => PersonalPreferences.instance.text("Bây giờ", "Now");
  static String get hourlyTitle =>
      PersonalPreferences.instance.text("DỰ BÁO THEO GIỜ", "HOURLY FORECAST");
  static String get hourlyDetailTitle =>
      PersonalPreferences.instance.text("Dự báo theo giờ", "Hourly forecast");
  static String get hourlyChartTitle => PersonalPreferences.instance
      .text("Nhiệt độ theo giờ", "Hourly temperature");
  static String get highLabel =>
      PersonalPreferences.instance.text("Cao", "High");
  static String get lowLabel =>
      PersonalPreferences.instance.text("Thấp", "Low");
  static String get dailyDetailTitle =>
      PersonalPreferences.instance.text("Dự báo 7 ngày", "7-day forecast");
  static String get dailyColumnDay =>
      PersonalPreferences.instance.text("Ngày", "Day");
  static String get dailyColumnTemp =>
      PersonalPreferences.instance.text("Nhiệt độ", "Temperature");
  static String get highlightTitle =>
      PersonalPreferences.instance.text("CHỈ SỐ NỔI BẬT", "HIGHLIGHTS");
  static String get updatedAt =>
      PersonalPreferences.instance.text("Cập nhật", "Updated");
  static String get uvLevelLow =>
      PersonalPreferences.instance.text("Thấp", "Low");
  static String get uvLevelModerate =>
      PersonalPreferences.instance.text("TB", "NW");
  static String get uvLevelHigh =>
      PersonalPreferences.instance.text("Cao", "High");
  static String get uvLevelVeryHigh =>
      PersonalPreferences.instance.text("Rất cao", "Very high");
  static String get uvLevelExtreme =>
      PersonalPreferences.instance.text("Cực cao", "Extreme");
  static String get dailyTitle =>
      PersonalPreferences.instance.text("DỰ BÁO 7 NGÀY", "7-DAY FORECAST");
  static String get today =>
      PersonalPreferences.instance.text("Hôm nay", "Today");
  static String get metricUv => PersonalPreferences.instance.text("UV", "UV");
  static String get metricWind =>
      PersonalPreferences.instance.text("Gió", "Wind");
  static String get metricHumidity =>
      PersonalPreferences.instance.text("Độ ẩm", "Humidity");
  static String get metricPressure =>
      PersonalPreferences.instance.text("Áp suất", "Pressure");

  static List<String> get weekdays => [
        PersonalPreferences.instance.text("Thứ Hai", "Monday"),
        PersonalPreferences.instance.text("Thứ Ba", "Tuesday"),
        PersonalPreferences.instance.text("Thứ Tư", "Wednesday"),
        PersonalPreferences.instance.text("Thứ Năm", "Thursday"),
        PersonalPreferences.instance.text("Thứ Sáu", "Friday"),
        PersonalPreferences.instance.text("Thứ Bảy", "Saturday"),
        PersonalPreferences.instance.text("Chủ Nhật", "Sunday"),
      ];

  // Bottom navigation
  static String get tabMap =>
      PersonalPreferences.instance.text("Bản đồ", "Map");
  static String get tabForecast =>
      PersonalPreferences.instance.text("Dự báo", "Forecast");
  static String get tabNews =>
      PersonalPreferences.instance.text("Tin tức", "News");
  static String get tabData =>
      PersonalPreferences.instance.text("Dữ liệu", "Data");
  static String get tabAccount =>
      PersonalPreferences.instance.text("Tài khoản", "Account");

  // Bản đồ thời tiết
  static String get mapTitle =>
      PersonalPreferences.instance.text("Bản đồ thời tiết", "Weather map");
  static String get mapSearchHint => PersonalPreferences.instance
      .text("Tìm tỉnh, phường/xã...", "Search province, ward/commune...");
  static String get mapSearchEmpty => PersonalPreferences.instance.text(
      "Không tìm thấy - nhấn Enter để tìm rộng hơn",
      "No results - press Enter for a wider search");
  static String get mapLayerTemp =>
      PersonalPreferences.instance.text("Nhiệt độ", "Temperature");
  static String get mapLayerCloud =>
      PersonalPreferences.instance.text("Mây", "Clouds");
  static String get mapLayerWind =>
      PersonalPreferences.instance.text("Gió", "Wind");
  static String get mapLayerRain =>
      PersonalPreferences.instance.text("Lượng mưa", "Rainfall");
  static String get mapMetricTemp =>
      PersonalPreferences.instance.text("Nhiệt độ", "Temperature");
  static String get mapMetricHumidity =>
      PersonalPreferences.instance.text("Độ ẩm", "Humidity");
  static String get mapMetricWind =>
      PersonalPreferences.instance.text("Gió", "Wind");
  static String get mapMetricUv =>
      PersonalPreferences.instance.text("Chỉ số UV", "UV index");
  static String get mapMetricPressure =>
      PersonalPreferences.instance.text("Áp suất", "Pressure");
  static String get mapMetricRain =>
      PersonalPreferences.instance.text("Lượng mưa", "Rainfall");
  static String get mapMetricCloud =>
      PersonalPreferences.instance.text("Mây", "Cloud cover");

  // Mô phỏng What-if trên bản đồ
  static String get mapSimulate =>
      PersonalPreferences.instance.text("Mô phỏng", "Simulate");
  static String get mapSimulationCancel =>
      PersonalPreferences.instance.text("Hủy", "Cancel");
  static String get mapSimulationStart =>
      PersonalPreferences.instance.text("Bắt đầu", "Start");
  static String get mapSimulationHint => PersonalPreferences.instance
      .text("Chạm ô để sửa giả định", "Tap a tile to change it");
  static String get mapSimulationReset =>
      PersonalPreferences.instance.text("Khôi phục gốc", "Reset all");
  static String get mapSimulationBase =>
      PersonalPreferences.instance.text("Gốc", "Base");
  static String get mapSimulationRestore =>
      PersonalPreferences.instance.text("Về gốc", "Reset");
  static String get mapSimulationDone =>
      PersonalPreferences.instance.text("Xong", "Done");
  static String get mapSimulationSuggest =>
      PersonalPreferences.instance.text("Cộng / trừ nhanh", "Quick adjust");
  static String mapSimulationRange(String min, String max) =>
      PersonalPreferences.instance
          .text("Nhập trong khoảng $min đến $max", "Enter between $min and $max");
  static String mapSimulationAdjustTitle(String unit) => PersonalPreferences
      .instance
      .text("Mức thay đổi ($unit)", "Change ($unit)");
  static String mapSimulationResult(String value) =>
      PersonalPreferences.instance.text("Sau khi đổi: $value", "Result: $value");
  static String mapSimulationBaseLine(String place, String value) =>
      PersonalPreferences.instance.text("$place · gốc $value", "$place · base $value");
  static String mapSimulationArea(String province) => PersonalPreferences
      .instance
      .text("Áp dụng cho cả $province, 24 giờ tới", "Applies to all of $province, next 24 hours");
  static String get mapSimulationNoChange => PersonalPreferences.instance
      .text("Hãy đổi ít nhất một thông số", "Change at least one value");
  static String get mapSimChecking =>
      PersonalPreferences.instance.text("Đang gửi dữ liệu…", "Sending…");
  static String get mapSimQueued =>
      PersonalPreferences.instance.text("Đã xếp hàng, chờ chạy…", "Queued…");
  static String mapSimRunning(int percent) => PersonalPreferences.instance
      .text("Đang mô phỏng $percent%", "Simulating $percent%");
  static String get mapSimFailed =>
      PersonalPreferences.instance.text("Mô phỏng thất bại", "Simulation failed");
  static String get mapSimRetry =>
      PersonalPreferences.instance.text("Thử lại", "Retry");
  static String get mapSimStop =>
      PersonalPreferences.instance.text("Dừng mô phỏng", "Stop simulation");
  static String mapSimResultTitle(String place) => PersonalPreferences.instance
      .text("Đang mô phỏng $place", "Simulating $place");
  static String get mapSimResultHint => PersonalPreferences.instance.text(
      "Kết quả dự đoán · so với gốc", "Predicted result · vs base");
  static String get mapSimNoResult => PersonalPreferences.instance
      .text("Phiên chưa có kết quả", "This session has no results");
  static String get mapSimNoModel => PersonalPreferences.instance.text(
      "Chưa có model mô phỏng được triển khai.",
      "No simulation model is deployed.");
  static String get mapSimEngineDown => PersonalPreferences.instance.text(
      "Máy chủ AI mô phỏng đang không hoạt động.",
      "The simulation AI server is not running.");
  static String mapSimModelNotLoaded(String model) => PersonalPreferences
      .instance
      .text("Model $model chưa được nạp vào máy chủ AI.",
          "Model $model is not loaded on the AI server.");
  static String get mapSimUnavailable => PersonalPreferences.instance
      .text("Chưa chạy được mô phỏng lúc này.", "Simulation is unavailable right now.");
  static String get mapSimError => PersonalPreferences.instance.text(
      "Không gửi được mô phỏng, thử lại sau.",
      "Could not start the simulation, try again later.");
  static String get mapSimLayerUnsupported => PersonalPreferences.instance.text(
      "Lớp này không có trong kết quả mô phỏng",
      "This layer is not part of the simulation result");
  static String get mapFeelsLike =>
      PersonalPreferences.instance.text("Cảm giác như", "Feels like");
  static String get mapDataAt =>
      PersonalPreferences.instance.text("Dữ liệu", "Data");
  static String get mapSource =>
      PersonalPreferences.instance.text("Nguồn", "Source");
  static String get mapForecastAt =>
      PersonalPreferences.instance.text("Dự báo", "Forecast");
  static String get mapTimelineTitle =>
      PersonalPreferences.instance.text("Dự báo 12 giờ", "12-hour forecast");
  static String get mapTimelineHint => PersonalPreferences.instance
      .text("Bấm ▶ để xem 12 giờ tới", "Tap ▶ to see the next 12 hours");
  static String get mapTimelinePlaying =>
      PersonalPreferences.instance.text("Đang phát", "Playing");
  static String get mapTimelinePaused =>
      PersonalPreferences.instance.text("Đang dừng", "Paused");
  static String get mapTimelineNow =>
      PersonalPreferences.instance.text("Bây giờ", "Now");
  static String get mapTimelineToday =>
      PersonalPreferences.instance.text("Hôm nay", "Today");
  static String get mapTimelineTomorrow =>
      PersonalPreferences.instance.text("Ngày mai", "Tomorrow");
  static String get mapTimelinePlay => PersonalPreferences.instance
      .text("Phát dự báo 12 giờ tới", "Play the next 12 hours");
  static String get mapTimelinePause =>
      PersonalPreferences.instance.text("Tạm dừng", "Paused");
  static String get mapDefaultSource =>
      PersonalPreferences.instance.text("Open-Meteo", "Open-Meteo");
  static String get mapSelectedPlace =>
      PersonalPreferences.instance.text("Vị trí đã chọn", "Selected location");
  static String get mapMyLocation =>
      PersonalPreferences.instance.text("Vị trí của tôi", "My location");
  static String get mapLocating => PersonalPreferences.instance
      .text("Đang lấy thông tin vị trí...", "Getting location details...");
  static String get mapOutsideVietnam => PersonalPreferences.instance.text(
      "Vị trí nằm ngoài lãnh thổ Việt Nam.",
      "This location is outside Vietnam's territory.");
  static String get mapNoPlaceData => PersonalPreferences.instance.text(
      "Chưa có số liệu thời tiết tại điểm này.",
      "No weather data at this point yet.");
  static String get mapApproximate => PersonalPreferences.instance.text(
      "Không kết nối được máy chủ, đang hiển thị thông tin gần đúng theo ranh giới tỉnh.",
      "Can't reach the server, showing approximate info based on province boundaries.");
  static String get mapBoundaryError => PersonalPreferences.instance.text(
      "Không tải được ranh giới tỉnh/thành. Vui lòng thử lại.",
      "Could not load province boundaries. Please try again.");
  static String get mapZoneHoangSa => PersonalPreferences.instance.text(
      "Đặc khu Hoàng Sa, TP. Đà Nẵng", "Hoàng Sa Special Zone, Đà Nẵng City");
  static String get mapIslandHoangSa => PersonalPreferences.instance
      .text("Quần đảo Hoàng Sa", "Hoang Sa Islands");
  static String get mapIslandTruongSa => PersonalPreferences.instance
      .text("Quần đảo Trường Sa", "Truong Sa Islands");
  static String get mapSovereigntyHoangSa => PersonalPreferences.instance.text(
      "Quần đảo Hoàng Sa (TP. Đà Nẵng)", "Hoàng Sa Archipelago (Đà Nẵng City)");
  static String get mapSovereigntyTruongSa => PersonalPreferences.instance.text(
      "Quần đảo Trường Sa (tỉnh Khánh Hòa)",
      "Trường Sa Archipelago (Khánh Hòa Province)");
  static String get mapSovereigntyEastSea =>
      PersonalPreferences.instance.text("Biển Đông", "East Sea");
  static String get mapZoneTruongSa => PersonalPreferences.instance.text(
      "Đặc khu Trường Sa, tỉnh Khánh Hòa",
      "Trường Sa Special Zone, Khánh Hòa Province");
  static String get mapSearchGroupProvince =>
      PersonalPreferences.instance.text("Tỉnh/thành", "Province/city");
  static String get mapSearchGroupCommune =>
      PersonalPreferences.instance.text("Xã/phường", "Communes/wards");
  static String get mapSearchGroupLandmark =>
      PersonalPreferences.instance.text("Địa danh", "Landmarks");
  static String get mapSearchGroupPoi =>
      PersonalPreferences.instance.text("Địa điểm", "Places");
  static String get mapSearchGroupAddress =>
      PersonalPreferences.instance.text("Địa chỉ", "Addresses");

  static String get mapUnitCelsius =>
      PersonalPreferences.instance.text("°C", "°C");
  static String get mapUnitPercent =>
      PersonalPreferences.instance.text("%", "%");
  static String get mapUnitKmh =>
      PersonalPreferences.instance.text("km/h", "km/h");
  static String get mapUnitHpa =>
      PersonalPreferences.instance.text("hPa", "hPa");
  static String get mapUnitMm => PersonalPreferences.instance.text("mm", "mm");

  /// Hướng gió viết tắt theo 8 hướng (bắt đầu từ Bắc, theo chiều kim đồng hồ).
  static List<String> get windDirectionsShort => [
        PersonalPreferences.instance.text("B", "N"),
        PersonalPreferences.instance.text("ĐB", "NE"),
        PersonalPreferences.instance.text("Đ", "E"),
        PersonalPreferences.instance.text("ĐN", "SE"),
        PersonalPreferences.instance.text("N", "S"),
        'TN',
        PersonalPreferences.instance.text("T", "W"),
        'TB',
      ];

  static String get wmoClearDay =>
      PersonalPreferences.instance.text("Nắng", "Sunny");
  static String get wmoUnknown =>
      PersonalPreferences.instance.text("Không rõ", "Unknown");
  static Map<int, String> get wmo => {
        0: PersonalPreferences.instance.text("Trời quang", "Clear"),
        1: PersonalPreferences.instance.text("Ít mây", "Mostly clear"),
        2: PersonalPreferences.instance.text("Có mây rải rác", "Partly cloudy"),
        3: PersonalPreferences.instance.text("Nhiều mây", "Cloudy"),
        45: PersonalPreferences.instance.text("Sương mù", "Fog"),
        48: PersonalPreferences.instance
            .text("Sương mù đóng băng", "Freezing fog"),
        51: PersonalPreferences.instance.text("Mưa phùn nhẹ", "Light drizzle"),
        53: PersonalPreferences.instance.text("Mưa phùn", "Drizzle"),
        55: PersonalPreferences.instance.text("Mưa phùn dày", "Heavy drizzle"),
        56: PersonalPreferences.instance
            .text("Mưa phùn lạnh", "Freezing drizzle"),
        57: PersonalPreferences.instance
            .text("Mưa phùn lạnh dày", "Heavy freezing drizzle"),
        61: PersonalPreferences.instance.text("Mưa nhỏ", "Light rain"),
        63: PersonalPreferences.instance.text("Mưa vừa", "Moderate rain"),
        65: PersonalPreferences.instance.text("Mưa to", "Heavy rain"),
        66: PersonalPreferences.instance.text("Mưa lạnh", "Freezing rain"),
        67: PersonalPreferences.instance
            .text("Mưa lạnh to", "Heavy freezing rain"),
        71: PersonalPreferences.instance.text("Tuyết nhẹ", "Light snow"),
        73: PersonalPreferences.instance.text("Tuyết", "Snow"),
        75: PersonalPreferences.instance.text("Tuyết dày", "Heavy snow"),
        77: PersonalPreferences.instance.text("Mưa tuyết", "Snow grains"),
        80: PersonalPreferences.instance.text("Mưa rào nhẹ", "Light showers"),
        81: PersonalPreferences.instance.text("Mưa rào", "Showers"),
        82: PersonalPreferences.instance
            .text("Mưa rào rất to", "Violent showers"),
        85: PersonalPreferences.instance
            .text("Mưa tuyết nhẹ", "Light snow showers"),
        86: PersonalPreferences.instance
            .text("Mưa tuyết to", "Heavy snow showers"),
        95: PersonalPreferences.instance.text("Dông", "Thunderstorm"),
        96: PersonalPreferences.instance
            .text("Dông kèm mưa đá", "Thunderstorm with hail"),
        99: PersonalPreferences.instance
            .text("Dông kèm mưa đá lớn", "Thunderstorm with heavy hail"),
      };

  // Màn Tài khoản
  static String get accountTitle =>
      PersonalPreferences.instance.text("Tài khoản", "Account");
  static String get accountRole =>
      PersonalPreferences.instance.text("Vai trò", "Roles");
  static String get accountStatus =>
      PersonalPreferences.instance.text("Trạng thái", "Status");
  static String get accountStatusActive =>
      PersonalPreferences.instance.text("Hoạt động", "Active");
  static String get accountStatusLocked =>
      PersonalPreferences.instance.text("Bị khóa", "Locked");
  static String get accountRoleAdmin =>
      PersonalPreferences.instance.text("Quản trị viên", "Administrator");
  static String get accountRoleResearcher =>
      PersonalPreferences.instance.text("Nhà nghiên cứu", "Researcher");
  static String get accountRoleUser =>
      PersonalPreferences.instance.text("Người dùng", "User");
  static String get accountRoleAdminShort =>
      PersonalPreferences.instance.text("Quản trị", "Administration");
  static String get accountRoleResearcherShort =>
      PersonalPreferences.instance.text("Nghiên cứu", "Research");
  static String get accountGuestName =>
      PersonalPreferences.instance.text("Khách", "Guest");
  static String get accountGuestEmail =>
      PersonalPreferences.instance.text("Chưa đăng nhập", "Never signed in");
  static String get accountGuestStatus =>
      PersonalPreferences.instance.text("Chưa đăng nhập", "Never signed in");
  static String get accountNoEmail =>
      PersonalPreferences.instance.text("Chưa có email", "No email");
  static String get accountMenuProfile => PersonalPreferences.instance
      .text("Thông tin cá nhân", "Personal information");
  static String get accountMenuProfileDesc => PersonalPreferences.instance
      .text("Họ tên, email, ảnh đại diện", "Name, email, profile photo");
  static String get accountMenuPassword =>
      PersonalPreferences.instance.text("Đổi mật khẩu", "Change password");
  static String get accountMenuPasswordDesc => PersonalPreferences.instance
      .text("Bảo mật tài khoản", "Account security");
  static String get accountMenuHistory => PersonalPreferences.instance
      .text("Lịch sử hoạt động", "Activity history");
  static String get accountMenuHistoryDesc =>
      PersonalPreferences.instance.text("Hoạt động gần đây", "Recent activity");
  static String get accountMenuLogout =>
      PersonalPreferences.instance.text("Đăng xuất", "Sign out");
  static String get accountLoginTitle => PersonalPreferences.instance
      .text("Bạn chưa đăng nhập", "You are not signed in");
  static String get accountLoginDesc => PersonalPreferences.instance.text(
      "Đăng nhập để xem hồ sơ, đồng bộ dữ liệu và nhận thông báo thời tiết cá nhân hóa.",
      "Sign in to view your profile, sync data and receive personalized weather notifications.");
  static String get accountLoginButton =>
      PersonalPreferences.instance.text("Đăng nhập", "Sign in");
  static String get accountLoginLater =>
      PersonalPreferences.instance.text("Để sau", "Later");
  static String get accountLoadError => PersonalPreferences.instance.text(
      "Không tải được thông tin tài khoản.",
      "Could not load account information.");

  // Màn con Tài khoản: dùng chung
  static String get accountSave =>
      PersonalPreferences.instance.text("Lưu thay đổi", "Save changes");
  static String get accountCancelChanges =>
      PersonalPreferences.instance.text("Hủy thay đổi", "Discard changes");
  static String get accountClose =>
      PersonalPreferences.instance.text("Đóng", "Close");
  static String get accountYes =>
      PersonalPreferences.instance.text("Có", "Yes");
  static String get accountNo =>
      PersonalPreferences.instance.text("Không", "None");

  // Thông tin cá nhân (UC6.1)
  static String get accountProfileTitle => PersonalPreferences.instance
      .text("Thông tin cá nhân", "Personal information");
  static String get accountProfileSubtitle => PersonalPreferences.instance.text(
      "Họ tên, số điện thoại, đơn vị công tác",
      "Name, phone number, organization");
  static String get accountJoinedPrefix =>
      PersonalPreferences.instance.text("Tham gia ", "Tham gia ");
  static String get accountSectionProfile => PersonalPreferences.instance
      .text("THÔNG TIN CÁ NHÂN", "PERSONAL INFORMATION");
  static String get accountFullName =>
      PersonalPreferences.instance.text("Họ và tên", "Full name");
  static String get accountFullNameHint => PersonalPreferences.instance
      .text("Nhập họ và tên", "Enter your full name");
  static String get accountEmail =>
      PersonalPreferences.instance.text("Email", "Email");
  static String get accountPhone =>
      PersonalPreferences.instance.text("Số điện thoại", "Phone number");
  static String get accountPhoneHint =>
      PersonalPreferences.instance.text("0912 345 678", "0912 345 678");
  static String get accountOrganization =>
      PersonalPreferences.instance.text("Đơn vị công tác", "Organization");
  static String get accountOrganizationHint =>
      PersonalPreferences.instance.text("Trung tâm Dự báo KTTV Quốc gia",
          "National Center for Hydro-Meteorological Forecasting");
  static String get accountSectionRoles =>
      PersonalPreferences.instance.text("VAI TRÒ HỆ THỐNG", "SYSTEM ROLES");
  static String get accountRolesHint => PersonalPreferences.instance.text(
      "Vai trò do quản trị viên cấp, liên hệ quản trị viên nếu cần thay đổi.",
      "Roles are granted by administrators; contact an administrator if you need a change.");
  static String get accountProfileSaved => PersonalPreferences.instance
      .text("Đã lưu thông tin cá nhân", "Personal information saved");
  static String get accountFullNameRequired => PersonalPreferences.instance
      .text("Vui lòng nhập họ tên", "Please enter your full name");
  static String get accountFullNameTooLong => PersonalPreferences.instance.text(
      "Họ tên tối đa 150 ký tự", "Full name must be at most 150 characters");
  static String get accountPhoneInvalid => PersonalPreferences.instance
      .text("Số điện thoại không hợp lệ", "Invalid phone number");
  static String get accountOrganizationTooLong =>
      PersonalPreferences.instance.text("Đơn vị công tác tối đa 255 ký tự",
          "Organization must be at most 255 characters");

  // Đổi mật khẩu (UC6.2)
  static String get accountPasswordTitle =>
      PersonalPreferences.instance.text("Đổi mật khẩu", "Change password");
  static String get accountPasswordSetTitle =>
      PersonalPreferences.instance.text("Đặt mật khẩu", "Set password");
  static String get accountPasswordSubtitle => PersonalPreferences.instance
      .text("Bảo mật tài khoản", "Account security");
  static String get accountPasswordCurrent => PersonalPreferences.instance
      .text("Mật khẩu hiện tại", "Current password");
  static String get accountPasswordCurrentHint => PersonalPreferences.instance
      .text("Nhập mật khẩu hiện tại", "Enter current password");
  static String get accountPasswordNew =>
      PersonalPreferences.instance.text("Mật khẩu mới", "New password");
  static String get accountPasswordNewHint => PersonalPreferences.instance
      .text("Nhập mật khẩu mới", "Enter new password");
  static String get accountPasswordConfirm => PersonalPreferences.instance
      .text("Xác nhận mật khẩu mới", "Confirm new password");
  static String get accountPasswordConfirmHint => PersonalPreferences.instance
      .text("Nhập lại mật khẩu mới", "Re-enter new password");
  static String get accountPasswordRules => PersonalPreferences.instance
      .text("YÊU CẦU MẬT KHẨU", "PASSWORD REQUIREMENTS");
  static String get accountPasswordRuleLength => PersonalPreferences.instance
      .text("Tối thiểu 8 ký tự", "At least 8 characters");
  static String get accountPasswordRuleLetter => PersonalPreferences.instance
      .text("Có ít nhất một chữ cái", "At least one letter");
  static String get accountPasswordRuleDigit => PersonalPreferences.instance
      .text("Có ít nhất một chữ số", "At least one digit");
  static String get accountPasswordRuleSpecial =>
      PersonalPreferences.instance.text("Có ký tự đặc biệt (khuyến nghị)",
          "Contains a special character (recommended)");
  static String get accountPasswordRuleMatch => PersonalPreferences.instance
      .text("Mật khẩu nhập lại khớp", "Passwords match");
  static String get accountPasswordNote => PersonalPreferences.instance.text(
      "Đổi mật khẩu xong, các thiết bị khác sẽ bị đăng xuất. Thiết bị này vẫn giữ đăng nhập.",
      "Changing your password signs out other devices. This device stays signed in.");
  static String get accountPasswordFirstTime => PersonalPreferences.instance.text(
      "Tài khoản của bạn đăng nhập bằng Google hoặc mã OTP. Đặt mật khẩu để có thể đăng nhập bằng email / SĐT và mật khẩu.",
      "You signed in using Google or OTP. Set a password to sign in using your email or phone number.");
  static String get accountPasswordUpdate =>
      PersonalPreferences.instance.text("Cập nhật mật khẩu", "Update password");
  static String get accountPasswordSetButton =>
      PersonalPreferences.instance.text("Đặt mật khẩu", "Set password");
  static String get accountPasswordButtonHint =>
      PersonalPreferences.instance.text("Nút bật khi đủ các yêu cầu bắt buộc",
          "Available when all required conditions are met");
  static String get accountPasswordChanged => PersonalPreferences.instance.text(
      "Đổi mật khẩu thành công. Các thiết bị khác đã bị đăng xuất.",
      "Password changed. Other devices have been signed out.");
  static String get accountPasswordSetDone =>
      PersonalPreferences.instance.text("Đã đặt mật khẩu", "Password set");
  static String get accountPasswordCurrentRequired =>
      PersonalPreferences.instance.text("Vui lòng nhập mật khẩu hiện tại",
          "Please enter your current password");

  // Lịch sử hoạt động (UC6.6)
  static String get accountActivityTitle => PersonalPreferences.instance
      .text("Lịch sử hoạt động", "Activity history");
  static String get accountActivitySubtitle => PersonalPreferences.instance
      .text("Các thao tác trên tài khoản của bạn", "Actions on your account");
  static String get accountActivityEmpty => PersonalPreferences.instance
      .text("Chưa có hoạt động phù hợp", "No matching activity yet");
  static String get accountActivityLoadError =>
      PersonalPreferences.instance.text(
          "Không tải được lịch sử hoạt động, vui lòng thử lại.",
          "Could not load your activity history, please try again.");
  static String get accountRangeTitle =>
      PersonalPreferences.instance.text("Khoảng thời gian", "Date range");
  static String get accountRangeAll =>
      PersonalPreferences.instance.text("Mọi thời gian", "All time");
  static String get accountRangeToday =>
      PersonalPreferences.instance.text("Hôm nay", "Today");
  static String get accountRange7Days =>
      PersonalPreferences.instance.text("7 ngày qua", "Last 7 days");
  static String get accountRange30Days =>
      PersonalPreferences.instance.text("30 ngày qua", "Last 30 days");
  static String get accountActionTitle =>
      PersonalPreferences.instance.text("Loại hành động", "Action type");
  static String get accountActionAll =>
      PersonalPreferences.instance.text("Tất cả hành động", "All actions");
  static String get accountGroupToday =>
      PersonalPreferences.instance.text("HÔM NAY", "TODAY");
  static String get accountGroupYesterday =>
      PersonalPreferences.instance.text("HÔM QUA · ", "YESTERDAY · ");
  static String get accountResultSuccess =>
      PersonalPreferences.instance.text("Thành công", "Succeeded");
  static String get accountResultFailure =>
      PersonalPreferences.instance.text("Thất bại", "Failed");
  static String get accountDeviceMobile => PersonalPreferences.instance
      .text("Ứng dụng di động", "Mobile application");
  static String get accountDeviceOther =>
      PersonalPreferences.instance.text("Thiết bị khác", "Other device");
  static String get accountAllDevicesLoggedOut =>
      PersonalPreferences.instance.text("Mọi thiết bị khác đã đăng xuất",
          "All other devices have been signed out");
  static String get accountFirstPassword => PersonalPreferences.instance
      .text("Đặt mật khẩu lần đầu", "First password");
  static String get accountFactTime =>
      PersonalPreferences.instance.text("Thời gian", "Time");
  static String get accountFactIp =>
      PersonalPreferences.instance.text("Địa chỉ IP", "IP address");
  static String get accountFactDevice =>
      PersonalPreferences.instance.text("Thiết bị", "Device");
  static String get accountFactTarget =>
      PersonalPreferences.instance.text("Đối tượng", "Target");
  static String get accountFactError =>
      PersonalPreferences.instance.text("Lý do", "Reason");
  static String get accountDiffTitle => PersonalPreferences.instance
      .text("DỮ LIỆU TRƯỚC / SAU", "BEFORE / AFTER");
  static String get accountDiffField =>
      PersonalPreferences.instance.text("Thông tin", "Info");
  static String get accountDiffBefore =>
      PersonalPreferences.instance.text("Trước", "Before");
  static String get accountDiffAfter =>
      PersonalPreferences.instance.text("Sau", "After");
  static String get accountDiffNone => PersonalPreferences.instance.text(
      "Thao tác này không kèm dữ liệu thay đổi.",
      "This action has no recorded changes.");

  static Map<String, String> get auditActions => {
        'LOGIN': PersonalPreferences.instance.text("Đăng nhập", "Sign in"),
        'LOGOUT': PersonalPreferences.instance.text("Đăng xuất", "Sign out"),
        'REGISTER': PersonalPreferences.instance.text("Đăng ký", "Sign up"),
        'PASSWORD_CHANGE': PersonalPreferences.instance
            .text("Đổi mật khẩu", "Change password"),
        'PROFILE_UPDATE': PersonalPreferences.instance
            .text("Cập nhật hồ sơ", "Update profile"),
        'ROLE_CHANGE': PersonalPreferences.instance
            .text("Đổi vai trò người dùng", "Change user role"),
        'USER_LOCK':
            PersonalPreferences.instance.text("Khóa tài khoản", "Lock account"),
        'USER_UNLOCK': PersonalPreferences.instance
            .text("Mở khóa tài khoản", "Unlock account"),
        'USER_CREATE':
            PersonalPreferences.instance.text("Thêm người dùng", "Add user"),
      };

  /// Trường trong before / after của nhật ký, trùng web.
  static Map<String, String> get auditFields => {
        'method': PersonalPreferences.instance
            .text("Cách đăng nhập", "Sign-in method"),
        'identifier':
            PersonalPreferences.instance.text("Tên đăng nhập", "Sign-in name"),
        'allDevices':
            PersonalPreferences.instance.text("Mọi thiết bị", "All devices"),
        'firstPassword': PersonalPreferences.instance
            .text("Đặt mật khẩu lần đầu", "First password"),
        'roles': PersonalPreferences.instance.text("Vai trò", "Roles"),
        'status': PersonalPreferences.instance.text("Trạng thái", "Status"),
        'reason': PersonalPreferences.instance.text("Lý do", "Reason"),
        'fullName': PersonalPreferences.instance.text("Họ tên", "Full name"),
        'email': 'Email',
        'phone': PersonalPreferences.instance.text("SĐT", "Phone"),
        'organization':
            PersonalPreferences.instance.text("Đơn vị", "Organization"),
      };

  static Map<String, String> get auditLoginMethods => {
        'PASSWORD': PersonalPreferences.instance.text("Mật khẩu", "Password"),
        'OTP': PersonalPreferences.instance.text("Mã OTP", "OTP code"),
        'GOOGLE': 'Google',
        'MICROSOFT': 'Microsoft',
      };

  static Map<String, String> get auditUserStatus => {
        'ACTIVE': PersonalPreferences.instance.text("Hoạt động", "Active"),
        'LOCKED': PersonalPreferences.instance.text("Đã khóa", "Locked"),
      };

  static Map<String, String> get auditRoles => {
        'USER': PersonalPreferences.instance.text("Người dùng", "User"),
        'RESEARCHER':
            PersonalPreferences.instance.text("Nhà nghiên cứu", "Researcher"),
        'ADMIN':
            PersonalPreferences.instance.text("Quản trị viên", "Administrator"),
      };

  /// Lý do thất bại theo errorCode của nhật ký (không hiện mã kỹ thuật).
  static Map<String, String> get auditErrors => {
        'auth.credentials.invalid': PersonalPreferences.instance
            .text("Sai tài khoản hoặc mật khẩu", "Invalid account or password"),
        'auth.password.currentInvalid': PersonalPreferences.instance
            .text("Sai mật khẩu hiện tại", "Incorrect current password"),
        'auth.password.changedConcurrently': PersonalPreferences.instance.text(
            "Mật khẩu vừa được đổi ở nơi khác",
            "Password was changed elsewhere"),
        'auth.account.locked': PersonalPreferences.instance
            .text("Tài khoản bị khóa", "Account is locked"),
        'auth.user.notFound': PersonalPreferences.instance
            .text("Không tìm thấy tài khoản", "Account not found"),
        'auth.google.idTokenInvalid': PersonalPreferences.instance
            .text("Đăng nhập Google không hợp lệ", "Invalid Google sign-in"),
        'auth.google.idTokenExpired': PersonalPreferences.instance.text(
            "Phiên đăng nhập Google đã hết hạn",
            "Google sign-in session has expired"),
        'auth.social.loginFailed': PersonalPreferences.instance.text(
            "Đăng nhập bằng tài khoản liên kết thất bại",
            "Social sign-in failed"),
        'auth.otp.wrong':
            PersonalPreferences.instance.text("Sai mã OTP", "Incorrect OTP"),
        'auth.otp.expired': PersonalPreferences.instance
            .text("Mã OTP đã hết hạn", "OTP has expired"),
        'auth.otp.notFound': PersonalPreferences.instance
            .text("Mã OTP không hợp lệ", "Invalid OTP"),
        'auth.otp.tooManyAttempts': PersonalPreferences.instance.text(
            "Nhập sai mã OTP quá nhiều lần", "Too many incorrect OTP attempts"),      };
  static String get accountFailureUnknown => PersonalPreferences.instance
      .text("Thao tác không thành công", "Action failed");

  // Màn Đăng nhập / Đăng ký
  static String get authBrand =>
      PersonalPreferences.instance.text("WeatherTwin AI", "WeatherTwin AI");
  static String get authBrandSub => PersonalPreferences.instance
      .text("Digital Twin System", "Digital Twin System");
  static String get authLoginTitle =>
      PersonalPreferences.instance.text("Đăng nhập", "Sign in");
  static String get authLoginSubtitle => PersonalPreferences.instance.text(
      "Chào mừng trở lại! Vui lòng đăng nhập.",
      "Welcome back! Please sign in.");
  static String get authEmail =>
      PersonalPreferences.instance.text("Email", "Email");
  static String get authEmailHint =>
      PersonalPreferences.instance.text("you@example.com", "you@example.com");
  static String get authPassword =>
      PersonalPreferences.instance.text("Mật khẩu", "Password");
  static String get authPasswordHint =>
      PersonalPreferences.instance.text("••••••••", "••••••••");
  static String get authRemember =>
      PersonalPreferences.instance.text("Ghi nhớ đăng nhập", "Remember me");
  static String get authForgot =>
      PersonalPreferences.instance.text("Quên mật khẩu?", "Forgot password?");
  static String get authForgotSoon => PersonalPreferences.instance.text(
      "Chức năng quên mật khẩu đang được phát triển",
      "Password recovery is coming soon");
  static String get authLoginButton =>
      PersonalPreferences.instance.text("Đăng nhập", "Sign in");
  static String get authOrContinue => PersonalPreferences.instance
      .text("hoặc tiếp tục với", "or continue with");
  static String get authGoogle => PersonalPreferences.instance
      .text("Tiếp tục với Google", "Continue with Google");
  static String get authGoogleFailed => PersonalPreferences.instance.text(
      "Không đăng nhập được bằng Google, vui lòng thử lại",
      "Could not sign in with Google. Please try again.");
  static String get authNoAccount => PersonalPreferences.instance
      .text("Chưa có tài khoản?", "Don't have an account?");
  static String get authRegisterNow =>
      PersonalPreferences.instance.text("Đăng ký ngay", "Sign up now");
  static String get authTerms => PersonalPreferences.instance.text(
      "Bằng việc đăng nhập, bạn đồng ý với Điều khoản sử dụng và Chính sách bảo mật của WeatherTwin AI.",
      "By signing in, you agree to WeatherTwin AI Terms of Use and Privacy Policy.");
  static String get authSecurity => PersonalPreferences.instance
      .text("Bảo mật bởi WeatherTwin AI", "Secured by WeatherTwin AI");
  static String get authRegisterTitle =>
      PersonalPreferences.instance.text("Tạo tài khoản", "Create account");
  static String get authRegisterSubtitle => PersonalPreferences.instance.text(
      "Đăng ký để sử dụng WeatherTwin AI.", "Sign up to use WeatherTwin AI.");
  static String get authFullName =>
      PersonalPreferences.instance.text("Họ và tên", "Full name");
  static String get authFullNameHint =>
      PersonalPreferences.instance.text("Nguyễn Văn An", "Nguyen Van An");
  static String get authConfirmPassword => PersonalPreferences.instance
      .text("Xác nhận mật khẩu", "Confirm password");
  static String get authAcceptTerms => PersonalPreferences.instance.text(
      "Tôi đồng ý với Điều khoản & Chính sách",
      "I agree to the Terms & Privacy Policy");
  static String get authRegisterButton =>
      PersonalPreferences.instance.text("Tạo tài khoản", "Create account");
  static String get authHaveAccount => PersonalPreferences.instance
      .text("Đã có tài khoản?", "Already have an account?");
  static String get authLoginLink =>
      PersonalPreferences.instance.text(" Đăng nhập", " Sign in");
  static String get authIdentifierRequired => PersonalPreferences.instance.text(
      "Vui lòng nhập email hoặc số điện thoại",
      "Please enter your email or phone number");
  static String get authIdentifierInvalid => PersonalPreferences.instance.text(
      "Email hoặc số điện thoại không hợp lệ", "Invalid email or phone number");
  static String get authPasswordRequired => PersonalPreferences.instance
      .text("Vui lòng nhập mật khẩu", "Please enter your password");
  static String get authFullNameRequired => PersonalPreferences.instance
      .text("Vui lòng nhập họ tên", "Please enter your full name");
  static String get authEmailRequired => PersonalPreferences.instance
      .text("Vui lòng nhập email", "Please enter your email");
  static String get authEmailInvalid => PersonalPreferences.instance
      .text("Email không hợp lệ", "Invalid email address");
  static String get authPasswordMinLength => PersonalPreferences.instance.text(
      "Mật khẩu tối thiểu 8 ký tự",
      "Password must contain at least 8 characters");
  static String get authPasswordLettersDigits =>
      PersonalPreferences.instance.text("Mật khẩu phải chứa cả chữ và số",
          "Password must contain both letters and digits");
  static String get authPasswordMismatch => PersonalPreferences.instance
      .text("Mật khẩu nhập lại không khớp", "Passwords do not match");
  static String get authAcceptTermsRequired =>
      PersonalPreferences.instance.text("Bạn cần đồng ý với điều khoản sử dụng",
          "You must accept the terms of use");
  static String get authNetworkError => PersonalPreferences.instance.text(
      "Không kết nối được máy chủ, vui lòng kiểm tra mạng và thử lại",
      "Cannot reach the server, please check your connection and try again");
  static String get authTimeout => PersonalPreferences.instance.text(
      "Máy chủ phản hồi quá lâu, vui lòng thử lại",
      "The server took too long to respond, please try again");
  static String get authSessionExpired => PersonalPreferences.instance.text(
      "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại",
      "Your session has expired, please sign in again");

  // Màn Khởi động
  static String get splashTitle =>
      PersonalPreferences.instance.text("Khởi động", "Starting");
  static String get splashChecking => PersonalPreferences.instance
      .text("Đang kiểm tra phiên đăng nhập...", "Checking your session...");
  static String get mapAlerts =>
      PersonalPreferences.instance.text("Cảnh báo", "Warning");
  static String get mapToday =>
      PersonalPreferences.instance.text("Hôm nay", "Today");
  static String get mapNext48 =>
      PersonalPreferences.instance.text("48 giờ", "48 hours");
  static String get mapDangerOnly =>
      PersonalPreferences.instance.text("Chỉ nguy hiểm", "Danger only");
  static String get mapAlertsEmpty => PersonalPreferences.instance.text(
      "Không có cảnh báo trong khoảng đã chọn",
      "No alerts in the selected period");
  static String get mapAlertsError => PersonalPreferences.instance
      .text("Không tải được cảnh báo", "Could not load alerts");
  static String get mapLayerThunder =>
      PersonalPreferences.instance.text("CAPE (năng lượng đối lưu)",
          "CAPE (convective available potential energy)");
  static String get mapLayerUv => PersonalPreferences.instance.text("UV", "UV");
  static String get mapAlertCount =>
      PersonalPreferences.instance.text("cảnh báo", "alerts");
  static String get mapAlertActive =>
      PersonalPreferences.instance.text("đang hiệu lực", "active");
  static String get mapAlertUpdated =>
      PersonalPreferences.instance.text("Cập nhật", "Updated");
  static String get mapAlertHorizon => PersonalPreferences.instance
      .text("Dự báo 48 giờ tới", "Forecast for the next 48 hours");

  // Trợ lý AI (Module 4)
  static String get accountMenuAssistant =>
      PersonalPreferences.instance.text("Trợ lý AI", "AI assistant");
  static String get accountMenuAssistantDesc => PersonalPreferences.instance
      .text("Hỏi đáp thời tiết, mô phỏng", "Weather Q&A, simulations");
  static String get chatTitle => PersonalPreferences.instance
      .text("Trợ lý WeatherTwin AI", "WeatherTwin AI assistant");
  static String get chatSubtitle => PersonalPreferences.instance.text(
      "Hỏi về thời tiết, AQI, cảnh báo", "Ask about weather, AQI, advisories");
  static String get chatWelcomeTitle => PersonalPreferences.instance
      .text("Xin chào, mình có thể giúp gì?", "Hi, how can I help?");
  static String get chatWelcomeHint => PersonalPreferences.instance.text(
      "Hỏi mình về thời tiết, dự báo, AQI, cảnh báo bão/lũ hoặc đề xuất kịch bản mô phỏng.",
      "Ask about weather, forecasts, AQI, storm/flood advisories, or propose simulation scenarios.");
  static String get chatSuggestWeather => PersonalPreferences.instance.text(
      "Thời tiết Hà Nội hôm nay thế nào?",
      "What's the weather in Hanoi today?");
  static String get chatSuggestAqi => PersonalPreferences.instance.text(
      "Chất lượng không khí ở TP. Hồ Chí Minh ra sao?",
      "How is the air quality in Ho Chi Minh City?");
  static String get chatSuggestStorm => PersonalPreferences.instance.text(
      "Có cảnh báo bão hoặc lũ nào gần đây không?",
      "Are there any recent storm or flood advisories?");
  static String get chatSuggestSimulation => PersonalPreferences.instance.text(
      "Đề xuất kịch bản mô phỏng mưa lớn ở Đà Nẵng",
      "Suggest a heavy-rain simulation scenario for Da Nang");
  static String get chatPlaceholder => PersonalPreferences.instance
      .text("Nhập câu hỏi...", "Type a question...");
  static String get chatThinking => PersonalPreferences.instance
      .text("Đang phân tích dữ liệu...", "Analyzing live data...");
  static String get chatNewChat => PersonalPreferences.instance
      .text("Cuộc trò chuyện mới", "New conversation");
  static String get chatHistory =>
      PersonalPreferences.instance.text("Lịch sử trò chuyện", "Chat history");
  static String get chatHistoryEmpty => PersonalPreferences.instance
      .text("Chưa có cuộc trò chuyện nào", "No conversations yet");
  static String get chatDelete => PersonalPreferences.instance
      .text("Xóa cuộc trò chuyện", "Delete conversation");
  static String get chatActionRegion =>
      PersonalPreferences.instance.text("Khu vực", "Region");
  static String get chatActionHorizon =>
      PersonalPreferences.instance.text("Thời lượng", "Horizon");
  static String get chatActionParams =>
      PersonalPreferences.instance.text("Tham số", "Parameters");
  static String get chatActionConfirm =>
      PersonalPreferences.instance.text("Xác nhận chạy", "Confirm & run");
  static String get chatActionCancel =>
      PersonalPreferences.instance.text("Hủy", "Cancel");
  static String get chatStatusPending =>
      PersonalPreferences.instance.text("Chờ xác nhận", "Pending");
  static String get chatStatusConfirmed =>
      PersonalPreferences.instance.text("Đã chạy", "Confirmed");
  static String get chatStatusCancelled =>
      PersonalPreferences.instance.text("Đã hủy", "Cancelled");
  static String get chatStatusFailed =>
      PersonalPreferences.instance.text("Thất bại", "Failed");
  static String get chatLoadError => PersonalPreferences.instance
      .text("Không tải được lịch sử trò chuyện", "Could not load chat history");
  static String get chatSendError => PersonalPreferences.instance
      .text("Không gửi được tin nhắn", "Could not send message");
  static String get chatActionError => PersonalPreferences.instance.text(
      "Không xử lý được thao tác mô phỏng",
      "Could not process simulation action");
  static String get chatDeleteError => PersonalPreferences.instance.text(
      "Không xóa được cuộc trò chuyện", "Could not delete the conversation");

  // Biểu đồ diễn biến & so sánh hôm qua (màn Thời tiết)
  static String get trendChartTitle => PersonalPreferences.instance
      .text("DIỄN BIẾN THEO THỜI GIAN", "TREND OVER TIME");
  static String get trendHumidity =>
      PersonalPreferences.instance.text("Độ ẩm", "Humidity");
  static String get trendWind =>
      PersonalPreferences.instance.text("Gió", "Wind");
  static String get trendRain =>
      PersonalPreferences.instance.text("Khả năng mưa", "Rain chance");
  static String get trendTemp =>
      PersonalPreferences.instance.text("Nhiệt độ", "Temperature");
  static String get trendRangeHourly =>
      PersonalPreferences.instance.text("24 giờ", "24 hours");
  static String get trendRangeDaily =>
      PersonalPreferences.instance.text("7 ngày", "7 days");
  static String get trendStatMax =>
      PersonalPreferences.instance.text("Cao nhất", "Highest");
  static String get trendStatMin =>
      PersonalPreferences.instance.text("Thấp nhất", "Lowest");
  static String get trendStatAvg =>
      PersonalPreferences.instance.text("Trung bình", "Average");
  static String get compareTitle =>
      PersonalPreferences.instance.text("SO SÁNH VỚI HÔM QUA", "VS YESTERDAY");
  static String get compareYesterday =>
      PersonalPreferences.instance.text("Hôm qua", "Yesterday");
  static String get compareToday =>
      PersonalPreferences.instance.text("Hôm nay", "Today");
  static String get compareTempAvg => PersonalPreferences.instance
      .text("Nhiệt độ trung bình", "Average temperature");
  static String get compareHumidityAvg =>
      PersonalPreferences.instance.text("Độ ẩm trung bình", "Average humidity");
  static String get comparePrecipTotal =>
      PersonalPreferences.instance.text("Tổng lượng mưa", "Total rainfall");
  static String get compareWindAvg =>
      PersonalPreferences.instance.text("Gió trung bình", "Average wind");
  static String get compareFlat =>
      PersonalPreferences.instance.text("Không đổi", "No change");

  // Tin thời tiết (GET /news/weather)
  static String get newsTitle =>
      PersonalPreferences.instance.text("Tin thời tiết", "Weather news");
  static String newsUpdatedAt(String time) =>
      PersonalPreferences.instance.text("Cập nhật $time", "Updated $time");
  static String newsSourceNote(String sources) => PersonalPreferences.instance.text(
      "Nguồn: $sources (RSS công khai). Bấm vào bài để đọc bản gốc trên trang báo.",
      "Sources: $sources (public RSS). Tap an article to read it on the publisher's site.");
  static String get newsRefresh =>
      PersonalPreferences.instance.text("Tải lại", "Refresh");
  static String get newsYesterday =>
      PersonalPreferences.instance.text("Hôm qua", "Yesterday");
  static String get newsUnknownDay =>
      PersonalPreferences.instance.text("Chưa rõ ngày đăng", "Unknown date");
  static String newsDayCount(int count) => PersonalPreferences.instance
      .text("$count bài", count == 1 ? "1 article" : "$count articles");
  static String get newsJustNow =>
      PersonalPreferences.instance.text("Vừa xong", "Just now");
  static String newsMinutesAgo(int m) =>
      PersonalPreferences.instance.text("$m phút trước", "${m}m ago");
  static String newsHoursAgo(int h) =>
      PersonalPreferences.instance.text("$h giờ trước", "${h}h ago");
  static String get newsRead =>
      PersonalPreferences.instance.text("Đọc bài", "Read");
  static String get newsEmpty => PersonalPreferences.instance
      .text("Chưa có bài báo thời tiết nào", "No weather news yet");
  static String get newsEmptyHint => PersonalPreferences.instance.text(
      "Hệ thống đọc tin mỗi 15 phút, hãy quay lại sau.",
      "News is fetched every 15 minutes, please check back later.");
  static String get newsLoadError => PersonalPreferences.instance
      .text("Không tải được tin thời tiết", "Couldn't load weather news");
  static String get newsOfflineHint => PersonalPreferences.instance.text(
      "Kiểm tra kết nối mạng rồi thử lại. Kéo xuống để tải lại danh sách.",
      "Check your connection and try again. Pull down to reload.");
  static String get newsOpenInBrowser => PersonalPreferences.instance
      .text("Mở bằng trình duyệt", "Open in browser");
  static String get newsCopyLink =>
      PersonalPreferences.instance.text("Sao chép liên kết", "Copy link");
  static String get newsShare =>
      PersonalPreferences.instance.text("Chia sẻ bài viết", "Share article");
  static String get newsLinkCopied =>
      PersonalPreferences.instance.text("Đã sao chép liên kết", "Link copied");
  static String get newsOpenFailed => PersonalPreferences.instance
      .text("Không mở được liên kết này.", "Couldn't open this link.");
  static String get newsPageError => PersonalPreferences.instance
      .text("Không tải được trang báo", "Couldn't load the article");
  static String get newsPageErrorHint => PersonalPreferences.instance.text(
      "Trang báo không phản hồi hoặc mất kết nối. Thử lại hoặc mở bằng trình duyệt.",
      "The site didn't respond or you're offline. Retry or open it in your browser.");
  static String get newsBack =>
      PersonalPreferences.instance.text("Trang trước", "Back");
  static String get newsForward =>
      PersonalPreferences.instance.text("Trang sau", "Forward");
  static String get newsReload =>
      PersonalPreferences.instance.text("Tải lại trang", "Reload");
  static String get newsClose =>
      PersonalPreferences.instance.text("Đóng", "Close");
  static String get newsMore =>
      PersonalPreferences.instance.text("Tùy chọn", "More");
}
