# KẾ HOẠCH TEAM DATA — DỰ ÁN HỌC BỔNG HOCGI.VN

- **Tổ chức:** Tư vấn Tuyển sinh Quảng Trị — Ban Dev (`[TVTS.27] DEV`)
- **Phối hợp 3 Team:**
  - **Team Engineer** (Lead: **Trình**) — Review hiện trạng `hocgi.vn`, thiết kế Database & kiến trúc kỹ thuật
  - **Team Data** (Lead: **Gia Khánh**) — Research dữ liệu thực tế, thiết kế Data Schema, xây dựng dữ liệu mẫu, quy trình kiểm chứng & thu thập dữ liệu
  - **Team User Experience / User Experiment** (Lead: **Khánh Ly**) — Research nền tảng học bổng, phỏng vấn người dùng, thiết kế User Flow & UI/UX
- **Checklist tiến độ chung (PM):** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)
- **Nhân sự Team Data:** 3–5 thành viên (Python cơ bản, làm việc bán thời gian)
- **Đối tượng mục tiêu:** Học sinh lớp 12, Tân sinh viên, Sinh viên Đại học (trọng tâm học bổng trong nước tại các trường ĐH & quỹ xã hội/địa phương, mở rộng chọn lọc học bổng du học)

---

## 1. Định hướng Quản trị theo Sprint

> [!IMPORTANT]
> **Nguyên tắc Sprint 1 (từ nay đến Chủ Nhật 03/01/2027):** Tập trung 100% vào **Research thực tế và Thiết kế cấu trúc dữ liệu**, **chưa vội implement** (chưa viết crawler đại trà khi 3 team chưa chốt thiết kế chung). Sau buổi trình bày 10 phút/team vào CN (03/01), cả 3 team thống nhất Database Schema & User Flow rồi mới triển khai Sprint 2.

```mermaid
flowchart LR
    S1["Sprint 1 (Tới 03/01): Research 14 trường + Quỹ độc lập, Schema & 20 Sample"] --> M1["Họp 03/01: Chốt thiết kế 3 Team"]
    M1 --> S2["Sprint 2: Staging & Thu thập Core Data"]
    S2 --> S3["Sprint 3: Mở rộng Data & Logic Suggest"]
    S3 --> S4["Sprint 4: Data QA, Testing & Go-live"]
```

---

## 2. Kế hoạch Chi tiết Sprint 1 (Tới Chủ Nhật 03/01/2027)

### 2.1. Bốn Đầu ra Cam kết (Đáp ứng & Vượt chuẩn yêu cầu PM)

| STT | Yêu cầu của PM | Mục tiêu thực hiện của Team Data | Sản phẩm bàn giao |
| :-: | :--- | :--- | :--- |
| **1** | Research học bổng từ **≥ 5 trường**, phân tích các dạng dữ liệu & điểm khác nhau | Khảo sát **ma trận 14 trường ĐH** (3 khu vực × 4 khối ngành + 2 tư thục) + **nhóm Quỹ tổ chức độc lập** (*VietSeeds, VietHope, Vallet, Lương Văn Can, Tiếp sức đến trường...*) & Du học | [SPRINT1_RESEARCH_REPORT.md](SPRINT1_RESEARCH_REPORT.md) |
| **2** | Đề xuất **cấu trúc dữ liệu & các trường thông tin** để khớp với Engineer | Thiết kế **Data Schema v1.0** chuẩn hóa cho cả trường ĐH, chính sách Nhà nước, quỹ độc lập & du học | [DATA_DICTIONARY.md](DATA_DICTIONARY.md) & [scholarship_schema_v1.json](../schemas/scholarship_schema_v1.json) |
| **3** | Chuẩn bị **≥ 10 bản ghi mẫu từ nguồn chính thức** cho Engineer thiết kế DB | Xây dựng **20 bản ghi mẫu chính thống** (14 Trường ĐH + 5 Quỹ độc lập + 1 Du học) | [scholarships_sample_v1.json](../data/samples/scholarships_sample_v1.json) & bản `.csv` |
| **4** | **Checklist kiểm chứng thông tin** & bài trình bày **10 phút ngày CN (03/01)** | Quy trình kiểm chứng 5 bước (nguyên tắc 4 mắt + script validate) & bộ slide trình bày 10 phút | [VERIFICATION_CHECKLIST.md](VERIFICATION_CHECKLIST.md), [MEETING_03_01_PITCH.md](MEETING_03_01_PITCH.md) & [Slide PDF](Slide_HocGi_TVTSQT_Sprint1.pdf) |

