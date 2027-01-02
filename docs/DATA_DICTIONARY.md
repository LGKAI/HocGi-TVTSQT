# ĐẶC TẢ CẤU TRÚC DỮ LIỆU HỌC BỔNG (DATA DICTIONARY — v1.2)

- **Đơn vị thiết kế:** Team Data (**Gia Khánh** – Lead & **Ngọc Sĩ**)
- **Định hướng kiến trúc:** **Kế thừa & đồng bộ sát sơ đồ Database gốc của PM trên `hocgi.vn`** (dùng chung 2 bảng `Universities`, `Majors` có sẵn; giữ trọn khung 4 bảng lõi + bảng đợt nộp `ScholarshipRounds`; bỏ `Slug`, gộp QA nội bộ vào cột `Verification`), đồng thời mở rộng 2 bảng chuyên dụng cho **Bộ lọc nâng cao & Thuật toán Gợi ý 2 tầng**.
- **Phối hợp chốt thiết kế (CN 03/01):** Team Engineer (Lead: **Tiến Trình**) & Team UX / User Experiment (Lead: **Khánh Ly**)

---

## 1. Kiến trúc Database 9 Bảng (Đồng bộ Sơ đồ PM — Chạy thật trên SSMS 20)

![Lược đồ Database SCHOLARSHIPS v1.2 trên SSMS 20](../database/db_diagram.png)

*Lược đồ quan hệ 9 bảng tạo trực tiếp từ script [database/scholarships_ssms.sql](../database/scholarships_ssms.sql) trên SQL Server Management Studio 20 (CSDL `SCHOLARSHIPS`, nạp sẵn 14 trường ĐH, 13 ngành học, 22 bản ghi `verified`, 4 đợt nộp nhiều kỳ & 2 báo cáo lỗi mẫu).*

### 1.1. Ba Khối Bảng Chuẩn hóa (Thống nhất khóa chính `Id` & khóa ngoại `ScholarshipId / UniversityId / MajorId`)

1. **Khối Bảng Có sẵn trên `hocgi.vn` (2 bảng — theo sơ đồ PM):**
   - **`Universities`** (`Id PK`, `Code`, `Name`, `Region`, `InstitutionType`, `WebsiteUrl`): Danh mục trường ĐH hiện có trên hệ thống (`14` trường mẫu).
   - **`Majors`** (`Id PK`, `Code`, `Name`, `FieldGroup`): Danh mục ngành học hiện có trên hệ thống (`13` ngành đại diện 4 khối ngành).
2. **Khối Bảng Học bổng Lõi theo Sơ đồ PM (5 bảng):**
   - **`Scholarships`** *(32 cột — 12 cột đầu khớp đúng tên & thứ tự sơ đồ PM)*: `Id`, `Name`, `Season`, `ProviderName`, `UniversityScope`, `MajorScope`, `ValueText`, `ApplyMode`, `OpenDate`, `CloseDate`, `SourceUrl`, `Verification`, kèm các cột mở rộng gọn nhẹ cho bộ lọc (khu vực, khoảng giá trị VNĐ, thời hạn, duy trì, cam kết NĐ 116) và 3 cột tùy chọn `NULL` cho trang chi tiết (`DetailedDescription`, `ApplicationSteps`, `ApplyUrl`).
   - **`ScholarshipUniversities`** (`ScholarshipId PK FK`, `UniversityId PK FK`): Bảng nối N–N xác định học bổng áp dụng cho trường nào.
   - **`ScholarshipMajors`** (`ScholarshipId PK FK`, `MajorId PK FK`): Bảng nối N–N xác định học bổng áp dụng cho ngành nào (đặc biệt quan trọng cho Sư phạm NĐ 116 & Y đặc thù).
   - **`ScholarshipReports`** (`Id PK`, `ScholarshipId FK`, `Reason`, `Message`, `CreatedAt`): Tiếp nhận phản hồi/báo lỗi thông tin học bổng từ người dùng.
   - **`ScholarshipRounds`** (`Id PK`, `ScholarshipId FK`, `Name`, `OpenDate`, `CloseDate`): Bảng mở rộng (nét đứt trên sơ đồ PM), chỉ lưu khi học bổng có **từ 2 đợt nộp trở lên** (VD: VinUni Early/Regular, ĐH FPT xét hồ sơ/thi học bổng).
