-- Учебная демонстрация исходной плоской таблицы и нормализации.
-- Таблицы с префиксом norm_ изолированы от рабочей схемы.

CREATE TABLE norm_flat_example (
    client_name TEXT,
    client_phone TEXT,
    master_name TEXT,
    service_name TEXT,
    appointment_date DATE,
    appointment_time TIME,
    service_price NUMERIC(10,2),
    material_name TEXT,
    material_usage NUMERIC(10,3)
);

INSERT INTO norm_flat_example VALUES
('Анна Иванова','+79990000001','Мария Кузнецова','Маникюр','2026-12-28','10:00',1500,'Гель-лак',5),
('Анна Иванова','+79990000001','Мария Кузнецова','Покрытие гель-лаком','2026-12-28','10:00',1200,'Гель-лак',3);

-- 1НФ: одна строка — одна услуга и один материал; все значения атомарны.
-- В реальной схеме это реализовано таблицами appointments,
-- appointment_services и material_usage.

-- 2НФ и 3НФ: независимые сущности вынесены в отдельные таблицы:
-- clients, client_phones, masters, services, materials и т.д.
-- Подробное объяснение находится в documentation/normalization.md.

SELECT * FROM norm_flat_example;
