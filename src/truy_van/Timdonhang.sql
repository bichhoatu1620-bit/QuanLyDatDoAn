/* =============================================================
   TIMDONHANG.SQL — TRUY VAN TIM KIEM: MON AN, DON HANG, THONG KE
   (Bo sung cho bai tap lon He thong dat do an online)
   Chay sau: B3_CreateDatabase.sql + B4_InsertDemoData.sql
   File CHI DOC du lieu (SELECT), khong ghi/sua bang.
   Gom 3 nhom:
     A. Tim mon an (chuc nang 1, 2)
     B. Tim don hang theo ngay/thang/nam (chuc nang 3)
     C. Thong ke tim kiem (chuc nang 4, 5, 6, 7)
   Moi cau ghi: MUC DICH - GIAI THICH - KET QUA MONG DOI
   ============================================================= */

USE QuanLyDatDoAn;
GO

/* =============================================================
   NHOM A: TIM MON AN
   ============================================================= */

/* ---------------------------------------------------------
Cau A1 — Danh sach mon DANG BAN theo tung nha hang (chuc nang 1)
Muc dich : khach xem thuc con mon nao dang ban.
Giai thich: JOIN MonAn - NhaHang, loc TrangThai = N'Còn bán'.
Ket qua  : 33 dong; khong co MM007/MM015/MM024 (Ngung ban).
--------------------------------------------------------- */
SELECT nh.MaNH, nh.TenNH, m.MaMon, m.TenMon, m.LoaiMon, m.DonGia
FROM NhaHang AS nh
INNER JOIN MonAn AS m ON m.MaNH = nh.MaNH
WHERE m.TrangThai = N'Còn bán'
ORDER BY nh.MaNH, m.MaMon;
GO

/* ---------------------------------------------------------
Cau A2 — Tim mon theo TEN (chuc nang 2a)
Muc dich : nho mot phan ten van tim ra mon.
Giai thich: LIKE N'%tu khoa%'; @TuKhoa la tham so nhap vao.
Ket qua  : nhap N'phở' -> MM005, MM006, MM007;
           nhap N'bún' -> MM009, MM010, MM017, MM018, MM019.
--------------------------------------------------------- */
DECLARE @TuKhoa NVARCHAR(100) = N'phở';

SELECT m.MaMon, m.TenMon, m.LoaiMon, m.DonGia, m.TrangThai, nh.TenNH
FROM MonAn AS m
INNER JOIN NhaHang AS nh ON nh.MaNH = m.MaNH
WHERE m.TenMon LIKE N'%' + @TuKhoa + N'%'
ORDER BY m.MaMon;
GO

/* ---------------------------------------------------------
Cau A3 — Tim mon theo LOAI mon (chuc nang 2b)
Muc dich : loc theo Mon chinh / Do uong / An vat / Trang mieng.
Ket qua  : nhap N'Đồ uống' -> MM004, MM008, MM012, MM016, MM020,
           MM025, MM026, MM029, MM031.
--------------------------------------------------------- */
DECLARE @Loai NVARCHAR(50) = N'Đồ uống';

SELECT m.MaMon, m.TenMon, m.DonGia, m.TrangThai, nh.TenNH
FROM MonAn AS m
INNER JOIN NhaHang AS nh ON nh.MaNH = m.MaNH
WHERE m.LoaiMon = @Loai
ORDER BY nh.MaNH, m.MaMon;
GO

/* ---------------------------------------------------------
Cau A4 — Tim mon theo NHANG HANG (chuc nang 2c)
Muc dich : xem toan bo mon (ke ca ngung ban) cua mot nha hang.
Ket qua  : nhap N'NH006' -> MM021, MM022, MM023, MM024.
--------------------------------------------------------- */
DECLARE @MaNH CHAR(5) = N'NH006';

SELECT m.MaMon, m.TenMon, m.LoaiMon, m.DonGia, m.TrangThai
FROM MonAn AS m
WHERE m.MaNH = @MaNH
ORDER BY m.MaMon;
GO

