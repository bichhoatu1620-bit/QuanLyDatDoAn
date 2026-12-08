/* ############################################################################
   PHAN 3 (B5) — TRUY VAN CO BAN + TRUY VAN THONG KE, NHOM, TONG HOP
   Nguon: B5_Queries.sql
   ############################################################################ */


/* =============================================================
   BÀI TẬP LỚN CƠ SỞ DỮ LIỆU — HỆ THỐNG ĐẶT ĐỒ ĂN ONLINE
   B5: TRUY VẤN CƠ BẢN + TRUY VẤN THỐNG KÊ, NHÓM, TỔNG HỢP
   Chạy sau: B3_CreateDatabase.sql + B4_InsertDemoData.sql
   Quy ước mỗi câu: MỤC ĐÍCH – GIẢI THÍCH – KẾT QUẢ MONG ĐỢI
   Kỹ thuật dùng: SELECT, WHERE, LIKE, JOIN, GROUP BY,
                  COUNT/SUM/MIN/MAX/AVG, HAVING, TOP 1 WITH TIES
   ============================================================= */

USE QuanLyDatDoAn;
GO

/* =============================================================
   PHẦN A: TRUY VẤN CƠ BẢN
   ============================================================= */

/* ---------------------------------------------------------
Câu Q01 — Xem danh sách tất cả nhà hàng
Mục đích   : truy vấn bảng đơn giản, làm quen dữ liệu vừa nạp.
Giải thích : SELECT * FROM NhaHang; sắp theo mã nhà hàng.
Kết quả mong đợi: 20 dòng NH001..NH020; cột DoanhThu có giá trị >0 ở NH001..NH007.
--------------------------------------------------------- */
SELECT MaNH, TenNH, DiaChi, SoDienThoai, DoanhThu
FROM NhaHang
ORDER BY MaNH;
GO

/* ---------------------------------------------------------
Câu Q02 — Xem đơn hàng kèm tên khách và tên nhà hàng (JOIN 3 bảng)
Mục đích   : minh họa kết nối bảng DonHang với KhachHang, NhaHang.
Giải thích : INNER JOIN theo khóa ngoại MaKH, MaNH; hiển thị trạng thái đơn.
Kết quả mong đợi: 24 dòng, mỗi dòng có mã đơn, ngày đặt, tên khách, tên NH, trạng thái.
--------------------------------------------------------- */
SELECT dh.MaDon, dh.NgayDat, kh.TenKH, nh.TenNH, dh.TrangThai
FROM DonHang AS dh
INNER JOIN KhachHang AS kh ON kh.MaKH = dh.MaKH
INNER JOIN NhaHang  AS nh ON nh.MaNH = dh.MaNH
ORDER BY dh.NgayDat DESC;
GO

/* ---------------------------------------------------------
Câu Q03 — Tính số tiền tạm tính của từng đơn (SUM theo nhóm đơn)
Mục đích   : nhóm chi tiết theo mã đơn để cộng tiền; dùng cho cả đơn chưa hoàn thành.
Giải thích : SUM(SoLuong * DonGia); LEFT JOIN để đơn không có món vẫn hiện (NULL -> 0).
Kết quả mong đợi: 24 dòng; đơn Hoàn thành có tiền khớp số đã dùng tính doanh thu.
--------------------------------------------------------- */
SELECT dh.MaDon, dh.TrangThai,
       SUM(ISNULL(ct.SoLuong * ct.DonGia, 0)) AS TamTinhDon
FROM DonHang AS dh
LEFT JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
GROUP BY dh.MaDon, dh.TrangThai
ORDER BY dh.MaDon;
GO

/* ---------------------------------------------------------
Câu Q04 — Đếm số đơn theo trạng thái (COUNT + GROUP BY)
Mục đích   : thống kê sơ bộ tình trạng đơn trong hệ thống.
Giải thích : GROUP BY TrangThai rồi COUNT(*).
Kết quả mong đợi: Hoàn thành 12; Đã xác nhận 4; Chờ xác nhận 4; Đã hủy 4.
--------------------------------------------------------- */
SELECT TrangThai, COUNT(*) AS SoDon
FROM DonHang
GROUP BY TrangThai
ORDER BY SoDon DESC;
GO

