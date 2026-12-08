/* =============================================================
   CAPNHATDULIEU.SQL — CHUC NANG CAP NHAT DU LIEU
   (Bo sung cho bai tap lon He thong dat do an online)
   Chay sau: B3_CreateDatabase.sql + B4_InsertDemoData.sql
   Goi gom:
     Phan 1: 11 Stored Procedure them/sua nha hang, mon, khach;
             tao don; them mon vao don; xac nhan, hoan thanh, huy don
     Phan 2: 4 Trigger dam bao nghiep vu (chan mon ngung ban khi xac nhan,
             cong doanh thu khi hoan thanh, chan mon sai nha hang,
             chan sua don da hoan thanh)
     Phan 3: Vi du chay that voi ma rieng NH041/KH041/MM141/DH040-DH041
   Ghi chu: mo moi cau co MUC DICH - GIAI THICH - KET QUA MONG DOI
   ============================================================= */

USE QuanLyDatDoAn;
GO

/* =============================================================
   PHAN 0: DON DU LIEU VI DU CU (chay lai nhieu lan khong loi)
   ============================================================= */
DELETE FROM ChiTietDonHang WHERE MaDon IN (N'DH040', N'DH041');
DELETE FROM DonHang        WHERE MaDon IN (N'DH040', N'DH041');
DELETE FROM MonAn          WHERE MaMon = N'MM141';
DELETE FROM KhachHang      WHERE MaKH  = N'KH041';
DELETE FROM NhaHang        WHERE MaNH  = N'NH041';
GO

/* =============================================================
   PHAN 1: STORED PROCEDURES
   ============================================================= */
DROP PROCEDURE IF EXISTS
    sp_ThemNhaHang, sp_SuaNhaHang,
    sp_ThemMonAn,  sp_SuaMonAn,
    sp_ThemKhachHang, sp_SuaKhachHang,
    sp_TaoDonHang, sp_ThemMonVaoDon,
    sp_XacNhanDonHang, sp_HoanThanhDonHang, sp_HuyDonHang;
GO

/* ---------------------------------------------------------
sp_ThemNhaHang — Them moi nha hang
Muc dich : chuc nang "them nha hang".
Giai thich: chan trung MaNH; DoanhThu mac dinh 0 o bang.
Ket qua  : them thanh cong; trung ma thi bao va dung lai.
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemNhaHang
    @MaNH CHAR(5), @TenNH NVARCHAR(100),
    @DiaChi NVARCHAR(200) = NULL, @SoDT VARCHAR(15) = NULL
AS
BEGIN
    IF EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN PRINT N'Mã nhà hàng ' + @MaNH + N' đã tồn tại.'; RETURN; END
    INSERT INTO NhaHang (MaNH, TenNH, DiaChi, SoDienThoai)
    VALUES (@MaNH, @TenNH, @DiaChi, @SoDT);
    PRINT N'Đã thêm nhà hàng ' + @MaNH;
END;
GO

/* ---------------------------------------------------------
sp_SuaNhaHang — Sua ten/dia chi/dien thoai nha hang
Muc dich : chuc nang "sua nha hang".
Ket qua  : cap nhat theo MaNH; khong dung cot DoanhThu.
--------------------------------------------------------- */
CREATE PROCEDURE sp_SuaNhaHang
    @MaNH CHAR(5), @TenNH NVARCHAR(100),
    @DiaChi NVARCHAR(200) = NULL, @SoDT VARCHAR(15) = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN PRINT N'Mã nhà hàng không tồn tại.'; RETURN; END
    UPDATE NhaHang SET TenNH = @TenNH, DiaChi = @DiaChi, SoDienThoai = @SoDT
    WHERE MaNH = @MaNH;
    PRINT N'Đã cập nhật nhà hàng ' + @MaNH;
END;
GO

