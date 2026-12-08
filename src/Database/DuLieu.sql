/* ############################################################################
   PHAN 2 (B4) — DU LIEU DEMO (>= 20 ban ghi/bang) + cap nhat DoanhThu
   Nguon: B4_InsertDemoData.sql
   ############################################################################ */


/* =============================================================
   BÀI TẬP LỚN CƠ SỞ DỮ LIỆU — HỆ THỐNG ĐẶT ĐỒ ĂN ONLINE
   B4: NẠP DỮ LIỆU DEMO (chạy sau B3_CreateDatabase.sql)
   Yêu cầu:
     - Mỗi bảng >= 20 bản ghi
     - Món trong đơn thuộc đúng nhà hàng của đơn
     - Đơn đủ 4 trạng thái; có món chưa ai đặt
     - DoanhThu khớp tổng tiền các đơn "Hoàn thành"
   Quy ước: mỗi nhóm lệnh có MỤC ĐÍCH – GIẢI THÍCH – KẾT QUẢ MONG ĐỢI
   ============================================================= */

USE QuanLyDatDoAn;
GO

/* =============================================================
   PHẦN 0: XÓA DỮ LIỆU CŨ ĐỂ CHẠY LẠI NHIỀU LẦN
   Mục đích   : xóa dữ liệu theo thứ tự bảng con -> bảng cha.
   Giải thích : chưa có trigger (B7) nên xóa trực tiếp được;
                ChiTietDonHang trước, DonHang/MonAn sau cùng, NhaHang cuối.
   Kết quả mong đợi: 5 bảng rỗng, không khóa ngoại nào chặn.
   ============================================================= */
DELETE FROM ChiTietDonHang;
DELETE FROM DonHang;
DELETE FROM MonAn;
DELETE FROM KhachHang;
DELETE FROM NhaHang;
GO

/* =============================================================
   PHẦN 1: BẢNG NhaHang — 20 nhà hàng (NH001..NH020)
   Mục đích   : dữ liệu nền nhà hàng; DoanhThu để mặc định 0,
                sẽ được cập nhật ở Phần 6 theo đơn Hoàn thành.
   Giải thích : MaNH CHAR(5); 8 nhà hàng đầu có món và đơn,
                các nhà hàng còn lại phục vụ chức năng "nhà hàng chưa có đơn".
   Kết quả mong đợi: 20 dòng; tất cả DoanhThu = 0.
   ============================================================= */
