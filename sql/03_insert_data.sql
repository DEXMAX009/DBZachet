-- Демонстрационные данные. Можно выполнять один раз на пустой БД.
BEGIN;

INSERT INTO clients (client_id, first_name, last_name, email, birth_date) VALUES
(1, 'Анна', 'Иванова', 'anna@example.com', '2002-04-12'),
(2, 'Елена', 'Петрова', 'elena@example.com', '1998-09-03'),
(3, 'Мария', 'Соколова', 'maria@example.com', '2001-01-21')
ON CONFLICT DO NOTHING;

INSERT INTO client_phones (phone_id, client_id, phone, is_primary) VALUES
(1, 1, '+79990000001', TRUE),
(2, 2, '+79990000002', TRUE),
(3, 3, '+79990000003', TRUE)
ON CONFLICT DO NOTHING;

INSERT INTO specializations (specialization_id, name, description) VALUES
(1, 'Маникюр', 'Уход за ногтями рук'),
(2, 'Парикмахерские услуги', 'Стрижки и укладки'),
(3, 'Косметология', 'Уходовые процедуры')
ON CONFLICT DO NOTHING;

INSERT INTO masters (master_id, first_name, last_name, phone) VALUES
(1, 'Мария', 'Кузнецова', '+79991110001'),
(2, 'Ольга', 'Смирнова', '+79991110002'),
(3, 'Ирина', 'Волкова', '+79991110003')
ON CONFLICT DO NOTHING;

INSERT INTO master_specializations (master_id, specialization_id) VALUES
(1,1), (2,2), (3,3)
ON CONFLICT DO NOTHING;

INSERT INTO services (service_id, specialization_id, name, duration_min, current_price) VALUES
(1,1,'Маникюр классический',60,1500),
(2,1,'Покрытие гель-лаком',45,1200),
(3,2,'Женская стрижка',60,2000),
(4,3,'Уходовая процедура лица',75,2800)
ON CONFLICT DO NOTHING;

INSERT INTO appointments
(appointment_id, client_id, master_id, starts_at, ends_at, status, comment) VALUES
(1,1,1,'2026-12-28 10:00:00+03','2026-12-28 11:00:00+03','completed','Первое посещение'),
(2,2,2,'2026-12-28 12:00:00+03','2026-12-28 13:00:00+03','confirmed',''),
(3,3,3,'2026-12-29 14:00:00+03','2026-12-29 15:15:00+03','booked','')
ON CONFLICT DO NOTHING;

INSERT INTO appointment_services
(appointment_service_id, appointment_id, service_id, price_at_time, quantity) VALUES
(1,1,1,1500,1),
(2,1,2,1200,1),
(3,2,3,2000,1),
(4,3,4,2800,1)
ON CONFLICT DO NOTHING;

INSERT INTO materials (material_id, name, unit, minimum_stock) VALUES
(1,'Гель-лак','мл',100),
(2,'Крем для лица','мл',200),
(3,'Шампунь','мл',300)
ON CONFLICT DO NOTHING;

INSERT INTO warehouses (warehouse_id, name, address) VALUES
(1,'Основной склад','Основное помещение салона')
ON CONFLICT DO NOTHING;

INSERT INTO suppliers (supplier_id, name, phone, email) VALUES
(1,'Beauty Supply','+78005550001','sales@beautysupply.example'),
(2,'ПрофКосметика','+78005550002','info@profcosmetic.example')
ON CONFLICT DO NOTHING;

INSERT INTO material_suppliers (material_id, supplier_id, supplier_sku) VALUES
(1,1,'GEL-01'), (2,2,'CRM-02'), (3,2,'SH-03')
ON CONFLICT DO NOTHING;

INSERT INTO stock (warehouse_id, material_id, quantity) VALUES
(1,1,500), (1,2,900), (1,3,1200)
ON CONFLICT DO NOTHING;

INSERT INTO stock_movements
(movement_id, warehouse_id, material_id, supplier_id, movement_type, quantity, note) VALUES
(1,1,1,1,'in',500,'Начальное поступление'),
(2,1,2,2,'in',900,'Начальное поступление'),
(3,1,3,2,'in',1200,'Начальное поступление')
ON CONFLICT DO NOTHING;

