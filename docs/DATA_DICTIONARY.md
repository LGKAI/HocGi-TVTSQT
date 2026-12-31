# ĐẶC TẢ CẤU TRÚC DỮ LIỆU HỌC BỔNG (DATA DICTIONARY — DRAFT v1.0)

- **Đơn vị đề xuất:** Team Data (Lead: Gia Khánh)
- **Đối tượng phối hợp:** Team Engineer (Lead: Trình — Thiết kế Database) & Team UX (Lead: Khánh Ly — Thiết kế Thông tin & Bộ lọc)
- **Trạng thái:** Bản đề xuất Sprint 1 để thảo luận & chốt chung vào Chủ Nhật (03/01/2027)

---

## 1. Gợi ý Mô hình Hóa Database để Thảo luận cùng Team Engineer (Trình)

Từ kết quả khảo sát dữ liệu thực tế của 6 trường Đại học + nhóm Quỹ ngoài trường, dữ liệu học bổng có **3 mối quan hệ cốt lõi** Team Engineer có thể cân nhắc khi vẽ ERD (Sơ đồ Database):

1. **Bảng chính `scholarships`:** Lưu thông tin chung của chương trình học bổng, phương thức nộp, thời hạn, trạng thái và thông tin truy vết nguồn.
2. **Quan hệ Trường Đại học (`universities` ↔ `scholarships`):**
   - **Lưu ý quan trọng:** Không nên đặt khóa ngoại đơn `university_id NOT NULL` cứng trên bảng `scholarships`, vì học bổng Quỹ xã hội (*Tiếp sức đến trường*, *Vallet*) áp dụng cho **nhiều trường / mọi trường**, còn học bổng lớp 12 hoặc Du học **không gắn với trường ĐH trong nước**.
   - *Gợi ý thiết kế SQL:* Dùng bảng trung gian `scholarship_universities (scholarship_id, university_id)` kết hợp cờ `applies_to_all_domestic_universities (boolean)` (hoặc lưu mảng mã trường `university_codes` ở tầng trao đổi JSON với Team Data).
3. **Các bậc giá trị trong cùng một học bổng (`value_tiers`) & Điều kiện có cấu trúc (`eligibility_criteria`):**
   - *Phương án A (Linh hoạt, triển khai cực nhanh cho MVP):* Lưu `value_tiers` và `eligibility_criteria` dưới dạng cột `JSONB` (nếu dùng PostgreSQL) hoặc Document (nếu dùng MongoDB), đồng thời tách sẵn các cột phẳng thường xuyên lọc/sắp xếp ra bảng chính (`scope`, `scholarship_type`, `value_min_vnd`, `value_max_vnd`, `tuition_coverage_pct`, `deadline_date`, `status`).
   - *Phương án B (Chuẩn hóa quan hệ thuần SQL):* Tách thêm bảng phụ `scholarship_tiers (id, scholarship_id, tier_name, value_text, tuition_pct, amount_vnd, condition_text)`.
   - -> **Dữ liệu JSON mẫu của Team Data tương thích tốt với cả 2 phương án** để Engineer dễ dàng import.

---

## 2. Bảng Đặc tả Chi tiết Các Trường Thông tin

### Nhóm 1: Định danh & Nguồn cấp

| Tên trường | Kiểu dữ liệu | Bắt buộc | Giá trị chuẩn / Ví dụ | Giải thích mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `slug` | `string` | Có | `"hce-hoc-bong-tan-sinh-vien-diem-thpt"` | Mã định danh duy nhất không dấu, dùng làm URL và khóa đối chiếu khi cập nhật |
| `title` | `string` | Có | `"Học bổng Tân sinh viên theo điểm thi THPT – ĐH Kinh tế Huế"` | Tên hiển thị ngắn gọn, rõ tên học bổng + đơn vị cấp (≤ 120 ký tự) |
| `scope` | `enum` | Có | `domestic_university` \| `domestic_external_fund` \| `study_abroad` | Phân biệt học bổng tại trường ĐH trong nước, học bổng quỹ/doanh nghiệp độc lập, và học bổng du học |
| `provider_type` | `enum` | Có | `university` \| `enterprise_foundation` \| `government_policy` \| `foreign_gov_org` | Loại hình đơn vị tài trợ kinh phí (Trường tự cấp, Doanh nghiệp/Quỹ xã hội, Chính sách Nhà nước, Chính phủ/Tổ chức quốc tế) |
| `provider_name` | `string` | Có | `"Trường Đại học Kinh tế – Đại học Huế"` | Tên đơn vị tài trợ hoặc cấp học bổng |
| `university_codes` | `array[string]` | Có | `["DHK"]`, `["ALL"]`, hoặc `[]` | Mã trường khớp với bảng trường trên `hocgi.vn`. Dùng `["ALL"]` nếu áp dụng mọi trường ĐH trong nước; `[]` nếu là du học/lớp 12 thuần túy |
| `university_names` | `array[string]` | Có | `["Trường Đại học Kinh tế – Đại học Huế"]` | Tên trường đầy đủ để hiển thị trực tiếp và đối chiếu khi map mã trường |
| `destination_country` | `string` | Có | `"VN"`, `"JP"`, `"KR"`, `"SG"`, `"MULTI"` | Quốc gia theo học (mặc định `"VN"` cho học bổng trong nước) |
| `academic_year` | `string` | Có | `"2025-2026"` hoặc `"2026-2027"` | Năm học áp dụng theo văn bản nguồn |