INSERT INTO NhaHang (MaNH, TenNH, DiaChi, SoDienThoai)
VALUES
(N'NH001', N'Cơm Tấm Sài Gòn',        N'123 Võ Văn Tần, P.6, Q.3, TP.HCM',      N'0283822001'),
(N'NH002', N'Phở Gia Truyền Hà Nội',  N'45 Lê Văn Sỹ, P.13, Q.3, TP.HCM',       N'0283822002'),
(N'NH003', N'Bún Chả Hà Nội',         N'78 Nguyễn Trãi, P.8, Q.5, TP.HCM',      N'0283822003'),
(N'NH004', N'Quán Cơm Văn Phòng',     N'22 Hai Bà Trưng, P.Bến Nghé, Q.1',      N'0283822004'),
(N'NH005', N'Bún Bò Huế',             N'90 Điện Biên Phủ, P.15, Q.3',          N'0283822005'),
(N'NH006', N'Pizza & Fastfood Hoàng Đế', N'56 Lê Lợi, P.Bến Nghé, Q.1',         N'0283822006'),
(N'NH007', N'Trà Sữa Đường Phố',      N'12 Nguyễn Huệ, P.Bến Nghé, Q.1',        N'0283822007'),
(N'NH008', N'Cà Phê Sáng Sớm',        N'34 Bùi Viện, P.Phạm Ngũ Lão, Q.1',     N'0283822008'),
(N'NH009', N'Quán Chay An Nhiên',     N'67 Xô Viết Nghệ Tĩnh, P.21, Q.Bình Thạnh', N'0283822009'),
(N'NH010', N'Hải Sản Tươi Sống',      N'112 Văn Cao, P.4, Q.Bình Thạnh',       N'0283822010'),
(N'NH011', N'Bánh Mì Phố',            N'8 Pasteur, P.Bến Nghé, Q.1',           N'0283822011'),
(N'NH012', N'Chè Khúc Bạch',          N'45 Trần Phú, P.4, Q.5',                N'0283822012'),
(N'NH013', N'Cơm Niêu Đông Phương',   N'217 Nguyễn Thị Minh Khai, P.5, Q.3',   N'0283822013'),
(N'NH014', N'Hủ Tiếu Nam Vang',       N'5 Cách Mạng Tháng 8, P.11, Q.10',      N'0283822014'),
(N'NH015', N'Quán Lẩu Nấm',           N'88 Kỳ Đồng, P.9, Q.3',                 N'0283822015'),
(N'NH016', N'Bánh Xèo Tôm Nhảy',      N'100 Võ Thị Sáu, P.7, Q.3',             N'0283822016'),
(N'NH017', N'Trái Cây Dĩa',           N'15 Cao Thắng, P.3, Q.3',               N'0283822017'),
(N'NH018', N'Mì Quảng Ếch',           N'69 Phan Xích Long, P.7, Q.Phú Nhuận', N'0283822018'),
(N'NH019', N'Bún Riêu Cua',           N'38 Hùng Vương, P.10, Q.5',             N'0283822019'),
(N'NH020', N'Nướng Patio',            N'220 Nguyễn Văn Cừ, P.4, Q.5',          N'0283822020');
GO

/* =============================================================
   PHẦN 2: BẢNG KhachHang — 20 khách hàng (KH001..KH020)
   Mục đích   : dữ liệu nền khách kèm địa chỉ giao và số điện thoại.
   Giải thích : MaKH CHAR(5); địa chỉ giao dùng cho đơn hàng sau này.
   Kết quả mong đợi: 20 dòng.
   ============================================================= */
INSERT INTO KhachHang (MaKH, TenKH, DiaChiGiao, SoDienThoai)
VALUES
(N'KH001', N'Nguyễn Văn An',    N'12 Cộng Hòa, P.4, Q.Tân Bình',          N'0901234001'),
(N'KH002', N'Trần Thị Bình',    N'34 Lê Đại Hành, P.7, Q.10',              N'0901234002'),
(N'KH003', N'Lê Hoàng Cường',    N'55 Nguyễn Văn Cừ, P.4, Q.5',            N'0901234003'),
(N'KH004', N'Phạm Minh Dũng',    N'78 Bạch Đằng, P.2, Q.Tân Bình',         N'0901234004'),
(N'KH005', N'Huỳnh Thị Em',      N'90 Võ Thị Sáu, P.7, Q.3',               N'0901234005'),
(N'KH006', N'Vũ Quốc Phương',    N'21 Trần Quang Diệu, P.13, Q.3',         N'0901234006'),
(N'KH007', N'Đỗ Thị Gấm',        N'45 Phan Xích Long, P.7, Q.Phú Nhuận',   N'0901234007'),
(N'KH008', N'Bùi Văn Hùng',      N'67 Xô Viết Nghệ Tĩnh, P.21, Q.Bình Thạnh', N'0901234008'),
(N'KH009', N'Đặng Thị Hoa',      N'120 Nguyễn Thị Minh Khai, P.5, Q.3',    N'0901234009'),
(N'KH010', N'Ngô Thành Tài',     N'8 Pasteur, P.Bến Nghé, Q.1',            N'0901234010'),
(N'KH011', N'Trịnh Thị Lan',     N'95 Hai Bà Trưng, P.Bến Nghé, Q.1',     N'0901234011'),
(N'KH012', N'Lý Văn Bảo',        N'30 Cách Mạng Tháng 8, P.11, Q.10',      N'0901234012'),
(N'KH013', N'Hoàng Thị Mai',     N'110 Điện Biên Phủ, P.15, Q.3',         N'0901234013'),
(N'KH014', N'Cao Minh Triết',    N'50 Lê Lợi, P.Bến Nghé, Q.1',            N'0901234014'),
(N'KH015', N'Nguyễn Thị Thanh',  N'220 Nguyễn Văn Cừ, P.4, Q.5',           N'0901234015'),
(N'KH016', N'Phan Văn Trung',   N'18 Cao Thắng, P.3, Q.3',                 N'0901234016'),
(N'KH017', N'Vương Thị Thúy',   N'60 Trần Phú, P.4, Q.5',                 N'0901234017'),
(N'KH018', N'Đinh Quốc Đạt',    N'25 Bùi Viện, P.Phạm Ngũ Lão, Q.1',      N'0901234018'),
(N'KH019', N'Trương Thị Hà',     N'15 Kỳ Đồng, P.9, Q.3',                   N'0901234019'),
(N'KH020', N'Đỗ Văn Lợi',        N'70 Văn Cao, P.4, Q.Bình Thạnh',         N'0901234020');
GO

