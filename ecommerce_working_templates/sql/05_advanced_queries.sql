
-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 05_advanced_queries.sql
-- MySQL Server 8.4
-- ============================================

USE ecommerce_db;


-- ============================================
-- QUERY 1: PRODUCT CATALOGUE WITH CATEGORY
-- AND SUPPLIER INFORMATION
-- INNER JOIN
-- ============================================

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    p.price,
    p.stock_quantity
FROM products AS p
INNER JOIN categories AS c
    ON p.category_id = c.category_id
INNER JOIN suppliers AS s
    ON p.supplier_id = s.supplier_id
ORDER BY p.product_id;


-- ============================================
-- QUERY 2: CUSTOMER ORDER HISTORY
-- INNER JOIN
-- ============================================

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    o.order_id,
    o.order_date,
    o.order_status,
    o.shipping_city
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_date;


-- ============================================
-- QUERY 3: NUMBER OF ORDERS PER CUSTOMER
-- LEFT JOIN, COUNT AND GROUP BY
-- ============================================

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers AS c
LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_orders DESC, c.customer_id;


-- ============================================
-- QUERY 4: CALCULATE INDIVIDUAL ORDER TOTALS
-- SUM AND GROUP BY
-- ============================================

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    o.order_status,
    COALESCE(SUM(oi.quantity), 0)
        AS total_quantity,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0)
        AS order_total
FROM orders AS o
INNER JOIN customers AS c
    ON o.customer_id = c.customer_id
LEFT JOIN order_items AS oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    c.first_name,
    c.last_name,
    o.order_status
ORDER BY order_total DESC;


-- ============================================
-- QUERY 5: COMPLETED SALES REVENUE
-- AGGREGATION AND FILTERING
-- ============================================

SELECT
    COUNT(DISTINCT p.order_id)
        AS successfully_paid_orders,
    COALESCE(SUM(p.amount), 0)
        AS total_sales_revenue,
    ROUND(AVG(p.amount), 2)
        AS average_payment,
    MIN(p.amount)
        AS minimum_payment,
    MAX(p.amount)
        AS maximum_payment
FROM payments AS p
WHERE p.payment_status = 'completed';


-- ============================================
-- QUERY 6: SALES REVENUE BY PRODUCT CATEGORY
-- MULTIPLE JOINS AND AGGREGATION
-- ============================================

SELECT
    c.category_id,
    c.category_name,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price)
        AS category_revenue
FROM categories AS c
INNER JOIN products AS p
    ON c.category_id = p.category_id
INNER JOIN order_items AS oi
    ON p.product_id = oi.product_id
INNER JOIN orders AS o
    ON oi.order_id = o.order_id
INNER JOIN payments AS pay
    ON o.order_id = pay.order_id
WHERE pay.payment_status = 'completed'
AND o.order_status IN (
    'paid', 'shipped', 'delivered'
)
GROUP BY
    c.category_id,
    c.category_name
ORDER BY category_revenue DESC;


-- ============================================
-- QUERY 7: BEST-SELLING PRODUCTS
-- GROUP BY, ORDER BY AND LIMIT
-- ============================================

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price)
        AS product_revenue
FROM products AS p
INNER JOIN order_items AS oi
    ON p.product_id = oi.product_id
INNER JOIN orders AS o
    ON oi.order_id = o.order_id
INNER JOIN payments AS pay
    ON o.order_id = pay.order_id
WHERE pay.payment_status = 'completed'
AND o.order_status IN (
    'paid', 'shipped', 'delivered'
)
GROUP BY
    p.product_id,
    p.product_name
ORDER BY
    units_sold DESC,
    product_revenue DESC,
    p.product_id
LIMIT 5;


-- ============================================
-- QUERY 8: REPEAT CUSTOMERS
-- GROUP BY AND HAVING
-- ============================================

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC, c.customer_id;


-- ============================================
-- QUERY 9: PRODUCTS ABOVE AVERAGE PRICE
-- SCALAR SUBQUERY
-- ============================================

SELECT
    product_id,
    product_name,
    price,
    (
        SELECT ROUND(AVG(price), 2)
        FROM products
    ) AS average_product_price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC;


-- ============================================
-- QUERY 10: INVENTORY STOCK ANALYSIS
-- CASE EXPRESSION
-- ============================================

SELECT
    product_id,
    product_name,
    stock_quantity,
    price,
    stock_quantity * price AS inventory_value,
    CASE
        WHEN stock_quantity = 0
            THEN 'Out of stock'
        WHEN stock_quantity <= 30
            THEN 'Low stock'
        WHEN stock_quantity <= 60
            THEN 'Moderate stock'
        ELSE 'High stock'
    END AS stock_status
FROM products
WHERE is_active = TRUE
ORDER BY stock_quantity ASC;


-- ============================================
-- QUERY 11: PRODUCT REVIEW ANALYSIS
-- LEFT JOIN AND AVERAGE RATING
-- ============================================

