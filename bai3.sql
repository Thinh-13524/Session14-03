Xác định dữ liệu đầu vào và đầu ra. Đề xuất loại tham số phù hợp để vừa nhận dữ liệu, vừa trả về thông báo trạng thái? 
Dữ liệu đầu vào
Mã bệnh nhân
Mã thuốc
Số lượng
Tham số IN
Dữ liệu đầu ra
'Đã cấp phát thành công'
'Lỗi: Số lượng tồn kho không đủ'
Tham số OUT

Đưa ra giải pháp (áp dụng kiểm soát giao dịch) và các bước thực hiện. 
Dùng START TRANSACTION
Nếu tồn kho không đủ: ROLLBACK, thông báo lỗi
Nếu đủ: trừ kho thuốc, cộng công nợ bệnh nhân, COMMIT
Các bước thực hiện
Nhận dữ liệu đầu vào
Kiểm tra tồn kho
Nếu tồn kho < số lượng yêu cầu: rollback, thông báo lỗi
Nếu hợp lệ: cập nhật bảng Medicines, cập nhật bảng Patient_Invoices, commit, thông báo thành công

Triển khai mã nguồn theo các bước thực hiện.
DELIMITER //
CREATE PROCEDURE DispenseMedicine(IN p_patient_id INT,IN p_medicine_id INT,IN p_quantity INT,OUT p_message VARCHAR(255))
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
	ROLLBACK;
	SET p_message= 'Lỗi hệ thống khi cấp phát thuốcc';
    END;
    START TRANSACTION;
    SELECT stock,price
    INTO v_stock,v_price
    FROM Medicines
    WHERE medicine_id =p_medicine_id;
    IF v_stock < p_quantity THEN
	ROLLBACK;
	SET p_message ='Lỗi: Số lượng tồn kho không đủ';
    ELSE
        UPDATE Medicines
        SET stock =stock-p_quantity
        WHERE medicine_id =p_medicine_id;
        UPDATE Patient_Invoices
        SET total_due = total_due +(p_quantity*v_price)
        WHERE patient_id= p_patient_id;
        COMMIT;
        SET p_message ='Đã cấp phát thành công';
    END IF;
END//
DELIMITER ;

Kiểm thử: sử dụng 2 câu lệnh gọi truyền dữ liệu để thực hiện kiểm thử cho trường hợp Cấp phát hợp lệ và chặn + thông báo lỗi đúng khi dữ liệu số lượng vượt quá tồn kho.
hợp lệ
CALL DispenseMedicine(1,1,10,@msg);
SELECT @msg;
lỗi
CALL DispenseMedicine(1,2,10,@msg);
SELECT @msg;