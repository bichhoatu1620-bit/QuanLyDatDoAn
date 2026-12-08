/* ############################################################################
   PHAN 4 (B6) — VIEW - STORED PROCEDURE - FUNCTION
   Nguon: B6_Views_Procedures_Functions.sql
   ############################################################################ */


/* =============================================================
   BÀI TẬP LỚN CƠ SỞ DỮ LIỆU — HỆ THỐNG ĐẶT ĐỒ ĂN ONLINE
   B6: VIEWS – STORED PROCEDURES – FUNCTIONS (T-SQL)
   Chạy sau: B3 (tạo bảng) + B4 (dữ liệu demo)
   Cấu trúc:
     Phần 1: 4 View
     Phần 2: 11 Stored Procedure (thêm/sửa nhà hàng, món, khách;
             tạo đơn; thêm món vào đơn; xác nhận, hoàn thành, hủy đơn)
     Phần 3: 4 Function
     Phần 4: câu chạy thử (chỉ đọc, không đổi dữ liệu demo)
   ============================================================= */

USE QuanLyDatDoAn;
GO

/* =============================================================
   PHẦN 0: XÓA ĐỐI TƯỢNG CŨ ĐỂ CHẠY LẠI
   Mục đích   : tránh lỗi "đã tồn tại" khi chạy lại file.
   Giải thích : DROP IF EXISTS theo nhóm: VIEW -> PROC -> FUNCTION.
   Kết quả mong đợi: không còn VIEW/PROC/FN cũ trước khi tạo lại.
   ============================================================= */
DROP VIEW IF EXISTS v_MonDangBan, v_DonHangChiTiet,
                   v_DoanhThuTinhLai, v_DonHoanThanhTongTien;
DROP PROCEDURE IF EXISTS
    sp_ThemNhaHang, sp_SuaNhaHang,
    sp_ThemMonAn,  sp_SuaMonAn,
    sp_ThemKhachHang, sp_SuaKhachHang,
    sp_TaoDonHang, sp_ThemMonVaoDon,
    sp_XacNhanDonHang, sp_HoanThanhDonHang, sp_HuyDonHang;
DROP FUNCTION IF EXISTS
    fn_TinhTienDonHang, fn_DoanhThuNhaHangThang,
    fn_SoDonKhachThang, fn_SoMonDangBanNhaHang;
GO

/* =============================================================
   PHẦN 1: VIEWS (4 cái)
   ============================================================= */

/* ---------------------------------------------------------
View V1 — v_MonDangBan: danh sách món CÒN BÁN kèm tên nhà hàng
Mục đích   : phục vụ chức năng 1 (danh sách món đang bán theo nhà hàng).
Giải thích : gợi JOIN NhaHang – MonAn, lọc TrangThai = N'Còn bán';
              View lưu sẵn câu hỏi, SELECT * là dùng được.
Kết quả mong đợi: 33 dòng; không chứa món Ngừng bán.
--------------------------------------------------------- */
CREATE VIEW v_MonDangBan
AS
SELECT  nh.MaNH, nh.TenNH,
        m.MaMon, m.TenMon, m.LoaiMon, m.DonGia
FROM NhaHang AS nh
INNER JOIN MonAn AS m ON m.MaNH = nh.MaNH
WHERE m.TrangThai = N'Còn bán';
GO

/* ---------------------------------------------------------
View V2 — v_DonHangChiTiet: chi tiết từng món trong đơn (đơn – khách – NH – món)
Mục đích   : gợi 5 bảng thành một khung nhìn, dùng cho tra cứu và báo cáo.
Giải thích : JOIN DonHang, KhachHang, NhaHang, ChiTietDonHang, MonAn;
              cột ThanhTien = SoLuong * DonGia (đơn giá tại thời điểm đặt).
Kết quả mong đợi: 36 dòng ứng với 36 dòng chi tiết; mỗi dòng có thành tiền.
--------------------------------------------------------- */
CREATE VIEW v_DonHangChiTiet
AS
SELECT  dh.MaDon, dh.NgayDat,
        kh.MaKH, kh.TenKH,
        nh.MaNH, nh.TenNH,
        dh.TrangThai,
        ct.MaMon, m.TenMon,
        ct.SoLuong, ct.DonGia,
        ct.SoLuong * ct.DonGia AS ThanhTien
