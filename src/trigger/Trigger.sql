/* ############################################################################
   PHAN 5 (B7) — TRIGGERS
   Nguon: B7_Triggers.sql
   ############################################################################ */


/* =============================================================
   BÀI TẬP LỚN CƠ SỞ DỮ LIỆU — HỆ THỐNG ĐẶT ĐỒ ĂN ONLINE
   B7: TRIGGERS (4 cái)
   Chạy sau: B3 (bảng) + B4 (dữ liệu) + B6 (thủ tục)
   Yêu cầu:
     1. Chặn xác nhận đơn có món Ngừng bán
     2. Cộng doanh thu khi đơn chuyển sang Hoàn thành (không cộng 2 lần)
     3. Chặn thêm món khác nhà hàng của đơn
     4. (bổ sung) Chặn thay đổi / hủy đơn đã Hoàn thành
   Nguyên tắc quan trọng: xử lý theo TẬP DÙNG bảng inserted/deleted,
   không duyệt dòng từng cái -> đúng khi cập nhật NHIỀU DÒNG cùng lúc.
   ============================================================= */

USE QuanLyDatDoAn;
GO

/* =============================================================
   PHẦN 0: XÓA TRIGGER CŨ ĐỂ CHẠY LẠI
   Mục đích   : tránh lỗi trùng tên trigger.
   Giải thích : DROP TRIGGER IF EXISTS theo từng trigger.
   Kết quả mong đợi: không còn trigger cũ trên DonHang, ChiTietDonHang.
   ============================================================= */
DROP TRIGGER IF EXISTS trg_XacNhan_ChanMonNgungBan;
DROP TRIGGER IF EXISTS trg_CongDoanhThuKhiHoanThanh;
DROP TRIGGER IF EXISTS trg_ChiTiet_ChanSaiNhaHang;
DROP TRIGGER IF EXISTS trg_ChanThayDoiDonHoanThanh;
GO

/* =============================================================
   PHẦN 1: TRIGGER CHẶN XÁC NHẬN ĐƠN CÓ MÓN NGỪNG BÁN
   Bảng kích hoạt: DonHang (sau khi UPDATE trạng thái)
   ============================================================= */
/* ---------------------------------------------------------
Trigger T1 — trg_XacNhan_ChanMonNgungBan
Mục đích   : chỉ cho xác nhận khi mọi món trong đơn Còn bán (BR8).
Giải thích :
  - AFTER UPDATE; IF UPDATE(TrangThai) để chỉ chạy khi cột trạng thái đổi.
  - Bảng inserted chứa các dòng VỪA được cập nhật (đa dòng vẫn đủ).
  - Nối ChiTietDonHang theo MaDon, nối MonAn theo MaMon;
    nếu có dòng nào i.TrangThai = N'Đã xác nhận' mà món Ngừng bán
    thì RAISERROR rồi ROLLBACK TRANSACTION (hủy toàn bộ thay đổi).
  - Đa dòng: câu EXISTS quét trên toàn bộ inserted, không dùng con trỏ/vòng lặp.
Kết quả mong đợi:
  - Đơn toàn món Còn bán: xác nhận thành công.
  - DH018 (chứa MM007 Ngừng bán): báo lỗi 16, trạng thái giữ nguyên Chờ xác nhận.
--------------------------------------------------------- */
CREATE TRIGGER trg_XacNhan_ChanMonNgungBan
ON DonHang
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
            INNER JOIN MonAn AS m           ON m.MaMon = ct.MaMon
            WHERE i.TrangThai = N'Đã xác nhận'
              AND m.TrangThai = N'Ngừng bán'
        )
        BEGIN
            RAISERROR(N'Không xác nhận được đơn: có món đang Ngừng bán.', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END;
GO

/* =============================================================
   PHẦN 2: TRIGGER CỘNG DOANH THU KHI ĐƠN HOÀN THÀNH
   Bảng kích hoạt: DonHang (sau khi UPDATE trạng thái)
   ============================================================= */
/* ---------------------------------------------------------
Trigger T2 — trg_CongDoanhThuKhiHoanThanh
Mục đích   : cộng tiền đơn vào DoanhThu nhà hàng khi đơn thành Hoàn thành (BR9, BR10).
Giải thích :
  - inserted = trạng thái MỚI, deleted = trạng thái CŨ của chính các dòng đó.
  - Điều kiện: i.TrangThai = N'Hoàn thành' VÀ d.TrangThai <> N'Hoàn thành'
    => chỉ cộng ở LẦN CHUYỂN vào Hoàn thành; cập nhật lại đơn đã hoàn thành
       sẽ không cộng thêm (chống cộng hai lần).
  - Cộng theo nhóm MaNH từ các dòng chi tiết: SUM(SoLuong * DonGia);
    một lần UPDATE nhiều đơn cùng lúc vẫn gộp đúng tổng (xử lý theo tập).
  - Đơn Chờ / Đã xác nhận / Đã hủy không thỏa điều kiện nên không cộng.
Kết quả mong đợi:
  - Hoàn thành DH013: NH001 DoanhThu tăng 45.000 (MM001 x1).
  - Hoàn thành hàng loạt nhiều đơn: doanh thu tăng đúng tổng tất cả các đơn đó.
  - Chạy lại thao tác hoàn thành trên đơn đã Hoàn thành: DoanhThu không đổi.
--------------------------------------------------------- */
CREATE TRIGGER trg_CongDoanhThuKhiHoanThanh
ON DonHang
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
            SELECT  dh.MaNH,
                    SUM(ct.SoLuong * ct.DonGia) AS TienHoanThanh
            FROM inserted AS i
            INNER JOIN deleted AS d  ON d.MaDon = i.MaDon
            INNER JOIN DonHang AS dh ON dh.MaDon = i.MaDon
            INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = i.MaDon
            WHERE i.TrangThai = N'Hoàn thành'
              AND d.TrangThai <> N'Hoàn thành'
            GROUP BY dh.MaNH
        ) AS x ON x.MaNH = nh.MaNH;
    END
