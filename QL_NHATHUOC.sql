USE master;
GO

-- =======================================================================================
-- PHẦN 1: LÀM SẠCH VÀ TẠO DATABASE MỚI
-- =======================================================================================

IF EXISTS (SELECT * FROM sys.databases WHERE name = 'HeThongQuanLyNhaThuoc')
BEGIN
    ALTER DATABASE HeThongQuanLyNhaThuoc SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE HeThongQuanLyNhaThuoc;
END
GO

CREATE DATABASE HeThongQuanLyNhaThuoc;
GO
USE HeThongQuanLyNhaThuoc;
GO

-- =======================================================================================
-- PHẦN 2: TẠO BẢNG (TABLES)
-- =======================================================================================

-- 1. NHANVIEN
CREATE TABLE NHANVIEN (
    MaNhanVien VARCHAR(10) NOT NULL PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10),
    NgaySinh DATE,
    SDT VARCHAR(15),
    DiaChi NVARCHAR(255)
);
GO

-- 2. KHACHHANG
CREATE TABLE KHACHHANG (
    MaKhachHang VARCHAR(10) NOT NULL PRIMARY KEY,
    TenKhachHang NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10),
    SDT VARCHAR(15),
    SoLanMua INT DEFAULT 0
);
GO

-- 3. NHACUNGCAP
CREATE TABLE NHACUNGCAP (
    MaNCC VARCHAR(10) NOT NULL PRIMARY KEY,
    TenNCC NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(255),
    SDT VARCHAR(15)
);
GO

-- 4. SANPHAM
CREATE TABLE SANPHAM (
    MaSanPham VARCHAR(10) NOT NULL PRIMARY KEY,
    TenSanPham NVARCHAR(200) NOT NULL,
    DonGia DECIMAL(18, 2) NOT NULL,
    ThanhPhan NVARCHAR(255),
    ChiDinh NVARCHAR(MAX),
    ChongChiDinh NVARCHAR(MAX),
    NSX NVARCHAR(100),
    XuatXu NVARCHAR(100),
    KeToa BIT DEFAULT 0,
    MoTa NVARCHAR(MAX),
    DoiTuongSuDung NVARCHAR(255),
    LuuY NVARCHAR(MAX),
    TrangThai NVARCHAR(50) DEFAULT N'Đang kinh doanh',
    DonViTinh NVARCHAR(50) DEFAULT N'Hộp'
);
GO

-- 5. TAIKHOAN (Khóa ngoại -> NHANVIEN)
CREATE TABLE TAIKHOAN (
    TaiKhoan VARCHAR(50) NOT NULL PRIMARY KEY,
    MatKhau VARCHAR(255) NOT NULL,
    VaiTro NVARCHAR(50),
    MaNhanVien VARCHAR(10) NOT NULL UNIQUE,
    CONSTRAINT FK_TAIKHOAN_NHANVIEN FOREIGN KEY (MaNhanVien) REFERENCES NHANVIEN(MaNhanVien)
);
GO

-- 6. LICHSUDANGNHAP (Khóa ngoại -> TAIKHOAN)
CREATE TABLE LICHSUDANGNHAP (
    ID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TaiKhoan VARCHAR(50) NOT NULL,
    ThoiGian DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_LICHSUDANGNHAP_TAIKHOAN FOREIGN KEY (TaiKhoan) REFERENCES TAIKHOAN(TaiKhoan)
);
GO

-- 7. LOTONKHO (Khóa ngoại -> SANPHAM)
CREATE TABLE LOTONKHO (
    MaLoTonKho VARCHAR(20) NOT NULL PRIMARY KEY,
    MaSanPham VARCHAR(10) NOT NULL,
    SoLo VARCHAR(50),
    HSD DATE NOT NULL,
    SoLuongTon INT DEFAULT 0,
    NgayNhap DATE DEFAULT GETDATE(),
    CONSTRAINT FK_LOTONKHO_SANPHAM FOREIGN KEY (MaSanPham) REFERENCES SANPHAM(MaSanPham)
);
GO

-- 8. PHIEUNHAP (Khóa ngoại -> NHANVIEN, NHACUNGCAP)
CREATE TABLE PHIEUNHAP (
    MaPhieuNhap VARCHAR(15) NOT NULL PRIMARY KEY,
    NgayLap DATETIME DEFAULT GETDATE(),
    NgayNhap DATETIME,
    TongTien DECIMAL(18, 2) DEFAULT 0,
    TrangThai NVARCHAR(50) DEFAULT N'Chờ duyệt',
    MaNhanVien VARCHAR(10) NOT NULL,
    MaNCC VARCHAR(10) NOT NULL,
    CONSTRAINT FK_PHIEUNHAP_NHANVIEN FOREIGN KEY (MaNhanVien) REFERENCES NHANVIEN(MaNhanVien),
    CONSTRAINT FK_PHIEUNHAP_NCC FOREIGN KEY (MaNCC) REFERENCES NHACUNGCAP(MaNCC)
);
GO

