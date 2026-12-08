-- ============================================================================
-- DE TAI DT09: QUAN LY TINH LUONG NHAN VIEN
-- NHOM: 5
-- FILE: 03_queries_views.sql
-- TAC GIA: DAO QUYNH - TV3
-- HE QTCSDL: POSTGRESQL 18
-- DATABASE: nhom5_dt09
--
-- MUC DICH:
--   - Xay dung 6 cau truy van khai thac, tong hop va phan tich du lieu luong
--     su dung JOIN, Subquery, GROUP BY/HAVING, Set Operations va CTE.
--   - Xay dung 1 VIEW thuong va 1 MATERIALIZED VIEW phuc vu bao cao.
--   - Dong bo hoan toan voi cau truc 01_schema.sql (TV1) va du lieu mau
--     02_data.sql (TV2 - du lieu cham cong T1-T6/2026, bang luong T6/2026).
--
-- CACH THUC HIEN:
--   - Chay 01_schema.sql (TV1) va 02_data.sql (TV2) truoc.
--   - Chay lan luot tung phan trong file nay de kiem thu ket qua.
-- ============================================================================


-- ============================================================================
-- PHAN 1: 6 CAU TRUY VAN KHAI THAC & THONG KE DU LIEU
-- ============================================================================

-- ----------------------------------------------------------------------------
-- CAU 1 (JOIN nhieu bang):
-- Lay thong tin chi tiet nhan vien, ngach bac, ngay cong va bang luong
-- trong ky luong thang 06/2026.
-- Ket qua mong doi: Hien thi 30 dong tuong ung 30 nhan vien (NV001 - NV030).
-- ----------------------------------------------------------------------------
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    nb.ma_ngach,
    nb.ten_ngach,
    nb.bac,
    nb.he_so_luong,
    cc.so_ngay_cong,
    cc.gio_tang_ca,
    bl.luong_co_ban,
    bl.tien_tang_ca,
    bl.tong_phu_cap,
    bl.bao_hiem,
    bl.thue_tncn,
    bl.luong_thuc_linh,
    bl.trang_thai AS trang_thai_luong
FROM nhan_vien nv
INNER JOIN ngach_bac nb
    ON nv.id_ngach_bac = nb.id_ngach_bac
LEFT JOIN cham_cong cc
    ON nv.ma_nhan_vien = cc.ma_nhan_vien
   AND cc.thang = 6
   AND cc.nam = 2026
LEFT JOIN bang_luong bl
    ON nv.ma_nhan_vien = bl.ma_nhan_vien
   AND bl.thang = 6
   AND bl.nam = 2026
ORDER BY nv.ma_nhan_vien;


-- ----------------------------------------------------------------------------
-- CAU 2 (Subquery - Truy van con tuong quan):
-- Tim cac nhan vien co muc luong thuc linh cao hon muc luong thuc linh
-- trung binh cua toan cong ty trong cung thang/nam (thang 06/2026).
-- Ket qua mong doi: Danh sach cac nhan vien co he so luong cao (ngach NG04-NG06).
-- ----------------------------------------------------------------------------
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    nb.ma_ngach,
    nb.ten_ngach,
    bl.thang,
    bl.nam,
    bl.luong_thuc_linh
FROM bang_luong bl
INNER JOIN nhan_vien nv
    ON bl.ma_nhan_vien = nv.ma_nhan_vien
INNER JOIN ngach_bac nb
    ON nv.id_ngach_bac = nb.id_ngach_bac
WHERE bl.luong_thuc_linh > (
    SELECT AVG(bl_sub.luong_thuc_linh)
    FROM bang_luong bl_sub
    WHERE bl_sub.thang = bl.thang
      AND bl_sub.nam = bl.nam
)
ORDER BY bl.nam DESC, bl.thang DESC, bl.luong_thuc_linh DESC, nv.ma_nhan_vien;


-- ----------------------------------------------------------------------------
-- CAU 3 (GROUP BY / HAVING):
-- Thong ke tong quy luong, luong trung binh, tong bao hiem theo tung ngach bac
-- trong thang 06/2026. Chi hien thi ngach co tu 2 nhan vien tro len
-- va tong quy luong thuc linh > 20.000.000 VND.
-- Ket qua mong doi: Hien thi 6 ngach bac (moi ngach co 5 nhan vien trong du lieu mau).
-- ----------------------------------------------------------------------------
SELECT
    nb.ma_ngach,
    nb.ten_ngach,
    nb.bac,
    COUNT(DISTINCT bl.ma_nhan_vien) AS so_luong_nhan_vien,
    SUM(bl.tong_thu_nhap) AS tong_thu_nhap_ngach,
    SUM(bl.bao_hiem) AS tong_bao_hiem,
    ROUND(AVG(bl.luong_thuc_linh), 2) AS luong_thuc_linh_trung_binh,
    SUM(bl.luong_thuc_linh) AS tong_quy_luong_thuc_linh
