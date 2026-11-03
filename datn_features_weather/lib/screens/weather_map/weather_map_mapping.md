# Feature: Bản đồ thời tiết Mapping

Feature: `weather_map`
Variant: `map` (tab "Bản đồ")
Date: `2026-10-15`
Status: Draft -> Approved

## 1. INPUTS

### 1.1 SRS Reference

| Field | Value |
|---|---|
| SRS File | Module 1 - bản đồ (UC1.2 tô màu lớp, UC1.4 popup tỉnh, UC2.2 tìm kiếm) |
| Nguồn tham chiếu | Web `Front_End/src/pages/map` + `services/mapApi.js`, `services/geoApi.js` |
| Backend | `Back_End/service1` (`MapController`, `BoundaryController`, `WeatherMapController`, `GeoController`) |
| Owner | DATN |

### 1.2 Figma Design

| Screen | Figma file | Node ID |
|---|---|---|
| Bản đồ thời tiết | MayTicket (Copy) / frame "Bản đồ thời tiết" | `7005:30907` |
| Mô phỏng What-if trên bản đồ | WeatherMobile / section "Bản đồ – Mô phỏng What-if theo tỉnh" | `7039:24673` |

### 1.3 User Stories

```markdown
- US-01: Là người dùng, tôi bấm tab "Bản đồ" để mở bản đồ thời tiết toàn màn hình.
- US-02: Tôi muốn thấy 34 tỉnh tô màu theo lớp (Nhiệt độ / Mây / Gió / Lượng mưa) kèm chú giải.
- US-03: Tôi bấm một tỉnh để xem chỉ số hiện tại (callout + bảng chi tiết).
- US-04: Tôi tìm tỉnh, phường/xã, địa danh và xem thời tiết tại điểm đó.
- US-05: Tôi bấm nút định vị để xem thời tiết tại vị trí của mình.
- US-06: Trong bảng chi tiết tỉnh/xã, tôi bấm "Mô phỏng" để sửa 6 thông số giả định, "Hủy" để thoát,
  "Bắt đầu" để gửi về backend chạy mô phỏng (đang khoá chờ API).
```

## 2. DESIGN -> CODE MAPPING

### 2.1 Screen Mapping

| Figma Screen | Code File | Entry |
|---|---|---|
| Bản đồ thời tiết | `weather_map_screen.dart` | `WeatherBottomNav` tab 0 -> `Navigator.push` (toàn màn hình) |

### 2.2 Component Mapping

| Figma Component | Code Widget | Props |
|---|---|---|
| Map / Map Background | `WeatherMapViewWidget._buildMap` (`MapLibreMap`) | style từ `/map/config` |
| Btn - Back | `MapRoundButton` (nền trắng) | `onTap` pop |
| Search | `MapSearchBarWidget` + `MapSuggestionListWidget` | controller, onChanged, onSubmitted |
| Scale (Nhiệt độ °C) | `MapLegendWidget` | `layer` |
| Btn navigation | `MapRoundButton` | `onTap` -> `locate()` |
| Btn 3-layers + Popup | `MapRoundButton` + `MapLayerPopupWidget` | `layers`, `selectedKey` |
| map-pin + Callout | `MapCalloutWidget` | `selection` |
| Sheet | `MapDetailSheetWidget` + `ItemMapMetric` | `selection`, `onClose` |
| Sheet – chế độ mô phỏng (ô có bút chì / viền xanh) | `MapDetailSheetWidget` (`simulation`) + `ItemMapMetric` (`onTap`, `delta`, `baseValue`) | `onEditParam`, `onResetSimulation` |
| Nút Mô phỏng / Hủy + Bắt đầu | `MapSimulationActionsWidget` + `MapActionButton` | `footer` |
| Sheet – nhập số Nhiệt độ (ô nhập 0,1, gợi ý cộng / trừ nhanh, báo lỗi ngoài khoảng, Về gốc / Xong) | `showMapSimulationEditor` -> `MapSimulationEditorSheet` | `param`, `base`, `value` |
| Nhãn Hoàng Sa / Trường Sa / Biển Đông | `MapSovereigntyLabelWidget` | `config.sovereigntyLabels` (như `SovereigntyLabels` web) |
| Loading | `BaseScreen` + `SelectorBase` (statusMap) | - |
| Error | `BodyWeatherMapWidget._buildMessage` | retry |

