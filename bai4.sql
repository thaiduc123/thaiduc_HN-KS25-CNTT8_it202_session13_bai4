USE RikkeiClinicDB;
/*
2 trigger

BEFORE INSERT: thêm lịch, chặn tạo lịch trùng giờ
BEFORE UPDATE: dời lịch, chặn cập nhật trùng giờ

lịch bị trùng nếu cùng doctor_id, appointment_date và lịch hiện tại chưa bị hủy (status <> 'Cancelled')

Ngoại lệ 1: Khung giờ của các ca khám đã bị hủy (status = 'Cancelled') được tính là khung giờ trống. Phải cho phép xếp lịch mới vào giờ này.
Điều kiện WHERE status <> 'Cancelled' 
ko tính các lịch đã hủy vào kiểm tra trùng lịch

Ngoại lệ 2: Khi cập nhật thông tin của chính ca khám đó (VD: đổi trạng thái từ 'Pending' sang 'Completed'), hệ thống không được nhận diện nhầm là ca khám này đang trùng giờ với... chính nó.
ko tự trùng với chính nó khi UPDATE
Điều kiện WHERE appointment_id <> NEW.appointment_id
loại dữ liệu đang UPDATE ra 
*/
DELIMITER //

CREATE TRIGGER prevent_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT * FROM Appointments
        WHERE doctor_id = NEW.doctor_id AND appointment_date = NEW.appointment_date AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'bac si trung lich';
    END IF;
END //
DELIMITER ;

DELIMITER //

CREATE TRIGGER prevent_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
		SELECT * FROM Appointments
        WHERE doctor_id = NEW.doctor_id AND appointment_date = NEW.appointment_date
										AND status <> 'Cancelled'
										AND appointment_id <> NEW.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'bac si trung lich';
    END IF;
END //
DELIMITER ;

INSERT INTO Appointments(appointment_id, patient_id,doctor_id,appointment_date,status)
VALUES(201,1,101,'2026-07-01 14:00:00','Pending');
INSERT INTO Appointments(appointment_id,patient_id,doctor_id,appointment_date,status)
VALUES(202,2,101,'2026-06-10 08:30:00','Pending');
INSERT INTO Appointments(appointment_id,patient_id,doctor_id,appointment_date,status)
VALUES(203,1,101, '2026-05-02 10:00:00','Pending');
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;