-- 9. CHITIETPHIEUNHAP (Khóa ngoại -> PHIEUNHAP, SANPHAM)
CREATE TABLE CHITIETPHIEUNHAP (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    MaPhieuNhap VARCHAR(15) NOT NULL,
    MaSanPham VARCHAR(10) NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGia DECIMAL(18, 2) NOT NULL CHECK (DonGia >= 0),
    SoLo VARCHAR(50),
    HanDung DATE,
    CONSTRAINT FK_CTPN_PHIEUNHAP FOREIGN KEY (MaPhieuNhap) REFERENCES PHIEUNHAP(MaPhieuNhap),
    CONSTRAINT FK_CTPN_SANPHAM FOREIGN KEY (MaSanPham) REFERENCES SANPHAM(MaSanPham)
);
GO

-- 10. HOADON (Khóa ngoại -> NHANVIEN, KHACHHANG)
CREATE TABLE HOADON (
    MaHoaDon VARCHAR(15) NOT NULL PRIMARY KEY,
    NgayLap DATETIME DEFAULT GETDATE(),
    TongTien DECIMAL(18, 2) DEFAULT 0,
    MaNhanVien VARCHAR(10) NOT NULL,
    MaKhachHang VARCHAR(10),
    CONSTRAINT FK_HOADON_NHANVIEN FOREIGN KEY (MaNhanVien) REFERENCES NHANVIEN(MaNhanVien),
    CONSTRAINT FK_HOADON_KHACHHANG FOREIGN KEY (MaKhachHang) REFERENCES KHACHHANG(MaKhachHang)
);
GO

-- 11. CHITIETHOADON (Khóa ngoại -> HOADON, SANPHAM)
CREATE TABLE CHITIETHOADON (
    MaHoaDon VARCHAR(15) NOT NULL,
    MaSanPham VARCHAR(10) NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    ThanhTien DECIMAL(18, 2) NOT NULL,
    CONSTRAINT PK_CHITIETHOADON PRIMARY KEY (MaHoaDon, MaSanPham),
    CONSTRAINT FK_CTHD_HOADON FOREIGN KEY (MaHoaDon) REFERENCES HOADON(MaHoaDon),
    CONSTRAINT FK_CTHD_SANPHAM FOREIGN KEY (MaSanPham) REFERENCES SANPHAM(MaSanPham)
);
GO

-- =======================================================================================
-- PHẦN 3: INSERT DỮ LIỆU (Đã sửa lỗi tham chiếu)
-- =======================================================================================

-- 1. NHÂN VIÊN (12 người)
INSERT INTO NHANVIEN (MaNhanVien, HoTen, GioiTinh, NgaySinh, SDT, DiaChi) VALUES
('NV001', N'Phan Minh Tiến', N'Nam', '1995-01-01', '0901000001', N'TP.HCM'),
('NV002', N'Trần Bảo Nguyên', N'Nữ', '1998-05-20', '0901000002', N'TP.HCM'),
('NV003', N'Phan Văn C', N'Nam', '2000-10-20', '0909123003', N'Đà Nẵng'),
('NV004', N'Lê Thị D', N'Nữ', '1999-05-15', '0909123004', N'Hà Nội'),
('NV005', N'Trần Văn E', N'Nam', '1998-12-01', '0909123005', N'TP.HCM'),
('NV006', N'Nguyễn Thị F', N'Nữ', '2001-08-08', '0909123006', N'Cần Thơ'),
('NV007', N'Hoàng Văn G', N'Nam', '1997-03-30', '0909123007', N'Hải Phòng'),
('NV008', N'Đặng Thị H', N'Nữ', '1996-11-20', '0909123008', N'Bình Dương'),
('NV009', N'Vũ Văn I', N'Nam', '1995-07-25', '0909123009', N'Đồng Nai'),
('NV010', N'Phạm Thị K', N'Nữ', '2002-02-14', '0909123010', N'Vũng Tàu'),
('NV011', N'Trương Thị M', N'Nữ', '2000-01-01', '0909123012', N'Tiền Giang');
GO