### Nhóm 2: Đối tượng & Phân loại (Phục vụ Tìm kiếm, Bộ lọc & Suggest)

| Tên trường | Kiểu dữ liệu | Bắt buộc | Giá trị chuẩn / Ví dụ | Giải thích mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `target_stage` | `array[enum]` | Có | `lop_12` \| `tan_sinh_vien` \| `sinh_vien_dai_hoc` | Giai đoạn hiện tại của người dùng phù hợp để xem/chuẩn bị học bổng này |
| `scholarship_type` | `enum` | Có | `dau_vao_tsv` \| `tai_nang` \| `khuyen_khich_ht` \| `vuot_kho` \| `doanh_nghiep_quy` \| `chinh_sach_nganh` \| `du_hoc` | Phân nhóm chính trên giao diện lọc |
| `target_tags` | `array[enum]` | Có | `diem_thi_thpt_cao`, `hoc_ba_tot`, `hsg_quoc_gia_tinh`, `thu_khoa`, `hoan_canh_kho_khan`, `hoc_sinh_quang_tri`, `ngoai_ngu_tot`, `hoat_dong_ngoai_khoa`, `nu_sinh_stem`, `gpa_dai_hoc_cao`, `nganh_ky_thuat_chien_luoc` | Bộ nhãn đặc trưng giúp lọc nhanh và giải thích lý do gợi ý cho người dùng |
| `applicable_majors` | `array[string]` | Có | `["ALL"]` hoặc `["CNTT", "Ky thuat dien", "Vi mach ban dan"]` | Các ngành được áp dụng (sau buổi họp 03/01 sẽ map sang `major_id` chuẩn của `hocgi.vn`) |
| `education_level` | `array[enum]` | Có | `thpt_lop_12` \| `dai_hoc` \| `sau_dai_hoc` \| `trao_doi_ngan_han` | Bậc đào tạo được tài trợ |

### Nhóm 3: Giá trị Học bổng & Các Bậc Thưởng

| Tên trường | Kiểu dữ liệu | Bắt buộc | Giá trị chuẩn / Ví dụ | Giải thích mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `value_type` | `enum` | Có | `tuition_percentage` \| `fixed_amount` \| `monthly_stipend` \| `full_package` \| `range` | Hình thức cấp phát giá trị |
| `currency` | `string` | Có | `"VND"`, `"USD"`, `"JPY"`... | Đơn vị tiền tệ trên thông báo gốc |
| `value_min_vnd` | `integer \| null` | Không | `5000000` | Giá trị quy đổi VNĐ thấp nhất (phục vụ sort/filter theo khoảng tiền) |
| `value_max_vnd` | `integer \| null` | Không | `35000000` | Giá trị quy đổi VNĐ cao nhất |
| `tuition_coverage_pct` | `integer \| null` | Không | `50`, `100` | Mức % miễn giảm học phí cao nhất của chương trình (`0`–`100`) |
| `benefits` | `array[enum]` | Có | `hoc_phi` \| `sinh_hoat_phi` \| `tien_mat` \| `ky_tuc_xa` \| `ve_may_bay` \| `bao_hiem` | Các quyền lợi bao gồm trong gói học bổng |
| `value_tiers` | `array[object]` | Không | `[{"tier_name": "...", "value_text": "...", "condition_text": "..."}]` | Chi tiết từng bậc thưởng khi 1 chương trình có nhiều mức (VD: 100%, 70%, 50%) |
| `value_display_text` | `string` | Có | `"Miễn 50% – 100% học phí học kỳ I"` | Chuỗi tóm tắt giá trị ngắn gọn để hiển thị đẹp trên thẻ (Card UI) |
| `duration` | `string` | Có | `"1 học kỳ"`, `"1 năm học"`, `"Toàn khóa 4 năm"` | Thời hạn hiệu lực của học bổng |
| `quantity` | `string \| null` | Không | `"Theo tiêu chuẩn đạt ngưỡng"`, `"100 suất"` | Số lượng suất học bổng công bố |

