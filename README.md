# Đề tài DT09: Quản lý Tính lương Nhân viên – Nhóm 5

## 1. Thông tin chung
- **Học phần:** Hệ quản trị Cơ sở dữ liệu (31241283)
- **Hệ quản trị CSDL:** PostgreSQL 18 (pgAdmin 4 / psql)
- **Tên database cục bộ:** `nhom5_dt09`

## 2. Cấu trúc thư mục mã nguồn
- `01_schema.sql`: Tạo bảng, khóa chính, khóa ngoại, ràng buộc `NOT NULL`, `CHECK`, `UNIQUE`.
- `02_data.sql`: Dữ liệu mẫu (danh mục ≥ 20 dòng, giao dịch chấm công/lương ≥ 200 dòng), biểu thuế lũy tiến & bảng tham số.
- `03_queries_views.sql`: ≥ 6 truy vấn nghiệp vụ và ≥ 2 khung nhìn (gồm 1 `MATERIALIZED VIEW`).
- `05_functions.sql`: Các hàm tính thuế TNCN lũy tiến, tính thực lĩnh, bảng lương (đọc từ bảng tham số, không hardcode).
- `04_procedures.sql`: Các thủ tục lập bảng lương tháng, điều chỉnh phụ cấp, khóa sổ lương.
- `06_triggers.sql`: Các trigger kiểm soát dữ liệu đầu vào, bảo vệ bảng lương đã chốt và ghi nhật ký thay đổi.
- `07_tests.sql`: Kịch bản kiểm thử toàn hệ thống (mỗi đối tượng gồm ca hợp lệ và ca vi phạm).

## 3. Hướng dẫn chạy tuần tự trên CSDL trống
Tạo database trống tên `nhom5_dt09`, sau đó chạy lần lượt các file theo thứ tự phụ thuộc sau:

```bash
psql -U postgres -d nhom5_dt09 -f 01_schema.sql
psql -U postgres -d nhom5_dt09 -f 02_data.sql
psql -U postgres -d nhom5_dt09 -f 03_queries_views.sql
psql -U postgres -d nhom5_dt09 -f 05_functions.sql
psql -U postgres -d nhom5_dt09 -f 04_procedures.sql
psql -U postgres -d nhom5_dt09 -f 06_triggers.sql
psql -U postgres -d nhom5_dt09 -f 07_tests.sql
```
*(Lưu ý: Chạy `05_functions.sql` trước `04_procedures.sql` nếu thủ tục có gọi trực tiếp các hàm tính lương).*

## 4. Hướng dẫn Sao lưu & Phục hồi (Backup / Restore)
- **Tạo tệp sao lưu định dạng Custom (`.backup`):**
  ```bash
  pg_dump -U postgres -d nhom5_dt09 -Fc -f Nhom05_DT09.backup
  ```
- **Phục hồi vào CSDL trống để kiểm chứng:**
  ```bash
  createdb -U postgres nhom5_dt09_restore
  pg_restore -U postgres -d nhom5_dt09_restore Nhom05_DT09.backup
  ```