### 2.2. Ma trận Lấy mẫu 14 Trường Đại học (Khoa học & Đại diện Toàn diện)

Để tránh thiên lệch vào một nhóm trường (khiến thiết kế DB bị thiếu trường dữ liệu), Team Data tổ chức lấy mẫu theo **ma trận 3 Khu vực trọng điểm × 4 Khối ngành đặc thù + 2 Trường Tư thục tiêu biểu**:

| Khu vực \ Khối ngành | Kỹ thuật | Kinh tế | Sư phạm | Y – Dược |
| :--- | :--- | :--- | :--- | :--- |
| **Hà Nội** | **HUST** – ĐH Bách khoa HN (`BKA`) | **NEU** – ĐH Kinh tế Quốc dân (`KHA`) | **HNUE** – ĐH Sư phạm HN (`SPH`) | **HMU** – ĐH Y Hà Nội (`YHB`) |
| **Huế / Đà Nẵng** | **DUT** – ĐH Bách khoa, ĐHĐN (`DDK`) | **HCE** – ĐH Kinh tế, ĐH Huế (`DHK`) | **DHS** – ĐH Sư phạm, ĐH Huế (`DHS`) | **Hue-UMP** – ĐH Y Dược, ĐH Huế (`DHY`) |
| **TP. Hồ Chí Minh** | **HCMUT** – ĐH Bách khoa, ĐHQG-HCM (`QSB`) | **UEH** – ĐH Kinh tế TP.HCM (`KSA`) | **HCMUE** – ĐH Sư phạm TP.HCM (`SPS`) | **UMP** – ĐH Y Dược TP.HCM (`YDS`) |
| **Tư thục tiêu biểu** | **FPT** – Trường ĐH FPT (`FPT`) *(Công nghệ/Đa ngành, xét sớm lớp 12)* | **VinUni** – Trường ĐH VinUni (`VIN`) *(Tinh hoa quốc tế, xét toàn diện AACC)* | **Quỹ Tổ chức Độc lập** (*VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường...*) | **Du học Chính phủ** (*MEXT Nhật Bản / Hiệp định `icd.edu.vn`*) |

**Ý nghĩa khoa học của ma trận này đối với thiết kế Schema:**
- **Khối Kỹ thuật (`HUST`, `DUT`, `HCMUT`):** Bóc tách dạng học bổng quỹ nội bộ (*Trần Đại Nghĩa*), mạng lưới cựu SV – doanh nghiệp công nghiệp theo khoa, và chính sách ngành chiến lược/bán dẫn.
- **Khối Kinh tế (`NEU`, `HCE`, `UEH`):** Bóc tách học bổng đầu vào chia bậc theo điểm thi THPT (*không cộng điểm ưu tiên*) và học bổng KKHT quy định chặt số tín chỉ tối thiểu từng kỳ.
- **Khối Sư phạm (`HNUE`, `DHS`, `HCMUE`):** Bóc tách chính sách Nhà nước (**Nghị định 116** — miễn 100% học phí + 3,63 triệu/tháng sinh hoạt phí) gắn liền với **cam kết phục vụ ngành giáo dục / bồi hoàn kinh phí** (`obligation_commitment`).
- **Khối Y – Dược (`HMU`, `Hue-UMP`, `UMP`):** Bóc tách chương trình đào tạo dài hạn **6 năm**, miễn giảm 70%–100% học phí cho chuyên ngành Y đặc thù (Lao, Phong, Tâm thần, Pháp y, Giải phẫu bệnh) và quỹ học bổng y tế/cựu sinh viên.
- **Khối Tư thục (`FPT`, `VinUni`):** Bóc tách học bổng toàn khóa 4–6 năm yêu cầu **học sinh lớp 12 thi hoặc nộp bài luận/phỏng vấn sớm** kèm **điều kiện GPA duy trì hàng năm** (`renewal_condition`).
- **Quỹ Tổ chức Độc lập (*VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting...*):** Mở rộng phạm vi ra khỏi 1 trường ĐH cố định (`university_codes: ["ALL"]`), đồng thời bóc tách nhóm **quyền lợi phi tài chính (`mentoring_ky_nang`)** gồm Mentoring 1:1, trại hè kỹ năng, hỗ trợ ngoại ngữ và cơ chế xét đa bậc (từ HS lớp 12 đến SV năm 2–4).

### 2.3. Phân công theo Chuyên đề Khối ngành & Lịch chạy (31/12 – 03/01)

