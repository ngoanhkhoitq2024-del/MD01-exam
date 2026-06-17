-- Students (Học viên)
CREATE TABLE Students (
    MaHV VARCHAR(10) PRIMARY KEY,
    HoTen VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    SDT VARCHAR(15),
    NgaySinh DATE
);
-- Courses (Khóa học)
CREATE TABLE Courses (
    MaKH VARCHAR(10) PRIMARY KEY,
    TenKH VARCHAR(100) NOT NULL,
    TheLoai VARCHAR(50),
    HocPhi NUMERIC(12,2) CHECK(HocPhi >= 0),
    SoLuongHV INT DEFAULT 0
);
-- Enollments (Đăng ký học)
CREATE TABLE Enrollments (
    MaDK VARCHAR(10) PRIMARY KEY,
    MaHV VARCHAR(10) NOT NULL REFERENCES Students(MaHV),
    MaKH VARCHAR(10) NOT NULL REFERENCES Courses(MaKH),
    NgayDangKi DATE DEFAULT CURRENT_DATE,
    TrangThai VARCHAR(50)
);
-- Payments (Thanh toán học phí)
CREATE TABLE Payments (
    MaTT VARCHAR(10) PRIMARY KEY,
    MaDK VARCHAR(10) NOT NULL REFERENCES Enrollments(MaDK),
    PhuongThuc VARCHAR(50),
    NgayThanhToan DATE,
    SoTien NUMERIC(12,2) CHECK (SoTien >= 0)
);

-- III. Dữ liệu mẫu

-- Students (Học viên)
INSERT INTO Students(MaHV, HoTen, Email, SDT, NgaySinh)
VALUES ('S001', 'Nguyen Van An', 'an.n@example.com', '0981234567', '1999-10-11'),
       ('S002', 'Tran Thi Binh', 'binh.t@example.com', '0902345678', '1992-01-02'),
       ('S003', 'Le Minh Chau', 'chau.l@example.com', '0913456789', '2001-11-02'),
       ('S004', 'Pham Quoc Dat', 'dat.p@example.com', '0984567890', '1998-02-11'),
       ('S005', 'Vo Thanh Em', 'em.v@example.com', '0935678901', '1998-03-02');

-- Courses (Khóa học)
INSERT INTO Courses(MaKH, TenKH, TheLoai, HocPhi)
VALUES ('C001', 'Python Basic', 'Lập trình', '1200000'),
       ('C002', 'Digital Mkt', 'Marketing', '850000'),
       ('C003', 'Data Analysis', 'Phân tích dữ liệu', '1500000'),
       ('C004', 'UI/UX Design', 'Thiết kế', '1000000'),
       ('C005', 'Advanced Java', 'Lập trình', '1800000');

-- Enrollments (Đăng ký học)
INSERT INTO Enrollments(MaDK, MaHV, MaKH, NgayDangKi, TrangThai)
VALUES ('EN001', 'S001', 'C001', '2025-06-01', 'Đang học'),
       ('EN002', 'S002', 'C001', '2025-06-02', 'Hoàn thành'),
       ('EN003', 'S003', 'C001', '2025-06-03', 'Hoàn thành'),
       ('EN004', 'S004', 'C002', '2025-06-04', 'Đã hủy'),
       ('EN005', 'S005', 'C003', '2025-06-05', 'Đang học');

-- Payments (Thanh toán học phí)
INSERT INTO Payments(MaTT, MaDK, PhuongThuc, NgayThanhToan, SoTien)
VALUES ('PA001', 'EN001', 'Credit Card', '2025-06-01', '1200000'),
       ('PA002', 'EN002', 'E-Wallet', '2025-06-02', '1200000'),
       ('PA003', 'EN003', 'Bank Transfer', '2025-06-04', '1200000'),
       ('PA004', 'EN004', 'Credit Card', '2025-06-05', '850000');

