-- Демонстрация разграничения доступа.
-- Скрипт выполняется администратором БД.
-- Роль не имеет права входа: её можно назначить конкретной учётной записи мастера.

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'salon_master') THEN
        CREATE ROLE salon_master NOLOGIN;
    END IF;
END
$$;

REVOKE ALL ON clients, client_phones, payments, certificates,
    certificate_transactions FROM salon_master;

GRANT USAGE ON SCHEMA public TO salon_master;
GRANT SELECT ON v_master_appointments TO salon_master;
GRANT SELECT ON services TO salon_master;

-- Пример назначения роли существующему пользователю PostgreSQL:
-- GRANT salon_master TO username_master;
--
-- Важно: владельцу БД и суперпользователю ограничения не мешают.
-- Для реального приложения создавайте отдельные логины и не выдавайте им
-- права владельца или суперпользователя.