Chia theo **Khối ngành** giúp mỗi thành viên so sánh trực tiếp 3 miền trên cùng một loại hình trường, tốc độ đọc tài liệu nhanh gấp đôi so với chia rời rạc:

| Task trên Google Sheets Checklist của PM | Phụ trách gợi ý | Deadline | Đầu ra kiểm tra |
| :--- | :--- | :---: | :--- |
| **Cụm Kỹ thuật & FPT:** Research `HUST`, `DUT`, `HCMUT`, `FPT` + hoàn thiện 4 bản ghi mẫu | Thành viên 1 | 21:00 - 01/01 | Mục Kỹ thuật/FPT trong báo cáo + 4 sample chuẩn |
| **Cụm Kinh tế & VinUni:** Research `NEU`, `HCE`, `UEH`, `VinUni` + hoàn thiện 4 bản ghi mẫu | Thành viên 2 | 21:00 - 01/01 | Mục Kinh tế/VinUni trong báo cáo + 4 sample chuẩn |
| **Cụm Sư phạm 3 miền:** Research `HNUE`, `DHS`, `HCMUE` (Nghị định 116, KKHT & tài trợ) + 3 bản ghi mẫu | Thành viên 3 | 21:00 - 01/01 | Mục Sư phạm trong báo cáo + 3 sample chuẩn |
| **Cụm Y – Dược 3 miền & Quỹ Độc lập:** Research `HMU`, `Hue-UMP`, `UMP` + 5 Quỹ độc lập (*VietSeeds, VietHope, Vallet, Lương Văn Can, Tiếp sức đến trường*) + Du học | Thành viên 4 / Gia Khánh | 21:00 - 01/01 | Mục Y Dược & Quỹ độc lập + 9 sample chuẩn |
| **Kiểm chứng chéo & Chốt Schema:** Duyệt 20 bản ghi theo `VERIFICATION_CHECKLIST.md`, chạy `validate_samples.py`, gửi trước cho Trình & Khánh Ly | **Gia Khánh** + Cả team review chéo | 21:00 - 02/01 | `0 lỗi` validate; gửi Schema & Sample cho Engineer, UX |
| **Trình bày Sprint 1 (10 phút):** Cập nhật link kết quả lên Sheet PM & báo cáo chốt hướng chung | **Gia Khánh (Lead)** | CN - 03/01 | Chốt DB Schema & danh sách nguồn Sprint 2 |

*(Nếu team có 3 người: gộp Cụm Sư phạm và Cụm Y – Dược cho thành viên thứ 3 cùng Gia Khánh phụ trách.)*

---

## 3. Tóm tắt Cấu trúc Dữ liệu Đề xuất (Data Schema v1.0)

Chi tiết kiểu dữ liệu và danh mục `enum` xem tại [DATA_DICTIONARY.md](DATA_DICTIONARY.md). Cấu trúc gồm **6 nhóm trường tinh gọn**:

| Nhóm | Trường bắt buộc (Core) | Trường lọc / Gợi ý / Đặc thù | Giá trị thực tiễn từ Research 14 trường |
| :--- | :--- | :--- | :--- |
| **1. Định danh & Nguồn cấp** | `slug`, `title`, `scope`, `provider_type`, `provider_name`, `region`, `destination_country`, `academic_year` | `university_codes` (mã Bộ GD&ĐT khớp `hocgi.vn`, hỗ trợ `["ALL"]` hoặc `[]`), `university_names` | Lưu thống nhất học bổng Trường ĐH, Chính sách Nhà nước, Quỹ ngoài trường và Du học; lọc nhanh theo 3 vùng miền |
| **2. Đối tượng & Khối ngành** | `target_stage` (`lop_12`, `tan_sinh_vien`, `sinh_vien_dai_hoc`), `academic_fields`, `applicable_majors`, `scholarship_type`, `education_level` | `target_tags` (`diem_thi_thpt_cao`, `hsg_quoc_gia_tinh`, `hoan_canh_kho_khan`, `hoc_sinh_quang_tri`, `nganh_dac_thu_uu_tien`...) | Cho phép học sinh lọc/nhận gợi ý ngay theo 4 khối ngành (`Kỹ thuật`, `Kinh tế`, `Sư phạm`, `Y Dược`) và giới hạn chuyên ngành hẹp |
| **3. Giá trị & Bậc thưởng** | `value_type`, `currency`, `benefits`, `value_display_text`, `duration` | `value_min_vnd`, `value_max_vnd`, `tuition_coverage_pct`, `value_tiers`, `quantity` | Biểu diễn chuẩn cả % học phí (1 kỳ vs 4–6 năm), trợ cấp sinh hoạt hàng tháng (3,63 triệu/tháng) và chương trình đa bậc thưởng |
| **4. Điều kiện, Duy trì & Cam kết** | `eligibility_summary`, `eligibility_criteria`, `application_method`, `is_recurring`, `status` | `renewal_condition` (điều kiện giữ HB), `obligation_commitment` (cam kết phục vụ/bồi hoàn), `required_documents`, `open_date`, `deadline_date` | Phân tách rạch ròi: **Điều kiện đạt** – **Điều kiện duy trì từng năm** – **Cam kết công tác sau tốt nghiệp** (như Nghị định 116 Sư phạm) |
| **5. Hiển thị & Tìm kiếm** | `short_description` | `keywords` | Tìm kiếm tức thì theo cả tên tiếng Việt, mã tuyển sinh (`BKA`, `DDK`, `YDS`...) và tên viết tắt (`HUST`, `DUT`, `UMP`...) |
| **6. Truy vết & Kiểm chứng** | `source_url`, `source_type`, `verified_by`, `verified_at`, `review_status` | `verification_notes` | Đảm bảo 100% bản ghi truy nguyên về văn bản/website chính thống |