-- IV. Thao tác nghiệp vụ
/*   1. Cập nhật học phí:
    - “Nhân dịp Back-to-School, phòng Tuyển sinh muốn giảm 20% học phí cho tất cả các khóa học
     thuộc thể loại Lập trình. Hãy thực hiện cập nhật này vào bảng Courses.”
 */
UPDATE Courses
SET HocPhi = HocPhi * 0.8
WHERE TheLoai ILIKE 'Lập trình';

/*  2. Hủy đăng ký học:
    Học viên S001 muốn rút hồ sơ và hủy toàn bộ các khóa học đã đăng ký
    Hãy xóa dữ liệu ghi danh của học viên này và các giao dịch thanh toán liên quan.
    Nếu xảy ra lỗi do ràng buộc FK, hãy giải thích nguyên nhân và đưa ra thứ tự/câu lệnh xóa đúng chuẩn.”
 */
/* Lỗi xảy ra là do ràng buộc MaHV ở bảng Students tham chiếu tới bảng Enrrolments
   Giải pháp: Xóa theo thứ tự
   - Xóa MaDK ở bảng Payments trước
   - Rồi xóa MaHV ở bảng Enrolments
   - Rồi mới xóa ở bảng Students
 */
DELETE FROM Payments
WHERE MaDK IN (SELECT MaDK FROM Enrollments WHERE MaHV = 'S001');

DELETE FROM Enrollments
WHERE MaHV IN (SELECT MaHV FROM Students WHERE MaHV = 'S001');

DELETE FROM Students
WHERE MaHV = 'S001';

/*   Báo cáo danh sách đã thanh toán:
    - “Phòng Đào tạo cần danh sách các học viên đã hoàn tất đóng học phí, gồm: mã ĐK, tên học viên,
     tên khóa học, ngày thanh toán, số tiền. Sắp xếp danh sách theo ngày thanh toán mới nhất”
 */
SELECT e.MaDK, s.HoTen AS "Tên học viên", c.TenKH AS "Tên khóa học", p.NgayThanhToan, p.SoTien
FROM Enrollments e
JOIN Students s ON s.MaHV = e.MaHV
JOIN Payments p ON e.MaDK = p.MaDK
JOIN Courses c ON c.MaKH = e.MaKH
ORDER BY p.NgayThanhToan DESC;

/* 4. Tìm kiếm học viên quên thông tin:
    - “Một học viên gọi lên tổng đài xin hỗ trợ nhưng quên mã HV. Khách hàng chỉ nhớ dùng số điện thoại
     mạng Viettel (đầu số 098) và sinh năm 1998. Hãy truy xuất mã HV, họ tên, số điện thoại để
     nhân viên tổng đài xác nhận.”
 */
SELECT s.MaHV, s.HoTen, s.SDT
FROM Students s
WHERE SDT LIKE '098%' AND EXTRACT(YEAR FROM NgaySinh)= '1998';

/* 5. Hiển thị danh sách lên Web (Phân trang):
    - “Giao diện web quản trị hiển thị mỗi trang 2 khóa học. Hãy viết truy vấn lấy danh sách mã KH,
     tên KH, học phí cho trang thứ 2 (bỏ qua 2 khóa học đầu tiên).”
 */
SELECT c.MaKH, c.TenKH, c.HocPhi
FROM Courses c
LIMIT 2 OFFSET 2;

-- V. Báo cáo & phân tích nghiệp vụ

/* 1. Xuất biên lai tổng hợp:
    - “Kế toán cần xuất báo cáo đối chiếu, hiển thị: mã HV, họ tên, tên khóa học và số tiền thanh toán.
     Lưu ý: Cần hiển thị cả những học viên đã đăng ký nhưng chưa thanh toán
     (số tiền thanh toán hiển thị là 0 hoặc NULL)
     - học viên chưa thanh toán sẽ chưa có dữ liệu ở bảng payments”
 */
