# DEVELOPMENT STATUS - Weather Map (Bản đồ)

Feature: `weather_map`
Last updated: `2026-12-03`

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
  - 2026-12-03: code mô phỏng bị mất khỏi thư mục (3 file `map_simulation_*` + móc trong bảng chi tiết). Đã dựng lại,
    lấy lại bảng chi tiết / khung nhập / nút cũ từ cache Local History của Android Studio, phần còn lại viết mới, và
    nối API simulation-service thật:
    - `model/map_simulation_model.dart`: 6 tham số khớp backend (`/simulation/params`): nhiệt độ, độ ẩm, gió, **mây**
      (backend không có UV), áp suất, lượng mưa; khoảng / bước / DELTA-PERCENT lấy từ API (mặc định khớp yml).
    - `repository/map_simulation_mixin.dart`: quyền (chỉ RESEARCHER / ADMIN thấy nút), bản nháp gắn token selection,
      `/availability` (banner lý do + khoá Bắt đầu), tạo kịch bản PROVINCE 24 giờ từ đầu giờ hiện tại -> chạy ->
      hỏi tiến độ 1,5 s/lần -> `/results/{tỉnh}` -> kết quả; thất bại có Hủy / Thử lại; "Dừng mô phỏng".
    - Ô sửa nhập **mức thay đổi** (Δ °C, Δ %, % ...) trong khoảng backend, hiện giá trị sau khi đổi; gợi ý ±1/2/5 bước.
    - Kết quả: bảng chi tiết hiện giá trị dự đoán từng giờ so với gốc + thanh giờ; bản đồ chỉ tô tỉnh mô phỏng
      (tỉnh khác gần trong suốt, ẩn lớp xã). Lớp UV / dông không có trong kết quả -> ghi chú.
    - Chọn xã thì mô phỏng cả tỉnh chứa xã (backend chỉ có vùng PROVINCE).
    - Kiểm tra trên máy ảo: nút, chế độ sửa, khung nhập, ô đã sửa, banner "Chưa có model mô phỏng được triển khai"
      (backend thật trả NO_MODEL), Hủy. Luồng chạy / tiến độ / kết quả CHƯA chạy thật được vì chưa có model DEPLOYED;
      test đơn vị `test/map_simulation_test.dart` (5/5) cho phần tính toán và đọc dữ liệu.

## Chưa làm / TODO

- Mô phỏng: chạy thử đủ luồng khi backend có model DEPLOYED; các màn Figma 7–11, 15–18 (tổng quan phiên, bảng theo
  phường, biểu đồ giờ, phiên / kịch bản đã lưu, đối chiếu thực đo, xuất Excel, ghi chú, xoá, sửa kịch bản) chưa làm.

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

## Cập nhật 2026-11-23

- Menu lớp giữ kiểu mobile, cuộn theo chiều cao màn hình; 12 lớp có thang màu/metricField/ticks đồng bộ constants web.
- Cảnh báo `/map/advisories`: nút đếm, bảng trượt, Hôm nay/48 giờ/Chỉ nguy hiểm; gom theo tỉnh và mức độ, mở/thu gọn cây bằng mũi tên lên/xuống.
- Cảnh báo có trạng thái tải/lỗi/rỗng, tải lại và tự làm mới theo bản đồ.
- Kiểm tra logic Dart trực tiếp: pass (gom tỉnh, mức độ, giao ngày, mốc nửa đêm, lọc nguy hiểm, 48 giờ, response rỗng).
- Flutter test/analyze bị chặn ghi cache SDK ngoài workspace. ADB bị sandbox chặn mở socket 5037; chưa chạy được simulator.
- Radar/bão/sóng/lũ, heatmap, địa điểm yêu thích chưa được triển khai trong đợt này.

### Chạy thực tế sau khi mở Full access (2026-11-23)

