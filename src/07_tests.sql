-- =====================================================================
-- DE TAI DT09: QUAN LY TINH LUONG NHAN VIEN - NHOM 5
-- FILE: src/tv7-tests/07_tests.sql
-- TAC GIA: To Van Son (TV7 - Kiem thu, Tich hop & Backup/Restore)
-- HE QTCSDL: POSTGRESQL 18 | DATABASE: nhom5_dt09
--
-- MUC DICH:
--   1. Kiem tra cau truc 8 bang va du lieu mau tu 01_schema.sql, 02_data.sql.
--   2. Kiem thu cac rang buoc toan ven (PK, FK, UNIQUE, CHECK, NOT NULL)
--      gom ca hop le va ca vi pham.
--   3. Cai dat va kiem thu doi tuong SQL doi soat du lieu cua TV7
--      (fn_kiem_tra_toan_ven_bang_luong & sp_doi_soat_du_lieu_thang).
--   4. Khung tich hop kiem thu cho TV3 (Views), TV4 (Procedures),
--      TV5 (Functions), TV6 (Triggers) khi gop vao main.
--
-- LUU Y:
--   - Chay sau khi da chay 01_schema.sql va 02_data.sql.
--   - Cac ca hop le deu tu don dep du lieu tam sau khi test de khong lam
--     hong du lieu mau; cac ca vi pham duoc boc trong DO $$ ... EXCEPTION
--     de script chay tuan tu tu dau den cuoi khong bi dung giua chung.
-- =====================================================================


-- =====================================================================
-- PHAN 1: KIEM TRA LUOC DO & DU LIEU MAU (CLO1)
-- Muc tieu: >= 6 bang; danh muc >= 20 dong; giao dich >= 200 dong
-- =====================================================================

-- 1.1. Kiem tra danh sach 8 bang bat buoc trong schema public
SELECT table_name AS ten_bang
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- 1.2. Thong ke so dong du lieu danh muc (>= 20 dong) & giao dich (>= 200 dong)
WITH thong_ke AS (
    SELECT 'DANH_MUC' AS nhom, 'ngach_bac' AS ten_bang, COUNT(*) AS so_dong FROM ngach_bac
    UNION ALL
    SELECT 'DANH_MUC', 'tham_so_luong', COUNT(*) FROM tham_so_luong
    UNION ALL
    SELECT 'DANH_MUC', 'phu_cap', COUNT(*) FROM phu_cap
    UNION ALL
    SELECT 'DANH_MUC', 'bieu_thue', COUNT(*) FROM bieu_thue
    UNION ALL
    SELECT 'GIAO_DICH', 'nhan_vien', COUNT(*) FROM nhan_vien
    UNION ALL
    SELECT 'GIAO_DICH', 'cham_cong', COUNT(*) FROM cham_cong
    UNION ALL
    SELECT 'GIAO_DICH', 'nhan_vien_phu_cap', COUNT(*) FROM nhan_vien_phu_cap
    UNION ALL
    SELECT 'GIAO_DICH', 'bang_luong', COUNT(*) FROM bang_luong
)
SELECT nhom, ten_bang, so_dong,
       SUM(so_dong) OVER (PARTITION BY nhom) AS tong_theo_nhom
FROM thong_ke
ORDER BY nhom, ten_bang;


-- =====================================================================
-- PHAN 2: KIEM THU RANG BUOC TOAN VEN CSDL (HOP LE & VI PHAM)
-- =====================================================================

-- 2.1. Bang NHAN_VIEN:
-- [Ca hop le] Them nhan vien hop le NV_TEST01 roi xoa ngay de giu sach DB
DO $$
DECLARE
    v_id_ngach BIGINT;
BEGIN
    SELECT id_ngach_bac INTO v_id_ngach FROM ngach_bac LIMIT 1;

    INSERT INTO nhan_vien
        (ma_nhan_vien, ho_ten, ngay_sinh, gioi_tinh, email, ngay_vao_lam, id_ngach_bac, trang_thai)
    VALUES
        ('NV_TEST01', 'Nguyen Van Test', DATE '1998-05-10', 'NAM', 'nv_test01@example.com',
         DATE '2025-01-15', v_id_ngach, 'DANG_LAM');

    DELETE FROM nhan_vien WHERE ma_nhan_vien = 'NV_TEST01';
    RAISE NOTICE '[PASS - 2.1a] Them nhan vien hop le thanh cong va da don dep.';
END $$;

-- [Ca vi pham 1] Sai trang_thai ('NGHI_PHEP' khong nam trong CHECK)
DO $$
DECLARE
    v_id_ngach BIGINT;