/* =============================================================
   PHẦN 3: BẢNG MonAn — 36 món (MM001..MM036)
   Mục đích   : danh mục món theo nhà hàng; có món Còn bán, Ngừng bán,
                và 8 món MM029..MM036 CHƯA TỪNG ĐẶT (phục vụ chức năng 5).
   Giải thích : MaMon CHAR(5); MaNH trỏ NhaHang; DonGia là giá hiện tại;
                3 món ngừng bán: MM007, MM015, MM024.
   Kết quả mong đợi: 36 dòng; 33 món Còn bán, 3 món Ngừng bán.
   ============================================================= */
INSERT INTO MonAn (MaMon, MaNH, TenMon, LoaiMon, DonGia, TrangThai)
VALUES
-- Nhà hàng NH001
(N'MM001', N'NH001', N'Cơm tấm sườn bì chả', N'Món chính', 45000, N'Còn bán'),
(N'MM002', N'NH001', N'Cơm tấm gà nướng',   N'Món chính', 42000, N'Còn bán'),
(N'MM003', N'NH001', N'Canh chua cá',       N'Món chính', 35000, N'Còn bán'),
(N'MM004', N'NH001', N'Nước mía',           N'Đồ uống',   15000, N'Còn bán'),
-- Nhà hàng NH002
(N'MM005', N'NH002', N'Phở bò tái',         N'Món chính', 40000, N'Còn bán'),
(N'MM006', N'NH002', N'Phở gà',             N'Món chính', 38000, N'Còn bán'),
(N'MM007', N'NH002', N'Phở bò chín',        N'Món chính', 40000, N'Ngừng bán'),
(N'MM008', N'NH002', N'Trà đá',             N'Đồ uống',    8000, N'Còn bán'),
-- Nhà hàng NH003
(N'MM009', N'NH003', N'Bún chả đặc biệt',   N'Món chính', 55000, N'Còn bán'),
(N'MM010', N'NH003', N'Bún chả thường',     N'Món chính', 45000, N'Còn bán'),
(N'MM011', N'NH003', N'Nem cua bể',         N'Ăn vặt',    30000, N'Còn bán'),
(N'MM012', N'NH003', N'Nước chanh',         N'Đồ uống',   12000, N'Còn bán'),
-- Nhà hàng NH004
(N'MM013', N'NH004', N'Cơm chiên dương châu', N'Món chính', 40000, N'Còn bán'),
(N'MM014', N'NH004', N'Cơm sườn nướng',      N'Món chính', 45000, N'Còn bán'),
(N'MM015', N'NH004', N'Cơm rang dưa bò',      N'Món chính', 42000, N'Ngừng bán'),
(N'MM016', N'NH004', N'Trà nóng',             N'Đồ uống',   10000, N'Còn bán'),
-- Nhà hàng NH005
(N'MM017', N'NH005', N'Bún bò đặc biệt',    N'Món chính', 45000, N'Còn bán'),
(N'MM018', N'NH005', N'Bún bò thường',      N'Món chính', 38000, N'Còn bán'),
(N'MM019', N'NH005', N'Chả Huế',            N'Ăn vặt',    25000, N'Còn bán'),
(N'MM020', N'NH005', N'Sữa đậu nành',       N'Đồ uống',   12000, N'Còn bán'),
-- Nhà hàng NH006
(N'MM021', N'NH006', N'Pizza thịt xông khói', N'Món chính', 95000, N'Còn bán'),
(N'MM022', N'NH006', N'Pizza nấm phô mai',    N'Món chính', 88000, N'Còn bán'),
(N'MM023', N'NH006', N'Gà rán',               N'Ăn vặt',    65000, N'Còn bán'),
(N'MM024', N'NH006', N'Khoai tây chiên',      N'Ăn vặt',    30000, N'Ngừng bán'),
-- Nhà hàng NH007
(N'MM025', N'NH007', N'Trà sữa trân châu',  N'Đồ uống',   35000, N'Còn bán'),
(N'MM026', N'NH007', N'Trà ô long kem',     N'Đồ uống',   32000, N'Còn bán'),
(N'MM027', N'NH007', N'Yogurt trái cây',   N'Tráng miệng', 38000, N'Còn bán'),
(N'MM028', N'NH007', N'Bánh flan',         N'Tráng miệng', 15000, N'Còn bán'),
-- 8 món chưa từng được đặt (MM029..MM036)
(N'MM029', N'NH008', N'Cà phê sữa đá',     N'Đồ uống',   25000, N'Còn bán'),
(N'MM030', N'NH008', N'Bánh mì ốp la',     N'Món chính', 30000, N'Còn bán'),
(N'MM031', N'NH008', N'Bạc xỉu',           N'Đồ uống',   28000, N'Còn bán'),
(N'MM032', N'NH009', N'Cơm chay',          N'Món chính', 40000, N'Còn bán'),
(N'MM033', N'NH010', N'Lẩu hải sản',       N'Món chính', 250000, N'Còn bán'),
(N'MM034', N'NH010', N'Tôm hấp',           N'Món chính', 120000, N'Còn bán'),
(N'MM035', N'NH011', N'Bánh mì thịt nướng', N'Ăn vặt',   25000, N'Còn bán'),
(N'MM036', N'NH012', N'Chè ba màu',        N'Tráng miệng', 20000, N'Còn bán');
GO

