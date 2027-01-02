-- ============================================================================
-- PROTOTYPE CSDL HỌC BỔNG HOCGI.VN — DATABASE: SCHOLARSHIPS (SQL SERVER / SSMS 20)
-- Phiên bản Schema: v1.2 — ĐỒNG BỘ SÁT SƠ ĐỒ GỐC CỦA PM + MỞ RỘNG SUGGEST ENGINE
-- Kiến trúc 9 bảng chuẩn hóa:
--   • 2 Bảng có sẵn của hocgi.vn : Universities, Majors
--   • 4 Bảng học bổng lõi (PM)   : Scholarships, ScholarshipUniversities, ScholarshipMajors, ScholarshipReports
--   • 1 Bảng mở rộng đợt nộp (PM): ScholarshipRounds (dùng khi học bổng có >= 2 đợt nộp)
--   • 2 Bảng mở rộng (Team Data) : ScholarshipValueTiers, ScholarshipEligibility (phục vụ Filter & Suggest)
--
-- Đề xuất bởi: Team Data (Gia Khánh – Lead & Ngọc Sĩ)
-- Phối hợp chốt DB: Team Engineer (Lead: Tiến Trình) & Team UX (Lead: Khánh Ly)
--
-- HƯỚNG DẪN CHẠY NHANH TRÊN SSMS 20:
--   1. Mở file này trong SSMS 20 (File -> Open -> File... -> scholarships_ssms.sql).
--   2. Nhấn F5 (Execute) để tạo/cập nhật CSDL SCHOLARSHIPS, 9 bảng chuẩn hóa & nạp 22 mẫu.
--   3. Mở Object Explorer -> Databases -> SCHOLARSHIPS -> Database Diagrams
--      -> chuột phải New Database Diagram -> Chọn cả 9 bảng -> Add để xuất Lược đồ ERD v1.2.
-- ============================================================================

USE master;
GO

IF DB_ID(N'SCHOLARSHIPS') IS NULL
BEGIN
    CREATE DATABASE SCHOLARSHIPS;
END
GO

USE SCHOLARSHIPS;
GO

-- Dọn bảng cũ theo đúng thứ tự ràng buộc khóa ngoại (an toàn khi chạy lại nhiều lần)
IF OBJECT_ID(N'dbo.ScholarshipValueTiers', N'U')   IS NOT NULL DROP TABLE dbo.ScholarshipValueTiers;
IF OBJECT_ID(N'dbo.ScholarshipEligibility', N'U')  IS NOT NULL DROP TABLE dbo.ScholarshipEligibility;
IF OBJECT_ID(N'dbo.ScholarshipRounds', N'U')       IS NOT NULL DROP TABLE dbo.ScholarshipRounds;
IF OBJECT_ID(N'dbo.ScholarshipReports', N'U')      IS NOT NULL DROP TABLE dbo.ScholarshipReports;
IF OBJECT_ID(N'dbo.ScholarshipMajors', N'U')       IS NOT NULL DROP TABLE dbo.ScholarshipMajors;
IF OBJECT_ID(N'dbo.ScholarshipUniversities', N'U') IS NOT NULL DROP TABLE dbo.ScholarshipUniversities;
IF OBJECT_ID(N'dbo.Scholarships', N'U')            IS NOT NULL DROP TABLE dbo.Scholarships;
IF OBJECT_ID(N'dbo.Majors', N'U')                  IS NOT NULL DROP TABLE dbo.Majors;
IF OBJECT_ID(N'dbo.Universities', N'U')            IS NOT NULL DROP TABLE dbo.Universities;
GO

-- ============================================================================
-- 1. KHỐI BẢNG CÓ SẴN TRÊN HOCGI.VN (2 BẢNG: Universities, Majors)
-- ============================================================================

-- Bảng 1: Trường Đại học (Bảng có sẵn trên hocgi.vn — dùng khóa chính Id khớp sơ đồ PM)
CREATE TABLE dbo.Universities (
    Id              INT           IDENTITY(1,1) NOT NULL CONSTRAINT PK_Universities PRIMARY KEY, -- Khóa chính tự tăng (khớp sơ đồ PM)
    Code            VARCHAR(10)   NOT NULL CONSTRAINT UQ_Universities_Code UNIQUE,               -- Mã tuyển sinh Bộ GD&ĐT (VD: BKA, DDK, DHK, FPT, VIN)
    Name            NVARCHAR(200) NOT NULL,                                                      -- Tên chính thức của trường Đại học
    Region          VARCHAR(40)   NOT NULL,                                                      -- Khu vực địa lý (ha_noi_mien_bac | hue_da_nang_mien_trung | tphcm_mien_nam | toan_quoc)
    InstitutionType VARCHAR(20)   NOT NULL,                                                      -- Loại hình trường (cong_lap: Công lập | tu_thuc: Tư thục)
    WebsiteUrl      NVARCHAR(300) NULL                                                           -- Cổng thông tin chính thức (.edu.vn)
);
GO

-- Bảng 2: Ngành học (Bảng có sẵn trên hocgi.vn — dùng khóa chính Id khớp sơ đồ PM)
CREATE TABLE dbo.Majors (
    Id          INT           IDENTITY(1,1) NOT NULL CONSTRAINT PK_Majors PRIMARY KEY, -- Khóa chính tự tăng (khớp sơ đồ PM)
    Code        VARCHAR(30)   NOT NULL CONSTRAINT UQ_Majors_Code UNIQUE,               -- Mã ngành chuẩn hóa nội bộ (VD: CNTT, SU_PHAM_TOAN, Y_KHOA)
    Name        NVARCHAR(200) NOT NULL,                                                -- Tên ngành học hiển thị
    FieldGroup  VARCHAR(40)   NOT NULL                                                 -- Nhóm khối ngành (ky_thuat_cong_nghe | kinh_te_quan_ly | su_pham_giao_duc | y_duoc_suc_khoe)
);
GO

-- ============================================================================
-- 2. KHỐI BẢNG HỌC BỔNG LÕI THEO SƠ ĐỒ PM (5 BẢNG)
-- ============================================================================

-- Bảng 3: Thông tin học bổng (12 cột đầu khớp đúng tên & thứ tự sơ đồ PM, bỏ Slug & gộp QA thành Verification)
CREATE TABLE dbo.Scholarships (
    -- 12 cột lõi khớp trực tiếp sơ đồ gốc của anh PM
    Id                    INT            IDENTITY(1,1) NOT NULL CONSTRAINT PK_Scholarships PRIMARY KEY,          -- Khóa chính tự tăng (khớp sơ đồ PM, thay cho Slug)
    Name                  NVARCHAR(200)  NOT NULL,                                                               -- Tên chương trình học bổng (khớp cột Name của PM)
    Season                VARCHAR(20)    NOT NULL,                                                               -- Mùa tuyển sinh / Năm học (VD: 2025-2026, 2026-2027 — khớp cột Season)
    ProviderName          NVARCHAR(250)  NOT NULL,                                                               -- Tên đơn vị cấp học bổng (khớp cột ProviderName)
    UniversityScope       VARCHAR(30)    NOT NULL,                                                               -- Phạm vi trường áp dụng (specific_universities | all_domestic | study_abroad — khớp PM)
    MajorScope            VARCHAR(30)    NOT NULL,                                                               -- Phạm vi ngành áp dụng (all_majors | specific_majors — khớp PM)
    ValueText             NVARCHAR(160)  NOT NULL,                                                               -- Chuỗi tóm tắt giá trị hiển thị trên UI (khớp cột ValueText)
    ApplyMode             VARCHAR(40)    NOT NULL,                                                               -- Hình thức nộp (auto_on_admission | online_form | offline_school_ctsv | separate_exam_dossier | via_embassy_org — khớp PM)
    OpenDate              DATE           NULL,                                                                   -- Ngày mở nhận hồ sơ (chuẩn ISO YYYY-MM-DD — khớp PM)
    CloseDate             DATE           NULL,                                                                   -- Hạn chót nộp hồ sơ (chuẩn ISO YYYY-MM-DD — khớp cột CloseDate của PM)
    SourceUrl             NVARCHAR(500)  NOT NULL,                                                               -- Đường dẫn nguồn chính thống Cấp 1-3 để người dùng đối chiếu (khớp PM)
    Verification          VARCHAR(30)    NOT NULL CONSTRAINT DF_Scholarships_Verification DEFAULT ('verified'),  -- Trạng thái xác minh nguồn (verified | needs_review | unverified — khớp cột Verification của PM)

    -- Các cột mở rộng thiết yếu cho Bộ lọc nâng cao, Suggest Engine & Trang chi tiết UX
    Scope                 VARCHAR(40)    NOT NULL,                                                               -- Phân tầng nguồn (domestic_university | domestic_external_fund | study_abroad)
    ProviderType          VARCHAR(40)    NOT NULL,                                                               -- Loại đơn vị cấp (university | government_policy | enterprise_foundation | foreign_gov_org)
    Region                VARCHAR(40)    NOT NULL,                                                               -- Khu vực học tập (ha_noi_mien_bac | hue_da_nang_mien_trung | tphcm_mien_nam | toan_quoc | quoc_te)
    DestinationCountry    CHAR(2)        NOT NULL CONSTRAINT DF_Scholarships_Country DEFAULT ('VN'),             -- Mã quốc gia học tập ISO-2 (VN, JP, KR...)
    ScholarshipType       VARCHAR(40)    NOT NULL,                                                               -- Phân loại học bổng (dau_vao_tsv | tai_nang | khuyen_khich_ht | vuot_kho | chinh_sach_nha_nuoc | doanh_nghiep_quy | du_hoc)
    ValueType             VARCHAR(40)    NOT NULL,                                                               -- Cách tính giá trị (tuition_percentage | fixed_amount | monthly_stipend | full_package | range)
    Currency              VARCHAR(10)    NOT NULL CONSTRAINT DF_Scholarships_Currency DEFAULT ('VND'),           -- Tiền tệ gốc trên văn bản nguồn (VND, USD, JPY...)
    ValueMinVND           BIGINT         NULL,                                                                   -- Giá trị tối thiểu quy đổi VNĐ (dùng để lọc khoảng tiền & sắp xếp)
    ValueMaxVND           BIGINT         NULL,                                                                   -- Giá trị tối đa quy đổi VNĐ (dùng để lọc khoảng tiền & sắp xếp)
    TuitionCoveragePct    TINYINT        NULL CONSTRAINT CK_Scholarships_Pct CHECK (TuitionCoveragePct BETWEEN 0 AND 100), -- Tỷ lệ miễn giảm học phí tối đa (0% - 100%)
    Duration              NVARCHAR(120)  NOT NULL,                                                               -- Thời hạn hưởng học bổng (VD: 1 học kỳ, 1 năm học, Toàn khóa 4-6 năm)
    Quantity              NVARCHAR(160)  NULL,                                                                   -- Số lượng suất học bổng / quy mô quỹ công bố
    RenewalCondition      NVARCHAR(500)  NULL,                                                                   -- Điều kiện duy trì học bổng các kỳ/năm tiếp theo (GPA, điểm rèn luyện...)
    ObligationCommitment  NVARCHAR(500)  NULL,                                                                   -- Cam kết phục vụ hoặc bồi hoàn sau tốt nghiệp (bắt buộc với Nghị định 116)
    IsRecurring           BIT            NOT NULL CONSTRAINT DF_Scholarships_Recurring DEFAULT (1),              -- Học bổng duy trì thường niên hàng năm (1 = Thường niên | 0 = Một lần)
    Status                VARCHAR(30)    NOT NULL,                                                               -- Trạng thái đợt tuyển (open | upcoming | closed | annual_reference)
    ShortDescription      NVARCHAR(400)  NOT NULL,                                                               -- Mô tả ngắn gọn 1-2 câu hiển thị trên thẻ danh sách
    DetailedDescription   NVARCHAR(MAX)  NULL,                                                                   -- [Tùy chọn NULL] Mô tả chi tiết bối cảnh quỹ, tiêu chí ẩn hoặc lưu ý thực tế (Text/Markdown)
    ApplicationSteps      NVARCHAR(MAX)  NULL,                                                                   -- [Tùy chọn NULL] Hướng dẫn nộp hồ sơ từng bước Bước 1 -> Bước 2 -> Bước 3 (NULL nếu xét tự động)
    ApplyUrl              NVARCHAR(500)  NULL                                                                    -- [Tùy chọn NULL] Link trực tiếp tới form nộp hồ sơ nếu khác SourceUrl (NULL thì dùng SourceUrl)
);
GO

