
-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 07_indexing_optimization.sql
-- MySQL Server 8.4
-- ============================================

USE ecommerce_db;


-- ============================================
-- 1. RECORD INITIAL DATABASE STATE
-- ============================================

SET @initial_records = (
    (SELECT COUNT(*) FROM customers) +
    (SELECT COUNT(*) FROM categories) +
    (SELECT COUNT(*) FROM suppliers) +
    (SELECT COUNT(*) FROM products) +
    (SELECT COUNT(*) FROM orders) +
    (SELECT COUNT(*) FROM order_items) +
    (SELECT COUNT(*) FROM payments) +
    (SELECT COUNT(*) FROM shipments) +
    (SELECT COUNT(*) FROM reviews)
);

SELECT
    @initial_records AS initial_database_records;


-- ============================================
-- 2. INSPECT EXISTING INDEXES
-- ============================================

SHOW INDEX FROM products;

SHOW INDEX FROM orders;

SHOW INDEX FROM payments;


-- Check whether optimization indexes exist

SELECT
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    SEQ_IN_INDEX

FROM information_schema.STATISTICS

WHERE TABLE_SCHEMA = 'ecommerce_db'

AND INDEX_NAME IN (
    'idx_products_category_active_price',
    'idx_orders_status_date',
    'idx_payments_status_date'
)

ORDER BY
    TABLE_NAME,
    INDEX_NAME,
    SEQ_IN_INDEX;


-- ============================================
-- 3. BASELINE QUERY EXECUTION PLANS
-- ============================================


-- Query 1: Product catalogue filtering

SELECT 'Baseline: Product filtering' AS test_stage;

EXPLAIN FORMAT=TRADITIONAL

SELECT
    product_id,
    product_name,
    price,
    stock_quantity

FROM products

WHERE category_id = 1
AND is_active = TRUE
AND price BETWEEN 10.00 AND 100.00

ORDER BY price;


-- Query 2: Order status and date filtering

SELECT 'Baseline: Order filtering' AS test_stage;

EXPLAIN FORMAT=TRADITIONAL

SELECT
    order_id,
    customer_id,
    order_date,
    order_status

FROM orders

WHERE order_status = 'delivered'

AND order_date >= '2026-11-01'

AND order_date < '2026-12-01'

ORDER BY order_date;


-- Query 3: Completed payment analysis

SELECT 'Baseline: Payment filtering' AS test_stage;

EXPLAIN FORMAT=TRADITIONAL

SELECT
    payment_id,
    order_id,
    amount,
    payment_date

FROM payments

WHERE payment_status = 'completed'

AND payment_date >= '2026-11-01'

AND payment_date < '2026-12-01'

ORDER BY payment_date;


-- ============================================
-- 4. CREATE OPTIMIZATION INDEXES
-- ============================================


-- INDEX 1: PRODUCT CATALOGUE OPTIMIZATION
-- Category, activity status and price range

SET @index_sql = IF(

    EXISTS (
        SELECT 1
        FROM information_schema.STATISTICS

        WHERE TABLE_SCHEMA = 'ecommerce_db'
        AND TABLE_NAME = 'products'

        AND INDEX_NAME =
            'idx_products_category_active_price'
    ),

    'SELECT ''Product index already exists''
        AS index_status',

    'CREATE INDEX idx_products_category_active_price
     ON products (category_id, is_active, price)'

);

PREPARE index_statement FROM @index_sql;

EXECUTE index_statement;

DEALLOCATE PREPARE index_statement;


-- INDEX 2: ORDER STATUS AND DATE OPTIMIZATION

SET @index_sql = IF(

    EXISTS (
        SELECT 1
        FROM information_schema.STATISTICS

        WHERE TABLE_SCHEMA = 'ecommerce_db'
        AND TABLE_NAME = 'orders'

        AND INDEX_NAME =
            'idx_orders_status_date'
    ),

    'SELECT ''Order index already exists''
        AS index_status',

    'CREATE INDEX idx_orders_status_date
     ON orders (order_status, order_date)'

);

PREPARE index_statement FROM @index_sql;

EXECUTE index_statement;

DEALLOCATE PREPARE index_statement;


-- INDEX 3: PAYMENT STATUS AND DATE OPTIMIZATION

