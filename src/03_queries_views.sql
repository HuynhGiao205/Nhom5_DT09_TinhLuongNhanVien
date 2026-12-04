-- ============================================================================
-- ĐỀ TÀI 09: HỆ THỐNG TÍNH LƯƠNG NHÂN VIÊN
-- THÀNH VIÊN 3 (ĐÀO QUỲNH): TRUY VẤN KHAI THÁC DỮ LIỆU & VIEW
-- File: src/tv3-queries/03_queries_views.sql
-- ============================================================================

-- ============================================================================
-- PHẦN 1: 6 CÂU TRUY VẤN KHAI THÁC & THỐNG KÊ DỮ LIỆU
-- ============================================================================

-- ----------------------------------------------------------------------------
-- CÂU 1 (JOIN nhiều bảng): 
-- Lấy thông tin chi tiết nhân viên, ngạch bậc, ngày công và bảng lương trong kỳ
-- (Ví dụ: Tháng 10/2026 - có thể thay đổi tháng/năm tùy dữ liệu của TV2)
-- ----------------------------------------------------------------------------
SELECT 
    nv.ma_nhan_vien,
    nv.ho_ten,
    nb.ten_ngach,
    nb.bac,
    nb.he_so_luong,
    cc.so_ngay_cong,
    cc.gio_tang_ca,
    bl.luong_co_ban,
    bl.tien_tang_ca,
    bl.tong_phu_cap,
    bl.thue_tncn,
    bl.luong_thuc_linh,
    bl.trang_thai AS trang_thai_luong
FROM nhan_vien nv
INNER JOIN ngach_bac nb ON nv.id_ngach_bac = nb.id_ngach_bac
LEFT JOIN cham_cong cc 
    ON nv.ma_nhan_vien = cc.ma_nhan_vien 
    AND cc.thang = 10 AND cc.nam = 2026
LEFT JOIN bang_luong bl 
    ON nv.ma_nhan_vien = bl.ma_nhan_vien 
    AND bl.thang = 10 AND bl.nam = 2026
ORDER BY nv.ma_nhan_vien;


-- ----------------------------------------------------------------------------
-- CÂU 2 (Subquery - Truy vấn con): 
-- Tìm các nhân viên có mức lương thực lĩnh cao hơn mức lương thực lĩnh trung bình 
-- của toàn công ty trong cùng tháng/năm
-- ----------------------------------------------------------------------------
SELECT 
    nv.ma_nhan_vien,
    nv.ho_ten,
    nb.ten_ngach,
    bl.thang,
    bl.nam,
    bl.luong_thuc_linh
FROM bang_luong bl
INNER JOIN nhan_vien nv ON bl.ma_nhan_vien = nv.ma_nhan_vien
INNER JOIN ngach_bac nb ON nv.id_ngach_bac = nb.id_ngach_bac
WHERE bl.luong_thuc_linh > (
    SELECT AVG(luong_thuc_linh)
    FROM bang_luong bl_sub
    WHERE bl_sub.thang = bl.thang 
      AND bl_sub.nam = bl.nam
)
ORDER BY bl.nam DESC, bl.thang DESC, bl.luong_thuc_linh DESC;


-- ----------------------------------------------------------------------------
-- CÂU 3 (GROUP BY / HAVING): 
-- Thống kê tổng quỹ lương, lương trung bình, tổng thuế TNCN theo từng ngạch lương
-- Chỉ hiển thị những ngạch có từ 2 nhân viên nhận lương trở lên và tổng quỹ lương > 20.000.000
-- ----------------------------------------------------------------------------
SELECT 
    nb.ma_ngach,
    nb.ten_ngach,
    COUNT(DISTINCT bl.ma_nhan_vien) AS so_luong_nhan_vien,
    SUM(bl.tong_thu_nhap) AS tong_thu_nhap_ngach,
    SUM(bl.thue_tncn) AS tong_thue_tncn,
    ROUND(AVG(bl.luong_thuc_linh), 0) AS luong_thuc_linh_trung_binh,
    SUM(bl.luong_thuc_linh) AS tong_quy_luong_thuc_linh
FROM bang_luong bl
INNER JOIN nhan_vien nv ON bl.ma_nhan_vien = nv.ma_nhan_vien
INNER JOIN ngach_bac nb ON nv.id_ngach_bac = nb.id_ngach_bac
GROUP BY nb.ma_ngach, nb.ten_ngach
HAVING COUNT(DISTINCT bl.ma_nhan_vien) >= 2 
   AND SUM(bl.luong_thuc_linh) > 20000000
