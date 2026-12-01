SET SERVEROUTPUT ON;
DECLARE
    numer_max departments.department_id%TYPE;
    v_nazwa_dept departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id) INTO numer_max FROM departments;
    DBMS_OUTPUT.PUT_LINE('Maksymalny numer departamentu: ' || numer_max);

    INSERT INTO departments (department_id, department_name)
    VALUES (numer_max + 10, v_nazwa_dept);
END;
/

ROLLBACK;

DECLARE
    numer_max departments.department_id%TYPE;
    v_nazwa_dept departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id) INTO numer_max FROM departments;
    DBMS_OUTPUT.PUT_LINE('Maksymalny numer departamentu: ' || numer_max);

    INSERT INTO departments (department_id, department_name)
    VALUES (numer_max + 10, v_nazwa_dept);

    UPDATE departments
    SET location_id = 3000
    WHERE department_id = numer_max + 10;

    COMMIT;
END;
/

CREATE TABLE nowa (
    wartosc VARCHAR2(10)
);
BEGIN
    FOR i IN 1..10 LOOP
        IF i NOT IN (4, 6) THEN
            INSERT INTO nowa (wartosc) VALUES (TO_CHAR(i));
        END IF;
    END LOOP;
    COMMIT;
END;
/

DECLARE
    v_kraj countries%ROWTYPE;
BEGIN
    SELECT * INTO v_kraj
    FROM countries
    WHERE country_id = 'CA';

    DBMS_OUTPUT.PUT_LINE('Nazwa kraju: ' || v_kraj.country_name || ', Region ID: ' || v_kraj.region_id);
END;
/

DECLARE
    CURSOR c_jobs IS
        SELECT * FROM jobs WHERE job_title LIKE '%Manager%';
    v_job jobs%ROWTYPE;
    v_licznik NUMBER := 0;
BEGIN
    OPEN c_jobs;
    LOOP
        FETCH c_jobs INTO v_job;
        EXIT WHEN c_jobs%NOTFOUND;

        UPDATE jobs
        SET min_salary = ROUND(v_job.min_salary * 1.05)
        WHERE job_id = v_job.job_id;

        v_licznik := v_licznik + 1;
    END LOOP;
    CLOSE c_jobs;

    DBMS_OUTPUT.PUT_LINE('Liczba zaktualizowanych rekordów: ' || v_licznik);
END;
/

ROLLBACK;

DECLARE
    v_job jobs%ROWTYPE;
BEGIN
    SELECT * INTO v_job
    FROM jobs
    WHERE max_salary = (SELECT MAX(max_salary) FROM jobs);

    DBMS_OUTPUT.PUT_LINE('Stanowisko: ' || v_job.job_title || ' (' || v_job.job_id || '), Max pensja: ' || v_job.max_salary);
END;
/

DECLARE
    CURSOR c_kraje (p_region_id countries.region_id%TYPE) IS
        SELECT c.country_name,
               (SELECT COUNT(*)
                FROM employees e
                JOIN departments d ON e.department_id = d.department_id
                JOIN locations l ON d.location_id = l.location_id
                WHERE l.country_id = c.country_id) AS liczba_pracownikow
        FROM countries c
        WHERE c.region_id = p_region_id;
BEGIN
    FOR r_kraj IN c_kraje(1) LOOP
        DBMS_OUTPUT.PUT_LINE('Kraj: ' || r_kraj.country_name || ' - Liczba pracowników: ' || r_kraj.liczba_pracownikow);
    END LOOP;
END;
/

DECLARE
    CURSOR c_dept50 IS
        SELECT salary, last_name
        FROM employees
        WHERE department_id = 50;
BEGIN
    FOR r_emp IN c_dept50 LOOP
        IF r_emp.salary > 3100 THEN
            DBMS_OUTPUT.PUT_LINE(r_emp.last_name || ' - nie dawać podwyżki');
        ELSE
            DBMS_OUTPUT.PUT_LINE(r_emp.last_name || ' - dać podwyżkę');
        END IF;
    END LOOP;
END;
/

DECLARE
    CURSOR c_pracownicy (
        p_min NUMBER,
        p_max NUMBER,
        p_czesc_imienia VARCHAR2
    ) IS
        SELECT salary, first_name, last_name
        FROM employees
        WHERE salary BETWEEN p_min AND p_max
          AND UPPER(first_name) LIKE '%' || UPPER(p_czesc_imienia) || '%';
BEGIN

    DBMS_OUTPUT.PUT_LINE('--- Widełki 1000-5000, litera a/A ---');
    FOR r_emp IN c_pracownicy(1000, 5000, 'a') LOOP
        DBMS_OUTPUT.PUT_LINE(r_emp.first_name || ' ' || r_emp.last_name || ' - ' || r_emp.salary);
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- Widełki 5000-20000, litera u/U ---');
    FOR r_emp IN c_pracownicy(5000, 20000, 'u') LOOP
        DBMS_OUTPUT.PUT_LINE(r_emp.first_name || ' ' || r_emp.last_name || ' - ' || r_emp.salary);
    END LOOP;
END;
/

CREATE TABLE statystyki_menedzerow (
    manager_id NUMBER,
    liczba_podwladnych NUMBER,
    roznica_pensji NUMBER
);
DECLARE
    CURSOR c_mgr IS
        SELECT manager_id,
               COUNT(*) AS liczba_podwladnych,
               MAX(salary) - MIN(salary) AS roznica_pensji
        FROM employees
        WHERE manager_id IS NOT NULL
        GROUP BY manager_id;
BEGIN
    FOR r_mgr IN c_mgr LOOP
        INSERT INTO statystyki_menedzerow (manager_id, liczba_podwladnych, roznica_pensji)
        VALUES (r_mgr.manager_id, r_mgr.liczba_podwladnych, r_mgr.roznica_pensji);
    END LOOP;
    COMMIT;
END;
/