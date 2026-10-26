# Feature: Đăng nhập / Đăng ký Mapping

Feature: `auth`
Variant: `login`, `register`
Date: `2026-10-21`
Status: Draft -> Approved

## 1. INPUTS

| Field | Value |
|---|---|
| Nguồn tham chiếu | Web `services/authApi.js`, `pages/auth/components/PasswordLoginForm.jsx`, `RegisterForm.jsx`, `utils/validators.js` |
| Backend | `Back_End/authen-service` qua api-gateway (`/api/v1/auth/**`, public) |

| Screen | Figma file | Node ID |
|---|---|---|
| Đăng nhập | WeatherMobile | `7005:31140` |
| Đăng ký | WeatherMobile | `7005:31205` |

## 2. DESIGN -> CODE MAPPING

| Figma | Code |
|---|---|
| Đăng nhập / Đăng ký (frame) | `login_screen.dart` / `register_screen.dart` (BaseScreen, showAppBar:false) |
| BG gradient `#0A6B6A -> #12A9A4 -> #63C7E2` + Deco | `AuthBackground` |
| Logo, Brand, Title, Subtitle | `BodyLoginWidget._buildHeader` |
| Nút back + Tạo tài khoản | `BodyRegisterWidget._buildHeader` |
| Card trắng bo góc trên (32 / 28) | `_buildCard` |
| Email / Mật khẩu / Họ và tên / Xác nhận mật khẩu | `AuthTextField` (`compact` = kiểu ô của màn Đăng ký) |
| Checkbox (Ghi nhớ / Điều khoản) | `AuthCheckbox`, `AuthTermsField` |
| Nút Đăng nhập / Tạo tài khoản | `AuthPrimaryButton` |
| Divider "hoặc tiếp tục với", nút Google | `BodyLoginWidget._buildDivider`, `_buildGoogleButton` |
| Chưa có tài khoản? / Đã có tài khoản? | `AuthLinkRow` |
| Lỗi form (không có trong Figma) | `AuthFormError` |
| Icon mail / eye / check / chevron-left / Google | `AppSvgs.mail/eye/check/chevronLeft/google` |
| Màu / chữ / chuỗi | `ColorApp.auth*`, `OneUiText.auth*`, `LocaleKeys.auth*` |

## 3. DATA MODELS

| API | Model |
|---|---|
| `{ accessToken, refreshToken, user }` | `AuthSessionModel` (user lấy lại ở màn Tài khoản qua `/auth/me`) |
| Body đăng ký | `RegisterRequestModel` (`fullName, email, phone, organization, password, confirmPassword`) |

## 4. API MAPPING

| Action | Endpoint | Method | Service | Web |
|---|---|---|---|---|
| Đăng nhập | `/auth/login` `{ identifier, password }` | POST | `login` | `authApi.login` |
| Đăng ký | `/auth/register` | POST | `register` | `authApi.register` |
| Đăng nhập Google | `/auth/oauth2/google/token` `{ idToken }` | POST | `loginWithGoogle` | (web dùng chuyển hướng `/oauth2/authorization/google`) |

Lỗi backend `{ message, errors: { field: message } }`: `message` -> `formError`, `errors` -> `fieldErrors` theo ô.
Token lưu bằng `TokenStorage.save(persist: remember)` ("Ghi nhớ đăng nhập" tắt -> chỉ giữ trong bộ nhớ).

## 5. STATE MANAGEMENT

```text
LoginScreen / RegisterScreen (MultiProvider + BaseScreen)
  -> BodyLoginWidget / BodyRegisterWidget (SelectorBase theo statusLogin / statusRegister: HUD khi đang gửi)
      -> AuthTextField / AuthFormError / AuthTermsField (context.select: fieldErrors, formError)
          -> AuthRepositories extends BaseRepository<AuthService>   (repository/)
              -> AuthService extends BaseService -> Dio -> UrlDatn.authLogin / authRegister   (service/)
```

Điều hướng: `SplashScreen` (không có phiên / phiên hết hạn) -> `LoginScreen`; "Đăng ký ngay" -> `RegisterScreen`
(pop(true) khi tạo tài khoản xong); đăng nhập / đăng ký thành công -> `pushAndRemoveUntil(WeatherScreen)`.
Đăng xuất / phiên hết hạn ở Tài khoản -> `pushAndRemoveUntil(LoginScreen)`.

## 6. FILE STRUCTURE

```text
screens/auth/
├── login_screen.dart
├── register_screen.dart
├── auth_mapping.md
├── DEVELOPMENT_STATUS.md
├── model/
│   └── auth_session_model.dart
├── repository/
│   └── auth_repositories.dart
├── service/
│   └── auth_service.dart
└── widgets/
    ├── body_login_widget.dart
    ├── body_register_widget.dart
    ├── auth_background.dart
    ├── auth_text_field.dart
    ├── auth_checkbox.dart
    ├── auth_terms_field.dart
    ├── auth_primary_button.dart
    ├── auth_form_error.dart
    └── auth_link_row.dart
```
