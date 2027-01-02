# ĐẶC TẢ CƠ SỞ DỮ LIỆU & CẤU TRÚC DỮ LIỆU HỌC BỔNG (DATA DICTIONARY — v1.2)

- **Đơn vị thiết kế:** Team Data (**Gia Khánh** – Lead & **Ngọc Sĩ**) — Ban Dev `[TVTS.27]`
- **Định hướng kiến trúc:** **Kế thừa & đồng bộ 100% sơ đồ Database gốc của PM trên `hocgi.vn`** (tái sử dụng 2 bảng có sẵn `Universities`, `Majors`; giữ trọn khung 4 bảng lõi + bảng đợt nộp `ScholarshipRounds`; bỏ `Slug`, gộp nhật ký QA nội bộ sang Google Sheets và giữ gọn cột `Verification`), đồng thời mở rộng 2 bảng chuyên dụng cho **Bộ lọc nâng cao & Thuật toán Gợi ý 2 tầng** cùng 3 cột tùy chọn `NULL` cho trang chi tiết UX.
- **Phối hợp chốt thiết kế (CN 03/01):** Team Engineer (Lead: **Tiến Trình**) & Team UX / User Experiment (Lead: **Khánh Ly**)
- **Prototype chạy thật (SSMS 20):** [database/scholarships_ssms.sql](../database/scholarships_ssms.sql) (CSDL `SCHOLARSHIPS` — **9 bảng**, **14 trường**, **13 ngành**, **22 học bổng `verified`**, **4 đợt nộp**, **2 báo cáo mẫu**)

---

## 1. Tổng quan Kiến trúc 9 Bảng & Đối chiếu Sơ đồ Gốc của PM

![Lược đồ Database SCHOLARSHIPS v1.2 trên SSMS 20](../database/db_diagram.png)

*Lược đồ quan hệ 9 bảng xuất trực tiếp từ SQL Server Management Studio 20 trên CSDL `SCHOLARSHIPS`.*

### 1.1. Phân chia 3 Khối Bảng & Mức độ Kế thừa Sơ đồ PM

| Khối bảng | Danh sách bảng | Số lượng | Nguồn thiết kế & Vai trò |
| :--- | :--- | :-: | :--- |
| **Khối 1: Danh mục có sẵn trên `hocgi.vn`** | `Universities`, `Majors` | **2 bảng** | **Giữ nguyên từ sơ đồ gốc PM.** Dùng chung khóa chính `Id` với hệ thống `hocgi.vn` hiện tại để không phát sinh dữ liệu trùng lặp. |
| **Khối 2: Học bổng lõi & Vận hành** | `Scholarships`, `ScholarshipUniversities`, `ScholarshipMajors`, `ScholarshipReports`, `ScholarshipRounds` | **5 bảng** | **Khớp 100% sơ đồ gốc PM** (4 bảng chính + 1 bảng nét đứt `ScholarshipRounds` dùng khi học bổng có ≥ 2 đợt nộp). |
| **Khối 3: Mở rộng cho Bộ lọc & Suggest Engine** | `ScholarshipValueTiers`, `ScholarshipEligibility` | **2 bảng** | **Đề xuất mở rộng của Team Data** (có thể giữ tách bảng SQL hoặc gộp thành cột `JSONB` nếu Backend dùng PostgreSQL/MongoDB). |

### 1.2. Quy ước Tinh gọn Dữ liệu Sản phẩm vs Quy trình Nội bộ
- **Thống nhất chuẩn đặt tên khóa:** Toàn bộ 9 bảng sử dụng khóa chính `Id` (trừ 2 bảng nối N–N dùng khóa chính ghép `(ScholarshipId, UniversityId)` và `(ScholarshipId, MajorId)`), khóa ngoại đặt thống nhất là `ScholarshipId`, `UniversityId`, `MajorId`.
- **Bỏ `Slug` khỏi CSDL sản phẩm:** Sử dụng trực tiếp khóa chính `Id` theo đúng thiết kế gốc của PM.
- **Tách nhật ký QA nội bộ khỏi bảng sản phẩm:** Thông tin *ai thu thập, ai kiểm duyệt chéo 4 mắt, ngày duyệt, phân hạng nguồn Cấp 1–3, ghi chú trang PDF* được quản lý tập trung tại **Google Sheets nhập liệu nội bộ** của Team Data (theo [VERIFICATION_CHECKLIST.md](VERIFICATION_CHECKLIST.md)); trên CSDL web chỉ giữ gọn duy nhất cột **`Verification`** (`verified` | `needs_review` | `unverified`).

---

## 2. Đặc tả Chi tiết Từng Bảng & Từng Thuộc tính (Toàn bộ 9 Bảng SQL)