FROM DonHang AS dh
INNER JOIN KhachHang  AS kh ON kh.MaKH = dh.MaKH
INNER JOIN NhaHang    AS nh ON nh.MaNH = dh.MaNH
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
INNER JOIN MonAn      AS m  ON m.MaMon = ct.MaMon;
GO

/* ---------------------------------------------------------
View V3 — v_DoanhThuTinhLai: doanh thu tính lại từ đơn Hoàn thành
Mục đích   : đối chiếu với cột NhaHang.DoanhThu (do trigger B7 ghi vào).
Giải thích : LEFT JOIN để nhà hàng chưa có đơn vẫn hiện 0;
              chỉ cộng đơn TrangThai = N'Hoàn thành'; nhóm theo nhà hàng.
Kết quả mong đợi: 20 dòng; DoanhThuTinhLai khớp tuyệt đối cột DoanhThu
                  (NH001..NH007 > 0, còn lại 0).
--------------------------------------------------------- */
CREATE VIEW v_DoanhThuTinhLai
AS
SELECT  nh.MaNH, nh.TenNH,
        COUNT(DISTINCT dh.MaDon)            AS SoDonHoanThanh,
        SUM(ISNULL(ct.SoLuong * ct.DonGia, 0)) AS DoanhThuTinhLai
FROM NhaHang AS nh
LEFT JOIN DonHang AS dh
       ON dh.MaNH = nh.MaNH AND dh.TrangThai = N'Hoàn thành'
LEFT JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
GROUP BY nh.MaNH, nh.TenNH;
GO

/* ---------------------------------------------------------
View V4 — v_DonHoanThanhTongTien: danh sách đơn Hoàn thành kèm tổng tiền
Mục đích   : báo cáo đơn đã giao thành công cho từng nhà hàng.
Giải thích : lọc Hoàn thành, JOIN chi tiết, nhóm theo đơn, SUM thành tiền.
Kết quả mong đợi: 12 dòng (DH001..DH012); tổng tiền cộng lại = 1.131.000.
--------------------------------------------------------- */
CREATE VIEW v_DonHoanThanhTongTien
AS
SELECT  dh.MaDon, dh.NgayDat, nh.MaNH, nh.TenNH, kh.TenKH,
        SUM(ct.SoLuong * ct.DonGia) AS TongTien
FROM DonHang AS dh
INNER JOIN NhaHang   AS nh ON nh.MaNH = dh.MaNH
INNER JOIN KhachHang AS kh ON kh.MaKH = dh.MaKH
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
WHERE dh.TrangThai = N'Hoàn thành'
GROUP BY dh.MaDon, dh.NgayDat, nh.MaNH, nh.TenNH, kh.TenKH;
GO

/* =============================================================
   PHẦN 2: STORED PROCEDURES (11 cái)
   Quy ước: mỗi thủ tục kiểm tra dữ liệu đầu vào trước khi ghi/sửa,
            nếu sai thì PRINT thông báo và RETURN (dừng).
   ============================================================= */

/* ---------------------------------------------------------
Proc P1 — sp_ThemNhaHang: thêm một nhà hàng mới
Mục đích   : chức năng cập nhật "thêm nhà hàng".
Giải thích : chặn trùng MaNH; DoanhThu để mặc định 0 (DEFAULT ở bảng).
Kết quả mong đợi: thêm NH021 thành công; chạy lại lần 2 báo "đã tồn tại".
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemNhaHang
    @MaNH    CHAR(5),
    @TenNH   NVARCHAR(100),
    @DiaChi  NVARCHAR(200) = NULL,
    @SoDT    VARCHAR(15)   = NULL
AS
BEGIN
    IF EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN
        PRINT N'Mã nhà hàng ' + @MaNH + N' đã tồn tại, không thêm.';
        RETURN;
    END
    INSERT INTO NhaHang (MaNH, TenNH, DiaChi, SoDienThoai)
    VALUES (@MaNH, @TenNH, @DiaChi, @SoDT);
    PRINT N'Đã thêm nhà hàng ' + @MaNH;
END;
GO

/* ---------------------------------------------------------
Proc P2 — sp_SuaNhaHang: sửa tên/địa chỉ/điện thoại nhà hàng
Mục đích   : chức năng cập nhật "sửa nhà hàng".
Giải thích : UPDATE theo MaNH; không đụng cột DoanhThu.
Kết quả mong đợi: sửa được NH001; mã không tồn tại thì PRINT và không cập nhật dòng nào.
--------------------------------------------------------- */
CREATE PROCEDURE sp_SuaNhaHang
    @MaNH    CHAR(5),
    @TenNH   NVARCHAR(100),
    @DiaChi  NVARCHAR(200) = NULL,
    @SoDT    VARCHAR(15)   = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN
        PRINT N'Mã nhà hàng không tồn tại.';
        RETURN;
    END
    UPDATE NhaHang
    SET TenNH = @TenNH, DiaChi = @DiaChi, SoDienThoai = @SoDT
    WHERE MaNH = @MaNH;
    PRINT N'Đã cập nhật nhà hàng ' + @MaNH;
