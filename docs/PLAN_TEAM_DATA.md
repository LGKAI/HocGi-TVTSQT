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

## 1. Lộ trình Quản trị Toàn dự án (4 Sprint — Bám sát Mốc Go-live 27/01)

> [!IMPORTANT]
> **Nguyên tắc thực thi cho Team 2 thành viên (`Gia Khánh` & `Ngọc Sĩ`):** Tập trung chuẩn hóa cấu trúc và quy trình kiểm chứng ngay từ **Sprint 1**, sau đó mở rộng dữ liệu theo từng đợt gọn gàng bám sát đúng các mốc của Ban Dev (**Deploy thử nghiệm `09/01`** → **Testing nội bộ ban `18/01`** → **Testing chương trình `23/01`** → **Deploy chính thức `27/01`**). Ưu tiên tuyệt đối **chất lượng & độ chính xác nguồn** thay vì chạy theo số lượng dàn trải.

```mermaid
flowchart LR
    S1["Sprint 1 (Tới 03/01): Khảo sát 14 ĐH + 7 Quỹ, Schema & 22 mẫu"] --> M1["03/01: Chốt DB & UX"]
    M1 --> S2["Sprint 2 (04–10/01): Core 45–60 HB cho bản thử nghiệm 09/01"]
    S2 --> S3["Sprint 3 (11–17/01): Mở rộng 75–95 HB & Logic Gợi ý"]
    S3 --> S4["Sprint 4 (18–27/01): Testing 2 vòng & Go-live 27/01"]
```

---

## 2. Kế hoạch Chi tiết Sprint 1 (Tới Chủ Nhật 03/01/2027)

### 2.1. Đối chiếu Yêu cầu PM & Đầu ra Cam kết của Team Data

| Yêu cầu của PM cho Team Data | Kết quả thực hiện của Gia Khánh & Ngọc Sĩ | Sản phẩm bàn giao | Trạng thái |
| :--- | :--- | :--- | :---: |
| Research học bổng từ **≥ 5 trường**, phân tích dạng dữ liệu & điểm khác nhau | Khảo sát **14 trường ĐH** (3 miền × 4 khối ngành + 2 tư thục) + **7 Quỹ tổ chức độc lập** + **Du học MEXT** | [SPRINT1_RESEARCH_REPORT.md](SPRINT1_RESEARCH_REPORT.md) | Hoàn thành |
| Đề xuất **cấu trúc dữ liệu & các trường thông tin** thống nhất với Engineer | Thiết kế **Data Schema v1.2** (45 trường / 5 nhóm) & **ERD 9 bảng đồng bộ sát sơ đồ gốc của PM** (`Universities`, `Majors`, `Scholarships`, `ScholarshipUniversities`, `ScholarshipMajors`, `ScholarshipReports`, `ScholarshipRounds` + 2 bảng mở rộng Suggest), Prototype SQL chạy thật (`SCHOLARSHIPS` trên SSMS 20) | [DATA_DICTIONARY.md](DATA_DICTIONARY.md), [scholarship_schema_v1.json](../schemas/scholarship_schema_v1.json), [scholarships_ssms.sql](../database/scholarships_ssms.sql) & [db_diagram.png](../database/db_diagram.png) | Hoàn thành 100% |
| Chuẩn bị **≥ 10 bản ghi mẫu từ nguồn chính thức** cho Engineer thiết kế DB | **22/22 bản ghi mẫu chính thống đã kiểm chứng chéo (`100% verified`, `0 lỗi`)** (14 ĐH + 7 Quỹ độc lập + 1 Du học) | [scholarships_sample_v1.json](../data/samples/scholarships_sample_v1.json) & bản `.csv` | Hoàn thành 100% |
| Đầu ra **Checklist kiểm chứng thông tin** & trình bày **10 phút ngày CN 03/01** | Checklist 2 cổng (**Auto-Gate + S-V-C-A 4 mắt**), kịch bản thuyết trình & Bộ slide 15 trang (ảnh 14 ĐH + ảnh `db_diagram` 9 bảng khớp PM) | [VERIFICATION_CHECKLIST.md](VERIFICATION_CHECKLIST.md), [PRESENTATION_SPRINT1.md](PRESENTATION_SPRINT1.md) & [SLIDE_SPRINT1.pdf](SLIDE_SPRINT1.pdf) | Hoàn thành 100% |
| Cập nhật người phụ trách, deadline & kết quả lên Google Sheets của PM | Phân công chi tiết Lô A (11 mẫu) & Lô B (11 mẫu) giữa **Gia Khánh** & **Ngọc Sĩ** khớp Giai đoạn 2 | [Google Sheets Checklist](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit) | Hoàn thành 100% |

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
| **3** | Thiết kế Data Schema v1.2 (45 trường / 5 nhóm) & ERD 9 bảng đồng bộ sơ đồ gốc của PM + mở rộng Suggest, Prototype SQL (`SCHOLARSHIPS` trên SSMS 20) & script `validate_samples.py` | **Gia Khánh** | **Ngọc Sĩ** | 02/01/2027 | `docs/DATA_DICTIONARY.md`, `schemas/scholarship_schema_v1.json`, `database/scholarships_ssms.sql`, `scripts/validate_samples.py` |
| **4** | Xây dựng Checklist kiểm chứng 2 cổng (Auto-Gate & S-V-C-A) và hoàn tất kiểm duyệt chéo 4 mắt toàn bộ **22/22 bản ghi mẫu (`100% verified`, `0 lỗi`)** | **Ngọc Sĩ** & **Gia Khánh** | Đối soát 1–1 | 02/01/2027 | `docs/VERIFICATION_CHECKLIST.md` & `data/samples/scholarships_sample_v1.csv` |
| **5** | Hoàn thiện Slide báo cáo 15 trang (ảnh 14 ĐH + `db_diagram.png` 9 bảng khớp PM) & kịch bản thuyết trình 10 phút, gửi trước cho **Tiến Trình** & **Khánh Ly** | **Gia Khánh** & **Ngọc Sĩ** | Cả team | 03/01/2027 | `docs/SLIDE_SPRINT1.pdf` & `docs/PRESENTATION_SPRINT1.md` |