-- Bảng 4: Học bổng cho trường nào (Quan hệ N-N theo đúng sơ đồ PM)
CREATE TABLE dbo.ScholarshipUniversities (
    ScholarshipId  INT NOT NULL, -- Khóa ngoại trỏ về dbo.Scholarships(Id)
    UniversityId   INT NOT NULL, -- Khóa ngoại trỏ về dbo.Universities(Id)
    CONSTRAINT PK_ScholarshipUniversities PRIMARY KEY (ScholarshipId, UniversityId),
    CONSTRAINT FK_SU_Scholarships FOREIGN KEY (ScholarshipId) REFERENCES dbo.Scholarships(Id) ON DELETE CASCADE,
    CONSTRAINT FK_SU_Universities FOREIGN KEY (UniversityId)  REFERENCES dbo.Universities(Id)
);
GO

-- Bảng 5: Học bổng cho ngành nào (Quan hệ N-N theo đúng sơ đồ PM)
CREATE TABLE dbo.ScholarshipMajors (
    ScholarshipId  INT NOT NULL, -- Khóa ngoại trỏ về dbo.Scholarships(Id)
    MajorId        INT NOT NULL, -- Khóa ngoại trỏ về dbo.Majors(Id)
    CONSTRAINT PK_ScholarshipMajors PRIMARY KEY (ScholarshipId, MajorId),
    CONSTRAINT FK_SM_Scholarships FOREIGN KEY (ScholarshipId) REFERENCES dbo.Scholarships(Id) ON DELETE CASCADE,
    CONSTRAINT FK_SM_Majors       FOREIGN KEY (MajorId)       REFERENCES dbo.Majors(Id)
);
GO

-- Bảng 6: Báo cáo thông tin sai từ người dùng (Theo đúng sơ đồ PM)
CREATE TABLE dbo.ScholarshipReports (
    Id             INT            IDENTITY(1,1) NOT NULL CONSTRAINT PK_ScholarshipReports PRIMARY KEY, -- Khóa chính tự tăng báo cáo lỗi
    ScholarshipId  INT            NOT NULL,                                                            -- Khóa ngoại trỏ về học bổng bị báo lỗi
    Reason         VARCHAR(60)    NOT NULL,                                                            -- Lý do báo lỗi (broken_link | wrong_value | expired_deadline | wrong_condition | other)
    Message        NVARCHAR(1000) NULL,                                                                -- Nội dung mô tả chi tiết do người dùng gửi kèm
    CreatedAt      DATETIME2      NOT NULL CONSTRAINT DF_Reports_CreatedAt DEFAULT (SYSUTCDATETIME()), -- Thời điểm người dùng gửi báo cáo
    CONSTRAINT FK_Reports_Scholarships FOREIGN KEY (ScholarshipId) REFERENCES dbo.Scholarships(Id) ON DELETE CASCADE
);
GO

-- Bảng 7: Đợt nộp học bổng (Bảng mở rộng nét đứt của PM — chỉ lưu khi học bổng có >= 2 đợt nộp)
CREATE TABLE dbo.ScholarshipRounds (
    Id             INT           IDENTITY(1,1) NOT NULL CONSTRAINT PK_ScholarshipRounds PRIMARY KEY, -- Khóa chính tự tăng đợt nộp
    ScholarshipId  INT           NOT NULL,                                                           -- Khóa ngoại trỏ về dbo.Scholarships(Id)
    Name           NVARCHAR(150) NOT NULL,                                                           -- Tên đợt nộp (VD: Đợt Xét tuyển Sớm, Đợt Chính thức, Học kỳ I...)
    OpenDate       DATE          NULL,                                                               -- Ngày mở nhận hồ sơ của đợt này
    CloseDate      DATE          NULL,                                                               -- Hạn chót nộp hồ sơ của đợt này
    CONSTRAINT FK_Rounds_Scholarships FOREIGN KEY (ScholarshipId) REFERENCES dbo.Scholarships(Id) ON DELETE CASCADE
);
GO

-- ============================================================================
-- 3. KHỐI BẢNG MỞ RỘNG CỦA TEAM DATA CHO BỘ LỌC & SUGGEST ENGINE (2 BẢNG)
-- ============================================================================

-- Bảng 8: Chi tiết các bậc mức thưởng (1-N) cho chương trình nhiều bậc (50% / 70% / 100%)
CREATE TABLE dbo.ScholarshipValueTiers (
    Id             INT            IDENTITY(1,1) NOT NULL CONSTRAINT PK_ScholarshipValueTiers PRIMARY KEY, -- Khóa chính tự tăng bậc thưởng
    ScholarshipId  INT            NOT NULL,                                                               -- Khóa ngoại trỏ về dbo.Scholarships(Id)
    TierOrder      TINYINT        NOT NULL,                                                               -- Thứ tự hiển thị từ cao xuống thấp (1, 2, 3...)
    TierName       NVARCHAR(180)  NOT NULL,                                                               -- Tên bậc học bổng (Toàn phần, Bán phần, Xuất sắc...)
    ValueText      NVARCHAR(250)  NOT NULL,                                                               -- Mức giá trị cụ thể của bậc thưởng
    ConditionText  NVARCHAR(400)  NOT NULL,                                                               -- Điều kiện riêng để đạt bậc thưởng
    CONSTRAINT FK_Tiers_Scholarships FOREIGN KEY (ScholarshipId) REFERENCES dbo.Scholarships(Id) ON DELETE CASCADE
);
GO

-- Bảng 9: Điều kiện xét duyệt có cấu trúc (1-1) phục vụ Bộ lọc nâng cao & Thuật toán Gợi ý 2 tầng
CREATE TABLE dbo.ScholarshipEligibility (
    Id                    INT            IDENTITY(1,1) NOT NULL CONSTRAINT PK_ScholarshipEligibility PRIMARY KEY, -- Khóa chính tự tăng
    ScholarshipId         INT            NOT NULL CONSTRAINT UQ_Eligibility_Scholarship UNIQUE,                   -- Khóa ngoại duy nhất (1-1) trỏ về dbo.Scholarships(Id)
    MinThptScore          DECIMAL(4,2)   NULL,                                                                    -- Ngưỡng điểm thi tốt nghiệp THPT tối thiểu thang 30
    ExcludesPriorityBonus BIT            NOT NULL CONSTRAINT DF_Elig_ExclPriority DEFAULT (0),                    -- Cờ không cộng điểm ưu tiên khu vực/đối tượng (1 = Không tính điểm ưu tiên)
    MinHsGpa10            DECIMAL(4,2)   NULL,                                                                    -- Ngưỡng điểm học bạ THPT tối thiểu thang 10
    MinUniGpa4            DECIMAL(3,2)   NULL,                                                                    -- Ngưỡng GPA đại học tối thiểu thang 4.0
    IeltsMin              DECIMAL(3,1)   NULL,                                                                    -- Ngưỡng IELTS tối thiểu
    RequiresFinancialNeed BIT            NOT NULL CONSTRAINT DF_Elig_FinNeed DEFAULT (0),                         -- Yêu cầu hoàn cảnh khó khăn / hộ nghèo (1 = Bắt buộc)
    AllowedProvinces      NVARCHAR(300)  NULL,                                                                    -- Tỉnh/thành phố giới hạn (NULL hoặc ALL nếu toàn quốc)
    TargetStages          NVARCHAR(200)  NOT NULL,                                                                -- Đối tượng phù hợp (lop_12, tan_sinh_vien, sinh_vien_dai_hoc)
    AcademicFields        NVARCHAR(300)  NOT NULL,                                                                -- Nhóm khối ngành áp dụng
    Benefits              NVARCHAR(300)  NOT NULL,                                                                -- Quyền lợi đi kèm (hoc_phi, sinh_hoat_phi, tien_mat, mentoring_ky_nang...)
    EligibilitySummary    NVARCHAR(1000) NOT NULL,                                                                -- Tóm tắt điều kiện dễ đọc hiển thị trên trang chi tiết
    CONSTRAINT FK_Elig_Scholarships FOREIGN KEY (ScholarshipId) REFERENCES dbo.Scholarships(Id) ON DELETE CASCADE
);
GO

-- Đánh Index tối ưu tốc độ truy vấn cho Bộ lọc chính & Suggest Engine trên hocgi.vn
CREATE INDEX IX_Scholarships_ScopeRegionStatus ON dbo.Scholarships (Scope, Region, Status);
CREATE INDEX IX_Scholarships_UniMajorScope     ON dbo.Scholarships (UniversityScope, MajorScope);
CREATE INDEX IX_Scholarships_ValueRange        ON dbo.Scholarships (ValueMinVND, ValueMaxVND);
CREATE INDEX IX_Scholarships_CloseDate         ON dbo.Scholarships (CloseDate);
GO

-- ============================================================================
-- 4. NẠP DỮ LIỆU DANH MỤC MẪU: 14 TRƯỜNG ĐẠI HỌC & 13 NGÀNH HỌC
-- ============================================================================

INSERT INTO dbo.Universities (Code, Name, Region, InstitutionType, WebsiteUrl) VALUES

    ('BKA', N'Đại học Bách khoa Hà Nội (HUST)', 'ha_noi_mien_bac', 'cong_lap', 'https://hust.edu.vn'),
    ('KHA', N'Đại học Kinh tế Quốc dân (NEU)', 'ha_noi_mien_bac', 'cong_lap', 'https://neu.edu.vn'),
    ('SPH', N'Trường Đại học Sư phạm Hà Nội (HNUE)', 'ha_noi_mien_bac', 'cong_lap', 'https://hnue.edu.vn'),
    ('YHB', N'Trường Đại học Y Hà Nội (HMU)', 'ha_noi_mien_bac', 'cong_lap', 'https://hmu.edu.vn'),
    ('DDK', N'Trường Đại học Bách khoa – ĐH Đà Nẵng (DUT)', 'hue_da_nang_mien_trung', 'cong_lap', 'https://dut.udn.vn'),
    ('DHK', N'Trường Đại học Kinh tế – ĐH Huế (HCE)', 'hue_da_nang_mien_trung', 'cong_lap', 'https://hce.edu.vn'),
    ('DHS', N'Trường Đại học Sư phạm – ĐH Huế (DHS)', 'hue_da_nang_mien_trung', 'cong_lap', 'https://dhsphue.edu.vn'),
    ('DHY', N'Trường Đại học Y – Dược, ĐH Huế (Hue-UMP)', 'hue_da_nang_mien_trung', 'cong_lap', 'https://huemed-univ.edu.vn'),
    ('QSB', N'Trường Đại học Bách khoa – ĐHQG TP.HCM (HCMUT)', 'tphcm_mien_nam', 'cong_lap', 'https://hcmut.edu.vn'),
    ('KSA', N'Đại học Kinh tế TP. Hồ Chí Minh (UEH)', 'tphcm_mien_nam', 'cong_lap', 'https://ueh.edu.vn'),
    ('SPS', N'Trường Đại học Sư phạm TP. Hồ Chí Minh (HCMUE)', 'tphcm_mien_nam', 'cong_lap', 'https://hcmue.edu.vn'),
    ('YDS', N'Đại học Y Dược TP. Hồ Chí Minh (UMP)', 'tphcm_mien_nam', 'cong_lap', 'https://ump.edu.vn'),
    ('FPT', N'Trường Đại học FPT (FPT)', 'toan_quoc', 'tu_thuc', 'https://daihoc.fpt.edu.vn'),
    ('VIN', N'Trường Đại học VinUni (VinUni)', 'ha_noi_mien_bac', 'tu_thuc', 'https://vinuni.edu.vn');
GO

INSERT INTO dbo.Majors (Code, Name, FieldGroup) VALUES
    ('CNTT', N'Công nghệ thông tin & Khoa học máy tính', 'ky_thuat_cong_nghe'),
    ('KY_THUAT_DIEN_DIEN_TU', N'Kỹ thuật Điện – Điện tử & Vi mạch', 'ky_thuat_cong_nghe'),
    ('KY_THUAT_CO_KHI', N'Kỹ thuật Cơ khí – Cơ điện tử', 'ky_thuat_cong_nghe'),
    ('KINH_TE', N'Kinh tế học & Kinh tế phát triển', 'kinh_te_quan_ly'),
    ('QUAN_TRI_KINH_DOANH', N'Quản trị kinh doanh & Marketing', 'kinh_te_quan_ly'),
    ('TAI_CHINH_NGAN_HANG', N'Tài chính – Ngân hàng & Kế toán', 'kinh_te_quan_ly'),
    ('SU_PHAM_TOAN', N'Sư phạm Toán học (Ngành đào tạo giáo viên)', 'su_pham_giao_duc'),
    ('SU_PHAM_NGU_VAN', N'Sư phạm Ngữ văn (Ngành đào tạo giáo viên)', 'su_pham_giao_duc'),
    ('SU_PHAM_TIENG_ANH', N'Sư phạm Tiếng Anh (Ngành đào tạo giáo viên)', 'su_pham_giao_duc'),
    ('Y_KHOA', N'Y khoa (Bác sĩ đa khoa)', 'y_duoc_suc_khoe'),
    ('DUOC_HOC', N'Dược học & Răng – Hàm – Mặt', 'y_duoc_suc_khoe'),
    ('DIEU_DUONG', N'Điều dưỡng & Kỹ thuật y học', 'y_duoc_suc_khoe'),
    ('Y_DAC_THU', N'Chuyên ngành Y đặc thù (Lao, Phong, Tâm thần, Pháp y)', 'y_duoc_suc_khoe');