END;
GO

/* =============================================================
   PHẦN 3: TRIGGER CHẶN THÊM MÓN KHÁC NHÀ HÀNG CỦA ĐƠN
   Bảng kích hoạt: ChiTietDonHang (sau khi INSERT)
   ============================================================= */
/* ---------------------------------------------------------
Trigger T3 — trg_ChiTiet_ChanSaiNhaHang
Mục đích   : mọi món trong đơn phải thuộc đúng nhà hàng của đơn (BR3).
Giải thích :
  - AFTER INSERT trên ChiTietDonHang; bảng inserted chứa các dòng vừa thêm.
  - Nối DonHang theo MaDon, MonAn theo MaMon; nếu m.MaNH <> dh.MaNH
    thì RAISERROR và ROLLBACK (dòng chi tiết không được lưu).
  - INSERT nhiều dòng một lệnh: EXISTS quét cả tập inserted; chỉ cần một dòng
    sai nhà hàng là toàn bộ lệnh bị hủy, đảm bảo dữ liệu nhất quán.
Kết quả mong đợi:
  - Thêm món đúng nhà hàng: thành công.
  - Thêm MM005 (NH002) vào đơn của NH001: báo lỗi 16, rollback, không có dòng nào thêm.
--------------------------------------------------------- */
CREATE TRIGGER trg_ChiTiet_ChanSaiNhaHang
ON ChiTietDonHang
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN DonHang AS dh ON dh.MaDon = i.MaDon
        INNER JOIN MonAn  AS m  ON m.MaMon = i.MaMon
        WHERE m.MaNH <> dh.MaNH
    )
    BEGIN
        RAISERROR(N'Không thêm được món: món không thuộc nhà hàng của đơn.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

/* =============================================================
   PHẦN 4: (BỔ SUNG) CHẶN THAY ĐỔI ĐƠN ĐÃ HOÀN THÀNH
   Bảng kích hoạt: DonHang (sau khi UPDATE)
   ============================================================= */
/* ---------------------------------------------------------
Trigger T4 — trg_ChanThayDoiDonHoanThanh
Mục đích   : đơn Hoàn thành là dữ liệu đã chốt, không được chuyển trạng thái khác.
Giải thích : so sánh deleted (trạng thái cũ) và inserted (trạng thái mới);
              nếu cũ là Hoàn thành mà mới khác đi thì rollback.
              Bổ sung cho SP hủy ở B6: chặn cả thao tác UPDATE trực tiếp ngoài SP.
Kết quả mong đợi: UPDATE đổi DH001 khỏi Hoàn thành bị báo lỗi và hủy thay đổi.
--------------------------------------------------------- */
CREATE TRIGGER trg_ChanThayDoiDonHoanThanh
ON DonHang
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
            WHERE d.TrangThai = N'Hoàn thành'
              AND i.TrangThai <> N'Hoàn thành'
        )
        BEGIN
            RAISERROR(N'Không thay đổi được đơn đã Hoàn thành.', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END;
GO

/* =============================================================
   PHẦN 5: KIỂM TRA TRIGGER ĐÃ TẠO
   Mục đích   : xem danh sách trigger và bảng gắn trigger.
   Giải thích : tra sys.triggers; cột is_instead_of_trigger = 0 nghĩa là AFTER trigger.
   Kết quả mong đợi: 4 trigger; 3 trên DonHang, 1 trên ChiTietDonHang.
   ============================================================= */
SELECT  t.name                AS TenTrigger,
        OBJECT_NAME(t.parent_id) AS BangGanTrigger,
        t.type_desc              AS LoaiTrigger
FROM sys.triggers AS t
ORDER BY BangGanTrigger, TenTrigger;
GO

/* =============================================================
   GHI CHÚ KHI VẤN ĐÁP
   - Vì sao dùng AFTER thay vì INSTEAD OF: với nghiệp vụ này, chỉ cần kiểm tra
     và hủy khi vi phạm; AFTER + ROLLBACK đủ đơn giản, dễ giải thích.
   - Vì sao không duyệt từng dòng (WHILE/con trỏ): bảng inserted/deleted chứa
     toàn bộ dòng bị tác động; phép JOIN và GROUP BY trên tập chạy đúng cho
     cả lệnh INSERT/UPDATE nhiều dòng.
   - Thứ tự kích hoạt 2 trigger AFTER UPDATE trên DonHang không phụ thuộc
     vào tên; logic hai trigger độc lập điều kiện nên không xung đột.
   =============================================================
   HẾT B7 — Sang B8: kịch bản kiểm thử đúng/sai (gồm cả tác động nhiều dòng)
   ============================================================= */

GO