### Bảng 1: `dbo.Universities` — Danh mục Trường Đại học *(Bảng có sẵn trên `hocgi.vn` — 6 cột)*
Lưu thông tin định danh các trường Đại học để liên kết nhiều–nhiều với học bổng và lọc theo khu vực.

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Id` | `INT` | `IDENTITY(1,1)`, `PK`, `NOT NULL` | Khóa chính tự tăng (khớp khóa `Id` trên sơ đồ PM và DB `hocgi.vn`). |
| 2 | `Code` | `VARCHAR(10)` | `UNIQUE`, `NOT NULL` | Mã tuyển sinh Bộ GD&ĐT của trường (VD: `BKA`, `DDK`, `DHK`, `FPT`, `VIN`) dùng để đối chiếu nhanh khi import. |
| 3 | `Name` | `NVARCHAR(200)` | `NOT NULL` | Tên đầy đủ chính thức của trường Đại học (VD: *Đại học Bách khoa Hà Nội (HUST)*). |
| 4 | `Region` | `VARCHAR(40)` | `NOT NULL` | Khu vực địa lý: `ha_noi_mien_bac` \| `hue_da_nang_mien_trung` \| `tphcm_mien_nam` \| `toan_quoc`. |
| 5 | `InstitutionType` | `VARCHAR(20)` | `NOT NULL` | Loại hình đào tạo: `cong_lap` (Công lập) \| `tu_thuc` (Tư thục). |
| 6 | `WebsiteUrl` | `NVARCHAR(300)` | `NULL` | Địa chỉ cổng thông tin chính thức (`.edu.vn`) của trường. |

---

### Bảng 2: `dbo.Majors` — Danh mục Ngành học *(Bảng có sẵn trên `hocgi.vn` — 4 cột)*
Lưu danh mục ngành đào tạo chuẩn hóa để gắn học bổng chỉ áp dụng cho nhóm ngành hẹp (đặc biệt là Sư phạm Nghị định 116 và Y khoa chuyên ngành đặc thù).

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Id` | `INT` | `IDENTITY(1,1)`, `PK`, `NOT NULL` | Khóa chính tự tăng (khớp khóa `Id` trên sơ đồ PM và DB `hocgi.vn`). |
| 2 | `Code` | `VARCHAR(30)` | `UNIQUE`, `NOT NULL` | Mã ngành chuẩn hóa nội bộ (VD: `CNTT`, `SU_PHAM_TOAN`, `Y_KHOA`, `Y_DAC_THU`). |
| 3 | `Name` | `NVARCHAR(200)` | `NOT NULL` | Tên ngành học hiển thị cho người dùng (VD: *Sư phạm Toán học (Ngành đào tạo giáo viên)*). |
| 4 | `FieldGroup` | `VARCHAR(40)` | `NOT NULL` | Nhóm khối ngành tổng quát: `ky_thuat_cong_nghe` \| `kinh_te_quan_ly` \| `su_pham_giao_duc` \| `y_duoc_suc_khoe`. |

---

### Bảng 3: `dbo.Scholarships` — Bảng lõi Thông tin Học bổng *(32 cột = 12 cột lõi PM + 20 cột mở rộng)*
Bảng trung tâm lưu thông tin định danh, phạm vi, giá trị, thời hạn, ràng buộc, mô tả chi tiết, hướng dẫn ứng tuyển và trạng thái xác minh của mỗi học bổng.

#### Nhóm A — 12 Cột Lõi Khớp Trực tiếp Sơ đồ Gốc của PM *(đặt đầu bảng)*

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Id` | `INT` | `IDENTITY(1,1)`, `PK`, `NOT NULL` | Khóa chính định danh duy nhất của học bổng (khớp PM, bỏ `Slug`). |
| 2 | `Name` | `NVARCHAR(200)` | `NOT NULL` | Tên chuẩn hóa của chương trình học bổng (giới hạn hiển thị UI ≤ 140 ký tự). |
| 3 | `Season` | `VARCHAR(20)` | `NOT NULL` | Mùa tuyển sinh / Năm học ghi nhận trên thông báo nguồn (VD: `2025-2026`, `2026-2027`). |
| 4 | `ProviderName` | `NVARCHAR(250)` | `NOT NULL` | Tên chính thức của đơn vị cấp/tài trợ (Trường ĐH, Ngân sách Nhà nước, Quỹ độc lập, Chính phủ nước ngoài). |
| 5 | `UniversityScope` | `VARCHAR(30)` | `NOT NULL` | Phạm vi áp dụng theo trường: `specific_universities` (gắn bảng `ScholarshipUniversities`) \| `all_domestic` (7 Quỹ mở toàn quốc) \| `study_abroad` (du học nước ngoài). |
| 6 | `MajorScope` | `VARCHAR(30)` | `NOT NULL` | Phạm vi áp dụng theo ngành: `all_majors` (mọi ngành) \| `specific_majors` (chỉ áp dụng các ngành nối trong bảng `ScholarshipMajors`). |
| 7 | `ValueText` | `NVARCHAR(160)` | `NOT NULL` | Chuỗi tóm tắt giá trị ngắn gọn hiển thị trực tiếp trên thẻ Card UI (chuẩn ≤ 110 ký tự). |
| 8 | `ApplyMode` | `VARCHAR(40)` | `NOT NULL` | Hình thức nộp hồ sơ: `auto_on_admission` (xét tự động khi nhập học) \| `online_form` \| `offline_school_ctsv` \| `separate_exam_dossier` (thi/hồ sơ riêng) \| `via_embassy_org` (qua Đại sứ quán/Bộ GD&ĐT). |
| 9 | `OpenDate` | `DATE` | `NULL` | Ngày mở cổng nhận hồ sơ chính (`YYYY-MM-DD`; để `NULL` nếu xét tự động hoặc chưa công bố đợt mới). |
| 10 | `CloseDate` | `DATE` | `NULL` | Hạn chót nộp hồ sơ chính (`YYYY-MM-DD`); dùng lọc học bổng sắp hết hạn và sắp xếp ưu tiên. |
| 11 | `SourceUrl` | `NVARCHAR(500)` | `NOT NULL` | Đường dẫn nguồn chính thống Cấp 1–3 (`https://...`) để người dùng đối chiếu trực tiếp. |
| 12 | `Verification` | `VARCHAR(30)` | `NOT NULL`, `DEFAULT 'verified'` | Trạng thái xác minh nguồn trên sản phẩm: `verified` (đã duyệt chéo 2 cổng) \| `needs_review` (cần rà lại) \| `unverified` (chưa xác minh). |

