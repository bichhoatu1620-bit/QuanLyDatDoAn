/* ############################################################################
   PHAN 6 (B8) — KICH BAN KIEM THU (Nhom A dung / Nhom B bi chan)
   Nguon: B8_TestScenarios.sql
   ############################################################################ */


/* =============================================================
   BÀI TẬP LỚN CƠ SỞ DỮ LIỆU — HỆ THỐNG ĐẶT ĐỒ ĂN ONLINE
   B8: KỊCH BẢN KIỂM THỬ (đúng / bị chặn)
   Chạy sau: B3 -> B4 -> B6 -> B7
   Nguyên tắc:
     - Dùng mã riêng NH031, KH031, MM101.., DH030.. để không phá dữ liệu demo B4
     - Phần 0 dọn dữ liệu test cũ và tính lại DoanhThu -> chạy lại nhiều lần được
     - Mỗi kịch bản ghi: MỤC ĐÍCH – THAO TÁC – KẾT QUẢ MONG ĐỢI
   ============================================================= */

USE QuanLyDatDoAn;
GO

/* =============================================================
   PHẦN 0: DỌN DỮ LIỆU TEST CŨ VÀ TÍNH LẠI DOANH THU
   Mục đích   : đưa CSDL về trạng thái sạch trước khi chạy kịch bản.
   Giải thích : xóa chi tiết/đơn test trước, rồi món/khách/nhà hàng test;
                sau đó tính lại DoanhThu từ đơn Hoàn thành (UPDATE cột
                DoanhThu không kích hoạt trigger vì trigger theo cột TrangThai).
   Kết quả mong đợi: không còn DH030..DH034, MM101..MM103, KH031, NH031;
                DoanhThu NH001 = 189.000 như dữ liệu demo B4.
   ============================================================= */
DELETE FROM ChiTietDonHang WHERE MaDon IN (N'DH030', N'DH031', N'DH032', N'DH033', N'DH034');
DELETE FROM DonHang        WHERE MaDon IN (N'DH030', N'DH031', N'DH032', N'DH033', N'DH034');
DELETE FROM MonAn          WHERE MaMon IN (N'MM101', N'MM102', N'MM103');
DELETE FROM KhachHang      WHERE MaKH = N'KH031';
DELETE FROM NhaHang        WHERE MaNH = N'NH031';

UPDATE nh
SET DoanhThu = ISNULL(x.TienHoanThanh, 0)
FROM NhaHang AS nh
LEFT JOIN (
    SELECT dh.MaNH, SUM(ct.SoLuong * ct.DonGia) AS TienHoanThanh
    FROM DonHang AS dh
    INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
    WHERE dh.TrangThai = N'Hoàn thành'
    GROUP BY dh.MaNH
) AS x ON x.MaNH = nh.MaNH;
GO

/* =============================================================
   NHÓM A: CÁC KỊCH BẢN ĐÚNG — THAO TÁC HỢP LỆ, MONG ĐỢI THÀNH CÔNG
   ============================================================= */

/* ---------------------------------------------------------
A1. Thêm nhà hàng mới qua stored procedure
Mục đích   : kiểm tra chức năng thêm nhà hàng.
Thao tác   : EXEC sp_ThemNhaHang.
Kết quả mong đợi: thêm NH031 thành công; DoanhThu mặc định = 0.
--------------------------------------------------------- */
EXEC sp_ThemNhaHang N'NH031', N'Quán Kiểm Thử', N'99 Đường Test, P.Bến Nghé, Q.1', N'0909999031';

SELECT MaNH, TenNH, DoanhThu FROM NhaHang WHERE MaNH = N'NH031';  -- DoanhThu = 0
GO

/* ---------------------------------------------------------
A2. Thêm khách hàng mới
Mục đích   : kiểm tra chức năng thêm khách.
Kết quả mong đợi: KH031 xuất hiện trong KhachHang.
--------------------------------------------------------- */
EXEC sp_ThemKhachHang N'KH031', N'Khách Kiểm Thử', N'1 Đường Test, Q.1', N'0909999031';

SELECT MaKH, TenKH, DiaChiGiao FROM KhachHang WHERE MaKH = N'KH031';
GO

/* ---------------------------------------------------------
A3. Thêm món cho nhà hàng test
Mục đích   : kiểm tra chức năng thêm món; giá khởi tạo 50.000.
Kết quả mong đợi: MM101 (NH031) TrangThai = N'Còn bán', DonGia = 50.000.
--------------------------------------------------------- */
EXEC sp_ThemMonAn N'MM101', N'NH031', N'Cơm chiên test', N'Món chính', 50000, N'Còn bán';

SELECT MaMon, MaNH, TenMon, DonGia, TrangThai FROM MonAn WHERE MaMon = N'MM101';
GO

