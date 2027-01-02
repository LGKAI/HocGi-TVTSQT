-- ============================================================================
-- PROTOTYPE CSDL HỌC BỔNG HOCGI.VN — DATABASE: SCHOLARSHIPS (SQL SERVER / SSMS 20)
-- Đề xuất bởi: Team Data (Gia Khánh – Lead & Ngọc Sĩ)
-- Phối hợp chốt thiết kế Database: Team Engineer (Lead: Tiến Trình)
--
-- HƯỚNG DẪN CHẠY NHANH TRÊN SSMS 20:
--   1. Mở file này trong SSMS 20 (File -> Open -> File... -> scholarships_ssms.sql).
--   2. Nhấn F5 (Execute) để tạo CSDL SCHOLARSHIPS, 5 bảng chuẩn hóa & nạp 22 mẫu Verified.
--   3. Mở Object Explorer -> Databases -> SCHOLARSHIPS -> Database Diagrams
--      -> chuột phải New Database Diagram -> Chọn cả 5 bảng -> Add để xuất Lược đồ ERD.
--   4. (Tùy chọn) Nếu đã tạo CSDL cũ HOC_BONG trước đó, có thể xóa bằng:
--      USE master; ALTER DATABASE HOC_BONG SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE HOC_BONG;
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

-- Dọn bảng cũ theo đúng thứ tự ràng buộc khóa ngoại (an toàn khi chạy lại script nhiều lần)
IF OBJECT_ID(N'dbo.ScholarshipValueTiers', N'U') IS NOT NULL DROP TABLE dbo.ScholarshipValueTiers;
IF OBJECT_ID(N'dbo.ScholarshipEligibility', N'U') IS NOT NULL DROP TABLE dbo.ScholarshipEligibility;
IF OBJECT_ID(N'dbo.ScholarshipUniversities', N'U') IS NOT NULL DROP TABLE dbo.ScholarshipUniversities;
IF OBJECT_ID(N'dbo.Scholarships', N'U') IS NOT NULL DROP TABLE dbo.Scholarships;
IF OBJECT_ID(N'dbo.Universities', N'U') IS NOT NULL DROP TABLE dbo.Universities;
GO

-- ============================================================================
-- 1. TẠO 5 BẢNG CHUẨN HÓA (QUAN HỆ N-N LINH HOẠT + BẬC THƯỞNG + ĐIỀU KIỆN)
-- ============================================================================

-- Bảng 1: Danh mục Trường Đại học (khớp mã tuyển sinh Bộ GD&ĐT trên hocgi.vn)
CREATE TABLE dbo.Universities (
    UniversityCode   VARCHAR(10)   NOT NULL CONSTRAINT PK_Universities PRIMARY KEY, -- Mã trường tuyển sinh Bộ GD&ĐT (VD: BKA, DDK, DHK, FPT, VIN)
    UniversityName   NVARCHAR(200) NOT NULL,                                        -- Tên đầy đủ chính thức của trường Đại học
    Region           VARCHAR(40)   NOT NULL,                                        -- Khu vực địa lý (ha_noi_mien_bac | hue_da_nang_mien_trung | tphcm_mien_nam | toan_quoc)
    InstitutionType  VARCHAR(20)   NOT NULL,                                        -- Loại hình đào tạo (cong_lap: Công lập | tu_thuc: Tư thục)
    WebsiteUrl       NVARCHAR(300) NULL                                             -- Địa chỉ cổng thông tin chính thức (.edu.vn) của trường
);
GO

-- Bảng 2: Bảng lõi Học bổng (lưu thông tin định danh, giá trị, ràng buộc & kiểm chứng QA)
CREATE TABLE dbo.Scholarships (
    ScholarshipID         INT            IDENTITY(1,1) NOT NULL CONSTRAINT PK_Scholarships PRIMARY KEY,          -- Mã định danh tự tăng (Khóa chính)
    Slug                  NVARCHAR(180)  NOT NULL CONSTRAINT UQ_Scholarships_Slug UNIQUE,                        -- Đường dẫn định danh duy nhất (kebab-case), làm khóa Bulk Upsert chống trùng
    Title                 NVARCHAR(200)  NOT NULL,                                                               -- Tên chuẩn hóa của chương trình học bổng hiển thị trên UI
    Scope                 VARCHAR(40)    NOT NULL,                                                               -- Phạm vi nguồn cấp (domestic_university | domestic_external_fund | study_abroad)
    ProviderType          VARCHAR(40)    NOT NULL,                                                               -- Loại đơn vị tài trợ (university | government_policy | enterprise_foundation | foreign_gov_org)
    ProviderName          NVARCHAR(250)  NOT NULL,                                                               -- Tên chính thức của trường / quỹ / tổ chức / chính phủ cấp học bổng
    AppliesToAllUnis      BIT            NOT NULL CONSTRAINT DF_Scholarships_AllUnis DEFAULT (0),                -- Cờ áp dụng mọi trường ĐH trong nước (1 = Có, dùng cho 7 Quỹ độc lập; 0 = Không)
    Region                VARCHAR(40)    NOT NULL,                                                               -- Khu vực áp dụng (ha_noi_mien_bac | hue_da_nang_mien_trung | tphcm_mien_nam | toan_quoc | quoc_te)
    DestinationCountry    CHAR(2)        NOT NULL CONSTRAINT DF_Scholarships_Country DEFAULT ('VN'),             -- Mã quốc gia học tập theo chuẩn ISO-2 (VN, JP, KR...)
    AcademicYear          VARCHAR(20)    NOT NULL,                                                               -- Năm học ghi nhận trên thông báo nguồn (VD: 2025-2026, 2026-2027)
    ScholarshipType       VARCHAR(40)    NOT NULL,                                                               -- Phân loại học bổng (dau_vao_tsv | tai_nang | khuyen_khich_ht | vuot_kho | chinh_sach_nha_nuoc | doanh_nghiep_quy | du_hoc)
    ValueType             VARCHAR(40)    NOT NULL,                                                               -- Cách tính giá trị (tuition_percentage | fixed_amount | monthly_stipend | full_package | range)
    Currency              VARCHAR(10)    NOT NULL CONSTRAINT DF_Scholarships_Currency DEFAULT ('VND'),           -- Đơn vị tiền tệ gốc trên văn bản nguồn (VND, USD, JPY...)
    ValueMinVND           BIGINT         NULL,                                                                   -- Giá trị tối thiểu quy đổi VNĐ (dùng để lọc khoảng tiền & sắp xếp)
    ValueMaxVND           BIGINT         NULL,                                                                   -- Giá trị tối đa quy đổi VNĐ (dùng để lọc khoảng tiền & sắp xếp)
    TuitionCoveragePct    TINYINT        NULL CONSTRAINT CK_Scholarships_Pct CHECK (TuitionCoveragePct BETWEEN 0 AND 100), -- Tỷ lệ miễn giảm học phí tối đa (0% - 100%)
    ValueDisplayText      NVARCHAR(160)  NOT NULL,                                                               -- Chuỗi tóm tắt giá trị ngắn gọn hiển thị trực tiếp trên thẻ Card UI
    Duration              NVARCHAR(120)  NOT NULL,                                                               -- Thời hạn hưởng học bổng (VD: 1 học kỳ, 1 năm học, Toàn khóa 4-6 năm)
    Quantity              NVARCHAR(160)  NULL,                                                                   -- Số lượng suất học bổng / quy mô quỹ công bố
    RenewalCondition      NVARCHAR(500)  NULL,                                                                   -- Điều kiện duy trì học bổng các kỳ/năm tiếp theo (GPA, điểm rèn luyện...)
    ObligationCommitment  NVARCHAR(500)  NULL,                                                                   -- Cam kết phục vụ hoặc bồi hoàn sau tốt nghiệp (bắt buộc ghi rõ với Nghị định 116)
    ApplicationMethod     VARCHAR(40)    NOT NULL,                                                               -- Phương thức nộp hồ sơ (auto_on_admission | online_form | offline_school_ctsv | separate_exam_dossier | via_embassy_org)
    OpenDate              DATE           NULL,                                                                   -- Ngày mở cổng nhận hồ sơ (chuẩn ISO YYYY-MM-DD, NULL nếu chưa công bố đợt mới)
    DeadlineDate          DATE           NULL,                                                                   -- Hạn chót nộp hồ sơ (chuẩn ISO YYYY-MM-DD, dùng để lọc học bổng sắp hết hạn)
    IsRecurring           BIT            NOT NULL CONSTRAINT DF_Scholarships_Recurring DEFAULT (1),              -- Đánh dấu học bổng duy trì thường niên hàng năm (1 = Thường niên | 0 = Một lần)
    Status                VARCHAR(30)    NOT NULL,                                                               -- Trạng thái đợt tuyển (open | upcoming | closed | annual_reference: Tham khảo năm gần nhất)
    ShortDescription      NVARCHAR(400)  NOT NULL,                                                               -- Mô tả tóm tắt ngắn gọn 1-2 câu hiển thị trên trang danh sách
    SourceUrl             NVARCHAR(500)  NOT NULL,                                                               -- Đường dẫn nguồn chính thống Cấp 1-3 để người dùng đối chiếu trực tiếp
    SourceType            VARCHAR(40)    NOT NULL,                                                               -- Phân hạng loại nguồn (official_website | admission_scheme_pdf | government_decree | gov_embassy_portal)
    VerifiedBy            NVARCHAR(60)   NOT NULL,                                                               -- Thành viên thực hiện kiểm duyệt chéo 4 mắt (Gia Khánh hoặc Ngọc Sĩ)
    VerifiedAt            DATE           NOT NULL,                                                               -- Ngày hoàn tất kiểm chứng chéo Gate 2 (S-V-C-A)
    ReviewStatus          VARCHAR(20)    NOT NULL CONSTRAINT DF_Scholarships_Review DEFAULT ('verified')         -- Trạng thái vòng đời kiểm duyệt (draft | verified | published | archived)
);
GO

