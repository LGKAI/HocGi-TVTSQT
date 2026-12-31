# ĐẶC TẢ CẤU TRÚC DỮ LIỆU HỌC BỔNG (DATA DICTIONARY — v1.0)

- **Đơn vị thiết kế:** Team Data (Lead: Gia Khánh)
- **Phối hợp chốt thiết kế (CN 03/01):** Team Engineer (Lead: Trình) & Team UX / User Experiment (Lead: Khánh Ly)

---

## 1. Gợi ý Kiến trúc Bảng cho Team Engineer (Thiết kế Database)

1. **Quan hệ Trường ĐH (`universities` ↔ `scholarships`):** Không đặt khóa ngoại đơn `university_id NOT NULL` vì học bổng Quỹ ngoài trường áp dụng cho mọi trường (`["ALL"]`) và học bổng Du học không gắn trường trong nước (`[]`). Nên dùng bảng trung gian `scholarship_universities` kèm cờ `applies_to_all_universities` (hoặc mảng mã trường).
2. **Lưu trữ Bậc thưởng (`value_tiers`) & Điều kiện cấu trúc (`eligibility_criteria`):**
   - *Khuyến nghị cho MVP:* Giữ các cột lọc nhanh ở bảng chính (`scope`, `region`, `scholarship_type`, `value_min_vnd`, `value_max_vnd`, `tuition_coverage_pct`, `application_method`, `deadline_date`, `status`) và lưu `value_tiers`, `eligibility_criteria` dạng `JSONB` (PostgreSQL) / Document; hoặc tách bảng phụ `scholarship_tiers` nếu dùng thuần quan hệ SQL.
3. **Bảng ánh xạ 14 trường chuẩn trong tập Sample:**
   - **Hà Nội:** `BKA` (HUST), `KHA` (NEU), `SPH` (HNUE), `YHB` (HMU)
   - **Huế / Đà Nẵng:** `DDK` (DUT), `DHK` (HCE), `DHS` (ĐHSP Huế), `DHY` (Hue-UMP)
   - **TP.HCM:** `QSB` (HCMUT), `KSA` (UEH), `SPS` (HCMUE), `YDS` (UMP)
   - **Tư thục:** `FPT` (ĐH FPT), `VIN` (VinUni)

---

## 2. Đặc tả Chi tiết Các Trường Thông tin

### Nhóm 1: Định danh, Đơn vị cấp & Khu vực

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mô tả ngắn |
| :--- | :--- | :---: | :--- | :--- |
| `slug` | `string` | Có | `"hnue-ho-tro-hoc-phi-sinh-hoat-phi-nd116"` | Khóa định danh duy nhất (kebab-case), dùng làm URL & khóa Upsert |
| `title` | `string` | Có | Tên học bổng + tên trường/tổ chức (≤ 140 ký tự) | Tiêu đề hiển thị chuẩn hóa |
| `scope` | `enum` | Có | `domestic_university` \| `domestic_external_fund` \| `study_abroad` | Phạm vi chương trình học bổng |
| `provider_type` | `enum` | Có | `university` \| `government_policy` \| `enterprise_foundation` \| `foreign_gov_org` | Nguồn kinh phí: Trường ĐH / Chính sách Nhà nước / Doanh nghiệp-Quỹ-Cựu SV / Tổ chức nước ngoài |
| `provider_name` | `string` | Có | `"Trường Đại học Bách khoa – ĐH Đà Nẵng"` | Tên đơn vị cấp hoặc tài trợ |
| `university_codes` | `array[string]` | Có | `["BKA"]`, `["ALL"]`, hoặc `[]` | Mã tuyển sinh trường ĐH khớp `hocgi.vn` |
| `university_names` | `array[string]` | Có | `["Đại học Bách khoa Hà Nội"]` | Tên trường đầy đủ phục vụ hiển thị & đối chiếu |
| `region` | `enum` | Có | `ha_noi_mien_bac` \| `hue_da_nang_mien_trung` \| `tphcm_mien_nam` \| `toan_quoc` \| `quoc_te` | Khu vực học tập giúp lọc/gợi ý nhanh theo vùng miền |
| `destination_country` | `string` | Có | `"VN"`, `"JP"`, `"KR"`... | Mã quốc gia ISO-2 (trong nước mặc định `"VN"`) |
| `academic_year` | `string` | Có | `"2025-2026"`, `"2026-2027"` | Năm học áp dụng theo văn bản nguồn |

