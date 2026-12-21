-- Извлечённые SQL-запросы из отправленного ДЗ (Неделя 08 — Оконные функции. Часть 2)

-- Ячейка 5 (### Задача 1. Уникальные пользователи (баллы: 1.5))
%%sql_query cell_1_1
-- Задача 1. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

WITH ranked_orders AS (
    SELECT
        customer_id,
        ROW_NUMBER() OVER (ORDER BY customer_id) AS rn,
        RANK() OVER (ORDER BY customer_id) AS rnk
    FROM shop_orders
    WHERE order_date >= '2024-03-01'
      AND order_date < '2024-04-01'
)
SELECT
    SUM(CASE WHEN rn = rnk THEN 1 ELSE 0 END) AS cnt_unique,
    SUM(CASE WHEN rn > rnk THEN 1 ELSE 0 END) AS cnt_doubles
FROM ranked_orders;

-- Ячейка 6 (### Задача 1. Уникальные пользователи (баллы: 1.5))
%%sql_query_submit cell_1_2
--Проверка запроса для задачи 1. SQL-запрос (на проверку)

WITH ranked_orders AS (
    SELECT
        customer_id,
        ROW_NUMBER() OVER (ORDER BY customer_id) AS rn,
        RANK() OVER (ORDER BY customer_id) AS rnk
    FROM shop_orders
    WHERE order_date >= '2024-03-01'
      AND order_date < '2024-04-01'
)
SELECT
    SUM(CASE WHEN rn = rnk THEN 1 ELSE 0 END) AS cnt_unique,
    SUM(CASE WHEN rn > rnk THEN 1 ELSE 0 END) AS cnt_doubles
FROM ranked_orders;

-- Ячейка 8 (### Задача 2. Топ-10 маршрутов (баллы: 1.5))
%%sql_query cell_2_1
-- Задача 2. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

WITH route_sales AS (
    SELECT
        UPPER(f.departure_airport) || '->' || UPPER(f.arrival_airport) AS route_code,
        SUM(tf.amount) AS total_amt
    FROM fl_flights f
    JOIN fl_ticket_flights tf
        ON tf.flight_id = f.flight_id
    WHERE f.status = 'Arrived'
      AND f.actual_departure >= TIMESTAMP '2017-03-01 00:00:00'
      AND f.actual_departure <  TIMESTAMP '2017-04-01 00:00:00'
      AND f.actual_departure AT TIME ZONE 'Europe/Moscow'
          >= TIMESTAMP '2017-03-01 00:00:00'
      AND f.actual_departure AT TIME ZONE 'Europe/Moscow'
          <  TIMESTAMP '2017-04-01 00:00:00'
    GROUP BY
        UPPER(f.departure_airport) || '->' || UPPER(f.arrival_airport)
),
ranked AS (
    SELECT
        route_code,
        total_amt,
        DENSE_RANK() OVER (ORDER BY total_amt DESC) AS place_n
    FROM route_sales
)
SELECT
    route_code,
    total_amt,
    place_n
FROM ranked
WHERE place_n <= 10
ORDER BY total_amt DESC, route_code ASC;

-- Ячейка 9 (### Задача 2. Топ-10 маршрутов (баллы: 1.5))
%%sql_query_submit cell_2_2
--Проверка запроса для задачи 2. SQL-запрос (на проверку)

WITH route_sales AS (
    SELECT
        UPPER(f.departure_airport) || '->' || UPPER(f.arrival_airport) AS route_code,
        SUM(tf.amount) AS total_amt
    FROM fl_flights f
    JOIN fl_ticket_flights tf
        ON tf.flight_id = f.flight_id
    WHERE f.status = 'Arrived'
      AND f.actual_departure >= TIMESTAMP '2017-03-01 00:00:00'
      AND f.actual_departure <  TIMESTAMP '2017-04-01 00:00:00'
      AND f.actual_departure AT TIME ZONE 'Europe/Moscow'
          >= TIMESTAMP '2017-03-01 00:00:00'
      AND f.actual_departure AT TIME ZONE 'Europe/Moscow'
          <  TIMESTAMP '2017-04-01 00:00:00'
    GROUP BY
        UPPER(f.departure_airport) || '->' || UPPER(f.arrival_airport)
),
ranked AS (
    SELECT
        route_code,
        total_amt,
        DENSE_RANK() OVER (ORDER BY total_amt DESC) AS place_n
    FROM route_sales
)
SELECT
    route_code,
    total_amt,
    place_n
FROM ranked
WHERE place_n <= 10
ORDER BY total_amt DESC, route_code ASC;

-- Ячейка 11 (### Задача 3. Выборка для рассылки подарочных купонов (баллы: 2.5))
%%sql_query cell_3_1
-- Задача 3. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS cnt
    FROM shop_orders
    WHERE order_status = 'Completed'
      AND order_date >= '2024-01-15'
    GROUP BY customer_id
),
ranked AS (
    SELECT
        customer_id,
        cnt,
        DENSE_RANK() OVER (ORDER BY cnt DESC) AS rn
    FROM customer_orders
)
SELECT
    customer_id,
    cnt,
    rn
FROM ranked
WHERE rn IN (2, 3, 4)
ORDER BY rn ASC, customer_id ASC;

-- Ячейка 12 (### Задача 3. Выборка для рассылки подарочных купонов (баллы: 2.5))
%%sql_query_submit cell_3_2
--Проверка запроса для задачи 3. SQL-запрос (на проверку)

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS cnt
    FROM shop_orders
    WHERE order_status = 'Completed'
      AND order_date >= '2024-01-15'
    GROUP BY customer_id
),
ranked AS (
    SELECT
        customer_id,
        cnt,
        DENSE_RANK() OVER (ORDER BY cnt DESC) AS rn
    FROM customer_orders
)
SELECT
    customer_id,
    cnt,
    rn
FROM ranked
WHERE rn IN (2, 3, 4)
ORDER BY rn ASC, customer_id ASC;

-- Ячейка 14 (### Задача 4. Топ-100 дорогих заказов (баллы: 3))
%%sql_query cell_4_1
-- Задача 4. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

WITH ranked_orders AS (
    SELECT
        order_id,
        order_date,
        total_amount,
        ROW_NUMBER() OVER (
            ORDER BY total_amount DESC, order_date ASC, order_id ASC
        ) AS rn
    FROM shop_orders
    WHERE order_status = 'Completed'
      AND order_date >= '2023-01-01'
      AND order_date <  '2024-01-01'
),
top_100 AS (
    SELECT
        order_date
    FROM ranked_orders
    WHERE rn <= 100
)
SELECT
    DATE_TRUNC('month', order_date)::date AS month_start,
    COUNT(*) AS top_100_count
FROM top_100
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start ASC;

-- Ячейка 15 (### Задача 4. Топ-100 дорогих заказов (баллы: 3))
%%sql_query_submit cell_4_2
--Проверка запроса для задачи 4. SQL-запрос (на проверку)

WITH ranked_orders AS (
    SELECT
        order_id,
        order_date,
        total_amount,
        ROW_NUMBER() OVER (
            ORDER BY total_amount DESC, order_date ASC, order_id ASC
        ) AS rn
    FROM shop_orders
    WHERE order_status = 'Completed'
      AND order_date >= '2023-01-01'
      AND order_date <  '2024-01-01'
),
top_100 AS (
    SELECT
        order_date
    FROM ranked_orders
    WHERE rn <= 100
)
SELECT
    DATE_TRUNC('month', order_date)::date AS month_start,
    COUNT(*) AS top_100_count
FROM top_100
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start ASC;

-- Ячейка 17 (### Задача 5. Мониторинг динамики платежей (баллы: 3))
%%sql_query cell_5_1
-- Задача 5. Ячейка 1. SQL-запрос (черновик). Соединение postgres 


WITH daily_payments AS (
    SELECT
        payment_date::date AS payment_date,
        SUM(amount) AS sum_amt
    FROM shop_payments
    WHERE payment_status = 'Success'
      AND payment_date >= '2023-12-01'
      AND payment_date <  '2024-03-01'
    GROUP BY payment_date::date
),
windowed AS (
    SELECT
        payment_date,
        sum_amt,
        AVG(sum_amt) OVER (
            ORDER BY payment_date
            ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
        ) AS avg_3,
        AVG(sum_amt) OVER (
            ORDER BY payment_date
            RANGE BETWEEN INTERVAL '5 days' PRECEDING AND INTERVAL '5 days' FOLLOWING
        ) AS avg_55,
        AVG(sum_amt) OVER (
            ORDER BY payment_date
            RANGE BETWEEN INTERVAL '15 days' PRECEDING AND INTERVAL '15 days' FOLLOWING
        ) AS avg_month
    FROM daily_payments
)
SELECT
    payment_date,
    sum_amt,
    avg_3,
    avg_55,
    avg_month
FROM windowed
WHERE payment_date >= '2024-01-01'
  AND payment_date <  '2024-02-01'
ORDER BY payment_date ASC;

-- Ячейка 18 (### Задача 5. Мониторинг динамики платежей (баллы: 3))
%%sql_query_submit cell_5_2
--Проверка запроса для задачи 5. SQL-запрос (на проверку)

WITH daily_payments AS (
    SELECT
        payment_date::date AS payment_date,
        SUM(amount) AS sum_amt
    FROM shop_payments
    WHERE payment_status = 'Success'
      AND payment_date >= '2023-12-01'
      AND payment_date <  '2024-03-01'
    GROUP BY payment_date::date
),
windowed AS (
    SELECT
        payment_date,
        sum_amt,
        AVG(sum_amt) OVER (
            ORDER BY payment_date
            ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
        ) AS avg_3,
        AVG(sum_amt) OVER (
            ORDER BY payment_date
            RANGE BETWEEN INTERVAL '5 days' PRECEDING AND INTERVAL '5 days' FOLLOWING
        ) AS avg_55,
        AVG(sum_amt) OVER (
            ORDER BY payment_date
            RANGE BETWEEN INTERVAL '15 days' PRECEDING AND INTERVAL '15 days' FOLLOWING
        ) AS avg_month
    FROM daily_payments
)
SELECT
    payment_date,
    sum_amt,
    avg_3,
    avg_55,
    avg_month
FROM windowed
WHERE payment_date >= '2024-01-01'
  AND payment_date <  '2024-02-01'
ORDER BY payment_date ASC;
