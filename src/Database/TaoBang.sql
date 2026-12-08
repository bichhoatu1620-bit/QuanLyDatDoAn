/* ############################################################################
   PHAN 1 (B3) — TAO DATABASE QuanLyDatDoAn VA CAC BANG + RANG BUOC
   Nguon: B3_CreateDatabase.sql
   ############################################################################ */


/* =============================================================
   BÀI TẬP LỚN CƠ SỞ DỮ LIỆU — HỆ THỐNG ĐẶT ĐỒ ĂN ONLINE
   B3: TẠO CSDL QuanLyDatDoAn VÀ 5 BẢNG (T-SQL / SQL Server)
   Cách chạy: mở file trong SSMS -> kết nối -> Execute (F5)
   Quy ước: mỗi đoạn có ghi MỤC ĐÍCH – GIẢI THÍCH – KẾT QUẢ MONG ĐỢI
   ============================================================= */

SET NOCOUNT ON;  -- Tắt thông báo "(1 row affected)" giúp cửa sổ kết quả gọn hơn
GO

/* =============================================================
   PHẦN 1: TẠO LẠI DATABASE QuanLyDatDoAn
   Mục đích   : xóa CSDL cũ (nếu có) rồi tạo mới, chạy lại nhiều lần không lỗi.
   Giải thích : DB_ID() tra tên CSDL; SINGLE_USER ngắt các kết nối cũ trước khi xóa;
                CREATE DATABASE phải nằm một batch riêng (có GO ngay trước/sau).
   Kết quả mong đợi: tồn tại CSDL QuanLyDatDoAn, hiện chưa có bảng nào.
   ============================================================= */
USE master;   -- rời CSDL cũ trước khi xóa
GO

IF DB_ID(N'QuanLyDatDoAn') IS NOT NULL
BEGIN
    ALTER DATABASE QuanLyDatDoAn SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLyDatDoAn;
END;
GO

CREATE DATABASE QuanLyDatDoAn;
GO

USE QuanLyDatDoAn;   -- Làm việc trên CSDL vừa tạo
GO

/* =============================================================
   PHẦN 2: XÓA BẢNG CŨ NẾU CHẠY LẠI
   Mục đích   : dọn bảng cũ trước khi tạo, tránh lỗi trùng tên.
   Giải thích : xóa bảng con (có khóa ngoại) trước, bảng cha sau:
                ChiTietDonHang -> DonHang -> MonAn -> KhachHang -> NhaHang.
                DROP TABLE IF EXISTS: không báo lỗi khi bảng chưa tồn tại.
   Kết quả mong đợi: không còn bảng cũ trong CSDL.
   ============================================================= */
DROP TABLE IF EXISTS ChiTietDonHang;
DROP TABLE IF EXISTS DonHang;
DROP TABLE IF EXISTS MonAn;
DROP TABLE IF EXISTS KhachHang;
DROP TABLE IF EXISTS NhaHang;
GO

/* =============================================================
   PHẦN 3: TẠO CÁC BẢNG (thứ tự: bảng cha trước, bảng con sau)
   ============================================================= */

/* ---------- Bảng 1: NhaHang (Nhà hàng) ----------
   Mục đích   : lưu thông tin nhà hàng; cột DoanhThu tích lũy các đơn hoàn thành.
   Giải thích : MaNH CHAR(5) là khóa chính; DoanhThu DEFAULT 0 và CHECK không âm.
   Kết quả mong đợi: bảng rỗng với PK_NhaHang, DF_NhaHang_DoanhThu, CK_NhaHang_DoanhThu.
*/
CREATE TABLE NhaHang (
    MaNH        CHAR(5)        NOT NULL,   -- Mã nhà hàng, vd NH001 (khóa chính)
    TenNH       NVARCHAR(100)  NOT NULL,   -- Tên nhà hàng, không được bỏ trống
    DiaChi      NVARCHAR(200) NULL,        -- Địa chỉ nhà hàng
    SoDienThoai VARCHAR(15)    NULL,        -- Số điện thoại liên hệ
    DoanhThu    MONEY          NOT NULL
                CONSTRAINT DF_NhaHang_DoanhThu DEFAULT 0,   -- Nhà hàng mới mặc định doanh thu 0
    CONSTRAINT PK_NhaHang PRIMARY KEY (MaNH),
    CONSTRAINT CK_NhaHang_DoanhThu CHECK (DoanhThu >= 0)    -- Doanh thu không được âm
);
GO