END;
GO

/* ---------------------------------------------------------
Proc P3 — sp_ThemMonAn: thêm món cho một nhà hàng
Mục đích   : chức năng cập nhật "thêm món".
Giải thích : kiểm tra nhà hàng tồn tại; kiểm tra trùng tên trong cùng NH
              (trùng lặp cũng bị chặn bởi UNIQUE (MaNH, TenMon) ở B3);
              trạng thái mặc định Còn bán nếu không truyền.
Kết quả mong đợi: thêm MM037 cho NH001 thành công; trùng tên thì báo lỗi.
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemMonAn
    @MaMon     CHAR(5),
    @MaNH      CHAR(5),
    @TenMon    NVARCHAR(100),
    @LoaiMon   NVARCHAR(50) = NULL,
    @DonGia    MONEY,
    @TrangThai NVARCHAR(20) = N'Còn bán'
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN
        PRINT N'Nhà hàng không tồn tại, không thêm món.';
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM MonAn WHERE MaMon = @MaMon)
    BEGIN
        PRINT N'Mã món đã tồn tại.';
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM MonAn WHERE MaNH = @MaNH AND TenMon = @TenMon)
    BEGIN
        PRINT N'Tên món đã có trong nhà hàng này.';
        RETURN;
    END
    INSERT INTO MonAn (MaMon, MaNH, TenMon, LoaiMon, DonGia, TrangThai)
    VALUES (@MaMon, @MaNH, @TenMon, @LoaiMon, @DonGia, @TrangThai);
    PRINT N'Đã thêm món ' + @MaMon;
END;
GO

/* ---------------------------------------------------------
Proc P4 — sp_SuaMonAn: sửa tên, loại, giá, trạng thái món
Mục đích   : chức năng cập nhật "sửa món" (ví dụ ngừng bán món).
Giải thích : UPDATE theo MaMon; thay đổi giá ở đây chỉ ảnh hưởng giá hiện tại,
              đơn cũ đã lưu DonGia riêng trong ChiTietDonHang nên không đổi.
Kết quả mong đợi: sửa MM001 thành công; mã không tồn tại thì báo.
--------------------------------------------------------- */
CREATE PROCEDURE sp_SuaMonAn
    @MaMon     CHAR(5),
    @TenMon    NVARCHAR(100),
    @LoaiMon   NVARCHAR(50),
    @DonGia    MONEY,
    @TrangThai NVARCHAR(20)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM MonAn WHERE MaMon = @MaMon)
    BEGIN
        PRINT N'Mã món không tồn tại.';
        RETURN;
    END
    UPDATE MonAn
    SET TenMon = @TenMon, LoaiMon = @LoaiMon,
        DonGia = @DonGia, TrangThai = @TrangThai
    WHERE MaMon = @MaMon;
    PRINT N'Đã cập nhật món ' + @MaMon;
END;
GO