-- 2. TÀI KHOẢN (12 tài khoản, tương ứng 12 nhân viên)
INSERT INTO TAIKHOAN (TaiKhoan, MatKhau, VaiTro, MaNhanVien) VALUES
('admin', '123456', N'Quản lý', 'NV001'),
('nguyen.tb', '123456', N'Dược sĩ', 'NV002'),
('user03', '123456', N'Nhân viên', 'NV003'),
('user04', '123456', N'Nhân viên', 'NV004'),
('user05', '123456', N'Quản lý', 'NV005'),
('user06', '123456', N'Nhân viên', 'NV006'),
('user07', '123456', N'Nhân viên', 'NV007'),
('user08', '123456', N'Thủ kho', 'NV008'),
('user09', '123456', N'Nhân viên', 'NV009'),
('user10', '123456', N'Nhân viên', 'NV010'),
('user11', '123456', N'Nhân viên', 'NV012');
GO

-- 3. LỊCH SỬ ĐĂNG NHẬP (Chỉ dùng tài khoản đã tồn tại ở trên)
INSERT INTO LICHSUDANGNHAP (TaiKhoan, ThoiGian) VALUES
('admin', '2024-06-15 07:55:00'),
('nguyen.tb', '2024-06-15 08:00:00'),
('user03', '2024-06-15 08:05:00'); -- Đã sửa 'quang.pd' thành 'user03' để tránh lỗi
GO

-- 4. NHÀ CUNG CẤP
INSERT INTO NHACUNGCAP (MaNCC, TenNCC, DiaChi, SDT) VALUES
('NCC001', N'Công ty Dược Hậu Giang', N'Cần Thơ', '02923891433'),
('NCC002', N'Traphaco', N'Hà Nội', '18006612'),
('NCC003', N'Sanofi Việt Nam', N'TP.HCM', '02838298526'),
('NCC004', N'Dược Phẩm OPC', N'TP.HCM', '02838111111'),
('NCC005', N'Imexpharm', N'Đồng Tháp', '02773822222'),
('NCC006', N'Pymepharco', N'Phú Yên', '02573833333'),
('NCC007', N'Domesco', N'Đồng Tháp', '02773844444'),
('NCC008', N'Mekophar', N'TP.HCM', '02838555555'),
('NCC009', N'Vidipha', N'Bình Dương', '02743866666'),
('NCC010', N'Agimexpharm', N'An Giang', '02963877777'),
('NCC011', N'TV.Pharm', N'Trà Vinh', '02943888888'),
('NCC012', N'Sao Thái Dương', N'Hà Nam', '02263899999'),
('NCC013', N'Nam Dược', N'Nam Định', '02283900000');
GO

-- 5. KHÁCH HÀNG
INSERT INTO KHACHHANG (MaKhachHang, TenKhachHang, GioiTinh, SDT, SoLanMua) VALUES
('KH001', N'Nguyễn Văn An', N'Nam', '0909123456', 5),
('KH002', N'Trần Thị Bích', N'Nữ', '0918123123', 12),
('KH003', N'Lê Văn Cường', N'Nam', '0987654003', 2),
('KH004', N'Phạm Thị Dung', N'Nữ', '0987654004', 8),
('KH005', N'Hoàng Văn Em', N'Nam', '0987654005', 1),
('KH006', N'Vũ Thị Hoa', N'Nữ', '0987654006', 15),
('KH007', N'Đặng Văn Giang', N'Nam', '0987654007', 3),
('KH008', N'Ngô Thị Hạnh', N'Nữ', '0987654008', 5),
('KH009', N'Bùi Văn Ích', N'Nam', '0987654009', 0),
('KH010', N'Đỗ Thị Kim', N'Nữ', '0987654010', 10),
('KH011', N'Trần Văn Long', N'Nam', '0987654011', 6),
('KH012', N'Nguyễn Thị Mai', N'Nữ', '0987654012', 20);
GO