INSERT INTO material_usage (usage_id, appointment_service_id, material_id, quantity_used) VALUES
(1,2,1,5),
(2,4,2,10)
ON CONFLICT DO NOTHING;

INSERT INTO payments (payment_id, appointment_id, amount, payment_method, status) VALUES
(1,1,2700,'card','paid'),
(2,2,2000,'cash','paid')
ON CONFLICT DO NOTHING;

INSERT INTO certificates
(certificate_id, code, client_id, certificate_type, initial_value, remaining_value, expires_at) VALUES
(1,'SALON-2026-001',1,'money',5000,3500,'2027-12-31'),
(2,'SALON-2026-002',2,'sessions',5,5,'2027-06-30')
ON CONFLICT DO NOTHING;

INSERT INTO certificate_transactions
(certificate_transaction_id, certificate_id, appointment_id, amount_change, note) VALUES
(1,1,1,-1500,'Списание по записи')
ON CONFLICT DO NOTHING;

INSERT INTO reviews (review_id, client_id, appointment_id, rating, review_text) VALUES
(1,1,1,5,'Всё понравилось, спасибо!')
ON CONFLICT DO NOTHING;

INSERT INTO shifts (shift_id, master_id, starts_at, ends_at) VALUES
(1,1,'2026-12-28 09:00:00+03','2026-12-28 18:00:00+03'),
(2,2,'2026-12-28 10:00:00+03','2026-12-28 19:00:00+03'),
(3,3,'2026-12-29 10:00:00+03','2026-12-29 18:00:00+03')
ON CONFLICT DO NOTHING;

-- Синхронизация последовательностей после вставки явных ID.
SELECT setval(pg_get_serial_sequence('clients','client_id'), COALESCE((SELECT MAX(client_id) FROM clients),1));
SELECT setval(pg_get_serial_sequence('client_phones','phone_id'), COALESCE((SELECT MAX(phone_id) FROM client_phones),1));
SELECT setval(pg_get_serial_sequence('specializations','specialization_id'), COALESCE((SELECT MAX(specialization_id) FROM specializations),1));
SELECT setval(pg_get_serial_sequence('masters','master_id'), COALESCE((SELECT MAX(master_id) FROM masters),1));
SELECT setval(pg_get_serial_sequence('services','service_id'), COALESCE((SELECT MAX(service_id) FROM services),1));
SELECT setval(pg_get_serial_sequence('appointments','appointment_id'), COALESCE((SELECT MAX(appointment_id) FROM appointments),1));
SELECT setval(pg_get_serial_sequence('appointment_services','appointment_service_id'), COALESCE((SELECT MAX(appointment_service_id) FROM appointment_services),1));
SELECT setval(pg_get_serial_sequence('materials','material_id'), COALESCE((SELECT MAX(material_id) FROM materials),1));
SELECT setval(pg_get_serial_sequence('warehouses','warehouse_id'), COALESCE((SELECT MAX(warehouse_id) FROM warehouses),1));
SELECT setval(pg_get_serial_sequence('suppliers','supplier_id'), COALESCE((SELECT MAX(supplier_id) FROM suppliers),1));
SELECT setval(pg_get_serial_sequence('stock_movements','movement_id'), COALESCE((SELECT MAX(movement_id) FROM stock_movements),1));
SELECT setval(pg_get_serial_sequence('material_usage','usage_id'), COALESCE((SELECT MAX(usage_id) FROM material_usage),1));
SELECT setval(pg_get_serial_sequence('payments','payment_id'), COALESCE((SELECT MAX(payment_id) FROM payments),1));
SELECT setval(pg_get_serial_sequence('certificates','certificate_id'), COALESCE((SELECT MAX(certificate_id) FROM certificates),1));
SELECT setval(pg_get_serial_sequence('certificate_transactions','certificate_transaction_id'), COALESCE((SELECT MAX(certificate_transaction_id) FROM certificate_transactions),1));
SELECT setval(pg_get_serial_sequence('reviews','review_id'), COALESCE((SELECT MAX(review_id) FROM reviews),1));
SELECT setval(pg_get_serial_sequence('shifts','shift_id'), COALESCE((SELECT MAX(shift_id) FROM shifts),1));

COMMIT;
