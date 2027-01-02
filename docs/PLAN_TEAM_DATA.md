# KẾ HOẠCH TEAM DATA — DỰ ÁN HỌC BỔNG HOCGI.VN

- **Tổ chức:** Tư vấn Tuyển sinh Quảng Trị — Ban Dev (`[TVTS.27] DEV`)
- **Cơ cấu Phối hợp 3 Team (Ban Dev):**
  - **Team Engineer** — Lead: **Tiến Trình** (Review hiện trạng [hocgi.vn](https://hocgi.vn/), thiết kế Database, API & Suggest Engine)
  - **Team Data** — Lead: **Gia Khánh** | Thành viên: **Ngọc Sĩ** (Research nguồn thực tế, thiết kế Data Schema, dữ liệu mẫu, quy trình kiểm chứng & thu thập dữ liệu)
  - **Team User Experience / User Experiment** — Lead: **Khánh Ly** (Research nền tảng học bổng, phỏng vấn người dùng, User Flow & UI/UX)
- **Checklist tiến độ chung (PM):** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)
- **Quy mô Team Data:** **02 thành viên** (**Gia Khánh** & **Ngọc Sĩ** — nền tảng Python, vận hành mô hình đối xứng 1–1 & tự động hóa AI)
- **Đối tượng mục tiêu:** Học sinh lớp 12, Tân sinh viên, Sinh viên Đại học
- **Phạm vi dữ liệu (4 trụ cột nguồn):** Trường ĐH Công lập, Trường ĐH Tư thục, **Quỹ học bổng Tổ chức Độc lập** (*VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting...*) và Học bổng Du học Chính phủ/Hiệp định.

---

## 1. Lộ trình Quản trị Toàn dự án (4 Sprint — Tối ưu cho Team 2 Người)

> [!IMPORTANT]
> **Nguyên tắc Sprint 1 (tới Chủ Nhật 03/01/2027):** Tập trung 100% vào **Research thực tế và Thiết kế trước — chưa vội implement**. Với quy mô tinh gọn **2 thành viên (Gia Khánh & Ngọc Sĩ)**, chiến lược xuyên suốt của Team Data là **chuẩn hóa Schema thật chặt ở Sprint 1**, sau đó dùng **AI Multimodal Extractor + Auto-Validator** ở Sprint 2–3 để giảm 70% công nhập liệu thủ công và duy trì **kiểm chứng chéo 1–1 (4 mắt)** trên 100% bản ghi.

```mermaid
flowchart LR
    S1["Sprint 1 (Tới 03/01): Research 4 trụ cột, Schema v1.0 & 22 Sample"] --> M1["Meeting 03/01: Chốt DB & UX"]
    M1 --> S2["Sprint 2: Staging, AI Extractor & Core Data (60-80 HB)"]
    S2 --> S3["Sprint 3: Mở rộng (100-140 HB) & Suggest Engine"]
    S3 --> S4["Sprint 4: Data QA, Testing thực tế & Go-live"]
```

---

## 2. Kế hoạch Chi tiết Sprint 1 (Tới Chủ Nhật 03/01/2027)

### 2.1. Đối chiếu Yêu cầu PM & Đầu ra Cam kết của Team Data

| Yêu cầu của PM cho Team Data | Kết quả thực hiện của Gia Khánh & Ngọc Sĩ | Sản phẩm bàn giao | Trạng thái |
| :--- | :--- | :--- | :---: |
| Research học bổng từ **≥ 5 trường**, phân tích dạng dữ liệu & điểm khác nhau | Khảo sát **14 trường ĐH** (3 miền × 4 khối ngành + 2 tư thục) + **7 Quỹ tổ chức độc lập** + **Du học MEXT** | [SPRINT1_RESEARCH_REPORT.md](SPRINT1_RESEARCH_REPORT.md) | Hoàn thành |
| Đề xuất **cấu trúc dữ liệu & các trường thông tin** thống nhất với Engineer | Thiết kế **Data Schema v1.0** (44 trường chia 6 nhóm), ERD 3 bảng lõi + 2 bảng phụ, Indexing & Prototype SQL chạy thật (`SCHOLARSHIPS` trên SSMS 20 + ảnh `db_diagram.png`) | [DATA_DICTIONARY.md](DATA_DICTIONARY.md), [scholarship_schema_v1.json](../schemas/scholarship_schema_v1.json), [scholarships_ssms.sql](../database/scholarships_ssms.sql) & [db_diagram.png](../database/db_diagram.png) | Hoàn thành 100% |
| Chuẩn bị **≥ 10 bản ghi mẫu từ nguồn chính thức** cho Engineer thiết kế DB | **22/22 bản ghi mẫu chính thống đã kiểm chứng chéo (`100% verified`, `0 lỗi`)** (14 ĐH + 7 Quỹ độc lập + 1 Du học) | [scholarships_sample_v1.json](../data/samples/scholarships_sample_v1.json) & bản `.csv` | Hoàn thành 100% |
| Đầu ra **Checklist kiểm chứng thông tin** & trình bày **10 phút ngày CN 03/01** | Checklist 2 cổng (**Auto-Gate + S-V-C-A 4 mắt**) & Bộ slide 15 trang (ảnh 14 ĐH + ảnh `db_diagram` thật) | [VERIFICATION_CHECKLIST.md](VERIFICATION_CHECKLIST.md) & [SLIDE_SPRINT1.pdf](SLIDE_SPRINT1.pdf) | Hoàn thành 100% |
| Cập nhật người phụ trách, deadline & kết quả lên Google Sheets của PM | Phân công chi tiết Lô A (11 mẫu) & Lô B (11 mẫu) giữa **Gia Khánh** & **Ngọc Sĩ** khớp Giai đoạn 2 | [Google Sheets Checklist](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit) | Sẵn sàng điền (Mục 2.3) |

### 2.2. Ma trận Lấy mẫu Khoa học (14 Trường ĐH + 7 Quỹ Tổ chức Độc lập + Du học)

| Khu vực \ Nhóm nguồn | Kỹ thuật | Kinh tế | Sư phạm | Y – Dược |
| :--- | :--- | :--- | :--- | :--- |
| **Hà Nội** | **HUST** (`BKA`) | **NEU** (`KHA`) | **HNUE** (`SPH`) | **HMU** (`YHB`) |
| **Huế / Đà Nẵng** | **DUT** (`DDK`) | **HCE** (`DHK`) | **DHS** (`DHS`) | **Hue-UMP** (`DHY`) |
| **TP. Hồ Chí Minh** | **HCMUT** (`QSB`) | **UEH** (`KSA`) | **HCMUE** (`SPS`) | **UMP** (`YDS`) |
| **Tư thục tiêu biểu** | **ĐH FPT** (`FPT`) | **VinUni** (`VIN`) | — | — |
| **Quỹ Tổ chức Độc lập (7 quỹ)** | **VietSeeds** (`vietseeds.org`) • **VietHope VSDP/USP** (`viethope.org`) | **Odon Vallet** (`fondationvallet.org`) • **Lương Văn Can** (`lvcfoundation.org.vn`) | **Tiếp sức đến trường** (`tuoitre.vn`) • **Nâng bước thủ khoa** (`tienphong.vn`) | **Lawrence S. Ting** (`lsts.edu.vn`) *(mở rộng Sprint 2: AmCham, Vingroup, Hội Khuyến học Quảng Trị)* |
| **Du học đối chứng** | **MEXT Nhật Bản** (`vn.emb-japan.go.jp`, `icd.edu.vn`) | *(Mở rộng Sprint 3: GKS Hàn, CSC Trung Quốc, Hiệp định Hungary/Nga...)* | — | — |

### 2.3. Phân công Đối xứng 2 Thành viên (`Gia Khánh` & `Ngọc Sĩ`) — Dùng để Điền Google Sheets của PM

| STT | Hạng mục công việc (Task Sprint 1) | Người phụ trách | Người review chéo | Deadline | Link kết quả bàn giao |
| :-: | :--- | :---: | :---: | :---: | :--- |
| **1** | Research & chuẩn hóa **Lô A (11 học bổng)**: Kỹ thuật (`HUST, DUT, HCMUT`), Tư thục (`ĐH FPT, VinUni`), 5 Quỹ độc lập (`VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường`) & Du học (`MEXT Nhật Bản`) | **Gia Khánh** | **Ngọc Sĩ** | 01/01/2027 | `docs/SPRINT1_RESEARCH_REPORT.md` & `data/samples/scholarships_sample_v1.json` (`11/11 verified`) |
| **2** | Research & chuẩn hóa **Lô B (11 học bổng)**: Kinh tế (`NEU, HCE, UEH`), Sư phạm (`HNUE, DHS, HCMUE`), Y Dược (`HMU, Hue-UMP, UMP`) & 2 Quỹ độc lập (`Nâng bước thủ khoa, Lawrence S. Ting`) | **Ngọc Sĩ** | **Gia Khánh** | 02/01/2027 | `docs/SPRINT1_RESEARCH_REPORT.md` & `data/samples/scholarships_sample_v1.json` (`11/11 verified`) |
| **3** | Thiết kế Data Schema v1.0 (44 trường / 6 nhóm), đề xuất ERD N–N, Indexing, Prototype SQL (`SCHOLARSHIPS` trên SSMS 20) & script `validate_samples.py` | **Gia Khánh** | **Ngọc Sĩ** | 02/01/2027 | `docs/DATA_DICTIONARY.md`, `schemas/scholarship_schema_v1.json`, `database/scholarships_ssms.sql`, `scripts/validate_samples.py` |
| **4** | Xây dựng Checklist kiểm chứng 2 cổng (Auto-Gate & S-V-C-A) và hoàn tất kiểm duyệt chéo 4 mắt toàn bộ **22/22 bản ghi mẫu (`100% verified`, `0 lỗi`)** | **Ngọc Sĩ** & **Gia Khánh** | Đối soát 1–1 | 02/01/2027 | `docs/VERIFICATION_CHECKLIST.md` & `data/samples/scholarships_sample_v1.csv` |
| **5** | Hoàn thiện Slide báo cáo 15 trang (ảnh 14 ĐH + `db_diagram.png` SSMS 20), gửi trước Schema/Sample cho **Tiến Trình** & **Khánh Ly** | **Gia Khánh** & **Ngọc Sĩ** | Cả team | 03/01/2027 | `docs/SLIDE_SPRINT1.pdf` |

---

## 3. Kế hoạch Chi tiết Sprint 2 – 3 – 4 (Rõ ràng, Dễ Theo dõi cho Team 2 Người)

### 3.1. Bảng Tổng quan Lộ trình & Mục tiêu Định lượng

| Giai đoạn | Thời gian dự kiến | Mục tiêu dữ liệu (KPI) | Trọng tâm kỹ thuật của Team Data | Phối hợp liên Team |
| :--- | :---: | :---: | :--- | :--- |
| **Sprint 2: Hạ tầng & Dữ liệu Lõi** | 04/01 – 10/01 | **60 – 80 HB** sạch (`100% Verified`) | Dựng Pipeline bán tự động (`extract_ai.py` + Sheets Staging) & phủ sâu cụm ĐH Huế/ĐN, 14 ĐH lõi và Quỹ độc lập | **Tiến Trình:** Chốt DB v1.1 & API Bulk Upsert<br/>**Khánh Ly:** Khớp 5 nhóm bộ lọc & Card UI |
| **Sprint 3: Mở rộng & Suggest Engine** | 11/01 – 17/01 | **100 – 140 HB** sạch (`100% Verified`) | Mở rộng 10–15 trường ĐH phổ biến + 10–12 HB Du học + tinh chỉnh Thuật toán Gợi ý 2 tầng (100đ) | **Tiến Trình:** Ghép công thức Suggest Engine<br/>**Khánh Ly:** Form 5 câu & Nhãn lý do gợi ý |
| **Sprint 4: Data QA & Go-live** | 18/01 – 27/01 | **≥ 98% đạt QA**, **0 link chết** | Kiểm thử toàn diện trên Staging/Mobile, rà nghiệp vụ với TVTS Quảng Trị & bàn giao lịch vận hành 2 mùa/năm | **Cả 3 Team + Tư vấn viên TVTS:** Testing 2 vòng & Deploy chính thức `hocgi.vn` |

---

### 3.2. Chi tiết Công việc Từng Sprint & Phân vai (`Gia Khánh` & `Ngọc Sĩ`)

#### Sprint 2 (Tuần 2: 04/01 – 10/01) — Dựng Pipeline Bán tự động & Phủ Dữ liệu Lõi (60 – 80 HB)
- **Mục tiêu:** Chuyển từ bộ mẫu 22 bản ghi sang kho dữ liệu lõi đủ độ sâu để Team Engineer & UX ghép giao diện thật trên Staging.
- **Gia Khánh (Kỹ thuật & Lô A mở rộng):**
  1. Nhận bảng mã `universities` & `majors` hiện có trên `hocgi.vn` từ **Tiến Trình**, khóa `Data Schema v1.1` và quy chuẩn API **Bulk Upsert theo `slug`**.
  2. Xây tool Python `extract_ai.py` (nhận URL / PDF Đề án tuyển sinh / ảnh thông báo → dùng LLM Structured Output bóc tách nháp đúng 44 trường, giảm ~70% thời gian nhập tay).
  3. Nâng cấp `validate_samples.py`: bổ sung tự động kiểm tra link sống (`HTTP 200`) và phát hiện trùng lặp tên học bổng (`rapidfuzz`).
  4. Thu thập & chuẩn hóa trọn bộ học bổng của cụm **Kỹ thuật, Tư thục & Toàn bộ Quỹ độc lập / Hội Khuyến học Quảng Trị** (~30–40 HB).
- **Ngọc Sĩ (Vận hành Staging & Lô B mở rộng):**
  1. Thiết lập **Google Sheets Staging** khóa sẵn Data Validation (Dropdown chuẩn Enum) và danh mục nguồn theo dõi `seed_sources.csv`.
  2. Thu thập & chuẩn hóa trọn bộ học bổng của cụm **ĐH Huế, ĐH Đà Nẵng và nhóm Kinh tế – Sư phạm – Y Dược** (~30–40 HB).
  3. Duyệt chéo Gate 2 (S-V-C-A) cho toàn bộ lô của Gia Khánh (và ngược lại) trước khi xuất JSON đẩy lên Staging DB.

#### Sprint 3 (Tuần 3: 11/01 – 17/01) — Mở rộng Độ phủ (100 – 140 HB) & Thuật toán Gợi ý (Suggest Engine)
- **Mục tiêu:** Đạt độ phủ rộng toàn quốc + du học và vận hành mượt tính năng **Gợi ý học bổng cá nhân hóa** trên `hocgi.vn`.
- **Mở rộng nguồn có chọn lọc (Chia đôi 50/50 giữa Gia Khánh & Ngọc Sĩ):**
  - Bổ sung **10–15 trường ĐH** học sinh Quảng Trị đăng ký nhiều nhất tiếp theo (*FTU, PTIT, ĐHQG HN/TP.HCM, ĐH Vinh, ĐH Cần Thơ, RMIT, Học viện Tài chính, Học viện Ngoại giao...*).
  - Bổ sung **10–12 chương trình Du học Chính phủ/Hiệp định** chính thống từ `icd.edu.vn` (*MEXT Nhật, GKS Hàn Quốc, CSC Trung Quốc, Stipendium Hungaricum, Nga, Úc AAS...*).
- **Xây dựng & Kiểm thử Suggest Engine 2 tầng (Phối hợp Tiến Trình & Khánh Ly):**
  - **Tầng 1 (Hard Filter SQL):** Loại ngay học bổng sai `target_stage` (Lớp 12 / Tân SV / SV ĐH), sai `scope`, hết hạn `closed`, hoặc không đạt yêu cầu cứng về Tỉnh/Hộ nghèo.
  - **Tầng 2 (Weighted Scoring — Thang 100 điểm):** Trường/Khu vực (`25đ`) + Điểm THPT/GPA/HSG (`25đ`) + Khối ngành (`20đ`) + Ngoại ngữ (`15đ`) + Hoàn cảnh/Quê Quảng Trị (`15đ`) + Thưởng đang mở đơn `open` (`+5đ`).
  - **Cơ chế Giải thích & Cold-start Fallback:** Tự động sinh 2–3 thẻ lý do khớp; nếu hồ sơ trả về `< 3` kết quả thì tự động nới ngưỡng điểm tham khảo và đề xuất nhóm **7 Quỹ độc lập mở toàn quốc** (cam kết không bao giờ hiện trang rỗng).
  - **Kiểm thử nghiệp vụ:** Dùng **15 Hồ sơ giả lập (Test Personas)** thực tế của học sinh lớp 12 & sinh viên Quảng Trị để hiệu chỉnh trọng số cùng **Tiến Trình**.

#### Sprint 4 (Tuần 4: 18/01 – 27/01) — Data QA Toàn diện, Testing Thực tế & Go-live
- **Mục tiêu:** Đảm bảo 100% dữ liệu hiển thị chuẩn xác trên Mobile & Desktop trước ngày Deploy chính thức (`27/01/2027`).
- **Đầu việc cụ thể (Gia Khánh & Ngọc Sĩ đồng thực hiện):**
  1. **QA hiển thị thực tế cùng Khánh Ly (UX) & Tiến Trình (Engineer):** Rà lỗi tràn chữ Card UI, hiển thị bảng `value_tiers`, nhãn phân biệt `Đang mở đơn (open)` vs `Tham khảo chu kỳ năm (annual_reference)`, và hộp cảnh báo nổi bật cho `obligation_commitment` (Nghị định 116).
  2. **Rà soát nghiệp vụ tuyển sinh:** Mời các anh/chị tư vấn viên TVTS Quảng Trị dùng thử bản Staging (2 vòng Testing ngày `18/01` & `23/01`) và sửa dứt điểm mọi sai lệch thực tế.
  3. **Link Health Check & Bàn giao vận hành:** Chạy script quét 100% `source_url` đạt HTTP 200 trước Go-live; bàn giao SOP cập nhật định kỳ **2 mùa cao điểm/năm** (**Tháng 3–5:** mùa công bố Đề án tuyển sinh mới; **Tháng 8–9:** mùa học bổng Tân sinh viên & Quỹ vượt khó).

---

### 3.3. Ma trận Phối hợp Liên Team (`Data ⇄ Engineer ⇄ UX`)

| Team phối hợp | Team Data bàn giao / cung cấp | Team Data cần nhận lại | Mốc đồng bộ |
| :--- | :--- | :--- | :---: |
| **Team Engineer** *(Lead: Tiến Trình)* | • `DATA_DICTIONARY.md` & `scholarship_schema_v1.json`<br/>• Prototype SQL `scholarships_ssms.sql` + `db_diagram.png`<br/>• File JSON/CSV 22 mẫu (Sprint 1) → 140 bản ghi (Sprint 3)<br/>• Bộ công thức Suggest 2 tầng & 15 Test Personas | • Bảng export mã `universities` & `majors` hiện tại trên `hocgi.vn`<br/>• Chuẩn API/Script Bulk Upsert lên Staging & Production<br/>• Môi trường Staging để Team Data tự QA hiển thị | **03/01** (Chốt DB)<br/>**10/01** (Import Lõi)<br/>**17/01** (Test Suggest) |
| **Team UX** *(Lead: Khánh Ly)* | • Phân tích 5 điểm khác biệt dữ liệu thực tế & 3 tầng điều kiện<br/>• Đề xuất Bộ lọc 5 nhóm & Form Suggest tối giản 5 câu (< 30 giây)<br/>• Ràng buộc độ dài chuỗi UI (`title <= 140`, `value <= 110`, `short_desc <= 240`) | • Kết quả phỏng vấn ≥ 5 người dùng về tiêu chí quan tâm nhất<br/>• Wireframe trang Danh sách, Chi tiết & Form Gợi ý để khớp trường hiển thị | **03/01** (Chốt Filter)<br/>**12/01** (Review UI)<br/>**20/01** (QA Mobile) |

---

## 4. Quản trị Rủi ro & Ngưỡng Cắt giảm An toàn (De-scope cho Team 2 Người)

| Rủi ro | Giải pháp kiểm soát thực tế |
| :--- | :--- |
| Khối lượng nhập liệu quá tải với nhân sự 2 người | Không viết crawler HTML riêng cho từng web trường; dùng **AI Multimodal Extractor** bóc tách nhanh từ PDF/Ảnh kết hợp kiểm chứng chéo 1–1 (≤ 90 giây/bản ghi theo Checklist S-V-C-A). |
| Trường chưa công bố Đề án tuyển sinh 2027 dịp đầu năm | Sử dụng số liệu chính thống năm gần nhất cho học bổng thường niên, gắn `status = "annual_reference"` kèm năm nguồn và link gốc minh bạch. |
| Thành viên vướng lịch thi, tiến độ cuối Sprint 2 chậm > 25% | Giữ cứng chất lượng **Hard Floor: 80 – 100 học bổng** (ưu tiên 100% cho cụm Huế/Đà Nẵng, 14 trường lõi và toàn bộ nhóm Quỹ độc lập/Quảng Trị; thu gọn nhóm Du học còn 5–8 chương trình tiêu biểu nhất). |
