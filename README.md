# Hệ thống Đặt Đồ Ăn Online

**Bài tập lớn học phần Cơ sở dữ liệu (K4)** – Trường Đại học CMC – **Đề tài 8**

| Thông tin              | Chi tiết                          |
|------------------------|-----------------------------------|
| **Sinh viên thực hiện**| Nguyễn Yến Chi                    |
| **Mã sinh viên**       | BAI250009                         |
| **Ngành**              | Trí tuệ nhân tạo                  |
| **Khóa**               | 4                                 |
| **Công nghệ**          | SQL Server (T-SQL) + C++ (ODBC)   |
| **Database**           | `QuanLyDatDoAn`                   |

---

## 1. Giới thiệu

Hệ thống quản lý **nhà hàng – món ăn – khách hàng – đơn đặt hàng** của một nền tảng đặt đồ ăn online.

Toàn bộ quy tắc nghiệp vụ được kiểm soát **ngay trong database** thông qua:
- Ràng buộc (PRIMARY KEY, FOREIGN KEY, CHECK, UNIQUE, DEFAULT)
- Stored Procedure
- Trigger

Kèm theo ứng dụng console **C++** (ODBC) cho phép thao tác CRUD dữ liệu một cách trực quan.

### Mục tiêu

- Phân tích nghiệp vụ, xây dựng sơ đồ ERD và mô hình quan hệ đạt chuẩn hóa **3NF**.
- Cài đặt cơ sở dữ liệu `QuanLyDatDoAn` với đầy đủ khóa, ràng buộc toàn vẹn và dữ liệu demo.
- Viết các truy vấn cơ bản và thống kê đáp ứng các chức năng của đề bài.
- Lập trình View, Stored Procedure, Function và Trigger; kiểm thử cả trường hợp hợp lệ và trường hợp bị chặn.

### Phạm vi

Đề tài tập trung vào **tầng cơ sở dữ liệu** trên SQL Server (T-SQL). Không xây dựng giao diện web / ứng dụng di động. Các nội dung thanh toán trực tuyến, vận chuyển, khuyến mãi và phân quyền nằm ngoài phạm vi.

---

## 2. Nội dung chính

| Hạng mục              | Số lượng | Ghi chú |
|-----------------------|----------|---------|
| Bảng                  | **5**    | NhaHang, KhachHang, MonAn, DonHang, ChiTietDonHang |
| Dữ liệu demo          | ≥ 20 bản ghi / bảng | 20 NH, 20 KH, 36 món, 24 đơn, 36 chi tiết |
| Index bổ sung         | **5**    | |
| View                  | **4**    | |
| Stored Procedure      | **11** (+ thêm xóa) | Thêm / Sửa / Xóa / Nghiệp vụ đơn hàng |
| Function              | **4**    | Tính tiền, doanh thu, thống kê |
| Trigger               | **4**    | Bảo vệ dữ liệu nghiệp vụ |

### Quy tắc nghiệp vụ chính (Business Rules)

| Mã  | Quy tắc | Cài đặt |
|-----|---------|---------|
| BR1 | Đơn giá và số lượng > 0; doanh thu ≥ 0 | CHECK |
| BR2 | Hai món cùng nhà hàng không trùng tên | UNIQUE + SP |
| BR3 | Món trong đơn phải thuộc đúng nhà hàng của đơn | SP + Trigger |
| BR4 | Không xác nhận đơn có món **Ngừng bán** | Trigger |
| BR5 | Chỉ đơn **Hoàn thành** được tính doanh thu, mỗi đơn cộng 1 lần | Trigger |
| BR6 | Đơn đã Hoàn thành không được đổi trạng thái | Trigger + SP |
| BR7 | Giá món trong đơn lưu tại thời điểm đặt (không bị ảnh hưởng khi đổi giá sau) | Lưu `DonGia` trong ChiTietDonHang |

### Luồng trạng thái đơn hàng

