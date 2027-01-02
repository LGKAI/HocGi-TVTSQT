# HocGi.vn — Module Dữ liệu Học bổng (Team Data)

Kho lưu trữ kết quả khảo sát nguồn học bổng, thiết kế cấu trúc dữ liệu (Schema & CSDL), bộ dữ liệu mẫu chính thống và quy trình kiểm chứng của **Team Data (`[TVTS.27] DEV`)** cho tính năng Học bổng trên **hocgi.vn**.

- **Nhân sự Team Data (2 thành viên):** **Gia Khánh** (Lead) & **Ngọc Sĩ**
- **Phối hợp Ban Dev:** Team Engineer (Lead: **Tiến Trình**) & Team UX / User Experiment (Lead: **Khánh Ly**)
- **Website sản phẩm:** [hocgi.vn](https://hocgi.vn/)
- **Checklist tiến độ chung (PM):** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)

---

## 1. Cấu trúc Thư mục

```text
HocGi-TVTSQT/
├── README.md                                 # Tổng quan kho lưu trữ & hướng dẫn chạy nhanh
├── docs/
│   ├── PLAN_TEAM_DATA.md                     # Kế hoạch toàn trình Sprint 1 -> Sprint 4 cho Team 2 người
│   ├── SPRINT1_RESEARCH_REPORT.md            # Báo cáo khảo sát 14 trường ĐH + 7 Quỹ độc lập + Du học MEXT
│   ├── DATA_DICTIONARY.md                    # Đặc tả Data Schema v1.2 (45 trường / 5 nhóm) & ERD 9 bảng khớp PM
│   ├── VERIFICATION_CHECKLIST.md             # Quy trình kiểm chứng thông tin 2 cổng (Auto-Gate & S-V-C-A)
│   ├── PRESENTATION_SPRINT1.md               # Kịch bản thuyết trình chi tiết từng trang cho bộ 15 slide
│   └── SLIDE_SPRINT1.pdf                     # Bộ slide báo cáo Sprint 1 (15 trang, xuất từ Canva)
├── schemas/
│   └── scholarship_schema_v1.json            # JSON Schema chuẩn hóa cấu trúc học bổng (v1.2 - 45 trường khớp PM)
├── database/
│   ├── scholarships_ssms.sql                 # Prototype T-SQL (SSMS 20): CSDL SCHOLARSHIPS 9 bảng khớp PM & 22 mẫu
│   └── db_diagram.png                        # Ảnh chụp Lược đồ Quan hệ thực tế 9 bảng từ SSMS 20
├── data/
│   ├── raw_notes/
│   │   └── school_research_template.md       # Phiếu ghi chép khảo sát dùng chung cho Trường ĐH & Quỹ độc lập
│   └── samples/
│       ├── scholarships_sample_v1.json       # Bộ 22/22 bản ghi mẫu chính thống đã kiểm chứng (100% verified)
│       └── scholarships_sample_v1.csv        # Bảng phẳng UTF-8 tự động đồng bộ để mở Excel / Google Sheets
└── scripts/
    └── validate_samples.py                   # Script Python kiểm tra hợp lệ dữ liệu, thống kê & xuất CSV
```

---

## 2. Chạy Kiểm tra Tự động (Gate 1) & Prototype CSDL (SSMS 20)

### Kiểm tra bộ dữ liệu mẫu (Python 3.9+, không cần thư viện ngoài)

```powershell
python scripts/validate_samples.py
```

Script tự động kiểm tra toàn bộ **22 bản ghi mẫu** theo `schemas/scholarship_schema_v1.json` (Data Schema v1.2 — 45 trường / 5 nhóm), in bảng thống kê độ phủ theo Khu vực / Khối ngành / Phạm vi / Đối tượng và đồng bộ ra `data/samples/scholarships_sample_v1.csv`.

### Khởi tạo Prototype CSDL `SCHOLARSHIPS` trên SSMS 20

Mở file `database/scholarships_ssms.sql` trong **SSMS 20** và nhấn `F5` để tạo tự động CSDL **`SCHOLARSHIPS`**, **9 bảng chuẩn hóa đồng bộ sát sơ đồ gốc của PM** (`Universities`, `Majors`, `Scholarships`, `ScholarshipUniversities`, `ScholarshipMajors`, `ScholarshipReports`, `ScholarshipRounds`, `ScholarshipValueTiers`, `ScholarshipEligibility` kèm comment tiếng Việt từng thuộc tính), nạp sẵn **14 trường ĐH, 13 ngành học & 22 bản ghi mẫu Verified** và xuất trực tiếp **Database Diagram** đối chiếu cùng Team Engineer (**Tiến Trình**).

---

## 3. Quy trình Phối hợp Đối xứng 1–1 (`Gia Khánh ⇄ Ngọc Sĩ`)

1. **Chia đôi nguồn khảo sát 50/50** theo phân công trong `docs/PLAN_TEAM_DATA.md`:
   - **Lô A (Gia Khánh thu thập • Ngọc Sĩ duyệt chéo — 11 bản ghi):** Khối Kỹ thuật (`HUST, DUT, HCMUT`) + 2 Trường Tư thục (`ĐH FPT, VinUni`) + 5 Quỹ độc lập (`VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường`) + Du học (`MEXT Nhật Bản`).
   - **Lô B (Ngọc Sĩ thu thập • Gia Khánh duyệt chéo — 11 bản ghi):** Khối Kinh tế (`NEU, HCE, UEH`) + Khối Sư phạm (`HNUE, DHS, HCMUE`) + Khối Y Dược (`HMU, Hue-UMP, UMP`) + 2 Quỹ độc lập (`Nâng bước thủ khoa, Lawrence S. Ting`).
2. **Ghi chép nguồn chính thống** theo `data/raw_notes/school_research_template.md` và tổng hợp vào `docs/SPRINT1_RESEARCH_REPORT.md`.
3. **Chuẩn hóa dữ liệu mẫu** vào `data/samples/scholarships_sample_v1.json` khớp từ điển `docs/DATA_DICTIONARY.md`.
4. **Kiểm chứng chéo 2 cổng** theo `docs/VERIFICATION_CHECKLIST.md`: Chạy `python scripts/validate_samples.py` (`0 lỗi`), ghi nhật ký kiểm duyệt vào Google Sheets nội bộ, sau đó **Gia Khánh duyệt Lô B** và **Ngọc Sĩ duyệt Lô A** trước khi chốt `Verification = "verified"`.
