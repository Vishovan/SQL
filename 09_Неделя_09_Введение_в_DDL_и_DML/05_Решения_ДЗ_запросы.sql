-- Извлечённые SQL-запросы из отправленного ДЗ (Неделя 09 — Введение в DDL и DML)

-- Ячейка 8 (### Задача 1. Создание таблиц (баллы: 3))
%%ddl_preview cell_1_4
-- Напиши CREATE TABLE и выполни ячейку: она покажет схему без создания таблиц.
-- Для ALTER / DROP добавь сюда же исходный CREATE TABLE.
-- Для связей добавь CREATE TABLE всех связанных таблиц.
-- Используй только DDL таблиц, без INSERT, UPDATE, SELECT и загрузки данных.

-- Ячейка 9 (### Задача 1. Создание таблиц (баллы: 3))
%%exec_sql cell_1_1
-- SQL-запрос (выполнение). Указывай правильную схему. Соединение postgres 

CREATE TABLE clients (
    id          SERIAL PRIMARY KEY,
    full_name   VARCHAR(255) NOT NULL,
    birth_date  DATE
);

CREATE TABLE credit_contracts (
    id          SERIAL PRIMARY KEY,
    client_id   INTEGER NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    amount      NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    start_date  DATE NOT NULL,
    end_date    DATE NOT NULL,
    status      VARCHAR(20) NOT NULL CHECK (status IN ('active', 'closed', 'defaulted')),
    period      daterange GENERATED ALWAYS AS (daterange(start_date, end_date, '[]')) STORED,
    CONSTRAINT chk_end_ge_start CHECK (end_date >= start_date)
);

CREATE TABLE payments (
    id            SERIAL PRIMARY KEY,
    contract_id   INTEGER NOT NULL REFERENCES credit_contracts(id) ON DELETE CASCADE,
    payment_date  DATE NOT NULL,
    amount        NUMERIC(12,2) NOT NULL CHECK (amount >= 0)
);

-- Ячейка 10 (### Задача 1. Создание таблиц (баллы: 3))
%%sql_query cell_1_2
-- Задача 1. Ячейка 2. SQL-запрос к базе данных. Соединение postgres 

SELECT * FROM clients;

-- Ячейка 11 (### Задача 1. Создание таблиц (баллы: 3))
%%sql_db_check_submit cell_1_3
-- Проверить задание 1
-- Запусти ячейку для проверки всех требований задания

-- Ячейка 14 (### Задача 2. Добавление данных в таблицы (баллы: 2))
%%sql_query cell_2_2
-- Задача 2. Ячейка 2. SQL-запрос к базе данных. Соединение postgres 

SELECT * FROM clients;

-- Ячейка 15 (### Задача 2. Добавление данных в таблицы (баллы: 2))
%%sql_db_check_submit cell_2_3
-- Проверить задание 2
-- Запусти ячейку для проверки всех требований задания

-- Ячейка 18 (### Задача 3. Обновление данных в таблицах (баллы: 1.5))
%%sql_query cell_3_2
-- Задача 3. Ячейка 2. SQL-запрос к базе данных. Соединение postgres 

SELECT id, client_id, amount, start_date, end_date, status 
FROM credit_contracts;

-- Ячейка 19 (### Задача 3. Обновление данных в таблицах (баллы: 1.5))
%%sql_db_check_submit cell_3_3
-- Проверить задание 3
-- Запусти ячейку для проверки всех требований задания

-- Ячейка 21 (### Задача 4. Подготовка данных для витрины (баллы: 2.5))
%%sql_query cell_4_1
-- Задача 4. Ячейка 1. SQL-запрос (черновик). Соединение postgres 

SELECT
    cc.id                          AS contract_id,
    cc.client_id                   AS client_id,
    cc.amount                      AS amount,
    COALESCE(SUM(p.amount), 0)     AS paid,
    cc.amount - COALESCE(SUM(p.amount), 0) AS debt
FROM d_vishovan.credit_contracts AS cc
LEFT JOIN d_vishovan.payments AS p
       ON p.contract_id = cc.id
GROUP BY cc.id, cc.client_id, cc.amount
ORDER BY cc.id;

-- Ячейка 22 (### Задача 4. Подготовка данных для витрины (баллы: 2.5))
%%sql_query_submit cell_4_2
--Проверка запроса для задачи 4. SQL-запрос (на проверку)

SELECT
    cc.id                          AS contract_id,
    cc.client_id                   AS client_id,
    cc.amount                      AS amount,
    COALESCE(SUM(p.amount), 0)     AS paid,
    cc.amount - COALESCE(SUM(p.amount), 0) AS debt
FROM d_vishovan.credit_contracts AS cc
LEFT JOIN d_vishovan.payments AS p
       ON p.contract_id = cc.id
GROUP BY cc.id, cc.client_id, cc.amount
ORDER BY cc.id;

-- Ячейка 24 (### Задача 5. Создание материализованного представления (баллы: 1))
%%exec_sql cell_5_1
-- SQL-запрос (выполнение). Указывай правильную схему. Соединение postgres 

CREATE MATERIALIZED VIEW d_vishovan.contracts_debt AS
SELECT
    cc.id                          AS contract_id,
    cc.client_id                   AS client_id,
    cc.amount                      AS amount,
    COALESCE(SUM(p.amount), 0)     AS paid,
    cc.amount - COALESCE(SUM(p.amount), 0) AS debt
FROM d_vishovan.credit_contracts AS cc
LEFT JOIN d_vishovan.payments AS p
       ON p.contract_id = cc.id
GROUP BY cc.id, cc.client_id, cc.amount;

-- Ячейка 25 (### Задача 5. Создание материализованного представления (баллы: 1))
%%sql_query cell_5_2
-- Задача 5. Ячейка 2. SQL-запрос к базе данных. Соединение postgres 


SELECT * FROM d_vishovan.contracts_debt;

-- Ячейка 26 (### Задача 5. Создание материализованного представления (баллы: 1))
%%sql_db_check_submit cell_5_3
-- Проверить задание 5
-- Запусти ячейку для проверки всех требований задания
