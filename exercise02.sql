USE ecommerce;

DELIMITER $$
CREATE PROCEDURE sp_create_order(IN p_customer_id INT, IN p_product_id INT, IN p_quantity INT, IN p_price DECIMAL(10,2))
BEGIN
	DECLARE old_stock_quantity INT;

    START TRANSACTION;
    SELECT stock_quantity INTO old_stock_quantity
    FROM inventory WHERE product_id = p_product_id;
    IF p_quantity > old_stock_quantity THEN
		ROLLBACK;
        SELECT 'không đủ số lượng tồn kho' AS message;
	ELSE
		INSERT INTO orders
        VALUES (null, p_customer_id, default, p_quantity*p_price, default);
        
        INSERT INTO order_items
        VALUES (null, LAST_INSERT_ID(), p_product_id, p_quantity, p_price);
        
        UPDATE inventory
        SET stock_quantity = stock_quantity - p_quantity
        WHERE product_id = p_product_id;
        
        COMMIT;
	END IF;
END $$
DELIMITER ;

DROP PROCEDURE sp_create_order;

DELIMITER $$
CREATE PROCEDURE sp_pay_order (IN p_order_id INT, IN p_payment_method VARCHAR(10))
BEGIN
	DECLARE p_amount DECIMAL(10,2);
	DECLARE p_status VARCHAR(10);
	START TRANSACTION;
    SELECT status INTO p_status FROM orders WHERE order_id = p_order_id;
    SELECT total_amount INTO p_amount FROM orders WHERE order_id = p_order_id;
    IF p_status <> 'Pending' THEN
		ROLLBACK;
        SELECT 'khong thể cập nhật đơn hàng';
	ELSE
		INSERT INTO payments
        VALUES (null, p_order_id, default, p_amount, p_payment_method, p_status);
        
        UPDATE orders
        SET status = 'Completed'
		WHERE order_id = p_order_id;
        
        COMMIT;
	END IF;
END $$
DELIMITER ;


SELECT * FROM orders;
SELECT * FROM inventory;
SELECT * FROM order_items;
SELECT * FROM payments;