/* =============================================================
   PHẦN 4: BẢNG DonHang — 24 đơn (DH001..DH024)
   Mục đích   : đủ 4 trạng thái; rải ngày theo tháng 10/11/12-2026
                và một vài đơn năm 2025 để phục vụ thống kê theo năm.
   Giải thích :
     - Hoàn thành    : DH001..DH012 (12 đơn) — được tính doanh thu
     - Đã xác nhận   : DH013..DH016 (4 đơn) — chưa tính doanh thu
     - Chờ xác nhận  : DH017..DH020 (4 đơn); DH018 chứa món ngừng bán MM007
                       để B7/B8 kiểm tra trigger chặn xác nhận
     - Đã hủy        : DH021..DH024 (4 đơn) — không tính doanh thu
   Kết quả mong đợi: 24 đơn; mỗi đơn gắn 1 KH và 1 NH hợp lệ.
   ============================================================= */
INSERT INTO DonHang (MaDon, NgayDat, MaKH, MaNH, TrangThai)
VALUES
-- Nhóm Hoàn thành (tính doanh thu)
(N'DH001', '20251205 10:30:00', N'KH001', N'NH001', N'Hoàn thành'),
(N'DH002', '20251218 18:45:00', N'KH002', N'NH002', N'Hoàn thành'),
(N'DH003', '20261003 11:00:00', N'KH003', N'NH003', N'Hoàn thành'),
(N'DH004', '20261011 12:15:00', N'KH004', N'NH001', N'Hoàn thành'),
(N'DH005', '20261020 19:20:00', N'KH005', N'NH005', N'Hoàn thành'),
(N'DH006', '20261028 20:05:00', N'KH006', N'NH006', N'Hoàn thành'),
(N'DH007', '20261102 07:40:00', N'KH001', N'NH002', N'Hoàn thành'),
(N'DH008', '20261109 12:30:00', N'KH007', N'NH004', N'Hoàn thành'),
(N'DH009', '20261115 16:50:00', N'KH008', N'NH007', N'Hoàn thành'),
(N'DH010', '20261122 18:10:00', N'KH009', N'NH003', N'Hoàn thành'),
(N'DH011', '20261202 19:00:00', N'KH010', N'NH005', N'Hoàn thành'),
(N'DH012', '20261209 12:25:00', N'KH011', N'NH006', N'Hoàn thành'),
-- Nhóm Đã xác nhận (chưa hoàn thành, chưa tính doanh thu)
(N'DH013', '20261210 11:35:00', N'KH012', N'NH001', N'Đã xác nhận'),
(N'DH014', '20261211 15:45:00', N'KH013', N'NH007', N'Đã xác nhận'),
(N'DH015', '20261212 18:00:00', N'KH014', N'NH003', N'Đã xác nhận'),
(N'DH016', '20261213 19:30:00', N'KH015', N'NH002', N'Đã xác nhận'),
-- Nhóm Chờ xác nhận
(N'DH017', '20261214 10:00:00', N'KH016', N'NH004', N'Chờ xác nhận'),
(N'DH018', '20261215 20:10:00', N'KH017', N'NH002', N'Chờ xác nhận'),  -- chứa MM007 ngừng bán
(N'DH019', '20261216 08:20:00', N'KH018', N'NH005', N'Chờ xác nhận'),
(N'DH020', '20261217 13:40:00', N'KH019', N'NH001', N'Chờ xác nhận'),
-- Nhóm Đã hủy (không tính doanh thu)
(N'DH021', '20251220 21:00:00', N'KH020', N'NH006', N'Đã hủy'),
(N'DH022', '20261015 17:30:00', N'KH002', N'NH007', N'Đã hủy'),
(N'DH023', '20261118 12:00:00', N'KH005', N'NH001', N'Đã hủy'),
(N'DH024', '20261205 19:15:00', N'KH008', N'NH004', N'Đã hủy');
GO