/* ---------- Bảng 2: KhachHang (Khách hàng) ----------
   Mục đích   : lưu thông tin khách đặt món và địa chỉ giao hàng.
   Giải thích : MaKH CHAR(5) là khóa chính; TenKH bắt buộc.
   Kết quả mong đợi: bảng rỗng với PK_KhachHang.
*/
CREATE TABLE KhachHang (
    MaKH        CHAR(5)        NOT NULL,   -- Mã khách hàng, vd KH001 (khóa chính)
    TenKH       NVARCHAR(100)  NOT NULL,   -- Họ tên khách hàng
    DiaChiGiao  NVARCHAR(200)  NULL,        -- Địa chỉ giao hàng
    SoDienThoai VARCHAR(15)    NULL,        -- Số điện thoại khách
    CONSTRAINT PK_KhachHang PRIMARY KEY (MaKH)
);
GO

/* ---------- Bảng 3: MonAn (Món ăn) ----------
   Mục đích   : lưu danh mục món theo từng nhà hàng, có trạng thái còn/ngừng bán.
   Giải thích : MaMon là khóa chính; MaNH là khóa ngoại trỏ NhaHang;
                CHECK chặn giá <= 0 và trạng thái sai quy định;
                UNIQUE (MaNH, TenMon): hai món cùng nhà hàng không trùng tên.
   Kết quả mong đợi: bảng rỗng với PK, FK, 2 CHECK, 1 UNIQUE, 1 DEFAULT.
*/
CREATE TABLE MonAn (
    MaMon       CHAR(5)        NOT NULL,   -- Mã món, vd MM001 (khóa chính)
    MaNH        CHAR(5)        NOT NULL,   -- Nhà hàng bán món (khóa ngoại)
    TenMon      NVARCHAR(100) NOT NULL,   -- Tên món
    LoaiMon     NVARCHAR(50)   NULL,        -- Loại: Món chính, Đồ uống, Tráng miệng, Ăn vặt...
    DonGia      MONEY          NOT NULL,   -- Đơn giá hiện tại của món
    TrangThai   NVARCHAR(20)  NOT NULL
                CONSTRAINT DF_MonAn_TrangThai DEFAULT N'Còn bán',  -- Món mới mặc định còn bán
    CONSTRAINT PK_MonAn PRIMARY KEY (MaMon),
    CONSTRAINT FK_MonAn_NhaHang FOREIGN KEY (MaNH) REFERENCES NhaHang(MaNH),
    CONSTRAINT CK_MonAn_DonGia CHECK (DonGia > 0),                       -- Giá phải lớn hơn 0
    CONSTRAINT CK_MonAn_TrangThai CHECK
        (TrangThai IN (N'Còn bán', N'Ngừng bán')),                       -- Chỉ nhận 2 trạng thái
    CONSTRAINT UQ_MonAn_NhaHang_Ten UNIQUE (MaNH, TenMon)                -- Không trùng tên món trong cùng 1 NH
);
GO

/* ---------- Bảng 4: DonHang (Đơn hàng) ----------
   Mục đích   : lưu thông tin chung của mỗi lần đặt: ngày, khách, nhà hàng, trạng thái.
   Giải thích : MaDon là khóa chính; MaKH, MaNH là khóa ngoại;
                DEFAULT NgayDat lấy thời điểm hiện tại; DEFAULT TrangThai = Chờ xác nhận;
                CHECK chỉ cho 4 trạng thái theo đề bài.
   Kết quả mong đợi: bảng rỗng với PK, 2 FK, 1 CHECK, 2 DEFAULT.
*/
CREATE TABLE DonHang (
    MaDon       CHAR(5)        NOT NULL,    -- Mã đơn, vd DH001 (khóa chính)
    NgayDat     DATETIME       NOT NULL
                CONSTRAINT DF_DonHang_NgayDat DEFAULT GETDATE(),  -- Mặc định là thời điểm tạo đơn
    MaKH        CHAR(5)        NOT NULL,    -- Khách đặt đơn (khóa ngoại)
    MaNH        CHAR(5)        NOT NULL,    -- Nhà hàng nhận đơn (khóa ngoại)
    TrangThai   NVARCHAR(20)  NOT NULL
                CONSTRAINT DF_DonHang_TrangThai DEFAULT N'Chờ xác nhận',
    CONSTRAINT PK_DonHang PRIMARY KEY (MaDon),
    CONSTRAINT FK_DonHang_KhachHang FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH),
    CONSTRAINT FK_DonHang_NhaHang   FOREIGN KEY (MaNH)  REFERENCES NhaHang(MaNH),
    CONSTRAINT CK_DonHang_TrangThai CHECK
        (TrangThai IN (N'Chờ xác nhận', N'Đã xác nhận', N'Hoàn thành', N'Đã hủy'))
);
GO

