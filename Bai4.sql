create database BienDongGiaThuoc;
use BienDongGiaThuoc;
CREATE TABLE Appointments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    patient_name VARCHAR(255),
    appointment_time DATETIME NOT NULL,
    status ENUM('Pending', 'Completed', 'Cancelled') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Appointments (doctor_id, patient_name, appointment_time, status) 
VALUES (1, 'Nguyễn Văn A', '2026-05-10 08:00:00', 'Pending');
-- Thêm lịch mới

DELIMITER //
	create trigger trg_check_double_booking_insert
	before insert on Appointments
    for each row
    begin 
    if exists(
		select 1 from Appointments
        where doctor_id = new.doctor_id
        and appointment_time = new.appointment_time
        and status <> 'Cancelled'
    )then 
		signal sqlstate '45000'
        set message_text = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
	end if;
    end //
DELIMITER ;

-- Dời lịch cũ

DELIMITER //
	create trigger trg_check_double_booking_update
    before update on Appointments
    for each row
    begin 
		if exists(
			select 1 from Appointments
            where doctor_id = new.doctor_id
            and appointment_time = new.appointment_time
            and status <> 'Cancelled'
            and id <> new.id
        )then 
        signal sqlstate '45000'
        set message_text = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
		end if;
    end //
DELIMITER ;

-- test trùng
INSERT INTO Appointments (doctor_id, patient_name, appointment_time, status) 
VALUES (1, 'Trần Thị B', '2026-05-10 08:00:00', 'Pending');
select * from Appointments;

-- trùng update

UPDATE Appointments SET status = 'Cancelled' WHERE patient_name = 'Nguyễn Văn A';
INSERT INTO Appointments (doctor_id, patient_name, appointment_time, status) 
VALUES (2, 'Trần Thị B', '2026-05-10 08:00:00', 'Pending');


UPDATE Appointments SET status = 'Completed' WHERE id = 6;

SELECT * FROM Appointments;
