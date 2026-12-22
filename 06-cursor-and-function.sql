-- MySQL 8.0.16+ | Run once in the MySQL client or Workbench.
USE siddhesh_sql_practice;

-- This exercise uses its own table because it needs an address column.
CREATE TABLE cursor_employee (
    eid INT PRIMARY KEY,
    address VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL
);
INSERT INTO cursor_employee VALUES
    (1, 'Pune', 55000), (2, 'Pune', 40000), (3, 'Mumbai', 60000);

DELIMITER $$
CREATE PROCEDURE proc_with_cur(IN p_address VARCHAR(100))
MODIFIES SQL DATA
BEGIN
    DECLARE v_id INT;
    DECLARE v_salary DECIMAL(10,2);
    DECLARE finished BOOLEAN DEFAULT FALSE;
    DECLARE employee_rows CURSOR FOR
        SELECT eid, salary FROM cursor_employee WHERE address = p_address;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET finished = TRUE;

    OPEN employee_rows;
    pay_loop: LOOP
        FETCH employee_rows INTO v_id, v_salary;
        IF finished THEN
            LEAVE pay_loop;
        END IF;

        -- Apply 10% at or above 55000 and 20% below the threshold.
        IF v_salary >= 55000 THEN
            UPDATE cursor_employee SET salary = v_salary * 1.10 WHERE eid = v_id;
        ELSE
            UPDATE cursor_employee SET salary = v_salary * 1.20 WHERE eid = v_id;
        END IF;
    END LOOP;
    CLOSE employee_rows;
END$$

CREATE FUNCTION updateAddress(p_id INT, p_new_address VARCHAR(100))
RETURNS VARCHAR(100)
DETERMINISTIC
MODIFIES SQL DATA
BEGIN
    UPDATE cursor_employee SET address = p_new_address WHERE eid = p_id;
    RETURN p_new_address;
END$$
DELIMITER ;

-- Run the example in one session. Roll back the changes for another trial.
START TRANSACTION;
CALL proc_with_cur('Pune');
-- Expected salaries in ID order are 60500, 48000 and 60000.
SELECT eid, address, salary FROM cursor_employee ORDER BY eid;
SELECT updateAddress(2, 'Nashik') AS requested_address;
SELECT eid, address FROM cursor_employee WHERE eid = 2;
ROLLBACK;