GO

-- ============================================================================
-- 5. NẠP TRỌN BỘ 22 HỌC BỔNG MẪU CHÍNH THỐNG (100% VERIFIED)
-- ============================================================================
DECLARE @Sid INT;

-- [01] Học bổng Trần Đại Nghĩa hỗ trợ sinh viên vượt khó – Đại học Bách khoa Hà Nội (HUST)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Trần Đại Nghĩa hỗ trợ sinh viên vượt khó – Đại học Bách khoa Hà Nội (HUST)', N'2025-2026', N'Đại học Bách khoa Hà Nội (HUST)', N'specific_universities', N'specific_majors', N'Hỗ trợ 50% – 100% học phí học kỳ cho sinh viên vượt khó', N'online_form', NULL, NULL, N'https://ctsv.hust.edu.vn/so-tay-sv/61/hoc-bong', N'verified', N'domestic_university', N'university', N'ha_noi_mien_bac', N'VN', N'vuot_kho', N'tuition_percentage', N'VND', 7500000, 18000000, 100, N'Xét cấp theo từng học kỳ', N'Theo quỹ học bổng Trần Đại Nghĩa hàng kỳ của HUST', N'Sinh viên đăng ký xét lại theo từng học kỳ và phải duy trì chuẩn điểm học tập, rèn luyện của trường.', NULL, 1, N'annual_reference', N'Quỹ học bổng truyền thống tiêu biểu của ĐH Bách khoa Hà Nội hỗ trợ 50%–100% học phí cho tân sinh viên và sinh viên khó khăn học tốt.', N'Quỹ học bổng Trần Đại Nghĩa do ĐH Bách khoa Hà Nội xây dựng từ nguồn tài trợ cựu sinh viên, doanh nghiệp và quỹ khuyến học nhằm bảo đảm không sinh viên nào phải bỏ học vì khó khăn kinh tế. Sinh viên thuộc hộ nghèo, cận nghèo hoặc gia đình gặp biến cố đột xuất cần nộp minh chứng mới nhất theo từng học kỳ; lưu ý không nhận trùng với các học bổng tài trợ toàn phần khác trong cùng kỳ.', N'Bước 1: Theo dõi thông báo mở đợt xét học bổng Trần Đại Nghĩa đầu mỗi học kỳ trên cổng CTSV HUST.
Bước 2: Khai báo thông tin trực tuyến trên hệ thống quản lý sinh viên (iCTSV) và tải lên sổ hộ nghèo/cận nghèo hoặc xác nhận hoàn cảnh khó khăn.
Bước 3: Hoàn tất xác nhận hồ sơ tại Khoa/Trường quản lý sinh viên và theo dõi danh sách xét duyệt công bố trên cổng CTSV.', N'https://ctsv.hust.edu.vn/');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'BKA';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'CNTT';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KY_THUAT_DIEN_DIEN_TU';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KY_THUAT_CO_KHI';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Mức 100% học phí học kỳ', N'Hỗ trợ 100% học phí học kỳ xét cấp', N'Sinh viên thuộc hộ nghèo, cận nghèo hoặc hoàn cảnh đặc biệt khó khăn đạt chuẩn học tập và rèn luyện');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Mức 50% học phí học kỳ', N'Hỗ trợ 50% học phí học kỳ xét cấp', N'Sinh viên gia đình khó khăn hoặc gặp biến cố kinh tế đột xuất có ý chí vươn lên trong học tập');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.0, NULL, 1, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe', N'hoc_phi', N'- Tân sinh viên hoặc sinh viên hệ đại học chính quy tại ĐH Bách khoa Hà Nội thuộc diện hộ nghèo, cận nghèo hoặc hoàn cảnh kinh tế đặc biệt khó khăn.
- Có kết quả học tập, điểm rèn luyện đạt ngưỡng quy định và chưa nhận học bổng tương đương trong cùng kỳ.');

-- [02] Học bổng Khuyến khích học tập (KKHT) hàng kỳ – Đại học Kinh tế Quốc dân (NEU)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Khuyến khích học tập (KKHT) hàng kỳ – Đại học Kinh tế Quốc dân (NEU)', N'2025-2026', N'Đại học Kinh tế Quốc dân (NEU)', N'specific_universities', N'specific_majors', N'Tương đương ≥ 100% khung học phí chuẩn kỳ (Khá / Giỏi / Xuất sắc)', N'auto_on_admission', NULL, NULL, N'https://phongctctqlsv.neu.edu.vn/vi/quy-che-quy-dinh-cua-dai-hoc-2439/huong-dan-quy-trinh-bieu-mau-va-giai-dap-cac-van-de-hoc-vu-trong-cong-tac-quan-ly-sinh-vien', N'verified', N'domestic_university', N'university', N'ha_noi_mien_bac', N'VN', N'khuyen_khich_ht', N'tuition_percentage', N'VND', 9000000, 18000000, 100, N'Xét cấp theo từng học kỳ', N'Theo quỹ KKHT phân bổ từng ngành/khóa', N'Xét lại độc lập mỗi học kỳ dựa trên kết quả của học kỳ liền trước.', NULL, 1, N'annual_reference', N'Học bổng KKHT hàng kỳ tại ĐH Kinh tế Quốc dân với quy định rõ về số tín chỉ tối thiểu và điểm thi học phần lần đầu.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'KHA';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KINH_TE';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'QUAN_TRI_KINH_DOANH';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'TAI_CHINH_NGAN_HANG';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng loại Xuất sắc', N'Cao hơn mức Giỏi theo khung quỹ KKHT của trường', N'Điểm trung bình học tập và điểm rèn luyện đều đạt loại Xuất sắc');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng loại Giỏi', N'Cao hơn mức Khá theo khung quỹ KKHT', N'Điểm học tập từ loại Giỏi và điểm rèn luyện từ loại Tốt trở lên');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 3, N'Học bổng loại Khá', N'Bằng mức sàn học phí chuẩn của ngành/chương trình trong kỳ', N'Điểm học tập và rèn luyện đạt từ loại Khá trở lên, xét từ cao xuống thấp theo hạn ngạch ngành');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.5, NULL, 0, N'ALL', N'sinh_vien_dai_hoc', N'kinh_te_quan_ly', N'hoc_phi', N'- Sinh viên chính quy tích lũy đủ tín chỉ tối thiểu trong kỳ (HK1 năm nhất ≥ 9 tín chỉ, các kỳ sau ≥ 15 tín chỉ, không tính GDTC/GDQP).
- Điểm học phần tính lần 1 đạt từ loại Khá trở lên, không có môn trượt và không bị kỷ luật.');

-- [03] Hỗ trợ 100% học phí & 3,63 triệu/tháng cho SV Sư phạm (Nghị định 116) – ĐH Sư phạm Hà Nội
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Hỗ trợ 100% học phí & 3,63 triệu/tháng cho SV Sư phạm (Nghị định 116) – ĐH Sư phạm Hà Nội', N'2025-2026', N'Ngân sách Nhà nước thực hiện tại Trường Đại học Sư phạm Hà Nội (HNUE)', N'specific_universities', N'specific_majors', N'100% học phí + 3,63 triệu VNĐ/tháng sinh hoạt phí (tối đa 10 tháng/năm)', N'offline_school_ctsv', NULL, NULL, N'https://hnue.edu.vn/tin-tuc/10369/thong-bao-ve-viec-dang-ky-nhan-ho-tro-va-cam-ket-phuc-vu-trong-nganh-giao-duc-theo-nghi-dinh-1162020nd-cp-cua-chinh-phu-doi-voi-sinh-vien-k73-theo-chi-tieu-dat-hang-cua-tinh-bac-kan.html', N'verified', N'domestic_university', N'government_policy', N'ha_noi_mien_bac', N'VN', N'chinh_sach_nha_nuoc', N'full_package', N'VND', 45000000, 55000000, 100, N'Toàn khóa đào tạo chuẩn (4 năm)', N'Theo chỉ tiêu đào tạo sư phạm Bộ GD&ĐT giao và đặt hàng địa phương', N'Đảm bảo tiến độ học tập, không bị kỷ luật buộc thôi học hoặc tự ý bỏ học giữa chừng.', N'Phải công tác trong ngành giáo dục sau khi tốt nghiệp với thời gian tối thiểu gấp 2 lần thời gian hưởng hỗ trợ (kể từ trong vòng 2 năm sau quyết định tốt nghiệp); nếu không thực hiện đúng phải bồi hoàn kinh phí.', 1, N'annual_reference', N'Chính sách hỗ trợ đặc thù lớn nhất của Nhà nước cho sinh viên ngành đào tạo giáo viên tại ĐH Sư phạm Hà Nội, đi kèm cam kết công tác sau tốt nghiệp.', N'Chính sách hỗ trợ theo Nghị định 116/2020/NĐ-CP chỉ áp dụng cho sinh viên trúng tuyển các ngành đào tạo giáo viên thuộc chỉ tiêu Bộ GD&ĐT giao hoặc chỉ tiêu đặt hàng của địa phương (không áp dụng cho các ngành cử nhân ngoài sư phạm). Sinh viên được tự nguyện lựa chọn đăng ký hoặc không đăng ký; nếu đăng ký bắt buộc ký cam kết công tác ngành giáo dục tối thiểu gấp 2 lần thời gian thụ hưởng, trường hợp vi phạm phải hoàn trả kinh phí cho Nhà nước.', N'Bước 1: Hoàn tất thủ tục xác nhận nhập học ngành đào tạo giáo viên tại Trường ĐH Sư phạm Hà Nội.
Bước 2: Tải mẫu Đơn đề nghị hưởng hỗ trợ và Cam kết phục vụ trong ngành giáo dục theo thông báo của Phòng CTSV HNUE.
Bước 3: Nộp hồ sơ bản cứng trực tiếp theo lịch tiếp nhận của Khoa/Phòng CTSV đầu khóa học và mở tài khoản ngân hàng nhận chi trả định kỳ.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'SPH';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'SU_PHAM_TOAN';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'SU_PHAM_NGU_VAN';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'SU_PHAM_TIENG_ANH';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Hỗ trợ tiền đóng học phí', N'100% mức thu học phí chính quy của ngành đào tạo giáo viên', N'Trúng tuyển thuộc chỉ tiêu đào tạo giáo viên và nộp đơn cam kết theo Nghị định 116');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Hỗ trợ chi phí sinh hoạt', N'3.630.000 VNĐ/tháng (cấp tối đa 10 tháng/năm học)', N'Hưởng trong thời gian thực học chính thức tại trường, tối đa không quá thời gian đào tạo chuẩn 4 năm');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'su_pham_giao_duc', N'hoc_phi, sinh_hoat_phi', N'- Thí sinh trúng tuyển nhập học các ngành đào tạo giáo viên hệ đại học chính quy tại Trường ĐH Sư phạm Hà Nội (không áp dụng cho các ngành ngoài sư phạm).
- Tự nguyện nộp đơn đề nghị hưởng hỗ trợ và ký cam kết phục vụ trong ngành giáo dục sau tốt nghiệp.');

-- [04] Học bổng Tài trợ Y khoa & Chính sách miễn giảm học phí chuyên ngành đặc thù – ĐH Y Hà Nội
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tài trợ Y khoa & Chính sách miễn giảm học phí chuyên ngành đặc thù – ĐH Y Hà Nội', N'2025-2026', N'Trường Đại học Y Hà Nội phối hợp Quỹ cựu SV & Đối tác Y tế (B.Braun, SympaMed...)', N'specific_universities', N'specific_majors', N'10 – 30 triệu VNĐ/năm (kèm chính sách giảm 70% HP cho chuyên ngành Y đặc thù)', N'offline_school_ctsv', NULL, NULL, N'https://hmu.edu.vn/vn/tID7235_thong-bao-hoc-bong-tinh-thuong-lan-thu-ba-nam-hoc-20252026.html', N'verified', N'domestic_university', N'enterprise_foundation', N'ha_noi_mien_bac', N'VN', N'doanh_nghiep_quy', N'range', N'VND', 10000000, 30000000, NULL, N'Theo từng năm học (chương trình đào tạo Y khoa 4 – 6 năm)', N'Nhiều đợt xét trong năm học qua Phòng Công tác Học viên Sinh viên', N'Xét duyệt hàng năm dựa trên bảng điểm năm học trước và hoàn cảnh thực tế.', NULL, 1, N'annual_reference', N'Các nguồn học bổng đồng hành dài hạn (B.Braun, SympaMed, Cựu SV) giúp sinh viên ĐH Y Hà Nội trang trải chi phí trong lộ trình đào tạo 4–6 năm.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'YHB';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'Y_KHOA';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'DIEU_DUONG';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'Y_DAC_THU';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng đối tác Y tế & Cựu sinh viên (B.Braun, SympaMed, Tôi yêu ĐH Y Hà Nội...)', N'10 – 30 triệu VNĐ/suất/năm học', N'Sinh viên các ngành Y khoa, Điều dưỡng, Kỹ thuật y học có học lực tốt hoặc vượt khó vươn lên');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Chính sách giảm 70% học phí chuyên ngành Y đặc thù (theo Nghị định Nhà nước)', N'Giảm 70% học phí công lập theo khung quy định', N'Áp dụng riêng cho sinh viên theo học các chuyên ngành Lao, Phong, Tâm thần, Giám định pháp y, Giải phẫu bệnh');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.8, NULL, 0, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'y_duoc_suc_khoe', N'tien_mat, hoc_phi', N'- Sinh viên hệ chính quy đang theo học tại Trường Đại học Y Hà Nội có điểm học tập và rèn luyện tốt hoặc thuộc diện gia đình khó khăn.
- Riêng sinh viên theo học các chuyên ngành đặc thù hiếm nhân lực được hưởng chế độ miễn giảm học phí theo Nghị định Nhà nước.');

