SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE dodaj_job (
    p_id jobs.job_id%TYPE,
    p_title jobs.job_title%TYPE
) IS
BEGIN
    INSERT INTO jobs (job_id, job_title) VALUES (p_id, p_title);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Takie stanowisko już istnieje');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: ' || SQLERRM);
END;
/
BEGIN
    dodaj_job('IT_TEST', 'Tester');
    dodaj_job('IT_TEST', 'Tester');
END;
/

CREATE OR REPLACE PROCEDURE akt_job (
    p_id jobs.job_id%TYPE,
    p_title jobs.job_title%TYPE
) IS
    e_no_update EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_no_update, -20001);
BEGIN
    UPDATE jobs SET job_title = p_title WHERE job_id = p_id;
    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_no_update;
    END IF;
EXCEPTION
    WHEN e_no_update THEN
        DBMS_OUTPUT.PUT_LINE('Nie zaktualizowano żadnego wiersza');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: ' || SQLERRM);
END;
/
BEGIN
    akt_job('IT_TEST', 'Starszy Tester');
    akt_job('BRAK', 'Test');
END;
/

CREATE OR REPLACE PROCEDURE usun_job (
    p_id jobs.job_id%TYPE
) IS
    e_no_delete EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_no_delete, -20002);
BEGIN
    DELETE FROM jobs WHERE job_id = p_id;
    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_no_delete;
    END IF;
EXCEPTION
    WHEN e_no_delete THEN
        DBMS_OUTPUT.PUT_LINE('Nie usunięto żadnego wiersza');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: ' || SQLERRM);
END;
/
BEGIN
    usun_job('IT_TEST');
    usun_job('IT_TEST');
END;
/

CREATE OR REPLACE PROCEDURE dane_prac (
    p_id IN employees.employee_id%TYPE,
    p_zarobki OUT employees.salary%TYPE,
    p_nazwisko OUT employees.last_name%TYPE
) IS
BEGIN
    SELECT salary, last_name INTO p_zarobki, p_nazwisko
    FROM employees
    WHERE employee_id = p_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Brak pracownika o podanym ID');
END;
/
DECLARE
    v_pensja employees.salary%TYPE;
    v_nazwisko employees.last_name%TYPE;
BEGIN
    dane_prac(100, v_pensja, v_nazwisko);
    DBMS_OUTPUT.PUT_LINE(v_nazwisko || ' - ' || v_pensja);
END;
/

CREATE OR REPLACE PROCEDURE dodaj_prac (
    p_first_name employees.first_name%TYPE DEFAULT 'Jan',
    p_last_name employees.last_name%TYPE DEFAULT 'Kowalski',
    p_email employees.email%TYPE DEFAULT 'JKOWALSK',
    p_salary employees.salary%TYPE DEFAULT 5000,
    p_phone employees.phone_number%TYPE DEFAULT '515.123.4567',
    p_hire_date employees.hire_date%TYPE DEFAULT SYSDATE,
    p_job_id employees.job_id%TYPE DEFAULT 'IT_PROG',
    p_comm employees.commission_pct%TYPE DEFAULT NULL,
    p_mgr_id employees.manager_id%TYPE DEFAULT 103,
    p_dept_id employees.department_id%TYPE DEFAULT 60
) IS
    e_za_duzo EXCEPTION;
BEGIN
    IF p_salary > 20000 THEN
        RAISE e_za_duzo;
    END IF;
    INSERT INTO employees (
        employee_id, first_name, last_name, email, phone_number,
        hire_date, job_id, salary, commission_pct, manager_id, department_id
    ) VALUES (
        seq_emp.NEXTVAL, p_first_name, p_last_name, p_email, p_phone,
        p_hire_date, p_job_id, p_salary, p_comm, p_mgr_id, p_dept_id
    );
EXCEPTION
    WHEN e_za_duzo THEN
        DBMS_OUTPUT.PUT_LINE('Wynagrodzenie nie może przekraczać 20000');
END;
/
BEGIN
    dodaj_prac('Adam', 'Nowak', 'ANOWAK', 6500);
    dodaj_prac('Anna', 'Bogata', 'ABOGATA', 25000);
END;
/
ROLLBACK;

CREATE OR REPLACE PROCEDURE srednia_mgr (
    p_mgr_id IN employees.manager_id%TYPE,
    p_srednia OUT NUMBER
) IS
BEGIN
    SELECT ROUND(AVG(salary), 2) INTO p_srednia
    FROM employees
    WHERE manager_id = p_mgr_id;
END;
/
DECLARE
    v_sr NUMBER;
BEGIN
    srednia_mgr(100, v_sr);
    DBMS_OUTPUT.PUT_LINE('Średnia: ' || v_sr);
END;
/

CREATE OR REPLACE PROCEDURE podwyzka_dept (
    p_dept_id employees.department_id%TYPE,
    p_procent NUMBER
) IS
    CURSOR c_emp IS
        SELECT e.employee_id, e.salary, j.min_salary, j.max_salary
        FROM employees e
        JOIN jobs j ON e.job_id = j.job_id
        WHERE e.department_id = p_dept_id;
    e_brak_dept EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_brak_dept, -2291);
    v_ile NUMBER;
    v_nowa employees.salary%TYPE;
BEGIN
    SELECT COUNT(*) INTO v_ile FROM departments WHERE department_id = p_dept_id;
    IF v_ile = 0 THEN
        RAISE e_brak_dept;
    END IF;

    FOR r IN c_emp LOOP
        v_nowa := r.salary * (1 + p_procent / 100);
        IF v_nowa BETWEEN r.min_salary AND r.max_salary THEN
            UPDATE employees SET salary = v_nowa WHERE employee_id = r.employee_id;
        ELSE
            DBMS_OUTPUT.PUT_LINE('Poza widełkami dla ID: ' || r.employee_id);
        END IF;
    END LOOP;
EXCEPTION
    WHEN e_brak_dept THEN
        DBMS_OUTPUT.PUT_LINE('Nie istnieje taki departament');
END;
/
BEGIN
    podwyzka_dept(60, 10);
    podwyzka_dept(9999, 10);
END;
/
ROLLBACK;

CREATE OR REPLACE PROCEDURE przenies_prac (
    p_emp_id employees.employee_id%TYPE,
    p_new_dept_id employees.department_id%TYPE
) IS
    e_brak_dept EXCEPTION;
    e_brak_prac EXCEPTION;
    v_ile NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_ile FROM departments WHERE department_id = p_new_dept_id;
    IF v_ile = 0 THEN
        RAISE e_brak_dept;
    END IF;

    UPDATE employees SET department_id = p_new_dept_id WHERE employee_id = p_emp_id;
    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_brak_prac;
    END IF;
EXCEPTION
    WHEN e_brak_dept THEN
        DBMS_OUTPUT.PUT_LINE('Docelowy departament nie istnieje');
    WHEN e_brak_prac THEN
        DBMS_OUTPUT.PUT_LINE('Pracownik nie istnieje');
END;
/
BEGIN
    przenies_prac(105, 50);
    przenies_prac(105, 9999);
    przenies_prac(9999, 50);
END;
/
ROLLBACK;

CREATE OR REPLACE PROCEDURE usun_dept (
    p_dept_id departments.department_id%TYPE
) IS
BEGIN
    DELETE FROM departments WHERE department_id = p_dept_id;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Nie można usunąć departamentu: ' || SQLERRM);
END;
/
BEGIN
    usun_dept(50);
    usun_dept(120);
END;
/
ROLLBACK;