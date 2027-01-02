# ĐẶC TẢ CẤU TRÚC DỮ LIỆU HỌC BỔNG (DATA DICTIONARY — v1.1)

- **Đơn vị thiết kế:** Team Data (**Gia Khánh** – Lead & **Ngọc Sĩ**)
- **Phối hợp chốt thiết kế (CN 03/01):** Team Engineer (Lead: **Tiến Trình**) & Team UX / User Experiment (Lead: **Khánh Ly**)

---

## 1. Kiến trúc Database Đề xuất cho Team Engineer (Tiến Trình)

### 1.1. Thiết kế Bảng & Quan hệ (ERD 3 Bảng Lõi + 2 Bảng Phụ — Đã Chạy Thật trên SSMS 20)

![Lược đồ Database SCHOLARSHIPS trên SSMS 20](../database/db_diagram.png)

*Lược đồ quan hệ 5 bảng tạo trực tiếp từ script [database/scholarships_ssms.sql](../database/scholarships_ssms.sql) trên SQL Server Management Studio 20 (CSDL `SCHOLARSHIPS`, đã nạp đủ 14 trường ĐH & 22 bản ghi Verified).*

1. **3 Bảng Lõi (Quan hệ N–N linh hoạt, KHÔNG khóa cứng `university_id NOT NULL`):**
   - **`Universities`** *(14 trường mẫu, mở rộng theo DB `hocgi.vn`)*: Lưu mã tuyển sinh Bộ GD&ĐT (`UniversityCode`), tên trường, khu vực, loại hình Công lập/Tư thục.
   - **`Scholarships`** *(Bảng lõi trung tâm — chuẩn hóa từ Schema v1.1 gồm 47 thuộc tính)*: Lưu định danh (`Slug` làm khóa Bulk Upsert), phạm vi `Scope`, cờ `AppliesToAllUnis`, khoảng giá trị VNĐ, thời hạn, điều kiện duy trì, cam kết công tác (Nghị định 116), **3 cột tùy chọn `NULL` cho trang chi tiết & hướng dẫn nộp (`DetailedDescription`, `ApplicationSteps`, `ApplyUrl`)** và thông tin kiểm chứng QA.
   - **`ScholarshipUniversities`** *(Bảng nối N–N)*: Gắn 1 trường cho học bổng nội bộ (`HUST, HCE...`), gắn N trường cho quỹ cụm trường (`VietHope`), và để 0 dòng kết hợp `AppliesToAllUnis = 1` cho 7 Quỹ độc lập toàn quốc (`VietSeeds, Odon Vallet, Tiếp sức...`) hoặc `0` cho Du học (`MEXT`).
2. **2 Bảng Phụ (hoặc lưu dạng cột `JSONB` nếu Backend dùng PostgreSQL/MongoDB):**
   - **`ScholarshipValueTiers` (1–N):** Lưu nhiều bậc thưởng trong 1 chương trình (VD: 50% / 70% / 100% học phí của FPT, VinUni, UEH).
   - **`ScholarshipEligibility` (1–1):** Lưu điều kiện lọc có cấu trúc (`MinThptScore`, `ExcludesPriorityBonus`, `MinUniGpa4`, `IeltsMin`, `RequiresFinancialNeed`, `AllowedProvinces`, `TargetStages`, `AcademicFields`, `Benefits`).
3. **Chiến lược Đánh Index Tối ưu Truy vấn:**
   - **B-Tree Index** cho bộ lọc tần suất cao: `(Scope, Region, Status)`, `(ValueMinVND, ValueMaxVND)`, `(DeadlineDate)`.
   - **GIN Index** (khi triển khai PostgreSQL `JSONB`/Array): `target_stage[]`, `academic_fields[]`, `eligibility_criteria`.

