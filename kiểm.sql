WITH du_lieu_tinh_tay AS (
    SELECT *
    FROM (VALUES
        ('NV002', 'Tran Quoc Bao',       5110655.00::NUMERIC),
        ('NV003', 'Le Thu Ha',           5831062.50::NUMERIC),
        ('NV005', 'Hoang Ngoc Lan',      8261612.50::NUMERIC),
        ('NV006', 'Vo Thanh Nam',        9782200.00::NUMERIC),
        ('NV007', 'Dang Phuong Linh',    4603865.00::NUMERIC)
    ) AS t(ma_nhan_vien, ho_ten, luong_tinh_tay)
)
SELECT
    d.ma_nhan_vien,
    d.ho_ten,

    kq.luong_co_ban,
    kq.tien_tang_ca,
    kq.tong_phu_cap,
    kq.tong_thu_nhap,
    kq.bao_hiem,
    kq.thu_nhap_tinh_thue,
    kq.thue_tncn,
    kq.khau_tru_khac,

    d.luong_tinh_tay,
    kq.luong_thuc_linh AS luong_theo_ham,

    ROUND(
        kq.luong_thuc_linh - d.luong_tinh_tay,
        2
    ) AS chenh_lech,

    CASE
        WHEN ROUND(
            kq.luong_thuc_linh - d.luong_tinh_tay,
            2
        ) = 0
        THEN 'KHOP'
        ELSE 'KHONG KHOP'
    END AS ket_qua_doi_chieu

FROM du_lieu_tinh_tay d

CROSS JOIN LATERAL fn_tinh_luong(
    d.ma_nhan_vien,
    6,
    2026,
    0,
    0
) AS kq

ORDER BY d.ma_nhan_vien;

ROLLBACK;
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;