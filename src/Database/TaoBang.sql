CREATE DATABASE QuanLyDatDoAn;
GO
USE QuanLyDatDoAn;
GO

CREATE TABLE NhaHang (
    MaNH        CHAR(5)       PRIMARY KEY,
    TenNH       NVARCHAR(100) NOT NULL,
    DiaChi      NVARCHAR(200) NOT NULL,
    SoDienThoai VARCHAR(15)   NOT NULL UNIQUE,
    DoanhThu    DECIMAL(14,0) NOT NULL DEFAULT 0 CHECK (DoanhThu >= 0)
);

CREATE TABLE KhachHang (
    MaKH        CHAR(5)       PRIMARY KEY,
    TenKH       NVARCHAR(100) NOT NULL,
    DiaChiGiao  NVARCHAR(200) NOT NULL,
    SoDienThoai VARCHAR(15)   NOT NULL UNIQUE
);

CREATE TABLE MonAn (
    MaMon     CHAR(5)       PRIMARY KEY,
    MaNH      CHAR(5)       NOT NULL REFERENCES NhaHang(MaNH),
    TenMon    NVARCHAR(100) NOT NULL,
    LoaiMon   NVARCHAR(50)  NOT NULL,
    DonGia    DECIMAL(12,0) NOT NULL CHECK (DonGia > 0),
    TrangThai NVARCHAR(20)  NOT NULL DEFAULT N'Còn bán'
        CHECK (TrangThai IN (N'Còn bán', N'Ngừng bán'))
);

CREATE TABLE DonHang (
    MaDon     CHAR(5)      PRIMARY KEY,
    NgayDat   DATETIME     NOT NULL DEFAULT GETDATE(),
    MaKH      CHAR(5)      NOT NULL REFERENCES KhachHang(MaKH),
    MaNH      CHAR(5)      NOT NULL REFERENCES NhaHang(MaNH),
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Chờ xác nhận'
        CHECK (TrangThai IN (N'Chờ xác nhận', N'Đã xác nhận',
                             N'Hoàn thành', N'Đã hủy'))
);

CREATE TABLE ChiTietDonHang (
    MaDon   CHAR(5)       NOT NULL REFERENCES DonHang(MaDon),
    MaMon   CHAR(5)       NOT NULL REFERENCES MonAn(MaMon),
    SoLuong INT           NOT NULL CHECK (SoLuong > 0),
    DonGia  DECIMAL(12,0) NOT NULL CHECK (DonGia > 0),
    PRIMARY KEY (MaDon, MaMon)
);
GO
