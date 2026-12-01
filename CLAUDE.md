# CLAUDE.md – Hướng dẫn chuẩn cho AI & Thành viên Nhóm 5 (DT09)

Tài liệu này quy định các nguyên tắc bắt buộc khi viết mã SQL / PL/pgSQL cho đề tài **DT09: Tính lương nhân viên** trên **PostgreSQL 18**. Mọi thành viên và công cụ hỗ trợ (Claude, Copilot...) phải tuân thủ tuyệt đối để tránh xung đột khi tích hợp.

## 1. Thông tin dự án
- **Môi trường:** PostgreSQL 18 (chạy bằng `psql` hoặc `pgAdmin 4`).
- **Database cục bộ:** `nhom5_dt09`
- **Tài liệu quy ước bảng & kiểu dữ liệu:** Xem chi tiết tại `docs/QUY_UOC_CSDL.md`.

## 2. Quy tắc vàng của Đề tài DT09 (Bắt buộc)
1. **KHÔNG ĐƯỢC HARDCODE (viết cứng):**
   - Tuyệt đối không viết cứng lương cơ sở (`2340000`), mức giảm trừ bản thân (`11000000`), người phụ thuộc (`4400000`), tỷ lệ bảo hiểm (`0.08`, `0.015`, `0.01`) hay các mốc thuế suất (`0.05`, `0.10`...) vào trong `FUNCTION`, `PROCEDURE` hay `TRIGGER`.
   - Mọi giá trị này **phải truy vấn động** từ 2 bảng: `bang_tham_so` và `bieu_thue_tncn`.
2. **Cố định Schema & Kiểu dữ liệu:**
   - Không tự ý đổi tên bảng, tên cột hoặc kiểu dữ liệu đã chốt trong `docs/QUY_UOC_CSDL.md`.
   - Tiền tệ dùng `NUMERIC(15,2)`. Ngày tháng dùng `DATE`. Thời gian log dùng `TIMESTAMP`.
   - Tên định danh dùng `snake_case`, tiếng Việt không dấu.

## 3. Quy ước đặt tên đối tượng SQL
- **Bảng:** danh từ số ít, `snake_case` (VD: `nhan_vien`, `bang_luong`).
- **Khung nhìn:** `v_<ten>` (View thường), `mv_<ten>` (Materialized View).
- **Hàm (Function):** `fn_<dong_tu>_<doi_tuong>` (VD: `fn_tinh_thue_luy_tien`).
- **Thủ tục (Procedure):** `sp_<dong_tu>_<doi_tuong>` (VD: `sp_lap_bang_luong_thang`).
- **Trigger & Trigger Function:** `trg_<mo_ta>` và `fn_trg_<mo_ta>`.

## 4. Ghi nhận tác giả & Kiểm thử (Chấm điểm cá nhân)
- Ngay phía trên **mọi** lệnh `CREATE OR REPLACE FUNCTION`, `CREATE OR REPLACE PROCEDURE`, `CREATE TRIGGER`, bắt buộc có dòng chú thích:
  ```sql
  -- Tac gia: <Ho va ten thanh vien>
  ```
- Mỗi đối tượng (hàm, thủ tục, trigger) phải có ít nhất **2 ca kiểm thử** trong `07_tests.sql`:
  - **1 ca hợp lệ** (chạy thành công, đúng kết quả).
  - **1 ca vi phạm** (bị chặn bởi ràng buộc hoặc `RAISE EXCEPTION`).

## 5. Thứ tự chạy trên CSDL trống
1. `01_schema.sql`
2. `02_data.sql`
3. `03_queries_views.sql`
4. `05_functions.sql` *(chạy trước Procedures nếu Procedure gọi Function)*
5. `04_procedures.sql`
6. `06_triggers.sql`
7. `07_tests.sql`

## 6. Bảo mật & Dữ liệu
- Không commit mật khẩu PostgreSQL, file `.env` hoặc thông tin cá nhân thật lên GitHub.
- Toàn bộ dữ liệu nhân viên trong `02_data.sql` phải là dữ liệu giả lập.
