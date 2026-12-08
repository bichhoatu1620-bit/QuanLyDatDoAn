# 🍜 Hệ thống đặt đồ ăn online

> Bài tập lớn cuối kỳ môn **Cơ sở dữ liệu** · SQL Server (T-SQL)
>
> **Sinh viên thực hiện:** Yến Chi · Bài làm cá nhân

## 📌 Giới thiệu

Dự án xây dựng cơ sở dữ liệu quản lý việc đặt đồ ăn online, gồm nhà hàng, món ăn, khách hàng và đơn hàng.

**Quy tắc nghiệp vụ**
- Mỗi nhà hàng bán nhiều món ăn.
- Mỗi khách hàng đặt được nhiều đơn, mỗi đơn gồm một hoặc nhiều món.
- Các món trong một đơn phải thuộc cùng nhà hàng của đơn đó.
- Đơn chỉ được xác nhận khi mọi món vẫn còn bán.
- Doanh thu chỉ được tính khi đơn hoàn thành.

**Luồng trạng thái đơn hàng**

```mermaid
flowchart LR
    A[Chờ xác nhận] --> B[Đã xác nhận] --> C[Hoàn thành]
    A --> D[Đã hủy]
    B --> D
```

## ✨ Chức năng

- Xem danh sách món đang bán theo từng nhà hàng
- Tìm món theo tên, loại món hoặc nhà hàng
- Tìm đơn hàng theo ngày, tháng, năm
- Thống kê món được đặt nhiều nhất và món không được đặt trong tháng
- Thống kê doanh thu theo tháng, năm của từng nhà hàng
- Tìm khách hàng đặt nhiều đơn nhất trong tháng
- Tự động cộng doanh thu khi đơn hoàn thành

## 🗂️ Thiết kế cơ sở dữ liệu

```mermaid
erDiagram
    NhaHang ||--o{ MonAn : ban
    NhaHang ||--o{ DonHang : nhan
    KhachHang ||--o{ DonHang : dat
    DonHang ||--o{ ChiTietDonHang : gom
    MonAn ||--o{ ChiTietDonHang : thuoc
```

| Bảng | Mô tả | Khóa chính | Khóa ngoại |
|---|---|---|---|
| `NhaHang` | Thông tin và doanh thu nhà hàng | MaNH | |
| `KhachHang` | Thông tin khách hàng | MaKH | |
| `MonAn` | Món ăn của nhà hàng | MaMon | MaNH |
| `DonHang` | Đơn đặt hàng | MaDon | MaKH, MaNH |
| `ChiTietDonHang` | Món, số lượng, đơn giá trong đơn | MaDon, MaMon | MaDon, MaMon |

## 📁 Cấu trúc thư mục

| File | Nội dung |
|---|---|
| `sql/01_TaoBang.sql` | Tạo database `QuanLyDatDoAn` và 5 bảng |
| `sql/02_DuLieu.sql` | Dữ liệu mẫu (mỗi bảng từ 20 bản ghi) |
| `sql/03_TruyVan.sql` | Truy vấn tra cứu, thống kê |
| `sql/04_View_Procedure_Function.sql` | 3 View, 3 Stored Procedure, 3 Function |
| `sql/05_Trigger.sql` | 2 Trigger |
| `sql/06_KiemThu.sql` | 4 ca kiểm thử |

## 🚀 Cách chạy

1. Mở SQL Server Management Studio và kết nối đến SQL Server.
2. Mở lần lượt các file từ `01` đến `06`, nhấn **F5** để chạy.
3. File `01` và `02` chỉ chạy một lần.