SELECT
    p.product_id,
    p.product_name,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.rating), 2) AS average_rating,
    CASE
        WHEN COUNT(r.review_id) = 0
            THEN 'Not reviewed'
        WHEN AVG(r.rating) >= 4.5
            THEN 'Excellent'
        WHEN AVG(r.rating) >= 4
            THEN 'Good'
        WHEN AVG(r.rating) >= 3
            THEN 'Average'
        ELSE 'Needs improvement'
    END AS rating_category
FROM products AS p
LEFT JOIN reviews AS r
    ON p.product_id = r.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY
    average_rating DESC,
    total_reviews DESC,
    p.product_id;


-- ============================================
-- QUERY 12: PAYMENT METHOD ANALYSIS
-- CONDITIONAL AGGREGATION
-- ============================================

SELECT
    payment_method,
    COUNT(*) AS total_attempts,

    SUM(
        CASE WHEN payment_status = 'completed'
        THEN 1 ELSE 0 END
    ) AS successful_payments,

    SUM(
        CASE WHEN payment_status = 'failed'
        THEN 1 ELSE 0 END
    ) AS failed_payments,

    SUM(
        CASE WHEN payment_status = 'pending'
        THEN 1 ELSE 0 END
    ) AS pending_payments,

    SUM(
        CASE WHEN payment_status = 'refunded'
        THEN 1 ELSE 0 END
    ) AS refunded_payments,

    SUM(
        CASE WHEN payment_status = 'completed'
        THEN amount ELSE 0 END
    ) AS successful_revenue

FROM payments
GROUP BY payment_method
ORDER BY successful_revenue DESC;


-- ============================================
-- QUERY 13: SHIPMENT AND DELIVERY PERFORMANCE
-- DATE FUNCTIONS AND JOIN
-- ============================================

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    s.carrier,
    s.shipment_status,
    s.shipped_at,
    s.delivered_at,
    CASE
        WHEN s.delivered_at IS NOT NULL
        THEN DATEDIFF(
            s.delivered_at,
            s.shipped_at
        )
        ELSE NULL
    END AS delivery_days
FROM shipments AS s
INNER JOIN orders AS o
    ON s.order_id = o.order_id
INNER JOIN customers AS c
    ON o.customer_id = c.customer_id
ORDER BY o.order_id;


-- ============================================
-- QUERY 14: CUSTOMER SPENDING RANKING
-- COMMON TABLE EXPRESSION AND WINDOW FUNCTION
-- ============================================

WITH customer_spending AS (

    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name)
            AS customer_name,

        COUNT(DISTINCT p.order_id)
            AS successful_orders,

        COALESCE(SUM(p.amount), 0)
            AS total_spending

    FROM customers AS c

    LEFT JOIN orders AS o
        ON c.customer_id = o.customer_id

    LEFT JOIN payments AS p
        ON o.order_id = p.order_id
        AND p.payment_status = 'completed'

    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name

)

SELECT
    customer_id,
    customer_name,
    successful_orders,
    total_spending,

    DENSE_RANK() OVER (
        ORDER BY total_spending DESC
    ) AS spending_rank

FROM customer_spending

ORDER BY spending_rank, customer_id;


-- ============================================
-- QUERY 15: MONTHLY SALES ANALYSIS
-- DATE_FORMAT AND AGGREGATION
-- ============================================

SELECT
    DATE_FORMAT(payment_date, '%Y-%m')
        AS sales_month,

    COUNT(DISTINCT order_id)
        AS successful_orders,

    SUM(amount)
        AS monthly_revenue,

    ROUND(AVG(amount), 2)
        AS average_payment

FROM payments

WHERE payment_status = 'completed'

GROUP BY DATE_FORMAT(payment_date, '%Y-%m')

ORDER BY sales_month;


-- ============================================
-- ADDITIONAL VERIFICATION
-- PAYMENT AND ORDER TOTAL CONSISTENCY
-- ============================================

SELECT
    p.order_id,
    p.payment_status,
    p.amount AS payment_amount,
    SUM(oi.quantity * oi.unit_price)
        AS calculated_order_total,

    CASE
        WHEN p.amount =
            SUM(oi.quantity * oi.unit_price)
        THEN 'MATCH'
        ELSE 'MISMATCH'
    END AS validation_status

FROM payments AS p

INNER JOIN order_items AS oi
    ON p.order_id = oi.order_id

WHERE p.payment_status IN (
    'completed',
    'refunded'
)

GROUP BY
    p.payment_id,
    p.order_id,
    p.payment_status,
    p.amount

ORDER BY p.order_id;


-- ============================================
-- FINAL DATABASE RECORD COUNT
-- ============================================

SELECT
    (SELECT COUNT(*) FROM customers) +
    (SELECT COUNT(*) FROM categories) +
    (SELECT COUNT(*) FROM suppliers) +
    (SELECT COUNT(*) FROM products) +
    (SELECT COUNT(*) FROM orders) +
    (SELECT COUNT(*) FROM order_items) +
    (SELECT COUNT(*) FROM payments) +
    (SELECT COUNT(*) FROM shipments) +
    (SELECT COUNT(*) FROM reviews)
    AS total_database_records;


-- End of advanced queries script