/* ---------------------------------------------------------
A4. Tạo đơn mới và thêm món vào đơn (giá được sao chép tại thời điểm đặt)
Mục đích   : kiểm tra sp_TaoDonHang và sp_ThemMonVaoDon.
Kết quả mong đợi:
  - DH030 trạng thái Chờ xác nhận, mã KH031, mã NH031;
  - chi tiết: MM101, SoLuong = 2, DonGia = 50.000;
  - fn_TinhTienDonHang('DH030') = 100.000.
--------------------------------------------------------- */
EXEC sp_TaoDonHang N'DH030', N'KH031', N'NH031';
EXEC sp_ThemMonVaoDon N'DH030', N'MM101', 2;

SELECT MaDon, MaKH, MaNH, TrangThai FROM DonHang WHERE MaDon = N'DH030';
SELECT MaDon, MaMon, SoLuong, DonGia FROM ChiTietDonHang WHERE MaDon = N'DH030';
SELECT dbo.fn_TinhTienDonHang(N'DH030') AS TienDH030;   -- 100.000
GO

/* ---------------------------------------------------------
A5. Xác nhận đơn hợp lệ (toàn món còn bán)
Mục đích   : trigger T1 cho phép khi không có món ngừng bán.
Kết quả mong đợi: DH030 chuyển sang N'Đã xác nhận', không báo lỗi.
--------------------------------------------------------- */
EXEC sp_XacNhanDonHang N'DH030';

SELECT MaDon, TrangThai FROM DonHang WHERE MaDon = N'DH030';  -- Đã xác nhận
GO

/* ---------------------------------------------------------
A6. Hoàn thành đơn -> trigger T2 cộng doanh thu đúng một lần
Mục đích   : kiểm tra cộng doanh thu khi chuyển sang Hoàn thành.
Kết quả mong đợi:
  - DH030 = N'Hoàn thành';
  - NH031.DoanhThu = 100.000 (2 * 50.000);
  - view v_DoanhThuTinhLai khớp cột DoanhThu của NH031.
--------------------------------------------------------- */
EXEC sp_HoanThanhDonHang N'DH030';

SELECT MaNH, DoanhThu FROM NhaHang WHERE MaNH = N'NH031';    -- 100.000
SELECT DoanhThuTinhLai FROM v_DoanhThuTinhLai WHERE MaNH = N'NH031';  -- 100.000
GO

/* ---------------------------------------------------------
A7. Sửa giá món KHÔNG đổi giá của đơn cũ (lưu giá tại thời điểm đặt)
Mục đích   : kiểm tra BR5: ChiTietDonHang.DonGia độc lập với MonAn.DonGia.
Thao tác   : tăng giá MM101 lên 55.000 qua sp_SuaMonAn.
Kết quả mong đợi:
  - MonAn.DonGia = 55.000;
  - ChiTietDonHang của DH030 vẫn DonGia = 50.000.
--------------------------------------------------------- */
EXEC sp_SuaMonAn N'MM101', N'Cơm chiên test', N'Món chính', 55000, N'Còn bán';

SELECT DonGia FROM MonAn            WHERE MaMon = N'MM101';   -- 55.000
SELECT DonGia FROM ChiTietDonHang   WHERE MaDon = N'DH030' AND MaMon = N'MM101';  -- 50.000
GO

/* ---------------------------------------------------------
A8. Hủy đơn hợp lệ -> không tính doanh thu
Mục đích   : đơn Đã hủy không được cộng vào DoanhThu.
Kết quả mong đợi:
  - DH031 = N'Đã hủy';
  - NH031.DoanhThu vẫn = 100.000 (không cộng thêm 55.000).
--------------------------------------------------------- */
EXEC sp_TaoDonHang   N'DH031', N'KH031', N'NH031';
EXEC sp_ThemMonVaoDon N'DH031', N'MM101', 1;
EXEC sp_HuyDonHang   N'DH031';

SELECT MaDon, TrangThai FROM DonHang WHERE MaDon = N'DH031';  -- Đã hủy
SELECT DoanhThu FROM NhaHang WHERE MaNH = N'NH031';          -- vẫn 100.000
GO

/* ---------------------------------------------------------
A9. KIỂM THỬ ĐA DÒNG: xác nhận và hoàn thành NHIỀU ĐƠN trong cùng 1 lệnh
Mục đích   : chứng minh trigger đúng khi tác động nhiều dòng (không vòng lặp).
Kết quả mong đợi:
  - DH032, DH033 cùng chuyển Đã xác nhận rồi Hoàn thành;
  - NH001.DoanhThu = 189.000 + 45.000 (MM001 x1) + 42.000 (MM002 x1) = 276.000;
  - tổng tiền hai đơn qua hàm: 45.000 + 42.000 = 87.000.
--------------------------------------------------------- */
EXEC sp_TaoDonHang    N'DH032', N'KH031', N'NH001';
EXEC sp_ThemMonVaoDon N'DH032', N'MM001', 1;
EXEC sp_TaoDonHang    N'DH033', N'KH031', N'NH001';
EXEC sp_ThemMonVaoDon N'DH033', N'MM002', 1;