### Nhóm 2: Đối tượng & Khối ngành (Phục vụ Lọc & Suggest)

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mô tả ngắn |
| :--- | :--- | :---: | :--- | :--- |
| `target_stage` | `array[enum]` | Có | `lop_12` \| `tan_sinh_vien` \| `sinh_vien_dai_hoc` | Giai đoạn người học phù hợp |
| `academic_fields` | `array[enum]` | Có | `ky_thuat_cong_nghe` \| `kinh_te_quan_ly` \| `su_pham_giao_duc` \| `y_duoc_suc_khoe` \| `da_nganh` | Khối ngành chuẩn hóa (khớp 4 trụ cột Kỹ thuật – Kinh tế – Sư phạm – Y tế + Đa ngành) |
| `applicable_majors` | `array[string]` | Có | `["ALL"]` hoặc danh sách ngành cụ thể | Giới hạn ngành hẹp (VD: chỉ ngành đào tạo giáo viên, hoặc chuyên ngành Lao/Tâm thần/Bán dẫn) |
| `scholarship_type` | `enum` | Có | `dau_vao_tsv` \| `tai_nang` \| `khuyen_khich_ht` \| `vuot_kho` \| `chinh_sach_nha_nuoc` \| `doanh_nghiep_quy` \| `du_hoc` | Loại hình học bổng trên bộ lọc UI |
| `target_tags` | `array[enum]` | Có | `diem_thi_thpt_cao`, `hoc_ba_tot`, `hsg_quoc_gia_tinh`, `thu_khoa`, `hoan_canh_kho_khan`, `hoc_sinh_quang_tri`, `ngoai_ngu_tot`, `hoat_dong_ngoai_khoa`, `nu_sinh_stem`, `gpa_dai_hoc_cao`, `nganh_dac_thu_uu_tien`, `nghien_cuu_khoa_hoc`, `dai_tra` | Nhãn đặc trưng để chấm điểm gợi ý & hiển thị tag lý do phù hợp |
| `education_level` | `array[enum]` | Có | `thpt_lop_12` \| `dai_hoc` \| `sau_dai_hoc` \| `trao_doi_ngan_han` | Bậc học được tài trợ |

### Nhóm 3: Giá trị & Các Bậc Thưởng

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mô tả ngắn |
| :--- | :--- | :---: | :--- | :--- |
| `value_type` | `enum` | Có | `tuition_percentage` \| `fixed_amount` \| `monthly_stipend` \| `full_package` \| `range` | Cách thức tính giá trị |
| `currency` | `string` | Có | `"VND"`, `"JPY"`, `"USD"`... | Tiền tệ gốc trên thông báo |
| `value_min_vnd` / `value_max_vnd` | `int \| null` | Không | `15000000` / `50000000` | Khoảng giá trị quy đổi VNĐ ước tính để sort/filter |
| `tuition_coverage_pct` | `int \| null` | Không | `50`, `70`, `100` | Tỷ lệ % miễn giảm học phí tối đa (`0`–`100`) |
| `benefits` | `array[enum]` | Có | `hoc_phi` \| `sinh_hoat_phi` \| `tien_mat` \| `ky_tuc_xa` \| `ve_may_bay` \| `bao_hiem` \| `mentoring_ky_nang` | Các hạng mục quyền lợi (bao gồm Mentoring 1:1 & đào tạo kỹ năng của các quỹ độc lập) |
| `value_tiers` | `array[object]` | Không | `[{"tier_name", "value_text", "condition_text"}]` | Danh sách từng bậc thưởng trong cùng một chương trình |
| `value_display_text` | `string` | Có | Chuỗi tóm tắt ≤ 110 ký tự | Hiển thị nổi bật trên thẻ học bổng (Card UI) |
| `duration` | `string` | Có | `"1 học kỳ"`, `"Toàn khóa 4 năm"`, `"Toàn khóa 6 năm"` | Thời hạn hưởng học bổng |
| `quantity` | `string \| null` | Không | `"100 suất"`, `"Theo chỉ tiêu ngành"` | Số suất công bố |