SET @index_sql = IF(

    EXISTS (
        SELECT 1
        FROM information_schema.STATISTICS

        WHERE TABLE_SCHEMA = 'ecommerce_db'
        AND TABLE_NAME = 'payments'

        AND INDEX_NAME =
            'idx_payments_status_date'
    ),

    'SELECT ''Payment index already exists''
        AS index_status',

    'CREATE INDEX idx_payments_status_date
     ON payments (payment_status, payment_date)'

);

PREPARE index_statement FROM @index_sql;

EXECUTE index_statement;

DEALLOCATE PREPARE index_statement;


-- ============================================
-- 5. UPDATE OPTIMIZER STATISTICS
-- ============================================

ANALYZE TABLE products;

ANALYZE TABLE orders;

ANALYZE TABLE payments;


-- ============================================
-- 6. VERIFY CREATED INDEXES
-- ============================================

SHOW INDEX FROM products;

SHOW INDEX FROM orders;

SHOW INDEX FROM payments;


-- ============================================
-- 7. OPTIMIZED QUERY EXECUTION PLANS
-- ============================================


-- Optimized Query 1: Product filtering

SELECT 'After indexing: Product filtering'
    AS test_stage;

EXPLAIN FORMAT=TRADITIONAL

SELECT
    product_id,
    product_name,
    price,
    stock_quantity

FROM products

WHERE category_id = 1
AND is_active = TRUE
AND price BETWEEN 10.00 AND 100.00

ORDER BY price;


-- Display actual product results

SELECT
    product_id,
    product_name,
    price,
    stock_quantity

FROM products

WHERE category_id = 1
AND is_active = TRUE
AND price BETWEEN 10.00 AND 100.00

ORDER BY price;


-- Optimized Query 2: Order filtering

SELECT 'After indexing: Order filtering'
    AS test_stage;

EXPLAIN FORMAT=TRADITIONAL

SELECT
    order_id,
    customer_id,
    order_date,
    order_status

FROM orders

WHERE order_status = 'delivered'

AND order_date >= '2026-11-01'

AND order_date < '2026-12-01'

ORDER BY order_date;


-- Display actual order results

SELECT
    order_id,
    customer_id,
    order_date,
    order_status

FROM orders

WHERE order_status = 'delivered'

AND order_date >= '2026-11-01'

AND order_date < '2026-12-01'

ORDER BY order_date;


-- Optimized Query 3: Payment filtering

SELECT 'After indexing: Payment filtering'
    AS test_stage;

EXPLAIN FORMAT=TRADITIONAL

SELECT
    payment_id,
    order_id,
    amount,
    payment_date

FROM payments

WHERE payment_status = 'completed'

AND payment_date >= '2026-11-01'

AND payment_date < '2026-12-01'

ORDER BY payment_date;


-- Display actual payment results

SELECT
    payment_id,
    order_id,
    amount,
    payment_date

FROM payments

WHERE payment_status = 'completed'

AND payment_date >= '2026-11-01'

AND payment_date < '2026-12-01'

ORDER BY payment_date;


-- ============================================
-- 8. EXPLAIN ANALYZE
-- ACTUAL QUERY EXECUTION MEASUREMENTS
-- ============================================


-- Product query execution

EXPLAIN ANALYZE

SELECT
    product_id,
    product_name,
    price,
    stock_quantity

FROM products

WHERE category_id = 1
AND is_active = TRUE
AND price BETWEEN 10.00 AND 100.00

ORDER BY price;


-- Order query execution

EXPLAIN ANALYZE

SELECT
    order_id,
    customer_id,
    order_date,
    order_status

FROM orders

WHERE order_status = 'delivered'

AND order_date >= '2026-11-01'

AND order_date < '2026-12-01'

ORDER BY order_date;


-- Payment query execution

EXPLAIN ANALYZE

SELECT
    payment_id,
    order_id,
    amount,
    payment_date

FROM payments

WHERE payment_status = 'completed'

AND payment_date >= '2026-11-01'

AND payment_date < '2026-12-01'

ORDER BY payment_date;


-- ============================================
-- 9. DISPLAY ALL DATABASE INDEXES
-- ============================================

SELECT

    TABLE_NAME,

    INDEX_NAME,

    GROUP_CONCAT(
        COLUMN_NAME
        ORDER BY SEQ_IN_INDEX
        SEPARATOR ', '
    ) AS indexed_columns,

    CASE
        WHEN NON_UNIQUE = 0
        THEN 'UNIQUE'
        ELSE 'NON-UNIQUE'
    END AS uniqueness,

    INDEX_TYPE