-- Bảng 3: Bảng trung gian quan hệ Nhiều - Nhiều (N-N) giữa Học bổng và Trường Đại học
CREATE TABLE dbo.ScholarshipUniversities (
    ScholarshipID   INT         NOT NULL, -- Khóa ngoại trỏ về bảng dbo.Scholarships
    UniversityCode  VARCHAR(10) NOT NULL, -- Khóa ngoại trỏ về bảng dbo.Universities (Mã trường áp dụng)
    CONSTRAINT PK_ScholarshipUniversities PRIMARY KEY (ScholarshipID, UniversityCode),
    CONSTRAINT FK_SU_Scholarships FOREIGN KEY (ScholarshipID)  REFERENCES dbo.Scholarships(ScholarshipID) ON DELETE CASCADE,
    CONSTRAINT FK_SU_Universities FOREIGN KEY (UniversityCode) REFERENCES dbo.Universities(UniversityCode)
);
GO

-- Bảng 4: Chi tiết các bậc mức thưởng (1-N) cho các chương trình có nhiều mức (VD: 50% / 70% / 100%)
CREATE TABLE dbo.ScholarshipValueTiers (
    TierID         INT            IDENTITY(1,1) NOT NULL CONSTRAINT PK_ScholarshipValueTiers PRIMARY KEY, -- Mã định danh tự tăng của từng bậc học bổng
    ScholarshipID  INT            NOT NULL,                                                               -- Khóa ngoại trỏ về bảng dbo.Scholarships
    TierOrder      TINYINT        NOT NULL,                                                               -- Thứ tự hiển thị bậc thưởng từ cao xuống thấp (1, 2, 3...)
    TierName       NVARCHAR(180)  NOT NULL,                                                               -- Tên bậc học bổng (VD: Toàn phần, Bán phần, Xuất sắc, Thủ khoa...)
    ValueText      NVARCHAR(250)  NOT NULL,                                                               -- Mức giá trị cụ thể của bậc thưởng này
    ConditionText  NVARCHAR(400)  NOT NULL,                                                               -- Điều kiện riêng tương ứng để đạt bậc thưởng này
    CONSTRAINT FK_Tiers_Scholarships FOREIGN KEY (ScholarshipID) REFERENCES dbo.Scholarships(ScholarshipID) ON DELETE CASCADE
);
GO

-- Bảng 5: Điều kiện xét duyệt có cấu trúc (1-1) phục vụ Bộ lọc nâng cao & Thuật toán Suggest Engine 2 tầng
CREATE TABLE dbo.ScholarshipEligibility (
    EligibilityID         INT            IDENTITY(1,1) NOT NULL CONSTRAINT PK_ScholarshipEligibility PRIMARY KEY, -- Mã định danh tự tăng bản ghi điều kiện
    ScholarshipID         INT            NOT NULL CONSTRAINT UQ_Eligibility_Scholarship UNIQUE,                   -- Khóa ngoại duy nhất (quan hệ 1-1) trỏ về bảng dbo.Scholarships
    MinThptScore          DECIMAL(4,2)   NULL,                                                                    -- Ngưỡng điểm thi tốt nghiệp THPT tối thiểu thang 30 (NULL nếu không yêu cầu)
    ExcludesPriorityBonus BIT            NOT NULL CONSTRAINT DF_Elig_ExclPriority DEFAULT (0),                    -- Cờ KHÔNG tính điểm ưu tiên khu vực/đối tượng (1 = Không cộng điểm ưu tiên)
    MinHsGpa10            DECIMAL(4,2)   NULL,                                                                    -- Ngưỡng điểm trung bình học bạ THPT tối thiểu thang 10
    MinUniGpa4            DECIMAL(3,2)   NULL,                                                                    -- Ngưỡng GPA đại học tối thiểu thang 4.0 (áp dụng cho SV đang học)
    IeltsMin              DECIMAL(3,1)   NULL,                                                                    -- Ngưỡng chứng chỉ tiếng Anh IELTS tối thiểu
    RequiresFinancialNeed BIT            NOT NULL CONSTRAINT DF_Elig_FinNeed DEFAULT (0),                         -- Cờ yêu cầu hoàn cảnh khó khăn / hộ nghèo / cận nghèo (1 = Bắt buộc)
    AllowedProvinces      NVARCHAR(300)  NULL,                                                                    -- Danh sách tỉnh/thành phố giới hạn được nộp đơn (NULL nếu mở toàn quốc)
    TargetStages          NVARCHAR(200)  NOT NULL,                                                                -- Giai đoạn người học phù hợp (lop_12, tan_sinh_vien, sinh_vien_dai_hoc)
    AcademicFields        NVARCHAR(300)  NOT NULL,                                                                -- Nhóm khối ngành áp dụng (ky_thuat_cong_nghe, kinh_te_quan_ly, su_pham_giao_duc, y_duoc_suc_khoe, da_nganh)
    Benefits              NVARCHAR(300)  NOT NULL,                                                                -- Các nhóm quyền lợi đi kèm (hoc_phi, sinh_hoat_phi, tien_mat, ky_tuc_xa, ve_may_bay, mentoring_ky_nang)
    EligibilitySummary    NVARCHAR(1000) NOT NULL,                                                                -- Bản tóm tắt điều kiện dễ hiểu hiển thị cho học sinh & phụ huynh
    CONSTRAINT FK_Elig_Scholarships FOREIGN KEY (ScholarshipID) REFERENCES dbo.Scholarships(ScholarshipID) ON DELETE CASCADE
);
GO

-- Đánh Index tối ưu tốc độ truy vấn cho Bộ lọc chính & Suggest Engine trên hocgi.vn
CREATE INDEX IX_Scholarships_ScopeRegionStatus ON dbo.Scholarships (Scope, Region, Status);
CREATE INDEX IX_Scholarships_ValueRange        ON dbo.Scholarships (ValueMinVND, ValueMaxVND);
CREATE INDEX IX_Scholarships_Deadline          ON dbo.Scholarships (DeadlineDate);
GO

-- ============================================================================
-- 2. NẠP DỮ LIỆU MẪU: 14 TRƯỜNG ĐẠI HỌC (3 MIỀN x 4 KHỐI + VINUNI & ĐH FPT)
-- ============================================================================

INSERT INTO dbo.Universities (UniversityCode, UniversityName, Region, InstitutionType, WebsiteUrl) VALUES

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

-- ============================================================================
-- 3. NẠP TRỌN BỘ 22 BẢN GHI HỌC BỔNG MẪU CHÍNH THỐNG (100% VERIFIED)
-- ============================================================================
DECLARE @Sid INT;

-- [01] Học bổng Trần Đại Nghĩa hỗ trợ sinh viên vượt khó – Đại học Bách khoa Hà Nội (HUST)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'hust-hoc-bong-tran-dai-nghia-ho-tro-sinh-vien-vuot-kho', N'Học bổng Trần Đại Nghĩa hỗ trợ sinh viên vượt khó – Đại học Bách khoa Hà Nội (HUST)', N'domestic_university', N'university', N'Đại học Bách khoa Hà Nội (HUST)', 0, N'ha_noi_mien_bac', N'VN', N'2025-2026', N'vuot_kho', N'tuition_percentage', N'VND', 7500000, 18000000, 100, N'Hỗ trợ 50% – 100% học phí học kỳ cho sinh viên vượt khó', N'Xét cấp theo từng học kỳ', N'Theo quỹ học bổng Trần Đại Nghĩa hàng kỳ của HUST', N'Sinh viên đăng ký xét lại theo từng học kỳ và phải duy trì chuẩn điểm học tập, rèn luyện của trường.', NULL, N'online_form', NULL, NULL, 1, N'annual_reference', N'Quỹ học bổng truyền thống tiêu biểu của ĐH Bách khoa Hà Nội hỗ trợ 50%–100% học phí cho tân sinh viên và sinh viên khó khăn học tốt.', N'https://ctsv.hust.edu.vn/so-tay-sv/61/hoc-bong', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'BKA');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Mức 100% học phí học kỳ', N'Hỗ trợ 100% học phí học kỳ xét cấp', N'Sinh viên thuộc hộ nghèo, cận nghèo hoặc hoàn cảnh đặc biệt khó khăn đạt chuẩn học tập và rèn luyện');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Mức 50% học phí học kỳ', N'Hỗ trợ 50% học phí học kỳ xét cấp', N'Sinh viên gia đình khó khăn hoặc gặp biến cố kinh tế đột xuất có ý chí vươn lên trong học tập');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.0, NULL, 1, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe', N'hoc_phi', N'- Tân sinh viên hoặc sinh viên hệ đại học chính quy tại ĐH Bách khoa Hà Nội thuộc diện hộ nghèo, cận nghèo hoặc hoàn cảnh kinh tế đặc biệt khó khăn.
- Có kết quả học tập, điểm rèn luyện đạt ngưỡng quy định và chưa nhận học bổng tương đương trong cùng kỳ.');