BEGIN
    SELECT id_ngach_bac INTO v_id_ngach FROM ngach_bac LIMIT 1;

    INSERT INTO nhan_vien
        (ma_nhan_vien, ho_ten, ngay_sinh, gioi_tinh, email, ngay_vao_lam, id_ngach_bac, trang_thai)
    VALUES
        ('NV_ERR01', 'Nguyen Van Loi', DATE '1998-05-10', 'NAM', 'nv_err01@example.com',
         DATE '2025-01-15', v_id_ngach, 'NGHI_PHEP');

    RAISE EXCEPTION '[FAIL - 2.1b] Khong chan duoc trang_thai sai!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS - 2.1b] Da chan dung CHECK trang_thai: %', SQLERRM;
END $$;

-- [Ca vi pham 2] ngay_sinh >= ngay_vao_lam (vi pham ck_nhan_vien_ngay_sinh)
DO $$
DECLARE
    v_id_ngach BIGINT;
BEGIN
    SELECT id_ngach_bac INTO v_id_ngach FROM ngach_bac LIMIT 1;

    INSERT INTO nhan_vien
        (ma_nhan_vien, ho_ten, ngay_sinh, gioi_tinh, email, ngay_vao_lam, id_ngach_bac)
    VALUES
        ('NV_ERR02', 'Tran Van Loi', DATE '2026-01-01', 'NAM', 'nv_err02@example.com',
         DATE '2025-01-15', v_id_ngach);

    RAISE EXCEPTION '[FAIL - 2.1c] Khong chan duoc ngay_sinh >= ngay_vao_lam!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS - 2.1c] Da chan dung CHECK ngay_sinh: %', SQLERRM;
END $$;

-- [Ca vi pham 3] Trung email voi NV001 (vi pham uq_nhan_vien_email)
DO $$
DECLARE
    v_id_ngach BIGINT;
BEGIN
    SELECT id_ngach_bac INTO v_id_ngach FROM ngach_bac LIMIT 1;

    INSERT INTO nhan_vien
        (ma_nhan_vien, ho_ten, ngay_sinh, gioi_tinh, email, ngay_vao_lam, id_ngach_bac)
    VALUES
        ('NV_ERR03', 'Le Thi Trung Email', DATE '1999-02-02', 'NU', 'nv001@example.com',
         DATE '2025-01-15', v_id_ngach);

    RAISE EXCEPTION '[FAIL - 2.1d] Khong chan duoc trung email!';
EXCEPTION WHEN unique_violation THEN
    RAISE NOTICE '[PASS - 2.1d] Da chan dung UNIQUE email: %', SQLERRM;
END $$;


-- 2.2. Bang CHAM_CONG:
-- [Ca hop le] Them cham cong thang 07/2026 cho NV001 roi xoa ngay
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 7, 2026, 22, 1, 6);

    DELETE FROM cham_cong WHERE ma_nhan_vien = 'NV001' AND thang = 7 AND nam = 2026;
    RAISE NOTICE '[PASS - 2.2a] Them cham cong hop le thanh cong va da don dep.';
END $$;

-- [Ca vi pham 1] so_ngay_cong = 35 > 31 (chan boi CHECK hoac trigger cham_cong)
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 8, 2026, 35, 0, 0);

    RAISE EXCEPTION '[FAIL - 2.2b] Khong chan duoc so_ngay_cong > 31!';
EXCEPTION WHEN check_violation OR raise_exception THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 2.2b] Da chan dung so_ngay_cong > 31: %', SQLERRM;
END $$;

-- [Ca vi pham 2] Tong so_ngay_cong + so_ngay_nghi = 35 > 31 (chan boi CHECK hoac trigger cham_cong)
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 8, 2026, 20, 15, 0);

    RAISE EXCEPTION '[FAIL - 2.2c] Khong chan duoc tong ngay > 31!';
EXCEPTION WHEN check_violation OR raise_exception THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 2.2c] Da chan dung tong ngay > 31: %', SQLERRM;
END $$;

-- [Ca vi pham 3] Trung cham cong (NV001, thang 6, nam 2026)
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 6, 2026, 20, 1, 0);

    RAISE EXCEPTION '[FAIL - 2.2d] Khong chan duoc trung cham cong trong thang!';
EXCEPTION WHEN unique_violation THEN
    RAISE NOTICE '[PASS - 2.2d] Da chan dung UNIQUE (ma_nhan_vien, thang, nam): %', SQLERRM;
END $$;


-- 2.3. Bang NGACH_BAC (Khoa ngoai ON DELETE RESTRICT):
-- [Ca vi pham] Xoa ngach bac dang co nhan vien su dung -> Bi chan
DO $$
BEGIN
    DELETE FROM ngach_bac WHERE ma_ngach = 'NG01';
    RAISE EXCEPTION '[FAIL - 2.3] Khong chan duoc xoa ngach_bac dang duoc tham chieu!';