### Nhóm 4: Điều kiện Xét duyệt, Điều kiện Duy trì & Nộp Hồ sơ

| Tên trường | Kiểu dữ liệu | Bắt buộc | Giá trị chuẩn / Ví dụ | Giải thích mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `eligibility_summary` | `string` | Có | Chuỗi gạch đầu dòng tóm tắt điều kiện | Nội dung hiển thị dễ đọc cho học sinh/phụ huynh |
| `eligibility_criteria` | `object` | Có | Xem cấu trúc JSON bên dưới | Trường điều kiện có cấu trúc phục vụ tính năng Lọc nâng cao & Gợi ý (Suggest) |
| `renewal_condition` | `string \| null` | Không | `"Duy trì GPA >= 3.2/4.0 mỗi năm học và không vi phạm kỷ luật"` | **Rất quan trọng với học bổng toàn khóa:** Điều kiện duy trì học bổng qua các kỳ/năm tiếp theo (`null` nếu chỉ cấp 1 lần) |
| `required_documents` | `array[string]` | Không | `["Đơn đăng ký", "Bài luận cá nhân", "Bản sao giải thưởng"]` | Danh mục giấy tờ cần chuẩn bị |
| `application_method` | `enum` | Có | `auto_on_admission` \| `online_form` \| `offline_school_ctsv` \| `separate_exam_dossier` \| `via_embassy_org` | Cách thức xét/nộp (giúp HS lớp 12 biết có cần nộp hồ sơ riêng trước khi nhập học hay không) |
| `open_date` | `string \| null` | Không | `"2026-02-15"` (`YYYY-MM-DD`) | Ngày mở đơn |
| `deadline_date` | `string \| null` | Không | `"2026-05-15"` (`YYYY-MM-DD`) | Hạn chót nộp hồ sơ (`null` nếu xét tự động theo lịch tuyển sinh chung) |
| `is_recurring` | `boolean` | Có | `true` / `false` | Đánh dấu chương trình duy trì thường niên hàng năm |
| `status` | `enum` | Có | `open` \| `upcoming` \| `closed` \| `annual_reference` | `annual_reference`: Học bổng thường niên đang hiển thị theo số liệu chính thức năm gần nhất trong lúc chờ thông báo năm mới |

**Cấu trúc chi tiết bên trong `eligibility_criteria`:**
```json
{
  "min_thpt_score": 25.0,
  "excludes_priority_bonus": true,
  "min_hs_gpa_10": null,
  "min_uni_gpa_4": null,
  "ielts_min": null,
  "other_language": null,
  "hsg_level": null,
  "requires_financial_need": false,
  "allowed_provinces": ["ALL"],
  "score_note": "Tính tổng điểm 3 môn thi tốt nghiệp THPT theo tổ hợp xét tuyển, không cộng điểm ưu tiên"
}
```

### Nhóm 5 & 6: Hiển thị, Tìm kiếm & Kiểm chứng Nguồn

| Tên trường | Kiểu dữ liệu | Bắt buộc | Giá trị chuẩn / Ví dụ | Giải thích mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `short_description` | `string` | Có | Mô tả ngắn 1–2 câu (≤ 220 ký tự) | Hiển thị tóm tắt trên danh sách kết quả |
| `keywords` | `array[string]` | Không | `["kinh te hue", "hce", "dhk", "tan sinh vien"]` | Từ khóa hỗ trợ tìm kiếm nhanh theo tên viết tắt |
| `source_url` | `string (URL)` | Có | `"https://hce.edu.vn/..."` | Đường dẫn tới văn bản/trang thông báo chính thức |
| `source_type` | `enum` | Có | `official_website` \| `admission_scheme_pdf` \| `official_fanpage` \| `gov_embassy_portal` | Loại nguồn gốc để đánh giá độ tin cậy |
| `verified_by` | `string` | Có | `"Gia Khanh"` | Thành viên thực hiện kiểm chứng theo Checklist |
| `verified_at` | `string` | Có | `"2026-12-31"` (`YYYY-MM-DD`) | Ngày kiểm chứng dữ liệu gần nhất |
| `review_status` | `enum` | Có | `draft` \| `verified` \| `published` \| `archived` | Trạng thái kiểm duyệt nội bộ của Team Data |
| `verification_notes` | `string \| null` | Không | Ghi chú trang/mục trong Đề án tuyển sinh | Giúp tra cứu lại nhanh khi kiểm tra chéo |
