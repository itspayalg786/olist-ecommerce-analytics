-- BUSINESS QUESTION 1
-- Overall E-Commerce Sales Performance
SELECT COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales_value,
    ROUND( SUM(oi.price + oi.freight_value)
        / NULLIF(COUNT(DISTINCT oi.order_id), 0),2) AS average_order_value
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

-- BUSINESS QUESTION 2
-- Monthly Sales Trend

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
        AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales,
    ROUND(SUM(oi.price + oi.freight_value)
        / NULLIF(COUNT(DISTINCT o.order_id), 0),2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

-- Find the highest revenue month
SELECT DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS sales_month,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY total_sales DESC
LIMIT 1;

-- BUSINESS QUESTION 3
-- Top 10 Product Categories by Revenue

SELECT COALESCE(
        ct.product_category_name_english,
        p.product_category_name ) AS category,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY product_revenue DESC
LIMIT 10;

-- BUSINESS QUESTION 4
-- Top 10 Sellers by Revenue

SELECT s.seller_id, s.seller_city, s.seller_state,
  COUNT(DISTINCT oi.order_id) AS total_orders,
  COUNT(*) AS total_items_sold,
     ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id,s.seller_city,s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;

-- BUSINESS QUESTION 5
-- Top 10 Customer States by Revenue

SELECt  c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2
    ) AS total_sales,
    ROUND(
        SUM(oi.price + oi.freight_value)
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_sales DESC
LIMIT 10;

-- BUSINESS QUESTION 6
-- Delivery Performance Analysis
SELECT
    COUNT(*) AS total_delivered_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date
              <= order_estimated_delivery_date
    ) AS on_time_or_early_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date
              > order_estimated_delivery_date
    ) AS late_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
           OR order_estimated_delivery_date IS NULL
    ) AS missing_delivery_dates,
    ROUND(100.0 * COUNT(*) FILTER (
            WHERE order_delivered_customer_date
                  <= order_estimated_delivery_date
        / NULLIF(
            COUNT(*) FILTER (
                WHERE order_delivered_customer_date IS NOT NULL
                  AND order_estimated_delivery_date IS NOT NULL
            ), 0
        ), 2
    ) AS on_time_delivery_percentage
FROM orders
WHERE order_status = 'delivered';

-- BUSINESS QUESTION 7
-- Average Delivery Time

SELECt ROUND( AVG(EXTRACT(EPOCH FROM (
                    order_delivered_customer_date - order_purchase_timestamp
                )
            ) / 86400
        )::NUMERIC,
        2
    ) AS avg_delivery_days,
    ROUND(MIN(EXTRACT(
                EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp
                )
            ) / 86400
        )::NUMERIC,
        2
    ) AS min_delivery_days,
    ROUND(MAX(EXTRACT(
                EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp
                )
            ) / 86400
        )::NUMERIC,
        2
    ) AS max_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date >= order_purchase_timestamp;
-- BUSINESS QUESTION 8
-- Payment Method Analysis

SELECT p.payment_type,
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT p.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_payment_value,
    ROUND(100.0 * COUNT(DISTINCT p.order_id)
        / NULLIF(
            (
                SELECT COUNT(DISTINCT p2.order_id)
                FROM payments p2
                JOIN orders o2
                    ON p2.order_id = o2.order_id
                WHERE o2.order_status = 'delivered'
            ), 0
        ),
        2
    ) AS order_percentage
FROM payments p
JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_orders DESC;

-- BUSINESS QUESTION 9
-- Customer Satisfaction Analysis

SELECT r.review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (),
        2
    ) AS review_percentage
FROM reviews r
JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY r.review_score
ORDER BY r.review_score DESC;

-- BUSINESS QUESTION 10
-- Impact of Late Delivery on Customer Satisfaction

SELECT
    CASE
        WHEN o.order_delivered_customer_date
             > o.order_estimated_delivery_date
        THEN 'Late Delivery'
        ELSE 'On-Time / Early'
    END AS delivery_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    ROUND(100.0 * COUNT(*) FILTER (
            WHERE r.review_score <= 2
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS low_rating_percentage
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- BUSINESS QUESTION 11
-- Repeat Customer Analysis

WITH customer_orders AS (
    SELECT c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (
        WHERE total_orders = 1
    ) AS one_time_customers,
    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,
    ROUND(100.0 * COUNT(*) FILTER (
            WHERE total_orders > 1
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_percentage
FROM customer_orders;

-- BUSINESS QUESTION 12
-- Sales Performance by Day of Week

SELECT EXTRACT(DOW FROM o.order_purchase_timestamp) AS day_number,
    TRIM(TO_CHAR(o.order_purchase_timestamp, 'Day')) AS day_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1, 2
ORDER BY total_orders DESC;

-- BUSINESS QUESTION 13
-- Order Status & Cancellation Analysis

SELECT order_status,
    COUNT(*) AS total_orders,
    ROUND( 100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (),
        2
    ) AS order_percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- BUSINESS QUESTION 14
-- Month-over-Month Revenue Growth

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
            AS sales_month,
        ROUND(SUM(oi.price + oi.freight_value), 2)
            AS total_sales
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
),
growth AS (
    SELECT sales_month,total_sales,
        LAG(sales_month) OVER (ORDER BY sales_month)
            AS previous_month,
        LAG(total_sales) OVER (ORDER BY sales_month)
            AS previous_month_sales
    FROM monthly_sales
)
SELECt sales_month,total_sales,previous_month_sales,
    CASE
        WHEN previous_month =
             (sales_month - INTERVAL '1 month')::DATE
        THEN ROUND(
            100.0 * (total_sales - previous_month_sales)
            / NULLIF(previous_month_sales, 0),
            2
        )
        ELSE NULL
    END AS revenue_growth_percentage
FROM growth
WHERE sales_month >= '2017-02-01'
ORDER BY sales_month;
