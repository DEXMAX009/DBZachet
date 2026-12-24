-- Выполнять в базе postgres, а не в beauty_salon_db.
-- CREATE DATABASE нельзя выполнять внутри транзакции.
CREATE DATABASE beauty_salon_db
    WITH ENCODING = 'UTF8'
         TEMPLATE = template0;