FROM bang_luong bl
INNER JOIN nhan_vien nv
    ON bl.ma_nhan_vien = nv.ma_nhan_vien
INNER JOIN ngach_bac nb
    ON nv.id_ngach_bac = nb.id_ngach_bac
WHERE bl.thang = 6
  AND bl.nam = 2026
GROUP BY nb.ma_ngach, nb.ten_ngach, nb.bac
HAVING COUNT(DISTINCT bl.ma_nhan_vien) >= 2
   AND SUM(bl.luong_thuc_linh) > 20000000
ORDER BY tong_quy_luong_thuc_linh DESC;


-- ----------------------------------------------------------------------------
-- CAU 4 (Set Operations - EXCEPT):
-- Tim danh sach nhan vien dang lam viec ('DANG_LAM') nhung CHUA CO du lieu
-- cham cong trong ky thang 07/2026 de bo phan nhan su nhac nho bo sung.
-- (Luu y: Du lieu mau TV2 moi nhap den thang 06/2026 nen thang 07/2026 se tra ve 30 NV).
-- ----------------------------------------------------------------------------
SELECT
    ma_nhan_vien,
    ho_ten,
    email,
    so_dien_thoai
FROM nhan_vien
WHERE trang_thai = 'DANG_LAM'

EXCEPT

SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    nv.email,
    nv.so_dien_thoai
FROM nhan_vien nv
INNER JOIN cham_cong cc
    ON nv.ma_nhan_vien = cc.ma_nhan_vien
WHERE cc.thang = 7
  AND cc.nam = 2026
ORDER BY ma_nhan_vien;


-- ----------------------------------------------------------------------------
-- CAU 5 (CTE - Common Table Expression):
-- Tong hop chi tiet cac khoan phu cap dang con hieu luc cua tung nhan vien,
-- tinh quy doi chinh xac ca loai CO_DINH va PHAN_TRAM (dua tren luong co so
-- dang hieu luc trong bang tham_so_luong) de doi chieu voi bang_luong.
-- Ket qua mong doi: Hien thi 30 nhan vien cung loai phu cap va so tien tuong ung.
-- ----------------------------------------------------------------------------
WITH luong_co_so_hien_hanh AS (
    SELECT gia_tri AS muc_luong_co_so
    FROM tham_so_luong
    WHERE ma_tham_so = 'LUONG_CO_SO'
      AND ngay_hieu_luc <= DATE '2026-06-30'
      AND (ngay_het_hieu_luc IS NULL OR ngay_het_hieu_luc >= DATE '2026-06-01')
    ORDER BY ngay_hieu_luc DESC
    LIMIT 1
),
phu_cap_chi_tiet AS (
    SELECT
        nv.ma_nhan_vien,
        COUNT(nvpc.id_phu_cap) AS so_khoan_phu_cap,
        STRING_AGG(pc.ten_phu_cap, ', ') AS danh_sach_phu_cap,
        ROUND(
            SUM(
                CASE
                    WHEN pc.loai_tinh = 'CO_DINH'
                        THEN COALESCE(nvpc.gia_tri_ap_dung, pc.gia_tri)
                    WHEN pc.loai_tinh = 'PHAN_TRAM'
                        THEN (lcs.muc_luong_co_so * nb.he_so_luong)
                             * COALESCE(nvpc.gia_tri_ap_dung, pc.gia_tri) / 100
                    ELSE 0
                END
            ),
            2
        ) AS tong_phu_cap_quy_doi
    FROM nhan_vien nv
    INNER JOIN ngach_bac nb
        ON nv.id_ngach_bac = nb.id_ngach_bac
    CROSS JOIN luong_co_so_hien_hanh lcs
    LEFT JOIN nhan_vien_phu_cap nvpc
        ON nv.ma_nhan_vien = nvpc.ma_nhan_vien
       AND nvpc.ngay_bat_dau <= DATE '2026-06-30'
       AND (nvpc.ngay_ket_thuc IS NULL OR nvpc.ngay_ket_thuc >= DATE '2026-06-01')
    LEFT JOIN phu_cap pc
        ON nvpc.id_phu_cap = pc.id_phu_cap
       AND pc.trang_thai = TRUE
    GROUP BY nv.ma_nhan_vien
)
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    nb.ten_ngach,
    COALESCE(pcct.so_khoan_phu_cap, 0) AS so_khoan_phu_cap,
    COALESCE(pcct.danh_sach_phu_cap, 'Khong co') AS chi_tiet_phu_cap,
    COALESCE(pcct.tong_phu_cap_quy_doi, 0) AS tong_phu_cap_thang