/* ---------------------------------------------------------
sp_ThemMonAn — Them mon cho nha hang
Muc dich : chuc nang "them mon".
Giai thich: kiem tra NH ton tai; chan trung MaMon va trung ten trong NH.
Ket qua  : mon moi mac dinh trang thai Con ban.
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemMonAn
    @MaMon CHAR(5), @MaNH CHAR(5), @TenMon NVARCHAR(100),
    @LoaiMon NVARCHAR(50) = NULL, @DonGia MONEY,
    @TrangThai NVARCHAR(20) = N'Còn bán'
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN PRINT N'Nhà hàng không tồn tại.'; RETURN; END
    IF EXISTS (SELECT 1 FROM MonAn WHERE MaMon = @MaMon)
    BEGIN PRINT N'Mã món đã tồn tại.'; RETURN; END
    IF EXISTS (SELECT 1 FROM MonAn WHERE MaNH = @MaNH AND TenMon = @TenMon)
    BEGIN PRINT N'Tên món đã có trong nhà hàng này.'; RETURN; END
    INSERT INTO MonAn (MaMon, MaNH, TenMon, LoaiMon, DonGia, TrangThai)
    VALUES (@MaMon, @MaNH, @TenMon, @LoaiMon, @DonGia, @TrangThai);
    PRINT N'Đã thêm món ' + @MaMon;
END;
GO

/* ---------------------------------------------------------
sp_SuaMonAn — Sua ten/loai/gia/trang thai mon
Muc dich : chuc nang "sua mon" (vi du chuyen sang Ngung ban).
Giai thich: sua MonAn khong doi DonGia da luu o ChiTietDonHang.
--------------------------------------------------------- */
CREATE PROCEDURE sp_SuaMonAn
    @MaMon CHAR(5), @TenMon NVARCHAR(100), @LoaiMon NVARCHAR(50),
    @DonGia MONEY, @TrangThai NVARCHAR(20)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM MonAn WHERE MaMon = @MaMon)
    BEGIN PRINT N'Mã món không tồn tại.'; RETURN; END
    UPDATE MonAn
    SET TenMon = @TenMon, LoaiMon = @LoaiMon,
        DonGia = @DonGia, TrangThai = @TrangThai
    WHERE MaMon = @MaMon;
    PRINT N'Đã cập nhật món ' + @MaMon;
END;
GO

/* ---------------------------------------------------------
sp_ThemKhachHang — Them khach hang moi
Muc dich : chuc nang "them khach".
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemKhachHang
    @MaKH CHAR(5), @TenKH NVARCHAR(100),
    @DiaChiGiao NVARCHAR(200) = NULL, @SoDT VARCHAR(15) = NULL
AS
BEGIN
    IF EXISTS (SELECT 1 FROM KhachHang WHERE MaKH = @MaKH)
    BEGIN PRINT N'Mã khách hàng đã tồn tại.'; RETURN; END
    INSERT INTO KhachHang (MaKH, TenKH, DiaChiGiao, SoDienThoai)
    VALUES (@MaKH, @TenKH, @DiaChiGiao, @SoDT);
    PRINT N'Đã thêm khách hàng ' + @MaKH;
END;
GO

/* ---------------------------------------------------------
sp_SuaKhachHang — Sua thong tin khach
Muc dich : chuc nang "sua khach".
--------------------------------------------------------- */
CREATE PROCEDURE sp_SuaKhachHang
    @MaKH CHAR(5), @TenKH NVARCHAR(100),
    @DiaChiGiao NVARCHAR(200) = NULL, @SoDT VARCHAR(15) = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM KhachHang WHERE MaKH = @MaKH)
    BEGIN PRINT N'Mã khách hàng không tồn tại.'; RETURN; END
    UPDATE KhachHang
    SET TenKH = @TenKH, DiaChiGiao = @DiaChiGiao, SoDienThoai = @SoDT
    WHERE MaKH = @MaKH;
    PRINT N'Đã cập nhật khách hàng ' + @MaKH;
END;
GO