EXCEPTION WHEN restrict_violation OR foreign_key_violation THEN
    RAISE NOTICE '[PASS - 2.3] Da chan dung FK ON DELETE RESTRICT: %', SQLERRM;
END $$;


-- 2.4. Bang PHU_CAP:
-- [Ca vi pham] loai_tinh = 'PHAN_TRAM' nhung gia_tri = 120 > 100
DO $$
BEGIN
    INSERT INTO phu_cap (ma_phu_cap, ten_phu_cap, loai_tinh, gia_tri)
    VALUES ('PC_ERR', 'Phu cap loi phan tram', 'PHAN_TRAM', 120);

    RAISE EXCEPTION '[FAIL - 2.4] Khong chan duoc phu cap PHAN_TRAM > 100!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS - 2.4] Da chan dung CHECK phu_cap PHAN_TRAM <= 100: %', SQLERRM;
END $$;


-- 2.5. Bang BIEU_THUE:
-- [Ca vi pham] nguong_tren <= nguong_duoi
DO $$
BEGIN
    INSERT INTO bieu_thue (ma_bieu_thue, bac_thue, nguong_duoi, nguong_tren, thue_suat, ngay_hieu_luc)
    VALUES ('TNCN_ERR', 1, 10000000, 5000000, 5, DATE '2026-01-01');

    RAISE EXCEPTION '[FAIL - 2.5] Khong chan duoc nguong_tren <= nguong_duoi!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS - 2.5] Da chan dung CHECK nguong_tren > nguong_duoi: %', SQLERRM;
END $$;


-- 2.6. Bang BANG_LUONG:
-- [Ca vi pham] luong_thuc_linh < 0 (chan boi CHECK hoac trigger cong thuc)
DO $$
BEGIN
    INSERT INTO bang_luong (ma_nhan_vien, thang, nam, luong_co_ban, tong_thu_nhap, luong_thuc_linh)
    VALUES ('NV001', 9, 2026, 5000000, 5000000, -100000);

    RAISE EXCEPTION '[FAIL - 2.6] Khong chan duoc luong_thuc_linh am!';
EXCEPTION WHEN check_violation OR raise_exception THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 2.6] Da chan dung tien am / sai cong thuc: %', SQLERRM;
END $$;


-- =====================================================================
-- PHAN 3: DOI TUONG SQL RIENG CUA TV7 (CLO2 & CLO3) & KIEM THU
-- =====================================================================

-- 3.1. Ham tra ve bang kiem tra toan ven du lieu cham cong & bang luong
-- Tac gia: To Van Son
CREATE OR REPLACE FUNCTION fn_kiem_tra_toan_ven_bang_luong(
    p_thang SMALLINT,
    p_nam SMALLINT
)
RETURNS TABLE (
    ma_nhan_vien VARCHAR(20),
    ho_ten VARCHAR(150),
    loai_loi VARCHAR(30),
    chi_tiet TEXT
)
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    IF p_thang IS NULL OR p_thang < 1 OR p_thang > 12 THEN
        RAISE EXCEPTION 'Thang khong hop le (%). Gia tri phai trong khoang 1..12.', p_thang;
    END IF;

    IF p_nam IS NULL OR p_nam < 2000 OR p_nam > 2100 THEN
        RAISE EXCEPTION 'Nam khong hop le (%). Gia tri phai trong khoang 2000..2100.', p_nam;
    END IF;

    -- 1. Nhan vien DANG_LAM nhung chua co cham cong thang/nam
    RETURN QUERY
    SELECT nv.ma_nhan_vien,
           nv.ho_ten,
           'THIEU_CHAM_CONG'::VARCHAR(30),
           FORMAT('Nhan vien dang lam viec nhung thieu cham cong thang %s/%s', p_thang, p_nam)
    FROM nhan_vien nv
    WHERE nv.trang_thai = 'DANG_LAM'
      AND NOT EXISTS (
          SELECT 1
          FROM cham_cong cc
          WHERE cc.ma_nhan_vien = nv.ma_nhan_vien
            AND cc.thang = p_thang
            AND cc.nam = p_nam
      );

    -- 2. Nhan vien da co cham cong nhung chua duoc lap bang luong
    RETURN QUERY
    SELECT nv.ma_nhan_vien,
           nv.ho_ten,
           'CHUA_TINH_LUONG'::VARCHAR(30),
           FORMAT('Da co cham cong thang %s/%s nhung chua co phieu luong', p_thang, p_nam)
    FROM nhan_vien nv
    JOIN cham_cong cc
      ON cc.ma_nhan_vien = nv.ma_nhan_vien
     AND cc.thang = p_thang
     AND cc.nam = p_nam
    WHERE NOT EXISTS (
        SELECT 1
        FROM bang_luong bl
        WHERE bl.ma_nhan_vien = nv.ma_nhan_vien
          AND bl.thang = p_thang
          AND bl.nam = p_nam
    );

    -- 3. Phieu luong bi lech cong thuc tong_thu_nhap hoac luong_thuc_linh (> 0.01 do lam tron)
    RETURN QUERY
    SELECT bl.ma_nhan_vien,
           nv.ho_ten,
           'LECH_CONG_THUC'::VARCHAR(30),
           FORMAT(
               'Thang %s/%s: tong_thu_nhap=%.2f (ky vong=%.2f), thuc_linh=%.2f (ky vong=%.2f)',
               p_thang, p_nam,
               bl.tong_thu_nhap,
               (bl.luong_co_ban + bl.tien_tang_ca + bl.tong_phu_cap),
               bl.luong_thuc_linh,
               GREATEST(0, bl.tong_thu_nhap - bl.bao_hiem - bl.thue_tncn - bl.khau_tru_khac)
           )
    FROM bang_luong bl
    JOIN nhan_vien nv
      ON nv.ma_nhan_vien = bl.ma_nhan_vien
    WHERE bl.thang = p_thang
      AND bl.nam = p_nam
      AND (
          ABS(bl.tong_thu_nhap - (bl.luong_co_ban + bl.tien_tang_ca + bl.tong_phu_cap)) > 0.01
          OR ABS(bl.luong_thuc_linh - GREATEST(0, bl.tong_thu_nhap - bl.bao_hiem - bl.thue_tncn - bl.khau_tru_khac)) > 0.01
      );
