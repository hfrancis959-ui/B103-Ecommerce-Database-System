
-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 08_database_testing.sql
-- MySQL Server 8.4
-- ============================================

USE ecommerce_db;


-- ============================================
-- 1. PREPARE TESTING ENVIRONMENT
-- ============================================

DROP PROCEDURE IF EXISTS b103_run_test;
DROP PROCEDURE IF EXISTS b103_database_testing;

DROP TEMPORARY TABLE IF EXISTS b103_test_results;

CREATE TEMPORARY TABLE b103_test_results (

    test_id INT AUTO_INCREMENT PRIMARY KEY,

    test_name VARCHAR(150) NOT NULL,

    expected_error INT NOT NULL,

    actual_error INT NOT NULL,

    affected_rows INT,

    test_status VARCHAR(10) NOT NULL,

    result_message VARCHAR(1024)

) ENGINE=InnoDB;


-- ============================================
-- 2. CREATE AUTOMATED TESTING PROCEDURE
-- ============================================

DELIMITER $$

CREATE PROCEDURE b103_run_test(

    IN p_test_name VARCHAR(150),

    IN p_sql TEXT,

    IN p_expected_error INT

)
BEGIN

    DECLARE v_actual_error INT DEFAULT 0;

    DECLARE v_affected_rows INT DEFAULT 0;

    DECLARE v_condition_count INT DEFAULT 0;

    DECLARE v_message VARCHAR(1024)
        DEFAULT 'SQL operation completed successfully';


    -- Preserve database state before each test

    SAVEPOINT individual_test;


    SET @b103_test_sql = p_sql;

    PREPARE b103_test_statement
    FROM @b103_test_sql;


    BEGIN

        DECLARE EXIT HANDLER FOR SQLEXCEPTION

        BEGIN

            GET STACKED DIAGNOSTICS
                v_condition_count = NUMBER;

            GET STACKED DIAGNOSTICS
                CONDITION v_condition_count

                v_actual_error = MYSQL_ERRNO,

                v_message = MESSAGE_TEXT;

        END;


        EXECUTE b103_test_statement;

        SET v_affected_rows = ROW_COUNT();

    END;


    DEALLOCATE PREPARE b103_test_statement;


    -- Undo all changes made during this test

    ROLLBACK TO SAVEPOINT individual_test;

    RELEASE SAVEPOINT individual_test;


    -- Record genuine execution outcome

    INSERT INTO b103_test_results (

        test_name,

        expected_error,

        actual_error,

        affected_rows,

        test_status,

        result_message

    )
    VALUES (

        p_test_name,

        p_expected_error,

        v_actual_error,

        v_affected_rows,

        CASE

            WHEN p_expected_error = 0
            AND v_actual_error = 0
            AND v_affected_rows = 1

            THEN 'PASS'

            WHEN p_expected_error <> 0
            AND p_expected_error = v_actual_error

            THEN 'PASS'

            ELSE 'FAIL'

        END,

        v_message

    );

END$$


-- ============================================
-- 3. MAIN DATABASE TESTING PROCEDURE
-- ============================================

