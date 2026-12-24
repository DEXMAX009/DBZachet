-- Проверка интервала и запрет пересекающихся записей одного мастера.
-- Advisory lock сериализует параллельные проверки для одного мастера.

CREATE OR REPLACE FUNCTION fn_check_appointment_overlap()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.ends_at <= NEW.starts_at THEN
        RAISE EXCEPTION 'Время окончания должно быть позже времени начала';
    END IF;

    -- Для одного мастера параллельные транзакции проходят проверку по очереди.
    PERFORM pg_advisory_xact_lock(NEW.master_id);

    IF NEW.status NOT IN ('cancelled', 'no_show') AND EXISTS (
        SELECT 1
        FROM appointments a
        WHERE a.master_id = NEW.master_id
          AND a.appointment_id <> COALESCE(NEW.appointment_id, -1)
          AND a.status NOT IN ('cancelled', 'no_show')
          AND tstzrange(a.starts_at, a.ends_at, '[)')
              && tstzrange(NEW.starts_at, NEW.ends_at, '[)')
    ) THEN
        RAISE EXCEPTION
            'Мастер % уже занят в выбранный интервал', NEW.master_id
            USING ERRCODE = '23P01';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_appointment_no_overlap
BEFORE INSERT OR UPDATE OF master_id, starts_at, ends_at, status
ON appointments
FOR EACH ROW
EXECUTE FUNCTION fn_check_appointment_overlap();

-- Дополнительная проверка: специализация мастера должна соответствовать услуге.
CREATE OR REPLACE FUNCTION fn_check_master_service_specialization()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_master_id BIGINT;
    v_specialization_id BIGINT;
BEGIN
    SELECT a.master_id
      INTO v_master_id
      FROM appointments a
     WHERE a.appointment_id = NEW.appointment_id;

    SELECT s.specialization_id
      INTO v_specialization_id
      FROM services s
     WHERE s.service_id = NEW.service_id;

    IF NOT EXISTS (
        SELECT 1
          FROM master_specializations ms
         WHERE ms.master_id = v_master_id
           AND ms.specialization_id = v_specialization_id
    ) THEN
        RAISE EXCEPTION
            'У мастера нет специализации для выбранной услуги';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_master_service_specialization
BEFORE INSERT OR UPDATE OF appointment_id, service_id
ON appointment_services
FOR EACH ROW
EXECUTE FUNCTION fn_check_master_service_specialization();