END;
$$;


-- 3.2. Thu tuc doi soat du lieu luong hang thang (co tham so mac dinh, INOUT, LOOP, EXCEPTION)
-- Tac gia: To Van Son
CREATE OR REPLACE PROCEDURE sp_doi_soat_du_lieu_thang(
    IN p_thang SMALLINT DEFAULT 6,
    IN p_nam SMALLINT DEFAULT 2026,
    INOUT p_so_loi INT DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rec RECORD;
BEGIN
    p_so_loi := 0;

    IF p_thang IS NULL OR p_thang < 1 OR p_thang > 12 THEN
        RAISE EXCEPTION 'Thang doi soat khong hop le: %', p_thang;
    END IF;

    FOR v_rec IN
        SELECT * FROM fn_kiem_tra_toan_ven_bang_luong(p_thang, p_nam)
    LOOP
        p_so_loi := p_so_loi + 1;
        IF p_so_loi <= 10 THEN
            RAISE NOTICE 'Loi #%: [%] % - %',
                p_so_loi, v_rec.loai_loi, v_rec.ma_nhan_vien, v_rec.chi_tiet;
        END IF;
    END LOOP;

    IF p_so_loi = 0 THEN
        RAISE NOTICE 'Doi soat thang %/%: HOP LE (0 loi).', p_thang, p_nam;
    ELSE
        RAISE NOTICE 'Doi soat thang %/%: Phat hien tong cong % loi.', p_thang, p_nam, p_so_loi;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Loi khi chay sp_doi_soat_du_lieu_thang(%, %): %', p_thang, p_nam, SQLERRM;
END;
$$;


-- 3.3. Kiem thu 2 doi tuong cua To Van Son (moi doi tuong >= 2 ca: hop le & vi pham)

-- Test fn_kiem_tra_toan_ven_bang_luong - Ca hop le 1 (thang 6/2026 du lieu day du -> 0 loi)
SELECT COUNT(*) AS so_loi_thang_06_2026
FROM fn_kiem_tra_toan_ven_bang_luong(6::SMALLINT, 2026::SMALLINT);

-- Test fn_kiem_tra_toan_ven_bang_luong - Ca hop le 2 (thang 1/2026 chua lap bang luong -> 30 loi)
SELECT loai_loi, COUNT(*) AS so_luong
FROM fn_kiem_tra_toan_ven_bang_luong(1::SMALLINT, 2026::SMALLINT)
GROUP BY loai_loi;

-- Test fn_kiem_tra_toan_ven_bang_luong - Ca vi pham (thang = 13 -> bi chan)
DO $$
BEGIN
    PERFORM * FROM fn_kiem_tra_toan_ven_bang_luong(13::SMALLINT, 2026::SMALLINT);
    RAISE EXCEPTION '[FAIL - 3.3a] Ham khong chan duoc thang = 13!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN
        RAISE EXCEPTION '%', SQLERRM;
    END IF;
    RAISE NOTICE '[PASS - 3.3a] Ham da chan dung thang khong hop le: %', SQLERRM;
END $$;

-- Test sp_doi_soat_du_lieu_thang - Ca hop le (dung tham so mac dinh 6/2026 -> p_so_loi = 0)
DO $$
DECLARE
    v_so_loi INT;
BEGIN
    CALL sp_doi_soat_du_lieu_thang(6::SMALLINT, 2026::SMALLINT, v_so_loi);
    IF v_so_loi = 0 THEN
        RAISE NOTICE '[PASS - 3.3b] Thu tuc doi soat thang 6/2026 tra ve p_so_loi = 0.';
    ELSE
        RAISE NOTICE '[INFO - 3.3b] Thu tuc doi soat thang 6/2026 phat hien % loi.', v_so_loi;
    END IF;
END $$;

-- Test sp_doi_soat_du_lieu_thang - Ca vi pham (thang = 0 -> bi chan)
DO $$
DECLARE
    v_so_loi INT;
BEGIN
    CALL sp_doi_soat_du_lieu_thang(0::SMALLINT, 2026::SMALLINT, v_so_loi);
    RAISE EXCEPTION '[FAIL - 3.3c] Thu tuc khong chan duoc thang = 0!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN
        RAISE EXCEPTION '%', SQLERRM;
    END IF;
    RAISE NOTICE '[PASS - 3.3c] Thu tuc da chan dung thang = 0: %', SQLERRM;
END $$;


-- =====================================================================
-- PHAN 4: KIEM THU TICH HOP TV3 (VIEWS), TV5 (FUNCTIONS), TV4 (PROCEDURES)
-- =====================================================================

-- 4.1. [TV3 - Views & Materialized View]
-- Ca 1 (Hop le): Truy van VIEW thuong v_phieu_luong_chi_tiet (thang 6/2026 -> 30 dong)
SELECT COUNT(*) AS so_dong_v_phieu_luong_thang_06
FROM v_phieu_luong_chi_tiet
WHERE thang = 6 AND nam = 2026;

-- Ca 2 (Hop le): Lam moi va truy van MATERIALIZED VIEW mv_bao_cao_quy_luong_thang
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_bao_cao_quy_luong_thang;
SELECT nam, thang, tong_so_nhan_vien, tong_quy_thu_nhap, tong_chi_tra_thuc_te
FROM mv_bao_cao_quy_luong_thang;


-- 4.2. [TV5 - Functions (Trong tam DT09)]
-- a) fn_lay_tham_so:
-- Ca hop le: Lay LUONG_CO_SO vao ngay 2026-06-30 (= 2340000)
SELECT fn_lay_tham_so('LUONG_CO_SO', DATE '2026-06-30') AS luong_co_so_hien_hanh;