/* ---------------------------------------------------------
Proc P5 — sp_ThemKhachHang: thêm khách hàng mới
Mục đích   : chức năng cập nhật "thêm khách".
Giải thích : chặn trùng MaKH; lưu địa chỉ giao và số điện thoại.
Kết quả mong đợi: thêm KH021 thành công; trùng mã thì báo.
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemKhachHang
    @MaKH       CHAR(5),
    @TenKH      NVARCHAR(100),
    @DiaChiGiao NVARCHAR(200) = NULL,
    @SoDT       VARCHAR(15)   = NULL
AS
BEGIN
    IF EXISTS (SELECT 1 FROM KhachHang WHERE MaKH = @MaKH)
    BEGIN
        PRINT N'Mã khách hàng đã tồn tại.';
        RETURN;
    END
    INSERT INTO KhachHang (MaKH, TenKH, DiaChiGiao, SoDienThoai)
    VALUES (@MaKH, @TenKH, @DiaChiGiao, @SoDT);
    PRINT N'Đã thêm khách hàng ' + @MaKH;
END;
GO

/* ---------------------------------------------------------
Proc P6 — sp_SuaKhachHang: sửa thông tin khách hàng
Mục đích   : chức năng cập nhật "sửa khách".
Giải thích : UPDATE tên, địa chỉ giao, điện thoại theo MaKH.
Kết quả mong đợi: sửa KH001 thành công; mã không tồn tại thì báo.
--------------------------------------------------------- */
CREATE PROCEDURE sp_SuaKhachHang
    @MaKH       CHAR(5),
    @TenKH      NVARCHAR(100),
    @DiaChiGiao NVARCHAR(200) = NULL,
    @SoDT       VARCHAR(15)   = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM KhachHang WHERE MaKH = @MaKH)
    BEGIN
        PRINT N'Mã khách hàng không tồn tại.';
        RETURN;
    END
    UPDATE KhachHang
    SET TenKH = @TenKH, DiaChiGiao = @DiaChiGiao, SoDienThoai = @SoDT
    WHERE MaKH = @MaKH;
    PRINT N'Đã cập nhật khách hàng ' + @MaKH;
END;
GO

/* ---------------------------------------------------------
Proc P7 — sp_TaoDonHang: tạo đầu đơn ở trạng thái Chờ xác nhận
Mục đích   : chức năng "tạo đơn"; mới tạo chỉ có header, chưa có món.
Giải thích : kiểm tra mã đơn trùng, khách và nhà hàng tồn tại;
              NgayDat lấy GETDATE(), TrangThai lấy DEFAULT N'Chờ xác nhận'.
Kết quả mong đợi: DH025 (KH001, NH001) tạo thành công trạng thái Chờ xác nhận.
--------------------------------------------------------- */
CREATE PROCEDURE sp_TaoDonHang
    @MaDon CHAR(5),
    @MaKH  CHAR(5),
    @MaNH  CHAR(5)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM DonHang WHERE MaDon = @MaDon)
    BEGIN
        PRINT N'Mã đơn đã tồn tại.';
        RETURN;
    END
    IF NOT EXISTS (SELECT 1 FROM KhachHang WHERE MaKH = @MaKH)
    BEGIN
        PRINT N'Khách hàng không tồn tại.';
        RETURN;
    END
    IF NOT EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN
        PRINT N'Nhà hàng không tồn tại.';
        RETURN;
    END
    INSERT INTO DonHang (MaDon, MaKH, MaNH)
    VALUES (@MaDon, @MaKH, @MaNH);
    PRINT N'Đã tạo đơn ' + @MaDon + N' (Chờ xác nhận).';
END;
GO