/* ---------------------------------------------------------
Câu Q05 — Thống kê giá món theo loại: thấp nhất, cao nhất, trung bình
Mục đích   : luyện tập hàm MIN/MAX/AVG kết hợp GROUP BY LoaiMon.
Giải thích : nhóm theo LoaiMon trên bảng MonAn (chỉ món còn bán để phản ánh giá hiện tại).
Kết quả mong đợi: 4 dòng loại món (Món chính, Đồ uống, Ăn vặt, Tráng miệng)
                  kèm giá nhỏ nhất, lớn nhất, trung bình.
--------------------------------------------------------- */
SELECT LoaiMon,
       COUNT(*)            AS SoMon,
       MIN(DonGia)         AS GiaThapNhat,
       MAX(DonGia)         AS GiaCaoNhat,
       AVG(DonGia)         AS GiaTrungBinh
FROM MonAn
WHERE TrangThai = N'Còn bán'
GROUP BY LoaiMon
ORDER BY LoaiMon;
GO

/* =============================================================
   PHẦN B: TRUY VẤN THEO 7 CHỨC NĂNG BẮT BUỘC (1 – 7)
   ============================================================= */

/* ---------------------------------------------------------
Chức năng 1 — Danh sách món ĐANG BÁN theo từng nhà hàng
Mục đích   : khách xem thực tế còn món nào của nhà hàng.
Giải thích : JOIN MonAn – NhaHang; lọc TrangThai = N'Còn bán';
              sắp theo nhà hàng rồi món.
Kết quả mong đợi: 33 dòng (36 món trừ 3 món Ngừng bán),
                  nhóm theo từng MaNH; không xuất hiện MM007/MM015/MM024.
--------------------------------------------------------- */
SELECT nh.MaNH, nh.TenNH, m.MaMon, m.TenMon, m.LoaiMon, m.DonGia
FROM NhaHang AS nh
INNER JOIN MonAn AS m ON m.MaNH = nh.MaNH
WHERE m.TrangThai = N'Còn bán'
ORDER BY nh.MaNH, m.MaMon;
GO

/* ---------------------------------------------------------
Chức năng 2a — Tìm món theo TÊN (tìm gần đúng, không cần gõ đủ)
Mục đích   : tìm món khi khách nhớ một phần tên.
Giải thích : toán tử LIKE N'%...%'; @TuKhoa là từ khóa nhập vào.
Kết quả mong đợi: nhập N'phở' -> MM005, MM006, MM007; nhập N'bún' -> MM009, MM010, MM017, MM018, MM019.
--------------------------------------------------------- */
DECLARE @TuKhoa NVARCHAR(100) = N'phở';

SELECT m.MaMon, m.TenMon, m.LoaiMon, m.DonGia, m.TrangThai, nh.TenNH
FROM MonAn AS m
INNER JOIN NhaHang AS nh ON nh.MaNH = m.MaNH
WHERE m.TenMon LIKE N'%' + @TuKhoa + N'%'
ORDER BY m.MaMon;
GO

/* ---------------------------------------------------------
Chức năng 2b — Tìm món theo LOẠI món
Mục đích   : lọc nhanh theo nhóm món: Món chính, Đồ uống, Ăn vặt, Tráng miệng.
Giải thích : so sánh chính xác LoaiMon = @Loai.
Kết quả mong đợi: nhập N'Đồ uống' -> các MM004, MM008, MM012, MM016, MM020, MM025, MM026, MM029, MM031.
--------------------------------------------------------- */
DECLARE @Loai NVARCHAR(50) = N'Đồ uống';

SELECT m.MaMon, m.TenMon, m.DonGia, m.TrangThai, nh.TenNH
FROM MonAn AS m
INNER JOIN NhaHang AS nh ON nh.MaNH = m.MaNH
WHERE m.LoaiMon = @Loai
ORDER BY nh.MaNH, m.MaMon;
GO