-- Ca vi pham: Ma tham so khong ton tai -> Bi chan boi no_data_found
DO $$
BEGIN
    PERFORM fn_lay_tham_so('MA_KHONG_TON_TAI', DATE '2026-06-30');
    RAISE EXCEPTION '[FAIL - 4.2a] Ham khong chan duoc ma tham so sai!';
EXCEPTION WHEN no_data_found THEN
    RAISE NOTICE '[PASS - 4.2a] fn_lay_tham_so da chan dung ma khong ton tai: %', SQLERRM;
END $$;

-- b) fn_tinh_thue_tncn:
-- Ca hop le: Thu nhap tinh thue 30.000.000 -> 4.350.000
SELECT fn_tinh_thue_tncn(30000000, DATE '2026-06-30') AS thue_ham_30tr,
       4350000 AS thue_tinh_tay_30tr;

-- Ca bien/am: Thu nhap tinh thue <= 0 -> Tra ve 0
SELECT fn_tinh_thue_tncn(0, DATE '2026-06-30') AS thue_0,
       fn_tinh_thue_tncn(-500000, DATE '2026-06-30') AS thue_am;

-- c) fn_tinh_luong & fn_luong_thuc_linh:
-- Ca hop le: Tinh luong chi tiet cho >= 5 nhan vien dai dien cac ngach bac (thang 1/2026)
SELECT f.ma_nhan_vien,
       f.luong_co_ban,
       f.tien_tang_ca,
       f.tong_phu_cap,
       f.tong_thu_nhap,
       f.bao_hiem,
       f.thu_nhap_tinh_thue,
       f.thue_tncn,
       f.luong_thuc_linh
