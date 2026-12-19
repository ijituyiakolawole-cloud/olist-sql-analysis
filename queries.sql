-- Olist Brazilian E-Commerce: SQL analysis
-- Database: SQLite (Letos). Source tables are the Olist CSV files imported as-is.
-- Note: the CSV import stored every column as text, so numeric columns are converted with CAST,
-- and missing dates arrive as empty text (''), not NULL.

-- Q1. How many orders are in each status?
SELECT order_status, COUNT(*) AS number_of_orders
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY number_of_orders DESC;

-- Q2. Payment methods: number of payments, total and average value (zero-value payments removed)
SELECT payment_type,
       COUNT(*) AS number_of_payments,
       SUM(CAST(payment_value AS REAL)) AS total_value,
       ROUND(AVG(CAST(payment_value AS REAL)), 2) AS avg_value
FROM olist_order_payments_dataset
WHERE CAST(payment_value AS REAL) > 0
GROUP BY payment_type
ORDER BY total_value DESC;

-- Q3. Which customer states place the most orders? (JOIN)
SELECT c.customer_state, COUNT(*) AS number_of_orders
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY number_of_orders DESC
LIMIT 10;

-- Q4. Top 10 product categories by item revenue (3-table JOIN, English category names)
SELECT t.product_category_name_english AS category,
       COUNT(*) AS items_sold,
       ROUND(SUM(CAST(i.price AS REAL)), 2) AS revenue
FROM olist_order_items_dataset i
JOIN olist_products_dataset p ON p.product_id = i.product_id
JOIN product_category_name_translation t ON t.product_category_name = p.product_category_name
GROUP BY t.product_category_name_english
ORDER BY revenue DESC
LIMIT 10;

-- Q5. Does late delivery hurt review scores? (CASE + JOIN)
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'Late' ELSE 'On time' END AS delivery,
       COUNT(*) AS orders,
       ROUND(AVG(CAST(r.review_score AS REAL)), 2) AS avg_review_score
FROM olist_orders_dataset o
JOIN olist_order_reviews_dataset r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date <> ''
GROUP BY delivery;

-- Q6. Orders per month with month-over-month growth (CTE + LAG window function)
WITH monthly AS (
    SELECT substr(order_purchase_timestamp, 1, 7) AS month, COUNT(*) AS orders
    FROM olist_orders_dataset
    WHERE substr(order_purchase_timestamp, 1, 7) BETWEEN '2017-01' AND '2018-08'
    GROUP BY month
)
SELECT month, orders,
       ROUND(100.0 * (orders - LAG(orders) OVER (ORDER BY month))
             / LAG(orders) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly
ORDER BY month;

-- Q7. Top 10 sellers by item revenue
SELECT s.seller_id, s.seller_state,
       COUNT(DISTINCT i.order_id) AS orders,
       ROUND(SUM(CAST(i.price AS REAL)), 2) AS revenue
FROM olist_order_items_dataset i
JOIN olist_sellers_dataset s ON s.seller_id = i.seller_id
GROUP BY s.seller_id, s.seller_state
ORDER BY revenue DESC
LIMIT 10;