- SDK riêng `/home/lethanhdat/Documents/flutter_3.29.3`: Flutter 3.29.3, Dart 3.7.2; pub get thành công.
- `flutter test`: 2/2 pass. `flutter analyze`: chỉ 3 info tên biến có sẵn trong `lib/enviroment_config.dart`, không có lỗi.
- Build và cài debug trên emulator-5554 thành công. Phiên app cũ hết hạn; dùng entrypoint preview tạm để mở màn bản đồ public, đã xóa entrypoint sau khi chạy.
- Xác nhận dữ liệu thật từ gateway: config/ranh giới/weather/times/advisories trả 200; chọn Độ ẩm trả 200; menu đủ 12 lớp, lọc 48 giờ và Chỉ nguy hiểm, cây cảnh báo mở/thu gọn hoạt động.
- Backend registry/config/hazelcast/authen/service2/service1/simulation/gateway đang chạy; log ở `/tmp/weather-backend-logs/`.

### Giao diện cảnh báo và huy hiệu (2026-11-23)

- Bảng cảnh báo theo frame Figma: tay nắm, tiêu đề/đếm/cập nhật, segmented Hôm nay/48 giờ, switch nhỏ, ô icon 34px và cây con.
- Chỉ cảnh báo dùng SVG PrimeIcons từ chính đường path `Front_End/node_modules/primeicons/fonts/primeicons.svg`, kèm MIT license. Các icon lớp thời tiết/tìm kiếm/định vị/quay lại/zoom giữ như trước.
- Huy hiệu bản đồ: 22px, một huy hiệu theo cảnh báo nặng nhất mỗi tỉnh, chỉ WARNING/DANGER; lọc đồng bộ danh sách, ẩn khi zoom mức xã và tránh đè nhãn chủ quyền. Bấm huy hiệu chọn tỉnh và mở chi tiết.
- Simulator: đã xác nhận huy hiệu tại Lạng Sơn, bấm mở chi tiết tỉnh. Bộ lọc giữ trong repository khi đóng/mở bảng.
- 5/5 test pass, gồm SVG asset, tap huy hiệu, mở/thu gọn cây và bộ lọc màn hẹp. Phân tích các file UI mới không có issue.

### Bản sửa sau khi đối chiếu web và kiểm tra zoom (2026-11-23)

- Menu mặc định chỉ 6 lớp chính (temp/rain/wind/cloud/thunder/uv). Sáu lớp nâng cao nằm dưới nút Mở rộng/Thu gọn ngay trong menu dọc hiện tại; giữ icon mobile cũ.
- Thay huy hiệu Flutter phủ theo pixel bằng GeoJSON Point + SymbolLayer của MapLibre. Điểm đặt theo centroid tỉnh, cùng bộ lọc với danh sách; kích thước 22dp và ảnh được raster hóa từ SVG web theo mật độ pixel máy.
- Đã kiểm tra bản build mới trên emulator-5554: overview, zoom in/out, bấm huy hiệu Lạng Sơn mở đúng chi tiết. Không còn tính vị trí huy hiệu bằng toScreenLocation.
- 7/7 test pass: thêm kiểm tra 6 lớp/Mở rộng, GeoJSON không thay đổi tọa độ khi đổi viewport, lọc theo mức/thời gian và raster hóa SVG thật.

- Nút Mở rộng/Thu gọn được ghim ngoài vùng cuộn của menu; test với chiều cao 320px xác nhận Thu gọn luôn bấm được, simulator đã kiểm tra.

### Phạm vi chốt: chỉ 6 lớp mobile (2026-11-23)

- Theo yêu cầu cuối: xóa sáu lớp nâng cao khỏi catalog lựa chọn mobile và bỏ toàn bộ nút/trạng thái Mở rộng/Thu gọn.
- Menu chỉ có temp/rain/wind/cloud/thunder/uv; giữ hình thức và icon mobile hiện có. Các chỉ số trong bảng chi tiết tỉnh vẫn phục vụ luồng chi tiết hiện tại.
- 7/7 test pass; test menu xác nhận đúng sáu lựa chọn và bấm UV trả đúng khóa.