/* ---------------------------------------------------------
sp_TaoDonHang — Tao dau don o trang thai Cho xac nhan
Muc dich : chuc nang "tao don".
Giai thich: kiem tra trung ma don, khach va nha hang ton tai;
            NgayDat va TrangThai lay DEFAULT o bang.
--------------------------------------------------------- */
CREATE PROCEDURE sp_TaoDonHang
    @MaDon CHAR(5), @MaKH CHAR(5), @MaNH CHAR(5)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM DonHang WHERE MaDon = @MaDon)
    BEGIN PRINT N'Mã đơn đã tồn tại.'; RETURN; END
    IF NOT EXISTS (SELECT 1 FROM KhachHang WHERE MaKH = @MaKH)
    BEGIN PRINT N'Khách hàng không tồn tại.'; RETURN; END
    IF NOT EXISTS (SELECT 1 FROM NhaHang WHERE MaNH = @MaNH)
    BEGIN PRINT N'Nhà hàng không tồn tại.'; RETURN; END
    INSERT INTO DonHang (MaDon, MaKH, MaNH)
    VALUES (@MaDon, @MaKH, @MaNH);
    PRINT N'Đã tạo đơn ' + @MaDon + N' (Chờ xác nhận).';
END;
GO

/* ---------------------------------------------------------
sp_ThemMonVaoDon — Them 1 mon vao don dang cho
Muc dich : bo sung dong chi tiet cho don vua tao.
Giai thich:
  (1) don phai o Cho xac nhan;
  (2) mon phai dung nha hang cua don (BR3);
  (3) DonGia sao chep gia hien tai cua mon thoi diem dat;
  (4) khong them trung mon da co trong don.
--------------------------------------------------------- */
CREATE PROCEDURE sp_ThemMonVaoDon
    @MaDon CHAR(5), @MaMon CHAR(5), @SoLuong INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DonHang WHERE MaDon = @MaDon)
    BEGIN PRINT N'Đơn không tồn tại.'; RETURN; END
    IF NOT EXISTS (SELECT 1 FROM DonHang
                   WHERE MaDon = @MaDon AND TrangThai = N'Chờ xác nhận')
    BEGIN PRINT N'Chỉ thêm món cho đơn ở trạng thái Chờ xác nhận.'; RETURN; END
    IF NOT EXISTS (SELECT 1 FROM MonAn WHERE MaMon = @MaMon)
    BEGIN PRINT N'Món không tồn tại.'; RETURN; END
    IF EXISTS (
        SELECT 1 FROM DonHang AS dh INNER JOIN MonAn AS m ON m.MaMon = @MaMon
        WHERE dh.MaDon = @MaDon AND dh.MaNH <> m.MaNH)
    BEGIN PRINT N'Món không thuộc nhà hàng của đơn, không thêm.'; RETURN; END
    IF EXISTS (SELECT 1 FROM ChiTietDonHang
               WHERE MaDon = @MaDon AND MaMon = @MaMon)
    BEGIN PRINT N'Món này đã có trong đơn.'; RETURN; END
    INSERT INTO ChiTietDonHang (MaDon, MaMon, SoLuong, DonGia)
    SELECT @MaDon, @MaMon, @SoLuong, DonGia FROM MonAn WHERE MaMon = @MaMon;
    PRINT N'Đã thêm món ' + @MaMon + N' vào đơn ' + @MaDon;
END;
GO

/* ---------------------------------------------------------
sp_XacNhanDonHang — Cho xac nhan -> Da xac nhan
Muc dich : chuc nang "xac nhan don".
Giai thich: trigger phia duoi chan neu co mon Ngung ban.
--------------------------------------------------------- */
CREATE PROCEDURE sp_XacNhanDonHang @MaDon CHAR(5)
AS
BEGIN
    UPDATE DonHang SET TrangThai = N'Đã xác nhận'
    WHERE MaDon = @MaDon AND TrangThai = N'Chờ xác nhận';
    IF @@ROWCOUNT = 0
        PRINT N'Không xác nhận được: đơn chưa ở trạng thái Chờ xác nhận.';
    ELSE
        PRINT N'Đã xác nhận đơn ' + @MaDon;