/* ---------------------------------------------------------
Proc P8 — sp_ThemMonVaoDon: thêm một món vào đơn đang chờ
Mục đích   : bổ sung dòng chi tiết cho đơn vừa tạo.
Giải thích : (1) đơn phải đang Chờ xác nhận;
             (2) món phải thuộc ĐÚNG nhà hàng của đơn (BR3);
             (3) DonGia SAO CHÉP giá hiện tại của món tại thời điểm đặt;
             (4) không thêm trùng món đã có trong đơn.
Kết quả mong đợi: thêm MM001 x2 vào DH025 thành công;
                  món khác nhà hàng sẽ bị chặn bằng thông báo.
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemMonVaoDon
    @MaDon    CHAR(5),
    @MaMon    CHAR(5),
    @SoLuong  INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DonHang WHERE MaDon = @MaDon)
    BEGIN
        PRINT N'Đơn không tồn tại.'; RETURN;
    END
    IF NOT EXISTS (SELECT 1 FROM DonHang
                   WHERE MaDon = @MaDon AND TrangThai = N'Chờ xác nhận')
    BEGIN
        PRINT N'Chỉ thêm món cho đơn ở trạng thái Chờ xác nhận.'; RETURN;
    END
    IF NOT EXISTS (SELECT 1 FROM MonAn WHERE MaMon = @MaMon)
    BEGIN
        PRINT N'Món không tồn tại.'; RETURN;
    END
    -- Chặn món khác nhà hàng với đơn (BR3)
    IF EXISTS (
        SELECT 1
        FROM DonHang AS dh
        INNER JOIN MonAn AS m ON m.MaMon = @MaMon
        WHERE dh.MaDon = @MaDon AND dh.MaNH <> m.MaNH
    )
    BEGIN
        PRINT N'Món không thuộc nhà hàng của đơn, không thêm.'; RETURN;
    END
    IF EXISTS (SELECT 1 FROM ChiTietDonHang
                WHERE MaDon = @MaDon AND MaMon = @MaMon)
    BEGIN
        PRINT N'Món này đã có trong đơn.'; RETURN;
    END
    INSERT INTO ChiTietDonHang (MaDon, MaMon, SoLuong, DonGia)
    SELECT @MaDon, @MaMon, @SoLuong, DonGia
    FROM MonAn
    WHERE MaMon = @MaMon;
    PRINT N'Đã thêm món ' + @MaMon + N' vào đơn ' + @MaDon;
END;
GO

/* ---------------------------------------------------------
Proc P9 — sp_XacNhanDonHang: Chờ xác nhận -> Đã xác nhận
Mục đích   : chức năng "xác nhận đơn".
Giải thích : chỉ đơn Chờ xác nhận mới được chuyển; việc chặn món ngừng bán
              được thực hiện bằng TRIGGER ở B7 (thủ tục này chỉ đổi trạng thái).
Kết quả mong đợi: đơn hợp lệ chuyển Đã xác nhận; nếu trigger B7 chặn thì
                  dòng UPDATE bị hoàn tác và PRINT lỗi từ trigger.
--------------------------------------------------------- */
CREATE PROCEDURE sp_XacNhanDonHang
    @MaDon CHAR(5)
AS
BEGIN
    UPDATE DonHang
    SET TrangThai = N'Đã xác nhận'
    WHERE MaDon = @MaDon
      AND TrangThai = N'Chờ xác nhận';

    IF @@ROWCOUNT = 0
        PRINT N'Không xác nhận được: đơn không tồn tại hoặc chưa ở trạng thái Chờ xác nhận.';
    ELSE
        PRINT N'Đã xác nhận đơn ' + @MaDon;
END;
GO

/* ---------------------------------------------------------
Proc P10 — sp_HoanThanhDonHang: Đã xác nhận -> Hoàn thành
Mục đích   : chức năng "hoàn thành đơn"; trigger B7 sẽ cộng doanh thu.
Giải thích : chỉ đơn Đã xác nhận mới hoàn thành được;
              trigger kiểm tra trạng thái cũ để không cộng doanh thu hai lần.
Kết quả mong đợi: DH013 chuyển Hoàn thành, DoanhThu NH001 tăng đúng
                  tiền món trong đơn (45.000).
--------------------------------------------------------- */
CREATE PROCEDURE sp_HoanThanhDonHang
    @MaDon CHAR(5)
AS
BEGIN
    UPDATE DonHang
    SET TrangThai = N'Hoàn thành'
    WHERE MaDon = @MaDon
      AND TrangThai = N'Đã xác nhận';

    IF @@ROWCOUNT = 0
        PRINT N'Không hoàn thành được: đơn chưa ở trạng thái Đã xác nhận.';
    ELSE
        PRINT N'Đã hoàn thành đơn ' + @MaDon;
END;
GO

/* ---------------------------------------------------------
Proc P11 — sp_HuyDonHang: Chờ/Đã xác nhận -> Đã hủy
Mục đích   : chức năng "hủy đơn"; đơn hủy không tính doanh thu.
Giải thích : cho phép hủy ở 2 trạng thái trước khi hoàn thành;
              nếu đơn đã Hoàn thành thì không cho hủy.
Kết quả mong đợi: DH017 chuyển Đã hủy; đơn Hoàn thành không đổi.
--------------------------------------------------------- */
CREATE PROCEDURE sp_HuyDonHang
    @MaDon CHAR(5)