-- [02] Học bổng Khuyến khích học tập (KKHT) hàng kỳ – Đại học Kinh tế Quốc dân (NEU)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'neu-hoc-bong-khuyen-khich-hoc-tap-sinh-vien', N'Học bổng Khuyến khích học tập (KKHT) hàng kỳ – Đại học Kinh tế Quốc dân (NEU)', N'domestic_university', N'university', N'Đại học Kinh tế Quốc dân (NEU)', 0, N'ha_noi_mien_bac', N'VN', N'2025-2026', N'khuyen_khich_ht', N'tuition_percentage', N'VND', 9000000, 18000000, 100, N'Tương đương ≥ 100% khung học phí chuẩn kỳ (Khá / Giỏi / Xuất sắc)', N'Xét cấp theo từng học kỳ', N'Theo quỹ KKHT phân bổ từng ngành/khóa', N'Xét lại độc lập mỗi học kỳ dựa trên kết quả của học kỳ liền trước.', NULL, N'auto_on_admission', NULL, NULL, 1, N'annual_reference', N'Học bổng KKHT hàng kỳ tại ĐH Kinh tế Quốc dân với quy định rõ về số tín chỉ tối thiểu và điểm thi học phần lần đầu.', N'https://phongctctqlsv.neu.edu.vn/vi/quy-che-quy-dinh-cua-dai-hoc-2439/huong-dan-quy-trinh-bieu-mau-va-giai-dap-cac-van-de-hoc-vu-trong-cong-tac-quan-ly-sinh-vien', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'KHA');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng loại Xuất sắc', N'Cao hơn mức Giỏi theo khung quỹ KKHT của trường', N'Điểm trung bình học tập và điểm rèn luyện đều đạt loại Xuất sắc');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng loại Giỏi', N'Cao hơn mức Khá theo khung quỹ KKHT', N'Điểm học tập từ loại Giỏi và điểm rèn luyện từ loại Tốt trở lên');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 3, N'Học bổng loại Khá', N'Bằng mức sàn học phí chuẩn của ngành/chương trình trong kỳ', N'Điểm học tập và rèn luyện đạt từ loại Khá trở lên, xét từ cao xuống thấp theo hạn ngạch ngành');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.5, NULL, 0, N'ALL', N'sinh_vien_dai_hoc', N'kinh_te_quan_ly', N'hoc_phi', N'- Sinh viên chính quy tích lũy đủ tín chỉ tối thiểu trong kỳ (HK1 năm nhất ≥ 9 tín chỉ, các kỳ sau ≥ 15 tín chỉ, không tính GDTC/GDQP).
- Điểm học phần tính lần 1 đạt từ loại Khá trở lên, không có môn trượt và không bị kỷ luật.');

-- [03] Hỗ trợ 100% học phí & 3,63 triệu/tháng cho SV Sư phạm (Nghị định 116) – ĐH Sư phạm Hà Nội
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'hnue-chinh-sach-ho-tro-sinh-vien-su-pham-nghi-dinh-116', N'Hỗ trợ 100% học phí & 3,63 triệu/tháng cho SV Sư phạm (Nghị định 116) – ĐH Sư phạm Hà Nội', N'domestic_university', N'government_policy', N'Ngân sách Nhà nước thực hiện tại Trường Đại học Sư phạm Hà Nội (HNUE)', 0, N'ha_noi_mien_bac', N'VN', N'2025-2026', N'chinh_sach_nha_nuoc', N'full_package', N'VND', 45000000, 55000000, 100, N'100% học phí + 3,63 triệu VNĐ/tháng sinh hoạt phí (tối đa 10 tháng/năm)', N'Toàn khóa đào tạo chuẩn (4 năm)', N'Theo chỉ tiêu đào tạo sư phạm Bộ GD&ĐT giao và đặt hàng địa phương', N'Đảm bảo tiến độ học tập, không bị kỷ luật buộc thôi học hoặc tự ý bỏ học giữa chừng.', N'Phải công tác trong ngành giáo dục sau khi tốt nghiệp với thời gian tối thiểu gấp 2 lần thời gian hưởng hỗ trợ (kể từ trong vòng 2 năm sau quyết định tốt nghiệp); nếu không thực hiện đúng phải bồi hoàn kinh phí.', N'offline_school_ctsv', NULL, NULL, 1, N'annual_reference', N'Chính sách hỗ trợ đặc thù lớn nhất của Nhà nước cho sinh viên ngành đào tạo giáo viên tại ĐH Sư phạm Hà Nội, đi kèm cam kết công tác sau tốt nghiệp.', N'https://hnue.edu.vn/tin-tuc/10369/thong-bao-ve-viec-dang-ky-nhan-ho-tro-va-cam-ket-phuc-vu-trong-nganh-giao-duc-theo-nghi-dinh-1162020nd-cp-cua-chinh-phu-doi-voi-sinh-vien-k73-theo-chi-tieu-dat-hang-cua-tinh-bac-kan.html', N'government_decree', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'SPH');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Hỗ trợ tiền đóng học phí', N'100% mức thu học phí chính quy của ngành đào tạo giáo viên', N'Trúng tuyển thuộc chỉ tiêu đào tạo giáo viên và nộp đơn cam kết theo Nghị định 116');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Hỗ trợ chi phí sinh hoạt', N'3.630.000 VNĐ/tháng (cấp tối đa 10 tháng/năm học)', N'Hưởng trong thời gian thực học chính thức tại trường, tối đa không quá thời gian đào tạo chuẩn 4 năm');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'su_pham_giao_duc', N'hoc_phi, sinh_hoat_phi', N'- Thí sinh trúng tuyển nhập học các ngành đào tạo giáo viên hệ đại học chính quy tại Trường ĐH Sư phạm Hà Nội (không áp dụng cho các ngành ngoài sư phạm).
- Tự nguyện nộp đơn đề nghị hưởng hỗ trợ và ký cam kết phục vụ trong ngành giáo dục sau tốt nghiệp.');

-- [04] Học bổng Tài trợ Y khoa & Chính sách miễn giảm học phí chuyên ngành đặc thù – ĐH Y Hà Nội
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'hmu-mien-giam-hoc-phi-chuyen-nganh-y-dac-thu-va-hoc-bong-tai-tro', N'Học bổng Tài trợ Y khoa & Chính sách miễn giảm học phí chuyên ngành đặc thù – ĐH Y Hà Nội', N'domestic_university', N'enterprise_foundation', N'Trường Đại học Y Hà Nội phối hợp Quỹ cựu SV & Đối tác Y tế (B.Braun, SympaMed...)', 0, N'ha_noi_mien_bac', N'VN', N'2025-2026', N'doanh_nghiep_quy', N'range', N'VND', 10000000, 30000000, NULL, N'10 – 30 triệu VNĐ/năm (kèm chính sách giảm 70% HP cho chuyên ngành Y đặc thù)', N'Theo từng năm học (chương trình đào tạo Y khoa 4 – 6 năm)', N'Nhiều đợt xét trong năm học qua Phòng Công tác Học viên Sinh viên', N'Xét duyệt hàng năm dựa trên bảng điểm năm học trước và hoàn cảnh thực tế.', NULL, N'offline_school_ctsv', NULL, NULL, 1, N'annual_reference', N'Các nguồn học bổng đồng hành dài hạn (B.Braun, SympaMed, Cựu SV) giúp sinh viên ĐH Y Hà Nội trang trải chi phí trong lộ trình đào tạo 4–6 năm.', N'https://hmu.edu.vn/vn/tID7235_thong-bao-hoc-bong-tinh-thuong-lan-thu-ba-nam-hoc-20252026.html', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'YHB');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng đối tác Y tế & Cựu sinh viên (B.Braun, SympaMed, Tôi yêu ĐH Y Hà Nội...)', N'10 – 30 triệu VNĐ/suất/năm học', N'Sinh viên các ngành Y khoa, Điều dưỡng, Kỹ thuật y học có học lực tốt hoặc vượt khó vươn lên');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Chính sách giảm 70% học phí chuyên ngành Y đặc thù (theo Nghị định Nhà nước)', N'Giảm 70% học phí công lập theo khung quy định', N'Áp dụng riêng cho sinh viên theo học các chuyên ngành Lao, Phong, Tâm thần, Giám định pháp y, Giải phẫu bệnh');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.8, NULL, 0, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'y_duoc_suc_khoe', N'tien_mat, hoc_phi', N'- Sinh viên hệ chính quy đang theo học tại Trường Đại học Y Hà Nội có điểm học tập và rèn luyện tốt hoặc thuộc diện gia đình khó khăn.
- Riêng sinh viên theo học các chuyên ngành đặc thù hiếm nhân lực được hưởng chế độ miễn giảm học phí theo Nghị định Nhà nước.');

-- [05] Học bổng Tuyển sinh đầu vào cho Tân sinh viên xuất sắc – ĐH Bách khoa Đà Nẵng (DUT)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'dut-hoc-bong-tuyen-sinh-tan-sinh-vien-xuat-sac', N'Học bổng Tuyển sinh đầu vào cho Tân sinh viên xuất sắc – ĐH Bách khoa Đà Nẵng (DUT)', N'domestic_university', N'university', N'Trường Đại học Bách khoa – Đại học Đà Nẵng', 0, N'hue_da_nang_mien_trung', N'VN', N'2025-2026', N'dau_vao_tsv', N'range', N'VND', 10000000, 40000000, NULL, N'10 – 40 triệu VNĐ/suất cho giải Quốc gia & Thủ khoa đầu vào', N'Năm học đầu tiên', N'Theo số lượng thí sinh đạt chuẩn hàng năm', NULL, NULL, N'auto_on_admission', NULL, NULL, 1, N'annual_reference', N'Học bổng khen thưởng đầu vào hàng năm của ĐH Bách khoa Đà Nẵng dành cho học sinh giỏi Quốc gia và Thủ khoa trúng tuyển.', N'https://tuyensinh.dut.udn.vn/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'DDK');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Thí sinh đạt giải Quốc tế / Nhất, Nhì, Ba HSG Quốc gia', N'Học bổng khuyến khích tài năng đầu vào 20 – 40 triệu VNĐ', N'Trúng tuyển thẳng và nhập học chính thức vào trường');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Thủ khoa toàn trường & Thủ khoa ngành/chương trình', N'Học bổng đầu vào 10 – 30 triệu VNĐ', N'Đạt điểm trúng tuyển cao nhất toàn trường hoặc theo từng chương trình đào tạo');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 1, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'ky_thuat_cong_nghe', N'tien_mat, hoc_phi', N'- Thí sinh đạt giải Quốc tế hoặc giải Nhất, Nhì, Ba kỳ thi HSG Quốc gia trúng tuyển nhập học.
- Thí sinh đạt danh hiệu Thủ khoa toàn trường hoặc Thủ khoa chương trình đào tạo.');