/* =============================================================
   PHẦN 5: BẢNG ChiTietDonHang — chi tiết món từng đơn (36 dòng)
   Mục đích   : mỗi dòng là 1 món trong 1 đơn; DonGia là giá TẠI THỜI ĐIỂM ĐẶT.
   Giải thích : món của đơn phải thuộc ĐÚNG nhà hàng của đơn (cột MaNH ở bảng DonHang);
                các đơn Hoàn thành / Đã xác nhận chỉ dùng món Còn bán;
                đơn Chờ DH018 dùng MM007 (Ngừng bán) để thử trigger chặn ở B7.
   Kết quả mong đợi: 36 dòng; không dòng nào lệch nhà hàng.
   ============================================================= */
INSERT INTO ChiTietDonHang (MaDon, MaMon, SoLuong, DonGia)
VALUES
-- DH001 (NH001) Hoàn thành
(N'DH001', N'MM001', 2, 45000),
(N'DH001', N'MM004', 1, 15000),
-- DH002 (NH002) Hoàn thành
(N'DH002', N'MM005', 1, 40000),
(N'DH002', N'MM008', 2,  8000),
-- DH003 (NH003) Hoàn thành
(N'DH003', N'MM009', 1, 55000),
(N'DH003', N'MM012', 2, 12000),
-- DH004 (NH001) Hoàn thành
(N'DH004', N'MM002', 2, 42000),
-- DH005 (NH005) Hoàn thành
(N'DH005', N'MM017', 1, 45000),
(N'DH005', N'MM020', 1, 12000),
-- DH006 (NH006) Hoàn thành
(N'DH006', N'MM021', 1, 95000),
(N'DH006', N'MM023', 1, 65000),
-- DH007 (NH002) Hoàn thành
(N'DH007', N'MM006', 2, 38000),
-- DH008 (NH004) Hoàn thành
(N'DH008', N'MM013', 1, 40000),
(N'DH008', N'MM016', 1, 10000),
-- DH009 (NH007) Hoàn thành
(N'DH009', N'MM025', 3, 35000),
(N'DH009', N'MM028', 2, 15000),
-- DH010 (NH003) Hoàn thành
(N'DH010', N'MM010', 1, 45000),
(N'DH010', N'MM011', 1, 30000),
-- DH011 (NH005) Hoàn thành
(N'DH011', N'MM018', 2, 38000),
(N'DH011', N'MM019', 1, 25000),
-- DH012 (NH006) Hoàn thành
(N'DH012', N'MM022', 1, 88000),
(N'DH012', N'MM023', 1, 65000),
-- DH013 (NH001) Đã xác nhận
(N'DH013', N'MM001', 1, 45000),
-- DH014 (NH007) Đã xác nhận
(N'DH014', N'MM026', 2, 32000),
-- DH015 (NH003) Đã xác nhận
(N'DH015', N'MM009', 1, 55000),
-- DH016 (NH002) Đã xác nhận
(N'DH016', N'MM005', 1, 40000),
(N'DH016', N'MM008', 1,  8000),
-- DH017 (NH004) Chờ xác nhận
(N'DH017', N'MM014', 1, 45000),
-- DH018 (NH002) Chờ xác nhận - món NGỪNG BÁN MM007
(N'DH018', N'MM007', 1, 40000),
-- DH019 (NH005) Chờ xác nhận
(N'DH019', N'MM017', 1, 45000),
(N'DH019', N'MM020', 2, 12000),
-- DH020 (NH001) Chờ xác nhận
(N'DH020', N'MM003', 1, 35000),
-- DH021 (NH006) Đã hủy
(N'DH021', N'MM024', 1, 30000),
-- DH022 (NH007) Đã hủy
(N'DH022', N'MM025', 1, 35000),
-- DH023 (NH001) Đã hủy
(N'DH023', N'MM002', 1, 42000),
-- DH024 (NH004) Đã hủy
(N'DH024', N'MM015', 1, 42000);
GO