-- Xác nhận hàng loạt (trigger T1 quét cả 2 dòng, đều món Còn bán)
UPDATE DonHang
SET TrangThai = N'Đã xác nhận'
WHERE MaDon IN (N'DH032', N'DH033');

-- Hoàn thành hàng loạt (trigger T2 gộp tổng 87.000 của 2 đơn)
UPDATE DonHang
SET TrangThai = N'Hoàn thành'
WHERE MaDon IN (N'DH032', N'DH033')
  AND TrangThai = N'Đã xác nhận';

SELECT MaDon, TrangThai FROM DonHang WHERE MaDon IN (N'DH032', N'DH033');
SELECT DoanhThu FROM NhaHang WHERE MaNH = N'NH001';   -- 276.000
SELECT dbo.fn_TinhTienDonHang(N'DH032') AS TienDH032,  -- 45.000
       dbo.fn_TinhTienDonHang(N'DH033') AS TienDH033;  -- 42.000
GO

/* =============================================================
   NHÓM B: CÁC KỊCH BẢN BỊ CHẶN — MONG ĐỢI LỖI / ROLLBACK / KHÔNG ĐỔI DỮ LIỆU
   ============================================================= */

/* ---------------------------------------------------------
B1. T1 chặn xác nhận đơn có món Ngừng bán (DH018 chứa MM007)
Mục đích   : kiểm tra trigger trg_XacNhan_ChanMonNgungBan.
Kết quả mong đợi:
  - Báo lỗi severity 16: 'Không xác nhận được đơn: có món đang Ngừng bán.';
  - DH018 GIỮ NGUYÊN N'Chờ xác nhận'; doanh thu không đổi.
--------------------------------------------------------- */
EXEC sp_XacNhanDonHang N'DH018';
GO

SELECT MaDon, TrangThai FROM DonHang WHERE MaDon = N'DH018';  -- vẫn Chờ xác nhận
GO

/* ---------------------------------------------------------
B2. T3 chặn thêm món khác nhà hàng của đơn (INSERT trực tiếp)
Mục đích   : kiểm tra trigger trg_ChiTiet_ChanSaiNhaHang ở tầng bảng.
Thao tác   : thêm MM005 (NH002) vào DH032 (NH001).
Kết quả mong đợi:
  - Báo lỗi: 'món không thuộc nhà hàng của đơn'; rollback;
  - ChiTietDonHang KHÔNG thêm dòng MM005 cho DH032.
--------------------------------------------------------- */
INSERT INTO ChiTietDonHang (MaDon, MaMon, SoLuong, DonGia)
VALUES (N'DH032', N'MM005', 1, 40000);
GO

SELECT COUNT(*) AS SoDongMM005_CuaDH032
FROM ChiTietDonHang
WHERE MaDon = N'DH032' AND MaMon = N'MM005';   -- 0
GO

/* ---------------------------------------------------------
B3. T4 chặn đổi trạng thái đơn đã Hoàn thành (cố hủy DH001)
Mục đích   : kiểm tra trigger trg_ChanThayDoiDonHoanThanh.
Kết quả mong đợi:
  - Báo lỗi: 'Không thay đổi được đơn đã Hoàn thành.'; rollback;
  - DH001 vẫn N'Hoàn thành'.
--------------------------------------------------------- */
UPDATE DonHang SET TrangThai = N'Đã hủy' WHERE MaDon = N'DH001';
GO

SELECT MaDon, TrangThai FROM DonHang WHERE MaDon = N'DH001';  -- vẫn Hoàn thành
GO

/* ---------------------------------------------------------
B4. T2 không cộng doanh thu lần thứ hai cho đơn đã Hoàn thành
Mục đích   : kiểm tra chống cộng hai lần (BR10).
Thao tác   : cập nhật lại TrangThai = N'Hoàn thành' trên DH001.
Kết quả mong đợi:
  - Không lỗi, nhưng NH001.DoanhThu KHÔNG đổi (vẫn 276.000);
  - vì điều kiện d.TrangThai <> N'Hoàn thành' trong trigger không thỏa.
--------------------------------------------------------- */
UPDATE DonHang SET TrangThai = N'Hoàn thành' WHERE MaDon = N'DH001';

SELECT DoanhThu FROM NhaHang WHERE MaNH = N'NH001';   -- vẫn 276.000
GO