```
Chờ xác nhận  →  Đã xác nhận  →  Hoàn thành
       ↓               ↓
    Đã hủy          Đã hủy
```

---

## 3. Cấu trúc thư mục

```
QuanLyDatDoAn/
├── README.md
├── .gitignore
├── database/
│   ├── 01_create_database.sql      # Tạo database + 5 bảng + ràng buộc
│   ├── 02_insert_data.sql          # Dữ liệu demo
│   ├── 03_indexes.sql              # 5 index bổ sung
│   ├── 04_views.sql                # 4 View
│   ├── 05_procedures.sql           # Stored Procedure
│   ├── 06_functions.sql            # 4 Function
│   ├── 07_triggers.sql             # 4 Trigger
│   └── full/
│       └── QuanLyDatDoAn_Full_app.sql   # File gộp chạy 1 lần
├── queries/
│   └── truy_van.sql                # Truy vấn cơ bản + thống kê (đề bài)
├── tests/
│   ├── 01_chay_thu_view_function.sql
│   └── 02_kich_ban_kiem_thu.sql    # Kịch bản đúng / bị chặn
├── app/
│   └── QuanLyDatDoAn_App.cpp       # Ứng dụng console C++ (ODBC)
└── docs/
    ├── Bao cao CSDL De 8.docx      # Báo cáo
    ├── erd.png                     # Sơ đồ ERD
    └── db_diagram.png              # Database diagram
```

---

## 4. Thiết kế cơ sở dữ liệu

### 4.1. Các bảng

| Bảng              | Khóa chính          | Khóa ngoại                          | Mô tả |
|-------------------|---------------------|-------------------------------------|-------|
| `NhaHang`         | MaNH                | —                                   | Nhà hàng (tên, địa chỉ, SĐT, doanh thu) |
| `KhachHang`       | MaKH                | —                                   | Khách hàng (tên, địa chỉ giao, SĐT) |
| `MonAn`           | MaMon               | MaNH → NhaHang                      | Món ăn (tên, loại, giá, trạng thái) |
| `DonHang`         | MaDon               | MaKH → KhachHang, MaNH → NhaHang    | Đơn hàng (ngày đặt, trạng thái) |
| `ChiTietDonHang`  | (MaDon, MaMon)      | MaDon → DonHang, MaMon → MonAn      | Chi tiết món trong đơn (số lượng, đơn giá lúc đặt) |

### 4.2. View

| View                        | Mục đích |
|-----------------------------|----------|
| `v_MonDangBan`              | Danh sách món **Còn bán** kèm tên nhà hàng |
| `v_DonHangChiTiet`          | Chi tiết đơn (khách – nhà hàng – món – thành tiền) |
| `v_DoanhThuTinhLai`         | Doanh thu tính lại từ đơn Hoàn thành (đối chiếu) |
| `v_DonHoanThanhTongTien`    | Tổng tiền từng đơn đã Hoàn thành |

### 4.3. Stored Procedure chính

| Procedure                 | Chức năng |
|---------------------------|-----------|
| `sp_ThemNhaHang` / `sp_SuaNhaHang` | Thêm / sửa nhà hàng |
| `sp_ThemMonAn` / `sp_SuaMonAn`     | Thêm / sửa món ăn |
| `sp_ThemKhachHang` / `sp_SuaKhachHang` | Thêm / sửa khách hàng |
| `sp_TaoDonHang`           | Tạo đơn (trạng thái Chờ xác nhận) |
| `sp_ThemMonVaoDon`        | Thêm món vào đơn + sao chép giá hiện tại |
| `sp_XacNhanDonHang`       | Chuyển → Đã xác nhận |
| `sp_HoanThanhDonHang`     | Chuyển → Hoàn thành (trigger cộng doanh thu) |
| `sp_HuyDonHang`           | Hủy đơn chưa hoàn thành |
| `sp_SuaSoLuongMon`        | Sửa số lượng món trong đơn |
| `sp_XoaMonKhoiDon`        | Xóa món khỏi đơn |
| `sp_XoaNhaHang` / `sp_XoaMonAn` / `sp_XoaKhachHang` / `sp_XoaDonHang` | Xóa (có kiểm tra ràng buộc) |