END;
GO

/* ---------------------------------------------------------
sp_HoanThanhDonHang — Da xac nhan -> Hoan thanh
Muc dich : chuc nang "hoan thanh don"; trigger cong doanh thu.
--------------------------------------------------------- */
CREATE PROCEDURE sp_HoanThanhDonHang @MaDon CHAR(5)
AS
BEGIN
    UPDATE DonHang SET TrangThai = N'Hoàn thành'
    WHERE MaDon = @MaDon AND TrangThai = N'Đã xác nhận';
    IF @@ROWCOUNT = 0
        PRINT N'Không hoàn thành được: đơn chưa ở trạng thái Đã xác nhận.';
    ELSE
        PRINT N'Đã hoàn thành đơn ' + @MaDon;
END;
GO

/* ---------------------------------------------------------
sp_HuyDonHang — Cho/Da xac nhan -> Da huy
Muc dich : chuc nang "huy don"; don huy khong tinh doanh thu.
--------------------------------------------------------- */
CREATE PROCEDURE sp_HuyDonHang @MaDon CHAR(5)
AS
BEGIN
    UPDATE DonHang SET TrangThai = N'Đã hủy'
    WHERE MaDon = @MaDon
      AND TrangThai IN (N'Chờ xác nhận', N'Đã xác nhận');
    IF @@ROWCOUNT = 0
        PRINT N'Không hủy được: đơn đã Hoàn thành/Đã hủy hoặc không tồn tại.';
    ELSE
        PRINT N'Đã hủy đơn ' + @MaDon;
END;
GO

/* =============================================================
   PHAN 2: TRIGGER NGHIEP VU (di kem phan cap nhat)
   ============================================================= */
DROP TRIGGER IF EXISTS trg_XacNhan_ChanMonNgungBan;
DROP TRIGGER IF EXISTS trg_CongDoanhThuKhiHoanThanh;
DROP TRIGGER IF EXISTS trg_ChiTiet_ChanSaiNhaHang;
DROP TRIGGER IF EXISTS trg_ChanThayDoiDonHoanThanh;
GO