CREATE PROCEDURE b103_database_testing()
BEGIN

    DECLARE v_initial_records INT;

    DECLARE v_final_records INT;

    DECLARE v_initial_revenue DECIMAL(30,2);

    DECLARE v_final_revenue DECIMAL(30,2);


    DECLARE EXIT HANDLER FOR SQLEXCEPTION

    BEGIN

        ROLLBACK;

        RESIGNAL;

    END;


    START TRANSACTION;


    -- ========================================
    -- BASELINE DATABASE RECORD COUNT
    -- ========================================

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

    INTO v_initial_records;


    SELECT COALESCE(SUM(amount), 0)

    INTO v_initial_revenue

    FROM payments

    WHERE payment_status = 'completed';


    -- Confirm expected sample dataset

    IF v_initial_records <> 82 THEN

        SIGNAL SQLSTATE '45000'

        SET MESSAGE_TEXT =
            'Expected 82 sample records. Verify previous scripts';

    END IF;


    -- Confirm pending order required for testing

    IF NOT EXISTS (

        SELECT 1
        FROM orders
        WHERE order_id = 5
        AND order_status = 'pending'

    ) THEN

        SIGNAL SQLSTATE '45000'

        SET MESSAGE_TEXT =
            'Expected pending sample order 5 is unavailable';

    END IF;


    IF EXISTS (

        SELECT 1
        FROM payments
        WHERE order_id = 5
        AND payment_status IN ('completed', 'refunded')

    ) THEN

        SIGNAL SQLSTATE '45000'

        SET MESSAGE_TEXT =
            'Sample order 5 must not already be settled';

    END IF;


    SELECT

        v_initial_records AS initial_database_records,

        v_initial_revenue AS initial_sales_revenue;


    -- Calculate pending order total

    SELECT SUM(quantity * unit_price)

    INTO @b103_pending_order_total

    FROM order_items

    WHERE order_id = 5;


    IF @b103_pending_order_total IS NULL

       OR @b103_pending_order_total <= 0 THEN

        SIGNAL SQLSTATE '45000'

        SET MESSAGE_TEXT =
            'Sample order 5 has no valid order total';

    END IF;


    -- ========================================
    -- TEST 1: VALID CATEGORY INSERTION
    -- Expected: Success
    -- ========================================

    CALL b103_run_test(

        'T01 - Valid category insertion',

        'INSERT INTO categories
         (category_name, description)
         VALUES (
             CONCAT(''Test-'', UUID()),
             ''Valid testing record''
         )',

        0

    );


    -- ========================================
    -- TEST 2: DUPLICATE PRIMARY KEY
    -- Expected: Error 1062
    -- ========================================

    CALL b103_run_test(

        'T02 - Duplicate primary key rejected',

        'INSERT INTO categories
         (category_id, category_name)
         VALUES (1, CONCAT(''Test-'', UUID()))',

        1062

    );


    -- ========================================
    -- TEST 3: DUPLICATE CUSTOMER EMAIL
    -- Expected: Error 1062
    -- ========================================

    CALL b103_run_test(

        'T03 - Duplicate customer email rejected',

        'INSERT INTO customers (
            first_name,
            last_name,
            email,
            address_line1,
            city,
            country
         )
         SELECT
            ''Duplicate'',
            ''Customer'',
            email,
            address_line1,
            city,
            country
         FROM customers
         WHERE customer_id = 1',

        1062

    );


    -- ========================================
    -- TEST 4: REQUIRED FIELD VALIDATION
    -- Expected: Error 1048
    -- ========================================

    CALL b103_run_test(

        'T04 - NULL category name rejected',

        'INSERT INTO categories (category_name)
         VALUES (NULL)',

        1048

    );


    -- ========================================
    -- TEST 5: INVALID FOREIGN KEY
    -- Expected: Error 1452
    -- ========================================

    CALL b103_run_test(

        'T05 - Invalid category foreign key rejected',

        'INSERT INTO products (
            category_id,
            supplier_id,
            product_name,
            sku,
            price,
            stock_quantity
         )
         VALUES (
            999999,
            1,
            ''Invalid Product'',
            CONCAT(''TEST-'', UUID()),
            25.00,
            10
         )',

        1452

    );


    -- ========================================
    -- TEST 6: NEGATIVE PRODUCT PRICE
    -- Expected: Error 3819
    -- ========================================

    CALL b103_run_test(

        'T06 - Negative product price rejected',

        'UPDATE products
         SET price = -10.00
         WHERE product_id = 1',

        3819

    );


    -- ========================================
    -- TEST 7: NEGATIVE STOCK QUANTITY
    -- Expected: Error 3819
    -- ========================================

    CALL b103_run_test(

        'T07 - Negative inventory rejected',

        'UPDATE products
         SET stock_quantity = -5
         WHERE product_id = 1',

        3819

    );


    -- ========================================
    -- TEST 8: ZERO ORDER QUANTITY
    -- Expected: Error 3819
    -- ========================================

    CALL b103_run_test(

        'T08 - Zero order quantity rejected',

        'INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
         )
         VALUES (5, 1, 0, 49.99)',

        3819

    );


    -- ========================================
    -- TEST 9: DUPLICATE ORDER PRODUCT
    -- Expected: Error 1062
    -- ========================================

    CALL b103_run_test(

        'T09 - Duplicate order product rejected',

        'INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
         )
         VALUES (5, 9, 1, 29.99)',

        1062

    );


    -- ========================================
    -- TEST 10: HISTORICAL ORDER INSERTION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T10 - Historical order insertion blocked',

        'INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
         )
         VALUES (1, 3, 1, 79.50)',

        1644

    );


    -- ========================================
    -- TEST 11: HISTORICAL ORDER UPDATE
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T11 - Historical order update blocked',

        'UPDATE order_items
         SET quantity = 2
         WHERE order_item_id = 1',

        1644

    );


    -- ========================================
    -- TEST 12: HISTORICAL ORDER DELETION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T12 - Historical order deletion blocked',

        'DELETE FROM order_items
         WHERE order_item_id = 1',

        1644

    );


    -- ========================================
    -- TEST 13: INCORRECT PAYMENT AMOUNT
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T13 - Incorrect payment amount rejected',

        'INSERT INTO payments (
            order_id,
            payment_method,
            payment_status,
            amount
         )
         VALUES (
            5,
            ''card'',
            ''completed'',
            1.00
         )',

        1644

    );


    -- ========================================
    -- TEST 14: DIRECT REFUND INSERTION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T14 - Direct refund insertion rejected',

        'INSERT INTO payments (
            order_id,
            payment_method,
            payment_status,
            amount,
            refunded_at
         )
         VALUES (
            5,
            ''card'',
            ''refunded'',
            74.99,
            CURRENT_TIMESTAMP
         )',

        1644

    );


    -- ========================================
    -- TEST 15: PAYMENT HISTORY MODIFICATION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T15 - Completed payment modification blocked',

        'UPDATE payments
         SET amount = 1.00
         WHERE payment_id = 1',

        1644

    );


    -- ========================================
    -- TEST 16: PAYMENT RECORD DELETION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T16 - Payment audit deletion blocked',

        'DELETE FROM payments
         WHERE payment_id = 1',

        1644

    );


    -- ========================================
    -- TEST 17: INVALID PAYMENT TRANSITION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T17 - Failed payment reuse blocked',

        'UPDATE payments
         SET payment_status = ''completed''
         WHERE payment_id = 2',

        1644

    );


    -- ========================================
    -- TEST 18: DUPLICATE ORDER SHIPMENT
    -- Expected: Error 1062
    -- ========================================

    CALL b103_run_test(

        'T18 - Duplicate shipment rejected',

        'INSERT INTO shipments (
            order_id,
            carrier,
            shipment_status
         )
         VALUES (
            1,
            ''Test Carrier'',
            ''pending''
         )',

        1062

    );


    -- ========================================
    -- TEST 19: INVALID SHIPMENT TIMESTAMPS
    -- Expected: Error 3819
    -- ========================================

    CALL b103_run_test(

        'T19 - Invalid shipment dates rejected',

        'UPDATE shipments
         SET delivered_at =
             shipped_at - INTERVAL 1 DAY
         WHERE shipment_id = 1',

        3819

    );


    -- ========================================
    -- TEST 20: VALID REVIEW UPDATE
    -- Expected: Success
    -- ========================================

    CALL b103_run_test(

        'T20 - Valid verified review update',

        'UPDATE reviews
         SET rating =
             CASE
                WHEN rating = 5 THEN 4
                ELSE 5
             END
         WHERE review_id = 1',

        0

    );


    -- ========================================
    -- TEST 21: INVALID REVIEW RATING
    -- Expected: Error 3819
    -- ========================================

    CALL b103_run_test(

        'T21 - Rating above five rejected',

        'UPDATE reviews
         SET rating = 6
         WHERE review_id = 1',

        3819

    );


    -- ========================================
    -- TEST 22: UNVERIFIED PRODUCT REVIEW
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T22 - Unverified purchase review rejected',

        'INSERT INTO reviews (
            customer_id,
            product_id,
            rating,
            comment
         )
         VALUES (
            8,
            1,
            5,
            ''Unverified testing review''
         )',

        1644

    );


    -- ========================================
    -- TEST 23: DUPLICATE CUSTOMER REVIEW
    -- Expected: Error 1062
    -- ========================================

    CALL b103_run_test(

        'T23 - Duplicate product review rejected',

        'INSERT INTO reviews (
            customer_id,
            product_id,
            rating,
            comment
         )
         VALUES (
            1,
            1,
            4,
            ''Duplicate testing review''
         )',

        1062

    );


    -- ========================================
    -- TEST 24: REVIEW IDENTITY MODIFICATION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T24 - Review customer reassignment blocked',

        'UPDATE reviews
         SET customer_id = 8
         WHERE review_id = 1',

        1644

    );


    -- ========================================
    -- TEST 25: VALID PAYMENT INSERTION
    -- Expected: Success
    -- ========================================

    CALL b103_run_test(

        'T25 - Correct payment amount accepted',

        'INSERT INTO payments (
            order_id,
            payment_method,
            payment_status,
            amount,
            transaction_reference
         )
         VALUES (
            5,
            ''card'',
            ''completed'',
            @b103_pending_order_total,
            CONCAT(''TEST-'', UUID())
         )',

        0

    );


    -- ========================================
    -- TEMPORARY PAYMENT FOR ADDITIONAL TESTS
    -- Rolled back at end of main transaction
    -- ========================================

    INSERT INTO payments (

        order_id,

        payment_method,

        payment_status,

        amount,

        transaction_reference

    )

    VALUES (

        5,

        'card',

        'completed',

        @b103_pending_order_total,

        CONCAT('TEST-SETTLED-', UUID())

    );


    SET @b103_test_payment_id = LAST_INSERT_ID();


    -- ========================================
    -- TEST 26: DUPLICATE COMPLETED PAYMENT
    -- Expected: Error 1062
    -- ========================================

    CALL b103_run_test(

        'T26 - Duplicate settled payment rejected',

        'INSERT INTO payments (
            order_id,
            payment_method,
            payment_status,
            amount,
            transaction_reference
         )
         VALUES (
            5,
            ''paypal'',
            ''completed'',
            @b103_pending_order_total,
            CONCAT(''TEST-'', UUID())
         )',

        1062

    );


    -- ========================================
    -- TEST 27: SETTLED ORDER ITEM PROTECTION
    -- Expected: Trigger Error 1644
    -- ========================================

    CALL b103_run_test(

        'T27 - Settled order modification blocked',

        'INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
         )
         VALUES (5, 1, 1, 49.99)',

        1644

    );


    -- ========================================
    -- TEST 28: VALID REFUND TRANSITION
    -- Expected: Success
    -- ========================================

    CALL b103_run_test(

        'T28 - Valid completed-to-refunded transition',

        'UPDATE payments
         SET payment_status = ''refunded'',
             refunded_at =
                 payment_date + INTERVAL 1 DAY
         WHERE payment_id = @b103_test_payment_id',

        0

    );


    -- ========================================
    -- 4. DISPLAY COMPLETE TEST RESULTS
    -- ========================================

    SELECT

        test_id,

        test_name,

        expected_error,

        actual_error,

        test_status,

        result_message

    FROM b103_test_results

    ORDER BY test_id;


    -- Display successful tests

    SELECT

        test_id,

        test_name,

        test_status

    FROM b103_test_results

    WHERE test_status = 'PASS'

    ORDER BY test_id;


    -- Display failed tests

    SELECT

        test_id,

        test_name,

        expected_error,

        actual_error,

        result_message

    FROM b103_test_results

    WHERE test_status = 'FAIL'

    ORDER BY test_id;


    -- ========================================
    -- 5. TEST SUMMARY
    -- ========================================

    SELECT

        COUNT(*) AS total_tests,

        SUM(test_status = 'PASS')
            AS passed_tests,

        SUM(test_status = 'FAIL')
            AS failed_tests,

        ROUND(

            100.0 *
            SUM(test_status = 'PASS')
            / NULLIF(COUNT(*), 0),

            2

        ) AS success_percentage,

        CASE

            WHEN COUNT(*) = 28
            AND SUM(test_status = 'PASS') = 28

            THEN 'PASS - All planned tests passed'

            ELSE 'REVIEW - Inspect failed tests'

        END AS overall_test_status

    FROM b103_test_results;


    -- ========================================
    -- 6. ROLLBACK ALL TEMPORARY TEST DATA
    -- ========================================

    ROLLBACK;


    -- ========================================
    -- 7. VERIFY FINAL DATABASE RECORDS
    -- ========================================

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

    INTO v_final_records;


    SELECT COALESCE(SUM(amount), 0)

    INTO v_final_revenue

    FROM payments

    WHERE payment_status = 'completed';


    SELECT

        v_initial_records AS records_before_testing,

        v_final_records AS records_after_testing,

        v_initial_revenue AS revenue_before_testing,

        v_final_revenue AS revenue_after_testing,

        CASE

            WHEN v_initial_records = v_final_records

            AND v_initial_revenue = v_final_revenue

            THEN 'PASS - Baseline totals preserved'

            ELSE 'FAIL - Review database integrity'

        END AS data_integrity_status;

