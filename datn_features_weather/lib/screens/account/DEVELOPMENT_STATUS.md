# DEVELOPMENT STATUS - Account (Tài khoản)

Feature: `account`
Last updated: `2026-10-26`

## Status

| Bước | Trạng thái | Ghi chú |
|---|---|---|
| Dev | Done | Screen, model/, repository/, service/, widgets/ |
| Review | Done | Review tĩnh theo `rules/review/review-criteria.md` |
| Fix | Done | Token hoá màu / chữ / chuỗi |
| Verify | Done | `flutter analyze` sạch; chạy máy ảo với backend thật (Flutter 3.29.3) |

## Phạm vi đã làm

- Tab "Tài khoản" ở bottom nav mở `AccountScreen`; bấm "Dự báo" quay về.
- Đã đăng nhập: thẻ hồ sơ (ảnh / chữ viết tắt, họ tên, email, vai trò), ô Vai trò / Trạng thái, menu.
- Đăng xuất: `POST /auth/logout`, xoá token, về màn Đăng nhập (xoá stack).
- App bắt buộc đăng nhập nên bỏ chế độ khách và popup "Bạn chưa đăng nhập".
- Token hết hạn (403) / làm mới / 401 dùng base chung `AuthInterceptor` + `SessionManager` (datn_utilities);
  làm mới thất bại -> báo "Phiên đăng nhập đã hết hạn" và về màn Đăng nhập.
- Theo rules: ảnh dùng `AppNetworkImage`, lỗi dùng `ErrorIndicator`, không còn TODO / catch rỗng.

- Màn con (Figma `❖ Tài khoản – màn con`, trang mobile):
  - Thông tin cá nhân (`PUT /auth/me`): sửa họ tên / SĐT / đơn vị (kiểm tra giống web), email và vai trò
    chỉ xem; nút Lưu chỉ bật khi có thay đổi; lưu xong quay về và cập nhật thẻ hồ sơ.
  - Đổi mật khẩu (`POST /auth/change-password`): danh sách yêu cầu tự tích; tài khoản chưa có mật khẩu
    (Google / OTP) -> "Đặt mật khẩu" không cần mật khẩu hiện tại; lưu cặp token mới (phiên khác bị thu hồi).
  - Lịch sử hoạt động (`GET /auth/me/audit-logs`): nhóm theo ngày, lọc khoảng thời gian / hành động
    (bottom sheet), cuộn tải thêm, kéo để làm mới; bấm dòng -> bottom sheet chi tiết + bảng trước / sau.
- Toast (SnackBar) toàn app dùng `snackBarTheme` trong `main.dart` (`ColorApp.toastBackground`, `OneUiText.toast`).

## Chưa làm / TODO

- Xác thực email / SĐT (OTP) chưa làm nên không hiện trạng thái xác thực.