ORDER BY tong_quy_luong_thuc_linh DESC;


-- ----------------------------------------------------------------------------
-- CÂU 4 (Set Operations - EXCEPT): 
-- Tìm danh sách nhân viên đang làm việc nhưng CHƯA CÓ dữ liệu chấm công 
-- trong kỳ lương hiện tại (Ví dụ: Tháng 10/2026) để nhắc nhở bổ sung
-- ----------------------------------------------------------------------------
SELECT 
    ma_nhan_vien, 
    ho_ten, 
    email, 
    so_dien_thoai
FROM nhan_vien
WHERE trang_thai ILIKE '%dang_lam%' OR trang_thai ILIKE '%Đang làm%'

EXCEPT

SELECT 
    nv.ma_nhan_vien, 
    nv.ho_ten, 
    nv.email, 
    nv.so_dien_thoai
FROM nhan_vien nv
INNER JOIN cham_cong cc ON nv.ma_nhan_vien = cc.ma_nhan_vien
WHERE cc.thang = 10 AND cc.nam = 2026
ORDER BY ma_nhan_vien;


-- ----------------------------------------------------------------------------
-- CÂU 5 (CTE - Common Table Expression): 
-- Tổng hợp chi tiết các khoản phụ cấp đang còn hiệu lực của từng nhân viên,
-- sau đó kết hợp với lương cơ bản để tính tỷ trọng phụ cấp trên lương cơ bản
-- ----------------------------------------------------------------------------
WITH phu_cap_hieu_luc AS (
    SELECT 
        nvpc.ma_nhan_vien,
        COUNT(nvpc.id_phu_cap) AS so_loai_phu_cap,
        STRING_AGG(pc.ten_phu_cap, ', ') AS danh_sach_phu_cap,
        SUM(COALESCE(nvpc.gia_tri_ap_dung, pc.gia_tri)) AS tong_tien_phu_cap_du_kien
    FROM nhan_vien_phu_cap nvpc
    INNER JOIN phu_cap pc ON nvpc.id_phu_cap = pc.id_phu_cap
    WHERE pc.trang_thai = TRUE
      AND (nvpc.ngay_ket_thuc IS NULL OR nvpc.ngay_ket_thuc >= CURRENT_DATE)
    GROUP BY nvpc.ma_nhan_vien
)
SELECT 
    nv.ma_nhan_vien,
    nv.ho_ten,
    COALESCE(pchl.so_loai_phu_cap, 0) AS so_khoan_phu_cap,
    COALESCE(pchl.danh_sach_phu_cap, 'Không có') AS chi_tiet_phu_cap,
    COALESCE(pchl.tong_tien_phu_cap_du_kien, 0) AS tong_phu_cap_thang
FROM nhan_vien nv
LEFT JOIN phu_cap_hieu_luc pchl ON nv.ma_nhan_vien = pchl.ma_nhan_vien
ORDER BY tong_phu_cap_thang DESC, nv.ma_nhan_vien;


-- ----------------------------------------------------------------------------
-- CÂU 6 (CTE kết hợp Window Function / Phân tích biến động): 
-- So sánh lương thực lĩnh của nhân viên giữa các tháng liền kề để phát hiện 
-- mức tăng/giảm thu nhập bất thường
-- ----------------------------------------------------------------------------
WITH bien_dong_luong AS (
    SELECT 
        bl.ma_nhan_vien,
        nv.ho_ten,
        bl.nam,
        bl.thang,
        bl.luong_thuc_linh,
        LAG(bl.luong_thuc_linh) OVER (
            PARTITION BY bl.ma_nhan_vien 
            ORDER BY bl.nam, bl.thang
        ) AS luong_thang_truoc
    FROM bang_luong bl
    INNER JOIN nhan_vien nv ON bl.ma_nhan_vien = nv.ma_nhan_vien
)
SELECT 
    ma_nhan_vien,
    ho_ten,
    thang,
    nam,
    luong_thang_truoc,
    luong_thuc_linh AS luong_thang_nay,
    (luong_thuc_linh - COALESCE(luong_thang_truoc, luong_thuc_linh)) AS chenh_lech
FROM bien_dong_luong
ORDER BY ma_nhan_vien, nam, thang;


-- ============================================================================
-- PHẦN 2: XÂY DỰNG VIEW & MATERIALIZED VIEW
-- ============================================================================

