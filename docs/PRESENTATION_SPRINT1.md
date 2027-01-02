# KỊCH BẢN THUYẾT TRÌNH BÁO CÁO SPRINT 1 — TEAM DATA (10 PHÚT)

- **Người trình bày:** **Gia Khánh** (Lead Team Data) & **Ngọc Sĩ** (Thành viên)
- **Đối tượng nghe:** Anh PM, **Tiến Trình** (Lead Team Engineer), **Khánh Ly** (Lead Team UX) và Ban Dev `[TVTS.27]`
- **Thời gian báo cáo:** Chủ Nhật, `03/01/2027` — Tổng thời lượng mục tiêu: **10 phút** *(~30–50 giây/slide, chừa thời gian trao đổi & chốt hướng chung)*
- **Tài liệu trình chiếu:** `docs/SLIDE_SPRINT1.pdf` (15 trang) & Prototype SSMS 20 (`database/scholarships_ssms.sql`)

> [!TIP]
> **Mẹo trình bày để thật tự nhiên & thuyết phục:** Không đọc nguyên văn chữ trên slide. Hãy coi slide là khung từ khóa để người nghe nhìn theo, còn lời nói của bạn tập trung giải thích **"tại sao Team Data lại làm như vậy"** và **"cần chốt gì với Team Engineer & Team UX sau buổi họp"**.

---

## PHẦN 1: KHẢO SÁT THỰC TẾ NGUỒN HỌC BỔNG (SLIDE 1 – 4 | ~2 PHÚT 30 GIÂY)

### Slide 1 — Trang bìa *(20 giây)*
- **Mục tiêu:** Mở đầu gọn gàng, giới thiệu team và 4 phần chính sẽ trình bày.
- **Lời thoại gợi ý:**
  > "Chào anh PM và mọi người trong Ban Dev. Em là Gia Khánh, cùng với Ngọc Sĩ đại diện cho **Team Data**. Hôm nay bọn em xin trình bày kết quả Sprint 1 của module Dữ liệu Học bổng cho **hocgi.vn** trong khoảng 10 phút, gồm 4 nội dung chính: (1) Kết quả khảo sát nguồn học bổng thực tế, (2) Đề xuất cấu trúc dữ liệu và lược đồ CSDL chạy thử trên SSMS 20, (3) Bộ 22 bản ghi mẫu kèm quy trình kiểm chứng 2 cổng, và (4) Kế hoạch Sprint 2–3–4 phối hợp với Team Engineer và Team UX."

### Slide 2 — Phạm vi Khảo sát: 14 Trường Đại học Tiêu biểu *(40 giây)*
- **Mục tiêu:** Giải thích cách chọn mẫu khoa học, không chọn ngẫu nhiên 5 trường mà bao phủ đủ địa lý + khối ngành + loại hình.
- **Lời thoại gợi ý:**
  > "Để cấu trúc dữ liệu sau này không bị sót trường hợp thực tế, thay vì chỉ khảo sát vài trường đơn lẻ, bọn em chọn đại diện **14 trường Đại học**: gồm **12 trường công lập** trải đều 3 khu vực Hà Nội, Huế – Đà Nẵng và TP.HCM — mỗi khu vực đều có đủ 4 khối ngành Kỹ thuật, Kinh tế, Sư phạm và Y Dược — cộng thêm **2 trường tư thục tiêu biểu là VinUni và ĐH FPT**. Đặc biệt cụm Huế – Đà Nẵng được chọn kỹ vì đây là khu vực học sinh Quảng Trị đăng ký đông nhất."

### Slide 3 — Thực tế Học bổng tại 3 Khu vực Trọng điểm *(45 giây)*
- **Mục tiêu:** Cho mọi người thấy nhanh bức tranh thực tế đa dạng giữa các nhóm trường.
- **Lời thoại gợi ý:**
  > "Đi vào thực tế từng khu vực thì chính sách học bổng rất phong phú. Ở **Hà Nội**, HUST có quỹ Trần Đại Nghĩa hỗ trợ 50–100% học phí cho sinh viên khó khăn, NEU xét khuyến khích học tập chặt theo tín chỉ và điểm thi lần đầu, còn VinUni có gói Merit 50–100% toàn khóa. Ở **Huế – Đà Nẵng**, DUT thưởng trực tiếp 10–40 triệu cho tân sinh viên giỏi, HCE miễn học phí kỳ 1 theo điểm thi THPT không tính điểm cộng. Còn **TP.HCM**, UEH có 3 bậc học bổng lên tới 150% học phí kỳ đầu, ĐH FPT có học bổng Nguyễn Văn Đạo trải từ 10 đến 100% toàn khóa. Riêng khối Sư phạm ở cả 3 miền đều có Nghị định 116 hỗ trợ 100% học phí và 3,63 triệu sinh hoạt phí mỗi tháng."

