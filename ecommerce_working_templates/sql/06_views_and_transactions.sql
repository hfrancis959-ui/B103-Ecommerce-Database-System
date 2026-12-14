
-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 06_views_and_transactions.sql
-- MySQL Server 8.4
-- ============================================

USE ecommerce_db;


-- ============================================
-- VIEW 1: COMPLETE ORDER TOTALS
-- ============================================

CREATE OR REPLACE VIEW v_order_totals AS

SELECT
    o.order_id,
    o.customer_id,

    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,

    o.order_date,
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
    o.customer_id,
    c.first_name,
    c.last_name,
    o.order_date,
    o.order_status;


-- Display order totals view

SELECT *
FROM v_order_totals
ORDER BY order_id;


-- ============================================
-- VIEW 2: PRODUCT CATALOGUE AND INVENTORY
-- ============================================

CREATE OR REPLACE VIEW v_product_catalogue AS

SELECT
    p.product_id,
    p.product_name,
    p.sku,
    c.category_name,
    s.supplier_name,
    p.price,
    p.stock_quantity,

    p.price * p.stock_quantity
        AS inventory_retail_value,

    p.is_active,

    CASE
        WHEN p.stock_quantity = 0
            THEN 'Out of stock'
        WHEN p.stock_quantity <= 30
            THEN 'Low stock'
        WHEN p.stock_quantity <= 60
            THEN 'Moderate stock'
        ELSE 'High stock'
    END AS stock_status

FROM products AS p

INNER JOIN categories AS c
    ON p.category_id = c.category_id

INNER JOIN suppliers AS s
    ON p.supplier_id = s.supplier_id;


-- Display product catalogue view

SELECT *
FROM v_product_catalogue
ORDER BY product_id;


-- ============================================
-- VIEW 3: CUSTOMER SALES SUMMARY
-- ============================================

CREATE OR REPLACE VIEW v_customer_sales AS

SELECT
    c.customer_id,

    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,

    c.email,

    COUNT(DISTINCT o.order_id)
        AS total_orders,

    COUNT(DISTINCT p.order_id)
        AS successful_orders,

    COALESCE(SUM(p.amount), 0)
        AS total_spending,

    COALESCE(ROUND(AVG(p.amount), 2), 0)
        AS average_successful_payment

FROM customers AS c

LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id

LEFT JOIN payments AS p
    ON o.order_id = p.order_id
    AND p.payment_status = 'completed'

GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email;


-- Display customer sales summary

SELECT *
FROM v_customer_sales
ORDER BY total_spending DESC;


-- ============================================
-- VERIFY CREATED VIEWS
-- ============================================

SHOW FULL TABLES
WHERE Table_type = 'VIEW';


-- Display view definitions

SHOW CREATE VIEW v_order_totals;

SHOW CREATE VIEW v_product_catalogue;

SHOW CREATE VIEW v_customer_sales;


-- ============================================
-- TRANSACTION 1: ROLLBACK DEMONSTRATION
--
-- Simulate a complete purchase:
-- 1. Create order
-- 2. Add product
-- 3. Record payment
-- 4. Reduce inventory
-- 5. Mark order as paid
-- 6. Roll back all changes
-- ============================================

DROP PROCEDURE IF EXISTS demonstrate_order_rollback;

DELIMITER $$

