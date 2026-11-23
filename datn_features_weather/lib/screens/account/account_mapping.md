# Feature: Tài khoản Mapping

Feature: `account`
Variant: `account` (tab "Tài khoản")
Date: `2026-10-21`
Status: Draft -> Approved

## 1. INPUTS

| Field | Value |
|---|---|
| Nguồn tham chiếu | Web `Front_End/src/services/authApi.js`, `context/AuthContext.jsx`, `pages/account` |
| Backend | `Back_End/authen-service` (`AuthController`) qua api-gateway, `/api/v1/auth/**` |

| Screen | Figma file | Node ID |
|---|---|---|
| Tài khoản | WeatherMobile | `7005:26633` |
| 1 · Thông tin cá nhân | WeatherMobile | `7034:5164` |
| 2 · Đổi mật khẩu | WeatherMobile | `7034:5304` |
| 2b · Đặt mật khẩu (tài khoản Google) | WeatherMobile | `7034:5443` |
| 3 · Lịch sử hoạt động | WeatherMobile | `7034:5568` |
| 3b · Chi tiết hoạt động (bottom sheet) | WeatherMobile | `7034:5733` |

## 2. DESIGN -> CODE MAPPING

| Figma | Code |
|---|---|
| Tài khoản (frame) | `account_screen.dart` (BaseScreen, bottom nav `activeIndex: accountIndex`) |
| Tiêu đề "Tài khoản" | `AccountContentWidget` |
| prof (gradient `#0B8F8E -> #14B8B5`) | `AccountProfileCard` |
| st0 / st2 (Vai trò / Trạng thái) | `AccountStatCard` |
| menu (4 dòng) | `AccountMenuWidget` + `ItemAccountMenu` (`AccountMenuEntry`) |
| Icon user / lock / refresh-cw / log-out / chevron-right / x | `AppSvgs.user/lock/refreshCw/logOut/chevronRight/close` |
| Màu / chữ | `ColorApp.account*`, `OneUiText.account*`, `LocaleKeys.account*` |
| Header màn con (nút back tròn + tiêu đề + mô tả) | `AccountSubHeader` |
| Ô nhập 48px (icon trái, khoá khi chỉ xem, mắt khi là mật khẩu) | `AccountInputField` |
| Nhãn nhóm / nút chính / khối ghi chú / lỗi form | `AccountSectionLabel`, `AccountPrimaryButton`, `AccountNoteBox`, `AccountFormError` |
| 1 · Thông tin cá nhân | `account_profile_screen.dart` + `BodyAccountProfileWidget` |
| 2 / 2b · Đổi / Đặt mật khẩu, danh sách yêu cầu | `account_password_screen.dart` + `BodyAccountPasswordWidget` |
| 3 · Lịch sử (chip lọc, nhóm theo ngày, dòng) | `account_activity_screen.dart` + `BodyAccountActivityWidget`, `ItemAccountActivity` |
| 3b · Chi tiết / bảng chọn lọc | `showAccountActivityDetail`, `showAccountOptionSheet` (`account_activity_sheets.dart`) |

## 3. DATA MODELS

| API Field | Model Field | Notes |
|---|---|---|
| `id, fullName, email, phone, organization, avatarUrl` | `AccountUserModel` | |
| `roles[]` | `roles` | ADMIN > RESEARCHER > USER -> `primaryRole`, `roleLabel`, `roleShortLabel` |
| `status` | `status` | ACTIVE / LOCKED -> `statusLabel` |
| `linkedProviders[]` | `linkedProviders` | GOOGLE / MICROSOFT |
| `hasPassword` | `hasPassword` | false -> Đặt mật khẩu lần đầu |
| Body PUT /auth/me | `UpdateProfileRequestModel` | `fullName, phone, organization` |
| Body POST /auth/change-password | `ChangePasswordRequestModel` | `currentPassword` null khi đặt lần đầu |
| `{ items, page, size, total }` của audit-logs | `AccountActivityPageModel` / `AccountActivityModel` | `changes`, `summary`, `deviceLabel` (giống `auditChanges`, `describeUserAgent` của web) |

## 4. API MAPPING

