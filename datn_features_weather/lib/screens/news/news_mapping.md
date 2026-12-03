# Mapping - News (Tin thời tiết)

Figma: file WeatherMobile, trang `mobile`, section `❖ Tin tức – danh sách & đọc bài WebView (đề xuất, chờ duyệt)`.
Web tham chiếu: `Front_End/src/pages/news/` (NewsPage, NewsCard). Backend: service1 `NewsController`.

## API

| Màn / hành động | Endpoint | Method | Code |
|---|---|---|---|
| Danh sách tin | `/news/weather?limit=60` (public) | GET | `NewsService.getWeatherNews` → `NewsRepositories.load` |

Response (`data`): `{ fetchedAt, sources: [..], items: [{ id, source, title, summary, link, imageUrl, publishedAt }] }`,
bài mới nhất trước, `publishedAt` / `fetchedAt` ISO-8601 +07:00. Backend đọc RSS mỗi 15 phút, giữ 7 ngày.

## Frame → code

| Figma | Code |
|---|---|
| Dự báo – bottom nav 5 tab | `WeatherBottomNav` (`newsIndex = 2`, Dữ liệu 3, Tài khoản 4) |
| Weather Bottom Nav / Active=Tin tức | `NewsScreen` (`activeIndex: newsIndex`), icon `AppSvgs.newspaper` |
| Tin tức – danh sách | `BodyNewsWidget`: `_NewsHeader`, `_SourceNote`, `ListView.builder` trên `NewsRepositories.entries` |
| News Day Header | `ItemNewsDayHeader` ("Hôm nay" / "Hôm qua" / "Thứ Hai, 01/12/2026" + số bài) |
| News Card / Ảnh=Có, Ảnh=Không | `ItemNewsCard` (ảnh khi `imageUrl` != null) |
| Refresh button | `_RefreshButton` (quay khi đang tải lại) |
| Tin tức – đang tải (skeleton) | `NewsSkeletonList` |
| Tin tức – lỗi tải | `NewsStateView` (wifi-off khi mất mạng, alert khi lỗi máy chủ) + "Thử lại" |
| Tin tức – chưa có bài | `NewsStateView` (inbox) |
| Đọc bài – WebView | `NewsReaderScreen` / `BodyNewsReaderWidget` |
| Đọc bài – menu ⋮ | `_ReaderMenuSheet` (mở trình duyệt / sao chép liên kết / chia sẻ) |

## Token

- Màu: `ColorApp.account*` (nền, chữ, viền, teal) + `ColorApp.news*` (badge nguồn, ghi chú, skeleton, ảnh dự phòng).
- Chữ: `OneUiText.news*`. Chuỗi: `LocaleKeys.news*`, `LocaleKeys.tabNews` (vi / en).
- Icon mới (feather / lucide, nét 2): `newspaper`, `externalLink`, `share`, `moreVertical`, `copy`, `wifiOff`, `inbox`, `alertCircle`.