---

## 4. Lộ trình Định hướng Sprint 2 – Sprint 4 (Sau khi chốt hướng chung ngày 03/01)

1. **Sprint 2 — Chuẩn hóa Staging & Thu thập Core Data (Tier 1):**
   - Khớp Schema chính thức với sơ đồ Database của Team Engineer (Trình) và bộ mã `university_id`/`major_id` trên `hocgi.vn`.
   - Dựng Google Sheets Staging (có dropdown kiểm soát `enum`) + nâng cấp script validate/hỗ trợ trích xuất bán tự động.
   - Mở rộng thu thập đầy đủ toàn bộ các loại học bổng của **14 trường trọng điểm đã khảo sát** + thêm các trường thành viên ĐH Huế, ĐH Đà Nẵng và nhóm Quỹ sát sườn với HS Quảng Trị (*Tiếp sức đến trường, Khuyến học Quảng Trị, Vallet...*), mục tiêu đạt **70–90 bản ghi sạch** và thông luồng import lên DB.
2. **Sprint 3 — Mở rộng Độ phủ & Tích hợp Logic Gợi ý (Suggest):**
   - Mở rộng thêm nhóm trường ĐH Tier 2 (ĐHQG HN, ĐHQG TP.HCM, FTU, PTIT, Y Dược Cần Thơ/Thái Bình...) + 10–15 học bổng Du học Chính phủ/Hiệp định (`icd.edu.vn`), nâng tổng quy mô lên **130–170 học bổng**.
   - Kết hợp kết quả phỏng vấn người dùng của **Team UX (Khánh Ly)** để chốt trọng số gợi ý học bổng phù hợp (lọc cứng theo giai đoạn người học & phạm vi + chấm điểm theo vùng, khối ngành, điểm dự kiến/GPA, hoàn cảnh) và kiểm thử trên 15 hồ sơ mẫu (Personas).
3. **Sprint 4 — Data QA, Kiểm thử Nội bộ & Bàn giao Vận hành:**
   - Kiểm tra hiển thị thực tế trên Mobile/Desktop cùng UX & Engineer (đặc biệt với nhãn `annual_reference` cho các trường chưa công bố đề án 2027).
   - Phối hợp anh/chị tư vấn viên TVTS Quảng Trị rà soát nghiệp vụ tuyển sinh, kiểm tra link sống 100% và bàn giao quy trình cập nhật theo 2 đợt cao điểm (tháng 3–5 và tháng 8–9).

---

## 5. Quản trị Rủi ro Trọng yếu

| Rủi ro | Giải pháp kiểm soát |
| :--- | :--- |
| **Vỡ thiết kế DB do bỏ sót đặc thù khối Sư phạm / Y Dược / Quỹ ngoài** | Khắc phục ngay từ Sprint 1 nhờ ma trận lấy mẫu đủ 4 khối ngành × 3 miền + 2 trường tư + Quỹ/Du học. |
| **Trường chưa công bố Đề án tuyển sinh 2027 dịp đầu năm** | Dùng thông báo chính thức năm gần nhất cho học bổng thường niên, gắn `status = "annual_reference"` kèm năm tham khảo minh bạch. |
| **Sa đà code crawler phức tạp làm chậm tiến độ dữ liệu** | Không viết crawler riêng cho từng web trường ở giai đoạn đầu; ưu tiên Google Sheets Staging + Script Validate tự động + Peer Review 4 mắt. |