-- ----------------------------------------------------------------------------
-- VIEW 1 (VIEW THƯỜNG): v_phieu_luong_chi_tiet
-- Mục đích: Cung cấp góc nhìn tổng hợp đầy đủ phiếu lương hàng tháng của nhân viên
-- (Ẩn đi các ID kỹ thuật, kết nối sẵn thông tin nhân sự, ngạch bậc và công)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_phieu_luong_chi_tiet AS
SELECT 
    bl.id_bang_luong,
    bl.nam,
    bl.thang,
    nv.ma_nhan_vien,
    nv.ho_ten,
    nb.ma_ngach,
    nb.ten_ngach,
    nb.bac,
    nb.he_so_luong,
    COALESCE(cc.so_ngay_cong, 0) AS so_ngay_cong,
    COALESCE(cc.so_ngay_nghi, 0) AS so_ngay_nghi,
    COALESCE(cc.gio_tang_ca, 0) AS gio_tang_ca,
    bl.luong_co_ban,
    bl.tien_tang_ca,
    bl.tong_phu_cap,
    bl.tong_thu_nhap,
    bl.bao_hiem,
    bl.thu_nhap_tinh_thue,
    bl.thue_tncn,
    bl.khau_tru_khac,
    bl.luong_thuc_linh,
    bl.trang_thai,
    bl.ngay_tinh_luong
FROM bang_luong bl
INNER JOIN nhan_vien nv ON bl.ma_nhan_vien = nv.ma_nhan_vien
INNER JOIN ngach_bac nb ON nv.id_ngach_bac = nb.id_ngach_bac
LEFT JOIN cham_cong cc 
    ON bl.ma_nhan_vien = cc.ma_nhan_vien 
    AND bl.thang = cc.thang 
    AND bl.nam = cc.nam;


-- ----------------------------------------------------------------------------
-- VIEW 2 (MATERIALIZED VIEW): mv_bao_cao_quy_luong_thang
-- Mục đích: Lưu trữ trước báo cáo tổng hợp chi phí lương, bảo hiểm và thuế TNCN
-- theo từng tháng/năm để phục vụ ban giám đốc tra cứu nhanh không cần tính lại
-- ----------------------------------------------------------------------------
DROP MATERIALIZED VIEW IF EXISTS mv_bao_cao_quy_luong_thang;

CREATE MATERIALIZED VIEW mv_bao_cao_quy_luong_thang AS
SELECT 
    nam,
    thang,
    COUNT(ma_nhan_vien) AS tong_so_nhan_vien,
    SUM(luong_co_ban) AS tong_luong_co_ban,
    SUM(tien_tang_ca) AS tong_tien_tang_ca,
    SUM(tong_phu_cap) AS tong_chi_phu_cap,
    SUM(tong_thu_nhap) AS tong_quy_thu_nhap,
    SUM(bao_hiem) AS tong_khau_tru_bao_hiem,
    SUM(thue_tncn) AS tong_thue_tncn_thu_ho,
    SUM(luong_thuc_linh) AS tong_chi_tra_thuc_te,
    ROUND(AVG(luong_thuc_linh), 0) AS luong_thuc_linh_binh_quan,
    MAX(luong_thuc_linh) AS luong_cao_nhat,
    MIN(luong_thuc_linh) AS luong_thap_nhat
FROM bang_luong
GROUP BY nam, thang
ORDER BY nam DESC, thang DESC;

-- Tạo Index trên Materialized View để tăng tốc độ lọc theo năm/tháng
CREATE UNIQUE INDEX idx_mv_quy_luong_nam_thang 
ON mv_bao_cao_quy_luong_thang (nam, thang);


-- ============================================================================
-- PHẦN 3: KIỂM THỬ KẾT QUẢ VIEW & MATERIALIZED VIEW
-- ============================================================================

-- 1. Kiểm thử truy vấn từ VIEW thường
SELECT * FROM v_phieu_luong_chi_tiet 
ORDER BY nam DESC, thang DESC, ma_nhan_vien;

-- 2. Làm mới dữ liệu (Refresh) cho Materialized View khi bảng bang_luong có cập nhật
REFRESH MATERIALIZED VIEW mv_bao_cao_quy_luong_thang;

-- 3. Kiểm thử truy vấn báo cáo từ MATERIALIZED VIEW
SELECT * FROM mv_bao_cao_quy_luong_thang;