### 1.2. Bảng Tham chiếu Nhanh 22 Bản ghi Mẫu (Sprint 1)
- **14 Trường ĐH (`domestic_university`):**
  - *Hà Nội:* `BKA` (HUST), `KHA` (NEU), `SPH` (HNUE), `YHB` (HMU)
  - *Huế / Đà Nẵng:* `DDK` (DUT), `DHK` (HCE), `DHS` (ĐHSP Huế), `DHY` (Hue-UMP)
  - *TP.HCM:* `QSB` (HCMUT), `KSA` (UEH), `SPS` (HCMUE), `YDS` (UMP)
  - *Tư thục:* `FPT` (ĐH FPT), `VIN` (VinUni)
- **7 Quỹ Tổ chức Độc lập (`domestic_external_fund`, `university_codes = ["ALL"]`):**
  - `Tiếp sức đến trường`, `VietSeeds`, `VietHope (VSDP/USP)`, `Odon Vallet`, `Lương Văn Can (LVC)`, `Nâng bước thủ khoa`, `Lawrence S. Ting`.
- **1 Du học Chính phủ (`study_abroad`, `university_codes = []`):** `MEXT Nhật Bản` (`destination_country = "JP"`, `currency = "JPY"`).

---

## 2. Đặc tả Chi tiết 6 Nhóm Trường Dữ liệu (Tổng cộng 47 Trường — 44 Lõi + 3 Tùy chọn `NULL`)

### Nhóm 1: Định danh, Đơn vị cấp & Khu vực

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `slug` | `string` | Có | `"quy-hoc-bong-vietseeds-tan-sinh-vien-vuot-kho"` | Khóa định danh duy nhất (kebab-case), làm URL & khóa Bulk Upsert |
| `title` | `string` | Có | Tên chương trình + đơn vị cấp (≤ 140 ký tự) | Tiêu đề chuẩn hóa trên giao diện |
| `scope` | `enum` | Có | `domestic_university` \| `domestic_external_fund` \| `study_abroad` | Phân tầng 3 phạm vi cốt lõi |
| `provider_type` | `enum` | Có | `university` \| `government_policy` \| `enterprise_foundation` \| `foreign_gov_org` | Phân biệt Trường ĐH, Chính sách Nhà nước, Quỹ/DN/Cựu SV, Chính phủ nước ngoài |
| `provider_name` | `string` | Có | `"Quỹ Học bổng VietSeeds (VietSeeds Foundation)"` | Tên tổ chức tài trợ chính thức |
| `university_codes` | `array[string]` | Có | `["BKA"]`, `["ALL"]`, hoặc `[]` | Mã trường Bộ GD&ĐT map với DB `hocgi.vn` |
| `university_names` | `array[string]` | Có | `["Đại học Bách khoa Hà Nội"]` | Tên trường đầy đủ (trống `[]` với Quỹ độc lập/Du học) |
| `region` | `enum` | Có | `ha_noi_mien_bac` \| `hue_da_nang_mien_trung` \| `tphcm_mien_nam` \| `toan_quoc` \| `quoc_te` | Lọc & gợi ý nhanh theo khu vực học tập |
| `destination_country` | `string` | Có | `"VN"`, `"JP"`, `"KR"`... | Mã quốc gia ISO-2 |
| `academic_year` | `string` | Có | `"2025-2026"`, `"2026-2027"` | Năm học ghi trên thông báo nguồn |