END$$

DELIMITER ;


-- ============================================
-- 8. EXECUTE COMPLETE TESTING PROCEDURE
-- ============================================

CALL b103_database_testing();


-- ============================================
-- 9. REMOVE TEMPORARY TESTING PROCEDURES
-- ============================================

DROP PROCEDURE IF EXISTS b103_database_testing;

DROP PROCEDURE IF EXISTS b103_run_test;

DROP TEMPORARY TABLE IF EXISTS b103_test_results;


-- ============================================
-- 10. FINAL READ-ONLY INTEGRITY CHECKS
-- ============================================


-- Check invalid product prices

SELECT

    COUNT(*) AS invalid_product_prices

FROM products

WHERE price <= 0;


-- Check invalid inventory

SELECT

    COUNT(*) AS negative_stock_records

FROM products

WHERE stock_quantity < 0;


-- Check invalid order quantities

SELECT

    COUNT(*) AS invalid_order_quantities

FROM order_items

WHERE quantity <= 0;


-- Check invalid review ratings

SELECT

    COUNT(*) AS invalid_review_ratings

FROM reviews

WHERE rating NOT BETWEEN 1 AND 5;


-- Check duplicate settled payments

SELECT COUNT(*) AS duplicate_settled_orders

FROM (

    SELECT order_id

    FROM payments

    WHERE payment_status IN (
        'completed',
        'refunded'
    )

    GROUP BY order_id

    HAVING COUNT(*) > 1

) AS duplicate_payments;


