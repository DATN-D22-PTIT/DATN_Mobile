# DEVELOPMENT STATUS - News (Tin thời tiết)

Feature: `news`
Last updated: `2026-12-03`

## Status

| Bước | Trạng thái | Ghi chú |
|---|---|---|
| Dev | Done | Screen, model/, repository/, service/, widgets/ |
| Review | Done | Review tĩnh theo `rules/review/review-criteria.md` |
| Fix | Done | Token hoá màu / chữ / chuỗi |
| Verify | Done | `flutter analyze` sạch; chạy máy ảo Android với backend thật |

## Phạm vi đã làm

- Tab "Tin tức" giữa "Dự báo" và "Dữ liệu" ở `WeatherBottomNav`, mở `NewsScreen`.
- Danh sách 1 cột (`ListView.builder`), nhóm theo ngày đăng (giờ máy), mới nhất trước; ghi chú nguồn RSS.
- Thẻ bài: tiêu đề 3 dòng, mô tả 2–3 dòng, ảnh thu nhỏ, tên báo, "x phút / giờ trước" (< 24 giờ) hoặc ngày giờ.
- Trạng thái: skeleton lần đầu; lỗi (phân biệt mất mạng / lỗi máy chủ, nút Thử lại); chưa có bài.
- Tải lại: kéo xuống, nút tải lại (giữ danh sách, nút quay), tự tải lại 5 phút / lần khi màn đang mở; dừng khi app
  xuống nền, quay lại thì tải lại nếu dữ liệu đã cũ / đang lỗi. Nút tải lại luôn gọi lại API (bấm lại khi đang tải thì huỷ lượt cũ); lỗi khi đã có danh sách thì giữ nguyên danh sách, không hiện cảnh báo.
- Đọc bài trong app bằng WebView: tên báo + tên miền (khoá khi https), thanh tiến trình, lùi / tiến / tải lại /
  chia sẻ / mở trình duyệt; Back hệ thống và vuốt lùi đi lùi trong trang trước; lỗi trang chính → màn lỗi
  (Thử lại / Mở bằng trình duyệt); link không phải http(s) (tel:, mailto:, intent:…) chuyển cho hệ điều hành.
- Menu ⋮: mở bằng trình duyệt, sao chép liên kết, chia sẻ.

## Tối ưu

- Danh sách dàn phẳng (tiêu đề ngày + bài) một lần khi có dữ liệu mới, không tính lại mỗi lần build.
- `context.select` theo từng phần (danh sách, nguồn / giờ cập nhật, trạng thái nút tải lại) – tải lại ngầm không build
  lại cả màn; `findChildIndexCallback` giữ đúng item theo id.
- Ảnh thu nhỏ giải mã đúng cỡ hiển thị (`AppNetworkImage.cacheHeight`); ô ảnh cố định nên danh sách không nhảy.
- Ảnh AVIF (Báo Nhân Dân) Flutter không giải mã được → không tải, thẻ hiện dạng không ảnh.
- Lượt tải chồng nhau huỷ lượt cũ (`CancelToken`); rời màn huỷ request + timer; không notify sau dispose.
- WebView không build lại theo tiến trình / điều hướng (`ValueNotifier` riêng cho thanh tiến trình và trạng thái trang).
- Dữ liệu lỗi từ RSS (thiếu tiêu đề, link không phải http(s), trùng id) bị bỏ; mô tả quá dài được cắt.

## Còn lại

- Backend chưa có ảnh dự phòng cho bài AVIF (có thể chuyển đổi phía server nếu cần ảnh).