-- [05] Học bổng Tuyển sinh đầu vào cho Tân sinh viên xuất sắc – ĐH Bách khoa Đà Nẵng (DUT)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tuyển sinh đầu vào cho Tân sinh viên xuất sắc – ĐH Bách khoa Đà Nẵng (DUT)', N'2025-2026', N'Trường Đại học Bách khoa – Đại học Đà Nẵng', N'specific_universities', N'specific_majors', N'10 – 40 triệu VNĐ/suất cho giải Quốc gia & Thủ khoa đầu vào', N'auto_on_admission', NULL, NULL, N'https://tuyensinh.dut.udn.vn/', N'verified', N'domestic_university', N'university', N'hue_da_nang_mien_trung', N'VN', N'dau_vao_tsv', N'range', N'VND', 10000000, 40000000, NULL, N'Năm học đầu tiên', N'Theo số lượng thí sinh đạt chuẩn hàng năm', NULL, NULL, 1, N'annual_reference', N'Học bổng khen thưởng đầu vào hàng năm của ĐH Bách khoa Đà Nẵng dành cho học sinh giỏi Quốc gia và Thủ khoa trúng tuyển.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'DDK';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'CNTT';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KY_THUAT_DIEN_DIEN_TU';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KY_THUAT_CO_KHI';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Thí sinh đạt giải Quốc tế / Nhất, Nhì, Ba HSG Quốc gia', N'Học bổng khuyến khích tài năng đầu vào 20 – 40 triệu VNĐ', N'Trúng tuyển thẳng và nhập học chính thức vào trường');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Thủ khoa toàn trường & Thủ khoa ngành/chương trình', N'Học bổng đầu vào 10 – 30 triệu VNĐ', N'Đạt điểm trúng tuyển cao nhất toàn trường hoặc theo từng chương trình đào tạo');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 1, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'ky_thuat_cong_nghe', N'tien_mat, hoc_phi', N'- Thí sinh đạt giải Quốc tế hoặc giải Nhất, Nhì, Ba kỳ thi HSG Quốc gia trúng tuyển nhập học.
- Thí sinh đạt danh hiệu Thủ khoa toàn trường hoặc Thủ khoa chương trình đào tạo.');

-- [06] Học bổng Tân sinh viên theo điểm thi tốt nghiệp THPT – ĐH Kinh tế Huế (HCE)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tân sinh viên theo điểm thi tốt nghiệp THPT – ĐH Kinh tế Huế (HCE)', N'2025-2026', N'Trường Đại học Kinh tế – Đại học Huế', N'specific_universities', N'specific_majors', N'Miễn 50% – 100% học phí học kỳ I (khi đạt từ 25.0 điểm THPT)', N'auto_on_admission', NULL, NULL, N'https://tuyensinh.hce.edu.vn/', N'verified', N'domestic_university', N'university', N'hue_da_nang_mien_trung', N'VN', N'dau_vao_tsv', N'tuition_percentage', N'VND', 4000000, 10000000, 100, N'1 học kỳ (Học kỳ I năm nhất)', N'Theo tiêu chuẩn điểm đầu vào', NULL, NULL, 1, N'annual_reference', N'Chính sách miễn 50%–100% học phí kỳ đầu cho tân sinh viên ĐH Kinh tế Huế đạt điểm thi THPT cao.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'DHK';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KINH_TE';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'QUAN_TRI_KINH_DOANH';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'TAI_CHINH_NGAN_HANG';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Mức 100% học phí học kỳ I', N'Miễn 100% học phí học kỳ I năm thứ nhất', N'Tổng điểm thi tốt nghiệp THPT đạt từ 27.0 điểm trở lên (không tính điểm ưu tiên)');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Mức 50% học phí học kỳ I', N'Miễn 50% học phí học kỳ I năm thứ nhất', N'Tổng điểm thi tốt nghiệp THPT đạt từ 25.0 đến dưới 27.0 điểm (không tính điểm ưu tiên)');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, 25.0, 1, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'kinh_te_quan_ly', N'hoc_phi', N'- Thí sinh trúng tuyển nhập học chính quy tại Trường ĐH Kinh tế – ĐH Huế.
- Đạt tổng điểm 3 môn thi tốt nghiệp THPT theo tổ hợp xét tuyển từ 25.0 điểm trở lên (không cộng điểm ưu tiên).');

-- [07] Chính sách hỗ trợ SV Sư phạm (Nghị định 116) & Học bổng tài trợ – ĐH Sư phạm, ĐH Huế
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Chính sách hỗ trợ SV Sư phạm (Nghị định 116) & Học bổng tài trợ – ĐH Sư phạm, ĐH Huế', N'2025-2026', N'Ngân sách Nhà nước & Quỹ học bổng đối tác tại Trường ĐH Sư phạm – ĐH Huế', N'specific_universities', N'specific_majors', N'100% học phí + 3,63 triệu/tháng (NĐ 116) & các quỹ học bổng khuyến học', N'offline_school_ctsv', NULL, NULL, N'https://tuyensinh.dhsphue.edu.vn/Upload/Files/2025-08-14_RAIOOFMJALT.pdf', N'verified', N'domestic_university', N'government_policy', N'hue_da_nang_mien_trung', N'VN', N'chinh_sach_nha_nuoc', N'full_package', N'VND', 45000000, 52000000, 100, N'Toàn khóa chuẩn 4 năm (với NĐ 116)', N'Theo chỉ tiêu sư phạm Bộ GD&ĐT giao hàng năm', N'Đảm bảo kết quả học tập, rèn luyện theo quy chế đào tạo tín chỉ của Đại học Huế.', N'Cam kết công tác trong ngành giáo dục sau khi tốt nghiệp tối thiểu gấp 2 lần thời gian hưởng hỗ trợ theo Nghị định 116; nếu vi phạm phải bồi hoàn kinh phí.', 1, N'annual_reference', N'Chính sách hỗ trợ 100% học phí và sinh hoạt phí hàng tháng cho sinh viên sư phạm tại ĐH Sư phạm Huế – lựa chọn rất phổ biến của học sinh Quảng Trị.', N'Lựa chọn trọng điểm của đông đảo học sinh Quảng Trị theo học nhóm ngành đào tạo giáo viên tại Trường ĐH Sư phạm – ĐH Huế. Bên cạnh gói hỗ trợ 100% học phí và 3,63 triệu đồng/tháng sinh hoạt phí theo Nghị định 116, sinh viên còn có cơ hội xét thêm học bổng Khuyến khích học tập và các quỹ tài trợ quốc tế (Keidanren Nhật Bản, Nguyễn Trường Tộ). Cần đọc kỹ điều khoản cam kết công tác sau tốt nghiệp và quy định bồi hoàn trước khi ký đơn.', N'Bước 1: Nhập học chính thức các ngành đào tạo giáo viên theo giấy báo trúng tuyển của Trường ĐH Sư phạm – ĐH Huế.
Bước 2: Điền Đơn đăng ký hưởng hỗ trợ tiền đóng học phí, chi phí sinh hoạt theo Nghị định 116 và xin xác nhận gia đình.
Bước 3: Nộp trực tiếp tại Phòng Công tác Sinh viên trong thời hạn quy định đầu năm nhất để lập danh sách chi trả.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'DHS';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'SU_PHAM_TOAN';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'SU_PHAM_NGU_VAN';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'SU_PHAM_TIENG_ANH';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Chế độ Nghị định 116 (Ngành đào tạo giáo viên)', N'Hỗ trợ 100% học phí + 3,63 triệu VNĐ/tháng sinh hoạt phí (10 tháng/năm)', N'Sinh viên trúng tuyển chỉ tiêu sư phạm chính quy và ký cam kết phục vụ ngành giáo dục');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng KKHT & Tài trợ (Keidanren Nhật Bản, Nguyễn Trường Tộ...)', N'5 – 12 triệu VNĐ/suất tùy quỹ học bổng', N'Xét cho sinh viên có học lực Giỏi/Xuất sắc hoặc hoàn cảnh khó khăn vươn lên');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'su_pham_giao_duc', N'hoc_phi, sinh_hoat_phi', N'- Rất nhiều học sinh Quảng Trị theo học các ngành sư phạm tại ĐH Sư phạm Huế được hưởng trọn gói hỗ trợ học phí và 3,63 triệu/tháng sinh hoạt phí theo Nghị định 116.
- Ngoài ra sinh viên còn được xét học bổng KKHT và các quỹ học bổng quốc tế/khuyến học tại trường.');

-- [08] Học bổng Khuyến khích học tập & Cựu sinh viên hỗ trợ vượt khó – ĐH Y Dược, ĐH Huế
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Khuyến khích học tập & Cựu sinh viên hỗ trợ vượt khó – ĐH Y Dược, ĐH Huế', N'2025-2026', N'Trường Đại học Y – Dược, Đại học Huế & Mạng lưới Cựu sinh viên / Quỹ đối tác', N'specific_universities', N'specific_majors', N'Học bổng KKHT (≥ 100% học phí kỳ) & các suất vượt khó 5 – 15 triệu VNĐ', N'offline_school_ctsv', NULL, NULL, N'https://www.huemed-univ.edu.vn/tin-tuc/cong-tac-sinh-vien/trao-hoc-bong-uom-mam-nam-hoc-2025-2026-3574', N'verified', N'domestic_university', N'university', N'hue_da_nang_mien_trung', N'VN', N'khuyen_khich_ht', N'range', N'VND', 5000000, 25000000, 100, N'Xét theo học kỳ / năm học (lộ trình đào tạo 4 – 6 năm)', N'Theo quỹ KKHT của trường và các đợt tài trợ hàng năm', N'Xét định kỳ hàng học kỳ hoặc năm học dựa trên kết quả thực tế.', NULL, 1, N'annual_reference', N'Hệ thống học bổng KKHT và quỹ cựu sinh viên Y khoa Huế đồng hành cùng sinh viên ngành sức khỏe khu vực miền Trung.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'DHY';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'Y_KHOA';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'DUOC_HOC';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'DIEU_DUONG';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Khuyến khích học tập (Khá / Giỏi / Xuất sắc)', N'Tương đương 100% – 130% mức học phí chuẩn học kỳ', N'Sinh viên chính quy đạt điểm học tập và rèn luyện từ loại Khá trở lên theo hạn ngạch từng ngành');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Cựu SV Y khoa Huế, Huế Hiếu Học & Đối tác quốc tế (Operation International...)', N'5 – 15 triệu VNĐ/suất', N'Tân sinh viên, sinh viên các ngành Y, Dược, Điều dưỡng có hoàn cảnh khó khăn nỗ lực học tốt');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.5, NULL, 0, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'y_duoc_suc_khoe', N'hoc_phi, tien_mat', N'- Sinh viên hệ chính quy các ngành Y khoa, Răng Hàm Mặt, Dược học, Điều dưỡng, Kỹ thuật y học... tại ĐH Y Dược Huế.
- Xét tự động đối với học bổng KKHT theo bảng điểm kỳ; nộp đơn qua Phòng CTSV đối với các quỹ học bổng vượt khó.');