#### Nhóm B — 20 Cột Mở rộng Thiết yếu cho Bộ lọc, Suggest Engine & Trang Chi tiết UX

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 13 | `Scope` | `VARCHAR(40)` | `NOT NULL` | Phân tầng 3 nguồn cốt lõi: `domestic_university` \| `domestic_external_fund` \| `study_abroad`. |
| 14 | `ProviderType` | `VARCHAR(40)` | `NOT NULL` | Loại hình đơn vị cấp: `university` \| `government_policy` \| `enterprise_foundation` \| `foreign_gov_org`. |
| 15 | `Region` | `VARCHAR(40)` | `NOT NULL` | Khu vực học tập: `ha_noi_mien_bac` \| `hue_da_nang_mien_trung` \| `tphcm_mien_nam` \| `toan_quoc` \| `quoc_te`. |
| 16 | `DestinationCountry` | `CHAR(2)` | `NOT NULL`, `DEFAULT 'VN'` | Mã quốc gia theo chuẩn ISO-2 (`VN`, `JP`, `KR`, `AU`...). |
| 17 | `ScholarshipType` | `VARCHAR(40)` | `NOT NULL` | Phân loại học bổng trên bộ lọc: `dau_vao_tsv` \| `tai_nang` \| `khuyen_khich_ht` \| `vuot_kho` \| `chinh_sach_nha_nuoc` \| `doanh_nghiep_quy` \| `du_hoc`. |
| 18 | `ValueType` | `VARCHAR(40)` | `NOT NULL` | Cách tính giá trị: `tuition_percentage` \| `fixed_amount` \| `monthly_stipend` \| `full_package` \| `range`. |
| 19 | `Currency` | `VARCHAR(10)` | `NOT NULL`, `DEFAULT 'VND'` | Đơn vị tiền tệ gốc trên thông báo (`VND`, `USD`, `JPY`...). |
| 20 | `ValueMinVND` | `BIGINT` | `NULL` | Giá trị tối thiểu ước tính quy đổi sang VNĐ để lọc theo khoảng tiền và sắp xếp đồng nhất. |
| 21 | `ValueMaxVND` | `BIGINT` | `NULL` | Giá trị tối đa ước tính quy đổi sang VNĐ (`ValueMinVND <= ValueMaxVND`). |
| 22 | `TuitionCoveragePct` | `TINYINT` | `NULL`, `CHECK (0..100)` | Tỷ lệ phần trăm miễn giảm học phí tối đa (`0` đến `100`). |
| 23 | `Duration` | `NVARCHAR(120)` | `NOT NULL` | Thời hạn thụ hưởng (phân biệt rạch ròi `1 học kỳ`, `1 năm học`, `Toàn khóa 4–6 năm`). |
| 24 | `Quantity` | `NVARCHAR(160)` | `NULL` | Quy mô số suất học bổng công bố hàng năm (VD: *Hơn 2.000 suất/năm*). |
| 25 | `RenewalCondition` | `NVARCHAR(500)` | `NULL` | **Tầng điều kiện 2:** Điều kiện duy trì học bổng các kỳ/năm sau (GPA tích lũy, điểm rèn luyện, tham gia Mentoring). |
| 26 | `ObligationCommitment` | `NVARCHAR(500)` | `NULL` | **Tầng điều kiện 3:** Nghĩa vụ phục vụ hoặc bồi hoàn kinh phí sau tốt nghiệp (bắt buộc ghi rõ với **Nghị định 116 Sư phạm** để UX hiển thị cảnh báo). |
| 27 | `IsRecurring` | `BIT` | `NOT NULL`, `DEFAULT 1` | Đánh dấu chương trình duy trì thường niên hàng năm (`1` = Thường niên \| `0` = Một lần). |
| 28 | `Status` | `VARCHAR(30)` | `NOT NULL` | Trạng thái thời điểm nhận hồ sơ: `open` \| `upcoming` \| `closed` \| `annual_reference` (*tham khảo chu kỳ năm gần nhất khi chưa mở đợt mới*). |
| 29 | `ShortDescription` | `NVARCHAR(400)` | `NOT NULL` | Mô tả tóm tắt 1–2 câu hiển thị trên trang danh sách (chuẩn ≤ 240 ký tự). |
| 30 | `DetailedDescription` | `NVARCHAR(MAX)` | `NULL` | **[Tùy chọn UX]** Mô tả sâu dạng Text/Markdown về bối cảnh quỹ, tiêu chí ẩn hoặc lưu ý thực tế; để `NULL` nếu các khối cấu trúc đã đủ rõ. |
| 31 | `ApplicationSteps` | `NVARCHAR(MAX)` | `NULL` | **[Tùy chọn UX]** Hướng dẫn ứng tuyển từng bước (`Bước 1 → Bước 2 → Bước 3`) cho nhóm tự nộp đơn; để `NULL` với nhóm xét tự động (`auto_on_admission`). |
| 32 | `ApplyUrl` | `NVARCHAR(500)` | `NULL` | **[Tùy chọn UX]** Link trực tiếp tới cổng/form nộp hồ sơ nếu khác `SourceUrl`; khi `NULL`, giao diện tự động fallback dùng `SourceUrl`. |