FROM unnest(ARRAY['NV001', 'NV002', 'NV003', 'NV005', 'NV006']) AS ds(ma_nv)
CROSS JOIN LATERAL fn_tinh_luong(ds.ma_nv, 1, 2026, 0, 0) AS f
ORDER BY f.ma_nhan_vien;

-- Ca vi pham: Ma nhan vien khong ton tai -> Bi chan boi no_data_found
DO $$
BEGIN
    PERFORM * FROM fn_tinh_luong('NV_KHONG_TON_TAI', 1, 2026);
    RAISE EXCEPTION '[FAIL - 4.2c] Ham khong chan duoc nhan vien khong ton tai!';
EXCEPTION WHEN no_data_found THEN
    RAISE NOTICE '[PASS - 4.2c] fn_tinh_luong da chan dung ma NV khong ton tai: %', SQLERRM;
END $$;


-- 4.3. [TV4 - Procedures]
-- a) sp_them_nhan_vien:
-- Ca hop le: Them NV_TEST_TV4 bang tham so DEFAULT, sau do don sach
DO $$
DECLARE
    v_tb TEXT;
    v_id_ngach BIGINT;
BEGIN
    SELECT id_ngach_bac INTO v_id_ngach FROM ngach_bac LIMIT 1;
    CALL sp_them_nhan_vien('NV_TEST_TV4', 'Tran Van Test TV4', DATE '2026-01-10', v_id_ngach, v_tb, DATE '1999-03-15', 'NAM', 'tv4_test@example.com');
    DELETE FROM nhan_vien WHERE ma_nhan_vien = 'NV_TEST_TV4';
    RAISE NOTICE '[PASS - 4.3a1] sp_them_nhan_vien hop le: %', v_tb;
END $$;

-- Ca vi pham: ngay_sinh >= ngay_vao_lam -> Bi chan
DO $$
DECLARE
    v_tb TEXT;
    v_id_ngach BIGINT;
BEGIN
    SELECT id_ngach_bac INTO v_id_ngach FROM ngach_bac LIMIT 1;
    CALL sp_them_nhan_vien('NV_TEST_ERR', 'Loi Ngay Sinh', DATE '2026-01-10', v_id_ngach, v_tb, DATE '2027-01-01');
    RAISE EXCEPTION '[FAIL - 4.3a2] sp_them_nhan_vien khong chan duoc ngay sinh sai!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.3a2] sp_them_nhan_vien da chan dung loi: %', SQLERRM;
END $$;

-- b) sp_cap_nhat_cham_cong:
-- Ca hop le: Cham cong thang 7/2026 cho NV001, sau do xoa sach
DO $$
DECLARE
    v_id_cc BIGINT := NULL;
BEGIN
    CALL sp_cap_nhat_cham_cong('NV001', 7::SMALLINT, 2026::SMALLINT, 24.0, 1.0, 4.0, 'Test TV4', v_id_cc);
    DELETE FROM cham_cong WHERE id_cham_cong = v_id_cc;
    RAISE NOTICE '[PASS - 4.3b1] sp_cap_nhat_cham_cong hop le (id=%).', v_id_cc;
END $$;

-- Ca vi pham: Tong ngay cong + nghi > 31 -> Bi chan
DO $$
DECLARE
    v_id_cc BIGINT := NULL;
BEGIN
    CALL sp_cap_nhat_cham_cong('NV001', 7::SMALLINT, 2026::SMALLINT, 28.0, 5.0, 0, NULL, v_id_cc);
    RAISE EXCEPTION '[FAIL - 4.3b2] sp_cap_nhat_cham_cong khong chan duoc tong ngay > 31!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.3b2] sp_cap_nhat_cham_cong da chan dung loi: %', SQLERRM;
END $$;

-- c) sp_tinh_luong_thang & sp_chot_trang_thai_bang_luong:
-- Ca hop le: Tinh luong thang 5/2026 cho NV001, duyet NHAP -> DA_DUYET -> DA_THANH_TOAN (tu rollback giu sach DB)
DO $$
DECLARE
    v_so_nv INT;
    v_quy NUMERIC(18,2);
    v_so_cap_nhat INT;
BEGIN
    CALL sp_tinh_luong_thang(5::SMALLINT, 2026::SMALLINT, v_so_nv, v_quy, 'NV001', 0);
    CALL sp_chot_trang_thai_bang_luong(5::SMALLINT, 2026::SMALLINT, 'DA_DUYET', v_so_cap_nhat, 'NV001');
    CALL sp_chot_trang_thai_bang_luong(5::SMALLINT, 2026::SMALLINT, 'DA_THANH_TOAN', v_so_cap_nhat, 'NV001');
    RAISE NOTICE '[PASS - 4.3c1] sp_tinh_luong_thang & sp_chot_trang_thai hop le (so_nv=%, quy=%).', v_so_nv, v_quy;
    RAISE EXCEPTION '__CLEAN_ROLLBACK__';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM <> '__CLEAN_ROLLBACK__' THEN
        RAISE EXCEPTION '%', SQLERRM;
    END IF;