SELECT s.MaHV, s.HoTen, c.TenKH, p.SoTien
FROM Students s
JOIN Enrollments E ON s.MaHV = E.MaHV
JOIN Courses c ON c.MaKH = e.MaKH
LEFT JOIN Payments p ON e.MaDK = p.MaDK -- LEFT JOIN để lấy cả các giá trị NULL ở bảng Payments
WHERE p.SoTien IS NULL;

/* 2. Tính KPI & Khóa học "Best-seller":
    - “Cuối tháng, Giám đốc muốn biết khóa học nào đang thu hút nhất. Hãy liệt kê mã KH, tên KH,
     tổng số lượt đăng ký, tổng doanh thu (số tiền thực tế thu được). Chỉ hiển thị những khóa học có
     từ 2 lượt đăng ký trở lên.”
 */
SELECT c.MaKH, c.TenKH,
       COUNT(e.MaDK) AS "Tổng số lượt đăng kí",
       SUM(p.SoTien) AS "Tổng doanh thu"
FROM Courses c
JOIN Enrollments e ON c.MaKH = e.MaKH
JOIN Payments p ON e.MaDK = p.MaDK
GROUP BY c.MaKH, c.TenKH
HAVING COUNT(e.MaDK) >= 2;

/* 3. Thanh tra học phí (Nợ cước):
    - “Phòng Kế toán phát hiện có học viên đã đăng ký vào học nhưng chưa đóng tiền. Hãy truy xuất mã ĐK,
     mã HV, họ tên, ngày đăng ký của các trường hợp này để gửi email nhắc nhở.”
 */
SELECT e.MaDK, e.MaHV, s.HoTen, e.NgayDangKi
FROM Enrollments e
LEFT JOIN Payments p ON e.MaDK = p.MaDK
JOIN Students s ON s.MaHV = e.MaHV;

/*   Phân tích khách hàng thân thiết (VIP):
    - “Hệ thống muốn tặng mã giảm giá cho các học viên có tổng số tiền đã thanh toán từ 1.000.000 VNĐ
     trở lên. Hãy liệt kê mã HV, họ tên, email và tổng tiền họ đã chi trả.”
 */
SELECT s.MaHV, s.HoTen, s.Email, SUM(p.SoTien) AS "Tổng tiền đã chi trả"
FROM Students s
JOIN Enrollments e ON s.MaHV = e.MaHV
JOIN Payments p on e.MaDK = p.MaDK
GROUP BY s.MaHV, s.HoTen, s.Email
HAVING SUM(p.SoTien) > 1000000;

-- VI. View, Trigger, Function/Procedure – Hướng nghiệp vụ thực tế

/*   1. View: Khóa học mới ghi danh – vw_RecentEnrollments
     Tạo view hiển thị họ tên học viên, tên khóa học, ngày đăng ký, trạng thái cho tất cả các lượt
     ghi danh có ngày đăng ký từ ngày 2025-06-01 trở đi, sắp xếp theo ngày đăng ký giảm dần
 */
CREATE VIEW vw_RecentEnrollments AS
SELECT s.HoTen, c.TenKH, e.NgayDangKi, e.TrangThai
FROM Students s
JOIN Enrollments e on s.MaHV = e.MaHV
JOIN Courses c ON e.MaKH = c.MaKH
WHERE e.NgayDangKi >= '2025-06-01'
ORDER BY e.NgayDangKi DESC;

/* 2. View: Doanh thu khóa học cao – vw_HighRevenueCourses
    - Nhiệm vụ: Tạo view hiển thị tên khóa học, thể loại, tổng doanh thu từ bảng thanh toán, chỉ lấy
     những khóa học có tổng doanh thu > 1.000.000 VNĐ
 */
CREATE VIEW vw_HighRevenueCourses AS
SELECT c.TenKH, c.TheLoai, SUM(p.SoTien) AS "Tổng doanh thu"
FROM Courses c
JOIN Enrollments e ON c.MaKH = e.MaKH
JOIN Payments p ON e.MaDK = p.MaDK
GROUP BY c.TenKH, c.TheLoai
HAVING SUM(p.SoTien) > 1000000;