-- [09] Học bổng Cựu sinh viên Phú Thọ – Bách khoa (BKA) & Doanh nghiệp – ĐH Bách khoa TP.HCM
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Cựu sinh viên Phú Thọ – Bách khoa (BKA) & Doanh nghiệp – ĐH Bách khoa TP.HCM', N'2025-2026', N'Ban Đại diện Cựu SV Phú Thọ – Bách khoa (BKA) & Tập đoàn đối tác tại HCMUT', N'specific_universities', N'specific_majors', N'10 – 20 triệu VNĐ/suất từ mạng lưới Cựu SV BKA & Tập đoàn quốc tế', N'online_form', NULL, NULL, N'https://hcmut.edu.vn/ds-tin-tuc/223?lang=vi', N'verified', N'domestic_university', N'enterprise_foundation', N'tphcm_mien_nam', N'VN', N'doanh_nghiep_quy', N'range', N'VND', 10000000, 20000000, NULL, N'Theo đợt xét từng học kỳ / năm học', N'Hàng trăm suất mỗi năm học', N'Một số chương trình như Power On đồng hành nhiều kỳ nếu sinh viên duy trì GPA và hoàn thành cam kết rèn luyện tiếng Anh/kỹ năng.', NULL, 1, N'annual_reference', N'Thế mạnh nổi bật của ĐH Bách khoa TP.HCM với quỹ học bổng và mentoring quy mô rất lớn từ cộng đồng cựu sinh viên BKA và tập đoàn đa quốc gia.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'QSB';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'CNTT';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KY_THUAT_DIEN_DIEN_TU';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'KY_THUAT_CO_KHI';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Cựu sinh viên (Power On, Thắp sáng niềm tin, Tiếp sức tân SV...)', N'10 – 16 triệu VNĐ/suất (tương đương học phí 1 học kỳ hệ chuẩn)', N'Tân sinh viên hoặc sinh viên vượt khó học tốt, ưu tiên gắn kết mentoring cùng cựu sinh viên');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Tập đoàn quốc tế (POSCO, Pony Chung, Mitsubishi UFJ...)', N'12 – 20 triệu VNĐ/suất', N'Sinh viên các khoa kỹ thuật có GPA Giỏi/Xuất sắc, ngoại ngữ và hoạt động ngoại khóa tốt');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.8, NULL, 0, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe', N'tien_mat, hoc_phi', N'- Tân sinh viên hoặc sinh viên chính quy Trường ĐH Bách khoa – ĐHQG TP.HCM.
- Đạt tiêu chí học lực/điểm trúng tuyển hoặc hoàn cảnh gia đình khó khăn theo từng chương trình trên cổng CTSV MyBK.');

-- [10] Học bổng Tuyển sinh dành cho Tân sinh viên – Đại học Kinh tế TP.HCM (UEH)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tuyển sinh dành cho Tân sinh viên – Đại học Kinh tế TP.HCM (UEH)', N'2025-2026', N'Đại học Kinh tế TP. Hồ Chí Minh (UEH)', N'specific_universities', N'all_majors', N'50% – 150% học phí học kỳ đầu (Bán phần / Toàn phần / Xuất sắc)', N'auto_on_admission', NULL, NULL, N'https://tuyensinh.ueh.edu.vn/', N'verified', N'domestic_university', N'university', N'tphcm_mien_nam', N'VN', N'dau_vao_tsv', N'tuition_percentage', N'VND', 7500000, 22500000, 100, N'Học kỳ đầu tiên', N'Hàng trăm suất mỗi khóa tuyển sinh', NULL, NULL, 1, N'annual_reference', N'Quỹ học bổng tuyển sinh quy mô lớn của UEH trao tự động cho tân sinh viên điểm cao, có ưu đãi đặc biệt cho khối ngành công nghệ số.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'KSA';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Xuất sắc', N'150% mức học phí học kỳ đầu', N'Tân sinh viên có điểm xét tuyển đầu vào cao nhất theo phân bổ chương trình');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Toàn phần', N'100% mức học phí học kỳ đầu', N'Xét điểm từ cao xuống thấp theo phương thức, ưu tiên tỷ lệ suất cao hơn cho nhóm ngành Công nghệ & Máy tính');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 3, N'Học bổng Bán phần', N'50% mức học phí học kỳ đầu', N'Xét điểm kế tiếp theo chỉ tiêu phân bổ học bổng tuyển sinh của trường');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 1, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'kinh_te_quan_ly, ky_thuat_cong_nghe', N'hoc_phi', N'- Tân sinh viên trúng tuyển nhập học chính quy vào UEH.
- Xét tự động từ cao xuống thấp theo điểm xét tuyển (không tính điểm ưu tiên); ưu tiên tỷ lệ suất lớn cho các ngành mới thuộc lĩnh vực Công nghệ, Máy tính.');

-- [11] Học bổng Phát triển tài năng, Đối tác & Chế độ Nghị định 116 – ĐH Sư phạm TP.HCM
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Phát triển tài năng, Đối tác & Chế độ Nghị định 116 – ĐH Sư phạm TP.HCM', N'2025-2026', N'Trường Đại học Sư phạm TP. Hồ Chí Minh (HCMUE) & Ngân sách Nhà nước / Đối tác', N'specific_universities', N'all_majors', N'HB Tài năng/Đối tác 5 – 15 triệu & Chế độ NĐ 116 cho ngành Sư phạm', N'offline_school_ctsv', NULL, NULL, N'https://online.hcmue.edu.vn/TinTuc/14/9338', N'verified', N'domestic_university', N'university', N'tphcm_mien_nam', N'VN', N'tai_nang', N'range', N'VND', 5000000, 50000000, 100, N'Theo năm học hoặc toàn khóa 4 năm (với NĐ 116)', N'Theo quy định quỹ học bổng trường và chỉ tiêu Bộ GD&ĐT', N'Đạt chuẩn học lực và rèn luyện hàng kỳ theo quy chế của trường.', N'Chỉ áp dụng cam kết công tác ngành giáo dục đối với sinh viên đăng ký thụ hưởng Nghị định 116; các học bổng tài năng/AEON không ràng buộc.', 1, N'annual_reference', N'Kết hợp chế độ Nghị định 116 cho ngành sư phạm cùng các gói học bổng phát triển tài năng và AEON Nhật Bản cho sinh viên ĐH Sư phạm TP.HCM.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'SPS';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Phát triển tài năng & Học bổng đối tác (AEON Nhật Bản, TFA...)', N'5 – 15 triệu VNĐ/suất (áp dụng cho cả SV ngành sư phạm và ngoài sư phạm)', N'Tân sinh viên đầu vào xuất sắc hoặc sinh viên đang học có GPA, ngoại ngữ và hoạt động cộng đồng nổi bật');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Chính sách Nghị định 116 (riêng nhóm ngành đào tạo giáo viên)', N'100% học phí + 3,63 triệu VNĐ/tháng sinh hoạt phí', N'Trúng tuyển ngành đào tạo giáo viên chính quy và ký cam kết công tác ngành giáo dục sau tốt nghiệp');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 3.0, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'su_pham_giao_duc, da_nganh', N'hoc_phi, sinh_hoat_phi, tien_mat', N'- Sinh viên ngành đào tạo giáo viên tại HCMUE được hưởng chính sách Nghị định 116 khi đăng ký cam kết.
- Sinh viên tất cả các ngành (kể cả ngành ngoài sư phạm như Ngôn ngữ, Tâm lý, CNTT...) đều có cơ hội xét Học bổng Phát triển tài năng, KKHT và học bổng doanh nghiệp như AEON.');

-- [12] Học bổng Tân sinh viên & Quỹ hỗ trợ sinh viên Y Dược – Đại học Y Dược TP.HCM (UMP)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tân sinh viên & Quỹ hỗ trợ sinh viên Y Dược – Đại học Y Dược TP.HCM (UMP)', N'2025-2026', N'Đại học Y Dược TP. Hồ Chí Minh (UMP) & Các quỹ học bổng đồng hành', N'specific_universities', N'specific_majors', N'Hỗ trợ 25% – 100% học phí năm đầu (~15 – 80 triệu VNĐ) & quỹ vượt khó', N'offline_school_ctsv', NULL, NULL, N'https://ump.edu.vn/tuyen-sinh-dao-tao/hoc-bong/trong-nuoc/10073/thong-bao-hoc-bong-nhan-nghia-hoc-ky-ii-nam-hoc-2025-2026', N'verified', N'domestic_university', N'university', N'tphcm_mien_nam', N'VN', N'dau_vao_tsv', N'tuition_percentage', N'VND', 15000000, 80000000, 100, N'1 năm học (hoặc xét định kỳ hàng năm trong khóa 4 – 6 năm)', N'Hàng trăm suất trích từ nguồn thu học phí của trường và nhà tài trợ', N'Các năm tiếp theo sinh viên xét Học bổng KKHT hoặc học bổng tài trợ theo kết quả từng năm học.', NULL, 1, N'annual_reference', N'Chính sách học bổng đầu vào và hỗ trợ học phí trọng điểm của ĐH Y Dược TP.HCM giúp giảm áp lực học phí tự chủ cho sinh viên ngành Y – Dược.', NULL, NULL, NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'YDS';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'Y_KHOA';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'DUOC_HOC';
INSERT INTO dbo.ScholarshipMajors (ScholarshipId, MajorId) SELECT @Sid, Id FROM dbo.Majors WHERE Code = 'DIEU_DUONG';
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Tân sinh viên xuất sắc / Thủ khoa', N'25% – 100% học phí năm học đầu tiên (tương đương ~15 – 80 triệu VNĐ tùy ngành Y/RHM/Dược)', N'Tân sinh viên đạt Thủ khoa hoặc nhóm điểm trúng tuyển cao nhất, ưu tiên kết hợp xét hoàn cảnh');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng KKHT & Tài trợ (Sen Hồng, Nâng bước thủ khoa, Cựu SV Y Dược...)', N'10 – 40 triệu VNĐ/suất/năm học', N'Sinh viên các Khoa Y, Dược, RHM, YHCT, Điều dưỡng đạt học lực tốt hoặc gia đình khó khăn');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, 27.0, 1, NULL, 2.8, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'y_duoc_suc_khoe', N'hoc_phi, tien_mat', N'- Nhằm chia sẻ mức học phí tự chủ khối ngành sức khỏe, UMP trích tỷ lệ lớn nguồn thu để cấp học bổng cho tân sinh viên điểm cao, tân sinh viên khó khăn và học bổng KKHT hàng năm.
- Nhiều quỹ tài trợ riêng cho nữ sinh ngành Y (Sen Hồng) và cựu sinh viên.');

-- [13] Học bổng Tài năng toàn khóa 4 năm (Xét hồ sơ & Thi học bổng) – Đại học FPT
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tài năng toàn khóa 4 năm (Xét hồ sơ & Thi học bổng) – Đại học FPT', N'2026-2027', N'Trường Đại học FPT', N'specific_universities', N'all_majors', N'Giảm 50% – 100% học phí toàn khóa 4 năm (~140 – 290 triệu VNĐ)', N'separate_exam_dossier', N'2026-01-15', N'2026-05-31', N'https://daihoc.fpt.edu.vn/tin-noi-bat-muc-tin-tuc/truong-dai-hoc-fpt-chinh-thuc-mo-cong-dang-ky-chuong-trinh-hoc-bong-tim-kiem-nhan-tai-ky-nguyen-so/', N'verified', N'domestic_university', N'university', N'toan_quoc', N'VN', N'tai_nang', N'tuition_percentage', N'VND', 140000000, 290000000, 100, N'Toàn khóa học (4 năm)', N'Hàng nghìn suất tại các cơ sở Hà Nội, Đà Nẵng, TP.HCM, Quy Nhơn, Cần Thơ', N'Đảm bảo tiến độ học tập và điểm trung bình/kỷ luật duy trì hàng năm theo quy chế học bổng ĐH FPT.', NULL, 1, N'annual_reference', N'Học bổng 50%–100% học phí suốt 4 năm tại hệ thống ĐH FPT trên toàn quốc (có cơ sở Đà Nẵng gần Quảng Trị), mở xét sớm cho học sinh lớp 12.', N'Chương trình học bổng Nguyễn Văn Đạo / Tìm kiếm nhân tài của Trường ĐH FPT áp dụng cho tất cả các cơ sở đào tạo (gồm cơ sở Đà Nẵng rất thuận tiện cho học sinh Quảng Trị). Điểm quan trọng học sinh lớp 12 cần lưu ý là phải chủ động nộp hồ sơ hoặc đăng ký thi học bổng từ học kỳ 2 lớp 12 thay vì chờ sau kỳ thi tốt nghiệp THPT; học bổng có hiệu lực xuyên suốt chuyên ngành 4 năm nếu duy trì đúng tiến độ học tập.', N'Bước 1: Tra cứu điều kiện xét tuyển vào ĐH FPT (SchoolRank hoặc điểm thi THPT) và chọn hình thức Xét hồ sơ tài năng hoặc Thi học bổng.
Bước 2: Chuẩn bị hồ sơ gồm học bạ, minh chứng giải thưởng học thuật/văn hóa/thể thao và bài luận hoặc video giới thiệu bản thân.
Bước 3: Đăng ký và nộp hồ sơ trực tuyến trên cổng tuyển sinh ĐH FPT trước hạn chót, sau đó tham gia phỏng vấn hoặc kỳ thi học bổng theo lịch.', N'https://daihoc.fpt.edu.vn/');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'FPT';
INSERT INTO dbo.ScholarshipRounds (ScholarshipId, Name, OpenDate, CloseDate) VALUES (@Sid, N'Đợt 1 – Xét hồ sơ tài năng học sinh lớp 12', N'2026-01-15', N'2026-04-15');
INSERT INTO dbo.ScholarshipRounds (ScholarshipId, Name, OpenDate, CloseDate) VALUES (@Sid, N'Đợt 2 – Kỳ thi học bổng toàn quốc ĐH FPT', N'2026-04-16', N'2026-05-31');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng 100% học phí toàn khóa', N'Miễn 100% học phí chuyên ngành 4 năm (~280 – 290 triệu VNĐ)', N'Giải thưởng học thuật/năng khiếu xuất sắc cấp Quốc gia hoặc điểm cao nhất kỳ thi học bổng FPT');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng 50% – 70% học phí toàn khóa', N'Giảm 50% – 70% học phí chuyên ngành 4 năm (~140 – 205 triệu VNĐ)', N'Học sinh lớp 12 có thành tích học thuật, văn hóa, thể thao, cộng đồng hoặc đạt chuẩn kỳ thi học bổng');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 7.5, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'ky_thuat_cong_nghe, kinh_te_quan_ly, da_nganh', N'hoc_phi', N'- Học sinh lớp 12 đạt điều kiện xét tuyển vào ĐH FPT (theo xếp hạng SchoolRank hoặc điểm thi THPT).
- Bắt buộc nộp hồ sơ xét cấp (kèm bài luận/video giới thiệu thành tích) hoặc đăng ký dự kỳ thi học bổng riêng trước hạn chót.');