END $$;

-- Ca vi pham 1: sp_tinh_luong_thang voi thang = 13 -> Bi chan
DO $$
DECLARE
    v_so_nv INT;
    v_quy NUMERIC(18,2);
BEGIN
    CALL sp_tinh_luong_thang(13::SMALLINT, 2026::SMALLINT, v_so_nv, v_quy, 'NV001', 0);
    RAISE EXCEPTION '[FAIL - 4.3c2] sp_tinh_luong_thang khong chan duoc thang = 13!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.3c2] sp_tinh_luong_thang da chan dung thang = 13: %', SQLERRM;
END $$;

-- Ca vi pham 2: sp_chot_trang_thai_bang_luong nhay coc NHAP -> DA_THANH_TOAN -> Bi chan
DO $$
DECLARE
    v_so_cap_nhat INT;
BEGIN
    CALL sp_chot_trang_thai_bang_luong(6::SMALLINT, 2026::SMALLINT, 'DA_THANH_TOAN', v_so_cap_nhat, 'NV001');
    RAISE EXCEPTION '[FAIL - 4.3c3] sp_chot_trang_thai khong chan duoc nhay coc trang thai!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.3c3] sp_chot_trang_thai da chan dung nhay coc NHAP -> DA_THANH_TOAN: %', SQLERRM;
END $$;


-- 4.4. [TV6 - Triggers (06_triggers.sql)]
-- a) trg_cc_kiem_tra (BEFORE INSERT OR UPDATE tren cham_cong):
-- Ca hop le: Cham cong thang 7/2026 cho NV001 (tu rollback)
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 7, 2026, 22, 1, 4);
    RAISE NOTICE '[PASS - 4.4a1] trg_cc_kiem_tra cho phep cham cong hop le.';
    RAISE EXCEPTION '__CLEAN_ROLLBACK__';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM <> '__CLEAN_ROLLBACK__' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
END $$;

-- Ca vi pham: Thang 2/2027 chi co 28 ngay nhung nhap tong 30 ngay -> Bi chan
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 2, 2027, 25, 5, 0);
    RAISE EXCEPTION '[FAIL - 4.4a2] trg_cc_kiem_tra khong chan duoc tong ngay > so ngay thang 2!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.4a2] trg_cc_kiem_tra da chan dung: %', SQLERRM;
END $$;

-- b) trg_bl_1_bao_ve_khoa (BEFORE UPDATE tren bang_luong - OLD/NEW):
-- Ca vi pham: Nhay coc tu NHAP len DA_THANH_TOAN -> Bi chan
DO $$
BEGIN
    UPDATE bang_luong
    SET trang_thai = 'DA_THANH_TOAN'
    WHERE ma_nhan_vien = 'NV001' AND thang = 6 AND nam = 2026;
    RAISE EXCEPTION '[FAIL - 4.4b] trg_bl_1_bao_ve_khoa khong chan duoc nhay coc trang thai!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.4b] trg_bl_1_bao_ve_khoa da chan dung: %', SQLERRM;
END $$;

-- c) trg_bl_2_kiem_tra_cong_thuc (BEFORE INSERT OR UPDATE tren bang_luong):
-- Ca vi pham: tong_thu_nhap sai lech so voi luong_co_ban + tien_tang_ca + tong_phu_cap -> Bi chan
DO $$
BEGIN
    INSERT INTO bang_luong (
        ma_nhan_vien, thang, nam, luong_co_ban, tien_tang_ca, tong_phu_cap,
        tong_thu_nhap, bao_hiem, thue_tncn, khau_tru_khac, luong_thuc_linh
    ) VALUES (
        'NV001', 5, 2026, 4000000, 500000, 500000,
        9999999, 0, 0, 0, 9999999
    );
    RAISE EXCEPTION '[FAIL - 4.4c] trg_bl_2_kiem_tra_cong_thuc khong chan duoc sai cong thuc!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.4c] trg_bl_2_kiem_tra_cong_thuc da chan dung: %', SQLERRM;
END $$;