### Nhóm 4: Điều kiện Xét, Duy trì, Cam kết & Hồ sơ

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mô tả ngắn |
| :--- | :--- | :---: | :--- | :--- |
| `eligibility_summary` | `string` | Có | Tóm tắt 2–4 gạch đầu dòng | Điều kiện hiển thị ngắn gọn cho người dùng |
| `eligibility_criteria` | `object` | Có | `{min_thpt_score, excludes_priority_bonus, min_hs_gpa_10, min_uni_gpa_4, ielts_min, other_language, hsg_level, requires_financial_need, allowed_provinces, score_note}` | Dữ liệu có cấu trúc phục vụ bộ lọc nâng cao & thuật toán Suggest |
| `renewal_condition` | `string \| null` | Không | `"Duy trì GPA >= 3.2/4.0 mỗi năm học"` | Điều kiện giữ học bổng qua các kỳ/năm tiếp theo (`null` nếu cấp 1 lần) |
| `obligation_commitment` | `string \| null` | Không | `"Cam kết công tác trong ngành giáo dục sau tốt nghiệp theo NĐ 116"` | Nghĩa vụ phục vụ hoặc bồi hoàn sau tốt nghiệp (`null` nếu không ràng buộc) |
| `required_documents` | `array[string]` | Không | Danh sách giấy tờ cần nộp | Hồ sơ chuẩn bị |
| `application_method` | `enum` | Có | `auto_on_admission` \| `online_form` \| `offline_school_ctsv` \| `separate_exam_dossier` \| `via_embassy_org` | Phân biệt xét tự động khi nhập học với phải nộp đơn/thi riêng |
| `open_date` / `deadline_date` | `string \| null` | Không | `"YYYY-MM-DD"` | Thời gian mở đơn và hạn chót (`null` nếu theo lịch nhập học) |
| `is_recurring` | `boolean` | Có | `true` / `false` | Đánh dấu chương trình thường niên |
| `status` | `enum` | Có | `open` \| `upcoming` \| `closed` \| `annual_reference` | `annual_reference`: Dữ liệu tham khảo chính thống năm gần nhất |

### Nhóm 5 & 6: Hiển thị, Tìm kiếm & Kiểm chứng Nguồn

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mô tả ngắn |
| :--- | :--- | :---: | :--- | :--- |
| `short_description` | `string` | Có | Tóm tắt 1–2 câu (≤ 240 ký tự) | Mô tả nhanh trên trang danh sách |
| `keywords` | `array[string]` | Không | `["hust", "bka", "bach khoa ha noi", "tran dai nghia"]` | Từ khóa đồng nghĩa, mã trường, tên viết tắt |
| `source_url` | `string` | Có | URL `https://...` chính thống | Đường dẫn gốc để người dùng đối chiếu |
| `source_type` | `enum` | Có | `official_website` \| `admission_scheme_pdf` \| `government_decree` \| `official_fanpage` \| `gov_embassy_portal` | Phân loại nguồn gốc |
| `verified_by` / `verified_at` | `string` | Có | Tên người duyệt / `"YYYY-MM-DD"` | Lịch sử kiểm chứng |
| `review_status` | `enum` | Có | `draft` \| `verified` \| `published` \| `archived` | Trạng thái QA nội bộ |
| `verification_notes` | `string \| null` | Không | Ghi chú mục/trang trong văn bản gốc | Hỗ trợ kiểm tra chéo nhanh |