/* 3. Trigger: Kiểm tra logic ngày thanh toán – tg_check_payment_date
   Tạo trigger kích hoạt trước khi INSERT hoặc UPDATE vào bảng Payments, kiểm tra nếu
   Ngày thanh toán < Ngày đăng ký của Enrollment tương ứng, hệ thống sẽ báo lỗi và chặn thao tác
 */
CREATE OR REPLACE FUNCTION check_payment_date()
RETURNS TRIGGER AS $$
    DECLARE
        p_NgayDangKi DATE;
    BEGIN
        SELECT NgayDangKi FROM Enrollments WHERE MaDK = NEW.MaDK;
        IF NEW.NgayThanhToan < p_NgayDangKi THEN
            RAISE EXCEPTION 'Lỗi. Ngày thanh toán phải lớn hơn hoặc bằng ngày đăng kí';
        END IF;
        RETURN NEW;
    END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_check_payment_date
    BEFORE INSERT ON Payments
    FOR EACH ROW
    EXECUTE FUNCTION check_payment_date();

/* 4. Trigger: Cập nhật sĩ số lớp học – tg_update_student_count
   Tạo trigger kích hoạt sau khi INSERT một bản ghi mới vào bảng Enrollments, tự động cộng 1 vào
   cột Số lượng HV của khóa học tương ứng
 */
CREATE OR REPLACE FUNCTION update_student_count()
RETURNS TRIGGER AS $$
    BEGIN
        UPDATE Courses
        SET SoLuongHV = SoLuongHV + 1
        WHERE MaKH = NEW.MaKH;
        RETURN NEW;
    END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_update_student_count
    AFTER INSERT ON Enrollments
    FOR EACH ROW
EXECUTE FUNCTION update_student_count();

/*   5. Procedure: Thêm khóa học mới – sp_add_course
   Viết procedure nhận tham số đầu vào (mã KH, tên KH, thể loại, học phí) và chèn vào bảng
     Courses (mặc định số lượng HV bằng 0)
 */
CREATE OR REPLACE PROCEDURE sp_add_course(
    p_Ma_KH VARCHAR(10),
    p_Ten_KH VARCHAR(100),
    p_TheLoai VARCHAR(50),
    p_HocPhi NUMERIC(12,2)
)
LANGUAGE plpgsql
AS $$
    BEGIN
        INSERT INTO Courses(MaKH, TenKH, TheLoai, HocPhi, SoLuongHV)
        VALUES (p_Ma_KH, p_Ten_KH, p_TheLoai, p_HocPhi, '0');
    END;
$$;

/* 6. Procedure: Chuyển đổi khóa học – sp_switch_course
   Viết procedure nhận vào Mã ĐK và Mã KH mới. Cập nhật bảng Enrollments sang mã KH mới.
   (Gợi ý: Cần xem xét cập nhật lại cột Số lượng HV ở khóa học cũ giảm đi 1, và khóa học mới tăng lên 1)
 */
CREATE OR REPLACE PROCEDURE sp_switch_course (
    p_Ma_DK VARCHAR,
    p_Ma_KH_moi VARCHAR
)
LANGUAGE plpgsql AS $$
    DECLARE
        p_ma_KH_cu VARCHAR;
    BEGIN
        SELECT MaKH INTO p_ma_KH_cu FROM Enrollments WHERE MaDK = p_Ma_DK;

        UPDATE Enrollments
        SET MaKH = p_Ma_KH_moi
        WHERE MaDK = p_Ma_DK;

    -- cập nhật lại cột Số lượng HV
        UPDATE Courses
        SET SoLuongHV = SoLuongHV - 1
        WHERE MaKH = p_ma_KH_cu;

        UPDATE Courses
        SET SoLuongHV = SoLuongHV + 1
        WHERE MaKH = p_Ma_KH_moi;
    END;
$$;










