
-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 04_crud_operations.sql
-- MySQL Server 8.4
-- ============================================

USE ecommerce_db;


-- ============================================
-- REMOVE PREVIOUS DEMONSTRATION PROCEDURE
-- ============================================

DROP PROCEDURE IF EXISTS demonstrate_crud;


DELIMITER $$

CREATE PROCEDURE demonstrate_crud()
BEGIN

    DECLARE demo_category_id INT;
    DECLARE demo_category_name VARCHAR(100);
    DECLARE initial_count INT;
    DECLARE final_count INT;
    DECLARE affected_records INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;


    START TRANSACTION;


    -- ========================================
    -- 1. BASELINE RECORD COUNT
    -- ========================================

    SELECT COUNT(*)
    INTO initial_count
    FROM categories;

    SELECT
        'Initial database state' AS operation,
        initial_count AS total_categories;


    -- Generate a unique demonstration name

    SET demo_category_name =
        CONCAT('Demo Accessories ', UUID());


    -- ========================================
    -- 2. CREATE OPERATION
    -- Insert a new category
    -- ========================================

    INSERT INTO categories (
        category_name,
        description
    )
    VALUES (
        demo_category_name,
        'Temporary category for CRUD demonstration'
    );

    SET demo_category_id = LAST_INSERT_ID();

    SELECT
        'CREATE - Record inserted' AS operation,
        category_id,
        category_name,
        description,
        created_at
    FROM categories
    WHERE category_id = demo_category_id;


    -- ========================================
    -- 3. READ OPERATION
    -- Retrieve the newly created category
    -- ========================================

    SELECT
        'READ - Record retrieved' AS operation,
        category_id,
        category_name,
        description,
        created_at
    FROM categories
    WHERE category_id = demo_category_id;


    -- ========================================
    -- 4. UPDATE OPERATION
    -- Modify the demonstration category
    -- ========================================

    UPDATE categories
    SET category_name =
            CONCAT('Updated Accessories ', UUID()),
        description =
            'Category successfully updated during CRUD testing'
    WHERE category_id = demo_category_id;

    SET affected_records = ROW_COUNT();

    SELECT
        'UPDATE - Record modified' AS operation,
        affected_records AS affected_rows,
        category_id,
        category_name,
        description,
        created_at
    FROM categories
    WHERE category_id = demo_category_id;


    -- ========================================
    -- 5. DELETE OPERATION
    -- Remove only the demonstration record
    -- ========================================

    DELETE FROM categories
    WHERE category_id = demo_category_id;

    SET affected_records = ROW_COUNT();

    SELECT
        'DELETE - Record removed' AS operation,
        demo_category_id AS deleted_category_id,
        affected_records AS affected_rows;


    -- ========================================
    -- 6. VERIFY DELETION
    -- Expected remaining_records = 0
    -- ========================================

    SELECT
        'Deletion verification' AS operation,
        COUNT(*) AS remaining_records
    FROM categories
    WHERE category_id = demo_category_id;


    -- ========================================
    -- 7. VERIFY ORIGINAL DATA PRESERVATION
    -- ========================================

    SELECT COUNT(*)
    INTO final_count
    FROM categories;

    IF initial_count <> final_count THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'CRUD demonstration changed baseline record count';

    END IF;

    COMMIT;

    SELECT
        initial_count AS records_before_crud,
        final_count AS records_after_crud,
        'PASS - Original records preserved' AS test_status;

END$$

DELIMITER ;


-- ============================================
-- 8. EXECUTE CRUD DEMONSTRATION
-- ============================================

CALL demonstrate_crud();


-- Remove temporary demonstration procedure

DROP PROCEDURE IF EXISTS demonstrate_crud;


-- ============================================
-- 9. READ OPERATIONS ON EXISTING BUSINESS DATA
-- ============================================

-- Retrieve active customers

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    city,
    country
FROM customers
WHERE is_active = TRUE
ORDER BY customer_id;


-- Retrieve active products

SELECT
    product_id,
    product_name,
    sku,
    price,
    stock_quantity
FROM products
WHERE is_active = TRUE
ORDER BY product_id;


-- Retrieve products costing less than GBP 50

SELECT
    product_id,
    product_name,
    price,
    stock_quantity
FROM products
WHERE price < 50.00
ORDER BY price ASC;


-- Retrieve delivered orders

SELECT
    order_id,
    customer_id,
    order_date,
    order_status,
    shipping_city
FROM orders
WHERE order_status = 'delivered'
ORDER BY order_date;


-- Retrieve completed payments

SELECT
    payment_id,
    order_id,
    payment_method,
    payment_status,
    amount,
    payment_date
FROM payments
WHERE payment_status = 'completed'
ORDER BY payment_id;


-- Retrieve highly rated products

SELECT
    review_id,
    customer_id,
    product_id,
    rating,
    comment
FROM reviews
WHERE rating >= 4
ORDER BY rating DESC, review_id;


-- ============================================
-- 10. FINAL TABLE RECORD COUNTS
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
-- 11. VERIFY TOTAL DATABASE RECORDS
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


-- End of CRUD operations script