/* =============================================================
   PHẦN 6: CẬP NHẬT DoanhThu THEO ĐƠN HOÀN THÀNH
   Mục đích   : DoanhThu mỗi nhà hàng = tổng SoLuong * DonGia của các đơn
                TrangThai = N'Hoàn thành'; đơn Đã xác nhận / Chờ / Hủy không tính.
   Giải thích : gộp nhóm theo MaNH trên dữ liệu đã lọc Hoàn thành,
                LEFT JOIN để nhà hàng chưa có đơn nhận doanh thu 0.
   Kết quả mong đợi: 20 dòng NhaHang; 7 nhà hàng có doanh thu > 0
                (NH001..NH007), các nhà hàng còn lại bằng 0.
   ============================================================= */
UPDATE nh
SET DoanhThu = ISNULL(x.TienHoanThanh, 0)
FROM NhaHang AS nh
LEFT JOIN (
    SELECT  dh.MaNH,
            SUM(ct.SoLuong * ct.DonGia) AS TienHoanThanh
    FROM DonHang AS dh
    INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
    WHERE dh.TrangThai = N'Hoàn thành'
    GROUP BY dh.MaNH
) AS x ON x.MaNH = nh.MaNH;
GO

/* =============================================================
   PHẦN 7: CÁC CÂU KIỂM TRA DỮ LIỆU DEMO
   ============================================================= */

