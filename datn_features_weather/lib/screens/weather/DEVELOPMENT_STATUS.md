# DEVELOPMENT STATUS - Weather (Dự báo)

Feature: `weather`
Last updated: `2026-10-06`

## Status

| Bước | Trạng thái | Ghi chú |
|---|---|---|
| Dev | Done | Screen, model/, repository/, service/, widgets/ (đúng cấu trúc rules) |
| Review | Done | Theo `rules/review/review-criteria.md` |
| Fix | Done | Sửa const constructors, token hoá color/text/string |

## Phạm vi đã làm

- Màn đầu tiên khi mở app: `WeatherScreen` (bám Figma "Dự báo").
- Xin quyền định vị khi vào app -> `/locations/resolve` -> lấy địa điểm -> tải dự báo.
- Khối: hiện tại, dự báo theo giờ, dự báo 7 ngày, 4 chỉ số (UV/Gió/Độ ẩm/Áp suất).
- Bottom navigation 5 tab; các tab khác hiển thị thông báo "đang phát triển".

## Cấu trúc (2026-10-21)

- `repository/weather_repositories.dart` (`WeatherRepositories extends BaseRepository<WeatherService>`), `service/weather_service.dart`, `widgets/` (gồm `weather_scene.dart`, trước ở `theme/`).
- Hàm định dạng / màu / icon (trước ở `util/weather_util.dart`) chuyển vào `model/forecast_model.dart`.

## Chưa làm / TODO

- Màn chi tiết "Dự báo theo giờ" và "Dự báo 7 ngày" (dữ liệu đã có, chỉ hiển thị rút gọn).
- Đối chiếu hôm qua (UC2.5) chưa hiển thị.
- Tab Bản đồ: đã làm ở `screens/weather_map` (mở toàn màn hình). 3 tab còn lại (Mô phỏng, Dữ liệu, Tài khoản) chưa phát triển.
- Chưa có màn xử lý khi user từ chối quyền vĩnh viễn (mở cài đặt).

## Verification

- `dart format`: đã chạy.
- `flutter analyze`: 0 lỗi thuộc feature (các issue còn lại là pre-existing ở root/utilities).
