# Hệ thống đặt đồ ăn online

Bài tập lớn môn Cơ sở dữ liệu, SQL Server (T-SQL).

## Cấu trúc
| File | Nội dung |
|---|---|
| `sql/01_TaoBang.sql` | Tạo database `QuanLyDatDoAn` và 5 bảng |
| `sql/02_DuLieu.sql` | Dữ liệu mẫu |
| `sql/03_TruyVan.sql` | Truy vấn tra cứu, thống kê |
| `sql/04_View_Procedure_Function.sql` | 3 View, 3 Procedure, 3 Function |
| `sql/05_Trigger.sql` | 2 Trigger |
| `sql/06_KiemThu.sql` | 4 ca kiểm thử |

## Cách chạy
Mở từng file trong SSMS và nhấn F5 theo thứ tự 01 → 06.
File 01 và 02 chỉ chạy một lần.

## Sơ đồ quan hệ
```mermaid
erDiagram
    NhaHang ||--o{ MonAn : ban
    NhaHang ||--o{ DonHang : nhan
    KhachHang ||--o{ DonHang : dat
    DonHang ||--o{ ChiTietDonHang : gom
    MonAn ||--o{ ChiTietDonHang : thuoc
```

## Thành viên
| Họ tên | Mã sinh viên | Phần việc |
|---|---|---|
| | | |
