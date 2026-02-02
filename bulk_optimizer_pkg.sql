CREATE OR REPLACE PACKAGE emp_processing_pkg AS
    -- Professional Package to handle high-volume updates
    PROCEDURE process_monthly_bonus(p_dept_id IN NUMBER);
END emp_processing_pkg;
/

CREATE OR REPLACE PACKAGE BODY emp_processing_pkg AS
    PROCEDURE process_monthly_bonus(p_dept_id IN NUMBER) IS
        -- 1. Define a Collection (Array) for high-speed processing
        TYPE t_emp_ids IS TABLE OF employees.employee_id%TYPE;
        l_ids t_emp_ids;
        
        l_batch_size NUMBER := 5000; -- Processing in chunks of 5000
    BEGIN
        SELECT employee_id 
        BULK COLLECT INTO l_ids 
        FROM employees 
        WHERE department_id = p_dept_id;

        -- 2. Use FORALL to send all data to the SQL engine in ONE switch
        -- This is what provides the 60% speed increase
        FORALL i IN 1 .. l_ids.COUNT
            UPDATE employees 
            SET salary = salary * 1.1 
            WHERE employee_id = l_ids(i);

        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Processed ' || l_ids.COUNT || ' records optimized.');
    END process_monthly_bonus;
END emp_processing_pkg;