/* ---------------------------------------------------------
Chức năng 2c — Tìm món theo NHÀ HÀNG (theo mã hoặc tên nhà hàng)
Mục đích   : xem toàn bộ món của một nhà hàng cụ thể.
Giải thích : lọc theo MaNH; dùng thêm LIKE trên TenNH để tìm theo tên.
Kết quả mong đợi: nhập N'NH006' -> MM021, MM022, MM023, MM024 (kể cả món ngừng bán).
--------------------------------------------------------- */
DECLARE @MaNH CHAR(5) = N'NH006';

SELECT m.MaMon, m.TenMon, m.LoaiMon, m.DonGia, m.TrangThai
FROM MonAn AS m
WHERE m.MaNH = @MaNH
ORDER BY m.MaMon;
GO

/* ---------------------------------------------------------
Chức năng 3a — Tìm đơn hàng theo NGÀY cụ thể
Mục đích   : tra các đơn phát sinh trong một ngày.
Giải thích : so sánh phần ngày của NgayDat với ngày truyền vào.
Kết quả mong đợi: ngày '2026-12-09' -> DH012 (Hoàn thành); ngày '2026-12-15' -> DH018 (Chờ xác nhận).
--------------------------------------------------------- */
DECLARE @Ngay DATE = '20261209';

SELECT dh.MaDon, dh.NgayDat, kh.TenKH, nh.TenNH, dh.TrangThai
FROM DonHang AS dh
INNER JOIN KhachHang AS kh ON kh.MaKH = dh.MaKH
INNER JOIN NhaHang  AS nh ON nh.MaNH = dh.MaNH
WHERE CAST(dh.NgayDat AS DATE) = @Ngay
ORDER BY dh.NgayDat;
GO

/* ---------------------------------------------------------
Chức năng 3b — Tìm đơn hàng theo THÁNG và NĂM
Mục đích   : tra toàn bộ đơn trong một tháng phục vụ báo cáo.
Giải thích : hàm MONTH() và YEAR() trên cột NgayDat.
Kết quả mong đợi: tháng 12/2026 -> 11 đơn (DH011..DH020, DH024).
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT dh.MaDon, dh.NgayDat, kh.TenKH, nh.TenNH, dh.TrangThai
FROM DonHang AS dh
INNER JOIN KhachHang AS kh ON kh.MaKH = dh.MaKH
INNER JOIN NhaHang  AS nh ON nh.MaNH = dh.MaNH
WHERE MONTH(dh.NgayDat) = @Thang
  AND YEAR(dh.NgayDat)  = @Nam
ORDER BY dh.NgayDat;
GO

/* ---------------------------------------------------------
Chức năng 3c — Tìm đơn hàng theo NĂM
Mục đích   : tổng hợp đơn theo năm.
Giải thích : lọc YEAR(NgayDat) = @Nam; nhóm năm cho báo cáo dài hạn.
Kết quả mong đợi: năm 2025 -> DH001, DH002, DH021 (3 đơn);
                  năm 2026 -> 21 đơn còn lại.
--------------------------------------------------------- */
DECLARE @Nam INT = 2026;

SELECT YEAR(dh.NgayDat) AS Nam, dh.MaDon, dh.NgayDat, dh.TrangThai
FROM DonHang AS dh
WHERE YEAR(dh.NgayDat) = @Nam
ORDER BY dh.NgayDat;
GO