FROM information_schema.STATISTICS

WHERE TABLE_SCHEMA = 'ecommerce_db'

GROUP BY
    TABLE_NAME,
    INDEX_NAME,
    NON_UNIQUE,
    INDEX_TYPE

ORDER BY
    TABLE_NAME,
    INDEX_NAME;


-- ============================================
-- 10. DISPLAY NEW OPTIMIZATION INDEXES
-- ============================================

SELECT

    TABLE_NAME,

    INDEX_NAME,

    GROUP_CONCAT(
        COLUMN_NAME
        ORDER BY SEQ_IN_INDEX
        SEPARATOR ', '
    ) AS indexed_columns,

    INDEX_TYPE

FROM information_schema.STATISTICS

WHERE TABLE_SCHEMA = 'ecommerce_db'

AND INDEX_NAME IN (
    'idx_products_category_active_price',
    'idx_orders_status_date',
    'idx_payments_status_date'
)

GROUP BY
    TABLE_NAME,
    INDEX_NAME,
    INDEX_TYPE

ORDER BY TABLE_NAME;


-- ============================================
-- 11. VERIFY OPTIMIZATION INDEX COUNT
-- Expected: 3
-- ============================================

SELECT

    COUNT(DISTINCT TABLE_NAME, INDEX_NAME)
        AS optimization_indexes,

    CASE

        WHEN COUNT(DISTINCT TABLE_NAME, INDEX_NAME) = 3

        THEN 'PASS - Three optimization indexes exist'

        ELSE 'FAIL - Review index creation'

    END AS verification_status

FROM information_schema.STATISTICS

WHERE TABLE_SCHEMA = 'ecommerce_db'

AND (
    (
        TABLE_NAME = 'products'
        AND INDEX_NAME =
            'idx_products_category_active_price'
    )
    OR
    (
        TABLE_NAME = 'orders'
        AND INDEX_NAME =
            'idx_orders_status_date'
    )
    OR
    (
        TABLE_NAME = 'payments'
        AND INDEX_NAME =
            'idx_payments_status_date'
    )
);


-- ============================================
-- 12. VERIFY ALL TABLE RECORD COUNTS
-- ============================================

SELECT 'customers' AS table_name,
       COUNT(*) AS total_records
FROM customers

UNION ALL

SELECT 'categories', COUNT(*) FROM categories

UNION ALL

SELECT 'suppliers', COUNT(*) FROM suppliers

UNION ALL

SELECT 'products', COUNT(*) FROM products

UNION ALL

SELECT 'orders', COUNT(*) FROM orders

UNION ALL

SELECT 'order_items', COUNT(*) FROM order_items

UNION ALL

SELECT 'payments', COUNT(*) FROM payments

UNION ALL

SELECT 'shipments', COUNT(*) FROM shipments

UNION ALL

SELECT 'reviews', COUNT(*) FROM reviews;


-- ============================================
-- 13. VERIFY ORIGINAL DATA PRESERVATION
-- ============================================

SET @final_records = (

    (SELECT COUNT(*) FROM customers) +

    (SELECT COUNT(*) FROM categories) +

    (SELECT COUNT(*) FROM suppliers) +

    (SELECT COUNT(*) FROM products) +

    (SELECT COUNT(*) FROM orders) +

    (SELECT COUNT(*) FROM order_items) +

    (SELECT COUNT(*) FROM payments) +

    (SELECT COUNT(*) FROM shipments) +

    (SELECT COUNT(*) FROM reviews)

);

SELECT

    @initial_records AS records_before_indexing,

    @final_records AS records_after_indexing,

    CASE

        WHEN @initial_records = @final_records

        THEN 'PASS - Record count preserved'

        ELSE 'FAIL - Record count changed'

    END AS integrity_status;


-- ============================================
-- 14. VERIFY SALES REVENUE
-- Expected: 481.45 GBP
-- ============================================

SELECT

    COUNT(*) AS successful_payments,

    COALESCE(SUM(amount), 0)
        AS total_sales_revenue

FROM payments

WHERE payment_status = 'completed';


-- End of indexing and optimization script
