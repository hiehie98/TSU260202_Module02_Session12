CREATE DATABASE ecommerce;
USE ecommerce;
-- 1. Bảng customers (Khách hàng)
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Bảng orders (Đơn hàng)
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) DEFAULT 0,
    status ENUM('Pending', 'Completed', 'Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE
);

-- 3. Bảng products (Sản phẩm)
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Bảng order_items (Chi tiết đơn hàng)
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 5. Bảng inventory (Kho hàng)
CREATE TABLE inventory (
    product_id INT PRIMARY KEY,
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- 6. Bảng payments (Thanh toán)
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Credit Card', 'PayPal', 'Bank Transfer', 'Cash') NOT NULL,
    status ENUM('Pending', 'Completed', 'Failed') DEFAULT 'Pending',
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

SELECT * FROM order_items;
SELECT * FROM inventory;

DELIMITER $$
CREATE TRIGGER trigger_before_insert_order_items
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
	DECLARE old_stock_quantity INT;
    SELECT stock_quantity INTO old_stock_quantity FROM inventory
    WHERE product_id = NEW.product_id;
    IF NEW.quantity > old_stock_quantity THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không đủ số lượng tồn kho';
	END IF;
END $$
DELIMITER ;

SELECT * FROM order_items;
SELECT * FROM orders;
SELECT * FROM inventory;

DELIMITER $$
CREATE TRIGGER trigger_after_insert_orders_items
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
	UPDATE orders
    SET total_amount = total_amount + NEW.quantity*NEW.price
    WHERE order_id = NEW.order_id;
END $$
DELIMITER ;
DROP TRIGGER trigger_after_insert_orders_items;

DELIMITER $$
CREATE TRIGGER trigger_before_delete_orders
BEFORE DELETE ON orders
FOR EACH ROW
BEGIN
	IF OLD.status = 'Completed' THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không thể xóa đơn hàng';
	END IF;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trigger_after_delete_order_items
AFTER DELETE ON order_items
FOR EACH ROW
BEGIN
	UPDATE inventory
    SET stock_quantity = stock_quantity + OLD.quantity
	WHERE product_id = OLD.product_id;
END $$
DELIMITER ;



SELECT * FROM order_items;
SELECT * FROM orders;
SELECT * FROM inventory;