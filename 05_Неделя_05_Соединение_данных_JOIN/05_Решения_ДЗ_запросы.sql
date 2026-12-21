-- Извлечённые SQL-запросы из отправленного ДЗ (Неделя 05 — Соединение данных при помощи JOIN)

-- Ячейка 5 (### Задача 1. Количество мест в самолетах (баллы: 2))
%%sql_query cell_1_1
-- Задача 1. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    s.fare_conditions,
    a.model_name,
    COUNT(*) AS cnt_seat
FROM sql_db.fl_aircrafts_data a
JOIN sql_db.fl_seats s ON a.aircraft_code = s.aircraft_code
GROUP BY 
    s.fare_conditions, 
    a.model_name
ORDER BY 
    a.model_name, 
    s.fare_conditions;

-- Ячейка 6 (### Задача 1. Количество мест в самолетах (баллы: 2))
%%sql_query_submit cell_1_2
--Проверка запроса для задачи 1. SQL-запрос (на проверку)

SELECT 
    s.fare_conditions,
    a.model_name,
    COUNT(*) AS cnt_seat
FROM sql_db.fl_aircrafts_data a
JOIN sql_db.fl_seats s ON a.aircraft_code = s.aircraft_code
GROUP BY 
    s.fare_conditions, 
    a.model_name
ORDER BY 
    a.model_name, 
    s.fare_conditions;

-- Ячейка 8 (### Задача 2. Среднее время между бронированием и отправлением самолета (баллы: 2))
%%sql_query cell_2_1
-- Задача 2. Ячейка 1. SQL-запрос (черновик). Соединение postgres 
SELECT 
    f.flight_id,
    AVG(f.actual_departure - b.book_date) AS avg_time
FROM sql_db.fl_flights f
JOIN sql_db.fl_ticket_flights tf ON f.flight_id = tf.flight_id
JOIN sql_db.fl_tickets t ON tf.ticket_no = t.ticket_no
JOIN sql_db.fl_bookings b ON t.book_ref = b.book_ref
WHERE f.actual_departure >= '2017-01-01 00:00:00+03' 
  AND f.actual_departure <= '2017-01-14 23:59:59+03'
GROUP BY f.flight_id
ORDER BY avg_time DESC;

-- Ячейка 9 (### Задача 2. Среднее время между бронированием и отправлением самолета (баллы: 2))
%%sql_query_submit cell_2_2
--Проверка запроса для задачи 2. SQL-запрос (на проверку)

SELECT 
    f.flight_id,
    AVG(f.actual_departure - b.book_date) AS avg_time
FROM sql_db.fl_flights f
JOIN sql_db.fl_ticket_flights tf ON f.flight_id = tf.flight_id
JOIN sql_db.fl_tickets t ON tf.ticket_no = t.ticket_no
JOIN sql_db.fl_bookings b ON t.book_ref = b.book_ref
WHERE f.actual_departure >= '2017-01-01 00:00:00+03' 
  AND f.actual_departure <= '2017-01-14 23:59:59+03'
GROUP BY f.flight_id
ORDER BY avg_time DESC;

-- Ячейка 11 (### Задача 3. Продажи билетов с прибытием в Москву 1 июня 2017 года (баллы: 2))
%%sql_query cell_3_1
-- Задача 3. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    f.flight_id,
    COUNT(tf.ticket_no) AS cnt,
    SUM(tf.amount) AS summ
FROM sql_db.fl_flights f
JOIN sql_db.fl_ticket_flights tf ON f.flight_id = tf.flight_id
JOIN sql_db.fl_airports_data a ON f.arrival_airport = a.airport_code
WHERE f.actual_arrival >= '2017-06-01 00:00:00+03' 
  AND f.actual_arrival < '2017-06-02 00:00:00+03'
  AND a.city->>'ru' = 'Москва'
GROUP BY f.flight_id
ORDER BY f.flight_id;

-- Ячейка 12 (### Задача 3. Продажи билетов с прибытием в Москву 1 июня 2017 года (баллы: 2))
%%sql_query_submit cell_3_2
--Проверка запроса для задачи 3. SQL-запрос (на проверку)

SELECT 
    f.flight_id,
    COUNT(tf.ticket_no) AS cnt,
    SUM(tf.amount) AS summ
FROM sql_db.fl_flights f
JOIN sql_db.fl_ticket_flights tf ON f.flight_id = tf.flight_id
JOIN sql_db.fl_airports_data a ON f.arrival_airport = a.airport_code
WHERE f.actual_arrival >= '2017-06-01 00:00:00+03' 
  AND f.actual_arrival < '2017-06-02 00:00:00+03'
  AND a.city->>'ru' = 'Москва'
GROUP BY f.flight_id
ORDER BY f.flight_id;

-- Ячейка 14 (### Задача 4. Ранние рейсы из Москвы и Ульяновска (баллы: 2))
%%sql_query cell_4_1
-- Задача 4. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT
    a.airport_code,
    a.city->>'en' AS city_name,
    COUNT(f.flight_id) AS departure_count
FROM sql_db.fl_airports_data a
LEFT JOIN sql_db.fl_flights f 
    ON a.airport_code = f.departure_airport 
    AND f.actual_departure >= '2017-03-01 06:00:00+03' 
    AND f.actual_departure <= '2017-03-01 12:00:00+03'
WHERE a.city->>'en' IN ('Moscow', 'Ulyanovsk')
GROUP BY a.airport_code, a.city->>'en'
ORDER BY a.airport_code;

-- Ячейка 15 (### Задача 4. Ранние рейсы из Москвы и Ульяновска (баллы: 2))
%%sql_query_submit cell_4_2
--Проверка запроса для задачи 4. SQL-запрос (на проверку)

SELECT
    a.airport_code,
    a.city->>'en' AS city_name,
    COUNT(f.flight_id) AS departure_count
FROM sql_db.fl_airports_data a
LEFT JOIN sql_db.fl_flights f 
    ON a.airport_code = f.departure_airport 
    AND f.actual_departure >= '2017-03-01 06:00:00+03' 
    AND f.actual_departure <= '2017-03-01 12:00:00+03'
WHERE a.city->>'en' IN ('Moscow', 'Ulyanovsk')
GROUP BY a.airport_code, a.city->>'en'
ORDER BY a.airport_code;

-- Ячейка 17 (### Задача 5. Анализ дальности моделей самолетов (баллы: 2))
%%sql_query cell_5_1
-- Задача 5. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    a.model_name,
    COUNT(s.aircraft_code) AS cnt_subs
FROM sql_db.fl_aircrafts_data a
JOIN sql_db.fl_aircrafts_data s 
    ON s.range >= a.range 
    AND a.aircraft_code != s.aircraft_code
GROUP BY a.model_name
ORDER BY a.model_name;

-- Ячейка 18 (### Задача 5. Анализ дальности моделей самолетов (баллы: 2))
%%sql_query_submit cell_5_2
--Проверка запроса для задачи 5. SQL-запрос (на проверку)

SELECT 
    a.model_name,
    COUNT(s.aircraft_code) AS cnt_subs
FROM sql_db.fl_aircrafts_data a
LEFT JOIN sql_db.fl_aircrafts_data s 
    ON s.range >= a.range 
    AND a.aircraft_code != s.aircraft_code
GROUP BY a.model_name
ORDER BY a.model_name;