-- [14] Học bổng Tài năng (Merit-based Scholarship 50% – 100%) – Trường Đại học VinUni
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tài năng (Merit-based Scholarship 50% – 100%) – Trường Đại học VinUni', N'2026-2027', N'Trường Đại học VinUni (Tập đoàn Vingroup sáng lập)', N'specific_universities', N'all_majors', N'50% – 100% học phí toàn khóa (ngoài mức hỗ trợ 35% mặc định cho mọi SV)', N'online_form', N'2025-10-15', N'2026-05-15', N'https://vinuni.edu.vn/vi/hoc-phi-va-ho-tro-tai-chinh/', N'verified', N'domestic_university', N'university', N'ha_noi_mien_bac', N'VN', N'tai_nang', N'tuition_percentage', N'VND', 1600000000, 3200000000, 100, N'Toàn khóa đào tạo chuẩn (4 – 6 năm tùy ngành Kinh doanh/Kỹ thuật/Y khoa)', N'Xét theo chất lượng hồ sơ từng kỳ tuyển sinh', N'Duy trì điểm trung bình tích lũy (CGPA) hàng năm đạt ngưỡng quy định (thường từ 2.5 – 3.2/4.0 tùy mức học bổng) và đạt chuẩn rèn luyện.', NULL, 1, N'annual_reference', N'Học bổng tinh hoa 50%–100% học phí toàn khóa 4–6 năm tại VinUni dành cho học sinh lớp 12 xuất sắc toàn diện trên cả nước.', N'VinUni xét học bổng Tài năng (50%–100% học phí toàn khóa) song song với hồ sơ tuyển sinh theo 4 trụ cột AACC (Khả năng học thuật vượt trội, Khát vọng mãnh liệt, Tư duy sáng tạo và Bản lĩnh kiên cường). Ngoài ra, mọi sinh viên trúng tuyển hiện đều được Tập đoàn Vingroup hỗ trợ mặc định 35% học phí, nữ sinh nhóm ngành STEM có chính sách cộng thêm ưu đãi, và sinh viên khó khăn có thể nộp thêm gói Hỗ trợ tài chính (Financial Aid).', N'Bước 1: Tạo tài khoản trên cổng tuyển sinh trực tuyến của VinUni ngay từ năm lớp 12 (ưu tiên nộp đợt Sớm để tối ưu cơ hội học bổng).
Bước 2: Hoàn thiện hồ sơ gồm học bạ THPT, chứng chỉ tiếng Anh (IELTS >= 6.5 hoặc tương đương), bài luận cá nhân, thư giới thiệu và minh chứng ngoại khóa.
Bước 3: Tham gia vòng phỏng vấn trực tiếp bằng tiếng Anh với Hội đồng tuyển sinh VinUni và nhận thư báo kết quả kèm mức học bổng.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipId, UniversityId) SELECT @Sid, Id FROM dbo.Universities WHERE Code = 'VIN';
INSERT INTO dbo.ScholarshipRounds (ScholarshipId, Name, OpenDate, CloseDate) VALUES (@Sid, N'Đợt Xét tuyển Sớm (Early Admission)', N'2025-10-15', N'2026-01-15');
INSERT INTO dbo.ScholarshipRounds (ScholarshipId, Name, OpenDate, CloseDate) VALUES (@Sid, N'Đợt Xét tuyển Chính thức (Regular Admission)', N'2026-01-16', N'2026-05-15');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Toàn phần 100% & Học bổng Chủ tịch', N'100% học phí toàn khóa (Học bổng Chủ tịch hỗ trợ thêm sinh hoạt phí)', N'Ứng viên xuất sắc vượt trội toàn diện theo bộ tiêu chí AACC');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Tài năng 50% – 90%', N'50% – 90% học phí toàn khóa (có thể cộng thêm Hỗ trợ tài chính & +5% nữ sinh STEM)', N'Xét tự động trên hồ sơ ứng tuyển sớm/chính thức vào VinUni từ năm lớp 12');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.5, NULL, 6.5, 0, N'ALL', N'lop_12, tan_sinh_vien', N'ky_thuat_cong_nghe, kinh_te_quan_ly, y_duoc_suc_khoe, da_nganh', N'hoc_phi, sinh_hoat_phi', N'- Học sinh lớp 12 nộp hồ sơ ứng tuyển trực tuyến vào các viện đào tạo của VinUni (Kinh doanh, Kỹ thuật & KHMT, Khoa học Sức khỏe...).
- Đánh giá toàn diện AACC (Học thuật, Khát vọng, Sáng tạo, Cam kết) kết hợp phỏng vấn tiếng Anh.');

-- [15] Học bổng Tiếp sức đến trường – Báo Tuổi Trẻ (Áp dụng Tân sinh viên Quảng Trị)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Tiếp sức đến trường – Báo Tuổi Trẻ (Áp dụng Tân sinh viên Quảng Trị)', N'2026-2027', N'Báo Tuổi Trẻ phối hợp Tỉnh đoàn Quảng Trị & các nhà tài trợ', N'all_domestic', N'all_majors', N'15 triệu VNĐ/suất (có suất đặc biệt 50 triệu VNĐ/4 năm)', N'online_form', N'2026-08-01', N'2026-09-25', N'https://tiepsucdentruong.tuoitre.vn/', N'verified', N'domestic_external_fund', N'enterprise_foundation', N'toan_quoc', N'VN', N'vuot_kho', N'range', N'VND', 15000000, 50000000, NULL, N'1 lần đầu khóa (hoặc 4 năm với suất đặc biệt)', N'Hàng chục suất trao riêng tại khu vực Quảng Trị mỗi năm', N'Riêng suất đặc biệt 50 triệu/4 năm cần báo cáo kết quả học tập hàng năm cho ban tổ chức.', NULL, 1, N'annual_reference', N'Học bổng quỹ xã hội tiêu biểu nhất dành cho tân sinh viên vượt khó Quảng Trị, không giới hạn trường Đại học theo học.', N'Chương trình do Báo Tuổi Trẻ khởi xướng phối hợp Tỉnh đoàn Quảng Trị và Câu lạc bộ Nghĩa tình Quảng Trị tổ chức thường niên, dành riêng cho tân sinh viên có hoàn cảnh đặc biệt khó khăn (mồ côi, hộ nghèo, cha mẹ bệnh nặng) vừa trúng tuyển đại học/cao đẳng. Không giới hạn trường theo học trên cả nước; các trường hợp nghị lực đặc biệt xuất sắc có cơ hội nhận suất 50 triệu đồng suốt 4 năm.', N'Bước 1: Ngay sau khi có kết quả trúng tuyển ĐH/CĐ (tháng 8–9), chuẩn bị giấy báo trúng tuyển, thư tự thuật hoàn cảnh gia đình và xác nhận địa phương/Tỉnh đoàn.
Bước 2: Nộp hồ sơ trực tuyến tại cổng tiepsucdentruong.tuoitre.vn hoặc gửi qua Tỉnh đoàn Quảng Trị theo thông báo từng năm.
Bước 3: Phối hợp phóng viên Báo Tuổi Trẻ / cán bộ Tỉnh đoàn xác minh thực tế tại gia đình và tham dự lễ trao học bổng khu vực miền Trung.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất tiêu chuẩn', N'15 triệu VNĐ/suất (trao đầu năm học mới)', N'Tân sinh viên hoàn cảnh đặc biệt khó khăn vừa trúng tuyển ĐH/CĐ');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Suất đặc biệt toàn khóa', N'50 triệu VNĐ/4 năm học', N'Hoàn cảnh đặc biệt khó khăn, nghị lực và học lực xuất sắc được hội đồng xét chọn riêng');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 1, N'quang_tri, ALL', N'lop_12, tan_sinh_vien', N'da_nganh', N'tien_mat', N'- Học sinh lớp 12 quê Quảng Trị (hoặc các tỉnh thành có chương trình) vừa trúng tuyển vào bất kỳ trường Đại học, Cao đẳng nào.
- Gia đình đặc biệt khó khăn, nguy cơ bỏ học nếu không có kinh phí nhập học.');

-- [16] Học bổng VietSeeds hỗ trợ tài chính & Mentoring 4 năm – Quỹ VietSeeds
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng VietSeeds hỗ trợ tài chính & Mentoring 4 năm – Quỹ VietSeeds', N'2026-2027', N'Quỹ Học bổng VietSeeds (VietSeeds Foundation)', N'all_domestic', N'all_majors', N'1.200 – 1.500 USD/năm suốt 4 năm ĐH + Mentoring 1:1 & đào tạo kỹ năng', N'online_form', N'2026-07-15', N'2026-09-15', N'https://vietseeds.org/', N'verified', N'domestic_external_fund', N'enterprise_foundation', N'toan_quoc', N'VN', N'doanh_nghiep_quy', N'range', N'USD', 30000000, 38000000, NULL, N'Toàn khóa học (4 năm đại học)', N'Hàng chục suất tuyển mới mỗi mùa nhập học tại HN, Huế, TP.HCM', N'Duy trì kết quả học tập đại học tốt và tham gia đầy đủ chương trình đào tạo kỹ năng, Mentoring hàng năm của VietSeeds.', NULL, 1, N'annual_reference', N'Quỹ học bổng đồng hành toàn diện 4 năm rất nổi bật cho tân sinh viên vượt khó học tại Hà Nội, Huế và TP.HCM (gồm tài chính + Mentoring 1:1).', N'VietSeeds là quỹ phi lợi nhuận tập trung trao cơ hội đại học bình đẳng cho tân sinh viên vượt khó theo học tại 3 địa bàn: Hà Nội, Huế và TP.HCM. Điểm khác biệt lớn nhất của VietSeeds là mô hình đồng hành toàn diện suốt 4 năm: bên cạnh tài trợ 1.200–1.500 USD/năm, mỗi sinh viên đều có Mentor 1:1 kèm cặp, được học tiếng Anh, kỹ năng mềm và kết nối cơ hội thực tập.', N'Bước 1: Theo dõi đợt mở đơn tuyển sinh (thường từ tháng 7–9 hàng năm) trên website vietseeds.org khi có kết quả thi THPT.
Bước 2: Điền đơn ứng tuyển trực tuyến gồm thông tin hoàn cảnh gia đình, kết quả học tập, giấy báo trúng tuyển (tại HN, Huế hoặc TP.HCM) và các câu hỏi tự luận.
Bước 3: Tham gia vòng thẩm định hoàn cảnh thực tế và phỏng vấn trực tiếp/trực tuyến cùng Hội đồng tuyển chọn VietSeeds.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Khu vực Hà Nội & TP. Hồ Chí Minh', N'Hỗ trợ lên đến 1.500 USD/năm (~38 triệu VNĐ/năm) + Mentoring 1:1 & đào tạo kỹ năng', N'Tân sinh viên năm nhất đại học chính quy tại HN hoặc TP.HCM vượt qua vòng hồ sơ & phỏng vấn');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Khu vực Huế', N'Hỗ trợ lên đến 1.200 USD/năm (~30 triệu VNĐ/năm) + Mentoring 1:1 & đào tạo kỹ năng', N'Tân sinh viên năm nhất đại học chính quy tại Huế có hoàn cảnh khó khăn và khát vọng vươn lên');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 7.5, NULL, NULL, 1, N'ALL', N'lop_12, tan_sinh_vien', N'da_nganh', N'hoc_phi, sinh_hoat_phi, mentoring_ky_nang', N'- Học sinh vừa tốt nghiệp THPT chuẩn bị vào năm nhất ĐH chính quy tại Hà Nội, Huế hoặc TP.HCM.
- Hoàn cảnh gia đình khó khăn, học lực Khá–Giỏi, có ý chí vươn lên và tinh thần đóng góp cộng đồng.
- Vượt qua vòng hồ sơ trực tuyến, thẩm định hoàn cảnh và phỏng vấn của Quỹ VietSeeds.');