---

### Bảng 4: `dbo.ScholarshipUniversities` — Bảng nối Học bổng & Trường ĐH *(Khớp PM — 2 cột)*
Phân rã quan hệ Nhiều–Nhiều (N–N) giữa `Scholarships` và `Universities` khi `UniversityScope = 'specific_universities'`.

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `ScholarshipId` | `INT` | `PK`, `FK → Scholarships(Id)`, `ON DELETE CASCADE` | Mã học bổng. |
| 2 | `UniversityId` | `INT` | `PK`, `FK → Universities(Id)` | Mã trường ĐH áp dụng. Khóa chính ghép `(ScholarshipId, UniversityId)` đảm bảo không trùng cặp. |

---

### Bảng 5: `dbo.ScholarshipMajors` — Bảng nối Học bổng & Ngành học *(Khớp PM — 2 cột)*
Phân rã quan hệ Nhiều–Nhiều (N–N) giữa `Scholarships` và `Majors` khi `MajorScope = 'specific_majors'`.

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `ScholarshipId` | `INT` | `PK`, `FK → Scholarships(Id)`, `ON DELETE CASCADE` | Mã học bổng. |
| 2 | `MajorId` | `INT` | `PK`, `FK → Majors(Id)` | Mã ngành học được hưởng học bổng. Khóa chính ghép `(ScholarshipId, MajorId)` chống trùng lặp. |

---

### Bảng 6: `dbo.ScholarshipReports` — Báo cáo Thông tin Sai từ Người dùng *(Khớp PM — 5 cột)*
Tiếp nhận phản hồi của học sinh, phụ huynh hoặc tư vấn viên khi phát hiện link chết, hết hạn hoặc sai số liệu trên `hocgi.vn`.

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Id` | `INT` | `IDENTITY(1,1)`, `PK`, `NOT NULL` | Khóa chính tự tăng của lượt báo cáo lỗi. |
| 2 | `ScholarshipId` | `INT` | `FK → Scholarships(Id)`, `ON DELETE CASCADE` | Học bổng được người dùng báo lỗi. |
| 3 | `Reason` | `VARCHAR(60)` | `NOT NULL` | Mã lý do báo lỗi: `broken_link` \| `wrong_value` \| `expired_deadline` \| `new_season_notice` \| `wrong_condition` \| `other`. |
| 4 | `Message` | `NVARCHAR(1000)` | `NULL` | Mô tả chi tiết do người dùng nhập thêm (tùy chọn). |
| 5 | `CreatedAt` | `DATETIME2` | `NOT NULL`, `DEFAULT SYSUTCDATETIME()` | Thời điểm ghi nhận báo cáo (UTC) phục vụ Team Data/Admin sắp xếp xử lý. |

---

### Bảng 7: `dbo.ScholarshipRounds` — Các Đợt nộp Hồ sơ *(Bảng mở rộng theo sơ đồ PM — 5 cột)*
Chỉ tạo bản ghi cho các học bổng có **từ 2 đợt nộp trở lên trong cùng một mùa** (VD: VinUni có *Đợt Xét tuyển Sớm* & *Đợt Chính thức*; ĐH FPT có *Đợt Xét hồ sơ tài năng* & *Đợt Kỳ thi học bổng*).

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Id` | `INT` | `IDENTITY(1,1)`, `PK`, `NOT NULL` | Khóa chính tự tăng của đợt nộp. |
| 2 | `ScholarshipId` | `INT` | `FK → Scholarships(Id)`, `ON DELETE CASCADE` | Học bổng chứa nhiều đợt nộp. |
| 3 | `Name` | `NVARCHAR(150)` | `NOT NULL` | Tên đợt nộp (VD: *Đợt Xét tuyển Sớm (Early Admission)*). |
| 4 | `OpenDate` | `DATE` | `NULL` | Ngày mở đơn của riêng đợt này (`YYYY-MM-DD`). |
| 5 | `CloseDate` | `DATE` | `NULL` | Hạn chót của riêng đợt này (`YYYY-MM-DD`). |

