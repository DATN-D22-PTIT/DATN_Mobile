/// Đường dẫn icon SVG trong `datn_utilities/assets/svgs` (xuất từ Figma,
/// bộ Feather). Dùng qua [AppSvgIcon] để tự gắn `package: datn_utilities`.
class AppSvgs {
  AppSvgs._();

  static const String package = 'datn_utilities';
  static const String _dir = 'assets/svgs';

  // Thời tiết
  static const String sun = '$_dir/ic_sun.svg';
  static const String sunSmall = '$_dir/ic_sun_small.svg';
  static const String moon = '$_dir/ic_moon.svg';
  static const String cloud = '$_dir/ic_cloud.svg';
  static const String cloudRain = '$_dir/ic_cloud_rain.svg';
  static const String cloudDrizzle = '$_dir/ic_cloud_drizzle.svg';
  static const String cloudLightning = '$_dir/ic_cloud_lightning.svg';

  // Chỉ số / tiêu đề mục
  static const String clock = '$_dir/ic_clock.svg';
  static const String calendar = '$_dir/ic_calendar.svg';
  static const String wind = '$_dir/ic_wind.svg';
  static const String droplet = '$_dir/ic_droplet.svg';
  static const String activity = '$_dir/ic_activity.svg';

  // Bottom navigation
  static const String map = '$_dir/ic_map.svg';
  static const String sliders = '$_dir/ic_sliders.svg';
  static const String barChart = '$_dir/ic_bar_chart_2.svg';
  static const String user = '$_dir/ic_user.svg';
}