3. **Khối Bảng Mở rộng cho Bộ lọc & Suggest Engine của Team Data (2 bảng — hoặc lưu cột `JSONB` trên PostgreSQL):**
   - **`ScholarshipValueTiers` (1–N):** Lưu nhiều bậc thưởng trong 1 chương trình (50% / 70% / 100% / 150%).
   - **`ScholarshipEligibility` (1–1):** Lưu điều kiện lọc có cấu trúc (`MinThptScore`, `ExcludesPriorityBonus`, `MinHsGpa10`, `MinUniGpa4`, `IeltsMin`, `RequiresFinancialNeed`, `AllowedProvinces`, `TargetStages`, `AcademicFields`, `Benefits`, `EligibilitySummary`).

### 1.2. Chiến lược Đánh Index Tối ưu Truy vấn
- **B-Tree Index (SQL Server / PostgreSQL):** `(Scope, Region, Status)`, `(UniversityScope, MajorScope)`, `(ValueMinVND, ValueMaxVND)`, `(CloseDate)`.
- **GIN Index (khi triển khai PostgreSQL `JSONB`/Array):** `target_stage[]`, `academic_fields[]`, `eligibility_criteria`.

### 1.3. Quy ước Tinh gọn Dữ liệu Sản phẩm vs Quy trình Nội bộ
- **Bỏ `Slug` khỏi CSDL sản phẩm:** Sử dụng trực tiếp khóa chính `Id` theo đúng thiết kế gốc của anh PM.
- **Thay 4 trường QA nội bộ bằng cột `Verification`:** Nhật ký *ai nhập, ai duyệt chéo 4 mắt, ngày duyệt, phân hạng nguồn* được quản lý ở **Google Sheets nhập liệu nội bộ** của Team Data; CSDL web chỉ lưu duy nhất cột `Verification` (`verified` | `needs_review` | `unverified`).

---

## 2. Đặc tả Chi tiết 5 Nhóm Trường Dữ liệu JSON (Data Schema v1.2 — 45 Trường)

### Nhóm 1: Định danh, Đơn vị cấp & Phạm vi Trường (10 trường)

| Trường JSON | Cột SQL tương ứng | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `id` | `Id` | `int` | Có | `1` .. `22` | Khóa chính định danh duy nhất (khớp sơ đồ PM) |
| `name` | `Name` | `string` | Có | Tên chương trình + đơn vị cấp (≤ 140 ký tự) | Tiêu đề chuẩn hóa trên giao diện (khớp PM) |
| `season` | `Season` | `string` | Có | `"2025-2026"`, `"2026-2027"` | Mùa tuyển sinh / Năm học trên thông báo nguồn (khớp PM) |
| `provider_name` | `ProviderName` | `string` | Có | `"Quỹ Học bổng VietSeeds"` | Tên đơn vị tài trợ chính thức (khớp PM) |
| `provider_type` | `ProviderType` | `enum` | Có | `university` \| `government_policy` \| `enterprise_foundation` \| `foreign_gov_org` | Phân biệt Trường ĐH, Chính sách Nhà nước, Quỹ/DN, Chính phủ nước ngoài |
| `scope` | `Scope` | `enum` | Có | `domestic_university` \| `domestic_external_fund` \| `study_abroad` | Phân tầng 3 nguồn học bổng cốt lõi |
| `university_scope` | `UniversityScope` | `enum` | Có | `specific_universities` \| `all_domestic` \| `study_abroad` | Phạm vi trường áp dụng (khớp PM) |
| `university_codes` | `ScholarshipUniversities` | `array[string]` | Có | `["BKA"]`, hoặc `[]` nếu `all_domestic`/`study_abroad` | Mã trường Bộ GD&ĐT map sang `Universities.Id` |
| `region` | `Region` | `enum` | Có | `ha_noi_mien_bac` \| `hue_da_nang_mien_trung` \| `tphcm_mien_nam` \| `toan_quoc` \| `quoc_te` | Lọc & gợi ý nhanh theo khu vực học tập |
| `destination_country` | `DestinationCountry` | `string` | Có | `"VN"`, `"JP"`, `"KR"`... | Mã quốc gia ISO-2 |