---

### Bảng 8: `dbo.ScholarshipValueTiers` — Chi tiết Nhiều Bậc Mức thưởng *(Mở rộng Team Data — 6 cột)*
Giải quyết bài toán thực tế một chương trình có nhiều mức thưởng kèm điều kiện khác nhau (VD: UEH có 3 bậc `150% / 100% / 50%`; ĐH FPT có `100% / 70% / 50%`; Odon Vallet tách mức `THPT` & `SV ĐH`).

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Id` | `INT` | `IDENTITY(1,1)`, `PK`, `NOT NULL` | Khóa chính tự tăng của bậc thưởng. |
| 2 | `ScholarshipId` | `INT` | `FK → Scholarships(Id)`, `ON DELETE CASCADE` | Học bổng sở hữu bậc thưởng này. |
| 3 | `TierOrder` | `TINYINT` | `NOT NULL` | Thứ tự hiển thị từ mức cao xuống thấp (`1`, `2`, `3`...). |
| 4 | `TierName` | `NVARCHAR(180)` | `NOT NULL` | Tên bậc thưởng (VD: *Học bổng Xuất sắc*, *Toàn phần*, *Bán phần*). |
| 5 | `ValueText` | `NVARCHAR(250)` | `NOT NULL` | Giá trị cụ thể của bậc thưởng đó (VD: *150% mức học phí học kỳ đầu*). |
| 6 | `ConditionText` | `NVARCHAR(400)` | `NOT NULL` | Điều kiện riêng để đạt được bậc thưởng này. |

---

### Bảng 9: `dbo.ScholarshipEligibility` — Điều kiện Lọc Có cấu trúc *(Mở rộng Team Data — 13 cột)*
Tách toàn bộ tiêu chí xét duyệt đầu vào sang bảng 1–1 chuyên biệt để **Bộ lọc nâng cao** và **Thuật toán Gợi ý 2 tầng** truy vấn nhanh, không làm bảng `Scholarships` bị loãng cột `NULL`.

| STT | Tên cột | Kiểu SQL Server | Ràng buộc | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Id` | `INT` | `IDENTITY(1,1)`, `PK`, `NOT NULL` | Khóa chính tự tăng. |
| 2 | `ScholarshipId` | `INT` | `UNIQUE`, `FK → Scholarships(Id)`, `ON DELETE CASCADE` | Khóa ngoại duy nhất tạo quan hệ **1–1** nghiêm ngặt với `Scholarships`. |
| 3 | `MinThptScore` | `DECIMAL(4,2)` | `NULL` | Ngưỡng tổng điểm 3 môn thi tốt nghiệp THPT tối thiểu thang 30 (VD: `25.00`, `27.00`). |
| 4 | `ExcludesPriorityBonus` | `BIT` | `NOT NULL`, `DEFAULT 0` | Cờ **không cộng điểm ưu tiên khu vực/đối tượng** (`1` = Xét điểm thi thuần, VD: HCE, UEH, DUT). |
| 5 | `MinHsGpa10` | `DECIMAL(4,2)` | `NULL` | Ngưỡng điểm trung bình học bạ THPT tối thiểu thang 10 (VD: `7.50`, `8.50`). |
| 6 | `MinUniGpa4` | `DECIMAL(3,2)` | `NULL` | Ngưỡng GPA đại học tối thiểu thang 4.0 cho sinh viên đang học (VD: `2.50`, `3.20`). |
| 7 | `IeltsMin` | `DECIMAL(3,1)` | `NULL` | Ngưỡng chứng chỉ tiếng Anh IELTS tối thiểu (VD: `6.5` ở VinUni). |
| 8 | `RequiresFinancialNeed` | `BIT` | `NOT NULL`, `DEFAULT 0` | Cờ bắt buộc thuộc hộ nghèo / cận nghèo / hoàn cảnh khó khăn (`1` = Bắt buộc). |
| 9 | `AllowedProvinces` | `NVARCHAR(300)` | `NULL` | Danh sách tỉnh/thành giới hạn được nộp (`quang_tri`, `ALL` hoặc `NULL` nếu toàn quốc). |
| 10 | `TargetStages` | `NVARCHAR(200)` | `NOT NULL` | Giai đoạn học phù hợp (`lop_12`, `tan_sinh_vien`, `sinh_vien_dai_hoc`). |
| 11 | `AcademicFields` | `NVARCHAR(300)` | `NOT NULL` | Nhóm khối ngành áp dụng (`ky_thuat_cong_nghe`, `kinh_te_quan_ly`, `su_pham_giao_duc`, `y_duoc_suc_khoe`, `da_nganh`). |
| 12 | `Benefits` | `NVARCHAR(300)` | `NOT NULL` | Các nhóm quyền lợi đi kèm (`hoc_phi`, `sinh_hoat_phi`, `tien_mat`, `ky_tuc_xa`, `ve_may_bay`, `mentoring_ky_nang`). |
| 13 | `EligibilitySummary` | `NVARCHAR(1000)` | `NOT NULL` | Bản tóm tắt điều kiện 2–4 gạch đầu dòng dễ đọc hiển thị trực tiếp cho học sinh & phụ huynh. |