FROM nhan_vien nv
INNER JOIN ngach_bac nb
    ON nv.id_ngach_bac = nb.id_ngach_bac
LEFT JOIN phu_cap_chi_tiet pcct
    ON nv.ma_nhan_vien = pcct.ma_nhan_vien
ORDER BY tong_phu_cap_thang DESC, nv.ma_nhan_vien;


-- ----------------------------------------------------------------------------
-- CAU 6 (CTE ket hop Window Function):
-- Thong ke tinh hinh chuyen can (ngay cong, ngay nghi, gio tang ca) cua
-- tung nhan vien qua 6 thang dau nam 2026, so sanh gio tang ca voi thang
-- lien ke truoc do de theo doi bien dong khoi luong cong viec.
-- Ket qua mong doi: 180 dong (30 nhan vien x 6 thang tu T1 den T6/2026).
-- ----------------------------------------------------------------------------
WITH bien_dong_tang_ca AS (
    SELECT
        cc.ma_nhan_vien,
        nv.ho_ten,
        cc.nam,
        cc.thang,
        cc.so_ngay_cong,
        cc.so_ngay_nghi,
        cc.gio_tang_ca,
        LAG(cc.gio_tang_ca) OVER (
            PARTITION BY cc.ma_nhan_vien
            ORDER BY cc.nam, cc.thang
        ) AS gio_tang_ca_thang_truoc
    FROM cham_cong cc
    INNER JOIN nhan_vien nv
        ON cc.ma_nhan_vien = nv.ma_nhan_vien
)
SELECT
    ma_nhan_vien,
    ho_ten,
    thang,
    nam,
    so_ngay_cong,
    so_ngay_nghi,
    gio_tang_ca_thang_truoc,
    gio_tang_ca AS gio_tang_ca_thang_nay,
    (gio_tang_ca - COALESCE(gio_tang_ca_thang_truoc, gio_tang_ca)) AS chenh_lech_tang_ca
FROM bien_dong_tang_ca
ORDER BY ma_nhan_vien, nam, thang;


-- ============================================================================
-- PHAN 2: XAY DUNG VIEW & MATERIALIZED VIEW
-- ============================================================================

-- ----------------------------------------------------------------------------
-- VIEW 1 (VIEW THUONG): v_phieu_luong_chi_tiet
-- Muc dich: Cung cap goc nhin tong hop day du phieu luong hang thang cua
-- nhan vien, ket noi thong tin tu 4 bang: bang_luong, nhan_vien, ngach_bac, cham_cong.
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
INNER JOIN nhan_vien nv
    ON bl.ma_nhan_vien = nv.ma_nhan_vien
INNER JOIN ngach_bac nb
    ON nv.id_ngach_bac = nb.id_ngach_bac
LEFT JOIN cham_cong cc
    ON bl.ma_nhan_vien = cc.ma_nhan_vien
AND bl.thang = cc.thang
AND bl.nam = cc.nam;
-- VIEW 2 (MATERIALIZED VIEW): mv_bao_cao_quy_luong_thang
-- Muc dich: Luu tru vat ly bao cao tong hop quy luong, bao hiem va thue TNCN
-- theo tung thang/nam de tra cuu nhanh ma khong can tinh toan lai nhieu lan.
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
    ROUND(AVG(luong_thuc_linh), 2) AS luong_thuc_linh_binh_quan,
    MAX(luong_thuc_linh) AS luong_cao_nhat,
    MIN(luong_thuc_linh) AS luong_thap_nhat
FROM bang_luong
GROUP BY nam, thang
ORDER BY nam DESC, thang DESC;
-- Tao Unique Index tren Materialized View de ho tro REFRESH CONCURRENTLY va loc nhanh
CREATE UNIQUE INDEX idx_mv_quy_luong_nam_thang
ON mv_bao_cao_quy_luong_thang (nam, thang);
-- ============================================================================
-- PHAN 3: KIEM THU KET QUA VIEW & MATERIALIZED VIEW
-- ============================================================================
-- 1. Kiem thu truy van tu VIEW thuong (Ket qua mong doi: 30 dong thang 06/2026)
SELECT *
FROM v_phieu_luong_chi_tiet
ORDER BY nam DESC, thang DESC, ma_nhan_vien;
-- 2. Lam moi du lieu cho Materialized View khi bang_luong co cap nhat
REFRESH MATERIALIZED VIEW mv_bao_cao_quy_luong_thang;
-- 3. Kiem thu truy van bao cao tu MATERIALIZED VIEW (Ket qua mong doi: 1 dong tong hop T6/2026)
SELECT *
FROM mv_bao_cao_quy_luong_thang;