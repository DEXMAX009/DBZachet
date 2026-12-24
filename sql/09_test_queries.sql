-- Контрольные запросы и проверка триггера.
-- Выполнять после 02, 03, 05 и 06.
SELECT * FROM clients ORDER BY client_id;
SELECT * FROM masters ORDER BY master_id;
SELECT * FROM services ORDER BY service_id;
SELECT * FROM appointments ORDER BY starts_at;
SELECT * FROM v_master_workload ORDER BY work_date, master_id;
SELECT * FROM v_average_check;
SELECT * FROM v_monthly_revenue ORDER BY month;
SELECT * FROM v_master_appointments ORDER BY starts_at;

-- Тест запрета пересечения. Транзакция в конце откатывается.
BEGIN;

INSERT INTO appointments
(client_id, master_id, starts_at, ends_at, status)
VALUES
(1, 1, '2027-01-15 10:00:00+03', '2027-01-15 11:00:00+03', 'booked');

DO $$
BEGIN
    BEGIN
        INSERT INTO appointments
        (client_id, master_id, starts_at, ends_at, status)
        VALUES
        (2, 1, '2027-01-15 10:30:00+03', '2027-01-15 11:30:00+03', 'booked');

        RAISE EXCEPTION 'ОШИБКА ТЕСТА: триггер не запретил пересечение';
    EXCEPTION
        WHEN SQLSTATE '23P01' THEN
            RAISE NOTICE 'ТЕСТ ПРОЙДЕН: пересекающаяся запись отклонена';
    END;
END;
$$;

ROLLBACK;

-- Тест специализации: мастер 1 не должен оказывать услугу
-- со специализацией, которой у него нет.
