-- =====================================================================
-- DE TAI 09: TINH LUONG NHAN VIEN - NHOM 5
-- FILE: 07_tests.sql - Kiem thu toan he thong (CLO1 - CLO4)
-- Tac gia: To Van Son
-- Luu y: Cac ca kiem thu vi pham duoc boc trong khoi DO $$ ... EXCEPTION
--        de script chay tuan tu tu dau den cuoi khong bi ngat giua chung.
-- =====================================================================

-- =====================================================================
-- PHAN 1: KIEM TRA LUOC DO & DU LIEU MAU (CLO1)
-- Muc tieu: >= 6 bang; bang danh muc >= 20 dong; bang giao dich >= 200 dong
-- =====================================================================
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- [CHO TV1 & TV2 CHOT TEN BANG] Dem so dong tung bang:
-- SELECT 'nhan_vien' AS ten_bang, COUNT(*) AS so_dong FROM nhan_vien
-- UNION ALL
-- SELECT 'cham_cong', COUNT(*) FROM cham_cong
-- UNION ALL
-- SELECT 'bang_luong', COUNT(*) FROM bang_luong;


-- =====================================================================
-- PHAN 2: KIEM TRA TRUY VAN & KHUNG NHIN (CLO1)
-- Muc tieu: Kiem tra View thuong va Materialized View hoat dong dung
-- =====================================================================
-- [CHO TV3 CHOT TEN VIEW]
-- SELECT * FROM v_... LIMIT 10;
-- REFRESH MATERIALIZED VIEW mv_...;
-- SELECT * FROM mv_... LIMIT 10;


-- =====================================================================
-- PHAN 3: KIEM TRA HAM (FUNCTION - CLO3 - TRONG TAM DT09)
-- Moi ham >= 2 ca: 1 ca hop le + 1 ca vi pham / bien
-- Kem doi chieu ket qua tinh tay cho >= 5 nhan vien
-- =====================================================================

-- 3.1. Ham tinh thue TNCN luy tien tung phan
-- Ca 1 (Hop le): Thu nhap tinh thue > 0 (VD: 15.000.000) -> Tra ve dung bac thue
-- Ca 2 (Bien/Vi pham): Thu nhap tinh thue <= 0 hoac am -> Tra ve 0 hoac bao loi
DO $$
BEGIN
    -- Thay ten ham cua TV5 vao day:
    -- PERFORM fn_tinh_thue_luy_tien(-1000000);
    RAISE NOTICE '[INFO] San sang test fn_tinh_thue_luy_tien';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[PASS - Da chan dung loi]: %', SQLERRM;
END $$;

-- 3.2. Ham tinh luong thuc linh & doi chieu >= 5 nhan vien
-- [CHO TV5 CHOT TEN HAM]


-- =====================================================================
-- PHAN 4: KIEM TRA THU TUC (PROCEDURE - CLO2)
-- Moi thu tuc >= 2 ca: 1 ca hop le + 1 ca vi pham
-- =====================================================================

-- 4.1. Thu tuc lap bang luong thang
-- Ca 1 (Hop le): CALL sp_lap_bang_luong_thang(11, 2026);
-- Ca 2 (Vi pham): Thang khong hop le (thang = 13) hoac thang da khoa so
DO $$
BEGIN
    -- CALL sp_lap_bang_luong_thang(13, 2026);
    RAISE NOTICE '[INFO] San sang test sp_lap_bang_luong_thang';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[PASS - Thu tuc da chan dung loi]: %', SQLERRM;
END $$;


-- =====================================================================
-- PHAN 5: KIEM TRA BAY SU KIEN (TRIGGER - CLO4)
-- Moi trigger >= 2 ca: 1 ca hop le + 1 ca vi pham
-- =====================================================================

-- 5.1. Trigger kiem tra cham cong (BEFORE INSERT/UPDATE)
-- Ca 1 (Hop le): So ngay cong trong [0..31], gio tang ca hop le -> Thanh cong
-- Ca 2 (Vi pham): So ngay cong > 31 hoac am -> Bi chan boi RAISE EXCEPTION
DO $$
BEGIN
    -- INSERT INTO cham_cong (...) VALUES (...);
    RAISE NOTICE '[INFO] San sang test trigger cham_cong';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[PASS - Trigger da chan dung vi pham]: %', SQLERRM;
END $$;

-- 5.2. Trigger bao ve bang luong da chot (BEFORE UPDATE/DELETE)
-- Ca 1 (Hop le): Sua/xoa bang luong chua khoa so -> Thanh cong
-- Ca 2 (Vi pham): Sua/xoa bang luong da khoa so -> Bi chan
DO $$
BEGIN
    -- UPDATE bang_luong SET ... WHERE ...;
    RAISE NOTICE '[INFO] San sang test trigger bao ve bang_luong';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[PASS - Trigger da chan sua/xoa bang luong da chot]: %', SQLERRM;
END $$;


-- =====================================================================
-- PHAN 6: KIEM TRA DOI SOAT TONG THE SAU KHI CHAY TEST
-- =====================================================================
SELECT 'Hoan tat chay kich ban kiem thu 07_tests.sql' AS trang_thai;