-- [06] Học bổng Tân sinh viên theo điểm thi tốt nghiệp THPT – ĐH Kinh tế Huế (HCE)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'hce-hoc-bong-tan-sinh-vien-diem-thi-thpt', N'Học bổng Tân sinh viên theo điểm thi tốt nghiệp THPT – ĐH Kinh tế Huế (HCE)', N'domestic_university', N'university', N'Trường Đại học Kinh tế – Đại học Huế', 0, N'hue_da_nang_mien_trung', N'VN', N'2025-2026', N'dau_vao_tsv', N'tuition_percentage', N'VND', 4000000, 10000000, 100, N'Miễn 50% – 100% học phí học kỳ I (khi đạt từ 25.0 điểm THPT)', N'1 học kỳ (Học kỳ I năm nhất)', N'Theo tiêu chuẩn điểm đầu vào', NULL, NULL, N'auto_on_admission', NULL, NULL, 1, N'annual_reference', N'Chính sách miễn 50%–100% học phí kỳ đầu cho tân sinh viên ĐH Kinh tế Huế đạt điểm thi THPT cao.', N'https://tuyensinh.hce.edu.vn/', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'DHK');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Mức 100% học phí học kỳ I', N'Miễn 100% học phí học kỳ I năm thứ nhất', N'Tổng điểm thi tốt nghiệp THPT đạt từ 27.0 điểm trở lên (không tính điểm ưu tiên)');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Mức 50% học phí học kỳ I', N'Miễn 50% học phí học kỳ I năm thứ nhất', N'Tổng điểm thi tốt nghiệp THPT đạt từ 25.0 đến dưới 27.0 điểm (không tính điểm ưu tiên)');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, 25.0, 1, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'kinh_te_quan_ly', N'hoc_phi', N'- Thí sinh trúng tuyển nhập học chính quy tại Trường ĐH Kinh tế – ĐH Huế.
- Đạt tổng điểm 3 môn thi tốt nghiệp THPT theo tổ hợp xét tuyển từ 25.0 điểm trở lên (không cộng điểm ưu tiên).');

-- [07] Chính sách hỗ trợ SV Sư phạm (Nghị định 116) & Học bổng tài trợ – ĐH Sư phạm, ĐH Huế
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'dhs-chinh-sach-nghi-dinh-116-va-hoc-bong-khuyen-hoc-su-pham-hue', N'Chính sách hỗ trợ SV Sư phạm (Nghị định 116) & Học bổng tài trợ – ĐH Sư phạm, ĐH Huế', N'domestic_university', N'government_policy', N'Ngân sách Nhà nước & Quỹ học bổng đối tác tại Trường ĐH Sư phạm – ĐH Huế', 0, N'hue_da_nang_mien_trung', N'VN', N'2025-2026', N'chinh_sach_nha_nuoc', N'full_package', N'VND', 45000000, 52000000, 100, N'100% học phí + 3,63 triệu/tháng (NĐ 116) & các quỹ học bổng khuyến học', N'Toàn khóa chuẩn 4 năm (với NĐ 116)', N'Theo chỉ tiêu sư phạm Bộ GD&ĐT giao hàng năm', N'Đảm bảo kết quả học tập, rèn luyện theo quy chế đào tạo tín chỉ của Đại học Huế.', N'Cam kết công tác trong ngành giáo dục sau khi tốt nghiệp tối thiểu gấp 2 lần thời gian hưởng hỗ trợ theo Nghị định 116; nếu vi phạm phải bồi hoàn kinh phí.', N'offline_school_ctsv', NULL, NULL, 1, N'annual_reference', N'Chính sách hỗ trợ 100% học phí và sinh hoạt phí hàng tháng cho sinh viên sư phạm tại ĐH Sư phạm Huế – lựa chọn rất phổ biến của học sinh Quảng Trị.', N'https://tuyensinh.dhsphue.edu.vn/Upload/Files/2025-08-14_RAIOOFMJALT.pdf', N'admission_scheme_pdf', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'DHS');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Chế độ Nghị định 116 (Ngành đào tạo giáo viên)', N'Hỗ trợ 100% học phí + 3,63 triệu VNĐ/tháng sinh hoạt phí (10 tháng/năm)', N'Sinh viên trúng tuyển chỉ tiêu sư phạm chính quy và ký cam kết phục vụ ngành giáo dục');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng KKHT & Tài trợ (Keidanren Nhật Bản, Nguyễn Trường Tộ...)', N'5 – 12 triệu VNĐ/suất tùy quỹ học bổng', N'Xét cho sinh viên có học lực Giỏi/Xuất sắc hoặc hoàn cảnh khó khăn vươn lên');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'su_pham_giao_duc', N'hoc_phi, sinh_hoat_phi', N'- Rất nhiều học sinh Quảng Trị theo học các ngành sư phạm tại ĐH Sư phạm Huế được hưởng trọn gói hỗ trợ học phí và 3,63 triệu/tháng sinh hoạt phí theo Nghị định 116.
- Ngoài ra sinh viên còn được xét học bổng KKHT và các quỹ học bổng quốc tế/khuyến học tại trường.');

-- [08] Học bổng Khuyến khích học tập & Cựu sinh viên hỗ trợ vượt khó – ĐH Y Dược, ĐH Huế
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'hue-ump-hoc-bong-kkht-va-quy-ho-tro-sinh-vien-y-duoc-hue', N'Học bổng Khuyến khích học tập & Cựu sinh viên hỗ trợ vượt khó – ĐH Y Dược, ĐH Huế', N'domestic_university', N'university', N'Trường Đại học Y – Dược, Đại học Huế & Mạng lưới Cựu sinh viên / Quỹ đối tác', 0, N'hue_da_nang_mien_trung', N'VN', N'2025-2026', N'khuyen_khich_ht', N'range', N'VND', 5000000, 25000000, 100, N'Học bổng KKHT (≥ 100% học phí kỳ) & các suất vượt khó 5 – 15 triệu VNĐ', N'Xét theo học kỳ / năm học (lộ trình đào tạo 4 – 6 năm)', N'Theo quỹ KKHT của trường và các đợt tài trợ hàng năm', N'Xét định kỳ hàng học kỳ hoặc năm học dựa trên kết quả thực tế.', NULL, N'offline_school_ctsv', NULL, NULL, 1, N'annual_reference', N'Hệ thống học bổng KKHT và quỹ cựu sinh viên Y khoa Huế đồng hành cùng sinh viên ngành sức khỏe khu vực miền Trung.', N'https://www.huemed-univ.edu.vn/tin-tuc/cong-tac-sinh-vien/trao-hoc-bong-uom-mam-nam-hoc-2025-2026-3574', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'DHY');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Khuyến khích học tập (Khá / Giỏi / Xuất sắc)', N'Tương đương 100% – 130% mức học phí chuẩn học kỳ', N'Sinh viên chính quy đạt điểm học tập và rèn luyện từ loại Khá trở lên theo hạn ngạch từng ngành');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Cựu SV Y khoa Huế, Huế Hiếu Học & Đối tác quốc tế (Operation International...)', N'5 – 15 triệu VNĐ/suất', N'Tân sinh viên, sinh viên các ngành Y, Dược, Điều dưỡng có hoàn cảnh khó khăn nỗ lực học tốt');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.5, NULL, 0, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'y_duoc_suc_khoe', N'hoc_phi, tien_mat', N'- Sinh viên hệ chính quy các ngành Y khoa, Răng Hàm Mặt, Dược học, Điều dưỡng, Kỹ thuật y học... tại ĐH Y Dược Huế.
- Xét tự động đối với học bổng KKHT theo bảng điểm kỳ; nộp đơn qua Phòng CTSV đối với các quỹ học bổng vượt khó.');