### Slide 4 — Học bổng Ngoài trường & Đặc thù Dữ liệu Thực tế *(45 giây)*
- **Mục tiêu:** Tạo cầu nối logic cực chặt từ phần khảo sát sang phần thiết kế Schema & Database.
- **Lời thoại gợi ý:**
  > "Ngoài nguồn từ các trường Đại học, bọn em mở rộng khảo sát thêm **7 quỹ học bổng độc lập lớn** như VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting và 1 chương trình du học đối chứng là **MEXT Nhật Bản** — vì các quỹ này rất sát nhu cầu tân sinh viên Quảng Trị.
  > Tổng hợp từ toàn bộ nguồn trên, bọn em rút ra **4 điểm khác biệt lớn ảnh hưởng trực tiếp tới thiết kế CSDL**:
  > Thứ nhất, **giá trị và kỳ hạn** rất khác nhau — cùng là 100% học phí nhưng có nơi chỉ miễn 1 học kỳ, có nơi miễn toàn khóa 4–6 năm, có quỹ tính bằng USD/JPY kèm gói Mentoring.
  > Thứ hai, **quan hệ trường – học bổng không phải 1–1 cố định**, vì 7 quỹ độc lập áp dụng cho sinh viên nhiều trường hoặc toàn quốc.
  > Thứ ba, **điều kiện gồm 3 tầng tách biệt**: điều kiện đầu vào, điều kiện giữ GPA từng năm, và đặc biệt là **cam kết phục vụ / bồi hoàn sau tốt nghiệp** với Nghị định 116 Sư phạm.
  > Thứ tư, **cách nộp hồ sơ** chia rõ loại xét tự động khi nhập học và loại học sinh lớp 12 phải tự nộp bài luận, phỏng vấn sớm."

---

## PHẦN 2: CẤU TRÚC DỮ LIỆU, LƯỢC ĐỒ CSDL & PROTOTYPE SQL (SLIDE 5 – 7 | ~2 PHÚT 30 GIÂY)

### Slide 5 — Cấu trúc Dữ liệu: Data Schema v1.2 (45 Trường — Đồng bộ PM) *(50 giây)*
- **Mục tiêu:** Trình bày 5 nhóm trường thông tin đã tinh gọn khớp tên cột của anh PM và bổ sung các cấu trúc biến thiên phục vụ Gợi ý.
- **Lời thoại gợi ý:**
  > "Từ 4 đặc thù thực tế kết hợp đối chiếu trực tiếp sơ đồ thiết kế gốc của anh PM trên `hocgi.vn`, bọn em đề xuất **Data Schema v1.2 gồm 45 trường chia 5 nhóm**: Định danh & phạm vi trường, Đối tượng & ngành học, Giá trị & quyền lợi, Điều kiện & hướng dẫn nộp hồ sơ, và Hiển thị & xác minh nguồn. Bọn em đã tinh gọn bỏ `slug`, chuyển nhật ký QA nội bộ (ai thu thập, ai duyệt) sang Google Sheets và giữ gọn cột `verification` đúng như sơ đồ anh PM, đồng thời thêm **3 trường tùy chọn cho phép NULL** (`detailed_description`, `application_steps`, `apply_url`) cho trang chi tiết.
  > Bên phải là ví dụ cấu trúc dữ liệu dạng JSON cho hai phần biến thiên nhất: mảng `value_tiers` lưu nhiều bậc thưởng và `eligibility_criteria` lưu ngưỡng điểm THPT, cờ không cộng điểm ưu tiên, GPA, IELTS để Team Engineer viết bộ lọc và gợi ý chính xác."