/* ---------------------------------------------------------
Chức năng 4 — Món ĐƯỢC ĐẶT NHIỀU NHẤT trong tháng (theo số lượng)
Mục đích   : phát hiện món bán chạy trong tháng.
Giải thích : JOIN 3 bảng, lọc đúng tháng/năm, GROUP BY món,
              SUM(SoLuong) giảm dần; TOP 1 WITH TIES lấy cả món hòa ngôi đầu.
Kết quả mong đợi: tháng 12/2026 -> MM018, MM020, MM026 cùng tổng SL = 2
                  (WITH TIES hiển thị cả 3 dòng).
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT TOP 1 WITH TIES
       m.MaMon, m.TenMon, nh.TenNH,
       SUM(ct.SoLuong) AS TongSoLuong
FROM DonHang AS dh
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
INNER JOIN MonAn AS m           ON m.MaMon  = ct.MaMon
INNER JOIN NhaHang AS nh        ON nh.MaNH  = m.MaNH
WHERE MONTH(dh.NgayDat) = @Thang
  AND YEAR(dh.NgayDat)  = @Nam
  AND dh.TrangThai <> N'Đã hủy'
GROUP BY m.MaMon, m.TenMon, nh.TenNH
ORDER BY SUM(ct.SoLuong) DESC;
GO

/* ---------------------------------------------------------
Chức năng 5 — Món KHÔNG ĐƯỢC ĐẶT trong tháng
Mục đích   : phát hiện món tồn chưa bán được trong kỳ để điều thực đơn.
Giải thích : NOT EXISTS giữ lại món không có đơn nào (trừ đơn hủy) trong tháng.
Kết quả mong đợi: tháng 12/2026 -> 22 món.
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT m.MaMon, m.TenMon, nh.TenNH, m.TrangThai
FROM MonAn AS m
INNER JOIN NhaHang AS nh ON nh.MaNH = m.MaNH
WHERE NOT EXISTS (
    SELECT 1
    FROM ChiTietDonHang AS ct
    INNER JOIN DonHang AS dh ON dh.MaDon = ct.MaDon
    WHERE ct.MaMon = m.MaMon
      AND dh.TrangThai <> N'Đã hủy'
      AND MONTH(dh.NgayDat) = @Thang
      AND YEAR(dh.NgayDat)  = @Nam
)
ORDER BY m.MaMon;
GO

/* ---------------------------------------------------------
Chức năng 6a — Doanh thu theo THÁNG của từng nhà hàng (chỉ đơn Hoàn thành)
Mục đích   : báo cáo doanh thu tháng từng nhà hàng.
Giải thích : chỉ tính dh.TrangThai = N'Hoàn thành';
              nhóm theo Năm, Thang, MaNH; tiền = SUM(SoLuong * DonGia).
Kết quả mong đợi: 12 dòng; ví dụ 2026-12: NH005 = 101.000, NH006 = 153.000.
--------------------------------------------------------- */
SELECT  YEAR(dh.NgayDat)  AS Nam,
        MONTH(dh.NgayDat) AS Thang,
        nh.MaNH, nh.TenNH,
        SUM(ct.SoLuong * ct.DonGia) AS DoanhThu
FROM DonHang AS dh
INNER JOIN NhaHang AS nh        ON nh.MaNH  = dh.MaNH
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
WHERE dh.TrangThai = N'Hoàn thành'
GROUP BY YEAR(dh.NgayDat), MONTH(dh.NgayDat), nh.MaNH, nh.TenNH
ORDER BY Nam, Thang, nh.MaNH;
GO

/* ---------------------------------------------------------
Chức năng 6b — Doanh thu theo NĂM của từng nhà hàng
Mục đích   : so sánh kinh doanh giữa các năm.
Giải thích : nhóm theo Năm và nhà hàng; vẫn chỉ đơn Hoàn thành.
Kết quả mong đợi: 2025: NH001 = 105.000, NH002 = 56.000;
                  2026: NH001..NH007 với tổng cộng 970.000;
                  các nhà hàng không có đơn Hoàn thành không xuất hiện.
--------------------------------------------------------- */
SELECT  YEAR(dh.NgayDat) AS Nam,
        nh.MaNH, nh.TenNH,
        SUM(ct.SoLuong * ct.DonGia) AS DoanhThuNam
FROM DonHang AS dh
INNER JOIN NhaHang AS nh        ON nh.MaNH  = dh.MaNH
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
WHERE dh.TrangThai = N'Hoàn thành'
GROUP BY YEAR(dh.NgayDat), nh.MaNH, nh.TenNH
ORDER BY Nam, nh.MaNH;
GO

/* ---------------------------------------------------------
Chức năng 7 — Khách đặt NHIỀU ĐƠN NHẤT trong tháng
Mục đích   : xác định khách hàng thân thiết / đặt nhiều trong kỳ.
Giải thích : nhóm theo khách, COUNT(MaDon) giảm dần;
              TOP 1 WITH TIES lấy đủ khách hòa đầu.
Kết quả mong đợi: tháng 12/2026 mỗi khách chỉ đặt 1 đơn (10 khách),
                  WITH TIES hiển thị cả 10 dòng SoDon = 1.
--------------------------------------------------------- */
DECLARE @Thang INT = 12, @Nam INT = 2026;