-- [17] Chương trình Học bổng & Phát triển Sinh viên VietHope (VSDP / USP)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Chương trình Học bổng & Phát triển Sinh viên VietHope (VSDP / USP)', N'2026-2027', N'Tổ chức Giáo dục Phi lợi nhuận VietHope', N'all_domestic', N'all_majors', N'Gói hỗ trợ ~1.000 – 1.450+ USD (tài chính USP + trại hè kỹ năng VSDP)', N'online_form', N'2026-08-15', N'2026-10-15', N'https://viethope.org/', N'verified', N'domestic_external_fund', N'enterprise_foundation', N'toan_quoc', N'VN', N'doanh_nghiep_quy', N'full_package', N'USD', 25000000, 37000000, NULL, N'2 – 4 năm đại học', N'Hàng trăm suất cho cụm trường đối tác tại Huế, TP.HCM, Cần Thơ', N'Hoàn thành các hoạt động phát triển kỹ năng của VSDP và duy trì kết quả học tập tốt để nhận tiếp hỗ trợ các năm sau.', NULL, 1, N'annual_reference', N'Chương trình học bổng và phát triển kỹ năng VSDP/USP của VietHope hỗ trợ tài chính kết hợp trại hè và hướng nghiệp cho tân sinh viên vượt khó.', N'Chương trình Phát triển Sinh viên VietHope (VSDP) kết hợp Học bổng Đại học (USP) hướng tới tân sinh viên năm nhất có hoàn cảnh kinh tế khó khăn tại mạng lưới các trường đại học đối tác ở Huế, TP.HCM và Cần Thơ. Học sinh Quảng Trị theo học các trường thành viên Đại học Huế là nhóm ứng viên rất thuận lợi; chương trình chú trọng song song hỗ trợ tài chính đầu khóa và trại hè phát triển kỹ năng lãnh đạo, sức khỏe tinh thần.', N'Bước 1: Kiểm tra trường đại học mình trúng tuyển có thuộc mạng lưới đối tác VietHope (cụm ĐH Huế, TP.HCM, Cần Thơ) và xem lịch mở đơn tháng 8–10.
Bước 2: Nộp hồ sơ ứng tuyển trực tuyến trên cổng VietHope (hoặc qua Phòng CTSV trường đối tác) kèm minh chứng thu nhập gia đình và bài luận.
Bước 3: Tham gia vòng phỏng vấn xét chọn và cam kết tham dự các chương trình đào tạo kỹ năng VSDP nếu trúng tuyển.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Gói hỗ trợ tài chính trực tiếp (USP)', N'Khoảng 400 USD (năm nhất) + 200 USD (năm hai nếu duy trì tốt kết quả)', N'Tân sinh viên năm nhất tại các cụm trường đối tác ở Huế, TP.HCM, Cần Thơ có hoàn cảnh khó khăn');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Gói phát triển toàn diện (VSDP)', N'Tổng giá trị tương đương 1.000 – 1.450+ USD (trại hè kỹ năng, định hướng nghề nghiệp, hỗ trợ tinh thần)', N'Đồng hành xuyên suốt hành trình đại học cùng cộng đồng VietHope');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 7.5, NULL, NULL, 1, N'ALL', N'tan_sinh_vien', N'da_nganh', N'tien_mat, sinh_hoat_phi, mentoring_ky_nang', N'- Tân sinh viên năm nhất hệ chính quy thuộc mạng lưới trường đại học đối tác của VietHope (tập trung mạnh tại Huế, TP.HCM và Cần Thơ).
- Có hoàn cảnh kinh tế khó khăn, học lực Khá–Giỏi và tinh thần cầu tiến, gắn kết cộng đồng.');

-- [18] Học bổng Khoa học Odon Vallet (Quỹ Vallet – Gặp Gỡ Việt Nam)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Khoa học Odon Vallet (Quỹ Vallet – Gặp Gỡ Việt Nam)', N'2025-2026', N'Quỹ Odon Vallet (Pháp) & Tổ chức Khoa học Gặp Gỡ Việt Nam', N'all_domestic', N'all_majors', N'15 triệu VNĐ (HS THPT) | 29 – 34 triệu VNĐ/suất (SV Đại học)', N'offline_school_ctsv', N'2026-04-01', N'2026-06-30', N'https://www.fondationvallet.org/', N'verified', N'domestic_external_fund', N'enterprise_foundation', N'toan_quoc', N'VN', N'tai_nang', N'range', N'VND', 15000000, 34000000, NULL, N'Trao 1 lần/năm học (được xét tiếp các năm sau nếu giữ thành tích)', N'Hơn 2.000 suất mỗi năm trên toàn quốc (có lễ trao lớn tại Huế, HN, TP.HCM)', NULL, NULL, 1, N'annual_reference', N'Học bổng khoa học tư nhân quy mô lớn và uy tín bậc nhất tại Việt Nam dành cho học sinh THPT xuất sắc và sinh viên đại học có thành tích học tập – NCKH nổi bật.', N'Học bổng Khoa học Odon Vallet (do Giáo sư Odon Vallet và Tổ chức Gặp Gỡ Việt Nam trao tặng) là một trong những quỹ học bổng tư nhân có quy mô lớn và danh giá nhất Việt Nam (hơn 2.000 suất/năm). Không thu hồ sơ tự do trên mạng mà xét chọn thông qua đề cử của các trường THPT Chuyên, Làng SOS, trường DTNT và Phòng Công tác Sinh viên các trường Đại học trọng điểm (có lễ trao lớn tại Huế).', N'Bước 1: Theo dõi thông báo đề cử học bổng Odon Vallet tại trường THPT Chuyên (đối với HS lớp 12) hoặc Phòng CTSV/Đoàn trường ĐH (đối với SV từ năm 2) vào tháng 4–6.
Bước 2: Nộp bảng điểm tích lũy (GPA >= 7.5/10 hoặc >= 3.0/4.0), minh chứng giải thưởng HSG hoặc công trình NCKH về trường để xét đề cử.
Bước 3: Hoàn thiện thông tin xác nhận theo danh sách được Hội đồng Gặp Gỡ Việt Nam phê duyệt và tham dự lễ trao thưởng theo khu vực.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất dành cho Sinh viên Đại học (từ năm 2) & Học viên Cao học', N'29.000.000 – 34.000.000 VNĐ/suất tiền mặt', N'GPA từ 7.5/10 (hoặc 3.0/4.0) trở lên, ưu tiên ngành KHTN – Kỹ thuật – Công nghệ và có thành tích NCKH');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Suất dành cho Học sinh THPT xuất sắc', N'15.000.000 VNĐ/suất tiền mặt', N'Học sinh xuất sắc tại các trường THPT Chuyên, Làng trẻ em SOS hoặc trường Dân tộc nội trú');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.5, 3.0, NULL, 0, N'ALL', N'lop_12, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe, da_nganh', N'tien_mat', N'- Học sinh THPT giỏi tại các trường Chuyên (VD: THPT Chuyên Lê Quý Đôn Quảng Trị), Làng SOS, DTNT.
- Sinh viên đại học từ năm thứ 2 trở lên đạt điểm trung bình ≥ 7.5/10 (hoặc ≥ 3.0/4.0), ưu tiên các ngành Khoa học Tự nhiên, Kỹ thuật – Công nghệ và có công trình nghiên cứu khoa học.');

-- [19] Học bổng Quỹ Hỗ trợ Tài năng Lương Văn Can (Bán phần & Toàn phần)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Quỹ Hỗ trợ Tài năng Lương Văn Can (Bán phần & Toàn phần)', N'2026-2027', N'Quỹ Hỗ trợ Tài năng Lương Văn Can (LVC Foundation)', N'all_domestic', N'all_majors', N'Hỗ trợ đến 100% học phí + sinh hoạt phí + ngoại ngữ & Mentoring', N'online_form', N'2026-04-01', N'2026-06-15', N'https://lvcfoundation.org.vn/', N'verified', N'domestic_external_fund', N'enterprise_foundation', N'toan_quoc', N'VN', N'doanh_nghiep_quy', N'full_package', N'VND', 15000000, 60000000, 100, N'1 năm học (được gia hạn các năm tiếp theo đến khi tốt nghiệp)', N'Hàng trăm suất trên phạm vi toàn quốc mỗi năm', N'Duy trì kết quả học tập đạt chuẩn và tham gia tích cực các lớp kỹ năng, hoạt động cộng đồng của Quỹ LVC để gia hạn hàng năm.', NULL, 1, N'annual_reference', N'Quỹ học bổng tài năng uy tín toàn quốc dành cho cả học sinh lớp 12 lẫn sinh viên đại học, tài trợ đến 100% học phí, sinh hoạt phí và chương trình cố vấn.', N'Quỹ Hỗ trợ Tài năng Lương Văn Can xét chọn độc lập trên phạm vi toàn quốc cho cả học sinh lớp 12 chuẩn bị vào đại học lẫn sinh viên đang theo học, không ràng buộc trường học. Điểm mạnh của Quỹ là gói tài trợ linh hoạt từ bán phần đến toàn phần (100% học phí + sinh hoạt phí + học ngoại ngữ) và hệ thống câu lạc bộ rèn luyện kỹ năng, tinh thần doanh nhân phụng sự.', N'Bước 1: Xem thông báo tuyển chọn thường niên (thường mở tháng 4–6) trên website lvcfoundation.org.vn.
Bước 2: Hoàn thành hồ sơ trực tuyến gồm bảng điểm, minh chứng hoạt động cộng đồng, thư giới thiệu và bài luận thể hiện mục tiêu phát triển bản thân.
Bước 3: Vượt qua vòng sơ loại hồ sơ để tham gia vòng phỏng vấn trực tiếp/trực tuyến với Hội đồng xét tuyển Quỹ Lương Văn Can.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Toàn phần Lương Văn Can', N'100% học phí + sinh hoạt phí định kỳ + hỗ trợ học ngoại ngữ + Mentoring', N'Ứng viên xuất sắc vượt qua vòng hồ sơ, bài luận và phỏng vấn, ưu tiên hoàn cảnh khó khăn');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Bán phần Lương Văn Can', N'Hỗ trợ một phần hoặc toàn phần học phí kèm chương trình đào tạo kỹ năng & cố vấn', N'Học sinh lớp 12 hoặc sinh viên ĐH chính quy học lực Giỏi/Xuất sắc, tích cực hoạt động cộng đồng');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.0, 3.2, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'da_nganh', N'hoc_phi, sinh_hoat_phi, mentoring_ky_nang', N'- Học sinh lớp 12 chuẩn bị vào đại học hoặc sinh viên đang học đại học chính quy trên toàn quốc.
- Thành tích học tập Giỏi/Xuất sắc, tích cực hoạt động xã hội – cộng đồng, mục tiêu phát triển bản thân rõ ràng.
- Ưu tiên ứng viên có hoàn cảnh kinh tế khó khăn, dân tộc thiểu số hoặc người khuyết tật.');