### Slide 6 — Lược đồ CSDL `SCHOLARSHIPS` Thực nghiệm trên SSMS 20 (9 Bảng) *(50 giây)*
- **Mục tiêu:** Tạo điểm nhấn kỹ thuật ấn tượng nhất trong bài thuyết trình: cho thấy Team Data đã chủ động khớp 100% khung Database sẵn có của anh PM trên `hocgi.vn`.
- **Điểm nhấn thao tác:** Chỉ tay vào ảnh lược đồ `db_diagram.png` 9 bảng trên slide (nếu Tiến Trình hoặc anh PM hỏi sâu, mở nhanh SSMS 20 chạy 1 trong 4 câu `SELECT` demo).
- **Lời thoại gợi ý:**
  > "Để anh PM và Tiến Trình thấy thiết kế này khớp trực tiếp vào hệ thống `hocgi.vn` hiện tại như thế nào, bọn em đã dựng bản mẫu CSDL **`SCHOLARSHIPS`** gồm **9 bảng** trên **SSMS 20** và nạp thử đủ 14 trường, 13 ngành và 22 học bổng mẫu.
  > Như hình lược đồ bên trái, thiết kế giữ trọn khung gốc của anh PM: **2 bảng có sẵn** là `Universities` và `Majors`, **4 bảng lõi** là `Scholarships` (đặt 12 cột chuẩn PM lên đầu kèm `Verification`), `ScholarshipUniversities`, `ScholarshipMajors`, `ScholarshipReports` (người dùng báo lỗi) và bảng mở rộng **nhiều đợt nộp** `ScholarshipRounds` (dùng cho VinUni, FPT).
  > Trên nền khung đó, bọn em mở rộng thêm đúng **2 bảng phục vụ lọc và gợi ý** là `ScholarshipValueTiers` (1–N) và `ScholarshipEligibility` (1–1) — khi lên triển khai thật, Trình có thể giữ 2 bảng này hoặc gộp thành cột `JSONB` nếu dùng PostgreSQL."

### Slide 7 — Kiến trúc Quan hệ N–N, Indexing & Prototype SQL *(50 giây)*
- **Mục tiêu:** Giải thích ngắn gọn 3 quyết định kỹ thuật để thống nhất với Tiến Trình.
- **Lời thoại gợi ý:**
  > "Slide này tóm tắt 3 điểm kỹ thuật cốt lõi bọn em muốn thống nhất với Team Engineer:
  > Một là, dùng cặp bảng nối N–N (`ScholarshipUniversities` và `ScholarshipMajors`) kết hợp cờ `UniversityScope` và `MajorScope` đúng chuẩn thiết kế của anh PM để xử lý mượt cả học bổng từng trường, ngành hẹp (Sư phạm NĐ 116, Y đặc thù), 7 quỹ toàn quốc lẫn du học MEXT.
  > Hai là, đề xuất sẵn 4 nhóm **Index** trên phạm vi trường/ngành, khu vực, trạng thái, khoảng giá trị VNĐ và `CloseDate` để bộ lọc tải nhanh.
  > Ba là, toàn bộ script `scholarships_ssms.sql` đều đã chú thích tiếng Việt từng thuộc tính và có sẵn 4 truy vấn kiểm thử (kể cả `ScholarshipRounds`, `ScholarshipReports` và fallback `ApplyUrl -> SourceUrl`), đã đẩy sẵn lên GitHub để Tiến Trình xem lại ngay."

---

## PHẦN 3: BỘ 22 BẢN GHI MẪU & QUY TRÌNH KIỂM CHỨNG 2 CỔNG (SLIDE 8 – 11 | ~2 PHÚT 30 GIÂY)

### Slide 8 — Tổng quan Bộ 22 Bản ghi Mẫu Chính thống *(35 giây)*
- **Mục tiêu:** Chứng minh độ phủ cân đối và chất lượng sạch của bộ dữ liệu mẫu.
- **Lời thoại gợi ý:**
  > "Về bộ dữ liệu mẫu bàn giao cho Team Engineer, bọn em đã chuẩn hóa hoàn chỉnh **22 bản ghi chính thống** gồm **14 trường Đại học**, **7 quỹ độc lập** và **1 học bổng du học MEXT**. Cả 22 bản ghi đều đã qua kiểm chứng chéo và đạt **0 lỗi**. Về độ phủ đối tượng, bộ mẫu bao quát đồng đều cả học sinh lớp 12 (14 mẫu), tân sinh viên (19 mẫu) và sinh viên đại học (13 mẫu), trong đó có 17 mẫu ghi rõ điều kiện duy trì, 3 mẫu có cảnh báo cam kết Nghị định 116 và 13 mẫu thuộc nhóm tự nộp đơn đã điền sẵn mô tả sâu kèm hướng dẫn apply từng bước."