/* =============================================================
   NHOM B: TIM DON HANG
   ============================================================= */

/* ---------------------------------------------------------
Cau B1 — Tim don theo NGAY cu the (chuc nang 3a)
Muc dich : tra cuu don phat sinh trong mot ngay.
Giai thich: so sanh phan ngay cua NgayDat.
Ket qua  : '2026-12-09' -> DH012; '2026-12-15' -> DH018 (Cho xac nhan).
--------------------------------------------------------- */
DECLARE @Ngay DATE = '20261209';

SELECT dh.MaDon, dh.NgayDat, kh.TenKH, nh.TenNH, dh.TrangThai
FROM DonHang AS dh
INNER JOIN KhachHang AS kh ON kh.MaKH = dh.MaKH
INNER JOIN NhaHang   AS nh ON nh.MaNH = dh.MaNH
WHERE CAST(dh.NgayDat AS DATE) = @Ngay
ORDER BY dh.NgayDat;
GO

/* ---------------------------------------------------------
Cau B2 — Tim don theo THANG va NAM (chuc nang 3b)
Muc dich : liet ke don trong bao cao thang.
Giai thich: MONTH(), YEAR() tren NgayDat.
Ket qua  : thang 12/2026 -> 11 don (DH011, DH012, DH013..DH020, DH024).
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT dh.MaDon, dh.NgayDat, kh.TenKH, nh.TenNH, dh.TrangThai
FROM DonHang AS dh
INNER JOIN KhachHang AS kh ON kh.MaKH = dh.MaKH
INNER JOIN NhaHang   AS nh ON nh.MaNH = dh.MaNH
WHERE MONTH(dh.NgayDat) = @Thang
  AND YEAR(dh.NgayDat)  = @Nam
ORDER BY dh.NgayDat;
GO

/* ---------------------------------------------------------
Cau B3 — Tim don theo NAM (chuc nang 3c)
Muc dich : tong hop don theo nam.
Ket qua  : 2025 -> DH001, DH002, DH021; 2026 -> 21 don con lai.
--------------------------------------------------------- */
DECLARE @Nam INT = 2026;

SELECT YEAR(dh.NgayDat) AS Nam, dh.MaDon, dh.NgayDat, dh.TrangThai
FROM DonHang AS dh
WHERE YEAR(dh.NgayDat) = @Nam
ORDER BY dh.NgayDat;
GO

/* ---------------------------------------------------------
Cau B4 — Don kem chi tiet mon va thanh tien (JOIN 5 bang)
Muc dich : xem mot don gom nhung mon gi, tong bao nhieu tien.
Giai thich: LEFT JOIN de don chua co van hien thi (tien = 0).
Ket qua  : 24 dong don; DH001 tam tinh 105.000.
--------------------------------------------------------- */
SELECT dh.MaDon, dh.TrangThai, m.TenMon,
       ct.SoLuong, ct.DonGia,
       ct.SoLuong * ct.DonGia AS ThanhTien
FROM DonHang AS dh
LEFT JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
LEFT JOIN MonAn AS m ON m.MaMon = ct.MaMon
ORDER BY dh.MaDon, ct.MaMon;
GO

/* =============================================================
   NHOM C: THONG KE TIM KIEM
   ============================================================= */