-- Check payment amount consistency

SELECT COUNT(*) AS mismatched_payments

FROM payments AS p

LEFT JOIN (

    SELECT

        order_id,

        SUM(quantity * unit_price)
            AS calculated_total

    FROM order_items

    GROUP BY order_id

) AS totals

ON p.order_id = totals.order_id

WHERE p.payment_status IN (
    'completed',
    'refunded'
)

AND p.amount <> COALESCE(totals.calculated_total, 0);


-- Check invalid shipment dates

SELECT

    COUNT(*) AS invalid_shipment_dates

FROM shipments

WHERE delivered_at IS NOT NULL

AND (
    shipped_at IS NULL
    OR delivered_at < shipped_at
);


-- Check unverified reviews

SELECT COUNT(*) AS unverified_reviews

FROM reviews AS r

WHERE NOT EXISTS (

    SELECT 1

    FROM orders AS o

    INNER JOIN order_items AS oi

        ON o.order_id = oi.order_id

    WHERE o.customer_id = r.customer_id

    AND oi.product_id = r.product_id

    AND o.order_status = 'delivered'

);


-- ============================================
-- 11. FINAL RECORD COUNT BY TABLE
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
-- 12. FINAL DATABASE COMPONENT VERIFICATION
-- ============================================

SELECT

    (
        SELECT COUNT(*)

        FROM information_schema.TABLES

        WHERE TABLE_SCHEMA = 'ecommerce_db'

        AND TABLE_TYPE = 'BASE TABLE'

    ) AS total_tables,

    (
        SELECT COUNT(*)

        FROM information_schema.VIEWS

        WHERE TABLE_SCHEMA = 'ecommerce_db'

    ) AS total_views,

    (
        SELECT COUNT(*)

        FROM information_schema.TRIGGERS

        WHERE TRIGGER_SCHEMA = 'ecommerce_db'

    ) AS total_triggers,

    (
        SELECT COUNT(
            DISTINCT TABLE_NAME, INDEX_NAME
        )

        FROM information_schema.STATISTICS

        WHERE TABLE_SCHEMA = 'ecommerce_db'

        AND INDEX_NAME IN (

            'idx_products_category_active_price',

            'idx_orders_status_date',

            'idx_payments_status_date'

        )

    ) AS optimization_indexes;


-- ============================================
-- 13. FINAL SUCCESSFUL SALES REVENUE
-- ============================================

SELECT

    COUNT(*) AS successful_payments,

    COALESCE(SUM(amount), 0)
        AS total_sales_revenue

FROM payments

WHERE payment_status = 'completed';


-- End of database testing script
Procedures