### Nhóm 2: Đối tượng & Khối ngành (Cốt lõi cho Filter & Suggest)

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `target_stage` | `array[enum]` | Có | `lop_12` \| `tan_sinh_vien` \| `sinh_vien_dai_hoc` | Giai đoạn hiện tại của người dùng phù hợp để ứng tuyển |
| `academic_fields` | `array[enum]` | Có | `ky_thuat_cong_nghe` \| `kinh_te_quan_ly` \| `su_pham_giao_duc` \| `y_duoc_suc_khoe` \| `da_nganh` | Khối ngành chuẩn hóa (khớp 4 khối ngành chính + Đa ngành) |
| `applicable_majors` | `array[string]` | Có | `["ALL"]` hoặc danh sách ngành hẹp | Giới hạn ngành cụ thể (VD: chỉ ngành đào tạo giáo viên cho NĐ 116) |
| `scholarship_type` | `enum` | Có | `dau_vao_tsv` \| `tai_nang` \| `khuyen_khich_ht` \| `vuot_kho` \| `chinh_sach_nha_nuoc` \| `doanh_nghiep_quy` \| `du_hoc` | Phân nhóm chính trên bộ lọc |
| `target_tags` | `array[enum]` | Có | `diem_thi_thpt_cao`, `hoc_ba_tot`, `hsg_quoc_gia_tinh`, `thu_khoa`, `hoan_canh_kho_khan`, `hoc_sinh_quang_tri`, `ngoai_ngu_tot`, `hoat_dong_ngoai_khoa`, `nu_sinh_stem`, `gpa_dai_hoc_cao`, `nganh_dac_thu_uu_tien`, `nghien_cuu_khoa_hoc`, `dai_tra` | Bộ thẻ đặc trưng dùng chấm điểm Suggest & hiển thị lý do gợi ý |
| `education_level` | `array[enum]` | Có | `thpt_lop_12` \| `dai_hoc` \| `sau_dai_hoc` \| `trao_doi_ngan_han` | Bậc học được tài trợ (VD: Odon Vallet có cả `thpt_lop_12` & `dai_hoc`) |

### Nhóm 3: Giá trị, Quyền lợi & Bậc thưởng

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `value_type` | `enum` | Có | `tuition_percentage` \| `fixed_amount` \| `monthly_stipend` \| `full_package` \| `range` | Hình thức tính giá trị |
| `currency` | `string` | Có | `"VND"`, `"USD"`, `"JPY"`... | Tiền tệ gốc trên thông báo (VietSeeds/VietHope dùng `USD`, MEXT dùng `JPY`) |
| `value_min_vnd` / `value_max_vnd` | `int \| null` | Không | `30000000` / `38000000` | Khoảng quy đổi VNĐ ước tính để sort & filter đồng nhất |
| `tuition_coverage_pct` | `int \| null` | Không | `50`, `70`, `100` | % miễn giảm học phí tối đa (`0`–`100`) |
| `benefits` | `array[enum]` | Có | `hoc_phi` \| `sinh_hoat_phi` \| `tien_mat` \| `ky_tuc_xa` \| `ve_may_bay` \| `bao_hiem` \| `mentoring_ky_nang` | Bao gồm cả quyền lợi phi tài chính (`mentoring_ky_nang`) của các Quỹ độc lập |
| `value_tiers` | `array[object]` | Không | `[{"tier_name", "value_text", "condition_text"}]` | Lưu chi tiết nhiều mức thưởng trong 1 chương trình |
| `value_display_text` | `string` | Có | Chuỗi tóm tắt ≤ 110 ký tự | Hiển thị gọn, rõ trên thẻ Card UI |
| `duration` | `string` | Có | `"1 học kỳ"`, `"Toàn khóa 4 năm"`, `"Toàn khóa 6 năm"` | Thời hạn hưởng học bổng |
| `quantity` | `string \| null` | Không | `"Hơn 2.000 suất/năm"` | Số lượng suất công bố |