-- [20] Học bổng Nâng bước Thủ khoa – Báo Tiền Phong & Quỹ Hỗ trợ Tài năng trẻ VN
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Nâng bước Thủ khoa – Báo Tiền Phong & Quỹ Hỗ trợ Tài năng trẻ VN', N'2026-2027', N'Báo Tiền Phong & Quỹ Hỗ trợ Tài năng trẻ Việt Nam (TW Đoàn TNCS HCM)', N'all_domestic', N'all_majors', N'10 triệu VNĐ tiền mặt + hiện vật & giao lưu Thủ khoa toàn quốc', N'online_form', N'2026-10-01', N'2026-11-30', N'https://tienphong.vn/phat-dong-chuong-trinh-hoc-bong-nang-buoc-thu-khoa-nam-2025-post1792990.tpo', N'verified', N'domestic_external_fund', N'enterprise_foundation', N'toan_quoc', N'VN', N'vuot_kho', N'fixed_amount', N'VND', 10000000, 10000000, NULL, N'Trao 1 lần đầu khóa học', N'Hơn 100 suất trên toàn quốc mỗi năm học', NULL, NULL, 1, N'annual_reference', N'Chương trình thường niên của Báo Tiền Phong & TW Đoàn tôn vinh và tiếp sức các tân thủ khoa, sinh viên điểm cao vượt khó trên cả nước.', N'Chương trình do Báo Tiền Phong và Quỹ Hỗ trợ Tài năng trẻ Việt Nam (Trung ương Đoàn) tổ chức nhằm vinh danh và hỗ trợ các tân thủ khoa hoặc sinh viên đạt thứ hạng đầu vào rất cao nhưng có hoàn cảnh gia đình khó khăn. Thành phần đặc thù bắt buộc của hồ sơ là một bức tâm thư viết tay chia sẻ câu chuyện vượt khó và ước mơ cống hiến.', N'Bước 1: Theo dõi thông báo phát động chương trình trên Báo Tiền Phong (thường vào tháng 10–11 sau khi các trường công bố danh sách thủ khoa).
Bước 2: Chuẩn bị hồ sơ gồm giấy xác nhận thủ khoa/điểm đầu vào cao, xác nhận hoàn cảnh khó khăn và bắt buộc kèm tâm thư viết tay.
Bước 3: Gửi hồ sơ trực tuyến theo biểu mẫu của Ban tổ chức hoặc thông qua Đoàn Thanh niên/Phòng CTSV nhà trường và chờ danh sách công bố.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất Học bổng Nâng bước Thủ khoa', N'10.000.000 VNĐ tiền mặt + hiện vật + đài thọ chi phí giao lưu toàn quốc', N'Tân thủ khoa hoặc sinh viên đạt thứ hạng đầu vào cao có hoàn cảnh khó khăn');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 1, N'ALL', N'tan_sinh_vien', N'da_nganh', N'tien_mat, mentoring_ky_nang', N'- Tân thủ khoa hoặc tân sinh viên đạt thứ hạng tuyển sinh cao nhất tại các trường đại học, học viện trên cả nước.
- Gia đình thuộc diện hộ nghèo, cận nghèo, dân tộc thiểu số, vùng sâu vùng xa hoặc chịu ảnh hưởng thiên tai.
- Bắt buộc nộp kèm tâm thư viết tay chia sẻ nghị lực vượt khó và mục tiêu cống hiến.');

-- [21] Học bổng Lawrence S. Ting – Quỹ Hỗ trợ Cộng đồng Đinh Thiện Lý
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Lawrence S. Ting – Quỹ Hỗ trợ Cộng đồng Đinh Thiện Lý', N'2025-2026', N'Quỹ Hỗ trợ Cộng đồng Đinh Thiện Lý (Lawrence S. Ting Foundation)', N'all_domestic', N'all_majors', N'14 triệu VNĐ/suất/năm học (giải ngân theo từng học kỳ)', N'offline_school_ctsv', N'2025-09-01', N'2025-10-20', N'https://ump.edu.vn/tuyen-sinh-dao-tao/hoc-bong/trong-nuoc/10716/thong-bao-hoc-bong-dinh-thien-ly-nam-hoc-2026-2027', N'verified', N'domestic_external_fund', N'enterprise_foundation', N'toan_quoc', N'VN', N'doanh_nghiep_quy', N'fixed_amount', N'VND', 14000000, 14000000, NULL, N'1 năm học (giải ngân 2 kỳ/năm)', N'Phân bổ hàng năm qua các trường ĐH lớn (ĐHQG HN, ĐHQG TP.HCM, ĐH Huế, ĐH Đà Nẵng...)', N'Giải ngân theo 2 đợt mỗi năm học, yêu cầu giữ vững thành tích học tập và rèn luyện ở học kỳ tiếp theo.', NULL, 1, N'annual_reference', N'Học bổng thường niên uy tín của Quỹ Đinh Thiện Lý dành cho sinh viên đại học vượt khó học giỏi và năng nổ hoạt động cộng đồng.', N'Học bổng Lawrence S. Ting do Quỹ Hỗ trợ Cộng đồng Đinh Thiện Lý tài trợ thường niên thông qua mạng lưới các trường đại học lớn (ĐHQG Hà Nội, ĐHQG TP.HCM, ĐH Huế, ĐH Đà Nẵng, ĐH Y Dược TP.HCM...). Quỹ đề cao đồng thời cả thành tích học tập Giỏi trở lên, hoàn cảnh vượt khó và sự tham gia tích cực trong các hoạt động thiện nguyện, phục vụ cộng đồng.', N'Bước 1: Theo dõi thông báo phân bổ chỉ tiêu học bổng Đinh Thiện Lý tại Phòng CTSV trường Đại học vào đầu năm học (tháng 9–10).
Bước 2: Nộp đơn đề nghị cấp học bổng, bảng điểm năm học trước, minh chứng hoàn cảnh gia đình và giấy chứng nhận hoạt động cộng đồng tại Phòng CTSV.
Bước 3: Tham gia xét duyệt cấp trường/quỹ và nhận giải ngân theo 2 đợt trong năm học nếu duy trì tốt kết quả học kỳ.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất Học bổng Sinh viên Đại học Lawrence S. Ting', N'14.000.000 VNĐ/suất/năm học (giải ngân theo từng học kỳ)', N'Sinh viên ĐH chính quy học lực Giỏi trở lên, gia cảnh khó khăn và tích cực công tác xã hội');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 3.2, NULL, 1, N'ALL', N'sinh_vien_dai_hoc', N'da_nganh', N'tien_mat', N'- Sinh viên hệ chính quy đang học tại các trường đại học lớn đối tác của Quỹ Đinh Thiện Lý trên toàn quốc.
- Kết quả học tập và rèn luyện đạt từ loại Giỏi/Tốt trở lên, có hoàn cảnh gia đình khó khăn.
- Tích cực tham gia các hoạt động tình nguyện, công tác xã hội và phục vụ cộng đồng.');

-- [22] Học bổng Chính phủ Nhật Bản (MEXT) bậc Đại học (Sơ tuyển qua Bộ GD&ĐT / Đại sứ quán)
INSERT INTO dbo.Scholarships (Name, Season, ProviderName, UniversityScope, MajorScope, ValueText, ApplyMode, OpenDate, CloseDate, SourceUrl, Verification, Scope, ProviderType, Region, DestinationCountry, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, Duration, Quantity, RenewalCondition, ObligationCommitment, IsRecurring, Status, ShortDescription, DetailedDescription, ApplicationSteps, ApplyUrl)
VALUES (N'Học bổng Chính phủ Nhật Bản (MEXT) bậc Đại học (Sơ tuyển qua Bộ GD&ĐT / Đại sứ quán)', N'2026-2027', N'Bộ Giáo dục, Văn hóa, Thể thao, Khoa học và Công nghệ Nhật Bản (MEXT)', N'study_abroad', N'all_majors', N'100% học phí + ~117.000 JPY/tháng sinh hoạt phí + vé máy bay', N'via_embassy_org', N'2026-04-15', N'2026-05-30', N'https://www.vn.emb-japan.go.jp/itpr_ja/vn_mext.html', N'verified', N'study_abroad', N'foreign_gov_org', N'quoc_te', N'JP', N'du_hoc', N'full_package', N'JPY', 900000000, 1200000000, 100, N'5 năm (1 năm dự bị tiếng Nhật + 4 năm ĐH; ngành Y/Dược 7 năm)', N'Theo chỉ tiêu Chính phủ Nhật Bản cấp cho Việt Nam hàng năm', N'Đạt yêu cầu học tập, chuyên cần tại năm dự bị và suốt khóa đại học theo quy chế MEXT.', NULL, 1, N'annual_reference', N'Mẫu đối chứng nhóm Học bổng Du học Chính phủ toàn phần dành cho học sinh lớp 12 và sinh viên năm đầu.', N'Học bổng toàn phần uy tín nhất của Chính phủ Nhật Bản (MEXT) bậc Đại học, tài trợ 100% học phí, sinh hoạt phí khoảng 117.000 JPY/tháng và vé máy bay khứ hồi trong suốt 5 năm (gồm 1 năm học dự bị tiếng Nhật; riêng khối Y/Dược 7 năm). Học sinh lớp 12 cần chuẩn bị sớm ngay từ đầu năm học cuối cấp vì lịch nộp hồ sơ sơ tuyển diễn ra vào tháng 4–5 hàng năm và phải trải qua kỳ thi viết các môn văn hóa (Toán, Tiếng Anh/Tiếng Nhật, Lý/Hóa/Sinh tùy khối).', N'Bước 1: Tải bộ mẫu hồ sơ MEXT bậc Đại học trên cổng Đại sứ quán Nhật Bản tại Việt Nam (vn.emb-japan.go.jp) khi mở đợt tháng 4–5.
Bước 2: Hoàn thiện hồ sơ bản cứng bằng tiếng Anh/tiếng Nhật (đơn đăng ký, học bạ THPT, thư giới thiệu, giấy khám sức khỏe) và gửi về Đại sứ quán/Tổng Lãnh sự quán.
Bước 3: Tham dự kỳ thi viết học thuật và vòng phỏng vấn tại Hà Nội hoặc TP.HCM; ứng viên đạt sơ tuyển được đề cử sang MEXT Nhật Bản xét duyệt chính thức.', NULL);
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipId, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Gói học bổng toàn phần MEXT bậc Đại học', N'100% học phí + Sinh hoạt phí ~117.000 JPY/tháng + Vé máy bay khứ hồi', N'Vượt qua vòng sơ tuyển hồ sơ, thi viết và phỏng vấn của Đại sứ quán Nhật Bản tại Việt Nam');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipId, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.0, 3.2, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe, kinh_te_quan_ly, y_duoc_suc_khoe, da_nganh', N'hoc_phi, sinh_hoat_phi, ve_may_bay', N'- Học sinh lớp 12 tốt nghiệp THPT hoặc sinh viên năm 1–2 trong độ tuổi quy định, học lực giỏi và sức khỏe tốt.
- Vượt qua vòng sơ tuyển hồ sơ (tháng 4–5 hàng năm), kỳ thi viết các môn văn hóa/ngoại ngữ và phỏng vấn.');

-- Dữ liệu mẫu kiểm thử bảng ScholarshipReports (người dùng báo cập nhật thông tin)
INSERT INTO dbo.ScholarshipReports (ScholarshipId, Reason, Message) VALUES
    (6, 'new_season_notice', N'Trường ĐH Kinh tế Huế sắp công bố Đề án tuyển sinh mùa 2026-2027, nhờ admin cập nhật mức điểm mới.'),
    (16, 'expired_deadline', N'Cổng nộp hồ sơ VietSeeds mùa cũ đã đóng, vui lòng kiểm tra ngày mở đợt mới tháng 7.');
GO

-- ============================================================================
-- 6. CÁC TRUY VẤN DEMO KIỂM THỬ NHANH (CHẠY TRỰC TIẾP TRONG BUỔI HỌP 03/01)
-- ============================================================================

-- Demo 1: Thống kê độ phủ 22 bản ghi mẫu theo Phạm vi trường (UniversityScope) & Trạng thái xác minh (Verification)
SELECT UniversityScope, MajorScope, COUNT(*) AS SoLuongMau,
       SUM(CASE WHEN Verification = 'verified' THEN 1 ELSE 0 END) AS DaXacMinh
FROM dbo.Scholarships
GROUP BY UniversityScope, MajorScope;

-- Demo 2: Gợi ý học bổng theo Trường + Ngành (kết hợp bảng nối ScholarshipUniversities & ScholarshipMajors của PM)
SELECT s.Id, s.Name, s.ValueText, s.Duration, u.Code AS MaTruong, m.Name AS NganhApDung
FROM dbo.Scholarships s
LEFT JOIN dbo.ScholarshipUniversities su ON su.ScholarshipId = s.Id
LEFT JOIN dbo.Universities u ON u.Id = su.UniversityId
LEFT JOIN dbo.ScholarshipMajors sm ON sm.ScholarshipId = s.Id
LEFT JOIN dbo.Majors m ON m.Id = sm.MajorId
WHERE s.ObligationCommitment IS NOT NULL;

-- Demo 3: Xem các học bổng có nhiều đợt nộp trong bảng ScholarshipRounds (VinUni & ĐH FPT)
SELECT s.Name AS HocBong, r.Name AS DotNop, r.OpenDate, r.CloseDate
FROM dbo.ScholarshipRounds r
JOIN dbo.Scholarships s ON s.Id = r.ScholarshipId
ORDER BY s.Id, r.OpenDate;

-- Demo 4: Kiểm thử trang chi tiết & fallback ApplyUrl -> SourceUrl kèm báo lỗi người dùng
SELECT s.Id, s.Name, s.ApplyMode,
       CASE WHEN s.DetailedDescription IS NOT NULL THEN N'Có mô tả sâu' ELSE N'Dùng khối cấu trúc' END AS CheDoMoTa,
       CASE WHEN s.ApplicationSteps IS NOT NULL THEN N'Có HD từng bước' ELSE N'Xét tự động / CTSV' END AS HuongDanApply,
       ISNULL(s.ApplyUrl, s.SourceUrl) AS LinkNopThucTe,
       (SELECT COUNT(*) FROM dbo.ScholarshipReports rep WHERE rep.ScholarshipId = s.Id) AS SoBaoLoi
FROM dbo.Scholarships s
ORDER BY s.Id;
GO