---

## 3. Đặc tả Chi tiết Từng Mối quan hệ (8 Quan hệ Khóa ngoại) & Chiến lược Index

```mermaid
erDiagram
    Universities ||--o{ ScholarshipUniversities : "1-N (UniversityId)"
    Scholarships ||--o{ ScholarshipUniversities : "1-N (ScholarshipId)"
    Majors ||--o{ ScholarshipMajors : "1-N (MajorId)"
    Scholarships ||--o{ ScholarshipMajors : "1-N (ScholarshipId)"
    Scholarships ||--o{ ScholarshipReports : "1-N (bao loi)"
    Scholarships ||--o{ ScholarshipRounds : "1-N (nhieu dot)"
    Scholarships ||--o{ ScholarshipValueTiers : "1-N (nhieu bac)"
    Scholarships ||--|| ScholarshipEligibility : "1-1 (dieu kien)"
```

### 3.1. Bảng Tổng hợp Toàn bộ 8 Mối quan hệ & Quy tắc Ràng buộc

| STT | Bảng Cha (Bên 1) | Bảng Con (Bên N / Bên 1) | Loại quan hệ | Cột liên kết (`PK → FK`) | Hành vi khi Xóa | Ý nghĩa nghiệp vụ & Cách dùng thực tế |
| :-: | :--- | :--- | :---: | :--- | :--- | :--- |
| **1** | `Scholarships` | `ScholarshipUniversities` | **1 – N** *(tạo N–N với `Universities`)* | `Scholarships.Id → ScholarshipUniversities.ScholarshipId` | `ON DELETE CASCADE` | Khi xóa một học bổng, tự động xóa các dòng liên kết trường của học bổng đó. |
| **2** | `Universities` | `ScholarshipUniversities` | **1 – N** *(tạo N–N với `Scholarships`)* | `Universities.Id → ScholarshipUniversities.UniversityId` | `NO ACTION` | Bảo vệ dữ liệu danh mục gốc `Universities` của `hocgi.vn`, không cho xóa nhầm trường đang gắn học bổng. |
| **3** | `Scholarships` | `ScholarshipMajors` | **1 – N** *(tạo N–N với `Majors`)* | `Scholarships.Id → ScholarshipMajors.ScholarshipId` | `ON DELETE CASCADE` | Xóa sạch liên kết ngành khi xóa học bổng; chỉ có dữ liệu khi `MajorScope = 'specific_majors'`. |
| **4** | `Majors` | `ScholarshipMajors` | **1 – N** *(tạo N–N với `Scholarships`)* | `Majors.Id → ScholarshipMajors.MajorId` | `NO ACTION` | Bảo vệ bảng danh mục gốc `Majors` của `hocgi.vn`. |
| **5** | `Scholarships` | `ScholarshipReports` | **1 – N** | `Scholarships.Id → ScholarshipReports.ScholarshipId` | `ON DELETE CASCADE` | Một học bổng có thể nhận 0 hoặc nhiều báo cáo lỗi từ người dùng theo thời gian. |
| **6** | `Scholarships` | `ScholarshipRounds` | **1 – N** *(tùy chọn)* | `Scholarships.Id → ScholarshipRounds.ScholarshipId` | `ON DELETE CASCADE` | Một học bổng có thể có 0 dòng (chỉ 1 đợt, dùng `OpenDate`/`CloseDate` ở bảng chính) hoặc N dòng (≥ 2 đợt như VinUni, FPT). |
| **7** | `Scholarships` | `ScholarshipValueTiers` | **1 – N** | `Scholarships.Id → ScholarshipValueTiers.ScholarshipId` | `ON DELETE CASCADE` | Một học bổng có 1 hoặc nhiều bậc giá trị sắp xếp theo `TierOrder`. |
| **8** | `Scholarships` | `ScholarshipEligibility` | **1 – 1** | `Scholarships.Id → ScholarshipEligibility.ScholarshipId` (`UNIQUE`) | `ON DELETE CASCADE` | Mỗi học bổng gắn đúng 1 bản ghi điều kiện lọc có cấu trúc; ràng buộc `UNIQUE` ngăn sinh trùng bản ghi. |

### 3.2. Ma trận Phối hợp `UniversityScope` & `MajorScope` trong 4 Tình huống Thực tế

| Tình huống thực tế | `UniversityScope` | Số dòng `ScholarshipUniversities` | `MajorScope` | Số dòng `ScholarshipMajors` | Ví dụ trong 22 mẫu |
| :--- | :--- | :---: | :--- | :---: | :--- |
| **Học bổng nội bộ trường, chỉ 1 nhóm ngành** | `specific_universities` | `1` dòng | `specific_majors` | `N` dòng ngành | HNUE / DHS (NĐ 116 chỉ ngành Sư phạm), HMU (Y đặc thù), HUST, DUT, HCE |
| **Học bổng nội bộ trường, mở mọi ngành** | `specific_universities` | `1` dòng | `all_majors` | `0` dòng | UEH, HCMUE, ĐH FPT, VinUni |
| **7 Quỹ tổ chức độc lập toàn quốc** | `all_domestic` | `0` dòng | `all_majors` | `0` dòng | VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức, Nâng bước thủ khoa, Lawrence S. Ting |
| **Học bổng Du học Chính phủ** | `study_abroad` | `0` dòng | `all_majors` *(hoặc `specific_majors`)* | `0` *(hoặc N)* | MEXT Nhật Bản (`DestinationCountry = 'JP'`) |

