# Feature: Dự báo thời tiết Mapping

Feature: `weather`
Variant: `forecast` (tab "Dự báo")
Date: `2026-10-06`
Status: Draft -> Approved

## 1. INPUTS

### 1.1 SRS Reference

| Field | Value |
|---|---|
| SRS File | Module 2 - dự báo (UC2.1 - UC2.4) |
| Export Folder | `Back_End/service2` |
| Version | 1.0 |
| Owner | DATN |

### 1.2 Figma Design

| Screen | Figma URL | Node ID |
|---|---|---|
| Dự báo | file WeatherMobile / section "❖ Weather Mobile" | `7005:27191` |

### 1.3 User Stories

```markdown
- US-01: Là người dùng, tôi muốn app xin quyền định vị và tự hiển thị dự báo tại nơi tôi đang ở.
- US-02: Là người dùng, tôi muốn xem dự báo theo giờ (các mốc giờ tới).
- US-03: Là người dùng, tôi muốn xem dự báo các ngày tới (nhiệt độ cao/thấp).
- US-04: Là người dùng, tôi muốn xem nhanh UV, gió, độ ẩm, áp suất hiện tại.
```

## 2. DESIGN -> CODE MAPPING

### 2.1 Screen Mapping

| Figma Screen | Code File | Entry |
|---|---|---|
| Dự báo | `weather_screen.dart` | Màn mở app đầu tiên (`home`) |

### 2.2 Component Mapping

| Figma Component | Code Widget | Props |
|---|---|---|
| Header thành phố + nhiệt độ | `CurrentWeatherWidget` | `weather` |
| Card "Dự báo theo giờ" | `HourlyForecastWidget` | `items` |
| Card "Dự báo 7 ngày" | `DailyForecastWidget` | `items` |
| 4 ô UV/Gió/Độ ẩm/Áp suất | `MetricGridWidget` | `current` |
| Bottom navigation 5 tab | `WeatherBottomNav` | - |
| Loading | `BaseScreen` + `SelectorBase` + provider status | - |
| Empty | `EmptyListIndicator` | - |
| Error (mất quyền định vị) | `BodyWeatherWidget._buildError` + `ErrorIndicator` style | - |

### 2.3 Style Mapping

| Figma Style | Code Token |
|---|---|
| Gradient `#0A6B6A -> #12A9A4 -> #63C7E2` | `ColorApp.weatherGradient*` |
| Card overlay white 16% | `ColorApp.weatherCardOverlay` |
| Divider white 16% | `ColorApp.weatherDivider` |
| Text frost `#D6FBFA` / soft `#E8FEFD` / low `#CFEFFB` | `ColorApp.weatherText*` |
| Range bar `#7DD3FC -> #FBD38D` | `ColorApp.weatherRangeStart/End` |
| Nav active `#0EA5A4` / inactive `#627D98` | `ColorApp.navActive/navInactive` |
| Font Inter | `OneUiText.fontFamily` |

## 3. DATA MODELS

### 3.1 Entity Mapping

| API Field | Model Field | Type | Required | Notes |
|---|---|---|---|---|
| `locationId` | `LocationModel.locationId` | `String` | yes | |
| `name` / `fullName` | `LocationModel.name` / `fullName` | `String` | yes | |
| `items[].temperature` | `HourlyItemModel.temperature` | `double?` | no | °C |
| `items[].windSpeed` | `HourlyItemModel.windSpeed` | `double?` | no | m/s -> km/h khi hiển thị |
| `items[].condition.code` | `ConditionModel.code` | `String` | yes | CLEAR/RAIN/... |
| `items[].date` | `DailyItemModel.date` | `DateTime` | yes | yyyy-MM-dd |
| `items[].tempMax/tempMin` | `DailyItemModel.tempMax/tempMin` | `double?` | no | °C |

### 3.2 Model Files