/* ---------------------------------------------------------
Cau C1 — Mon dat NHIEU NHAT trong thang (chuc nang 4)
Muc dich : phat hien mon ban chay.
Giai thich: GROUP BY mon, SUM(SoLuong) giam dan;
            TOP 1 WITH TIES giu ca mon hoa ngoi dau.
Ket qua  : thang 12/2026 -> MM018, MM020, MM026 cung SL = 2.
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT TOP 1 WITH TIES
       m.MaMon, m.TenMon, nh.TenNH, SUM(ct.SoLuong) AS TongSoLuong
FROM DonHang AS dh
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
INNER JOIN MonAn AS m           ON m.MaMon  = ct.MaMon
INNER JOIN NhaHang AS nh        ON nh.MaNH  = m.MaNH
WHERE MONTH(dh.NgayDat) = @Thang AND YEAR(dh.NgayDat) = @Nam
GROUP BY m.MaMon, m.TenMon, nh.TenNH
ORDER BY SUM(ct.SoLuong) DESC;
GO

/* ---------------------------------------------------------
Cau C2 — Mon KHONG duoc dat trong thang (chuc nang 5)
Muc dich : mon ton chua ban duoc trong ky.
Giai thich: LEFT JOIN chi tiet/don (loc thang trong JOIN);
            WHERE ct.MaMon IS NULL = khong co dong khop.
Ket qua  : thang 12/2026 -> 21 mon (gom MM029..MM036).
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT m.MaMon, m.TenMon, nh.TenNH, m.TrangThai
FROM MonAn AS m
INNER JOIN NhaHang AS nh ON nh.MaNH = m.MaNH
LEFT JOIN ChiTietDonHang AS ct ON ct.MaMon = m.MaMon
LEFT JOIN DonHang AS dh ON dh.MaDon = ct.MaDon
                       AND MONTH(dh.NgayDat) = @Thang
                       AND YEAR(dh.NgayDat)  = @Nam
WHERE dh.MaDon IS NULL
ORDER BY m.MaMon;
GO

/* ---------------------------------------------------------
Cau C3 — Doanh thu theo THANG tung nha hang (chuc nang 6a)
Muc dich : bao cao doanh thu thang; chi don Hoan thanh.
Giai thich: GROUP BY Nam, Thang, MaNH; SUM(SoLuong * DonGia).
Ket qua  : 2026-12: NH005 = 101.000, NH006 = 153.000.
--------------------------------------------------------- */
SELECT YEAR(dh.NgayDat) AS Nam, MONTH(dh.NgayDat) AS Thang,
       nh.MaNH, nh.TenNH, SUM(ct.SoLuong * ct.DonGia) AS DoanhThu
FROM DonHang AS dh
INNER JOIN NhaHang AS nh        ON nh.MaNH  = dh.MaNH
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
WHERE dh.TrangThai = N'Hoàn thành'
GROUP BY YEAR(dh.NgayDat), MONTH(dh.NgayDat), nh.MaNH, nh.TenNH
ORDER BY Nam, Thang, nh.MaNH;
GO

/* ---------------------------------------------------------
Cau C4 — Doanh thu theo NAM tung nha hang (chuc nang 6b)
Muc dich : so sanh kinh doanh giua cac nam.
Ket qua  : 2025: NH001 105.000, NH002 56.000;
           2026: tong NH001..NH007 = 970.000.
--------------------------------------------------------- */
SELECT YEAR(dh.NgayDat) AS Nam, nh.MaNH, nh.TenNH,
       SUM(ct.SoLuong * ct.DonGia) AS DoanhThuNam
FROM DonHang AS dh
INNER JOIN NhaHang AS nh        ON nh.MaNH  = dh.MaNH
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
WHERE dh.TrangThai = N'Hoàn thành'
GROUP BY YEAR(dh.NgayDat), nh.MaNH, nh.TenNH
ORDER BY Nam, nh.MaNH;
GO

/* ---------------------------------------------------------
Cau C5 — Khach dat NHIEU DON nhat trong thang (chuc nang 7)
Muc dich : tim khach hang tich cuc trong ky.
Giai thich: GROUP BY khach, COUNT(MaDon) giam dan, TOP 1 WITH TIES.
Ket qua  : thang 12/2026 moi khach 1 don (11 khach, WITH TIES hien het).
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT TOP 1 WITH TIES
       kh.MaKH, kh.TenKH, kh.SoDienThoai, COUNT(dh.MaDon) AS SoDon
FROM KhachHang AS kh
INNER JOIN DonHang AS dh ON dh.MaKH = kh.MaKH
WHERE MONTH(dh.NgayDat) = @Thang AND YEAR(dh.NgayDat) = @Nam
GROUP BY kh.MaKH, kh.TenKH, kh.SoDienThoai
ORDER BY COUNT(dh.MaDon) DESC;
GO
