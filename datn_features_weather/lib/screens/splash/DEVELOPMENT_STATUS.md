# DEVELOPMENT STATUS - Splash (Khởi động)

Feature: `splash`
Last updated: `2026-10-22`

## Status

| Bước | Trạng thái | Ghi chú |
|---|---|---|
| Dev | Done | Screen, model/, repository/, service/, widgets/ |
| Review | Done | Review tĩnh theo `rules/review/review-criteria.md` (không hex, TextStyle inline, chuỗi cứng, TODO, print, catch rỗng) |
| Fix | Done | Token hoá `LocaleKeys.splash*`, `OneUiText.splashMessage` |
| Verify | Pending | Chưa chạy `flutter analyze` / máy ảo |

## Phạm vi đã làm

- Màn đầu tiên của app (`main.dart` -> `SplashScreen`).
- Xác minh phiên bằng `GET /auth/me`; 403 (hết hạn) do base `AuthInterceptor` làm mới và gọi lại.
- Làm mới thất bại: xoá phiên, báo "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại", về Đăng nhập.
- Mất mạng / máy chủ lỗi: hiện lỗi + nút "Thử lại", không cho vào app.

## Chưa làm

- Figma màn Khởi động: chưa có, đang dùng lại nền / logo màn Đăng nhập.