### Nhóm 2: Đối tượng & Ngành học (7 trường)

| Trường JSON | Cột SQL tương ứng | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `major_scope` | `MajorScope` | `enum` | Có | `all_majors` \| `specific_majors` | Phạm vi ngành áp dụng (khớp PM) |
| `major_codes` | `ScholarshipMajors` | `array[string]` | Có | `["SU_PHAM_TOAN", ...]` hoặc `[]` nếu `all_majors` | Mã ngành chuẩn hóa map sang `Majors.Id` |
| `academic_fields` | `AcademicFields` | `array[enum]` | Có | `ky_thuat_cong_nghe` \| `kinh_te_quan_ly` \| `su_pham_giao_duc` \| `y_duoc_suc_khoe` \| `da_nganh` | Khối ngành tổng quát cho bộ lọc nhanh |
| `target_stage` | `TargetStages` | `array[enum]` | Có | `lop_12` \| `tan_sinh_vien` \| `sinh_vien_dai_hoc` | Giai đoạn học phù hợp để ứng tuyển |
| `education_level` | *(JSON/Array)* | `array[enum]` | Có | `thpt_lop_12` \| `dai_hoc` \| `sau_dai_hoc` \| `trao_doi_ngan_han` | Bậc học được tài trợ (VD: Odon Vallet có cả THPT & ĐH) |
| `scholarship_type` | `ScholarshipType` | `enum` | Có | `dau_vao_tsv` \| `tai_nang` \| `khuyen_khich_ht` \| `vuot_kho` \| `chinh_sach_nha_nuoc` \| `doanh_nghiep_quy` \| `du_hoc` | Phân loại học bổng trên bộ lọc |
| `target_tags` | *(JSON/Array)* | `array[enum]` | Có | `diem_thi_thpt_cao`, `hoan_canh_kho_khan`, `hoc_sinh_quang_tri`, `thu_khoa`... | Thẻ đặc trưng dùng chấm điểm Suggest & hiển thị lý do gợi ý |

### Nhóm 3: Giá trị, Quyền lợi & Bậc thưởng (10 trường)

| Trường JSON | Cột SQL tương ứng | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `value_type` | `ValueType` | `enum` | Có | `tuition_percentage` \| `fixed_amount` \| `monthly_stipend` \| `full_package` \| `range` | Cách tính giá trị học bổng |
| `currency` | `Currency` | `string` | Có | `"VND"`, `"USD"`, `"JPY"` | Tiền tệ gốc trên văn bản nguồn |
| `value_min_vnd` / `value_max_vnd` | `ValueMinVND` / `ValueMaxVND` | `int \| null` | Không | `30000000` / `38000000` | Khoảng quy đổi VNĐ để sắp xếp & lọc theo mức tiền |
| `tuition_coverage_pct` | `TuitionCoveragePct` | `int \| null` | Không | `50`, `70`, `100` | % miễn giảm học phí tối đa (`0`–`100`) |
| `benefits` | `Benefits` | `array[enum]` | Có | `hoc_phi` \| `sinh_hoat_phi` \| `tien_mat` \| `ky_tuc_xa` \| `ve_may_bay` \| `bao_hiem` \| `mentoring_ky_nang` | Quyền lợi tài chính & phi tài chính (`mentoring_ky_nang`) |
| `value_tiers` | `ScholarshipValueTiers` | `array[object]` | Không | `[{"tier_name", "value_text", "condition_text"}]` | Danh sách nhiều bậc thưởng trong 1 chương trình |
| `value_text` | `ValueText` | `string` | Có | Chuỗi tóm tắt ≤ 110 ký tự | Hiển thị gọn trên thẻ Card UI (khớp PM) |
| `duration` | `Duration` | `string` | Có | `"1 học kỳ"`, `"Toàn khóa 4 năm"`, `"Toàn khóa 6 năm"` | Thời hạn thụ hưởng học bổng |
| `quantity` | `Quantity` | `string \| null` | Không | `"Hơn 2.000 suất/năm"` | Số lượng suất công bố |

### Nhóm 4: Điều kiện, Ràng buộc, Đợt nộp & Hướng dẫn Apply (12 trường)

