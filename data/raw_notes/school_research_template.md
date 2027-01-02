# PHIẾU KHẢO SÁT NGUỒN HỌC BỔNG (TEAM DATA: GIA KHÁNH & NGỌC SĨ)

- **Người khảo sát:** `Gia Khánh` / `Ngọc Sĩ` | **Người review chéo:** `Ngọc Sĩ` / `Gia Khánh` | **Ngày:** `YYYY-MM-DD`
- **Loại nguồn (`scope`):** `domestic_university` / `domestic_external_fund` / `study_abroad`
- **Tên Trường / Quỹ:** `[VD: ĐH Bách khoa HN (BKA) hoặc Quỹ VietSeeds]`
- **Khu vực & Khối ngành:** `[Hà Nội / Huế–Đà Nẵng / TP.HCM / Toàn quốc]` • `[Kỹ thuật / Kinh tế / Sư phạm / Y Dược / Đa ngành]`

## 1. Nguồn Chính thống Đã Tra cứu (Cấp 1–3)
- **Website / Cổng tuyển sinh / Trang chủ Quỹ:** `https://...`
- **Link PDF Đề án tuyển sinh / Thông báo đợt mới nhất (ghi rõ mùa tuyển sinh `season`):** `https://...`
- **Định dạng đăng tải:** (Landing page có cấu trúc / PDF Đề án / Bài đăng Phòng CTSV / Ảnh Fanpage)

## 2. Danh mục Chương trình Học bổng Tìm Được

| STT | Tên chương trình | Đối tượng (`Lớp 12` / `Tân SV` / `SV ĐH`) | Giá trị, Quyền lợi (Tiền / % HP / Mentoring) & Thời hạn | Cách nộp (`Tự động` / `Nộp hồ sơ riêng` / `Thi`) | Điều kiện duy trì / Cam kết sau tốt nghiệp |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |

## 3. Kiểm tra Nhanh theo Khung S-V-C-A Trước Khi Đưa Vào JSON
- **[S] Nguồn & Mùa tuyển sinh (`season`):** Đã đúng nguồn Cấp 1–3, ghi nguồn/ngày đăng vào Google Sheets nội bộ và gắn `status = annual_reference` nếu chưa có đề án 2027?
- **[V] Giá trị & Thời hạn:** Đã ghi rõ `1 học kỳ` / `1 năm` / `toàn khóa 4–6 năm` và quyền lợi `mentoring_ky_nang` (nếu có)?
- **[C] 3 Tầng điều kiện:** Có không cộng điểm ưu tiên? Giới hạn ngành/vùng hẹp? Điều kiện GPA duy trì? Cam kết bồi hoàn NĐ 116?
- **[A] Hồ sơ & Hướng dẫn apply:** Xét tự động (`auto_on_admission`) hay nộp riêng (`apply_mode`)? Ghi rõ `application_steps` (Bước 1 → Bước 2 → Bước 3), `rounds` (nếu có ≥ 2 đợt nộp), `detailed_description` (nếu có lưu ý quan trọng) và `apply_url` (nếu link form nộp khác `source_url`).
- **Mã `id` trong `data/samples/scholarships_sample_v1.json`, phạm vi (`university_scope` / `major_scope` / `major_codes`) & xác minh (`verification = verified`):** `...`