AS
BEGIN
    UPDATE DonHang
    SET TrangThai = N'Đã hủy'
    WHERE MaDon = @MaDon
      AND TrangThai IN (N'Chờ xác nhận', N'Đã xác nhận');

    IF @@ROWCOUNT = 0
        PRINT N'Không hủy được: đơn không tồn tại hoặc đã Hoàn thành/Đã hủy.';
    ELSE
        PRINT N'Đã hủy đơn ' + @MaDon;
END;
GO

/* =============================================================
   PHẦN 3: FUNCTIONS (4 cái, hàm vô hướng – scalar)
   ============================================================= */

/* ---------------------------------------------------------
Fn F1 — fn_TinhTienDonHang(@MaDon): tổng tiền của một đơn
Mục đích   : tái sử dụng công thức SUM(SoLuong * DonGia) cho từng đơn.
Giải thích : hàm chỉ đọc dữ liệu; trả về MONEY; đơn không có món trả 0.
Kết quả mong đợi: fn_TinhTienDonHang('DH001') = 105.000;
                  fn_TinhTienDonHang('DH018') = 40.000.
--------------------------------------------------------- */
CREATE FUNCTION fn_TinhTienDonHang (@MaDon CHAR(5))
RETURNS MONEY
AS
BEGIN
    DECLARE @Tien MONEY;
    SELECT @Tien = SUM(ct.SoLuong * ct.DonGia)
    FROM ChiTietDonHang AS ct
    WHERE ct.MaDon = @MaDon;
    RETURN ISNULL(@Tien, 0);
END;
GO

/* ---------------------------------------------------------
Fn F2 — fn_DoanhThuNhaHangThang(@MaNH, @Thang, @Nam): doanh thu tháng
Mục đích   : doanh thu Hoàn thành của một nhà hàng trong một tháng/năm.
Giải thích : JOIN DonHang – ChiTiet, lọc Hoàn thành và MONTH/YEAR;
              không dùng cột DoanhThu cộng dồn vì cột đó gộp mọi thời điểm.
Kết quả mong đợi: ('NH006', 12, 2026) = 153.000; ('NH006', 10, 2026) = 160.000.
--------------------------------------------------------- */
CREATE FUNCTION fn_DoanhThuNhaHangThang
    (@MaNH CHAR(5), @Thang INT, @Nam INT)
RETURNS MONEY
AS
BEGIN
    DECLARE @DoanhThu MONEY;
    SELECT @DoanhThu = SUM(ct.SoLuong * ct.DonGia)
    FROM DonHang AS dh
    INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
    WHERE dh.MaNH = @MaNH
      AND dh.TrangThai = N'Hoàn thành'
      AND MONTH(dh.NgayDat) = @Thang
      AND YEAR(dh.NgayDat)  = @Nam;
    RETURN ISNULL(@DoanhThu, 0);
END;
GO

/* ---------------------------------------------------------
Fn F3 — fn_SoDonKhachThang(@MaKH, @Thang, @Nam): số đơn của khách trong tháng
Mục đích   : phục vụ chức năng 7 (khách đặt nhiều nhất tháng) cấp số liệu.
Giải thích : COUNT DISTINCT MaDon trên đơn của khách trong kỳ.
Kết quả mong đợi: ('KH001', 12, 2026) = 0; ('KH008', 12, 2026) = 1.
--------------------------------------------------------- */
CREATE FUNCTION fn_SoDonKhachThang
    (@MaKH CHAR(5), @Thang INT, @Nam INT)
RETURNS INT
AS
BEGIN
    DECLARE @SoDon INT;
    SELECT @SoDon = COUNT(DISTINCT dh.MaDon)
    FROM DonHang AS dh
    WHERE dh.MaKH = @MaKH
      AND MONTH(dh.NgayDat) = @Thang
      AND YEAR(dh.NgayDat)  = @Nam;
    RETURN @SoDon;
END;
GO