| Trường JSON | Cột SQL tương ứng | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `eligibility_summary` | `EligibilitySummary` | `string` | Có | 2–4 gạch đầu dòng dễ đọc | Tóm tắt điều kiện cho học sinh/phụ huynh |
| `eligibility_criteria` | `ScholarshipEligibility` | `object` | Có | `{min_thpt_score, excludes_priority_bonus, min_hs_gpa_10, min_uni_gpa_4, ielts_min, other_language, hsg_level, requires_financial_need, allowed_provinces, score_note}` | Dữ liệu có cấu trúc cho Bộ lọc nâng cao & Suggest Engine |
| `renewal_condition` | `RenewalCondition` | `string \| null` | Không | `"Duy trì GPA >= 3.2/4.0 hàng năm"` | Điều kiện giữ học bổng qua các kỳ/năm sau |
| `obligation_commitment` | `ObligationCommitment` | `string \| null` | Không | `"Cam kết công tác ngành giáo dục theo NĐ 116"` | Nghĩa vụ phục vụ / bồi hoàn sau tốt nghiệp (`null` nếu không ràng buộc) |
| `required_documents` | *(JSON/Array)* | `array[string]` | Không | `["Tâm thư viết tay", "Bài luận", "Xác nhận hộ nghèo"]` | Hồ sơ cần chuẩn bị |
| `apply_mode` | `ApplyMode` | `enum` | Có | `auto_on_admission` \| `online_form` \| `offline_school_ctsv` \| `separate_exam_dossier` \| `via_embassy_org` | Hình thức ứng tuyển (khớp PM) |
| `application_steps` | `ApplicationSteps` | `array[string] \| string \| null` | Không (`NULL`) | `["Bước 1: ...", "Bước 2: ...", "Bước 3: ..."]` | Hướng dẫn nộp hồ sơ từng bước cho nhóm tự nộp đơn (`NULL` nếu xét tự động) |
| `apply_url` | `ApplyUrl` | `string \| null` | Không (`NULL`) | `"https://ctsv.hust.edu.vn/"` hoặc `null` | Link đi thẳng tới form nộp nếu khác `source_url` (`NULL` thì fallback sang `source_url`) |
| `open_date` / `close_date` | `OpenDate` / `CloseDate` | `string \| null` | Không | `"YYYY-MM-DD"` | Thời gian mở đơn & hạn chót (khớp PM) |
| `rounds` | `ScholarshipRounds` | `array[object]` | Không | `[{"name", "open_date", "close_date"}]` | Danh sách nhiều đợt nộp (chỉ dùng khi có ≥ 2 đợt như VinUni, FPT) |
| `is_recurring` | `IsRecurring` | `boolean` | Có | `true` / `false` | Đánh dấu học bổng duy trì thường niên |

### Nhóm 5: Hiển thị, Tìm kiếm & Xác minh Nguồn (6 trường)

| Trường JSON | Cột SQL tương ứng | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ | Mục đích |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `status` | `Status` | `enum` | Có | `open` \| `upcoming` \| `closed` \| `annual_reference` | Trạng thái thời điểm đợt tuyển |
| `short_description` | `ShortDescription` | `string` | Có | Mô tả ngắn 1–2 câu (≤ 240 ký tự) | Hiển thị tóm tắt trên trang danh sách |
| `detailed_description` | `DetailedDescription` | `string \| null` | Không (`NULL`) | Text/Markdown bối cảnh quỹ, tiêu chí ẩn, lưu ý thực tế | Mở rộng cho trang chi tiết các quỹ/học bổng phức tạp (`NULL` nếu khối cấu trúc đã đủ) |
| `keywords` | *(Search Index)* | `array[string]` | Không | `["vietseeds", "viethope", "vallet", "hust", "bka"]` | Tìm kiếm nhanh theo tên viết tắt, mã trường, tên quỹ |
| `source_url` | `SourceUrl` | `string` | Có | URL `https://...` chính thống | Link thông báo gốc để đối chiếu (khớp PM) |
| `verification` | `Verification` | `enum` | Có | `verified` \| `needs_review` \| `unverified` | Trạng thái xác minh nguồn trên sản phẩm (khớp PM) |
