-- 1) Xóa bảng cũ để script có thể chạy lại nhiều lần (SQL Server)
IF OBJECT_ID('dbo.Bookings', 'U') IS NOT NULL
    DROP TABLE dbo.Bookings;

IF OBJECT_ID('dbo.Tables', 'U') IS NOT NULL
    DROP TABLE dbo.Tables;

-- 2) Tạo bảng Quản lý Bàn
CREATE TABLE dbo.Tables
(
    table_id INT IDENTITY(1,1) PRIMARY KEY,
    zone VARCHAR(50) NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'Available'
        CHECK (status IN ('Available', 'Occupied', 'Reserved'))
);

-- 3) Tạo bảng Quản lý Đặt bàn
CREATE TABLE dbo.Bookings
(
    booking_id INT IDENTITY(1,1) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    booking_date DATE NOT NULL,
    booking_time TIME NOT NULL,
    table_id INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Confirmed'
        CHECK (status IN ('Confirmed', 'Cancelled', 'Completed')),
    CONSTRAINT fk_bookings_table
        FOREIGN KEY (table_id) REFERENCES dbo.Tables (table_id)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);

CREATE INDEX idx_bookings_datetime
ON dbo.Bookings (booking_date, booking_time);

-- 4) Câu lệnh SQL mẫu để BA lấy báo cáo
-- Truy vấn tìm các bàn trống ở khu vực VIP cho ca tối
SELECT *
FROM dbo.Tables
WHERE zone = 'VIP' AND status = 'Available';

-- Thống kê số lượng khách đặt bàn theo từng ngày
SELECT booking_date, COUNT(*) AS total_bookings
FROM dbo.Bookings
GROUP BY booking_date;
