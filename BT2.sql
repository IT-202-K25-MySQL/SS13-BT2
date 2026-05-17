DROP TABLE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO Employees (employee_id, full_name, position, salary) VALUES
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00),
(103, 'Nurse Thu Ha', 'Nurse', 12000.00);

INSERT INTO Appointments
(appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    -- Trigger lỗi
    IF NEW.status = 'Completed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong duoc phep thao tac tren lich kham nay!';

    END IF;

END //

DELIMITER ;

-- Chuyển lịch khám từ Pending sang Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

/*
Để kiểm tra lịch khám đã hoàn thành trước đó hay chưa,
phải dùng OLD.status.

OLD là trạng thái cũ trước UPDATE.

Nếu OLD.status = 'Completed'
thì nghĩa là lịch khám đã đóng sổ,
không được phép chỉnh sửa nữa.
*/


DROP TRIGGER IF EXISTS PreventStatusRevert;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    -- Chặn sửa lịch khám đã Completed
    IF OLD.status = 'Completed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong duoc thay doi lich kham da Completed';

    END IF;

END //

DELIMITER ;

-- Test hợp lệ: Pending -> Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Test lỗi: sửa lịch khám đã Completed
UPDATE Appointments
SET status = 'Cancelled'
WHERE appointment_id = 105;