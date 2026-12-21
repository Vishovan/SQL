-- Извлечённые SQL-запросы из отправленного ДЗ (Неделя 06 — Операции над множествами и подзапросы в SQL)

-- Ячейка 5 (### Задача 1. Подготовка списка клиентов для рассылки по истории заказов и отзывов (баллы: 1))
%%sql_query cell_1_1
-- Задача 1. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT *
FROM sql_db.shop_orderitems

-- Ячейка 6 (### Задача 1. Подготовка списка клиентов для рассылки по истории заказов и отзывов (баллы: 1))
%%sql_query_submit cell_1_2
--Проверка запроса для задачи 1. SQL-запрос (на проверку)

-- Ячейка 8 (### Задача 2. Поиск заказов без платежей (баллы: 1))
%%sql_query cell_2_1
-- Задача 2. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT order_id
FROM sql_db.shop_orderitems
EXCEPT
SELECT order_id
FROM sql_db.shop_payments;

-- Ячейка 9 (### Задача 2. Поиск заказов без платежей (баллы: 1))
%%sql_query_submit cell_2_2
--Проверка запроса для задачи 2. SQL-запрос (на проверку)

SELECT order_id
FROM sql_db.shop_orderitems
EXCEPT
SELECT order_id
FROM sql_db.shop_payments;

-- Ячейка 11 (### Задача 3. Первые и последние рейсы января 2017 года (баллы: 1))
%%sql_query cell_3_1
-- Задача 3. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

(
    SELECT 
        flight_id, 
        scheduled_departure
    FROM sql_db.fl_flights
    WHERE status = 'Arrived'
      AND scheduled_departure >= '2017-01-01 00:00:00+0300'
      AND scheduled_departure < '2017-02-01 00:00:00+0300'
    ORDER BY scheduled_departure ASC
    LIMIT 10
)
UNION ALL
(
    SELECT 
        flight_id, 
        scheduled_departure
    FROM sql_db.fl_flights
    WHERE status = 'Arrived'
      AND scheduled_departure >= '2017-01-01 00:00:00+0300'
      AND scheduled_departure < '2017-02-01 00:00:00+0300'
    ORDER BY scheduled_departure DESC
    LIMIT 10
)
ORDER BY flight_id ASC;

-- Ячейка 12 (### Задача 3. Первые и последние рейсы января 2017 года (баллы: 1))
%%sql_query_submit cell_3_2
--Проверка запроса для задачи 3. SQL-запрос (на проверку)

(
    SELECT 
        flight_id, 
        scheduled_departure
    FROM sql_db.fl_flights
    WHERE status = 'Arrived'
      AND scheduled_departure >= '2017-01-01 00:00:00+0300'
      AND scheduled_departure < '2017-02-01 00:00:00+0300'
    ORDER BY scheduled_departure ASC
    LIMIT 10
)
UNION ALL
(
    SELECT 
        flight_id, 
        scheduled_departure
    FROM sql_db.fl_flights
    WHERE status = 'Arrived'
      AND scheduled_departure >= '2017-01-01 00:00:00+0300'
      AND scheduled_departure < '2017-02-01 00:00:00+0300'
    ORDER BY scheduled_departure DESC
    LIMIT 10
)
ORDER BY flight_id ASC;

-- Ячейка 14 (### Задача 4. Поиск свободных мест на рейсе (баллы: 1))
%%sql_query cell_4_1
-- Задача 4. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT seat_no
FROM sql_db.fl_seats
WHERE aircraft_code = (
    SELECT aircraft_code 
    FROM sql_db.fl_flights 
    WHERE flight_id = 1676
)
EXCEPT
SELECT seat_no
FROM sql_db.fl_boarding_passes
WHERE flight_id = 1676
ORDER BY seat_no ASC;

-- Ячейка 15 (### Задача 4. Поиск свободных мест на рейсе (баллы: 1))
%%sql_query_submit cell_4_2
--Проверка запроса для задачи 4. SQL-запрос (на проверку)

SELECT seat_no
FROM sql_db.fl_seats
WHERE aircraft_code = (
    SELECT aircraft_code 
    FROM sql_db.fl_flights 
    WHERE flight_id = 1676
)
EXCEPT
SELECT seat_no
FROM sql_db.fl_boarding_passes
WHERE flight_id = 1676
ORDER BY seat_no ASC;

-- Ячейка 17 (### Задача 5. Клиенты с покупками и отзывами (баллы: 1.5))
%%sql_query cell_5_1
-- Задача 5. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    i.customer_id,
    i.cnt_interactions,
    c.last_name || ' ' || c.first_name AS full_name
FROM (
    SELECT 
        customer_id,
        COUNT(*) AS cnt_interactions,
        COUNT(*) FILTER (WHERE type = 'order') AS cnt_orders,
        COUNT(*) FILTER (WHERE type = 'review') AS cnt_reviews
    FROM (
        SELECT customer_id, 'order' AS type FROM sql_db.shop_orders
        UNION ALL
        SELECT customer_id, 'review' AS type FROM sql_db.shop_reviews
    ) AS all_interactions
    GROUP BY customer_id
    HAVING 
        COUNT(*) FILTER (WHERE type = 'order') > 0 
        AND COUNT(*) FILTER (WHERE type = 'review') > 0
) AS i
JOIN sql_db.shop_customers c ON i.customer_id = c.customer_id
ORDER BY i.cnt_interactions DESC, i.customer_id ASC
LIMIT 5;

-- Ячейка 18 (### Задача 5. Клиенты с покупками и отзывами (баллы: 1.5))
%%sql_query_submit cell_5_2
--Проверка запроса для задачи 5. SQL-запрос (на проверку)

SELECT 
    i.customer_id,
    i.cnt_interactions,
    c.last_name || ' ' || c.first_name AS full_name
FROM (
    SELECT 
        customer_id,
        COUNT(*) AS cnt_interactions,
        COUNT(*) FILTER (WHERE type = 'order') AS cnt_orders,
        COUNT(*) FILTER (WHERE type = 'review') AS cnt_reviews
    FROM (
        SELECT customer_id, 'order' AS type FROM sql_db.shop_orders
        UNION ALL
        SELECT customer_id, 'review' AS type FROM sql_db.shop_reviews
    ) AS all_interactions
    GROUP BY customer_id
    HAVING 
        COUNT(*) FILTER (WHERE type = 'order') > 0 
        AND COUNT(*) FILTER (WHERE type = 'review') > 0
) AS i
JOIN sql_db.shop_customers c ON i.customer_id = c.customer_id
ORDER BY i.cnt_interactions DESC, i.customer_id ASC
LIMIT 5;

-- Ячейка 20 (### Задача 6. Клиенты с количеством заказов выше среднего (баллы: 1.5))
%%sql_query cell_6_1
-- Задача 6. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    customer_id,
    COUNT(*) AS orders_cnt
FROM sql_db.shop_orders
GROUP BY customer_id
HAVING COUNT(*) > (
    SELECT AVG(cnt) 
    FROM (
        SELECT COUNT(*) AS cnt
        FROM sql_db.shop_orders
        GROUP BY customer_id
    ) AS avg_sub
)
ORDER BY customer_id;

-- Ячейка 21 (### Задача 6. Клиенты с количеством заказов выше среднего (баллы: 1.5))
%%sql_query_submit cell_6_2
--Проверка запроса для задачи 6. SQL-запрос (на проверку)

SELECT 
    customer_id,
    COUNT(*) AS orders_cnt
FROM sql_db.shop_orders
GROUP BY customer_id
HAVING COUNT(*) > (
    SELECT AVG(cnt) 
    FROM (
        SELECT COUNT(*) AS cnt
        FROM sql_db.shop_orders
        GROUP BY customer_id
    ) AS avg_sub
)
ORDER BY customer_id;

-- Ячейка 23 (### Задача 7. Англоговорящие страны с густонаселенными столицами (баллы: 1.5))
%%sql_query cell_7_1
-- Задача 7. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    c.name AS country_name,
    ci.name AS capital_name,
    ci.population AS capital_population
FROM sql_db.w_country c
JOIN sql_db.w_city ci ON c.capital = ci.id
WHERE EXISTS (
    SELECT 1 
    FROM sql_db.w_country_language cl 
    WHERE cl.country_code = c.code 
      AND cl.language = 'English' 
      AND cl.is_official = true
)
AND ci.population >= 1.5 * (
    SELECT AVG(city_avg.population)
    FROM sql_db.w_city city_avg
    WHERE city_avg.country_code = c.code
)
ORDER BY ci.population DESC;

-- Ячейка 24 (### Задача 7. Англоговорящие страны с густонаселенными столицами (баллы: 1.5))
%%sql_query_submit cell_7_2
--Проверка запроса для задачи 7. SQL-запрос (на проверку)

SELECT 
    c.name AS country_name,
    ci.name AS capital_name,
    ci.population AS capital_population
FROM sql_db.w_country c
JOIN sql_db.w_city ci ON c.capital = ci.id
WHERE EXISTS (
    SELECT 1 
    FROM sql_db.w_country_language cl 
    WHERE cl.country_code = c.code 
      AND cl.language = 'English' 
      AND cl.is_official = true
)
AND ci.population >= 1.5 * (
    SELECT AVG(city_avg.population)
    FROM sql_db.w_city city_avg
    WHERE city_avg.country_code = c.code
)
ORDER BY ci.population DESC;

-- Ячейка 26 (### Задача 8. Поиск дорогих товаров (баллы: 1.5))
%%sql_query cell_8_1
-- Задача 8. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    product_id,
    name,
    price
FROM (
    SELECT 
        product_id,
        name,
        price,
        AVG(price) OVER (PARTITION BY category_id) AS avg_price_in_category
    FROM sql_db.shop_products
) AS sub
WHERE price >= 1.5 * avg_price_in_category
ORDER BY product_id;

-- Ячейка 27 (### Задача 8. Поиск дорогих товаров (баллы: 1.5))
%%sql_query_submit cell_8_2
--Проверка запроса для задачи 8. SQL-запрос (на проверку)

SELECT 
    product_id,
    name,
    price
FROM (
    SELECT 
        product_id,
        name,
        price,
        AVG(price) OVER (PARTITION BY category_id) AS avg_price_in_category
    FROM sql_db.shop_products
) AS sub
WHERE price >= 1.5 * avg_price_in_category
ORDER BY product_id;