-- [09] Học bổng Cựu sinh viên Phú Thọ – Bách khoa (BKA) & Doanh nghiệp – ĐH Bách khoa TP.HCM
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'hcmut-hoc-bong-cuu-sinh-vien-bka-va-doanh-nghiep', N'Học bổng Cựu sinh viên Phú Thọ – Bách khoa (BKA) & Doanh nghiệp – ĐH Bách khoa TP.HCM', N'domestic_university', N'enterprise_foundation', N'Ban Đại diện Cựu SV Phú Thọ – Bách khoa (BKA) & Tập đoàn đối tác tại HCMUT', 0, N'tphcm_mien_nam', N'VN', N'2025-2026', N'doanh_nghiep_quy', N'range', N'VND', 10000000, 20000000, NULL, N'10 – 20 triệu VNĐ/suất từ mạng lưới Cựu SV BKA & Tập đoàn quốc tế', N'Theo đợt xét từng học kỳ / năm học', N'Hàng trăm suất mỗi năm học', N'Một số chương trình như Power On đồng hành nhiều kỳ nếu sinh viên duy trì GPA và hoàn thành cam kết rèn luyện tiếng Anh/kỹ năng.', NULL, N'online_form', NULL, NULL, 1, N'annual_reference', N'Thế mạnh nổi bật của ĐH Bách khoa TP.HCM với quỹ học bổng và mentoring quy mô rất lớn từ cộng đồng cựu sinh viên BKA và tập đoàn đa quốc gia.', N'https://hcmut.edu.vn/ds-tin-tuc/223?lang=vi', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'QSB');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Cựu sinh viên (Power On, Thắp sáng niềm tin, Tiếp sức tân SV...)', N'10 – 16 triệu VNĐ/suất (tương đương học phí 1 học kỳ hệ chuẩn)', N'Tân sinh viên hoặc sinh viên vượt khó học tốt, ưu tiên gắn kết mentoring cùng cựu sinh viên');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Tập đoàn quốc tế (POSCO, Pony Chung, Mitsubishi UFJ...)', N'12 – 20 triệu VNĐ/suất', N'Sinh viên các khoa kỹ thuật có GPA Giỏi/Xuất sắc, ngoại ngữ và hoạt động ngoại khóa tốt');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 2.8, NULL, 0, N'ALL', N'tan_sinh_vien, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe', N'tien_mat, hoc_phi', N'- Tân sinh viên hoặc sinh viên chính quy Trường ĐH Bách khoa – ĐHQG TP.HCM.
- Đạt tiêu chí học lực/điểm trúng tuyển hoặc hoàn cảnh gia đình khó khăn theo từng chương trình trên cổng CTSV MyBK.');

-- [10] Học bổng Tuyển sinh dành cho Tân sinh viên – Đại học Kinh tế TP.HCM (UEH)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'ueh-hoc-bong-tuyen-sinh-tan-sinh-vien', N'Học bổng Tuyển sinh dành cho Tân sinh viên – Đại học Kinh tế TP.HCM (UEH)', N'domestic_university', N'university', N'Đại học Kinh tế TP. Hồ Chí Minh (UEH)', 0, N'tphcm_mien_nam', N'VN', N'2025-2026', N'dau_vao_tsv', N'tuition_percentage', N'VND', 7500000, 22500000, 100, N'50% – 150% học phí học kỳ đầu (Bán phần / Toàn phần / Xuất sắc)', N'Học kỳ đầu tiên', N'Hàng trăm suất mỗi khóa tuyển sinh', NULL, NULL, N'auto_on_admission', NULL, NULL, 1, N'annual_reference', N'Quỹ học bổng tuyển sinh quy mô lớn của UEH trao tự động cho tân sinh viên điểm cao, có ưu đãi đặc biệt cho khối ngành công nghệ số.', N'https://tuyensinh.ueh.edu.vn/', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'KSA');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Xuất sắc', N'150% mức học phí học kỳ đầu', N'Tân sinh viên có điểm xét tuyển đầu vào cao nhất theo phân bổ chương trình');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Toàn phần', N'100% mức học phí học kỳ đầu', N'Xét điểm từ cao xuống thấp theo phương thức, ưu tiên tỷ lệ suất cao hơn cho nhóm ngành Công nghệ & Máy tính');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 3, N'Học bổng Bán phần', N'50% mức học phí học kỳ đầu', N'Xét điểm kế tiếp theo chỉ tiêu phân bổ học bổng tuyển sinh của trường');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 1, NULL, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'kinh_te_quan_ly, ky_thuat_cong_nghe', N'hoc_phi', N'- Tân sinh viên trúng tuyển nhập học chính quy vào UEH.
- Xét tự động từ cao xuống thấp theo điểm xét tuyển (không tính điểm ưu tiên); ưu tiên tỷ lệ suất lớn cho các ngành mới thuộc lĩnh vực Công nghệ, Máy tính.');

-- [11] Học bổng Phát triển tài năng, Đối tác & Chế độ Nghị định 116 – ĐH Sư phạm TP.HCM
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'hcmue-hoc-bong-phat-trien-tai-nang-va-nghi-dinh-116', N'Học bổng Phát triển tài năng, Đối tác & Chế độ Nghị định 116 – ĐH Sư phạm TP.HCM', N'domestic_university', N'university', N'Trường Đại học Sư phạm TP. Hồ Chí Minh (HCMUE) & Ngân sách Nhà nước / Đối tác', 0, N'tphcm_mien_nam', N'VN', N'2025-2026', N'tai_nang', N'range', N'VND', 5000000, 50000000, 100, N'HB Tài năng/Đối tác 5 – 15 triệu & Chế độ NĐ 116 cho ngành Sư phạm', N'Theo năm học hoặc toàn khóa 4 năm (với NĐ 116)', N'Theo quy định quỹ học bổng trường và chỉ tiêu Bộ GD&ĐT', N'Đạt chuẩn học lực và rèn luyện hàng kỳ theo quy chế của trường.', N'Chỉ áp dụng cam kết công tác ngành giáo dục đối với sinh viên đăng ký thụ hưởng Nghị định 116; các học bổng tài năng/AEON không ràng buộc.', N'offline_school_ctsv', NULL, NULL, 1, N'annual_reference', N'Kết hợp chế độ Nghị định 116 cho ngành sư phạm cùng các gói học bổng phát triển tài năng và AEON Nhật Bản cho sinh viên ĐH Sư phạm TP.HCM.', N'https://online.hcmue.edu.vn/TinTuc/14/9338', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'SPS');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Phát triển tài năng & Học bổng đối tác (AEON Nhật Bản, TFA...)', N'5 – 15 triệu VNĐ/suất (áp dụng cho cả SV ngành sư phạm và ngoài sư phạm)', N'Tân sinh viên đầu vào xuất sắc hoặc sinh viên đang học có GPA, ngoại ngữ và hoạt động cộng đồng nổi bật');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Chính sách Nghị định 116 (riêng nhóm ngành đào tạo giáo viên)', N'100% học phí + 3,63 triệu VNĐ/tháng sinh hoạt phí', N'Trúng tuyển ngành đào tạo giáo viên chính quy và ký cam kết công tác ngành giáo dục sau tốt nghiệp');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 3.0, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'su_pham_giao_duc, da_nganh', N'hoc_phi, sinh_hoat_phi, tien_mat', N'- Sinh viên ngành đào tạo giáo viên tại HCMUE được hưởng chính sách Nghị định 116 khi đăng ký cam kết.
- Sinh viên tất cả các ngành (kể cả ngành ngoài sư phạm như Ngôn ngữ, Tâm lý, CNTT...) đều có cơ hội xét Học bổng Phát triển tài năng, KKHT và học bổng doanh nghiệp như AEON.');

-- [12] Học bổng Tân sinh viên & Quỹ hỗ trợ sinh viên Y Dược – Đại học Y Dược TP.HCM (UMP)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'ump-hoc-bong-tan-sinh-vien-va-ho-tro-hoc-phi-y-duoc-tphcm', N'Học bổng Tân sinh viên & Quỹ hỗ trợ sinh viên Y Dược – Đại học Y Dược TP.HCM (UMP)', N'domestic_university', N'university', N'Đại học Y Dược TP. Hồ Chí Minh (UMP) & Các quỹ học bổng đồng hành', 0, N'tphcm_mien_nam', N'VN', N'2025-2026', N'dau_vao_tsv', N'tuition_percentage', N'VND', 15000000, 80000000, 100, N'Hỗ trợ 25% – 100% học phí năm đầu (~15 – 80 triệu VNĐ) & quỹ vượt khó', N'1 năm học (hoặc xét định kỳ hàng năm trong khóa 4 – 6 năm)', N'Hàng trăm suất trích từ nguồn thu học phí của trường và nhà tài trợ', N'Các năm tiếp theo sinh viên xét Học bổng KKHT hoặc học bổng tài trợ theo kết quả từng năm học.', NULL, N'offline_school_ctsv', NULL, NULL, 1, N'annual_reference', N'Chính sách học bổng đầu vào và hỗ trợ học phí trọng điểm của ĐH Y Dược TP.HCM giúp giảm áp lực học phí tự chủ cho sinh viên ngành Y – Dược.', N'https://ump.edu.vn/tuyen-sinh-dao-tao/hoc-bong/trong-nuoc/10073/thong-bao-hoc-bong-nhan-nghia-hoc-ky-ii-nam-hoc-2025-2026', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'YDS');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Tân sinh viên xuất sắc / Thủ khoa', N'25% – 100% học phí năm học đầu tiên (tương đương ~15 – 80 triệu VNĐ tùy ngành Y/RHM/Dược)', N'Tân sinh viên đạt Thủ khoa hoặc nhóm điểm trúng tuyển cao nhất, ưu tiên kết hợp xét hoàn cảnh');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng KKHT & Tài trợ (Sen Hồng, Nâng bước thủ khoa, Cựu SV Y Dược...)', N'10 – 40 triệu VNĐ/suất/năm học', N'Sinh viên các Khoa Y, Dược, RHM, YHCT, Điều dưỡng đạt học lực tốt hoặc gia đình khó khăn');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, 27.0, 1, NULL, 2.8, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'y_duoc_suc_khoe', N'hoc_phi, tien_mat', N'- Nhằm chia sẻ mức học phí tự chủ khối ngành sức khỏe, UMP trích tỷ lệ lớn nguồn thu để cấp học bổng cho tân sinh viên điểm cao, tân sinh viên khó khăn và học bổng KKHT hàng năm.
- Nhiều quỹ tài trợ riêng cho nữ sinh ngành Y (Sen Hồng) và cựu sinh viên.');