### 2.3 Style Mapping

| Figma Style | Code Token |
|---|---|
| Glass `#FFFFFF` 12% + viền trắng | `ColorApp.mapGlass`, `ColorApp.mapGlassBorder` |
| Nút trắng 95% | `ColorApp.mapButton` |
| Accent `#0EA5A4` | `ColorApp.mapAccent` |
| Text `#011D35` / `#627D98` | `ColorApp.mapTextPrimary` / `ColorApp.mapTextMuted` |
| Ô chỉ số `#EEF4FF` | `ColorApp.mapTile` |
| Divider `#DCE7EF` | `ColorApp.mapDivider` |
| Icon `#3B82F6` / `#F59E0B` | `ColorApp.mapIconBlue` / `ColorApp.mapIconAmber` |
| Text map | `OneUiText.map*` |
| Ô đã sửa `#E7F7F7` / nút khoá | `ColorApp.mapSimEditedBg` / `ColorApp.mapSimDisabled` |
| Thang màu lớp | dữ liệu `/map/config` (`MapLayerModel.stops`), mặc định = `MAP_LAYERS` web |

## 3. DATA MODELS

| API Field | Model Field | Type | Notes |
|---|---|---|---|
| `basemap.styleUrl` | `MapBasemapModel.styleUrl` | `String` | tương đối -> `UrlDatn.resolve` |
| `view.center` | `MapViewModel.centerLat/Lon` | `double` | backend [lat, lon] |
| `sovereigntyLabels[]` | `SovereigntyLabelModel` | - | text, lat, lon, minZoom, kind (thiếu thì dùng mặc định như web) |
| `layers[].stops/ticks/unit` | `MapLayerModel` | - | ghép vào 4 lớp mặc định |
| GeoJSON `features[].properties` | `ProvinceModel` | - | code, name, fullName, unitType, centroid, bbox |
| `/map/weather values[]` | `LayerValueModel` | - | code, value, windDirection, probability |
| `/map/weather/all values[].metrics` | `WeatherMetricsModel` | - | temp, feelsLike, humidity, windSpeed, ... |
| `/geo/search items[]` | `SearchItemModel` | - | type, name, subtitle, lat, lon, bbox, provinceCode |
| `/geo/reverse` | `ReverseGeocodeModel` | - | province, commune, weather, insideVietnam |

Model files: `model/map_config_model.dart`, `model/map_weather_model.dart`,
`model/map_place_model.dart`, `model/province_boundary_model.dart`, `model/map_selection_model.dart`.

## 4. API MAPPING

Base URL: `UrlDatn.baseUrl` (api-gateway). Tất cả là public path (`/api/v1/map/**`, `/api/v1/geo/**`).

| Action | API Endpoint | Method | Service Method | Web tương ứng |
|---|---|---|---|---|
| Cấu hình bản đồ | `/map/config` | GET | `getConfig` | `mapApi.getConfig` |
| Ranh giới 34 tỉnh | `/map/boundaries/provinces` | GET | `getProvinceBoundaries` | `mapApi.getProvinceBoundaries` |
| Giá trị lớp theo tỉnh | `/map/weather?layer&level=province` | GET | `getLayerWeather` | `mapApi.getLayerWeather` |
| Giá trị lớp theo giờ dự báo | `/map/weather?layer&level&province&time` | GET | `getLayerWeather(time:)` | `mapApi.getLayerWeather` |
| Mốc giờ dự báo | `/map/weather/times` | GET | `getWeatherTimes` | `mapApi.getWeatherTimes` |
| Chỉ số hiện tại 34 tỉnh | `/map/weather/all?level=province` | GET | `getAllWeather` | `mapApi.getAllWeather` |
| Ranh giới xã/phường của tỉnh | `/map/boundaries/provinces/{code}/communes` | GET | `getCommuneBoundaries` | `mapApi.getCommuneBoundaries` |
| Giá trị lớp theo xã | `/map/weather?layer&level=commune&province` | GET | `getLayerWeather(commune: true)` | `mapApi.getLayerWeather` |
| Gợi ý tìm kiếm | `/geo/search/suggest?q&limit&lat&lon[&source=local]` | GET | `suggest` | `geoApi.suggest` |
| Tìm đầy đủ | `/geo/search?q&limit` | GET | `search` | `geoApi.search` |
| Tra ngược toạ độ | `/geo/reverse?lat&lon` | GET | `reverse` | `geoApi.reverse` |
| Vị trí của tôi | `/geo/my-location` | POST | `myLocation` | `geoApi.myLocation` |
| Bản đồ nền | `/map/style.json` | GET | MapLibre tự tải | `BasemapLayer` |