### 3.3. Chiến lược Đánh Index Tối ưu Truy vấn
- **4 B-Tree Index (đã cài sẵn trong `scholarships_ssms.sql`):**
  1. `IX_Scholarships_ScopeRegionStatus` trên `(Scope, Region, Status)` — tối ưu bộ lọc trang danh sách chính.
  2. `IX_Scholarships_UniMajorScope` trên `(UniversityScope, MajorScope)` — tăng tốc truy vấn gộp học bổng trường cụ thể + 7 quỹ toàn quốc.
  3. `IX_Scholarships_ValueRange` trên `(ValueMinVND, ValueMaxVND)` — lọc nhanh theo khoảng tiền & sắp xếp giá trị giảm dần.
  4. `IX_Scholarships_CloseDate` trên `(CloseDate)` — lọc học bổng sắp hết hạn nộp.
- **GIN Index (khuyến nghị nếu Team Engineer triển khai PostgreSQL `JSONB`/Array):** đánh trên `target_stage[]`, `academic_fields[]`, `eligibility_criteria`.

---

## 4. Ánh xạ Chuẩn Giao tiếp JSON (Data Schema v1.2 — 45 Trường / 5 Nhóm)

Dùng cho bộ dữ liệu mẫu [scholarships_sample_v1.json](../data/samples/scholarships_sample_v1.json) và file kiểm tra cấu trúc [scholarship_schema_v1.json](../schemas/scholarship_schema_v1.json) để Team Engineer import/seed thẳng vào CSDL.

### Nhóm 1: Định danh, Đơn vị cấp & Phạm vi Trường (10 trường)

| Trường JSON | Ánh xạ SQL | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ |
| :--- | :--- | :--- | :---: | :--- |
| `id` | `Scholarships.Id` | `int` | Có | `1` .. `22` |
| `name` | `Scholarships.Name` | `string` | Có | Tên học bổng ≤ 140 ký tự |
| `season` | `Scholarships.Season` | `string` | Có | `"2025-2026"`, `"2026-2027"` |
| `provider_name` | `Scholarships.ProviderName` | `string` | Có | `"Quỹ Học bổng VietSeeds"` |
| `provider_type` | `Scholarships.ProviderType` | `enum` | Có | `university` \| `government_policy` \| `enterprise_foundation` \| `foreign_gov_org` |
| `scope` | `Scholarships.Scope` | `enum` | Có | `domestic_university` \| `domestic_external_fund` \| `study_abroad` |
| `university_scope` | `Scholarships.UniversityScope` | `enum` | Có | `specific_universities` \| `all_domestic` \| `study_abroad` |
| `university_codes` | `ScholarshipUniversities` | `array[string]` | Có | `["BKA"]`, hoặc `[]` nếu `all_domestic` / `study_abroad` |
| `region` | `Scholarships.Region` | `enum` | Có | `ha_noi_mien_bac` \| `hue_da_nang_mien_trung` \| `tphcm_mien_nam` \| `toan_quoc` \| `quoc_te` |
| `destination_country` | `Scholarships.DestinationCountry` | `string` | Có | `"VN"`, `"JP"`, `"KR"`... |

### Nhóm 2: Đối tượng & Ngành học (7 trường)

| Trường JSON | Ánh xạ SQL | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ |
| :--- | :--- | :--- | :---: | :--- |
| `major_scope` | `Scholarships.MajorScope` | `enum` | Có | `all_majors` \| `specific_majors` |
| `major_codes` | `ScholarshipMajors` | `array[string]` | Có | `["SU_PHAM_TOAN", ...]` hoặc `[]` nếu `all_majors` |
| `academic_fields` | `ScholarshipEligibility.AcademicFields` | `array[enum]` | Có | `ky_thuat_cong_nghe` \| `kinh_te_quan_ly` \| `su_pham_giao_duc` \| `y_duoc_suc_khoe` \| `da_nganh` |
| `target_stage` | `ScholarshipEligibility.TargetStages` | `array[enum]` | Có | `lop_12` \| `tan_sinh_vien` \| `sinh_vien_dai_hoc` |
| `education_level` | *(JSON/Array)* | `array[enum]` | Có | `thpt_lop_12` \| `dai_hoc` \| `sau_dai_hoc` \| `trao_doi_ngan_han` |
| `scholarship_type` | `Scholarships.ScholarshipType` | `enum` | Có | `dau_vao_tsv` \| `tai_nang` \| `khuyen_khich_ht` \| `vuot_kho` \| `chinh_sach_nha_nuoc` \| `doanh_nghiep_quy` \| `du_hoc` |
| `target_tags` | *(JSON/Suggest Tags)* | `array[enum]` | Có | `diem_thi_thpt_cao`, `hoan_canh_kho_khan`, `hoc_sinh_quang_tri`, `thu_khoa`... |

