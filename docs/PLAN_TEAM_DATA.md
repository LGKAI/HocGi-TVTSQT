# KẾ HOẠCH TRIỂN KHAI TEAM DATA — DỰ ÁN HỌC BỔNG (HOCGI.VN)

- **Tổ chức:** Tư vấn Tuyển sinh Quảng Trị — Ban Dev (`[TVTS.27] DEV`)
- **Sản phẩm tích hợp:** Tính năng **Học bổng & Gợi ý học bổng phù hợp** trên [hocgi.vn](https://hocgi.vn/)
- **Cơ cấu phối hợp 3 Team (Ban Dev):**
  - **Team Engineer** — Lead: **Trình** (Review hiện trạng `hocgi.vn`, thiết kế Database & kiến trúc kỹ thuật)
  - **Team Data** — Lead: **Gia Khánh** (Research nguồn thực tế, thiết kế Data Schema, chuẩn bị dữ liệu mẫu, quy trình kiểm chứng & thu thập dữ liệu)
  - **Team User Experience / User Experiment** — Lead: **Khánh Ly** (Research nền tảng học bổng, phỏng vấn người dùng, thiết kế User Flow & UI/UX)
- **Checklist quản lý tiến độ chung (PM):** [Google Sheets Checklist Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)
- **Quy mô Team Data:** 3–5 thành viên (nền tảng Python cơ bản, làm việc bán thời gian)
- **Đối tượng người dùng hướng tới:** Học sinh lớp 12, Tân sinh viên, Sinh viên Đại học (trọng tâm học bổng trong nước tại các trường ĐH & quỹ xã hội/địa phương, mở rộng có chọn lọc học bổng du học)

---

## ĐỊNH HƯỚNG QUẢN TRỊ DỰ ÁN THEO SPRINT

> [!IMPORTANT]
> **Nguyên tắc chỉ đạo của Project Manager cho Sprint 1 (từ nay đến Chủ Nhật 03/01/2027):**
> - **Tập trung 100% vào Research và Thiết kế trước — CHƯA VỘI IMPLEMENT** (chưa viết crawler tự động hàng loạt, chưa thu thập đại trà khi 3 team chưa chốt cấu trúc chung).
> - **Mục tiêu buổi họp Chủ Nhật (03/01 — 10 phút/team):** Đối chiếu kết quả research của cả 3 team (Hiện trạng hệ thống & DB từ **Engineer** + Dữ liệu thực tế & Schema mẫu từ **Data** + Insight giao diện & người dùng từ **UX**) để **chốt hướng làm chung thống nhất** cho Sprint 2, tránh việc mỗi team đi một hướng.

```mermaid
flowchart LR
    S1["Sprint 1 (Tới CN 03/01): Research, Schema và 10+ Sample"] --> M1["Meeting 03/01: Chốt hướng chung 3 Team"]
    M1 --> S2["Sprint 2: Chuẩn hóa Staging và Thu thập Core Data"]
    S2 --> S3["Sprint 3: Mở rộng Dữ liệu và Logic Gợi ý (Suggest)"]
    S3 --> S4["Sprint 4: Data QA, Testing thực tế và Go-live"]
```

---

## PHẦN I. KẾ HOẠCH TRỌNG TÂM SPRINT 1 — RESEARCH & THIẾT KẾ (TỚI CN 03/01/2027)

### 1. Mục tiêu & 4 Đầu ra Bắt buộc của Team Data trong Sprint 1

Bám sát yêu cầu của PM, Team Data cam kết hoàn thành **4 đầu ra cụ thể** trước buổi họp Chủ Nhật (03/01):

| STT | Yêu cầu của PM | Chỉ tiêu cụ thể của Team Data | File / Sản phẩm bàn giao |
| :-: | :--- | :--- | :--- |
| **1** | Research thông tin học bổng từ **ít nhất 5 trường**, xem dữ liệu thực tế có những dạng nào, có điểm gì khác nhau | Khảo sát sâu **6 trường ĐH đại diện cho 6 mô hình học bổng khác nhau** (+ tham chiếu nhanh 1–2 học bổng Quỹ/Du học để đảm bảo Schema mở) | [docs/SPRINT1_RESEARCH_REPORT.md](docs/SPRINT1_RESEARCH_REPORT.md) |
| **2** | Đề xuất **cấu trúc dữ liệu, các trường thông tin cần có** để thống nhất với Engineer | Thiết kế **Data Schema Draft v1.0** + Từ điển dữ liệu (phân tách rõ trường Bắt buộc / Tùy chọn, trường Hiển thị / trường Lọc & Gợi ý) | [docs/DATA_DICTIONARY.md](docs/DATA_DICTIONARY.md) & [schemas/scholarship_schema_v1.json](schemas/scholarship_schema_v1.json) |
| **3** | Chuẩn bị **ít nhất 10 bản ghi mẫu từ nguồn chính thức** để Engineer dùng khi thiết kế DB | Xây dựng **10–15 bản ghi mẫu thực tế** lấy từ nguồn chính thống của các trường đã khảo sát, phủ đủ các trường hợp đặc thù (nhiều mức thưởng, xét tự động, nộp hồ sơ riêng, KKHT, doanh nghiệp/vượt khó) | [data/samples/scholarships_sample_v1.json](data/samples/scholarships_sample_v1.json) & bản `.csv` |
| **4** | Xây dựng **Checklist kiểm chứng thông tin** + chuẩn bị **10 phút trình bày CN (03/01)** | Bộ **Checklist kiểm chứng 5 bước** áp dụng ngay cho tập dữ liệu mẫu + Dàn ý trình bày 10 phút khớp các điểm cần chốt với Engineer & UX | [docs/VERIFICATION_CHECKLIST.md](docs/VERIFICATION_CHECKLIST.md) & [docs/MEETING_03_01_PITCH.md](docs/MEETING_03_01_PITCH.md) |

---

### 2. Chiến lược Chọn Trường Khảo sát trong Sprint 1 (Đủ đa dạng để không sót trường hợp)

Thay vì chọn ngẫu nhiên 5 trường giống nhau, Team Data chọn **6 trường thuộc các nhóm hoàn toàn khác nhau** (ưu tiên các trường học sinh Quảng Trị rất quan tâm) để bóc tách hết mọi "dị biệt" của dữ liệu thực tế:

| STT | Trường khảo sát | Nhóm đại diện | Mục đích khảo sát (Điểm khác biệt cần bóc tách) |
| :-: | :--- | :--- | :--- |
| **1** | **ĐH Bách khoa – ĐH Đà Nẵng (DUT)** | Công lập kỹ thuật miền Trung | Học bổng đầu vào HSG/Thủ khoa + Học bổng doanh nghiệp tài trợ theo khoa (EVN, Nitori...) + Học bổng ngành kỹ thuật/bán dẫn trọng điểm |
| **2** | **ĐH Kinh tế – ĐH Huế (HCE)** | Công lập kinh tế miền Trung | Học bổng Tân SV chia mốc điểm thi THPT (≥ 27đ miễn 100% HK1, ≥ 25đ miễn 50% HK1, *không tính điểm ưu tiên*) + Quỹ ngoài tài trợ tại trường (VietHope, GrabScholar) |
| **3** | **ĐH Kinh tế Quốc dân (NEU)** | Công lập tự chủ Top Hà Nội | Học bổng Tài năng đầu vào theo phương thức xét tuyển + Học bổng Khuyến khích học tập (KKHT) xét theo tín chỉ, GPA & điểm rèn luyện từng kỳ |
| **4** | **ĐH Kinh tế TP.HCM (UEH)** | Công lập đa ngành Top TP.HCM | Quỹ học bổng tuyển sinh chia 3 hạng (Xuất sắc / Toàn phần / Bán phần) + Học bổng hỗ trợ học tập vượt khó + Ưu tiên ngành công nghệ mới |
| **5** | **Trường Đại học FPT** | Tư thục lớn (dành cho cả HS lớp 12 thi/xét sớm) | Học bổng Tài năng 50%–100% **toàn khóa 4 năm**, yêu cầu nộp hồ sơ/bài luận/video hoặc thi học bổng ngay từ lớp 12, có điều kiện duy trì hàng năm |
| **6** | **Trường Đại học VinUni** | Tư thục tinh hoa / chuẩn quốc tế | Kết hợp nhiều lớp hỗ trợ: Trợ cấp mặc định 35% + Học bổng Tài năng 50%–100% + Hỗ trợ tài chính (Financial Aid) + Cộng thưởng nữ sinh STEM & điều kiện CGPA duy trì |

*(Ghi chú mở rộng: Team khảo sát lướt thêm 01 học bổng Quỹ độc lập không gắn trường cố định như **Tiếp sức đến trường – Báo Tuổi Trẻ** và 01 học bổng Du học Hiệp định trên `icd.edu.vn` để đảm bảo Schema đề xuất cho Team Engineer không bị khóa cứng vào một trường ĐH duy nhất.)*

---

### 3. Tổng hợp Sơ bộ 6 Khác biệt Thực tế Cần Đưa Vào Thiết kế Schema & Database

Đây là những phát hiện cốt lõi Team Data cần làm rõ qua quá trình research để báo cáo vào ngày CN (03/01):

1. **Khác biệt về định dạng nguồn công bố:**
   - Trường tư thục (`FPT`, `VinUni`) có landing page học bổng riêng rất rõ ràng.
   - Trường công lập (`DUT`, `HCE`, `NEU`, `UEH`) thường nhúng chính sách học bổng đầu vào bên trong **PDF Đề án tuyển sinh**, còn học bổng từng kỳ/doanh nghiệp lại đăng dạng **tin tức hoặc file PDF/ảnh đính kèm** trên web Phòng Công tác Sinh viên (CTSV).
2. **Khác biệt về cấu trúc giá trị (1 chương trình – nhiều mức thưởng):**
   - Nhiều học bổng không chỉ có 1 con số mà chia thành **nhiều bậc (`tiers`)** trong cùng một thông báo (VD: mức 100%, 70%, 50% ứng với từng mốc điểm). Nếu tách rời từng bậc thành học bổng riêng sẽ gây trùng lặp; nếu gộp chung thành 1 chuỗi chữ thì không lọc/gợi ý theo điểm được -> **Cần cấu trúc `value_tiers` kết hợp ngưỡng tối thiểu `eligibility_criteria`**.
3. **Khác biệt giữa "Điều kiện đạt học bổng" và "Điều kiện duy trì học bổng":**
   - Học bổng 1 kỳ/1 lần không có điều kiện duy trì; nhưng học bổng toàn khóa 4 năm (`FPT`, `VinUni`) bắt buộc đạt GPA/rèn luyện tối thiểu mỗi năm để giữ học bổng -> **Cần trường `renewal_condition` riêng** để học sinh không hiểu lầm.
4. **Khác biệt về phương thức nhận học bổng (`application_method`):**
   - *Nhóm xét tự động khi nhập học:* Thí sinh không cần nộp đơn riêng trước khi thi, chỉ cần trúng tuyển đạt ngưỡng điểm/giải thưởng.
   - *Nhóm nộp hồ sơ / dự thi riêng có deadline cứng:* Học sinh lớp 12 phải chuẩn bị bài luận, chứng chỉ, xác nhận hoàn cảnh trước hạn chót (nếu biết muộn lúc nhập học là đã hết hạn).
5. **Khác biệt về quy tắc tính điểm xét tuyển:**
   - Có trường tính tổng điểm thi THPT *không bao gồm điểm ưu tiên khu vực/đối tượng* (`HCE`, `UEH`), có trường xét theo học bạ lớp 12 hoặc xếp hạng SchoolRank (`FPT`), có trường xét GPA hệ 4 hoặc hệ 10 cho SV đang học -> **Không thể dùng chung 1 cột `min_score` mơ hồ**, phải tách rõ `min_thpt_score`, `min_hs_gpa_10`, `min_uni_gpa_4` và ghi chú quy tắc tính điểm.
6. **Khác biệt về đơn vị cấp & phạm vi áp dụng:**
   - Học bổng của trường chỉ gắn với 1 `university_id`; nhưng học bổng Quỹ xã hội (*Tiếp sức đến trường*, *Vallet*) áp dụng cho tân sinh viên nhiều trường, và học bổng Du học không nằm trong danh sách ĐH trong nước -> **Quan hệ Trường ĐH – Học bổng trong DB không nên khóa cứng `NOT NULL` 1-nhiều bắt buộc**, mà cần hỗ trợ học bổng độc lập / đa trường.

---

### 4. Lịch chạy Sprint 1 (31/12/2026 – 03/01/2027) & Phân công Thành viên

Vì thời gian từ nay tới Chủ Nhật (03/01) chỉ còn **3,5 ngày**, công việc được chia nhỏ theo từng ngày rõ ràng, khối lượng vừa sức (mỗi thành viên chỉ tốn ~2–3 giờ/ngày):

| Thời gian | Đầu việc cụ thể | Phụ trách | Đầu ra kiểm tra |
| :--- | :--- | :--- | :--- |
| **Ngày 1 — Thứ Năm (31/12)** | 1. Họp nhanh Team Data (20 phút): giao mỗi thành viên research 1–2 trường theo phiếu mẫu.<br/>2. Cập nhật danh sách task, người phụ trách & deadline lên **Google Sheets Checklist của PM**.<br/>3. Liên hệ nhanh **Trình (Lead Engineer)** hỏi hiện trạng dữ liệu học bổng/trường ĐH đang có trên `hocgi.vn`. | **Gia Khánh** + Cả team | Checklist của PM đã điền đủ tên & deadline của Team Data |
| **Ngày 2 — Thứ Sáu (01/01)** | 1. Mỗi thành viên khảo sát sâu 1–2 trường được giao (lưu link chính thống, chụp/ghi chú các loại học bổng có trong trường).<br/>2. Mỗi thành viên nhập **2–3 bản ghi mẫu thực tế** đúng cấu trúc đề xuất (gom đủ **10–15 bản ghi** toàn team). | Toàn bộ thành viên (mỗi người 1–2 trường) | Điền xong phiếu research từng trường + 10–15 bản ghi nháp |
| **Ngày 3 — Thứ Bảy (02/01)** | 1. **Kiểm chứng chéo (Peer Check)** toàn bộ 10–15 bản ghi bằng `VERIFICATION_CHECKLIST.md` + chạy `python scripts/validate_samples.py`.<br/>2. Tổng hợp báo cáo so sánh sự khác biệt giữa các trường & chốt **Data Schema Draft v1.0**.<br/>3. Gửi trước file `scholarships_sample_v1.json` + `DATA_DICTIONARY.md` cho **Trình (Engineer)** và **Khánh Ly (UX)** xem trước buổi họp. | Cả team kiểm chéo; **Gia Khánh** chốt báo cáo & gửi 2 Lead | `scholarships_sample_v1.json` pass 100% validate; báo cáo research hoàn chỉnh |
| **Ngày 4 — Chủ Nhật (03/01)** | 1. Điền đầy đủ link kết quả vào Google Sheets Checklist của PM trước giờ họp.<br/>2. **Trình bày 10 phút** kết quả Sprint 1 của Team Data.<br/>3. Cùng PM, Engineer & UX chốt Schema chính thức + phạm vi thu thập cho Sprint 2. | **Gia Khánh** trình bày (cả team tham dự) | Chốt được Database Schema & kế hoạch Sprint 2 |

#### Mẫu Chia Task Gợi ý cho Team 3–5 Người (Để Gia Khánh điền ngay lên Google Sheets của PM)

| Task trên Checklist PM | Gợi ý phân công (Team 4 người) | Deadline nội bộ | Link kết quả bàn giao |
| :--- | :--- | :---: | :--- |
| Research học bổng khối Công lập miền Trung (ĐH Bách khoa ĐN, ĐH Kinh tế Huế) + làm 4 bản ghi mẫu | Thành viên 1 | 21:00 - 01/01 | Link tới mục tương ứng trong `SPRINT1_RESEARCH_REPORT.md` & `scholarships_sample_v1.json` |
| Research học bổng khối Công lập Top HN/HCM (NEU, UEH) + làm 4 bản ghi mẫu | Thành viên 2 | 21:00 - 01/01 | Link tới mục tương ứng trong `SPRINT1_RESEARCH_REPORT.md` & `scholarships_sample_v1.json` |
| Research học bổng khối Tư thục / Xét sớm lớp 12 (ĐH FPT, VinUni) & tham chiếu Quỹ ngoài + làm 4 bản ghi mẫu | Thành viên 3 | 21:00 - 01/01 | Link tới mục tương ứng trong `SPRINT1_RESEARCH_REPORT.md` & `scholarships_sample_v1.json` |
| Tổng hợp điểm khác biệt dữ liệu, thiết kế Data Schema Draft v1.0 & Data Dictionary | **Gia Khánh (Lead)** | 18:00 - 02/01 | Link `DATA_DICTIONARY.md` & `scholarship_schema_v1.json` |
| Xây dựng Checklist kiểm chứng thông tin & rà soát chéo toàn bộ ≥ 10 bản ghi mẫu | **Gia Khánh** + Cả team review chéo | 22:00 - 02/01 | Link `VERIFICATION_CHECKLIST.md` & bộ Sample đã verify |
| Chuẩn bị slide / tài liệu trình bày 10 phút cho buổi họp CN (03/01) | **Gia Khánh (Lead)** | 10:00 - 03/01 | Link `MEETING_03_01_PITCH.md` / Slide trình bày |

*(Nếu team có 3 người: Gia Khánh nhận luôn cụm trường số 3; nếu team có 5 người: tách thêm 1 bạn chuyên khảo sát nhóm học bổng Quỹ học sinh lớp 12 Quảng Trị + Du học Hiệp định và phụ trách QA tổng.)*

---

### 5. Khung Trình bày 10 Phút Ngày Chủ Nhật (03/01) & Các Điểm Cần Chốt 3 Team

Chi tiết kịch bản nằm trong [docs/MEETING_03_01_PITCH.md](docs/MEETING_03_01_PITCH.md), tóm tắt cấu trúc 10 phút:
1. **Phút 0–3 — Kết quả Research thực tế 6 trường:** Trình bày nhanh các dạng học bổng thực tế và **6 điểm khác biệt lớn** (nguồn PDF vs Web, 1 học bổng nhiều bậc thưởng, điều kiện xét vs điều kiện duy trì, xét tự động vs nộp hồ sơ sớm từ lớp 12, cách tính điểm không cộng ưu tiên, học bổng trường vs học bổng quỹ).
2. **Phút 3–6 — Đề xuất Cấu trúc dữ liệu (Schema v1.0) & Demo 10+ bản ghi mẫu:** Cho xem trực tiếp các trường thông tin đề xuất và 2–3 bản ghi mẫu điển hình đã chuẩn hóa từ nguồn chính thống.
3. **Phút 6–8 — Checklist Kiểm chứng thông tin:** Cách Team Data đảm bảo dữ liệu chính xác 100% có link nguồn gốc và hướng xử lý các học bổng thường niên chưa ra thông báo năm 2027 (`annual_reference`).
4. **Phút 8–10 — 4 câu hỏi chốt hướng làm chung với Engineer & UX:**
   - *Với Team Engineer (Trình):* (1) Hiện trạng `hocgi.vn` đã có sẵn bảng trường/ngành với mã định danh nào để Team Data map theo? (2) Cấu trúc DB dự kiến tách bảng `scholarships` – `scholarship_tiers` – `universities` (quan hệ nhiều-nhiều) hay lưu JSON cho `value_tiers` & `eligibility_criteria`?
   - *Với Team UX (Khánh Ly):* (3) Qua research 3 web học bổng & góc nhìn người dùng, những bộ lọc và thông tin nào cần ưu tiên đưa lên thẻ tóm tắt (Card) vs trang Chi tiết? (4) Định hướng tính năng **Gợi ý học bổng phù hợp (Suggest)** sẽ hỏi người dùng những tiêu chí nào để Team Data chuẩn hóa trường điều kiện tương ứng ở Sprint 2?

---

## PHẦN II. ĐỀ XUẤT CẤU TRÚC DỮ LIỆU HỌC BỔNG (DATA SCHEMA DRAFT v1.0)

Cấu trúc gồm **6 nhóm trường** (chi tiết kiểu dữ liệu và giá trị chuẩn xem tại [docs/DATA_DICTIONARY.md](docs/DATA_DICTIONARY.md)), được chia rõ độ ưu tiên để Team Engineer dễ thiết kế Database:

| Nhóm | Các trường cốt lõi (Bắt buộc có) | Các trường bổ trợ / Phục vụ Lọc & Suggest | Lý do thiết kế từ thực tế Research |
| :--- | :--- | :--- | :--- |
| **1. Định danh & Nguồn cấp** | `slug`, `title`, `scope`, `provider_type`, `provider_name`, `destination_country`, `academic_year` | `university_codes` (mảng mã trường khớp `hocgi.vn`, cho phép `["ALL"]` hoặc `[]`), `university_names` | Tách `provider_name` và `university_codes` để lưu được cả học bổng của Trường ĐH, học bổng Doanh nghiệp tài trợ tại trường, học bổng Quỹ độc lập và Du học |
| **2. Đối tượng & Phân loại** | `target_stage` (`lop_12`, `tan_sinh_vien`, `sinh_vien_dai_hoc`), `scholarship_type`, `education_level` | `target_tags` (`hsg_quoc_gia_tinh`, `thu_khoa`, `hoan_canh_kho_khan`, `hoc_sinh_quang_tri`, `nu_sinh_stem`...), `applicable_majors` | Nhiều học bổng xét ngay khi còn là HS lớp 12 (FPT, VinUni) hoặc chỉ áp dụng riêng cho khối ngành STEM/Bán dẫn (DUT, UEH) |
| **3. Giá trị & Các bậc thưởng** | `value_type`, `currency`, `value_display_text` | `value_min_vnd`, `value_max_vnd`, `tuition_coverage_pct`, `benefits`, `value_tiers` (danh sách mức thưởng), `duration`, `quantity` | Giải quyết bài toán 1 học bổng chia nhiều mức (50% / 70% / 100%) hoặc hỗ trợ theo tháng (4,2–5,5 triệu/tháng) mà vẫn sort/filter theo tiền VNĐ được |
| **4. Điều kiện, Duy trì & Hồ sơ** | `eligibility_summary`, `application_method`, `is_recurring`, `status` | `eligibility_criteria` (JSON: điểm THPT, học bạ, GPA ĐH, IELTS, giải HSG, yêu cầu hộ nghèo, ghi chú không tính điểm ưu tiên), `renewal_condition`, `required_documents`, `open_date`, `deadline_date` | Tách bạch điều kiện đầu vào, **điều kiện duy trì (`renewal_condition`)** qua các năm và cách thức nộp (`auto_on_admission` vs nộp hồ sơ riêng) |
| **5. Hiển thị & Tìm kiếm** | `short_description` | `keywords` | Hỗ trợ hiển thị gọn trên Card UI và tìm kiếm nhanh theo tên viết tắt trường (`DUT`, `HCE`, `NEU`, `UEH`...) |
| **6. Truy vết & Kiểm chứng** | `source_url`, `source_type`, `verified_by`, `verified_at`, `review_status` | `verification_notes` | Bắt buộc 100% bản ghi truy vết được về nguồn chính thống theo đúng Checklist kiểm chứng |

---

## PHẦN III. ĐỊNH HƯỚNG LỘ TRÌNH CÁC SPRINT TIẾP THEO (SAU MEETING 03/01)

> [!NOTE]
> Lộ trình dưới đây là khung định hướng để Team Data chủ động chuẩn bị nguồn lực. Phạm vi và chi tiết từng Sprint sẽ được **cập nhật lại ngay sau buổi họp chốt hướng chung ngày 03/01** cùng PM, Team Engineer và Team UX.

### Sprint 2 — Chốt Schema Chính thức, Dựng Staging & Thu thập Core Data (Tier 1)
- **Mục tiêu:** Chuyển hóa thiết kế đã chốt ngày 03/01 thành quy trình thu thập chuẩn hóa; ưu tiên chất lượng dữ liệu trước khi tăng số lượng.
- **Công việc chính:**
  1. Cập nhật Schema chính thức (v1.1) khớp 100% với sơ đồ Database của Team Engineer và bảng mã trường/ngành trên `hocgi.vn`.
  2. Dựng **Google Sheets Staging** (có sẵn Data Validation dropdown) + hoàn thiện script Python kiểm tra tự động (Schema + Link sống + Trùng lặp) và script hỗ trợ trích xuất bán tự động từ PDF/Web khi thực sự cần.
  3. Thu thập & kiểm chứng chéo nhóm **Tier 1 ưu tiên cao nhất** (~60–90 học bổng): Khối ĐH Huế, Khối ĐH Đà Nẵng, nhóm trường Top HN/TP.HCM được HS Quảng Trị quan tâm nhiều nhất và các Quỹ học bổng sát sườn với HS lớp 12 / Tân SV Quảng Trị (*Tiếp sức đến trường*, *Khuyến học Quảng Trị*, *Vallet*...).
  4. Phối hợp Team Engineer test thông luồng import dữ liệu mẫu và lô Tier 1 lên môi trường phát triển.

### Sprint 3 — Mở rộng Độ phủ & Chuẩn hóa Dữ liệu cho Tính năng Lọc / Gợi ý (Suggest)
- **Mục tiêu:** Mở rộng tập dữ liệu đạt ngưỡng MVP (~120–160 học bổng) và tối ưu các trường điều kiện để tính năng Lọc & Gợi ý học bổng phù hợp hoạt động chính xác.
- **Công việc chính:**
  1. Thu thập tiếp nhóm trường ĐH **Tier 2**, các học bổng doanh nghiệp/quỹ toàn quốc và **10–15 học bổng Du học tiêu biểu** (nguồn Chính phủ/Hiệp định `icd.edu.vn`, Đại sứ quán).
  2. Kết hợp insight phỏng vấn người dùng thực tế từ **Team UX (Khánh Ly)** để chuẩn hóa bộ tiêu chí **Matching / Suggest** (lọc cứng theo đối tượng Lớp 12 / Tân SV / SV ĐH + chấm điểm mức độ phù hợp theo trường, ngành, điểm số, ngoại ngữ, hoàn cảnh; đảm bảo luôn có phương án fallback không trả về 0 kết quả).
  3. Kiểm thử bộ lọc và kết quả gợi ý trên 10–15 hồ sơ người dùng giả lập (Personas).

### Sprint 4 — Data QA Toàn diện, Kiểm thử Nội bộ & Bàn giao Vận hành
- **Mục tiêu:** Đảm bảo ≥ 98% độ chính xác thông tin trước khi phát hành chính thức lên `hocgi.vn`.
- **Công việc chính:**
  1. Rà soát hiển thị thực tế trên Desktop & Mobile cùng Team UX và Team Engineer (kiểm tra tràn chữ, lỗi định dạng, nhãn *"Học bổng thường niên – Tham khảo năm gần nhất"* cho các trường chưa công bố đề án 2027).
  2. Phối hợp kiểm thử nội bộ cùng các anh/chị tư vấn viên của TVTS Quảng Trị để hiệu chỉnh các chi tiết nghiệp vụ tuyển sinh.
  3. Chạy kiểm tra link sống toàn bộ tập dữ liệu lần cuối và bàn giao tài liệu quy trình cập nhật dữ liệu theo mùa tuyển sinh (đợt công bố Đề án tuyển sinh tháng 3–5 và đợt nhập học tháng 8–9).

---

## PHẦN IV. QUẢN TRỊ RỦI RO & NGUYÊN TẮC ĐẢM BẢO TÍNH KHẢ THI

| Rủi ro thường gặp | Giải pháp thực tế của Team Data |
| :--- | :--- |
| **Mỗi team hiểu cấu trúc học bổng một kiểu, phải sửa lại DB/UI nhiều lần** | Giải quyết ngay ở **Sprint 1**: dùng 10+ bản ghi thực tế từ 6 trường khác nhau làm "vật mẫu" đối chiếu trực tiếp với sơ đồ DB của Engineer và wireframe/research của UX vào ngày CN (03/01). |
| **Sa đà viết code crawler phức tạp ngay từ đầu làm trễ tiến độ dữ liệu** | Tuân thủ đúng định hướng của PM: Sprint 1 không viết bot crawl; các Sprint sau ưu tiên **Google Sheets Staging + Script Validate gọn nhẹ + Trích xuất bán tự động**, chỉ tự động hóa những khâu thật sự lặp lại nhiều. |
| **Nhiều trường chưa công bố Đề án tuyển sinh 2027 vào thời điểm đầu năm** | Thu thập từ Đề án / Thông báo chính thức gần nhất của các chương trình học bổng duy trì hàng năm, gắn trạng thái `annual_reference` kèm ghi chú rõ năm tham khảo và link gốc minh bạch. |
| **Thành viên bận lịch thi / lịch học, khó đồng bộ tiến độ** | Chia việc theo đơn vị nhỏ (**1–2 trường/thành viên** ở Sprint 1; **lô 3–5 trường** ở các Sprint sau), theo dõi công khai trên Google Sheets Checklist của PM và review chéo ngắn gọn. |
