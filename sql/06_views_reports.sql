-- Представление загрузки мастеров по сменам.
-- Загрузка считается как сумма длительности завершённых и активных записей
-- относительно длительности смен за календарный день записи.
CREATE OR REPLACE VIEW v_master_workload AS
WITH shift_hours AS (
    SELECT master_id,
           (starts_at::date) AS work_date,
           SUM(EXTRACT(EPOCH FROM (ends_at - starts_at)) / 3600.0) AS shift_hours
    FROM shifts
    GROUP BY master_id, starts_at::date
),
appointment_hours AS (
    SELECT master_id,
           starts_at::date AS work_date,
           SUM(EXTRACT(EPOCH FROM (ends_at - starts_at)) / 3600.0) AS booked_hours
    FROM appointments
    WHERE status NOT IN ('cancelled', 'no_show')
    GROUP BY master_id, starts_at::date
)
SELECT m.master_id,
       m.first_name || ' ' || m.last_name AS master_name,
       sh.work_date,
       ROUND(COALESCE(ah.booked_hours, 0)::numeric, 2) AS booked_hours,
       ROUND(sh.shift_hours::numeric, 2) AS shift_hours,
       ROUND(
           CASE WHEN sh.shift_hours > 0
                THEN COALESCE(ah.booked_hours, 0) / sh.shift_hours * 100
                ELSE 0 END::numeric, 2
       ) AS workload_percent
FROM shift_hours sh
JOIN masters m ON m.master_id = sh.master_id
LEFT JOIN appointment_hours ah
       ON ah.master_id = sh.master_id AND ah.work_date = sh.work_date;

-- Средний чек: сумма успешных оплат по завершённым записям.
CREATE OR REPLACE VIEW v_average_check AS
SELECT COUNT(*) AS paid_appointments,
       COALESCE(ROUND(AVG(total_amount), 2), 0) AS average_check,
       COALESCE(SUM(total_amount), 0) AS total_revenue
FROM (
    SELECT a.appointment_id,
           SUM(p.amount) AS total_amount
    FROM appointments a
    JOIN payments p ON p.appointment_id = a.appointment_id
    WHERE a.status = 'completed'
      AND p.status = 'paid'
    GROUP BY a.appointment_id
) checks;

-- Детализация среднего чека по месяцам.
CREATE OR REPLACE VIEW v_monthly_revenue AS
WITH checks AS (
    SELECT p.appointment_id,
           DATE_TRUNC('month', MIN(p.paid_at))::date AS month,
           SUM(p.amount) AS total_amount
    FROM payments p
    JOIN appointments a ON a.appointment_id = p.appointment_id
    WHERE p.status = 'paid' AND a.status = 'completed'
    GROUP BY p.appointment_id
)
SELECT month,
       COUNT(*) AS paid_appointments,
       SUM(total_amount) AS revenue,
       ROUND(AVG(total_amount), 2) AS average_check
FROM checks
GROUP BY month;

-- Безопасное представление для рабочего интерфейса мастера.
-- Здесь нет оплат, суммы покупок и истории финансовых операций.
CREATE OR REPLACE VIEW v_master_appointments AS
SELECT a.appointment_id,
       a.master_id,
       c.first_name || ' ' || c.last_name AS client_name,
       a.starts_at,
       a.ends_at,
       a.status,
       STRING_AGG(s.name, ', ' ORDER BY s.name) AS services
FROM appointments a
JOIN clients c ON c.client_id = a.client_id
LEFT JOIN appointment_services aps ON aps.appointment_id = a.appointment_id
LEFT JOIN services s ON s.service_id = aps.service_id
GROUP BY a.appointment_id, a.master_id, c.first_name, c.last_name,
         a.starts_at, a.ends_at, a.status;