/* Kiểm tra 1: Số bản ghi mỗi bảng (yêu cầu mỗi bảng >= 20)
   Kết quả mong đợi: NhaHang 20; KhachHang 20; MonAn 36;
                     DonHang 24; ChiTietDonHang 36. */
SELECT N'NhaHang'     AS TenBang, COUNT(*) AS SoDong FROM NhaHang
UNION ALL
SELECT N'KhachHang',             COUNT(*) FROM KhachHang
UNION ALL
SELECT N'MonAn',                 COUNT(*) FROM MonAn
UNION ALL
SELECT N'DonHang',               COUNT(*) FROM DonHang
UNION ALL
SELECT N'ChiTietDonHang',        COUNT(*) FROM ChiTietDonHang;
GO

/* Kiểm tra 2: Phân bố trạng thái đơn
   Kết quả mong đợi: Hoàn thành 12; Đã xác nhận 4;
                     Chờ xác nhận 4; Đã hủy 4. */
SELECT TrangThai, COUNT(*) AS SoDon
FROM DonHang
GROUP BY TrangThai;
GO

/* Kiểm tra 3: Món chưa từng được đặt trong bất kỳ đơn nào
   Kết quả mong đợi: đúng 8 món MM029..MM036. */
SELECT m.MaMon, m.TenMon, m.TrangThai
FROM MonAn AS m
LEFT JOIN ChiTietDonHang AS ct ON ct.MaMon = m.MaMon
WHERE ct.MaMon IS NULL
ORDER BY m.MaMon;
GO

/* Kiểm tra 4: Món trong đơn có thuộc đúng nhà hàng của đơn không
   Kết quả mong đợi: 0 dòng (không lệch nhà hàng). */
SELECT ct.MaDon, ct.MaMon, dh.MaNH AS NhaHangCuaDon, m.MaNH AS NhaHangCuaMon
FROM ChiTietDonHang AS ct
INNER JOIN DonHang AS dh ON dh.MaDon = ct.MaDon
INNER JOIN MonAn  AS m  ON m.MaMon  = ct.MaMon
WHERE m.MaNH <> dh.MaNH;
GO

/* Kiểm tra 5: Đơn Hoàn thành có chứa món Ngừng bán không
   Kết quả mong đợi: 0 dòng (chỉ đơn còn bán mới được hoàn thành). */
SELECT dh.MaDon, ct.MaMon, m.TrangThai
FROM DonHang AS dh
INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
INNER JOIN MonAn AS m ON m.MaMon = ct.MaMon
WHERE dh.TrangThai = N'Hoàn thành'
  AND m.TrangThai <> N'Còn bán';
GO

/* Kiểm tra 6: DoanhThu có khớp tổng tiền đơn Hoàn thành không
   Kết quả mong đợi: 0 dòng (mọi nhà hàng khớp tuyệt đối). */
SELECT nh.MaNH, nh.TenNH, nh.DoanhThu,
       ISNULL(x.TinhTuDonHoanThanh, 0) AS TinhTuDonHoanThanh
FROM NhaHang AS nh
LEFT JOIN (
    SELECT  dh.MaNH,
            SUM(ct.SoLuong * ct.DonGia) AS TinhTuDonHoanThanh
    FROM DonHang AS dh
    INNER JOIN ChiTietDonHang AS ct ON ct.MaDon = dh.MaDon
    WHERE dh.TrangThai = N'Hoàn thành'
    GROUP BY dh.MaNH
) AS x ON x.MaNH = nh.MaNH
WHERE nh.DoanhThu <> ISNULL(x.TinhTuDonHoanThanh, 0);
GO

/* Kiểm tra 7: Xem doanh thu từng nhà hàng sau khi cập nhật
   Kết quả mong đợi: NH001..NH007 > 0; NH008..NH020 = 0. */
SELECT MaNH, TenNH, DoanhThu
FROM NhaHang
ORDER BY MaNH;
GO

/* =============================================================
   HẾT B4 — Sang B5: truy vấn cơ bản + truy vấn thống kê, nhóm, tổng hợp
   ============================================================= */

GO