-- 6. SẢN PHẨM
INSERT INTO SANPHAM (MaSanPham, TenSanPham, DonGia, DonViTinh, NSX, KeToa) VALUES
('SP001', N'Panadol Extra', 2500, N'Viên', N'GSK', 0),
('SP002', N'Efferalgan 500mg', 3000, N'Viên', N'UPSA', 0),
('SP003', N'Augmentin 625mg', 15000, N'Viên', N'GSK', 1),
('SP004', N'Berberin', 500, N'Viên', N'Dược TW3', 0),
('SP005', N'Siro Ho Prospan', 85000, N'Chai', N'Engelhard', 0),
('SP006', N'Khẩu trang y tế 4 lớp', 35000, N'Hộp', N'Famapro', 0),
('SP007', N'Vitamin C 500mg', 1000, N'Viên', N'MKP', 0),
('SP008', N'Dầu gió xanh', 25000, N'Chai', N'Con Ó', 0),
('SP009', N'Salonpas', 15000, N'Hộp', N'Hisamitsu', 0),
('SP010', N'Oresol', 3000, N'Gói', N'Dược HN', 0),
('SP011', N'Smecta', 5000, N'Gói', N'Ipsen', 0),
('SP012', N'Gaviscon', 150000, N'Chai', N'Reckitt', 0),
('SP013', N'Strepsils', 35000, N'Hộp', N'Reckitt', 0),
('SP014', N'Bông y tế', 10000, N'Gói', N'Bạch Tuyết', 0),
('SP015', N'Nước muối sinh lý', 5000, N'Chai', N'Pharmacity', 0),
('SP016', N'C sủi Plusssz', 45000, N'Tuýp', N'Tradewind', 0);
GO

-- 7. LÔ TỒN KHO
INSERT INTO LOTONKHO (MaLoTonKho, MaSanPham, SoLo, HSD, SoLuongTon, NgayNhap) VALUES
('LT240101', 'SP001', 'L001', '2026-12-31', 500, GETDATE()),
('LT240102', 'SP005', 'L002', '2025-06-30', 50, GETDATE()),
('LT240103', 'SP007', 'L003', '2026-01-01', 1000, GETDATE()),
('LT240104', 'SP008', 'L004', '2027-01-01', 200, GETDATE()),
('LT240105', 'SP009', 'L005', '2025-12-31', 300, GETDATE()),
('LT240106', 'SP010', 'L006', '2026-06-30', 500, GETDATE()),
('LT240107', 'SP011', 'L007', '2025-05-20', 150, GETDATE()),
('LT240108', 'SP012', 'L008', '2026-08-15', 60, GETDATE()),
('LT240109', 'SP013', 'L009', '2025-11-11', 200, GETDATE()),
('LT240110', 'SP014', 'L010', '2028-01-01', 100, GETDATE()),
('LT240111', 'SP015', 'L011', '2025-09-09', 1000, GETDATE()),
('LT240112', 'SP016', 'L012', '2026-02-28', 80, GETDATE());
GO

-- 8. PHIẾU NHẬP
INSERT INTO PHIEUNHAP (MaPhieuNhap, NgayLap, NgayNhap, TongTien, TrangThai, MaNhanVien, MaNCC) VALUES
('PN001', GETDATE(), GETDATE(), 5000000, N'Đã nhập kho', 'NV001', 'NCC001'),
('PN002', GETDATE(), GETDATE(), 2000000, N'Đã nhập kho', 'NV001', 'NCC002'),
('PN003', GETDATE(), GETDATE(), 500000, N'Đã nhập kho', 'NV002', 'NCC003'),
('PN004', GETDATE(), GETDATE(), 1500000, N'Đã nhập kho', 'NV003', 'NCC004'),
('PN005', GETDATE(), GETDATE(), 3000000, N'Chờ duyệt', 'NV001', 'NCC005'),
('PN006', GETDATE(), GETDATE(), 800000, N'Đã nhập kho', 'NV004', 'NCC006'),
('PN007', GETDATE(), GETDATE(), 4500000, N'Đã nhập kho', 'NV005', 'NCC007'),
('PN008', GETDATE(), GETDATE(), 1200000, N'Đã nhập kho', 'NV002', 'NCC008'),
('PN009', GETDATE(), GETDATE(), 2500000, N'Chờ duyệt', 'NV003', 'NCC009'),
('PN010', GETDATE(), GETDATE(), 600000, N'Đã nhập kho', 'NV006', 'NCC010'),
('PN011', GETDATE(), GETDATE(), 900000, N'Đã nhập kho', 'NV001', 'NCC011');
GO

-- 9. CHI TIẾT PHIẾU NHẬP
INSERT INTO CHITIETPHIEUNHAP (MaPhieuNhap, MaSanPham, SoLuong, DonGia, SoLo, HanDung) VALUES
('PN001', 'SP001', 1000, 2000, 'L001', '2026-12-31'),
('PN001', 'SP005', 50, 60000, 'L002', '2025-06-30'),
('PN002', 'SP007', 500, 800, 'L003', '2026-01-01'),
('PN002', 'SP010', 500, 2500, 'L006', '2026-06-30'),
('PN003', 'SP008', 20, 20000, 'L004', '2027-01-01'),
('PN004', 'SP012', 10, 130000, 'L008', '2026-08-15'),
('PN005', 'SP005', 40, 75000, 'L002', '2025-06-30'),
('PN006', 'SP013', 20, 30000, 'L009', '2025-11-11'),
('PN007', 'SP001', 2000, 2000, 'L001', '2026-12-31'),
('PN008', 'SP016', 30, 40000, 'L012', '2026-02-28'),
('PN009', 'SP003', 150, 13000, 'AG998', '2025-10-20'),
('PN010', 'SP014', 60, 8000, 'L010', '2028-01-01');
GO

