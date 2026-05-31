USE ecommerce;

CREATE TABLE order_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    old_status ENUM('Pending', 'Completed', 'Cancelled'),
    new_status ENUM('Pending', 'Completed', 'Cancelled'),
    log_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

DELIMITER $$
CREATE TRIGGER trigger_before_insert_check_payment
BEFORE INSERT ON payments
FOR EACH ROW
BEGIN
	DECLARE now_total_amount DECIMAL(10,2);
    SELECT total_amount INTO now_total_amount FROM orders WHERE order_id = NEW.order_id;
    IF NEW.amount <> now_total_amount THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'số tiền thanh toán không đúng';
	END IF;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trigger_after_update_order_status
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
	IF OLD.status <> NEW.status THEN
		INSERT INTO order_logs
        VALUES(null, NEW.order_id, OLD.status, NEW.status, default);
	END IF;
END $$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_update_order_status_with_payment(IN p_order_id INT, IN p_new_status VARCHAR(10), IN p_payment_method VARCHAR(10))
BEGIN
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
        SELECT 'khong thể thực hiện thao tác';
    END;
    START TRANSACTION;
    IF p_new_status = 'Completed' THEN
		INSERT INTO payments
        VALUES (null, p_order_id, default, p_payment_amount, p_payment_nethod, p_new_status);
	
    END IF;
    COMMIT;
END $$
DELIMITER ;

SELECT * FROM orders;
SELECT * FROM payments;
SELECT * FROM order_logs;