-- d) trg_bl_3_chan_xoa (BEFORE DELETE tren bang_luong - OLD):
-- Ca vi pham: Duyet tam phieu luong thang 6/2026 roi thu DELETE -> Bi chan
DO $$
BEGIN
    UPDATE bang_luong SET trang_thai = 'DA_DUYET'
    WHERE ma_nhan_vien = 'NV001' AND thang = 6 AND nam = 2026;

    DELETE FROM bang_luong
    WHERE ma_nhan_vien = 'NV001' AND thang = 6 AND nam = 2026;

    RAISE EXCEPTION '[FAIL - 4.4d] trg_bl_3_chan_xoa khong chan duoc xoa phieu DA_DUYET!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.4d] trg_bl_3_chan_xoa da chan dung xoa phieu da duyet: %', SQLERRM;
END $$;

-- e) trg_bl_4_nhat_ky (AFTER INSERT OR UPDATE OR DELETE tren bang_luong):
-- Ca hop le: Them phieu luong hop le thang 5/2026 -> tu dong ghi vao nhat_ky_bang_luong (tu rollback)
DO $$
DECLARE
    v_dem INT;
BEGIN
    INSERT INTO bang_luong (
        ma_nhan_vien, thang, nam, luong_co_ban, tien_tang_ca, tong_phu_cap,
        tong_thu_nhap, bao_hiem, thue_tncn, khau_tru_khac, luong_thuc_linh
    ) VALUES (
        'NV001', 5, 2026, 4000000, 500000, 500000,
        5000000, 420000, 0, 0, 4580000
    );

    SELECT COUNT(*) INTO v_dem
    FROM nhat_ky_bang_luong
    WHERE ma_nhan_vien = 'NV001' AND thang = 5 AND nam = 2026 AND hanh_dong = 'THEM';

    IF v_dem = 0 THEN
        RAISE EXCEPTION '[FAIL - 4.4e] trg_bl_4_nhat_ky khong ghi log khi INSERT!';
    END IF;
    RAISE NOTICE '[PASS - 4.4e] trg_bl_4_nhat_ky da ghi log tu dong (% dong).', v_dem;
    RAISE EXCEPTION '__CLEAN_ROLLBACK__';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM <> '__CLEAN_ROLLBACK__' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
END $$;

-- f) trg_nv_cap_nhat (BEFORE UPDATE tren nhan_vien - OLD/NEW):
-- Ca vi pham: Chuyen NV001 sang DA_NGHI roi thu doi lai DANG_LAM -> Bi chan
DO $$
BEGIN
    UPDATE nhan_vien SET trang_thai = 'DA_NGHI' WHERE ma_nhan_vien = 'NV001';
    UPDATE nhan_vien SET trang_thai = 'DANG_LAM' WHERE ma_nhan_vien = 'NV001';
    RAISE EXCEPTION '[FAIL - 4.4f] trg_nv_cap_nhat khong chan duoc khoi phuc tu DA_NGHI!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.4f] trg_nv_cap_nhat da chan dung: %', SQLERRM;
END $$;

-- g) trg_nvpc_kiem_tra (BEFORE INSERT OR UPDATE tren nhan_vien_phu_cap):
-- Ca vi pham: Gan phu cap trung khoang thoi gian dang hieu luc -> Bi chan
DO $$
DECLARE
    v_id_pc BIGINT;
BEGIN
    SELECT id_phu_cap INTO v_id_pc
    FROM nhan_vien_phu_cap
    WHERE ma_nhan_vien = 'NV001'
    LIMIT 1;

    INSERT INTO nhan_vien_phu_cap (ma_nhan_vien, id_phu_cap, ngay_bat_dau, gia_tri_ap_dung)
    VALUES ('NV001', v_id_pc, DATE '2026-03-01', 500000);

    RAISE EXCEPTION '[FAIL - 4.4g] trg_nvpc_kiem_tra khong chan duoc phu cap trung khoang thoi gian!';
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '[FAIL%' THEN RAISE EXCEPTION '%', SQLERRM; END IF;
    RAISE NOTICE '[PASS - 4.4g] trg_nvpc_kiem_tra da chan dung trung thoi gian: %', SQLERRM;
END $$;


-- =====================================================================
-- PHAN 5: QUY TRINH KIEM CHUNG SAO LUU & PHUC HOI (CHAY TREN TERMINAL)
-- =====================================================================
-- 1. Sao luu CSDL nhom5_dt09 thanh tep Custom (.backup):
--    pg_dump -U postgres -d nhom5_dt09 -Fc -f backup/Nhom05_DT09.backup
--
-- 2. Tao CSDL rong va phuc hoi de kiem chung:
--    createdb -U postgres nhom5_dt09_restore
--    pg_restore -U postgres -d nhom5_dt09_restore backup/Nhom05_DT09.backup
--
-- 3. Kiem tra so bang va so dong sau khi phuc hoi phai khop 100% voi nhom5_dt09.

SELECT 'Hoan tat chay 07_tests.sql (Phan 1 - Phan 3)' AS trang_thai;
