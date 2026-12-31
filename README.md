# HocGi.vn — Module Dữ liệu Học bổng (Team Data)

Kho lưu trữ tài liệu Research, Thiết kế Cấu trúc Dữ liệu (Schema), Bộ Dữ liệu Mẫu và Công cụ Kiểm chứng của **Team Data (`[TVTS.27] DEV`)** cho dự án tính năng Học bổng trên **hocgi.vn**.

- **Team Data Lead:** Gia Khánh
- **Phối hợp:** Team Engineer (Lead: Trình) & Team User Experience / User Experiment (Lead: Khánh Ly)
- **Checklist tiến độ chung của PM:** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)

---

## 1. Cấu trúc Thư mục

```text
HocGi-TVTSQT/
├── PLAN_TEAM_DATA.md                         # Kế hoạch tổng thể & lịch trình chi tiết Sprint 1 -> Sprint 4
├── README.md                                 # Hướng dẫn sử dụng repo cho thành viên Team Data
├── docs/
│   ├── SPRINT1_RESEARCH_REPORT.md            # [Đầu ra Sprint 1] Báo cáo khảo sát thực tế >= 5 trường ĐH & phân tích khác biệt
│   ├── DATA_DICTIONARY.md                    # [Đầu ra Sprint 1] Đặc tả các trường dữ liệu & gợi ý ánh xạ Database cho Engineer
│   ├── VERIFICATION_CHECKLIST.md             # [Đầu ra Sprint 1] Checklist kiểm chứng thông tin học bổng (5 bước QA)
│   └── MEETING_03_01_PITCH.md                # Dàn ý trình bày 10 phút ngày CN (03/01) & câu hỏi chốt với Engineer, UX
├── schemas/
│   └── scholarship_schema_v1.json            # JSON Schema chuẩn hóa cấu trúc học bổng (Draft v1.0)
├── data/
│   ├── raw_notes/
│   │   └── school_research_template.md       # Phiếu ghi chép nhanh khi thành viên khảo sát 1 trường ĐH
│   └── samples/
│       ├── scholarships_sample_v1.json       # [Đầu ra Sprint 1] Bộ >= 10 bản ghi mẫu thực tế từ nguồn chính thức
│       └── scholarships_sample_v1.csv        # Bản bảng phẳng (tự động sinh ra) để đưa lên Google Sheets / gửi các team xem nhanh
└── scripts/
    └── validate_samples.py                   # Script Python chuẩn kiểm tra hợp lệ dữ liệu mẫu, thống kê & xuất CSV
```

---

## 2. Hướng dẫn Chạy Kiểm tra Dữ liệu Mẫu (Không cần cài thêm thư viện)

Yêu cầu duy nhất: Máy có cài sẵn **Python 3.9+** (sử dụng 100% thư viện chuẩn của Python để mọi thành viên đều chạy được ngay).

Mở Terminal / PowerShell tại thư mục gốc `HocGi-TVTSQT` và chạy:

```powershell
python scripts/validate_samples.py
```

Script sẽ tự động:
1. Kiểm tra toàn bộ bản ghi trong `data/samples/scholarships_sample_v1.json` (đủ trường bắt buộc, đúng `enum`, logic số tiền `min <= max`, định dạng link `https://`, không trùng `slug`).
2. Xuất bảng thống kê nhanh theo Trường, Đối tượng, Loại học bổng và Phương thức nộp.
3. Tự động cập nhật file `data/samples/scholarships_sample_v1.csv` (mã hóa UTF-8 có BOM, mở trực tiếp bằng Excel hoặc upload Google Sheets không lỗi tiếng Việt).

---

## 3. Quy trình Làm việc của Thành viên trong Sprint 1 (Tới CN 03/01)

1. **Bước 1 — Nhận trường khảo sát:** Xem phân công trong `PLAN_TEAM_DATA.md` và trên Google Sheets của PM.
2. **Bước 2 — Điền ghi chép khảo sát:** Copy mẫu `data/raw_notes/school_research_template.md` để ghi lại các loại học bổng và đặc điểm riêng của trường mình phụ trách, sau đó cập nhật vào `docs/SPRINT1_RESEARCH_REPORT.md`.
3. **Bước 3 — Bổ sung & đối chiếu bản ghi mẫu:** Mở `data/samples/scholarships_sample_v1.json`, đối chiếu/bổ sung học bổng từ nguồn chính thức theo đúng từ điển `docs/DATA_DICTIONARY.md`.
4. **Bước 4 — Kiểm chứng thông tin:** Tự kiểm tra qua script `python scripts/validate_samples.py`, sau đó nhờ 1 thành viên khác duyệt chéo theo `docs/VERIFICATION_CHECKLIST.md` trước khi đổi `review_status` sang `"verified"`.
