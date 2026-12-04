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

-- [Ca vi pham 1] so_ngay_cong = 35 > 31 (vi pham ck_cham_cong_ngay_cong)
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 8, 2026, 35, 0, 0);

    RAISE EXCEPTION '[FAIL - 2.2b] Khong chan duoc so_ngay_cong > 31!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS - 2.2b] Da chan dung CHECK so_ngay_cong > 31: %', SQLERRM;
END $$;

-- [Ca vi pham 2] Tong so_ngay_cong + so_ngay_nghi = 35 > 31 (ck_cham_cong_tong_ngay)
DO $$
BEGIN
    INSERT INTO cham_cong (ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca)
    VALUES ('NV001', 8, 2026, 20, 15, 0);

    RAISE EXCEPTION '[FAIL - 2.2c] Khong chan duoc tong ngay > 31!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS - 2.2c] Da chan dung CHECK tong ngay > 31: %', SQLERRM;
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
-- [Ca vi pham] luong_thuc_linh < 0
DO $$
BEGIN
    INSERT INTO bang_luong (ma_nhan_vien, thang, nam, luong_co_ban, tong_thu_nhap, luong_thuc_linh)
    VALUES ('NV001', 9, 2026, 5000000, 5000000, -100000);

    RAISE EXCEPTION '[FAIL - 2.6] Khong chan duoc luong_thuc_linh am!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS - 2.6] Da chan dung CHECK tien >= 0: %', SQLERRM;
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
-- PHAN 4: KHUNG CHO TICH HOP TV3, TV4, TV5, TV6 (SE MO KHI MERGE MAIN)
-- =====================================================================

-- [TV3 - Views & Materialized View]
-- SELECT * FROM v_... LIMIT 10;
-- REFRESH MATERIALIZED VIEW mv_...;
-- SELECT * FROM mv_... LIMIT 10;

-- [TV5 - Functions (Trong tam DT09: Thue luy tien & Thuc linh + doi chieu >= 5 NV)]
-- Ca hop le & Ca vi pham cho tung ham cua TV5.

-- [TV4 - Procedures]
-- Ca hop le & Ca vi pham cho tung thu tuc cua TV4.

-- [TV6 - Triggers]
-- Ca hop le & Ca vi pham cho tung trigger (INSERT, UPDATE, DELETE; BEFORE, AFTER).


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