---

## 3. Kế hoạch Chi tiết Sprint 2 – 3 – 4 (Khả thi & Bám sát Tiến độ Chung Ban Dev)

### 3.1. Bảng Tổng quan Lộ trình & Mục tiêu Thực tế (Team 2 Thành viên)

| Giai đoạn | Thời gian | Mục tiêu dữ liệu (KPI) | Trọng tâm thực thi của Team Data | Khớp mốc chung Ban Dev |
| :--- | :---: | :---: | :--- | :--- |
| **Sprint 2: Dữ liệu Lõi & Import Staging** | 04/01 – 10/01 | **45 – 60 HB** sạch (`100% Verified`) | Chốt mapping `UniversityId` & `MajorId` trên Schema v1.2, dựng Google Sheets chuẩn Enum, phủ sâu 14 ĐH + 7 Quỹ độc lập + Quỹ Quảng Trị | **09/01:** Deploy bản thử nghiệm có dữ liệu thật để Team FE/BE & UX kiểm tra |
| **Sprint 3: Mở rộng & Logic Gợi ý** | 11/01 – 17/01 | **75 – 95 HB** sạch (`100% Verified`) | Bổ sung 6–8 trường ĐH quan tâm cao + 5–6 HB Du học tiêu biểu; phối hợp tinh chỉnh công thức Gợi ý 2 tầng | **14/01:** Hoàn thiện bản thử nghiệm & sẵn sàng cho Testing nội bộ ban |
| **Sprint 4: Testing 2 Vòng & Go-live** | 18/01 – 27/01 | **100% đạt QA**, **0 link chết** | QA hiển thị Mobile/Desktop, rà soát nghiệp vụ với tư vấn viên TVTS Quảng Trị, sửa lỗi sau test & bàn giao SOP | **18/01:** Test nội bộ ban<br/>**23/01:** Test chương trình<br/>**27/01:** Deploy chính thức |

---

### 3.2. Chi tiết Công việc Từng Sprint & Phân vai (`Gia Khánh` & `Ngọc Sĩ`)

#### Sprint 2 (04/01 – 10/01) — Khóa Schema, Chuẩn hóa Bảng Nhập & Phủ Dữ liệu Lõi (45 – 60 HB)
- **Mục tiêu:** Cung cấp nhanh bộ dữ liệu cốt lõi sạch, đủ đại diện cho **bản Deploy thử nghiệm ngày `09/01`** mà không sa đà xây công cụ phức tạp gây chậm tiến độ.
- **Gia Khánh (Kỹ thuật dữ liệu & Cụm nguồn A):**
  1. **Ngày 04/01:** Làm việc với **Tiến Trình (Engineer)** nhận bảng `Universities` & `Majors` hiện có trên `hocgi.vn`, khóa cuối Schema v1.2 (9 bảng đồng bộ sơ đồ PM) và định dạng JSON/SQL import chuẩn.
  2. **Ngày 05/01:** Nâng cấp `validate_samples.py` để chuyển trực tiếp bảng Google Sheets (`.csv`) → `.json` chuẩn, kèm kiểm tra tự động HTTP 200 và phát hiện trùng `id`/tên học bổng.
  3. **Ngày 06–09/01:** Thu thập đủ **25–30 HB** thuộc cụm Kỹ thuật (`HUST, DUT, HCMUT`), Tư thục (`FPT, VinUni`), trọn bộ **7 Quỹ độc lập** và **Quỹ khuyến học tỉnh Quảng Trị** (dùng prompt AI hỗ trợ trích xuất nhanh PDF/thông báo, kiểm chứng thủ công).