```text
model/location_model.dart   -> LocationModel
model/forecast_model.dart   -> ConditionModel, HourlyItemModel, HourlyForecastModel,
                               DailyItemModel, DailyForecastModel
model/weather_model.dart    -> WeatherModel (tổng hợp cho UI)
```

## 4. API MAPPING

### 4.1 Endpoint Mapping

| Action | API Endpoint | Method | Service Method |
|---|---|---|---|
| Toạ độ -> địa điểm | `/locations/resolve?lat&lon` | GET | `resolveLocation` |
| Dự báo giờ | `/forecast/hourly?locationId&hours` | GET | `getHourly` |
| Dự báo ngày | `/forecast/daily?locationId&days` | GET | `getDaily` |

Base URL: `UrlDatn.baseUrl` (`http://10.0.2.2:8080/api/v1`, Android emulator).

### 4.2 Request/Response

Envelope chuẩn: `{ "success": true, "message": "OK", "data": {...} }` -> service lấy `body["data"]`.

```json
{
  "locationId": "01",
  "items": [],
  "meta": { "warnings": [] }
}
```

## 5. STATE MANAGEMENT

```text
WeatherScreen (StatefulWidget + MultiProvider + BaseScreen, showAppBar:false)
  -> BodyWeatherWidget (gradient + SafeArea + SelectorBase)
      -> WeatherRepositories extends BaseRepository<WeatherService>   (repository/)
          -> status: statusWeather (module pattern)
          -> weather: WeatherModel?
          -> WeatherService extends BaseService
              -> Dio HTTP -> UrlDatn.*
```

Luồng: `initState` -> `loadForecast()` -> `LocationHelper.getCurrentPosition()` -> `resolveLocation` -> `getHourly` + `getDaily` -> `WeatherModel` -> `finishLoading`.

## 6. VARIANT DIFFERENCES

| Aspect | Base |
|---|---|
| Title | Không AppBar (gradient tràn viền) |
| API | Module 2 qua api-gateway |
| Bottom Bar | Có (5 tab, active "Dự báo") |

## 7. FILE STRUCTURE OUTPUT

```text
screens/weather/
├── weather_screen.dart
├── weather_mapping.md
├── DEVELOPMENT_STATUS.md
├── repository/
│   └── weather_repositories.dart
├── service/
│   └── weather_service.dart
├── model/
│   ├── location_model.dart
│   ├── forecast_model.dart   (kèm hàm định dạng + màu/icon theo dự báo)
│   └── weather_model.dart
└── widgets/
    ├── body_daily_detail_widget.dart
    ├── body_hourly_detail_widget.dart
    ├── body_weather_widget.dart
    ├── current_weather_widget.dart
    ├── daily_forecast_widget.dart
    ├── detail_header_widget.dart
    ├── highlight_indices_widget.dart
    ├── hourly_forecast_widget.dart
    ├── hourly_temperature_chart_widget.dart
    ├── item_daily_detail.dart
    ├── item_hourly_detail.dart
    ├── metric_grid_widget.dart
    ├── weather_bottom_nav.dart
    ├── weather_condition_icon.dart
    └── weather_scene.dart
```

## 8. IMPLEMENTATION NOTES

- Màn dùng `BaseScreen(showAppBar: false)`; body là gradient tràn viền, không `Scaffold`/`AppBar`/`ProgressHUD`.
- Token chung `ColorApp`, `OneUiText`, `LocaleKeys`, `UrlDatn` đặt trong `datn_utilities`.
- Import utilities bằng `package:datn_utilities/index.dart`.
- Quyền định vị khai báo ở AndroidManifest + Info.plist.

## 9. REVIEW CHECKLIST

- [x] Mapping đủ Figma components.
- [x] API endpoints đúng theo Back_End/service2.
- [x] Models đủ fields từ API response.
- [x] Kiến trúc Repository (extends BaseRepository) / Service / BaseScreen / SelectorBase.
- [x] Import paths đúng convention.
