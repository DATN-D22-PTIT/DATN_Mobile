# DEVELOPMENT STATUS - Auth (Đăng nhập / Đăng ký)

Feature: `auth`
Last updated: `2026-10-22`

## Status

| Bước | Trạng thái | Ghi chú |
|---|---|---|
| Dev | Done | 2 screen, model/, repository/, service/, widgets/ |
| Review | Done | Review tĩnh theo `rules/review/review-criteria.md` (không hex, TextStyle, chuỗi cứng, TODO, print) |
| Fix | Done | Không log mật khẩu / token (`DioClient` che `password`, `refreshToken`...) |
| Verify | Pending | Chưa chạy `flutter pub get` / `flutter analyze` / máy ảo |

## Phạm vi đã làm

- Đăng nhập bằng email hoặc SĐT + mật khẩu (`POST /auth/login`), "Ghi nhớ đăng nhập".
- Đăng ký (`POST /auth/register`): họ tên, email, mật khẩu, xác nhận, đồng ý điều khoản.
- "Tiếp tục với Google": Google Sign-In native (`GoogleAuth`, datn_utilities) lấy ID token ->
  `POST /auth/oauth2/google/token` `{ idToken }`, lưu token theo "Ghi nhớ đăng nhập"; huỷ chọn tài khoản thì
  không báo lỗi; đăng xuất / hết phiên (`SessionManager.end`) cũng đăng xuất Google trên thiết bị.
- Kiểm tra dữ liệu giống web (email / SĐT, mật khẩu >= 8 ký tự có chữ và số, nhập lại khớp).
- Hiện lỗi backend theo từng ô và lỗi chung; HUD của BaseScreen khi đang gửi.
- Bắt buộc đăng nhập: màn Khởi động (feature `splash`) xác minh / làm mới phiên; không có phiên hoặc phiên
  hết hạn -> `LoginScreen`. Đăng nhập / đăng ký xong -> `pushAndRemoveUntil` sang `WeatherScreen` (không back
  về Đăng nhập).

## Chưa làm / TODO

- "Quên mật khẩu?": backend chưa có API -> báo đang phát triển (giống web).