- **Ngọc Sĩ (Vận hành bảng nhập & Cụm nguồn B):**
  1. **Ngày 04–05/01:** Thiết lập file **Google Sheets Nhập liệu Chuẩn** (khóa sẵn Data Validation cho toàn bộ danh mục Enum, cột link nguồn và cột review chéo) cùng danh sách nguồn theo dõi `seed_sources.csv`.
  2. **Ngày 06–09/01:** Thu thập đủ **20–30 HB** thuộc cụm Kinh tế (`NEU, HCE, UEH`), Sư phạm (`HNUE, DHS, HCMUE`) và Y Dược (`HMU, Hue-UMP, UMP`) — ưu tiên phủ sâu các trường thành viên **Đại học Huế & Đại học Đà Nẵng**.
  3. **Ngày 09–10/01:** Hai thành viên hoàn tất **duyệt chéo 4 mắt (Gate 2 S-V-C-A)** toàn bộ 45–60 bản ghi và xuất file bàn giao cho **Tiến Trình** đẩy lên bản thử nghiệm.

#### Sprint 3 (11/01 – 17/01) — Mở rộng Có Chọn lọc (75 – 95 HB) & Tinh chỉnh Gợi ý Học bổng
- **Mục tiêu:** Tăng độ phủ cho các trường học sinh Quảng Trị đăng ký nhiều nhất và hoàn thiện trải nghiệm **Gợi ý học bổng (Suggest)** trước ngày Testing nội bộ ban (`18/01`).
- **Mở rộng dữ liệu (Chia đôi 50/50 giữa Gia Khánh & Ngọc Sĩ — thêm ~30–35 HB):**
  - Bổ sung **6–8 trường ĐH trọng điểm tiếp theo** (cụm trường thành viên **ĐH Huế / ĐH Đà Nẵng** còn lại + *FTU, PTIT, ĐHQG HN/TP.HCM, ĐH Vinh*).
  - Bổ sung **5–6 chương trình Du học Chính phủ tiêu biểu** từ `icd.edu.vn` (*MEXT Nhật Bản, GKS Hàn Quốc, CSC Trung Quốc, Stipendium Hungaricum, Úc AAS*).
- **Hoàn thiện Logic Gợi ý 2 Tầng cùng Tiến Trình & Khánh Ly:**
  - **Tầng 1 (Lọc cứng):** Loại học bổng sai giai đoạn (`Lớp 12 / Tân SV / SV ĐH`), sai phạm vi, đã đóng đơn (`closed`) hoặc không đạt điều kiện bắt buộc về hộ nghèo/tỉnh thành.
  - **Tầng 2 (Chấm điểm trọng số — Thang 100 điểm):** Trường/Khu vực (`25đ`) + Điểm THPT/GPA/HSG (`25đ`) + Khối ngành (`20đ`) + Ngoại ngữ (`15đ`) + Hoàn cảnh/Quê Quảng Trị (`15đ`), ưu tiên thêm `+5đ` cho học bổng đang mở đơn (`open`).
  - **Chống trang rỗng (Cold-start Fallback):** Khi hồ sơ trả về `< 3` kết quả, tự động gợi ý thêm nhóm **7 Quỹ độc lập mở toàn quốc** kèm lý do phù hợp.
  - **Kiểm thử nghiệp vụ:** Dùng **10 hồ sơ giả lập thực tế** (HS lớp 12 Quảng Trị điểm khá/giỏi, hoàn cảnh khó khăn, thi Sư phạm/Kỹ thuật/Y Dược, SV năm 2...) để test và tinh chỉnh trọng số cùng **Tiến Trình**.

#### Sprint 4 (18/01 – 27/01) — Testing 2 Vòng, Sửa lỗi & Go-live Chính thức
- **Vòng 1 — Testing nội bộ Ban Dev (`18/01 – 20/01`):**
  - **Gia Khánh & Ngọc Sĩ** phối hợp **Khánh Ly (UX)** và **Tiến Trình (Engineer)** kiểm tra hiển thị thực tế toàn bộ 75–95 học bổng trên Mobile & Desktop: rà lỗi tràn chữ, hiển thị bảng nhiều bậc thưởng (`value_tiers`), nhãn phân biệt `Đang mở đơn` vs `Tham khảo chu kỳ năm` và cảnh báo cam kết **Nghị định 116**.