-- 10. HÓA ĐƠN
-- Dữ liệu giả lập 6 tháng để test biểu đồ
INSERT INTO HOADON (MaHoaDon, NgayLap, TongTien, MaNhanVien, MaKhachHang) VALUES 
('HD001', DATEADD(MONTH, -5, GETDATE()), 500000, 'NV002', 'KH001'),
('HD002', DATEADD(MONTH, -4, GETDATE()), 1200000, 'NV002', 'KH002'),
('HD003', DATEADD(MONTH, -3, GETDATE()), 800000, 'NV002', NULL),
('HD004', DATEADD(MONTH, -2, GETDATE()), 950000, 'NV002', 'KH001'),
('HD005', DATEADD(MONTH, -1, GETDATE()), 2000000, 'NV002', 'KH002'),
('HD006', GETDATE(), 270000, 'NV002', 'KH001'),
('HD007', DATEADD(HOUR, -2, GETDATE()), 135000, 'NV002', NULL),
('HD008', DATEADD(DAY, -1, GETDATE()), 50000, 'NV002', 'KH003'),
('HD009', DATEADD(DAY, -2, GETDATE()), 150000, 'NV003', 'KH004'),
('HD010', DATEADD(DAY, -3, GETDATE()), 300000, 'NV004', 'KH006'),
('HD011', DATEADD(DAY, -10, GETDATE()), 25000, 'NV002', NULL),
('HD012', DATEADD(MONTH, -1, GETDATE()), 120000, 'NV001', 'KH010'),
('HD013', DATEADD(MONTH, -2, GETDATE()), 500000, 'NV005', 'KH012'),
('HD014', DATEADD(MONTH, -3, GETDATE()), 80000, 'NV002', 'KH001'),
('HD015', DATEADD(DAY, -5, GETDATE()), 200000, 'NV003', 'KH008'),
('HD016', GETDATE(), 90000, 'NV004', NULL),
('HD017', GETDATE(), 45000, 'NV002', 'KH005');
GO

-- 11. CHI TIẾT HÓA ĐƠN
INSERT INTO CHITIETHOADON (MaHoaDon, MaSanPham, SoLuong, ThanhTien) VALUES 
('HD001', 'SP005', 5, 425000), ('HD001', 'SP001', 30, 75000),
('HD002', 'SP006', 20, 700000), ('HD002', 'SP003', 20, 300000), ('HD002', 'SP002', 66, 200000),
('HD003', 'SP005', 8, 680000), ('HD003', 'SP002', 40, 120000),
('HD004', 'SP006', 10, 350000), ('HD004', 'SP003', 40, 600000),
('HD005', 'SP005', 20, 1700000), ('HD005', 'SP001', 120, 300000),
('HD006', 'SP005', 2, 170000), ('HD006', 'SP001', 40, 100000),
('HD007', 'SP006', 3, 105000), ('HD007', 'SP002', 10, 30000),
('HD008', 'SP008', 2, 50000),
('HD009', 'SP012', 1, 150000),
('HD010', 'SP005', 2, 170000), ('HD010', 'SP013', 2, 70000), ('HD010', 'SP014', 6, 60000),
('HD011', 'SP004', 50, 25000),
('HD012', 'SP016', 2, 90000), ('HD012', 'SP010', 10, 30000),
('HD013', 'SP003', 20, 300000), ('HD013', 'SP002', 66, 200000),
('HD014', 'SP009', 4, 60000), ('HD014', 'SP014', 2, 20000),
('HD015', 'SP006', 5, 175000), ('HD015', 'SP001', 10, 25000),
('HD016', 'SP016', 2, 90000),
('HD017', 'SP013', 1, 35000), ('HD017', 'SP014', 1, 10000);
GO

-- =======================================================================================
-- BƯỚC 4: CẬP NHẬT TỰ ĐỘNG TỔNG TIỀN HÓA ĐƠN
-- Đảm bảo tổng tiền khớp với chi tiết
-- =======================================================================================
UPDATE HOADON
SET TongTien = (
    SELECT ISNULL(SUM(ThanhTien), 0)
    FROM CHITIETHOADON
    WHERE CHITIETHOADON.MaHoaDon = HOADON.MaHoaDon
);
GO