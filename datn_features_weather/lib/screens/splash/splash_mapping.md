# Feature: Khởi động (Splash) Mapping

Feature: `splash`
Variant: `splash`
Date: `2026-10-22`
Status: Draft -> Approved

## 1. INPUTS

| Field | Value |
|---|---|
| Nguồn tham chiếu | Web `services/axiosClient.js` (làm mới token khi hết hạn), `context/AuthContext.jsx` (kiểm tra phiên khi mở app) |
| Backend | `Back_End/authen-service` qua api-gateway (`/api/v1/auth/**`) |
| Figma | Chưa có -> dùng lại nền / logo của màn Đăng nhập (`AuthBackground`, `authBrand`) |

## 2. DESIGN -> CODE MAPPING

| Thành phần | Code |
|---|---|
| Màn Khởi động | `splash_screen.dart` (BaseScreen, showAppBar:false) |
| Nền gradient + vòng trang trí | `AuthBackground` (feature `auth`) |
| Logo, "WeatherTwin AI", "Digital Twin System" | `BodySplashWidget._buildContent` (`AppSvgs.cloud`, `OneUiText.authBrand/authBrandSub`) |
| Vòng loading + "Đang kiểm tra phiên đăng nhập..." | `BodySplashWidget._buildLoading` (`OneUiText.splashMessage`) |
| Lỗi mạng + nút "Thử lại" | `BodySplashWidget._buildError` (`AuthPrimaryButton`) |

## 3. DATA MODELS

| API | Model |
|---|---|
| Màn tiếp theo | `SplashDestination { login, forecast }` |

## 4. API MAPPING

| Action | Endpoint | Method | Service |
|---|---|---|---|
| Xác minh phiên | `/auth/me` (Bearer do `AuthInterceptor` gắn) | GET | `checkSession` |

403 = token hết hạn -> `AuthInterceptor` gọi `/auth/refresh` rồi gọi lại; thất bại / 401 -> `SessionManager.expire`.

## 5. STATE MANAGEMENT

```text
SplashScreen (MultiProvider + BaseScreen)
  -> BodySplashWidget (SelectorBase theo statusSession; loaded -> pushAndRemoveUntil)
      -> SplashRepositories extends BaseRepository<SplashService>   (repository/)
          -> SplashService extends BaseService -> Dio (AuthInterceptor) -> UrlDatn.authMe   (service/)
```

Luồng `checkSession`:

| Trường hợp | Kết quả |
|---|---|
| Không có token | -> `LoginScreen` |
| `/auth/me` OK | -> `WeatherScreen` |
| `/auth/me` 403 (access token hết hạn) -> interceptor làm mới OK | gọi lại thành công -> `WeatherScreen` |
| 401, hoặc làm mới lỗi 400/401/403, hoặc không có refresh token | `SessionManager.expire`: xoá token, snackbar "Phiên đăng nhập đã hết hạn" -> `LoginScreen` |
| Mất mạng / timeout / máy chủ lỗi | `Status.error`, hiện lỗi + "Thử lại" (không cho vào app) |

## 6. FILE STRUCTURE

```text
screens/splash/
├── splash_screen.dart
├── splash_mapping.md
├── DEVELOPMENT_STATUS.md
├── model/
│   └── splash_session_model.dart
├── repository/
│   └── splash_repositories.dart
├── service/
│   └── splash_service.dart
└── widgets/
    └── body_splash_widget.dart
```
