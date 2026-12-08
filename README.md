# 🍜 Hệ thống đặt đồ ăn online

> Bài tập lớn cuối kỳ môn **Cơ sở dữ liệu** · SQL Server (T-SQL)
>
> **Sinh viên thực hiện:** Yến Chi · Bài làm cá nhân

## 📑 Mục lục
1. [Giới thiệu](#-giới-thiệu)
2. [Chức năng](#-chức-năng)
3. [Thiết kế cơ sở dữ liệu](#️-thiết-kế-cơ-sở-dữ-liệu)
4. [Đối tượng lập trình](#️-đối-tượng-lập-trình)
5. [Kiểm thử](#-kiểm-thử)
6. [Cấu trúc thư mục](#-cấu-trúc-thư-mục)
7. [Hướng dẫn chạy](#-hướng-dẫn-chạy)

## 📌 Giới thiệu

Dự án xây dựng cơ sở dữ liệu cho một nền tảng đặt đồ ăn online, phục vụ việc quản lý nhà hàng, món ăn, khách hàng và đơn đặt hàng.

**Quy tắc nghiệp vụ**
- Mỗi nhà hàng bán nhiều món; tên món không trùng trong cùng nhà hàng.
- Mỗi khách hàng đặt được nhiều đơn, mỗi đơn gồm nhiều món.
- Món trong đơn phải thuộc đúng nhà hàng của đơn.
- Đơn giá được lưu tại thời điểm đặt.
- Đơn chỉ được xác nhận khi mọi món còn bán.
- Doanh thu chỉ tính khi đơn hoàn thành.
- Đơn đã hoàn thành không được đổi trạng thái.

**Luồng trạng thái đơn hàng**

```mermaid
flowchart LR
    A[Chờ xác nhận] --> B[Đã xác nhận] --> C[Hoàn thành]
    A --> D[Đã hủy]
    B --> D
```

## ✨ Chức năng

| STT | Chức năng |
|---|---|
| 1 | Danh sách món đang bán theo từng nhà hàng |
| 2 | Tìm món theo tên, loại món, nhà hàng |
| 3 | Tìm đơn hàng theo ngày, tháng, năm |
| 4 | Món được đặt nhiều nhất trong tháng |
| 5 | Món không được đặt trong tháng |
| 6 | Doanh thu theo tháng, năm của từng nhà hàng |
| 7 | Khách đặt nhiều đơn nhất trong tháng |
| 8 | Tự động cập nhật doanh thu khi đơn hoàn thành |

## 🗂️ Thiết kế cơ sở dữ liệu

```mermaid
erDiagram
    NhaHang ||--o{ MonAn : ban
    NhaHang ||--o{ DonHang : nhan
    KhachHang ||--o{ DonHang : dat
    DonHang ||--o{ ChiTietDonHang : gom
    MonAn ||--o{ ChiTietDonHang : thuoc

    NhaHang {
        char MaNH PK
        nvarchar TenNH
        nvarchar DiaChi
        varchar SoDienThoai
        money DoanhThu
    }
    KhachHang {
        char MaKH PK
        nvarchar TenKH
        nvarchar DiaChiGiao
        varchar SoDienThoai
    }
    MonAn {
        char MaMon PK
        char MaNH FK
        nvarchar TenMon
        nvarchar LoaiMon
        money DonGia
        nvarchar TrangThai
    }
    DonHang {
        char MaDon PK
        datetime NgayDat
        char MaKH FK
        char MaNH FK
        nvarchar TrangThai
    }
    ChiTietDonHang {
        char MaDon PK, FK
        char MaMon PK, FK
        int SoLuong
        money DonGia
    }
```

**Dữ liệu mẫu**

| Bảng | Số bản ghi |
|---|---|
| NhaHang | 20 |
| KhachHang | 20 |
| MonAn | 36 |
| DonHang | 24 |
| ChiTietDonHang | 36 |

## ⚙️ Đối tượng lập trình

### View
| Tên | Công dụng |
|---|---|
| `v_MonDangBan` | Món đang bán theo nhà hàng |
| `v_DonHangChiTiet` | Chi tiết đơn, khách, nhà hàng, món |
| `v_DoanhThuTinhLai` | Tính lại doanh thu để đối chiếu |
| `v_DonHoanThanhTongTien` | Đơn hoàn thành kèm tổng tiền |

### Stored Procedure
| Tên | Công dụng |
|---|---|
| `sp_ThemNhaHang`, `sp_SuaNhaHang` | Thêm, sửa nhà hàng |
| `sp_ThemMonAn`, `sp_SuaMonAn` | Thêm, sửa món ăn |
| `sp_ThemKhachHang`, `sp_SuaKhachHang` | Thêm, sửa khách hàng |
| `sp_TaoDonHang`, `sp_ThemMonVaoDon` | Tạo đơn, thêm món vào đơn |
| `sp_XacNhanDonHang`, `sp_HoanThanhDonHang`, `sp_HuyDonHang` | Đổi trạng thái đơn |

### Function
| Tên | Công dụng |
|---|---|
| `fn_TinhTienDonHang` | Tổng tiền một đơn |
| `fn_DoanhThuNhaHangThang` | Doanh thu nhà hàng theo tháng |
| `fn_SoDonKhachThang` | Số đơn của khách trong tháng |
| `fn_SoMonDangBanNhaHang` | Số món đang bán của nhà hàng |

### Trigger
| Tên | Công dụng |
|---|---|
| `trg_XacNhan_ChanMonNgungBan` | Chặn xác nhận đơn có món ngừng bán |
| `trg_CongDoanhThuKhiHoanThanh` | Cộng doanh thu khi đơn hoàn thành |
| `trg_ChiTiet_ChanSaiNhaHang` | Chặn thêm món khác nhà hàng |
| `trg_ChanThayDoiDonHoanThanh` | Chặn đổi trạng thái đơn đã hoàn thành |

## 🧪 Kiểm thử

- **Nhóm A (thao tác hợp lệ):** thêm dữ liệu, tạo, xác nhận, hoàn thành, hủy đơn, cập nhật nhiều đơn cùng lúc.
- **Nhóm B (thao tác bị chặn):** xác nhận đơn có món ngừng bán, thêm món sai nhà hàng, sửa đơn đã hoàn thành, nhập giá âm.

> Các thông báo lỗi ở nhóm B là kết quả mong đợi.

## 📁 Cấu trúc thư mục

```text
├── README.md
└── src/
    ├── 01_database/
    │   ├── 01_TaoBang.sql
    │   └── 02_DuLieu.sql
    ├── 02_truy_van/
    │   └── 03_TruyVan.sql
    ├── 03_lap_trinh/
    │   └── 04_View_Procedure_Function.sql
    ├── 04_trigger/
    │   └── 05_Trigger.sql
    └── 05_kiem_thu/
        └── 06_KiemThu.sql
```

## 🚀 Hướng dẫn chạy

**Yêu cầu:** SQL Server (hoặc LocalDB) và SQL Server Management Studio.

1. Kết nối đến SQL Server.
2. Mở lần lượt các file từ `01` đến `06`.
3. Nhấn **F5** để chạy từng file.

⚠️ File `01` sẽ xóa và tạo lại database `QuanLyDatDoAn`.
