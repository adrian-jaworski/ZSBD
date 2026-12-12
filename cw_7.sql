SET SERVEROUTPUT ON;

CREATE OR REPLACE FUNCTION nazwa_pracy (
    p_id jobs.job_id%TYPE
) RETURN VARCHAR2 IS
    v_tytul jobs.job_title%TYPE;
BEGIN
    SELECT job_title INTO v_tytul
    FROM jobs
    WHERE job_id = p_id;

    RETURN v_tytul;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Nie ma takiej pracy';
END;
/
SELECT nazwa_pracy('IT_PROG') FROM dual;
SELECT nazwa_pracy('BRAK') FROM dual;

CREATE OR REPLACE FUNCTION roczne_zarobki (
    p_id employees.employee_id%TYPE
) RETURN NUMBER IS
    v_wynik NUMBER;
BEGIN
    SELECT (salary * 12) + (salary * NVL(commission_pct, 0))
    INTO v_wynik
    FROM employees
    WHERE employee_id = p_id;
    RETURN v_wynik;
END;
/
SELECT employee_id, last_name, roczne_zarobki(employee_id) AS roczne
FROM employees
WHERE ROWNUM <= 5;

CREATE OR REPLACE FUNCTION tel_nawias (
    p_tel VARCHAR2
) RETURN VARCHAR2 IS
BEGIN
    RETURN '(' || SUBSTR(p_tel, 1, 3) || ')' || SUBSTR(p_tel, 4);
END;
/
SELECT phone_number, tel_nawias(phone_number)
FROM employees
WHERE ROWNUM <= 5;

CREATE OR REPLACE FUNCTION zmien_litery (
    p_tekst VARCHAR2
) RETURN VARCHAR2 IS
BEGIN
    RETURN UPPER(SUBSTR(p_tekst, 1, 1)) ||
           LOWER(SUBSTR(p_tekst, 2, LENGTH(p_tekst) - 2)) ||
           UPPER(SUBSTR(p_tekst, -1, 1));
END;
/
SELECT zmien_litery('bAzA dAnYcH') FROM dual;

CREATE OR REPLACE FUNCTION pesel_data (
    p_pesel VARCHAR2
) RETURN VARCHAR2 IS
    v_rok NUMBER;
    v_mies NUMBER;
    v_dzien VARCHAR2(2);
BEGIN
    v_rok := TO_NUMBER(SUBSTR(p_pesel, 1, 2));
    v_mies := TO_NUMBER(SUBSTR(p_pesel, 3, 2));
    v_dzien := SUBSTR(p_pesel, 5, 2);

    IF v_mies > 20 THEN
        v_rok := 2000 + v_rok;
        v_mies := v_mies - 20;
    ELSE
        v_rok := 1900 + v_rok;
    END IF;

    RETURN v_rok || '-' || LPAD(v_mies, 2, '0') || '-' || v_dzien;
END;
/
SELECT pesel_data('89051212345'), pesel_data('04270812345') FROM dual;

CREATE OR REPLACE FUNCTION info_kraj (
    p_kraj countries.country_name%TYPE
) RETURN VARCHAR2 IS
    v_kraj_id countries.country_id%TYPE;
    v_dept NUMBER;
    v_prac NUMBER;
BEGIN
    SELECT country_id INTO v_kraj_id
    FROM countries
    WHERE country_name = p_kraj;
    SELECT COUNT(*) INTO v_dept
    FROM departments d
    JOIN locations l ON d.location_id = l.location_id
    WHERE l.country_id = v_kraj_id;
    SELECT COUNT(*) INTO v_prac
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    JOIN locations l ON d.location_id = l.location_id
    WHERE l.country_id = v_kraj_id;
    RETURN 'Pracownicy: ' || v_prac || ', Departamenty: ' || v_dept;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Brak takiego kraju';
END;
/
SELECT info_kraj('United States of America'), info_kraj('Polska') FROM dual;

CREATE OR REPLACE FUNCTION gen_id (
    p_imie VARCHAR2,
    p_nazw VARCHAR2,
    p_tel VARCHAR2
) RETURN VARCHAR2 IS
BEGIN
    RETURN UPPER(SUBSTR(p_nazw, 1, 3)) ||
           SUBSTR(p_tel, -4) ||
           UPPER(SUBSTR(p_imie, 1, 1));
END;
/
SELECT first_name, last_name, phone_number, gen_id(first_name, last_name, phone_number)
FROM employees
WHERE ROWNUM <= 5;