### 4.4. Function

| Function                          | Mục đích |
|-----------------------------------|----------|
| `fn_TinhTienDonHang(@MaDon)`              | Tổng tiền một đơn hàng |
| `fn_DoanhThuNhaHangThang(@MaNH, @Thang, @Nam)` | Doanh thu nhà hàng theo tháng |
| `fn_SoDonKhachThang(@MaKH, @Thang, @Nam)` | Số đơn của khách theo tháng |
| `fn_SoMonDangBanNhaHang(@MaNH)`           | Số món đang bán của nhà hàng |

### 4.5. Trigger

| Trigger                           | Hành vi |
|-----------------------------------|---------|
| `trg_XacNhan_ChanMonNgungBan`     | Chặn xác nhận đơn có món **Ngừng bán** (BR4) |
| `trg_CongDoanhThuKhiHoanThanh`    | Cộng doanh thu khi đơn → Hoàn thành, **không cộng 2 lần** (BR5) |
| `trg_ChiTiet_ChanSaiNhaHang`      | Chặn thêm món không thuộc nhà hàng của đơn (BR3) |
| `trg_ChanThayDoiDonHoanThanh`     | Chặn đổi trạng thái đơn đã **Hoàn thành** (BR6) |

### 4.6. Index bổ sung

| Index                         | Cột                          | Phục vụ |
|-------------------------------|------------------------------|---------|
| `IX_DonHang_NgayDat`          | DonHang(NgayDat)             | Tìm đơn theo ngày |
| `IX_DonHang_MaKH`             | DonHang(MaKH)                | Đơn của khách |
| `IX_DonHang_MaNH_TrangThai`   | DonHang(MaNH, TrangThai)     | Doanh thu theo nhà hàng |
| `IX_CTDH_MaMon`               | ChiTietDonHang(MaMon)        | Thống kê món được đặt |
| `IX_MonAn_TenMon`             | MonAn(TenMon)                | Tìm / sắp xếp theo tên món |

---

## 5. Cách chạy

### 5.1. Cơ sở dữ liệu

**Yêu cầu:** SQL Server + SQL Server Management Studio (SSMS)

**Cách 1 – Khuyến nghị (chạy 1 lần):**

1. Mở file `database/full/QuanLyDatDoAn_Full_app.sql` trong SSMS
2. Nhấn **F5** (Execute)
3. File tự tạo database từ đầu đến cuối, có thể chạy lại nhiều lần

**Cách 2 – Chạy từng phần:**

```
01_create_database.sql
02_insert_data.sql
03_indexes.sql
04_views.sql
05_procedures.sql
06_functions.sql
07_triggers.sql
```

Sau đó có thể chạy `queries/` và `tests/`.

> **Lưu ý:**  
> - File `01_create_database.sql` sẽ **xóa và tạo lại** database `QuanLyDatDoAn`.  
> - Trong `tests/02_kich_ban_kiem_thu.sql`, các thông báo lỗi ở **Nhóm B** là **kết quả mong đợi** (trigger / ràng buộc chủ động chặn thao tác sai).

### 5.2. Ứng dụng C++

**Yêu cầu:**
- Windows
- Visual Studio (workload *Desktop development with C++*)
- ODBC Driver for SQL Server

**Các bước:**

1. Chạy xong phần cơ sở dữ liệu.
2. Tạo project **Console App (C++)** trong Visual Studio.
3. Thay toàn bộ nội dung file `.cpp` bằng `app/QuanLyDatDoAn_App.cpp`.
4. Nhấn **Ctrl + F5** để chạy.
5. Nhập tên server giống ô **"Server name"** trong SSMS  
   (ví dụ: `.\SQLEXPRESS` hoặc nhấn Enter để dùng `localhost`).

