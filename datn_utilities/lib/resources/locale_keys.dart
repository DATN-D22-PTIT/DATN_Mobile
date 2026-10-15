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
  static const String tabSimulation = 'Mô phỏng';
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
  static const String mapDefaultSource = 'Open-Meteo';
  static const String mapSelectedPlace = 'Vị trí đã chọn';
  static const String mapMyLocation = 'Vị trí của tôi';
  static const String mapLocating = 'Đang lấy thông tin vị trí...';
  static const String mapOutsideVietnam = 'Vị trí nằm ngoài lãnh thổ Việt Nam.';
  static const String mapNoPlaceData = 'Chưa có số liệu thời tiết tại điểm này.';
  static const String mapApproximate =
      'Không kết nối được máy chủ, đang hiển thị thông tin gần đúng theo ranh giới tỉnh.';
  static const String mapBoundaryError =
      'Không tải được ranh giới tỉnh/thành. Vui lòng thử lại.';
  static const String mapZoneHoangSa = 'Đặc khu Hoàng Sa, TP. Đà Nẵng';
  static const String mapIslandHoangSa = 'Quần đảo Hoàng Sa';
  static const String mapIslandTruongSa = 'Quần đảo Trường Sa';
  static const String mapSovereigntyHoangSa = 'Quần đảo Hoàng Sa (TP. Đà Nẵng)';
  static const String mapSovereigntyTruongSa = 'Quần đảo Trường Sa (tỉnh Khánh Hòa)';
  static const String mapSovereigntyEastSea = 'Biển Đông';
  static const String mapZoneTruongSa = 'Đặc khu Trường Sa, tỉnh Khánh Hòa';
  static const String mapSearchGroupProvince = 'Tỉnh/thành';
  static const String mapSearchGroupCommune = 'Xã/phường';
  static const String mapSearchGroupLandmark = 'Địa danh';
  static const String mapSearchGroupPoi = 'Địa điểm';
  static const String mapSearchGroupAddress = 'Địa chỉ';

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

  /// Mô tả mã thời tiết WMO (Open-Meteo weather_code), trùng bản dịch web.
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
}
