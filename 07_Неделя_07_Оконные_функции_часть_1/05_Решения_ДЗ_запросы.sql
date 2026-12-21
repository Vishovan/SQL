-- Извлечённые SQL-запросы из отправленного ДЗ (Неделя 07 — Оконные функции. Часть 1 (агрегаты, PARTITION BY, ORDER BY, LAG, LEAD))

-- Ячейка 5 (### Задача 1. Вклад в суммарную выручку (баллы: 2))
%%sql_query cell_1_1
-- Задача 1. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT *
FROM sql_db.shop_orders

-- Ячейка 6 (### Задача 1. Вклад в суммарную выручку (баллы: 2))
%%sql_query_submit cell_1_2
--Проверка запроса для задачи 1. SQL-запрос (на проверку)

SELECT 
    p.name,
    ROUND(
        SUM(p.price) * 100.0 / 
        SUM(SUM(p.price)) OVER (PARTITION BY p.category_id), 
        2
    ) AS share_in_cat_revenue
FROM sql_db.shop_orderitems oi
JOIN sql_db.shop_products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.name, p.category_id
ORDER BY share_in_cat_revenue DESC;

-- Ячейка 8 (### Задача 2. Накопительный итог выручки магазина (баллы: 2))
%%sql_query cell_2_1
-- Задача 2. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    DATE_TRUNC('month', order_date)::date AS month_dt,
    SUM(total_amount) AS revenue,
    SUM(SUM(total_amount)) OVER (ORDER BY DATE_TRUNC('month', order_date)) AS cum_revenue
FROM sql_db.shop_orders
WHERE order_status = 'Completed'
  AND order_date >= '2024-01-01' 
  AND order_date < '2025-01-01'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_dt ASC;

-- Ячейка 9 (### Задача 2. Накопительный итог выручки магазина (баллы: 2))
%%sql_query_submit cell_2_2
--Проверка запроса для задачи 2. SQL-запрос (на проверку)

SELECT 
    DATE_TRUNC('month', order_date)::date AS month_dt,
    SUM(total_amount) AS revenue,
    SUM(SUM(total_amount)) OVER (ORDER BY DATE_TRUNC('month', order_date)) AS cum_revenue
FROM sql_db.shop_orders
WHERE order_status = 'Completed'
  AND order_date >= '2024-01-01' 
  AND order_date < '2025-01-01'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_dt ASC;

-- Ячейка 11 (### Задача 3. Заказы с отклонением по среднему (баллы: 2))
%%sql_query cell_3_1
-- Задача 3. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    order_id,
    customer_id,
    total_amount,
    avg_order_amount,
    (total_amount - avg_order_amount) AS diff
FROM (
    SELECT 
        order_id,
        customer_id,
        total_amount,
        AVG(total_amount) OVER (PARTITION BY customer_id) AS avg_order_amount
    FROM sql_db.shop_orders
    WHERE order_status = 'Completed'
) AS sub
WHERE ABS(total_amount - avg_order_amount) > 50000
ORDER BY avg_order_amount DESC, order_id ASC;

-- Ячейка 12 (### Задача 3. Заказы с отклонением по среднему (баллы: 2))
%%sql_query_submit cell_3_2
--Проверка запроса для задачи 3. SQL-запрос (на проверку)

SELECT 
    order_id,
    customer_id,
    total_amount,
    avg_order_amount,
    (total_amount - avg_order_amount) AS diff
FROM (
    SELECT 
        order_id,
        customer_id,
        total_amount,
        AVG(total_amount) OVER (PARTITION BY customer_id) AS avg_order_amount
    FROM sql_db.shop_orders
    WHERE order_status = 'Completed'
) AS sub
WHERE ABS(total_amount - avg_order_amount) > 50000
ORDER BY avg_order_amount DESC, order_id ASC;

-- Ячейка 14 (### Задача 4. Заказы с разницей в 1 день (баллы: 2))
%%sql_query cell_4_1
-- Задача 4. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    order_id,
    customer_id,
    order_date,
    prev_order_date,
    (order_date - prev_order_date) AS diff
FROM (
    SELECT 
        order_id,
        customer_id,
        order_date,
        LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date
    FROM sql_db.shop_orders
    WHERE order_status = 'Completed'
) AS sub
WHERE (order_date - prev_order_date) = 1
ORDER BY customer_id, order_date;

-- Ячейка 15 (### Задача 4. Заказы с разницей в 1 день (баллы: 2))
%%sql_query_submit cell_4_2
--Проверка запроса для задачи 4. SQL-запрос (на проверку)

SELECT 
    order_id,
    customer_id,
    order_date,
    prev_order_date,
    (order_date - prev_order_date) AS diff
FROM (
    SELECT 
        order_id,
        customer_id,
        order_date,
        LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date
    FROM sql_db.shop_orders
    WHERE order_status = 'Completed'
) AS sub
WHERE (order_date - prev_order_date) = 1
ORDER BY customer_id, order_date;

-- Ячейка 17 (### Задача 5. Подозрительные пользователи (баллы: 2))
%%sql_query cell_5_1
-- Задача 5. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT 
    customer_id,
    first_name,
    last_name,
    review_id,
    rating,
    avg_rating_by_customer,
    (rating - avg_rating_by_customer) AS diff_rating
FROM (
    SELECT 
        c.customer_id,
        c.first_name,
        c.last_name,
        r.review_id,
        r.rating,
        AVG(r.rating) OVER (PARTITION BY c.customer_id) AS avg_rating_by_customer
    FROM sql_db.shop_reviews r
    JOIN sql_db.shop_customers c ON r.customer_id = c.customer_id
) AS sub
WHERE ABS(rating - avg_rating_by_customer) > 1
ORDER BY ABS(rating - avg_rating_by_customer) DESC, review_id ASC;

-- Ячейка 18 (### Задача 5. Подозрительные пользователи (баллы: 2))
%%sql_query_submit cell_5_2
--Проверка запроса для задачи 5. SQL-запрос (на проверку)

SELECT 
    customer_id,
    first_name,
    last_name,
    review_id,
    rating,
    avg_rating_by_customer,
    (rating - avg_rating_by_customer) AS diff_rating
FROM (
    SELECT 
        c.customer_id,
        c.first_name,
        c.last_name,
        r.review_id,
        r.rating,
        AVG(r.rating) OVER (PARTITION BY c.customer_id) AS avg_rating_by_customer
    FROM sql_db.shop_reviews r
    JOIN sql_db.shop_customers c ON r.customer_id = c.customer_id
) AS sub
WHERE ABS(rating - avg_rating_by_customer) > 1
ORDER BY ABS(rating - avg_rating_by_customer) DESC, review_id ASC;