- **Vòng 2 — Testing nội bộ Chương trình TVTS (`23/01 – 26/01`):**
  - Mời các anh/chị tư vấn viên TVTS Quảng Trị dùng thử bản Staging, rà soát độ chính xác nghiệp vụ tuyển sinh và xử lý toàn bộ phản hồi trước ngày `26/01`.
- **Chốt Deploy & Bàn giao Vận hành (`27/01`):**
  - Chạy quét 100% đường dẫn `source_url` và `apply_url` đạt HTTP 200 trước khi Deploy chính thức trên `hocgi.vn`.
  - Bàn giao hướng dẫn cập nhật dữ liệu định kỳ **2 đợt cao điểm/năm**: **Tháng 4–5** (khi các trường công bố Đề án tuyển sinh mới) và **Tháng 8–9** (mùa học bổng Tân sinh viên & Quỹ vượt khó).

---

### 3.3. Ma trận Phối hợp Liên Team (`Data ⇄ Engineer ⇄ UX`)

| Team phối hợp | Team Data bàn giao / cung cấp | Team Data cần nhận lại | Mốc đồng bộ |
| :--- | :--- | :--- | :---: |
| **Team Engineer** *(Lead: Tiến Trình)* | • `DATA_DICTIONARY.md` (v1.2 — 9 bảng khớp PM) & `scholarship_schema_v1.json`<br/>• Prototype SQL `scholarships_ssms.sql` + `db_diagram.png` (9 bảng)<br/>• Bộ dữ liệu sạch: `22` mẫu (`03/01`) → `45–60` HB (`09/01`) → `75–95` HB (`17/01`)<br/>• Công thức Gợi ý 2 tầng & 10 hồ sơ test | • Bảng `Universities` & `Majors` (kèm `Id`) hiện có trên `hocgi.vn`<br/>• Giao thức import/upsert JSON vào Staging DB & luồng xử lý `ScholarshipReports` / `ScholarshipRounds`<br/>• Link môi trường Staging để rà QA hiển thị | **03/01** (Chốt DB)<br/>**09/01** (Staging)<br/>**18/01** (Testing) |
| **Team UX** *(Lead: Khánh Ly)* | • Phân tích 7 điểm khác biệt thực tế & 3 tầng điều kiện<br/>• Đề xuất Bộ lọc 5 nhóm, Form Gợi ý 5 câu & 3 trường tùy chọn trang chi tiết (`DetailedDescription`, `ApplicationSteps`, `ApplyUrl`)<br/>• Giới hạn độ dài text UI (`name <= 140`, `value_text <= 110`, `short_desc <= 240`) | • Kết quả phỏng vấn người dùng về bộ lọc ưu tiên nhất<br/>• Bản thiết kế UI trang Danh sách, Chi tiết (kèm nút Báo lỗi `ScholarshipReports`) & Form Gợi ý | **03/01** (Chốt Filter)<br/>**12/01** (Review UI)<br/>**18/01** (QA Mobile) |

---

## 4. Quản trị Rủi ro & Ngưỡng An toàn (De-scope cho Team 2 Người)

| Rủi ro | Giải pháp kiểm soát thực tế |
| :--- | :--- |
| Khối lượng nhập liệu dồn gấp vào kỳ thi học kỳ của sinh viên | Dùng mẫu Google Sheets khóa sẵn Enum + AI hỗ trợ trích xuất nhanh văn bản PDF theo prompt chuẩn (không mất thời gian viết crawler riêng cho từng trường) và kiểm duyệt chéo 1–1 (`<= 90 giây/bản ghi`). |
| Trường chưa công bố Đề án tuyển sinh năm mới dịp tháng 1 | Sử dụng số liệu chính thống năm gần nhất cho học bổng thường niên, gắn cờ `status = "annual_reference"` kèm năm văn bản và link gốc minh bạch; cập nhật lại đồng loạt vào đợt tháng 4–5. |
| Tiến độ Sprint 2–3 bị ảnh hưởng bởi lịch cá nhân (> 25%) | Kích hoạt **Ngưỡng sàn cứng: 60 – 70 học bổng cốt lõi chất lượng cao** (phủ trọn 100% cụm ĐH Huế/Đà Nẵng, 14 trường trọng điểm & 7 Quỹ độc lập; giữ 3–5 học bổng Du học tiêu biểu nhất). |
