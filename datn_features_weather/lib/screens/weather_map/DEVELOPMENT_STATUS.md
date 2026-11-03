# DEVELOPMENT STATUS - Weather Map (Bản đồ)

Feature: `weather_map`
Last updated: `2026-11-03`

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
- Dự báo 12 giờ tới kiểu iPhone (2026-10-28, theo Figma "Bản đồ – chạy 12 giờ tới, theo giao diện app"):
  - Mốc giờ lấy từ `/map/weather/times` (12 mốc đầu), giờ khác "Bây giờ" lấy `/map/weather?time=`.
  - Chưa chọn nơi nào: thanh thời gian ở đáy (nút ▶/⏸, "<Lớp> · Dự báo 12 giờ", ô giờ, thanh trượt 12 mốc).
    Đang chọn tỉnh/xã: thanh thu gọn trong bảng chi tiết, dòng "Dự báo HH:mm, dd/MM/yyyy", callout thêm " · HH:00",
    8 chỉ số của nơi đang chọn đổi theo giờ.
  - Bấm ▶: tải trước cả 12 giờ, chạy liên tục ~0,7s/giờ, màu nội suy giữa hai giờ (nhịp 50ms, tiến độ theo đồng hồ thực); núm trượt tiến liền mạch, hết vòng quay lại
    "Bây giờ" và chạy tiếp tới khi bấm ⏸. Giờ kế tiếp chưa tải xong thì đứng chờ. Kéo/bấm thanh trượt = dừng + tua.
  - Hiệu năng: màu theo giờ đổi bằng biểu thức `match` theo mã (không gửi lại GeoJSON ranh giới); biểu thức trùng
    thì bỏ qua; chỉ thanh thời gian dựng lại mỗi nhịp. `setLayerProperties` gửi cả thuộc tính null nên luôn gửi kèm
    `fill-opacity`.

- Mô phỏng What-if trên bản đồ (2026-11-03, theo Figma section "Bản đồ – Mô phỏng What-if theo tỉnh"):
  - Bỏ tab "Mô phỏng" ở `WeatherBottomNav` (còn 4 tab) và icon `ic_sliders.svg`.
  - Bảng chi tiết tỉnh/xã có nút "Mô phỏng": dừng phát dự báo, ẩn thanh thời gian, chốt số liệu đang xem làm gốc
    (`MapSimulationModel`), 6 ô có bút chì; chạm ô -> khung NHẬP SỐ (bàn phím số, `,`/`.`, chính xác 0,1, kiểm tra khoảng hợp lệ
    từng thông số, sai thì báo lỗi + khoá Xong; hàng gợi ý "Cộng / trừ nhanh" ±bước theo thông số,
    VD nhiệt độ −1 −0.5 −0.1 +0.1 +0.5 +1; Về gốc / Xong). Không dùng thanh kéo: lệch 0,1 đã đổi kết quả nhiều.
  - Số liệu bản đồ (callout, bảng chi tiết, ô mô phỏng) hiện đúng giá trị backend: tối đa 2 chữ số lẻ, bỏ số 0
    thừa (`formatDecimal`: 27.00 -> 27, 2.80 -> 2.8); nhập mô phỏng chính xác 0,01.
  - Ô đã sửa: viền xanh + nhãn chênh lệch + giá trị gốc; "Khôi phục gốc" xoá hết; "Hủy" thoát chế độ mô phỏng.
  - Chọn nơi khác / đóng bảng: bản nháp tự hết hiệu lực (gắn `selection.token`).
  - "Bắt đầu" đang khoá: backend chưa có API chạy mô phỏng (đang train model).

## Chưa làm / TODO

- Mô phỏng: gọi API chạy mô phỏng khi bấm "Bắt đầu", hiện kết quả trên bản đồ + nút "Dừng mô phỏng" dưới timeline.

- Bản đồ nhiệt nội suy, cảnh báo, bão, sóng biển, lũ, radar (web đã có).
- Chế độ tối (dùng `darkStyleUrl`).
- Nút "Xem dự báo" từ bảng chi tiết sang màn Dự báo của tỉnh.

## Verification

- 2026-11-03 (Flutter 3.29.3, Dart 3.7.2): `flutter analyze` sạch `datn_features_weather` + `datn_utilities`;
  `flutter test` 10/10 pass (`test/map_simulation_test.dart`: model, repository, bảng chi tiết, khung nhập số).
  Chạy debug trên emulator Medium_Phone + backend local: Hà Nội -> Mô phỏng -> nhập 29.3 (gốc 29.2) -> Xong -> Hủy.

- 2026-10-28 (Flutter 3.29.3): `flutter analyze` sạch phần weather_map; chạy bản debug + profile trên emulator:
  phát / tạm dừng / tua / quay vòng, chọn Hà Nội số liệu đổi theo giờ.

- `dart format`: chưa chạy (không có Flutter SDK trong môi trường thực hiện).
- `flutter analyze`: chưa chạy - cần chạy sau `flutter pub get` (thêm `maplibre_gl`).