### Nhóm 4: Điều kiện Xét, Duy trì, Cam kết & Nộp Hồ sơ

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `eligibility_summary` | `string` | Có | 2–4 gạch đầu dòng dễ đọc | Tóm tắt điều kiện cho học sinh/phụ huynh |
| `eligibility_criteria` | `object` | Có | `{min_thpt_score, excludes_priority_bonus, min_hs_gpa_10, min_uni_gpa_4, ielts_min, other_language, hsg_level, requires_financial_need, allowed_provinces, score_note}` | Dữ liệu có cấu trúc cho bộ lọc nâng cao & Suggest Engine |
| `renewal_condition` | `string \| null` | Không | `"Duy trì GPA >= 3.2/4.0 và tham gia Mentoring hàng năm"` | Điều kiện giữ học bổng qua các kỳ/năm tiếp theo |
| `obligation_commitment` | `string \| null` | Không | `"Cam kết công tác ngành giáo dục sau tốt nghiệp theo NĐ 116"` | Nghĩa vụ phục vụ hoặc bồi hoàn sau tốt nghiệp (`null` nếu không ràng buộc) |
| `required_documents` | `array[string]` | Không | VD: `["Tâm thư viết tay", "Bài luận", "Xác nhận hộ nghèo"]` | Hồ sơ cần chuẩn bị |
| `application_method` | `enum` | Có | `auto_on_admission` \| `online_form` \| `offline_school_ctsv` \| `separate_exam_dossier` \| `via_embassy_org` | Phân biệt xét tự động khi nhập học vs phải nộp đơn/thi/phỏng vấn riêng |
| `application_steps` | `array[string] \| string \| null` | Không (`NULL`) | `["Bước 1: Tạo tài khoản...", "Bước 2: Nộp bài luận...", "Bước 3: Phỏng vấn..."]` | Hướng dẫn nộp hồ sơ từng bước (Markdown/JSON array). Ưu tiên điền cho nhóm tự nộp đơn; để `null` với học bổng xét tự động |
| `apply_url` | `string \| null` | Không (`NULL`) | `"https://ctsv.hust.edu.vn/"` hoặc `null` | Link trực tiếp tới form/cổng nộp hồ sơ nếu khác `source_url` (link thông báo). Nếu `null`, giao diện mặc định dùng `source_url` |
| `open_date` / `deadline_date` | `string \| null` | Không | `"YYYY-MM-DD"` | Thời gian mở đơn & hạn chót |
| `is_recurring` | `boolean` | Có | `true` / `false` | Chương trình duy trì thường niên |
| `status` | `enum` | Có | `open` \| `upcoming` \| `closed` \| `annual_reference` | `annual_reference`: Tham khảo chính thống năm gần nhất trong lúc chờ đợt mới |

### Nhóm 5 & 6: Hiển thị, Tìm kiếm & Truy vết QA

| Trường | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :---: | :--- | :--- |
| `short_description` | `string` | Có | Mô tả ngắn 1–2 câu (≤ 240 ký tự) | Hiển thị tóm tắt trên trang danh sách |
| `detailed_description` | `string \| null` | Không (`NULL`) | Văn bản Text/Markdown mô tả bối cảnh quỹ, tiêu chí ẩn, lưu ý thực tế | Mở rộng cho trang chi tiết các quỹ/học bổng phức tạp; để `null` nếu các khối cấu trúc đã đủ rõ |
| `keywords` | `array[string]` | Không | `["vietseeds", "viethope", "vallet", "hust", "bka"]` | Tìm kiếm tức thì theo tên quỹ, mã trường, tên viết tắt |
| `source_url` | `string` | Có | URL `https://...` chính thống | Link gốc bắt buộc để người dùng đối chiếu |
| `source_type` | `enum` | Có | `official_website` \| `admission_scheme_pdf` \| `government_decree` \| `official_fanpage` \| `gov_embassy_portal` | Xếp hạng độ tin cậy nguồn |
| `verified_by` / `verified_at` | `string` | Có | Tên người kiểm chéo / `"YYYY-MM-DD"` | Nhật ký kiểm duyệt 4 mắt |
| `review_status` | `enum` | Có | `draft` \| `verified` \| `published` \| `archived` | Trạng thái vòng đời dữ liệu |
| `verification_notes` | `string \| null` | Không | Ghi chú trang/mục trên văn bản gốc | Hỗ trợ kiểm tra chéo & cập nhật mùa sau |