/* Trigger T1: chan xac nhan don co mon Ngung ban */
CREATE TRIGGER trg_XacNhan_ChanMonNgungBan ON DonHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(TrangThai)
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM inserted AS i
            INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = i.MaDon
            INNER JOIN MonAn AS m ON m.MaMon = ct.MaMon
            WHERE i.TrangThai = N'Đã xác nhận' AND m.TrangThai = N'Ngừng bán'
        )
        BEGIN
            RAISERROR(N'Không xác nhận được đơn: có món đang Ngừng bán.', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END;
GO

/* Trigger T2: cong doanh thu khi chuyen vao Hoan thanh (khong cong 2 lan) */
CREATE TRIGGER trg_CongDoanhThuKhiHoanThanh ON DonHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(TrangThai)
    BEGIN
        UPDATE nh
        SET DoanhThu = nh.DoanhThu + x.TienHoanThanh
        FROM NhaHang AS nh
        INNER JOIN (
            SELECT dh.MaNH, SUM(ct.SoLuong * ct.DonGia) AS TienHoanThanh
            FROM inserted AS i
            INNER JOIN deleted AS d ON d.MaDon = i.MaDon
            INNER JOIN DonHang AS dh ON dh.MaDon = i.MaDon
            INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = i.MaDon
            WHERE i.TrangThai = N'Hoàn thành' AND d.TrangThai <> N'Hoàn thành'
            GROUP BY dh.MaNH
        ) AS x ON x.MaNH = nh.MaNH;
    END
END;
GO

/* Trigger T3: chan them mon khac nha hang cua don */
CREATE TRIGGER trg_ChiTiet_ChanSaiNhaHang ON ChiTietDonHang
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN DonHang AS dh ON dh.MaDon = i.MaDon
        INNER JOIN MonAn AS m ON m.MaMon = i.MaMon
        WHERE m.MaNH <> dh.MaNH
    )
    BEGIN
        RAISERROR(N'Không thêm được món: món không thuộc nhà hàng của đơn.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

/* Trigger T4: chan thay doi don da Hoan thanh */
CREATE TRIGGER trg_ChanThayDoiDonHoanThanh ON DonHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(TrangThai)
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM inserted AS i
            INNER JOIN deleted AS d ON d.MaDon = i.MaDon
            WHERE d.TrangThai = N'Hoàn thành' AND i.TrangThai <> N'Hoàn thành'
        )
        BEGIN
            RAISERROR(N'Không thay đổi được đơn đã Hoàn thành.', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END;
GO

/* =============================================================
   PHAN 3: VI DU CHAY THAT (ma rieng, khong pha du lieu demo B4)
   ============================================================= */

/* Buoc 1: them nha hang, khach, mon */
EXEC sp_ThemNhaHang   N'NH041', N'Quán Cập Nhật Demo', N'5 Đường Test, Q.1', N'0900000041';
EXEC sp_ThemKhachHang N'KH041', N'Khách Cập Nhật Demo', N'7 Đường Test, Q.1', N'0900000041';
EXEC sp_ThemMonAn     N'MM141', N'NH041', N'Bún test đặc biệt', N'Món chính', 45000;
GO

/* Buoc 2: tao don, them mon 2 phan */
EXEC sp_TaoDonHang     N'DH040', N'KH041', N'NH041';
EXEC sp_ThemMonVaoDon  N'DH040', N'MM141', 2;

SELECT MaDon, TrangThai FROM DonHang WHERE MaDon = N'DH040';            -- Chờ xác nhận
SELECT MaMon, SoLuong, DonGia FROM ChiTietDonHang WHERE MaDon = N'DH040'; -- 2 x 45.000
GO

/* Buoc 3: xac nhan roi hoan thanh -> doanh thu NH041 = 90.000 */
EXEC sp_XacNhanDonHang   N'DH040';
EXEC sp_HoanThanhDonHang N'DH040';

SELECT MaNH, DoanhThu FROM NhaHang WHERE MaNH = N'NH041';              -- 90.000
SELECT MaDon, TrangThai FROM DonHang WHERE MaDon = N'DH040';            -- Hoàn thành
GO

/* Buoc 4: tao don thu 2 roi huy -> doanh thu KHONG tang */
EXEC sp_TaoDonHang    N'DH041', N'KH041', N'NH041';
EXEC sp_ThemMonVaoDon N'DH041', N'MM141', 1;
EXEC sp_HuyDonHang    N'DH041';

SELECT MaDon, TrangThai FROM DonHang WHERE MaDon = N'DH041';            -- Đã hủy
SELECT DoanhThu FROM NhaHang WHERE MaNH = N'NH041';                    -- vẫn 90.000
GO

/* Buoc 5: sua gia mon -> don cu giu gia cu */
EXEC sp_SuaMonAn N'MM141', N'Bún test đặc biệt', N'Món chính', 50000, N'Còn bán';

SELECT DonGia FROM MonAn WHERE MaMon = N'MM141';                       -- 50.000
SELECT DonGia FROM ChiTietDonHang WHERE MaDon = N'DH040' AND MaMon = N'MM141'; -- vẫn 45.000
GO

/* Buoc 6: sua thong tin khach va nha hang */
EXEC sp_SuaKhachHang N'KH041', N'Khách Cập Nhật (đã sửa)', N'9 Đường Test mới', N'0900000099';
EXEC sp_SuaNhaHang   N'NH041', N'Quán Cập Nhật Demo (sửa)', N'10 Đường Test mới', N'0900000088';

SELECT MaKH, TenKH, DiaChiGiao FROM KhachHang WHERE MaKH = N'KH041';
SELECT MaNH, TenNH, DiaChi FROM NhaHang WHERE MaNH = N'NH041';
GO