/* ---------- Bảng 5: ChiTietDonHang (Dòng chi tiết món trong đơn) ----------
   Mục đích   : lưu từng món trong đơn, số lượng và đơn giá tại thời điểm đặt.
   Giải thích : khóa chính ghép (MaDon, MaMon); hai khóa ngoại trỏ DonHang và MonAn;
                DonGia ở đây là giá SAO CHÉP lúc đặt, không lấy giá hiện tại của món;
                CHECK số lượng và đơn giá phải lớn hơn 0.
   Kết quả mong đợi: bảng rỗng với PK ghép, 2 FK, 2 CHECK.
*/
CREATE TABLE ChiTietDonHang (
    MaDon       CHAR(5) NOT NULL,   -- Mã đơn (một phần khóa chính, khóa ngoại)
    MaMon       CHAR(5) NOT NULL,   -- Mã món (một phần khóa chính, khóa ngoại)
    SoLuong     INT     NOT NULL,   -- Số lượng món đặt
    DonGia      MONEY   NOT NULL,   -- Đơn giá tại thời điểm đặt
    CONSTRAINT PK_ChiTietDonHang PRIMARY KEY (MaDon, MaMon),
    CONSTRAINT FK_CTDH_DonHang FOREIGN KEY (MaDon) REFERENCES DonHang(MaDon),
    CONSTRAINT FK_CTDH_MonAn  FOREIGN KEY (MaMon) REFERENCES MonAn(MaMon),
    CONSTRAINT CK_CTDH_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTDH_DonGia  CHECK (DonGia > 0)
);
GO

/* =============================================================
   PHẦN 4: KIỂM TRA CẤU TRÚC VỪA TẠO
   Mục đích   : xem nhanh các bảng và ràng buộc đã sinh ra.
   Giải thích : tra hệ thống sys.tables, sys.foreign_keys, sys.objects.
   Kết quả mong đợi:
     - Câu 1: liệt kê đúng 5 bảng: ChiTietDonHang, DonHang, KhachHang, MonAn, NhaHang.
     - Câu 2: liệt kê 5 khóa ngoại (MonAn->NhaHang; DonHang->KhachHang, DonHang->NhaHang;
              ChiTietDonHang->DonHang, ChiTietDonHang->MonAn).
     - Câu 3: liệt kê đủ PK, FK, CHECK (C), UNIQUE (UQ), DEFAULT (D).
   ============================================================= */

-- Câu 1: Danh sách bảng
SELECT name AS TenBang
FROM sys.tables
ORDER BY name;
GO

-- Câu 2: Danh sách khóa ngoại
SELECT  fk.name                         AS TenKhoaNgoai,
        OBJECT_NAME(fk.parent_object_id)   AS BangChua,
        OBJECT_NAME(fk.referenced_object_id) AS BangThamChieu
FROM sys.foreign_keys AS fk
ORDER BY BangChua, TenKhoaNgoai;
GO

-- Câu 3: Danh sách ràng buộc (PK/FK/CHECK/UNIQUE/DEFAULT)
SELECT  name      AS TenRangBuoc,
        type_desc AS LoaiRangBuoc
FROM sys.objects
WHERE type IN ('PK', 'F', 'C', 'UQ', 'D')
ORDER BY type_desc, name;
GO

/* =============================================================
   HẾT B3 — Sang B4: nạp dữ liệu demo (mỗi bảng >= 20 bản ghi)
   ============================================================= */

GO