/* ---------------------------------------------------------
B5. Stored Procedure chặn tạo đơn khi mã khách không tồn tại
Mục đích   : kiểm tra kiểm tra đầu vào của sp_TaoDonHang.
Kết quả mong đợi:
  - PRINT 'Khách hàng không tồn tại.';
  - DH034 không được tạo trong DonHang.
--------------------------------------------------------- */
EXEC sp_TaoDonHang N'DH034', N'KH999', N'NH001';

SELECT COUNT(*) AS TonTaiDH034 FROM DonHang WHERE MaDon = N'DH034';  -- 0
GO

/* ---------------------------------------------------------
B6. Stored Procedure chặn thêm món vào đơn không ở trạng thái Chờ
Mục đích   : bảo vệ chi tiết đơn đã xác nhận/hoàn thành/hủy.
Kết quả mong đợi:
  - PRINT 'Chỉ thêm món cho đơn ở trạng thái Chờ xác nhận.';
  - DH030 vẫn chỉ 1 dòng chi tiết.
--------------------------------------------------------- */
EXEC sp_ThemMonVaoDon N'DH030', N'MM101', 1;

SELECT COUNT(*) AS SoDongChiTietDH030 FROM ChiTietDonHang WHERE MaDon = N'DH030';  -- 1
GO

/* ---------------------------------------------------------
B7. Stored Procedure chặn trùng tên món trong cùng một nhà hàng
Mục đích   : kết hợp kiểm tra trong SP và ràng buộc UNIQUE (MaNH, TenMon) ở B3.
Kết quả mong đợi: PRINT 'Tên món đã có trong nhà hàng này.'; không thêm MM102.
--------------------------------------------------------- */
EXEC sp_ThemMonAn N'MM102', N'NH031', N'Cơm chiên test', N'Món chính', 60000, N'Còn bán';

SELECT COUNT(*) AS TonTaiMM102 FROM MonAn WHERE MaMon = N'MM102';  -- 0
GO

/* ---------------------------------------------------------
B8. Ràng buộc CHECK chặn món có đơn giá âm (kiểm tra cấp bảng)
Mục đích   : minh họa ràng buộc CK_MonAn_DonGia từ B3 hoạt động độc lập trigger.
Kết quả mong đợi: lỗi ràng buộc CHECK; MM103 không được thêm.
--------------------------------------------------------- */
INSERT INTO MonAn (MaMon, MaNH, TenMon, LoaiMon, DonGia, TrangThai)
VALUES (N'MM103', N'NH031', N'Món giá âm', N'Ăn vặt', -5, N'Còn bán');

SELECT COUNT(*) AS TonTaiMM103 FROM MonAn WHERE MaMon = N'MM103';  -- 0
GO

/* =============================================================
   PHẦN C: TỔNG KIỂM TRA SAI/SAU KIỂM THỬ
   ============================================================= */

/* C1. Trạng thái các đơn test
   Mong đợi: DH030 Hoàn thành; DH031 Đã hủy; DH032, DH033 Hoàn thành;
             DH018 vẫn Chờ xác nhận; DH034 không tồn tại. */
SELECT MaDon, TrangThai FROM DonHang
WHERE MaDon IN (N'DH018', N'DH030', N'DH031', N'DH032', N'DH033')
ORDER BY MaDon;
GO

/* C2. Đối chiếu doanh thu: cột DoanhThu và view tính lại phải khớp
   Mong đợi: 0 dòng lệch ở toàn bộ nhà hàng. */
SELECT nh.MaNH, nh.DoanhThu, v.DoanhThuTinhLai
FROM NhaHang AS nh
INNER JOIN v_DoanhThuTinhLai AS v ON v.MaNH = nh.MaNH
WHERE nh.DoanhThu <> v.DoanhThuTinhLai;
GO

/* C3. Doanh thu các nhà hàng sau kiểm thử
   Mong đợi: NH001 = 276.000; NH031 = 100.000; các giá trị khác giữ như B4. */
SELECT MaNH, TenNH, DoanhThu
FROM NhaHang
WHERE MaNH IN (N'NH001', N'NH002', N'NH006', N'NH031')
ORDER BY MaNH;
GO

/* C4. Tổng tiền toàn bộ đơn hoàn thành khớp doanh thu cộng dồn
   Mong đợi: hai cột tổng bằng nhau (tổng cộng gồm cả đơn test A6, A9). */
SELECT
    (SELECT SUM(DoanhThu) FROM NhaHang)                        AS TongDoanhThuCot,
    (SELECT SUM(SoLuong * DonGia)
     FROM ChiTietDonHang ct
     JOIN DonHang dh ON dh.MaDon = ct.MaDon
     WHERE dh.TrangThai = N'Hoàn thành')                       AS TongTinhTuDon;
GO