-- [13] Học bổng Tài năng toàn khóa 4 năm (Xét hồ sơ & Thi học bổng) – Đại học FPT
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'fpt-hoc-bong-tai-nang-toan-khoa-lop-12', N'Học bổng Tài năng toàn khóa 4 năm (Xét hồ sơ & Thi học bổng) – Đại học FPT', N'domestic_university', N'university', N'Trường Đại học FPT', 0, N'toan_quoc', N'VN', N'2026-2027', N'tai_nang', N'tuition_percentage', N'VND', 140000000, 290000000, 100, N'Giảm 50% – 100% học phí toàn khóa 4 năm (~140 – 290 triệu VNĐ)', N'Toàn khóa học (4 năm)', N'Hàng nghìn suất tại các cơ sở Hà Nội, Đà Nẵng, TP.HCM, Quy Nhơn, Cần Thơ', N'Đảm bảo tiến độ học tập và điểm trung bình/kỷ luật duy trì hàng năm theo quy chế học bổng ĐH FPT.', NULL, N'separate_exam_dossier', N'2026-01-15', N'2026-05-31', 1, N'annual_reference', N'Học bổng 50%–100% học phí suốt 4 năm tại hệ thống ĐH FPT trên toàn quốc (có cơ sở Đà Nẵng gần Quảng Trị), mở xét sớm cho học sinh lớp 12.', N'https://daihoc.fpt.edu.vn/tin-noi-bat-muc-tin-tuc/truong-dai-hoc-fpt-chinh-thuc-mo-cong-dang-ky-chuong-trinh-hoc-bong-tim-kiem-nhan-tai-ky-nguyen-so/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'FPT');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng 100% học phí toàn khóa', N'Miễn 100% học phí chuyên ngành 4 năm (~280 – 290 triệu VNĐ)', N'Giải thưởng học thuật/năng khiếu xuất sắc cấp Quốc gia hoặc điểm cao nhất kỳ thi học bổng FPT');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng 50% – 70% học phí toàn khóa', N'Giảm 50% – 70% học phí chuyên ngành 4 năm (~140 – 205 triệu VNĐ)', N'Học sinh lớp 12 có thành tích học thuật, văn hóa, thể thao, cộng đồng hoặc đạt chuẩn kỳ thi học bổng');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 7.5, NULL, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien', N'ky_thuat_cong_nghe, kinh_te_quan_ly, da_nganh', N'hoc_phi', N'- Học sinh lớp 12 đạt điều kiện xét tuyển vào ĐH FPT (theo xếp hạng SchoolRank hoặc điểm thi THPT).
- Bắt buộc nộp hồ sơ xét cấp (kèm bài luận/video giới thiệu thành tích) hoặc đăng ký dự kỳ thi học bổng riêng trước hạn chót.');

-- [14] Học bổng Tài năng (Merit-based Scholarship 50% – 100%) – Trường Đại học VinUni
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'vinuni-hoc-bong-tai-nang-merit-based', N'Học bổng Tài năng (Merit-based Scholarship 50% – 100%) – Trường Đại học VinUni', N'domestic_university', N'university', N'Trường Đại học VinUni (Tập đoàn Vingroup sáng lập)', 0, N'ha_noi_mien_bac', N'VN', N'2026-2027', N'tai_nang', N'tuition_percentage', N'VND', 1600000000, 3200000000, 100, N'50% – 100% học phí toàn khóa (ngoài mức hỗ trợ 35% mặc định cho mọi SV)', N'Toàn khóa đào tạo chuẩn (4 – 6 năm tùy ngành Kinh doanh/Kỹ thuật/Y khoa)', N'Xét theo chất lượng hồ sơ từng kỳ tuyển sinh', N'Duy trì điểm trung bình tích lũy (CGPA) hàng năm đạt ngưỡng quy định (thường từ 2.5 – 3.2/4.0 tùy mức học bổng) và đạt chuẩn rèn luyện.', NULL, N'online_form', N'2025-10-15', N'2026-05-15', 1, N'annual_reference', N'Học bổng tinh hoa 50%–100% học phí toàn khóa 4–6 năm tại VinUni dành cho học sinh lớp 12 xuất sắc toàn diện trên cả nước.', N'https://vinuni.edu.vn/vi/hoc-phi-va-ho-tro-tai-chinh/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipUniversities (ScholarshipID, UniversityCode) VALUES (@Sid, 'VIN');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Toàn phần 100% & Học bổng Chủ tịch', N'100% học phí toàn khóa (Học bổng Chủ tịch hỗ trợ thêm sinh hoạt phí)', N'Ứng viên xuất sắc vượt trội toàn diện theo bộ tiêu chí AACC');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Tài năng 50% – 90%', N'50% – 90% học phí toàn khóa (có thể cộng thêm Hỗ trợ tài chính & +5% nữ sinh STEM)', N'Xét tự động trên hồ sơ ứng tuyển sớm/chính thức vào VinUni từ năm lớp 12');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.5, NULL, 6.5, 0, N'ALL', N'lop_12, tan_sinh_vien', N'ky_thuat_cong_nghe, kinh_te_quan_ly, y_duoc_suc_khoe, da_nganh', N'hoc_phi, sinh_hoat_phi', N'- Học sinh lớp 12 nộp hồ sơ ứng tuyển trực tuyến vào các viện đào tạo của VinUni (Kinh doanh, Kỹ thuật & KHMT, Khoa học Sức khỏe...).
- Đánh giá toàn diện AACC (Học thuật, Khát vọng, Sáng tạo, Cam kết) kết hợp phỏng vấn tiếng Anh.');

-- [15] Học bổng Tiếp sức đến trường – Báo Tuổi Trẻ (Áp dụng Tân sinh viên Quảng Trị)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'quy-hoc-bong-tiep-suc-den-truong-quang-tri', N'Học bổng Tiếp sức đến trường – Báo Tuổi Trẻ (Áp dụng Tân sinh viên Quảng Trị)', N'domestic_external_fund', N'enterprise_foundation', N'Báo Tuổi Trẻ phối hợp Tỉnh đoàn Quảng Trị & các nhà tài trợ', 1, N'toan_quoc', N'VN', N'2026-2027', N'vuot_kho', N'range', N'VND', 15000000, 50000000, NULL, N'15 triệu VNĐ/suất (có suất đặc biệt 50 triệu VNĐ/4 năm)', N'1 lần đầu khóa (hoặc 4 năm với suất đặc biệt)', N'Hàng chục suất trao riêng tại khu vực Quảng Trị mỗi năm', N'Riêng suất đặc biệt 50 triệu/4 năm cần báo cáo kết quả học tập hàng năm cho ban tổ chức.', NULL, N'online_form', N'2026-08-01', N'2026-09-25', 1, N'annual_reference', N'Học bổng quỹ xã hội tiêu biểu nhất dành cho tân sinh viên vượt khó Quảng Trị, không giới hạn trường Đại học theo học.', N'https://tiepsucdentruong.tuoitre.vn/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất tiêu chuẩn', N'15 triệu VNĐ/suất (trao đầu năm học mới)', N'Tân sinh viên hoàn cảnh đặc biệt khó khăn vừa trúng tuyển ĐH/CĐ');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Suất đặc biệt toàn khóa', N'50 triệu VNĐ/4 năm học', N'Hoàn cảnh đặc biệt khó khăn, nghị lực và học lực xuất sắc được hội đồng xét chọn riêng');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 1, N'quang_tri, ALL', N'lop_12, tan_sinh_vien', N'da_nganh', N'tien_mat', N'- Học sinh lớp 12 quê Quảng Trị (hoặc các tỉnh thành có chương trình) vừa trúng tuyển vào bất kỳ trường Đại học, Cao đẳng nào.
- Gia đình đặc biệt khó khăn, nguy cơ bỏ học nếu không có kinh phí nhập học.');

-- [16] Học bổng VietSeeds hỗ trợ tài chính & Mentoring 4 năm – Quỹ VietSeeds
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'quy-hoc-bong-vietseeds-tan-sinh-vien-vuot-kho', N'Học bổng VietSeeds hỗ trợ tài chính & Mentoring 4 năm – Quỹ VietSeeds', N'domestic_external_fund', N'enterprise_foundation', N'Quỹ Học bổng VietSeeds (VietSeeds Foundation)', 1, N'toan_quoc', N'VN', N'2026-2027', N'doanh_nghiep_quy', N'range', N'USD', 30000000, 38000000, NULL, N'1.200 – 1.500 USD/năm suốt 4 năm ĐH + Mentoring 1:1 & đào tạo kỹ năng', N'Toàn khóa học (4 năm đại học)', N'Hàng chục suất tuyển mới mỗi mùa nhập học tại HN, Huế, TP.HCM', N'Duy trì kết quả học tập đại học tốt và tham gia đầy đủ chương trình đào tạo kỹ năng, Mentoring hàng năm của VietSeeds.', NULL, N'online_form', N'2026-07-15', N'2026-09-15', 1, N'annual_reference', N'Quỹ học bổng đồng hành toàn diện 4 năm rất nổi bật cho tân sinh viên vượt khó học tại Hà Nội, Huế và TP.HCM (gồm tài chính + Mentoring 1:1).', N'https://vietseeds.org/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Khu vực Hà Nội & TP. Hồ Chí Minh', N'Hỗ trợ lên đến 1.500 USD/năm (~38 triệu VNĐ/năm) + Mentoring 1:1 & đào tạo kỹ năng', N'Tân sinh viên năm nhất đại học chính quy tại HN hoặc TP.HCM vượt qua vòng hồ sơ & phỏng vấn');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Khu vực Huế', N'Hỗ trợ lên đến 1.200 USD/năm (~30 triệu VNĐ/năm) + Mentoring 1:1 & đào tạo kỹ năng', N'Tân sinh viên năm nhất đại học chính quy tại Huế có hoàn cảnh khó khăn và khát vọng vươn lên');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 7.5, NULL, NULL, 1, N'ALL', N'lop_12, tan_sinh_vien', N'da_nganh', N'hoc_phi, sinh_hoat_phi, mentoring_ky_nang', N'- Học sinh vừa tốt nghiệp THPT chuẩn bị vào năm nhất ĐH chính quy tại Hà Nội, Huế hoặc TP.HCM.
- Hoàn cảnh gia đình khó khăn, học lực Khá–Giỏi, có ý chí vươn lên và tinh thần đóng góp cộng đồng.
- Vượt qua vòng hồ sơ trực tuyến, thẩm định hoàn cảnh và phỏng vấn của Quỹ VietSeeds.');