### Slide 9 — Danh mục Chi tiết 22 Học bổng Mẫu (JSON & CSV) *(35 giây)*
- **Mục tiêu:** Điểm danh rõ từng trường, từng quỹ để mọi người thấy dữ liệu thật, không phải dữ liệu giả lập.
- **Lời thoại gợi ý:**
  > "Đây là danh sách đầy đủ 22 học bổng mẫu bọn em đã xuất sẵn ở cả hai định dạng **JSON** (cho Engineer nạp thử vào DB/API) và **CSV** (mở thẳng bằng Excel hoặc Google Sheets để UX và tư vấn viên đọc nhanh). Toàn bộ đường dẫn nguồn đều trỏ tới cổng chính thức của trường, quỹ hoặc thông báo tuyển sinh đang hoạt động bình thường."

### Slide 10 — Quy trình Kiểm chứng Thông tin 2 Cổng *(40 giây)*
- **Mục tiêu:** Giải thích cách team chỉ có 2 người vẫn giữ được độ chính xác dữ liệu cao và tốc độ nhanh.
- **Lời thoại gợi ý:**
  > "Vì thông tin học bổng liên quan trực tiếp đến định hướng của học sinh lớp 12 nên sai số liệu là rất nguy hiểm. Với quy mô 2 thành viên, bọn em thiết kế **quy trình kiểm chứng 2 cổng**:
  > Đầu tiên, chỉ thu thập từ **nguồn Cấp 1 đến Cấp 3** (văn bản pháp quy, Đề án tuyển sinh PDF, website trường/quỹ, fanpage chính thức) — cấm tuyệt đối nguồn blog trôi nổi.
  > **Cổng 1** chạy tự động bằng script Python `validate_samples.py` để máy bắt 100% lỗi cấu trúc trên đủ 45 trường, kiểm tra tính nhất quán `university_scope` / `major_scope`, bộ Enum, đợt nộp `rounds`, URL (`source_url`, `apply_url`), trùng `id` và độ dài hiển thị UI chỉ trong 1 giây.
  > Sau khi qua Cổng 1 mới sang **Cổng 2**: hai thành viên kiểm duyệt chéo cho nhau trên Google Sheets nội bộ, chốt xong mới gắn `verification = verified` vào CSDL sản phẩm. Nguyên tắc là **không ai tự duyệt bài của mình**."

### Slide 11 — Bộ Tiêu chí Kiểm duyệt Ngữ nghĩa S-V-C-A *(40 giây)*
- **Mục tiêu:** Làm rõ nội dung kiểm duyệt ở Cổng 2 và các lỗi bị chặn tuyệt đối.
- **Lời thoại gợi ý:**
  > "Ở Cổng 2, người duyệt chéo mở trực tiếp link gốc và rà theo **4 nhóm tiêu chí S-V-C-A**:
  > **S (Source):** Link còn sống, đúng năm học và gắn nhãn `annual_reference` nếu là học bổng thường niên chưa mở đợt mới.
  > **V (Value):** Đúng tiền tệ gốc và tuyệt đối không nhầm mức hỗ trợ 1 học kỳ thành toàn khóa.
  > **C (Conditions):** Đúng quy tắc điểm không ưu tiên, giới hạn chuyên ngành và ghi đủ cam kết Nghị định 116.
  > **A (Application):** Đúng phương thức nộp, đủ hồ sơ đặc thù, có hướng dẫn từng bước (`application_steps`) với nhóm tự nộp đơn và kiểm tra link `apply_url` (nếu tách riêng).
  > Bất kỳ bản ghi nào dính lỗi nghiêm trọng như sai số tiền, nhầm kỳ hạn hay thiếu cam kết bồi hoàn sẽ bị chặn lại ngay ở mức `needs_review` / `unverified`, không được gắn `verification = verified` để publish."

---

## PHẦN 4: KẾ HOẠCH SPRINT 2–3–4, PHỐI HỢP LIÊN TEAM & PHÂN CÔNG (SLIDE 12 – 15 | ~2 PHÚT 30 GIÂY)