/* ---------------------------------------------------------
Fn F4 — fn_SoMonDangBanNhaHang(@MaNH): số món còn bán của một nhà hàng
Mục đích   : thống kê nhanh quy mô thực đơn còn bán.
Giải thích : COUNT món TrangThai = N'Còn bán' theo MaNH.
Kết quả mong đợi: ('NH002') = 3; ('NH008') = 3; ('NH013') = 0.
--------------------------------------------------------- */
CREATE FUNCTION fn_SoMonDangBanNhaHang (@MaNH CHAR(5))
RETURNS INT
AS
BEGIN
    DECLARE @SoMon INT;
    SELECT @SoMon = COUNT(*)
    FROM MonAn
    WHERE MaNH = @MaNH AND TrangThai = N'Còn bán';
    RETURN @SoMon;
END;
GO

/* =============================================================
   PHẦN 4: CÂU CHẠY THỬ (CHỈ ĐỌC — KHÔNG THAY ĐỔI DỮ LIỆU DEMO)
   ============================================================= */

/* Chạy thử V1: món đang bán */
SELECT * FROM v_MonDangBan ORDER BY MaNH, MaMon;
GO

/* Chạy thử V3: đối chiếu doanh thu tính lại với cột DoanhThu */
SELECT nh.MaNH, nh.TenNH, nh.DoanhThu, v.DoanhThuTinhLai
FROM NhaHang AS nh
INNER JOIN v_DoanhThuTinhLai AS v ON v.MaNH = nh.MaNH
WHERE nh.DoanhThu <> v.DoanhThuTinhLai;   -- Kết quả mong đợi: 0 dòng
GO

/* Chạy thử F1: tổng tiền từng đơn qua hàm */
SELECT MaDon, TrangThai, dbo.fn_TinhTienDonHang(MaDon) AS TongTien
FROM DonHang
ORDER BY MaDon;
GO

/* Chạy thử F2: doanh thu tháng 12/2026 của các nhà hàng */
SELECT MaNH, TenNH,
       dbo.fn_DoanhThuNhaHangThang(MaNH, 12, 2026) AS DoanhThang12_2026
FROM NhaHang
ORDER BY MaNH;
GO

/* Chạy thử F3: số đơn tháng 12/2026 của từng khách */
SELECT MaKH, TenKH,
       dbo.fn_SoDonKhachThang(MaKH, 12, 2026) AS SoDonThang12
FROM KhachHang
ORDER BY SoDonThang12 DESC, MaKH;
GO

/* Chạy thử F4: số món đang bán mỗi nhà hàng */
SELECT MaNH, TenNH, dbo.fn_SoMonDangBanNhaHang(MaNH) AS SoMonDangBan
FROM NhaHang
ORDER BY MaNH;
GO

/* =============================================================
   VÍ DỤ GỌI STORED PROCEDURE (bỏ dấu -- để chạy; sẽ test chính thức ở B8)
   -------------------------------------------------------------
   EXEC sp_ThemNhaHang 'NH021', N'Quán Test', N'1 Đường Test', N'0900000000';
   EXEC sp_SuaNhaHang  'NH001', N'Cơm Tấm Sài Gòn (Cơ sở 1)', N'123 Võ Văn Tần', N'0283822001';
   EXEC sp_ThemMonAn   'MM037','NH001',N'Cơm chiên hải sản',N'Món chính',75000;
   EXEC sp_SuaMonAn    'MM001',N'Cơm tấm sườn bì chả đặc biệt',N'Món chính',48000,N'Còn bán';
   EXEC sp_ThemKhachHang 'KH021',N'Nguyễn Test',N'Địa chỉ Test',N'0900000021';
   EXEC sp_SuaKhachHang  'KH001',N'Nguyễn Văn An',N'12 Cộng Hòa, P.4, Q.Tân Bình',N'0901234001';
   EXEC sp_TaoDonHang   'DH025','KH001','NH001';
   EXEC sp_ThemMonVaoDon 'DH025','MM001',2;
   EXEC sp_XacNhanDonHang  'DH025';
   EXEC sp_HoanThanhDonHang 'DH025';
   EXEC sp_HuyDonHang       'DH017';
   ============================================================= */

/* =============================================================
   HẾT B6 — Sang B7: Trigger (chặn xác nhận món ngừng bán; cộng doanh thu
   khi hoàn thành; chặn thêm món khác nhà hàng)
   ============================================================= */

GO