-- [17] Chương trình Học bổng & Phát triển Sinh viên VietHope (VSDP / USP)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'quy-hoc-bong-viethope-vsdp-usp-tan-sinh-vien', N'Chương trình Học bổng & Phát triển Sinh viên VietHope (VSDP / USP)', N'domestic_external_fund', N'enterprise_foundation', N'Tổ chức Giáo dục Phi lợi nhuận VietHope', 1, N'toan_quoc', N'VN', N'2026-2027', N'doanh_nghiep_quy', N'full_package', N'USD', 25000000, 37000000, NULL, N'Gói hỗ trợ ~1.000 – 1.450+ USD (tài chính USP + trại hè kỹ năng VSDP)', N'2 – 4 năm đại học', N'Hàng trăm suất cho cụm trường đối tác tại Huế, TP.HCM, Cần Thơ', N'Hoàn thành các hoạt động phát triển kỹ năng của VSDP và duy trì kết quả học tập tốt để nhận tiếp hỗ trợ các năm sau.', NULL, N'online_form', N'2026-08-15', N'2026-10-15', 1, N'annual_reference', N'Chương trình học bổng và phát triển kỹ năng VSDP/USP của VietHope hỗ trợ tài chính kết hợp trại hè và hướng nghiệp cho tân sinh viên vượt khó.', N'https://viethope.org/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Gói hỗ trợ tài chính trực tiếp (USP)', N'Khoảng 400 USD (năm nhất) + 200 USD (năm hai nếu duy trì tốt kết quả)', N'Tân sinh viên năm nhất tại các cụm trường đối tác ở Huế, TP.HCM, Cần Thơ có hoàn cảnh khó khăn');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Gói phát triển toàn diện (VSDP)', N'Tổng giá trị tương đương 1.000 – 1.450+ USD (trại hè kỹ năng, định hướng nghề nghiệp, hỗ trợ tinh thần)', N'Đồng hành xuyên suốt hành trình đại học cùng cộng đồng VietHope');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 7.5, NULL, NULL, 1, N'ALL', N'tan_sinh_vien', N'da_nganh', N'tien_mat, sinh_hoat_phi, mentoring_ky_nang', N'- Tân sinh viên năm nhất hệ chính quy thuộc mạng lưới trường đại học đối tác của VietHope (tập trung mạnh tại Huế, TP.HCM và Cần Thơ).
- Có hoàn cảnh kinh tế khó khăn, học lực Khá–Giỏi và tinh thần cầu tiến, gắn kết cộng đồng.');

-- [18] Học bổng Khoa học Odon Vallet (Quỹ Vallet – Gặp Gỡ Việt Nam)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'quy-hoc-bong-odon-vallet-hoc-sinh-sinh-vien-xuat-sac', N'Học bổng Khoa học Odon Vallet (Quỹ Vallet – Gặp Gỡ Việt Nam)', N'domestic_external_fund', N'enterprise_foundation', N'Quỹ Odon Vallet (Pháp) & Tổ chức Khoa học Gặp Gỡ Việt Nam', 1, N'toan_quoc', N'VN', N'2025-2026', N'tai_nang', N'range', N'VND', 15000000, 34000000, NULL, N'15 triệu VNĐ (HS THPT) | 29 – 34 triệu VNĐ/suất (SV Đại học)', N'Trao 1 lần/năm học (được xét tiếp các năm sau nếu giữ thành tích)', N'Hơn 2.000 suất mỗi năm trên toàn quốc (có lễ trao lớn tại Huế, HN, TP.HCM)', NULL, NULL, N'offline_school_ctsv', N'2026-04-01', N'2026-06-30', 1, N'annual_reference', N'Học bổng khoa học tư nhân quy mô lớn và uy tín bậc nhất tại Việt Nam dành cho học sinh THPT xuất sắc và sinh viên đại học có thành tích học tập – NCKH nổi bật.', N'https://www.fondationvallet.org/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất dành cho Sinh viên Đại học (từ năm 2) & Học viên Cao học', N'29.000.000 – 34.000.000 VNĐ/suất tiền mặt', N'GPA từ 7.5/10 (hoặc 3.0/4.0) trở lên, ưu tiên ngành KHTN – Kỹ thuật – Công nghệ và có thành tích NCKH');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Suất dành cho Học sinh THPT xuất sắc', N'15.000.000 VNĐ/suất tiền mặt', N'Học sinh xuất sắc tại các trường THPT Chuyên, Làng trẻ em SOS hoặc trường Dân tộc nội trú');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.5, 3.0, NULL, 0, N'ALL', N'lop_12, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe, da_nganh', N'tien_mat', N'- Học sinh THPT giỏi tại các trường Chuyên (VD: THPT Chuyên Lê Quý Đôn Quảng Trị), Làng SOS, DTNT.
- Sinh viên đại học từ năm thứ 2 trở lên đạt điểm trung bình ≥ 7.5/10 (hoặc ≥ 3.0/4.0), ưu tiên các ngành Khoa học Tự nhiên, Kỹ thuật – Công nghệ và có công trình nghiên cứu khoa học.');

-- [19] Học bổng Quỹ Hỗ trợ Tài năng Lương Văn Can (Bán phần & Toàn phần)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'quy-hoc-bong-luong-van-can-toan-quoc', N'Học bổng Quỹ Hỗ trợ Tài năng Lương Văn Can (Bán phần & Toàn phần)', N'domestic_external_fund', N'enterprise_foundation', N'Quỹ Hỗ trợ Tài năng Lương Văn Can (LVC Foundation)', 1, N'toan_quoc', N'VN', N'2026-2027', N'doanh_nghiep_quy', N'full_package', N'VND', 15000000, 60000000, 100, N'Hỗ trợ đến 100% học phí + sinh hoạt phí + ngoại ngữ & Mentoring', N'1 năm học (được gia hạn các năm tiếp theo đến khi tốt nghiệp)', N'Hàng trăm suất trên phạm vi toàn quốc mỗi năm', N'Duy trì kết quả học tập đạt chuẩn và tham gia tích cực các lớp kỹ năng, hoạt động cộng đồng của Quỹ LVC để gia hạn hàng năm.', NULL, N'online_form', N'2026-04-01', N'2026-06-15', 1, N'annual_reference', N'Quỹ học bổng tài năng uy tín toàn quốc dành cho cả học sinh lớp 12 lẫn sinh viên đại học, tài trợ đến 100% học phí, sinh hoạt phí và chương trình cố vấn.', N'https://lvcfoundation.org.vn/', N'official_website', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Học bổng Toàn phần Lương Văn Can', N'100% học phí + sinh hoạt phí định kỳ + hỗ trợ học ngoại ngữ + Mentoring', N'Ứng viên xuất sắc vượt qua vòng hồ sơ, bài luận và phỏng vấn, ưu tiên hoàn cảnh khó khăn');
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 2, N'Học bổng Bán phần Lương Văn Can', N'Hỗ trợ một phần hoặc toàn phần học phí kèm chương trình đào tạo kỹ năng & cố vấn', N'Học sinh lớp 12 hoặc sinh viên ĐH chính quy học lực Giỏi/Xuất sắc, tích cực hoạt động cộng đồng');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.0, 3.2, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'da_nganh', N'hoc_phi, sinh_hoat_phi, mentoring_ky_nang', N'- Học sinh lớp 12 chuẩn bị vào đại học hoặc sinh viên đang học đại học chính quy trên toàn quốc.
- Thành tích học tập Giỏi/Xuất sắc, tích cực hoạt động xã hội – cộng đồng, mục tiêu phát triển bản thân rõ ràng.
- Ưu tiên ứng viên có hoàn cảnh kinh tế khó khăn, dân tộc thiểu số hoặc người khuyết tật.');