### Slide 12 — Lộ trình Triển khai Sprint 2 – 3 – 4 *(50 giây)*
- **Mục tiêu:** Trình bày kế hoạch thực tế, vừa sức cho 2 thành viên và khớp lịch chung Ban Dev tới `27/01`.
- **Lời thoại gợi ý:**
  > "Hướng tới mốc Go-live ngày `27/01` của Ban Dev, bọn em đã tính toán lộ trình vừa sức cho 2 thành viên qua 3 sprint tiếp theo:
  > **Sprint 2 (04–10/01):** Chốt mã trường với Engineer, dựng bảng nhập Google Sheets khóa sẵn Enum và phủ **45–60 học bổng lõi** từ 14 ĐH trọng điểm, 7 quỹ độc lập và Quỹ Quảng Trị — kịp đưa dữ liệu thật lên bản Deploy thử nghiệm ngày `09/01`.
  > **Sprint 3 (11–17/01):** Mở rộng có chọn lọc lên **75–95 học bổng** (thêm 6–8 trường ĐH quan tâm cao và 5–6 học bổng du học), đồng thời phối hợp tinh chỉnh **logic Gợi ý 2 tầng** (Lọc cứng + Chấm điểm 100 điểm + Fallback 7 quỹ toàn quốc để không bao giờ ra trang trống) và test trên 10 hồ sơ học sinh mẫu.
  > **Sprint 4 (18–27/01):** Tham gia trọn vẹn 2 vòng Testing (`18/01` và `23/01`), mời các anh chị tư vấn viên TVTS rà soát nghiệp vụ, quét 100% link sống trước khi Deploy và bàn giao lịch cập nhật 2 mùa cao điểm mỗi năm. Nếu vướng lịch thi, team giữ cứng ngưỡng sàn **60–70 học bổng cốt lõi sạch 0 lỗi**."

### Slide 13 — Phối hợp Team Engineer & Team UX *(45 giây)*
- **Mục tiêu:** Nêu đúng những điểm cần chốt ngay trong buổi họp hôm nay với Tiến Trình và Khánh Ly.
- **Lời thoại gợi ý:**
  > "Để tuần sau cả 3 team chạy mượt và không bị lệch nhau, sau buổi họp hôm nay bọn em rất mong chốt sớm 2 nhóm đầu việc:
  > Với **Team Engineer (Tiến Trình):** Nhờ Trình đối chiếu lại lược đồ 9 bảng trên `scholarships_ssms.sql` (đã khớp khung gốc của anh PM), gửi giúp bọn em bảng `Universities` và `Majors` hiện tại của `hocgi.vn` và chốt chuẩn định dạng file import lên Staging.
  > Với **Team UX (Khánh Ly):** Rất mong khớp với Ly bộ lọc 5 nhóm, form gợi ý tối giản 5 câu dễ thao tác trên điện thoại, cách trình bày trang chi tiết (mô tả sâu + hướng dẫn apply từng bước + nút nộp hồ sơ), cũng như nhãn *Tham khảo chu kỳ năm* và hộp cảnh báo cam kết *Nghị định 116*."

### Slide 14 — Phân công Công việc Team Data — Sprint 1 *(35 giây)*
- **Mục tiêu:** Ghi nhận minh bạch đóng góp 50/50 của cả 2 thành viên trong Sprint 1.
- **Lời thoại gợi ý:**
  > "Cuối cùng là bảng phân công thực tế của Team Data trong Sprint 1. Em phụ trách **Lô A gồm 11 học bổng** (Kỹ thuật, Tư thục, 5 Quỹ độc lập, MEXT) cùng phần thiết kế Schema, Prototype SSMS 20 và script kiểm tra tự động. **Ngọc Sĩ** phụ trách **Lô B gồm 11 học bổng** (Kinh tế, Sư phạm, Y Dược, 2 Quỹ còn lại), review danh mục Enum và hoàn thiện quy trình kiểm chứng S-V-C-A. Sau đó hai anh em duyệt chéo toàn bộ lô của nhau để hoàn tất 100% đầu việc Sprint 1."

### Slide 15 — Trang Cảm ơn & Q&A *(20 giây)*
- **Lời thoại kết thúc:**
  > "Đó là toàn bộ báo cáo Sprint 1 của Team Data. Mọi tài liệu, dữ liệu mẫu và file SQL bọn em đều đã đẩy đầy đủ lên GitHub. Cảm ơn anh PM, Tiến Trình, Khánh Ly và mọi người đã lắng nghe — bọn em rất mong nhận góp ý để chốt hướng triển khai cho Sprint 2 ạ!"

