# DEVELOPMENT STATUS - Weather Map (Bản đồ)

Feature: `weather_map`
Last updated: `2026-10-15`

## Status

| Bước | Trạng thái | Ghi chú |
|---|---|---|
| Dev | Done | Screen, model/, repository/, service/, widgets/ (đúng cấu trúc rules) |
| Review | Done | Theo `rules/review/review-criteria.md` (review tĩnh) |
| Fix | Done | Token hoá màu/text/chuỗi, tách widget |
| Verify | Pending | Chưa chạy `flutter pub get` / `flutter analyze` / chạy máy ảo |

## Phạm vi đã làm

- Bấm tab "Bản đồ" ở `WeatherBottomNav` -> mở `WeatherMapScreen` toàn màn hình (không bottom nav).
- Bản đồ nền MapLibre lấy style `/api/v1/map/style.json` từ `/map/config` (giống web), lỗi thì dùng nền tối giản.
- Tô màu 34 tỉnh theo lớp Nhiệt độ / Mây / Gió / Lượng mưa (`/map/weather`, thiếu thì lấy `/map/weather/all`).
- Chú giải dọc theo thang màu, bảng chọn lớp, nút định vị (`/geo/my-location`).
- Tìm kiếm 2 pha (`/geo/search/suggest` local -> đầy đủ), Enter = `/geo/search`, chọn kết quả -> `/geo/reverse`.
- Bấm tỉnh -> viền đậm + ghim + callout + bảng chi tiết 6 chỉ số.
- Mức xã/phường (2026-10-15): từ zoom 9 (`communeMinZoom`) hiện ranh giới + tô màu xã của tối đa 6 tỉnh
  trong khung nhìn; bấm xã -> viền đậm + thời tiết tại xã (`/geo/reverse`, lớp xã feelsLike/uv/pressure).
  Tìm kiếm / định vị ra xã cũng viền đậm xã đó.
- Tự tải lại thời tiết mỗi 10 phút.
- Nhãn chủ quyền "Quần đảo Hoàng Sa (TP. Đà Nẵng)", "Quần đảo Trường Sa (tỉnh Khánh Hòa)", "Biển Đông"
  lấy từ `sovereigntyLabels` của `/map/config` (bản đồ nền ẩn nhãn vùng này, web cũng tự vẽ), hiện từ zoom 4.
- Bấm vào vùng quần đảo (ở mọi mức zoom, `kSovereigntyZones`) -> tên quần đảo + thời tiết tại quần đảo
  (`/geo/reverse` tại điểm biển 16.6,112.0 / 8.6,111.8), không bù số liệu đất liền của Đà Nẵng / Khánh Hòa.

## Chưa làm / TODO

- Bản đồ nhiệt nội suy, thanh thời gian 24 giờ, cảnh báo, bão, sóng biển, lũ, radar (web đã có).
- Chế độ tối (dùng `darkStyleUrl`).
- Nút "Xem dự báo" từ bảng chi tiết sang màn Dự báo của tỉnh.

## Verification

- `dart format`: chưa chạy (không có Flutter SDK trong môi trường thực hiện).
- `flutter analyze`: chưa chạy - cần chạy sau `flutter pub get` (thêm `maplibre_gl`).
