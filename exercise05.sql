USE employee_management02;

DELIMITER $$
CREATE PROCEDURE increase_salary(emp_id INT, p_new_salary DECIMAL(10,2), p_reason TEXT)
BEGIN
	DECLARE p_old_salary DECIMAL(10,2);
	
    
    IF NOT EXISTS(SELECT 1 FROM employees WHERE employee_id = emp_id) THEN
		ROLLBACK;		
	ELSE
		START TRANSACTION;
		SELECT base_salary INTO p_old_salary FROM salaries WHERE employee_id = emp_id;
    
		UPDATE salaries
        SET base_salary = p_new_salary
		WHERE employee_id = emp_id;
        
        INSERT INTO salary_history
        VALUES (null, emp_id, p_old_salary, p_new_salary, default, p_reason);
        
        COMMIT;
	END IF;
END $$
DELIMITER ;

SELECT * FROM employees;
SELECT * FROM salaries;
SELECT * FROM salary_history;