-- [20] Học bổng Nâng bước Thủ khoa – Báo Tiền Phong & Quỹ Hỗ trợ Tài năng trẻ VN
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'quy-hoc-bong-nang-buoc-thu-khoa-bao-tien-phong', N'Học bổng Nâng bước Thủ khoa – Báo Tiền Phong & Quỹ Hỗ trợ Tài năng trẻ VN', N'domestic_external_fund', N'enterprise_foundation', N'Báo Tiền Phong & Quỹ Hỗ trợ Tài năng trẻ Việt Nam (TW Đoàn TNCS HCM)', 1, N'toan_quoc', N'VN', N'2026-2027', N'vuot_kho', N'fixed_amount', N'VND', 10000000, 10000000, NULL, N'10 triệu VNĐ tiền mặt + hiện vật & giao lưu Thủ khoa toàn quốc', N'Trao 1 lần đầu khóa học', N'Hơn 100 suất trên toàn quốc mỗi năm học', NULL, NULL, N'online_form', N'2026-10-01', N'2026-11-30', 1, N'annual_reference', N'Chương trình thường niên của Báo Tiền Phong & TW Đoàn tôn vinh và tiếp sức các tân thủ khoa, sinh viên điểm cao vượt khó trên cả nước.', N'https://tienphong.vn/phat-dong-chuong-trinh-hoc-bong-nang-buoc-thu-khoa-nam-2025-post1792990.tpo', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất Học bổng Nâng bước Thủ khoa', N'10.000.000 VNĐ tiền mặt + hiện vật + đài thọ chi phí giao lưu toàn quốc', N'Tân thủ khoa hoặc sinh viên đạt thứ hạng đầu vào cao có hoàn cảnh khó khăn');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, NULL, NULL, 1, N'ALL', N'tan_sinh_vien', N'da_nganh', N'tien_mat, mentoring_ky_nang', N'- Tân thủ khoa hoặc tân sinh viên đạt thứ hạng tuyển sinh cao nhất tại các trường đại học, học viện trên cả nước.
- Gia đình thuộc diện hộ nghèo, cận nghèo, dân tộc thiểu số, vùng sâu vùng xa hoặc chịu ảnh hưởng thiên tai.
- Bắt buộc nộp kèm tâm thư viết tay chia sẻ nghị lực vượt khó và mục tiêu cống hiến.');

-- [21] Học bổng Lawrence S. Ting – Quỹ Hỗ trợ Cộng đồng Đinh Thiện Lý
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'quy-hoc-bong-lawrence-s-ting-sinh-vien-dai-hoc', N'Học bổng Lawrence S. Ting – Quỹ Hỗ trợ Cộng đồng Đinh Thiện Lý', N'domestic_external_fund', N'enterprise_foundation', N'Quỹ Hỗ trợ Cộng đồng Đinh Thiện Lý (Lawrence S. Ting Foundation)', 1, N'toan_quoc', N'VN', N'2025-2026', N'doanh_nghiep_quy', N'fixed_amount', N'VND', 14000000, 14000000, NULL, N'14 triệu VNĐ/suất/năm học (giải ngân theo từng học kỳ)', N'1 năm học (giải ngân 2 kỳ/năm)', N'Phân bổ hàng năm qua các trường ĐH lớn (ĐHQG HN, ĐHQG TP.HCM, ĐH Huế, ĐH Đà Nẵng...)', N'Giải ngân theo 2 đợt mỗi năm học, yêu cầu giữ vững thành tích học tập và rèn luyện ở học kỳ tiếp theo.', NULL, N'offline_school_ctsv', N'2025-09-01', N'2025-10-20', 1, N'annual_reference', N'Học bổng thường niên uy tín của Quỹ Đinh Thiện Lý dành cho sinh viên đại học vượt khó học giỏi và năng nổ hoạt động cộng đồng.', N'https://ump.edu.vn/tuyen-sinh-dao-tao/hoc-bong/trong-nuoc/10716/thong-bao-hoc-bong-dinh-thien-ly-nam-hoc-2026-2027', N'official_website', N'Gia Khánh', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Suất Học bổng Sinh viên Đại học Lawrence S. Ting', N'14.000.000 VNĐ/suất/năm học (giải ngân theo từng học kỳ)', N'Sinh viên ĐH chính quy học lực Giỏi trở lên, gia cảnh khó khăn và tích cực công tác xã hội');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, NULL, 3.2, NULL, 1, N'ALL', N'sinh_vien_dai_hoc', N'da_nganh', N'tien_mat', N'- Sinh viên hệ chính quy đang học tại các trường đại học lớn đối tác của Quỹ Đinh Thiện Lý trên toàn quốc.
- Kết quả học tập và rèn luyện đạt từ loại Giỏi/Tốt trở lên, có hoàn cảnh gia đình khó khăn.
- Tích cực tham gia các hoạt động tình nguyện, công tác xã hội và phục vụ cộng đồng.');

-- [22] Học bổng Chính phủ Nhật Bản (MEXT) bậc Đại học (Sơ tuyển qua Bộ GD&ĐT / Đại sứ quán)
INSERT INTO dbo.Scholarships (Slug, Title, Scope, ProviderType, ProviderName, AppliesToAllUnis, Region, DestinationCountry, AcademicYear, ScholarshipType, ValueType, Currency, ValueMinVND, ValueMaxVND, TuitionCoveragePct, ValueDisplayText, Duration, Quantity, RenewalCondition, ObligationCommitment, ApplicationMethod, OpenDate, DeadlineDate, IsRecurring, Status, ShortDescription, SourceUrl, SourceType, VerifiedBy, VerifiedAt, ReviewStatus)
VALUES (N'du-hoc-hoc-bong-chinh-phu-nhat-ban-mext-dai-hoc', N'Học bổng Chính phủ Nhật Bản (MEXT) bậc Đại học (Sơ tuyển qua Bộ GD&ĐT / Đại sứ quán)', N'study_abroad', N'foreign_gov_org', N'Bộ Giáo dục, Văn hóa, Thể thao, Khoa học và Công nghệ Nhật Bản (MEXT)', 0, N'quoc_te', N'JP', N'2026-2027', N'du_hoc', N'full_package', N'JPY', 900000000, 1200000000, 100, N'100% học phí + ~117.000 JPY/tháng sinh hoạt phí + vé máy bay', N'5 năm (1 năm dự bị tiếng Nhật + 4 năm ĐH; ngành Y/Dược 7 năm)', N'Theo chỉ tiêu Chính phủ Nhật Bản cấp cho Việt Nam hàng năm', N'Đạt yêu cầu học tập, chuyên cần tại năm dự bị và suốt khóa đại học theo quy chế MEXT.', NULL, N'via_embassy_org', N'2026-04-15', N'2026-05-30', 1, N'annual_reference', N'Mẫu đối chứng nhóm Học bổng Du học Chính phủ toàn phần dành cho học sinh lớp 12 và sinh viên năm đầu.', N'https://www.vn.emb-japan.go.jp/itpr_ja/vn_mext.html', N'gov_embassy_portal', N'Ngọc Sĩ', N'2027-01-02', N'verified');
SET @Sid = SCOPE_IDENTITY();
INSERT INTO dbo.ScholarshipValueTiers (ScholarshipID, TierOrder, TierName, ValueText, ConditionText) VALUES (@Sid, 1, N'Gói học bổng toàn phần MEXT bậc Đại học', N'100% học phí + Sinh hoạt phí ~117.000 JPY/tháng + Vé máy bay khứ hồi', N'Vượt qua vòng sơ tuyển hồ sơ, thi viết và phỏng vấn của Đại sứ quán Nhật Bản tại Việt Nam');
INSERT INTO dbo.ScholarshipEligibility (ScholarshipID, MinThptScore, ExcludesPriorityBonus, MinHsGpa10, MinUniGpa4, IeltsMin, RequiresFinancialNeed, AllowedProvinces, TargetStages, AcademicFields, Benefits, EligibilitySummary) VALUES (@Sid, NULL, 0, 8.0, 3.2, NULL, 0, N'ALL', N'lop_12, tan_sinh_vien, sinh_vien_dai_hoc', N'ky_thuat_cong_nghe, kinh_te_quan_ly, y_duoc_suc_khoe, da_nganh', N'hoc_phi, sinh_hoat_phi, ve_may_bay', N'- Học sinh lớp 12 tốt nghiệp THPT hoặc sinh viên năm 1–2 trong độ tuổi quy định, học lực giỏi và sức khỏe tốt.
- Vượt qua vòng sơ tuyển hồ sơ (tháng 4–5 hàng năm), kỳ thi viết các môn văn hóa/ngoại ngữ và phỏng vấn.');

GO

-- ============================================================================
-- 4. CÁC TRUY VẤN DEMO KIỂM THỬ NHANH (CHẠY TRỰC TIẾP TRONG BUỔI HỌP 03/01)
-- ============================================================================

-- Demo 1: Thống kê độ phủ 22 bản ghi mẫu theo Phạm vi nguồn cấp (Scope)
SELECT Scope, COUNT(*) AS SoLuongMau, SUM(CASE WHEN ReviewStatus = 'verified' THEN 1 ELSE 0 END) AS DaKiemChung
FROM dbo.Scholarships
GROUP BY Scope;

-- Demo 2: Gợi ý học bổng cho HS lớp 12 / Tân SV quan tâm khu vực Huế - Đà Nẵng hoặc Quỹ toàn quốc
SELECT s.Title, s.ProviderName, s.ValueDisplayText, s.Duration, e.TargetStages
FROM dbo.Scholarships s
JOIN dbo.ScholarshipEligibility e ON e.ScholarshipID = s.ScholarshipID
WHERE (s.Region IN ('hue_da_nang_mien_trung', 'toan_quoc') OR s.AppliesToAllUnis = 1)
  AND (e.TargetStages LIKE '%tan_sinh_vien%' OR e.TargetStages LIKE '%lop_12%')
ORDER BY ISNULL(s.ValueMaxVND, 0) DESC;

-- Demo 3: Kiểm tra danh sách học bổng có Cam kết công tác / Bồi hoàn sau tốt nghiệp (Nghị định 116)
SELECT s.Title, u.UniversityCode, s.ValueDisplayText, s.ObligationCommitment
FROM dbo.Scholarships s
JOIN dbo.ScholarshipUniversities su ON su.ScholarshipID = s.ScholarshipID
JOIN dbo.Universities u ON u.UniversityCode = su.UniversityCode
WHERE s.ObligationCommitment IS NOT NULL;
GO