---

## PHỤ LỤC: CÂU HỎI Q&A DỰ KIẾN & GỢI Ý TRẢ LỜI NHANH

1. **PM hỏi: *"Team chỉ có 2 người, mục tiêu 75–95 học bổng tới 17/01 có bị quá tải không?"***
   - *Trả lời:* "Dạ bọn em đã tính theo tốc độ thực tế Sprint 1: hiện đã xong sẵn 22 bản ghi, nghĩa là mỗi tuần tiếp theo mỗi thành viên chỉ cần hoàn thiện khoảng 15–18 bản ghi (trung bình ~2–3 học bổng/ngày), kết hợp bảng Google Sheets khóa sẵn Enum và AI hỗ trợ bóc tách PDF nên hoàn toàn trong tầm tay. Nếu trùng lịch thi, bọn em cũng đặt sẵn ngưỡng sàn 60–70 học bổng lõi chất lượng cao để đảm bảo không ảnh hưởng ngày Go-live `27/01`."
2. **Tiến Trình (Engineer) hỏi: *"Web `hocgi.vn` không dùng SQL Server (dùng PostgreSQL/MySQL/MongoDB) thì file SSMS 20 dùng thế nào?"***
   - *Trả lời:* "File `scholarships_ssms.sql` là bản Prototype 9 bảng đã khớp sẵn khung thiết kế gốc của anh PM (`Universities`, `Majors`, `ScholarshipUniversities`, `ScholarshipMajors`, `ScholarshipReports`, `ScholarshipRounds`) để trực quan hóa quan hệ bảng và kiểm chứng dữ liệu chạy thật. Dữ liệu bàn giao chuẩn của Team Data vẫn là file JSON (`scholarships_sample_v1.json`) và tài liệu `DATA_DICTIONARY.md` — hỗ trợ linh hoạt cả giữ tách 2 bảng mở rộng thuần SQL lẫn gộp thành cột `JSONB` trên PostgreSQL hoặc Document trên MongoDB. Hôm nay Trình chốt hệ quản trị nào thì đầu Sprint 2 bọn em xuất đúng định dạng import cho Trình."
3. **Khánh Ly (UX) hỏi: *"Đầu tháng 1 nhiều trường chưa ra thông báo học bổng năm mới thì trên web hiển thị thế nào để học sinh không hiểu nhầm?"***
   - *Trả lời:* "Trong Schema v1.2 bọn em có sẵn trường `status = annual_reference` kèm mùa tuyển sinh `season` và `source_url` gốc. Trên UI của Ly chỉ cần hiển thị một nhãn nhỏ kiểu *'Tham khảo mùa 2025–2026 • Thường mở vào Tháng 8–9'* là vừa giúp học sinh lớp 12 tham khảo chuẩn bị trước, vừa hoàn toàn minh bạch."
4. **Khánh Ly (UX) hoặc Tiến Trình hỏi: *"Các web học bổng lớn có phần mô tả rất chi tiết và hướng dẫn apply từng bước, CSDL của Team Data có đáp ứng được không?"***
   - *Trả lời:* "Dạ hoàn toàn đáp ứng được ạ. Ngoài các khối cấu trúc tự động (bảng bậc thưởng `ScholarshipValueTiers`, điều kiện, hồ sơ cần nộp, bảng đợt nộp `ScholarshipRounds`), bọn em đã thêm sẵn **3 cột tùy chọn `NULL`** ngay trong bảng `Scholarships` là `DetailedDescription` (mô tả sâu dạng Markdown), `ApplicationSteps` (hướng dẫn từng bước `Bước 1 → Bước 2 → Bước 3`) và `ApplyUrl` (link form nộp riêng nếu khác `SourceUrl`). Trong 22 mẫu hiện tại đã có sẵn **13 học bổng tự nộp đơn** điền đủ mô tả sâu & hướng dẫn từng bước, **2 mẫu** tách `ApplyUrl` riêng và **2 mẫu nhiều đợt nộp** (VinUni, ĐH FPT); còn nhóm xét tự động thì để `NULL` cho gọn nhẹ."