| Action | Endpoint | Method | Service | Web |
|---|---|---|---|---|
| Thông tin người đăng nhập | `/auth/me` (Bearer) | GET | `getMe` | `authApi.me` |
| Đăng xuất | `/auth/logout` `{ refreshToken }` | POST | `logout` | `authApi.logout` |
| Sửa hồ sơ | `/auth/me` | PUT | `updateProfile` | `authApi.updateProfile` |
| Đổi / đặt mật khẩu | `/auth/change-password` | POST | `changePassword` (trả token mới) | `authApi.changePassword` |
| Lịch sử hoạt động | `/auth/me/audit-logs?action&from&to&page&size` | GET | `getActivities` | `authApi.myAuditLogs` |

Token lưu bằng `TokenStorage` (datn_utilities, shared_preferences), như `tokenStorage` của web.
Gắn Bearer, 403 = hết hạn -> `/auth/refresh` -> gọi lại, 401: do `AuthInterceptor` (datn_utilities) xử lý chung.

## 5. STATE MANAGEMENT

```text
AccountScreen (MultiProvider + BaseScreen, showAppBar:false)
  -> BodyAccountWidget (SelectorBase theo statusAccount)
      -> AccountContentWidget (context.select: user, loggingOut)
          -> AccountRepositories extends BaseRepository<AccountService>   (repository/)
              -> AccountService extends BaseService -> Dio -> UrlDatn.auth*   (service/)
```

Luồng: `/auth/me` (403 được `AuthInterceptor` làm mới và gọi lại). Không có token / làm mới lỗi / 401 /
đăng xuất -> `SessionManager.end` xoá token và `pushAndRemoveUntil(LoginScreen)` (main.dart).

## 6. FILE STRUCTURE

```text
screens/account/
├── account_screen.dart
├── account_profile_screen.dart
├── account_password_screen.dart
├── account_activity_screen.dart
├── account_mapping.md
├── DEVELOPMENT_STATUS.md
├── model/
│   ├── account_user_model.dart
│   ├── account_activity_model.dart
│   └── account_request_model.dart
├── repository/
│   ├── account_repositories.dart
│   ├── account_profile_repositories.dart
│   ├── account_password_repositories.dart
│   ├── account_activity_repositories.dart
│   └── account_api_error.dart
├── service/
│   └── account_service.dart
└── widgets/
    ├── body_account_widget.dart
    ├── account_content_widget.dart
    ├── account_profile_card.dart
    ├── account_stat_card.dart
    ├── account_menu_widget.dart
    ├── item_account_menu.dart
    ├── account_sub_header.dart
    ├── account_input_field.dart
    ├── account_form_parts.dart
    ├── body_account_profile_widget.dart
    ├── body_account_password_widget.dart
    ├── body_account_activity_widget.dart
    ├── item_account_activity.dart
    └── account_activity_sheets.dart
```

### Tùy chọn, thông báo và giờ đi làm (mobile)

- `AccountPreferencesScreen`: lưu ngay bằng `PersonalPreferences`, khóa SharedPreferences `weather.preferences.<JWT sub>`. Không gọi `/preferences`; khôi phục theo tài khoản khi đăng nhập hoặc mở lại app trên cùng thiết bị. Không đồng bộ giữa các thiết bị.
- Ngôn ngữ `vi/en` áp dụng qua `PreferencesScope`, các getter `LocaleKeys`, Flutter localization delegates và header `Accept-Language` của từng request. Nội dung API đang có giữ nguyên cho tới lần tải lại; trang thông báo tự tải lại khi thay đổi tùy chọn.
- Đơn vị chỉ đổi ở tầng hiển thị: dự báo nhận gió m/s, bản đồ nhận km/h; dữ liệu vật lý và thang màu bản đồ giữ nguyên. Trình sửa mô phỏng đổi đầu vào về °C/km/h trước khi tính toán.
- `AccountNotificationsScreen`: GET `/notifications`, lọc trạng thái/loại, phân trang, POST `/{id}/read`, POST `/read-all`, DELETE `/{id}`. Đây là thông báo trong ứng dụng, không đăng ký FCM.
- `AccountSettingsScreen`: GET/PUT `/notifications/settings`, giữ các trường scope/defaultRegionCode từ server, nút Lưu riêng; giờ yên lặng có thể qua nửa đêm.
- Giờ đi làm: GET `/geo/favorites` đọc `commuteWindows`; PUT `/geo/favorites/commute` gửi `{windows: [{start,end}]}`. Backend hiện không có GET `/geo/favorites/commute`. Từ 1–3 khung, start < end; mặc định 07:00–09:00 và 17:00–19:00. Chi tiết bản đồ mở `/map/advisories/{regionCode}` để xem mưa theo khung giờ tài khoản trong 48 giờ tới.