SELECT TOP 1 WITH TIES
       kh.MaKH, kh.TenKH, kh.SoDienThoai,
       COUNT(dh.MaDon) AS SoDon
FROM KhachHang AS kh
INNER JOIN DonHang AS dh ON dh.MaKH = kh.MaKH
WHERE MONTH(dh.NgayDat) = @Thang
  AND YEAR(dh.NgayDat)  = @Nam
  AND dh.TrangThai <> N'Đã hủy'
GROUP BY kh.MaKH, kh.TenKH, kh.SoDienThoai
ORDER BY COUNT(dh.MaDon) DESC;
GO

/* =============================================================
   PHẦN C: THỐNG KÊ BỔ SUNG (HAVING, ĐỐI CHIẾU DOANH THU)
   ============================================================= */

/* ---------------------------------------------------------
Câu Q06 — Nhà hàng có doanh thu tích lũy trên 150.000 (HAVING)
Mục đích   : lọc nhóm sau khi nhóm (lọc trên giá trị tổng hợp).
Giải thích : GROUP BY nhà hàng; HAVING lọc DoanhThu > 150.000
              (khác WHERE: WHERE lọc dòng trước nhóm, HAVING lọc sau nhóm).
Kết quả mong đợi: NH001 189.000; NH003 154.000; NH005 158.000; NH006 313.000.
--------------------------------------------------------- */
SELECT nh.MaNH, nh.TenNH, nh.DoanhThu
FROM NhaHang AS nh
GROUP BY nh.MaNH, nh.TenNH, nh.DoanhThu
HAVING nh.DoanhThu > 150000
ORDER BY nh.DoanhThu DESC;
GO

/* ---------------------------------------------------------
Câu Q07 — Đối chiếu: tổng tiền theo trạng thái đơn (vì sao chỉ Hoàn thành tính doanh thu)
Mục đích   : chứng minh đơn Chờ/Đã xác nhận/Đã hủy không được cộng doanh thu.
Giải thích : LEFT JOIN chi tiết; đếm số đơn và cộng tạm tính theo trạng thái.
Kết quả mong đợi: Hoàn thành tạm tính = 1.131.000 (trùng cột DoanhThu cộng dồn);
                  3 nhóm còn lại có tiền nhưng KHÔNG vào doanh thu.
--------------------------------------------------------- */
SELECT dh.TrangThai,
       COUNT(DISTINCT dh.MaDon)              AS SoDon,
       SUM(ISNULL(ct.SoLuong * ct.DonGia, 0)) AS TamTinh
FROM DonHang AS dh
LEFT JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
GROUP BY dh.TrangThai
ORDER BY dh.TrangThai;
GO

/* ---------------------------------------------------------
Câu Q08 — Tổng quan: mỗi nhà hàng có bao nhiêu món đang bán
Mục đích   : kết hợp COUNT và JOIN để đánh giá quy mô thực đơn.
Giải thích : nhóm theo nhà hàng, đếm món còn bán; LEFT JOIN để nhà hàng
              chưa có món vẫn xuất hiện với số 0.
Kết quả mong đợi: NH001..NH007 lần lượt 4, 3, 4, 3, 4, 3, 4 món còn bán;
                  NH008..NH020 có từ 0 đến 3 món tùy dữ liệu.
--------------------------------------------------------- */
SELECT nh.MaNH, nh.TenNH,
       COUNT(m.MaMon) AS SoMonDangBan
FROM NhaHang AS nh
LEFT JOIN MonAn AS m ON m.MaNH = nh.MaNH
                     AND m.TrangThai = N'Còn bán'
GROUP BY nh.MaNH, nh.TenNH
ORDER BY nh.MaNH;
GO

/* =============================================================
   HẾT B5 — Sang B6: ít nhất 3 View, 3 Stored Procedure, 3 Function
   ============================================================= */

GO