Ứng dụng dùng **Windows Authentication**. Mọi thao tác ghi dữ liệu đều gọi **Stored Procedure**, nên ràng buộc và trigger vẫn có hiệu lực.

#### Menu chức năng

| Menu              | Chức năng |
|-------------------|-----------|
| **Nhà hàng**      | Xem, thêm, sửa, xóa |
| **Món ăn**        | Xem, thêm, sửa, xóa, tìm theo tên |
| **Khách hàng**    | Xem, thêm, sửa, xóa |
| **Đơn hàng**      | Xem danh sách, xem chi tiết, tạo, xác nhận, hoàn thành, hủy, xóa |
| **Chi tiết đơn**  | Thêm món, sửa số lượng, xóa món |

#### Gợi ý thử nghiệm

| Thao tác                          | Kết quả mong đợi |
|-----------------------------------|------------------|
| Xóa khách hàng `KH001`            | **Bị chặn** (đã có đơn) |
| Xác nhận đơn `DH018`              | **Bị chặn** (có món Ngừng bán) |
| Hoàn thành đơn hợp lệ             | Doanh thu nhà hàng tăng đúng |
| Thêm món khác nhà hàng vào đơn    | **Bị chặn** bởi trigger |
| Đổi giá món sau khi đã đặt        | Đơn cũ giữ nguyên giá lúc đặt |

---

## 6. Chức năng theo đề bài

| STT | Chức năng | Cách thực hiện |
|-----|-----------|----------------|
| 1 | Danh sách món đang bán theo từng nhà hàng | JOIN + lọc trạng thái / View `v_MonDangBan` |
| 2 | Tìm món theo tên, loại món hoặc nhà hàng | LIKE, WHERE |
| 3 | Tìm đơn hàng theo ngày, tháng, năm | CAST, MONTH, YEAR |
| 4 | Món được đặt nhiều nhất trong tháng | SUM + TOP 1 WITH TIES |
| 5 | Món không được đặt trong tháng | NOT EXISTS |
| 6 | Doanh thu theo tháng, năm của từng nhà hàng | SUM + GROUP BY |
| 7 | Khách hàng đặt nhiều đơn nhất trong tháng | COUNT + TOP 1 WITH TIES |
| 8 | Tự động cập nhật doanh thu khi đơn hoàn thành | Trigger `trg_CongDoanhThuKhiHoanThanh` |

---

## 7. Tài liệu

Thư mục `docs/` chứa:

- **Báo cáo Word** (`Bao cao CSDL De 8.docx`)
- **Sơ đồ ERD** (`erd.png`)
- **Database diagram** (`db_diagram.png`)

---

## 8. Công nghệ sử dụng

- **Database:** Microsoft SQL Server (T-SQL)
- **Client:** C++ + ODBC
- **Công cụ:** SQL Server Management Studio (SSMS), Visual Studio

---

## 9. Kết quả đạt được & Hướng phát triển

**Đã đạt:**
- ERD + mô hình quan hệ 5 bảng đạt **3NF**
- Đầy đủ khóa chính/ngoại, CHECK, UNIQUE, DEFAULT
- Đáp ứng toàn bộ chức năng tra cứu, thống kê và tự động cập nhật doanh thu
- 5 Index, 4 View, Stored Procedure, 4 Function, 4 Trigger

**Hạn chế & hướng phát triển:**
- Mở rộng trigger cho UPDATE/DELETE trên ChiTietDonHang
- Bổ sung bảng thanh toán, người giao hàng, mã khuyến mãi, đánh giá
- Xây dựng ứng dụng web kết nối database
- Tinh chỉnh index trên dữ liệu lớn + phân quyền theo vai trò

---

> Project phục vụ mục đích học tập – Bài tập lớn Cơ sở dữ liệu.  
> Mọi quy tắc nghiệp vụ được thực thi ở tầng database để đảm bảo tính toàn vẹn dữ liệu.