Envelope `{ success, message, data }` -> service lấy `body["data"]`; GeoJSON và style.json trả thô.

## 5. STATE MANAGEMENT

```text
WeatherMapScreen (StatefulWidget + MultiProvider + BaseScreen, showAppBar:false, không bottom nav)
  -> BodyWeatherMapWidget (SelectorBase theo statusMap)
      -> WeatherMapViewWidget (MapLibreMap + overlay, context.select)
          -> WeatherMapRepositories extends BaseRepository<WeatherMapService>   (repository/)
              -> statusMap, config, boundaries, allWeather, layerByCode, selection, suggestions
              -> simulation (MapSimulationModel: gốc + giá trị sửa, gắn token của selection)
              -> WeatherMapService extends BaseService -> Dio -> UrlDatn.*   (service/)
```

Luồng: `initState` -> `loadMap()` (config + boundaries + all song song) -> `getLayerWeather(layer)` ->
`finishLoading` -> style load -> thêm GeoJSON source + fill/line layer -> tự tải lại mỗi 10 phút.

## 6. VARIANT DIFFERENCES (so với web)

| Aspect | Web | Mobile |
|---|---|---|
| Lớp dữ liệu | 12 lớp (6 chính + 6 nâng cao) | 4 lớp theo Figma |
| Popup tỉnh | Popup Leaflet | Callout + bảng chi tiết |
| UV / áp suất | Không hiển thị | Lấy thêm `/map/weather?layer=uv|pressure` |
| Lớp xã/phường | Từ zoom 9, tối đa 6 tỉnh | Như web; bấm xã lấy thêm `/geo/reverse` |
| Bấm quần đảo | Theo polygon tỉnh / xã | Mọi mức zoom: tên quần đảo + `/geo/reverse` tại điểm biển, không bù số liệu tỉnh |
| Bản đồ nhiệt, thanh thời gian, cảnh báo, bão, biển, lũ, radar | Có | Chưa làm |

## 7. FILE STRUCTURE OUTPUT

```text
screens/weather_map/
├── weather_map_screen.dart
├── weather_map_mapping.md
├── DEVELOPMENT_STATUS.md
├── repository/
│   └── weather_map_repositories.dart
├── service/
│   └── weather_map_service.dart
├── model/
│   ├── map_config_model.dart
│   ├── map_place_model.dart
│   ├── map_selection_model.dart
│   ├── map_simulation_model.dart
│   ├── map_weather_model.dart
│   └── province_boundary_model.dart
└── widgets/
    ├── body_weather_map_widget.dart
    ├── weather_map_view_widget.dart
    ├── map_search_bar_widget.dart
    ├── map_suggestion_list_widget.dart
    ├── map_legend_widget.dart
    ├── map_layer_popup_widget.dart
    ├── map_callout_widget.dart
    ├── map_detail_sheet_widget.dart
    ├── map_round_button.dart
    ├── map_action_button.dart
    ├── map_simulation_actions_widget.dart
    ├── map_simulation_editor_sheet.dart
    ├── map_sovereignty_label_widget.dart
    └── item_map_metric.dart
```

## 8. IMPLEMENTATION NOTES

- Thư viện bản đồ: `maplibre_gl` (cùng engine MapLibre với web) để dùng nguyên style đã vá chủ quyền của service1.
- Lớp tỉnh vẽ dưới lớp chữ của bản đồ nền (tìm layer id chứa label/name/place).
- Màu thang lớp là dữ liệu backend (`#rrggbb`); màu giao diện dùng `ColorApp.*` (đổi sang hex bằng `colorToHex`).
- Không `Scaffold`/`AppBar`/`ProgressHUD` trong body.

## 9. REVIEW CHECKLIST

- [x] Mapping đủ Figma components.
- [x] API endpoints trùng web + backend service1.
- [x] Models đủ fields từ API response.
- [x] Kiến trúc Repository (extends BaseRepository) / Service / BaseScreen / SelectorBase.
- [x] Import `package:datn_utilities/index.dart`.
