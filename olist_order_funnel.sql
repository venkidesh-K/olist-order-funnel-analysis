-- Olist order funnel analysis (SQL Server)
-- Dataset: Brazilian e-commerce public dataset by Olist (Kaggle: olistbr/brazilian-ecommerce)
-- Table: orders_raw, one row per order, with a date column for each funnel stage.
-- LEN(...) > 0 means the date is filled in, so the order reached that stage.

------------------------------------------------------------
-- Query 1: how many orders reached each funnel stage
------------------------------------------------------------
SELECT 1 AS step, 'Order placed' AS stage, COUNT(*) AS orders
FROM orders_raw
UNION ALL
SELECT 2, 'Order approved', COUNT(CASE WHEN LEN(order_approved_at) > 0 THEN 1 END)
FROM orders_raw
UNION ALL
SELECT 3, 'Handed to carrier', COUNT(CASE WHEN LEN(order_delivered_carrier_date) > 0 THEN 1 END)
FROM orders_raw
UNION ALL
SELECT 4, 'Delivered to customer', COUNT(CASE WHEN LEN(order_delivered_customer_date) > 0 THEN 1 END)
FROM orders_raw
ORDER BY step;

------------------------------------------------------------
-- Query 2: conversion rate at each step
-- Step 1: save the stage counts as a temporary result called funnel.
-- Step 2: LAG looks at the previous row, so we can compare each stage
--         with the stage before it.
------------------------------------------------------------
WITH funnel AS (
    SELECT 1 AS step, 'Order placed' AS stage, COUNT(*) AS orders
    FROM orders_raw
    UNION ALL
    SELECT 2, 'Order approved', COUNT(CASE WHEN LEN(order_approved_at) > 0 THEN 1 END)
    FROM orders_raw
    UNION ALL
    SELECT 3, 'Handed to carrier', COUNT(CASE WHEN LEN(order_delivered_carrier_date) > 0 THEN 1 END)
    FROM orders_raw
    UNION ALL
    SELECT 4, 'Delivered to customer', COUNT(CASE WHEN LEN(order_delivered_customer_date) > 0 THEN 1 END)
    FROM orders_raw
)
SELECT
    step,
    stage,
    orders,
    -- conversion from the previous stage, in percent
    CAST(100.0 * orders / LAG(orders) OVER (ORDER BY step) AS DECIMAL(5,2)) AS pct_of_previous_stage,
    -- conversion from the very first stage, in percent
    CAST(100.0 * orders / FIRST_VALUE(orders) OVER (ORDER BY step) AS DECIMAL(5,2)) AS pct_of_placed
FROM funnel
ORDER BY step;