### Nhóm 3: Giá trị, Quyền lợi & Bậc thưởng (10 trường)

| Trường JSON | Ánh xạ SQL | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ |
| :--- | :--- | :--- | :---: | :--- |
| `value_type` | `Scholarships.ValueType` | `enum` | Có | `tuition_percentage` \| `fixed_amount` \| `monthly_stipend` \| `full_package` \| `range` |
| `currency` | `Scholarships.Currency` | `string` | Có | `"VND"`, `"USD"`, `"JPY"` |
| `value_min_vnd` / `value_max_vnd` | `ValueMinVND` / `ValueMaxVND` | `int \| null` | Không | `30000000` / `38000000` |
| `tuition_coverage_pct` | `Scholarships.TuitionCoveragePct` | `int \| null` | Không | `50`, `70`, `100` |
| `benefits` | `ScholarshipEligibility.Benefits` | `array[enum]` | Có | `hoc_phi` \| `sinh_hoat_phi` \| `tien_mat` \| `ky_tuc_xa` \| `ve_may_bay` \| `bao_hiem` \| `mentoring_ky_nang` |
| `value_tiers` | `ScholarshipValueTiers` | `array[object]` | Không | `[{"tier_name", "value_text", "condition_text"}]` |
| `value_text` | `Scholarships.ValueText` | `string` | Có | Chuỗi tóm tắt ≤ 110 ký tự |
| `duration` | `Scholarships.Duration` | `string` | Có | `"1 học kỳ"`, `"Toàn khóa 4 năm"`, `"Toàn khóa 6 năm"` |
| `quantity` | `Scholarships.Quantity` | `string \| null` | Không | `"Hơn 2.000 suất/năm"` |

### Nhóm 4: Điều kiện, Ràng buộc, Đợt nộp & Hướng dẫn Apply (12 trường)

| Trường JSON | Ánh xạ SQL | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ |
| :--- | :--- | :--- | :---: | :--- |
| `eligibility_summary` | `ScholarshipEligibility.EligibilitySummary` | `string` | Có | 2–4 gạch đầu dòng dễ đọc |
| `eligibility_criteria` | `ScholarshipEligibility` | `object` | Có | `{min_thpt_score, excludes_priority_bonus, min_hs_gpa_10, min_uni_gpa_4, ielts_min, other_language, hsg_level, requires_financial_need, allowed_provinces, score_note}` |
| `renewal_condition` | `Scholarships.RenewalCondition` | `string \| null` | Không | `"Duy trì GPA >= 3.2/4.0 hàng năm"` |
| `obligation_commitment` | `Scholarships.ObligationCommitment` | `string \| null` | Không | `"Cam kết công tác ngành giáo dục theo NĐ 116"` |
| `required_documents` | *(JSON/Array)* | `array[string]` | Không | `["Tâm thư viết tay", "Bài luận", "Xác nhận hộ nghèo"]` |
| `apply_mode` | `Scholarships.ApplyMode` | `enum` | Có | `auto_on_admission` \| `online_form` \| `offline_school_ctsv` \| `separate_exam_dossier` \| `via_embassy_org` |
| `application_steps` | `Scholarships.ApplicationSteps` | `array[string] \| string \| null` | Không (`NULL`) | `["Bước 1: ...", "Bước 2: ...", "Bước 3: ..."]` |
| `apply_url` | `Scholarships.ApplyUrl` | `string \| null` | Không (`NULL`) | `"https://ctsv.hust.edu.vn/"` hoặc `null` |
| `open_date` / `close_date` | `OpenDate` / `CloseDate` | `string \| null` | Không | `"YYYY-MM-DD"` |
| `rounds` | `ScholarshipRounds` | `array[object]` | Không | `[{"name", "open_date", "close_date"}]` |
| `is_recurring` | `Scholarships.IsRecurring` | `boolean` | Có | `true` / `false` |

### Nhóm 5: Hiển thị, Tìm kiếm & Xác minh Nguồn (6 trường)

| Trường JSON | Ánh xạ SQL | Kiểu | Bắt buộc | Giá trị chuẩn / Ví dụ |
| :--- | :--- | :--- | :---: | :--- |
| `status` | `Scholarships.Status` | `enum` | Có | `open` \| `upcoming` \| `closed` \| `annual_reference` |
| `short_description` | `Scholarships.ShortDescription` | `string` | Có | Mô tả ngắn 1–2 câu ≤ 240 ký tự |
| `detailed_description` | `Scholarships.DetailedDescription` | `string \| null` | Không (`NULL`) | Text/Markdown bối cảnh quỹ, tiêu chí ẩn, lưu ý thực tế |
| `keywords` | *(Search Index)* | `array[string]` | Không | `["vietseeds", "viethope", "vallet", "hust", "bka"]` |
| `source_url` | `Scholarships.SourceUrl` | `string` | Có | URL `https://...` thông báo gốc |
| `verification` | `Scholarships.Verification` | `enum` | Có | `verified` \| `needs_review` \| `unverified` |