CREATE PROCEDURE demonstrate_order_rollback()
BEGIN

    DECLARE v_order_id INT;
    DECLARE v_customer_id INT DEFAULT 1;
    DECLARE v_product_id INT DEFAULT 1;

    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock_before INT DEFAULT NULL;
    DECLARE v_stock_after INT;
    DECLARE v_quantity INT DEFAULT 1;

    DECLARE v_payment_reference VARCHAR(100);


    -- Roll back if any SQL operation fails

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;


    START TRANSACTION;


    -- Verify customer exists and is active

    IF NOT EXISTS (
        SELECT 1
        FROM customers
        WHERE customer_id = v_customer_id
        AND is_active = TRUE
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Demonstration customer is unavailable';

    END IF;


    -- Lock product record and retrieve inventory

    SELECT
        price,
        stock_quantity

    INTO
        v_price,
        v_stock_before

    FROM products

    WHERE product_id = v_product_id
    AND is_active = TRUE

    FOR UPDATE;


    -- Check stock availability

    IF v_stock_before IS NULL
       OR v_stock_before < v_quantity THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Insufficient inventory for transaction';

    END IF;


    -- Display initial stock

    SELECT
        'Before transaction' AS transaction_stage,
        v_product_id AS product_id,
        v_stock_before AS stock_quantity;


    -- ========================================
    -- CREATE TEMPORARY ORDER
    -- ========================================

    INSERT INTO orders (
        customer_id,
        order_date,
        order_status,
        shipping_address_line1,
        shipping_address_line2,
        shipping_city,
        shipping_postal_code,
        shipping_country
    )

    SELECT
        customer_id,
        NOW(),
        'pending',
        address_line1,
        address_line2,
        city,
        postal_code,
        country

    FROM customers

    WHERE customer_id = v_customer_id;


    SET v_order_id = LAST_INSERT_ID();


    -- ========================================
    -- INSERT ORDER ITEM
    -- ========================================

    INSERT INTO order_items (
        order_id,
        product_id,
        quantity,
        unit_price
    )
    VALUES (
        v_order_id,
        v_product_id,
        v_quantity,
        v_price
    );


    -- Generate unique payment reference

    SET v_payment_reference =
        CONCAT('ROLLBACK-DEMO-', UUID());


    -- ========================================
    -- RECORD PAYMENT
    -- ========================================

    INSERT INTO payments (
        order_id,
        payment_method,
        payment_status,
        amount,
        transaction_reference,
        payment_date
    )
    VALUES (
        v_order_id,
        'card',
        'completed',
        v_price * v_quantity,
        v_payment_reference,
        NOW()
    );


    -- ========================================
    -- REDUCE PRODUCT INVENTORY
    -- ========================================

    UPDATE products

    SET stock_quantity =
        stock_quantity - v_quantity

    WHERE product_id = v_product_id;


    -- ========================================
    -- UPDATE ORDER STATUS
    -- ========================================

    UPDATE orders

    SET order_status = 'paid'

    WHERE order_id = v_order_id;


    -- Display temporary order

    SELECT
        'Before rollback' AS transaction_stage,
        v.*

    FROM v_order_totals AS v

    WHERE v.order_id = v_order_id;


    -- Display temporary payment

    SELECT
        'Temporary payment' AS transaction_stage,
        payment_id,
        order_id,
        amount,
        payment_status,
        transaction_reference

    FROM payments

    WHERE order_id = v_order_id;


    -- Display reduced inventory

    SELECT
        'Inventory before rollback'
            AS transaction_stage,

        product_id,
        product_name,
        stock_quantity

    FROM products

    WHERE product_id = v_product_id;


    -- ========================================
    -- ROLLBACK ENTIRE TRANSACTION
    -- ========================================

    ROLLBACK;


    -- Retrieve restored inventory

    SELECT stock_quantity

    INTO v_stock_after

    FROM products

    WHERE product_id = v_product_id;


    -- ========================================
    -- VERIFY ROLLBACK
    -- ========================================

    SELECT
        'After rollback' AS transaction_stage,

        v_order_id AS demonstration_order_id,

        (SELECT COUNT(*)
         FROM orders
         WHERE order_id = v_order_id)
            AS remaining_orders,

        (SELECT COUNT(*)
         FROM order_items
         WHERE order_id = v_order_id)
            AS remaining_order_items,

        (SELECT COUNT(*)
         FROM payments
         WHERE order_id = v_order_id)
            AS remaining_payments,

        v_stock_before AS original_stock,
        v_stock_after AS restored_stock;


    -- Final rollback status

    SELECT

        CASE

            WHEN v_stock_before = v_stock_after

            AND NOT EXISTS (
                SELECT 1
                FROM orders
                WHERE order_id = v_order_id
            )

            AND NOT EXISTS (
                SELECT 1
                FROM order_items
                WHERE order_id = v_order_id
            )

            AND NOT EXISTS (
                SELECT 1
                FROM payments
                WHERE order_id = v_order_id
            )

            THEN 'PASS - Transaction rolled back'

            ELSE 'FAIL - Review rollback results'

        END AS rollback_test_status;

END$$

DELIMITER ;


-- Execute rollback demonstration

CALL demonstrate_order_rollback();


-- Remove demonstration procedure

DROP PROCEDURE IF EXISTS demonstrate_order_rollback;


-- ============================================
-- TRANSACTION 2: COMMIT DEMONSTRATION
--
-- Insert and commit a temporary category.
-- Verify its persistence.
-- Remove it in a separate committed transaction.
-- ============================================

DROP PROCEDURE IF EXISTS demonstrate_commit;

DELIMITER $$

CREATE PROCEDURE demonstrate_commit()
BEGIN

    DECLARE v_category_id INT;

    DECLARE v_category_name VARCHAR(100);

    DECLARE v_initial_count INT;

    DECLARE v_final_count INT;


    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;


    -- Record initial category count

    SELECT COUNT(*)

    INTO v_initial_count

    FROM categories;


    SET v_category_name =
        CONCAT('COMMIT-DEMO-', UUID());


    -- ========================================
    -- START FIRST TRANSACTION
    -- ========================================

    START TRANSACTION;


    -- Insert demonstration category

    INSERT INTO categories (
        category_name,
        description
    )
    VALUES (
        v_category_name,
        'Temporary category for transaction testing'
    );


    SET v_category_id = LAST_INSERT_ID();


    -- Update temporary category

    UPDATE categories

    SET description =
        'Category created and updated before commit'

    WHERE category_id = v_category_id;


    -- Save transaction permanently

    COMMIT;


    -- Verify committed record

    SELECT
        'After COMMIT' AS transaction_stage,
        category_id,
        category_name,
        description,
        created_at

    FROM categories

    WHERE category_id = v_category_id;


    -- Verify record persistence

    SELECT
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM categories
                WHERE category_id = v_category_id
            )

            THEN 'PASS - Committed record exists'

            ELSE 'FAIL - Record not found'

        END AS commit_test_status;


    -- ========================================
    -- START CLEANUP TRANSACTION
    -- ========================================

    START TRANSACTION;


    -- Remove temporary category only

    DELETE FROM categories

    WHERE category_id = v_category_id;


    -- Commit cleanup

    COMMIT;


    -- Verify final category count

    SELECT COUNT(*)

    INTO v_final_count

    FROM categories;


    SELECT
        v_initial_count AS original_category_count,
        v_final_count AS final_category_count,

        CASE

            WHEN v_initial_count = v_final_count

            AND NOT EXISTS (
                SELECT 1
                FROM categories
                WHERE category_id = v_category_id
            )

            THEN 'PASS - Original records preserved'

            ELSE 'FAIL - Review cleanup'

        END AS cleanup_status;

END$$

DELIMITER ;


-- Execute commit demonstration

CALL demonstrate_commit();


-- Remove demonstration procedure

DROP PROCEDURE IF EXISTS demonstrate_commit;


-- ============================================
-- FINAL VERIFICATION
-- ============================================

-- Verify database views

SELECT
    TABLE_NAME AS view_name
FROM information_schema.VIEWS

WHERE TABLE_SCHEMA = 'ecommerce_db'

ORDER BY TABLE_NAME;


-- Verify total number of views

SELECT COUNT(*) AS total_views

FROM information_schema.VIEWS

WHERE TABLE_SCHEMA = 'ecommerce_db';


-- Verify customer records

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
-- VERIFY ORIGINAL TOTAL DATABASE RECORDS
-- Expected total = 82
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


-- ============================================
-- VERIFY SALES REVENUE REMAINS UNCHANGED
-- Expected revenue = GBP 481.45
-- ============================================

SELECT
    COUNT(*) AS successful_payments,
    COALESCE(SUM(amount), 0) AS sales_revenue

FROM payments

WHERE payment_status = 'completed';


-- End of views and transactions script
