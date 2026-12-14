-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 03_sample_data.sql
-- MySQL Server 8.4
-- ============================================

USE ecommerce_db;


-- ============================================
-- SAFE SAMPLE DATA PROCEDURE
-- ============================================

DROP PROCEDURE IF EXISTS seed_ecommerce_data;

DELIMITER $$

CREATE PROCEDURE seed_ecommerce_data()
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;


    -- Verify required triggers

    IF (
        SELECT COUNT(*)
        FROM information_schema.TRIGGERS
        WHERE TRIGGER_SCHEMA = 'ecommerce_db'
        AND TRIGGER_NAME IN (
            'trg_order_items_before_insert',
            'trg_order_items_before_update',
            'trg_order_items_before_delete',
            'trg_payments_before_insert',
            'trg_payments_before_update',
            'trg_payments_before_delete',
            'trg_reviews_before_insert',
            'trg_reviews_before_update'
        )
    ) <> 8 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Execute 02b_triggers.sql before inserting sample data';

    END IF;


    -- Prevent duplicate sample data insertion

    IF EXISTS (SELECT 1 FROM customers)
       OR EXISTS (SELECT 1 FROM categories)
       OR EXISTS (SELECT 1 FROM suppliers)
       OR EXISTS (SELECT 1 FROM products)
       OR EXISTS (SELECT 1 FROM orders)
       OR EXISTS (SELECT 1 FROM order_items)
       OR EXISTS (SELECT 1 FROM payments)
       OR EXISTS (SELECT 1 FROM shipments)
       OR EXISTS (SELECT 1 FROM reviews) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Sample data requires empty tables. Existing data preserved';

    END IF;


    -- ========================================
    -- 1. INSERT CUSTOMERS
    -- ========================================

    INSERT INTO customers (
        customer_id,
        first_name,
        last_name,
        email,
        phone,
        address_line1,
        address_line2,
        city,
        postal_code,
        country,
        is_active,
        created_at
    )
    VALUES
    (1, 'James', 'Wilson',
     'james@example.invalid', '+44 7700 900001',
     '10 Example Road', NULL,
     'London', 'SW1A 1AA', 'United Kingdom',
     TRUE, '2026-10-01 09:00:00'),

    (2, 'Emma', 'Brown',
     'emma@example.invalid', '+44 7700 900002',
     '22 Sample Street', NULL,
     'Manchester', 'M1 1AE', 'United Kingdom',
     TRUE, '2026-10-02 10:00:00'),

    (3, 'Oliver', 'Taylor',
     'oliver@example.invalid', '+44 7700 900003',
     '15 Demo Avenue', NULL,
     'Birmingham', 'B1 1AA', 'United Kingdom',
     TRUE, '2026-10-03 11:00:00'),

    (4, 'Sophia', 'Clark',
     'sophia@example.invalid', '+44 7700 900004',
     '40 Example Lane', 'Flat 2',
     'Liverpool', 'L1 1AA', 'United Kingdom',
     TRUE, '2026-10-04 12:00:00'),

    (5, 'William', 'Lewis',
     'william@example.invalid', '+44 7700 900005',
     '12 Sample Road', NULL,
     'Leeds', 'LS1 1AA', 'United Kingdom',
     TRUE, '2026-10-05 09:00:00'),

    (6, 'Charlotte', 'Walker',
     'charlotte@example.invalid', NULL,
     '30 Demo Street', NULL,
     'Bristol', 'BS1 1AA', 'United Kingdom',
     TRUE, '2026-10-06 10:00:00'),

    (7, 'Henry', 'Hall',
     'henry@example.invalid', '+44 7700 900007',
     '18 Example Avenue', NULL,
     'Newcastle', 'NE1 1AA', 'United Kingdom',
     TRUE, '2026-10-07 11:00:00'),

    (8, 'Amelia', 'Allen',
     'amelia@example.invalid', '+44 7700 900008',
     '25 Sample Lane', NULL,
     'Sheffield', 'S1 1AA', 'United Kingdom',
     TRUE, '2026-10-08 12:00:00');


    -- ========================================
    -- 2. INSERT CATEGORIES
    -- ========================================

    INSERT INTO categories (
        category_id,
        category_name,
        description,
        created_at
    )
    VALUES
    (1, 'Electronics',
     'Electronic devices and accessories',
     '2026-10-01 09:00:00'),

    (2, 'Clothing',
     'Fashion and everyday clothing',
     '2026-10-01 09:00:00'),

    (3, 'Home and Kitchen',
     'Household and kitchen products',
     '2026-10-01 09:00:00'),

    (4, 'Sports and Fitness',
     'Fitness equipment and accessories',
     '2026-10-01 09:00:00'),

    (5, 'Books',
     'Educational and leisure reading materials',
     '2026-10-01 09:00:00');


    -- ========================================
    -- 3. INSERT SUPPLIERS
    -- ========================================

    INSERT INTO suppliers (
        supplier_id,
        supplier_name,
        contact_name,
        email,
        phone,
        city,
        country,
        created_at
    )
    VALUES
    (1, 'Demo Electronics Supplies',
     'Robert Smith', 'electronics@example.invalid',
     '+44 7700 900101',
     'London', 'United Kingdom',
     '2026-10-01 09:00:00'),

    (2, 'Sample Fashion Distribution',
     'Laura Jones', 'fashion@example.invalid',
     '+44 7700 900102',
     'Manchester', 'United Kingdom',
     '2026-10-01 09:00:00'),

    (3, 'Example Home Products',
     'David Martin', 'home@example.invalid',
     '+44 7700 900103',
     'Birmingham', 'United Kingdom',
     '2026-10-01 09:00:00'),

    (4, 'Demo Sports Equipment',
     'Sarah White', 'sports@example.invalid',
     '+44 7700 900104',
     'Leeds', 'United Kingdom',
     '2026-10-01 09:00:00'),

    (5, 'Sample Book Distribution',
     'Michael Green', 'books@example.invalid',
     '+44 7700 900105',
     'Bristol', 'United Kingdom',
     '2026-10-01 09:00:00');


    -- ========================================
    -- 4. INSERT PRODUCTS
    -- All prices are in GBP
    -- ========================================

    INSERT INTO products (
        product_id,
        category_id,
        supplier_id,
        product_name,
        sku,
        description,
        price,
        stock_quantity,
        is_active,
        created_at
    )
    VALUES
    (1, 1, 1, 'Wireless Headphones',
     'ELEC-001', 'Bluetooth wireless headphones',
     49.99, 50, TRUE, '2026-10-10 09:00:00'),

    (2, 1, 1, 'Wireless Mouse',
     'ELEC-002', 'Portable wireless computer mouse',
     19.99, 80, TRUE, '2026-10-10 09:00:00'),

    (3, 1, 1, 'Mechanical Keyboard',
     'ELEC-003', 'Mechanical computer keyboard',
     79.50, 35, TRUE, '2026-10-10 09:00:00'),

    (4, 2, 2, 'Cotton T-Shirt',
     'CLTH-001', 'Comfortable cotton T-shirt',
     25.00, 100, TRUE, '2026-10-10 09:00:00'),

    (5, 2, 2, 'Casual Cap',
     'CLTH-002', 'Adjustable everyday cap',
     14.50, 65, TRUE, '2026-10-10 09:00:00'),

    (6, 3, 3, 'Kitchen Utensil Set',
     'HOME-001', 'Multipurpose kitchen utensils',
     35.00, 40, TRUE, '2026-10-10 09:00:00'),

    (7, 3, 3, 'Electric Kettle',
     'HOME-002', 'Electric water kettle',
     59.00, 30, TRUE, '2026-10-10 09:00:00'),

    (8, 3, 3, 'Ceramic Coffee Mug',
     'HOME-003', 'Reusable ceramic coffee mug',
     12.50, 120, TRUE, '2026-10-10 09:00:00'),

    (9, 4, 4, 'Yoga Mat',
     'SPRT-001', 'Non-slip exercise mat',
     29.99, 45, TRUE, '2026-10-10 09:00:00'),

    (10, 4, 4, 'Dumbbell Set',
     'SPRT-002', 'Home fitness dumbbell set',
     45.00, 25, TRUE, '2026-10-10 09:00:00'),

    (11, 5, 5, 'Introduction to SQL',
     'BOOK-001', 'Educational database textbook',
     24.00, 60, TRUE, '2026-10-10 09:00:00'),

    (12, 5, 5, 'Advanced Database Systems',
     'BOOK-002', 'Advanced relational database textbook',
     65.00, 20, TRUE, '2026-10-10 09:00:00');


    -- ========================================
    -- 5. INSERT ORDERS
    -- Initially pending for trigger compliance
    -- ========================================

    INSERT INTO orders (
        order_id,
        customer_id,
        order_date,
        order_status,
        shipping_address_line1,
        shipping_address_line2,
        shipping_city,
        shipping_postal_code,
        shipping_country
    )
    VALUES
    (1, 1, '2026-11-01 10:00:00', 'pending',
     '10 Example Road', NULL,
     'London', 'SW1A 1AA', 'United Kingdom'),

    (2, 2, '2026-11-02 11:00:00', 'pending',
     '22 Sample Street', NULL,
     'Manchester', 'M1 1AE', 'United Kingdom'),

    (3, 3, '2026-11-03 12:00:00', 'pending',
     '15 Demo Avenue', NULL,
     'Birmingham', 'B1 1AA', 'United Kingdom'),

    (4, 4, '2026-11-04 13:00:00', 'pending',
     '40 Example Lane', 'Flat 2',
     'Liverpool', 'L1 1AA', 'United Kingdom'),

    (5, 5, '2026-11-05 14:00:00', 'pending',
     '12 Sample Road', NULL,
     'Leeds', 'LS1 1AA', 'United Kingdom'),

    (6, 1, '2026-11-06 10:00:00', 'pending',
     '10 Example Road', NULL,
     'London', 'SW1A 1AA', 'United Kingdom'),

    (7, 6, '2026-11-07 11:00:00', 'pending',
     '30 Demo Street', NULL,
     'Bristol', 'BS1 1AA', 'United Kingdom'),

    (8, 7, '2026-11-08 12:00:00', 'pending',
     '18 Example Avenue', NULL,
     'Newcastle', 'NE1 1AA', 'United Kingdom'),

    (9, 8, '2026-11-09 13:00:00', 'pending',
     '25 Sample Lane', NULL,
     'Sheffield', 'S1 1AA', 'United Kingdom'),

    (10, 2, '2026-11-10 14:00:00', 'pending',
     '22 Sample Street', NULL,
     'Manchester', 'M1 1AE', 'United Kingdom');


    -- ========================================
    -- 6. INSERT ORDER ITEMS
    -- Preserve historical purchase prices
    -- ========================================

    INSERT INTO order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
    VALUES
    (1, 1, 1, 1, 49.99),
    (2, 1, 2, 2, 19.99),

    (3, 2, 3, 1, 79.50),
    (4, 2, 4, 1, 25.00),

    (5, 3, 5, 2, 14.50),
    (6, 3, 6, 1, 35.00),

    (7, 4, 7, 1, 59.00),
    (8, 4, 8, 2, 12.50),

    (9, 5, 9, 1, 29.99),
    (10, 5, 10, 1, 45.00),

    (11, 6, 11, 1, 24.00),
    (12, 6, 2, 1, 19.99),

    (13, 7, 3, 1, 79.50),

    (14, 8, 12, 1, 65.00),
    (15, 8, 4, 1, 25.00),

    (16, 9, 6, 1, 35.00),

    (17, 10, 1, 1, 49.99),
    (18, 10, 10, 1, 45.00);


    -- ========================================
    -- 7. INSERT PAYMENTS
    -- Amounts match actual order totals
    -- ========================================

    INSERT INTO payments (
        payment_id,
        order_id,
        payment_method,
        payment_status,
        amount,
        transaction_reference,
        payment_date
    )
    VALUES
    (1, 1, 'card', 'completed',
     89.97, 'TXN-0001', '2026-11-01 10:05:00'),

    (2, 2, 'card', 'failed',
     104.50, 'TXN-0002', '2026-11-02 11:05:00'),

    (3, 2, 'paypal', 'completed',
     104.50, 'TXN-0003', '2026-11-02 11:10:00'),

    (4, 3, 'card', 'completed',
     64.00, 'TXN-0004', '2026-11-03 12:05:00'),

    (5, 4, 'bank_transfer', 'completed',
     84.00, 'TXN-0005', '2026-11-04 13:05:00'),

    (6, 5, 'card', 'pending',
     74.99, 'TXN-0006', '2026-11-05 14:05:00'),

    (7, 6, 'paypal', 'completed',
     43.99, 'TXN-0007', '2026-11-06 10:05:00'),

    (8, 7, 'card', 'failed',
     79.50, 'TXN-0008', '2026-11-07 11:05:00'),

    (9, 8, 'card', 'completed',
     90.00, 'TXN-0009', '2026-11-08 12:05:00'),

    (10, 10, 'card', 'completed',
     94.99, 'TXN-0010', '2026-11-10 14:05:00');


    -- ========================================
    -- 8. UPDATE ORDER STATUSES
    -- ========================================

    UPDATE orders
    SET order_status = 'paid'
    WHERE order_id IN (1, 2, 3, 4, 6, 8, 10);

    UPDATE orders
    SET order_status = 'shipped'
    WHERE order_id IN (1, 2, 3, 6, 8, 10);

    UPDATE orders
    SET order_status = 'delivered'
    WHERE order_id IN (1, 2, 6, 8, 10);

    UPDATE orders
    SET order_status = 'cancelled'
    WHERE order_id = 7;


    -- ========================================
    -- 9. INSERT SHIPMENTS
    -- ========================================

    INSERT INTO shipments (
        shipment_id,
        order_id,
        carrier,
        tracking_number,
        shipment_status,
        shipped_at,
        delivered_at
    )
    VALUES
    (1, 1, 'Royal Mail', 'TRACK-0001',
     'delivered',
     '2026-11-02 09:00:00',
     '2026-11-04 14:00:00'),

    (2, 2, 'DPD', 'TRACK-0002',
     'delivered',
     '2026-11-03 09:00:00',
     '2026-11-05 15:00:00'),

    (3, 3, 'DHL', 'TRACK-0003',
     'in_transit',
     '2026-11-04 10:00:00',
     NULL),

    (4, 4, 'Royal Mail', NULL,
     'pending', NULL, NULL),

    (5, 6, 'DPD', 'TRACK-0005',
     'delivered',
     '2026-11-07 09:00:00',
     '2026-11-09 12:00:00'),

    (6, 8, 'DHL', 'TRACK-0006',
     'returned',
     '2026-11-09 09:00:00',
     '2026-11-11 14:00:00'),

    (7, 10, 'Royal Mail', 'TRACK-0007',
     'delivered',
     '2026-11-11 09:00:00',
     '2026-11-13 15:00:00');


    -- ========================================
    -- 10. PROCESS SAMPLE REFUND
    -- Completed to refunded transition
    -- ========================================

    UPDATE payments
    SET payment_status = 'refunded',
        refunded_at = '2026-11-15 10:00:00'
    WHERE payment_id = 9;

    UPDATE orders
    SET order_status = 'refunded'
    WHERE order_id = 8;


    -- ========================================
    -- 11. UPDATE PRODUCT INVENTORY
    -- Deduct stock for successful active sales
    -- Refunded and cancelled orders excluded
    -- ========================================

    UPDATE products AS p
    INNER JOIN (
        SELECT
            oi.product_id,
            SUM(oi.quantity) AS sold_quantity
        FROM order_items AS oi
        INNER JOIN orders AS o
            ON oi.order_id = o.order_id
        WHERE o.order_status IN (
            'paid',
            'shipped',
            'delivered'
        )
        GROUP BY oi.product_id
    ) AS sales
        ON p.product_id = sales.product_id

    SET p.stock_quantity =
        p.stock_quantity - sales.sold_quantity;


    -- ========================================
    -- 12. INSERT VERIFIED CUSTOMER REVIEWS
    -- Only delivered purchases are eligible
    -- ========================================

    INSERT INTO reviews (
        review_id,
        customer_id,
        product_id,
        rating,
        comment,
        review_date
    )
    VALUES
    (1, 1, 1, 5,
     'Excellent sound quality and comfortable design.',
     '2026-11-05 10:00:00'),

    (2, 1, 2, 4,
     'Good performance and reasonable price.',
     '2026-11-05 11:00:00'),

    (3, 2, 3, 5,
     'Very comfortable keyboard for everyday use.',
     '2026-11-06 10:00:00'),

    (4, 2, 4, 4,
     'Good quality material and comfortable fit.',
     '2026-11-06 11:00:00'),

    (5, 1, 11, 5,
     'Useful introduction to database programming.',
     '2026-11-10 10:00:00'),

    (6, 2, 1, 4,
     'Reliable headphones with good battery life.',
     '2026-11-14 10:00:00'),

    (7, 2, 10, 5,
     'Suitable equipment for home workouts.',
     '2026-11-14 11:00:00');


    -- Save all sample data

    COMMIT;

END$$

DELIMITER ;


-- ============================================
-- EXECUTE SAMPLE DATA PROCEDURE
-- ============================================

CALL seed_ecommerce_data();

DROP PROCEDURE IF EXISTS seed_ecommerce_data;


-- ============================================
-- 13. VERIFY RECORD COUNTS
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
-- 14. DISPLAY ALL POPULATED TABLES
-- ============================================

SELECT * FROM customers;

SELECT * FROM categories;

SELECT * FROM suppliers;

SELECT * FROM products;

SELECT * FROM orders;

SELECT * FROM order_items;

SELECT * FROM payments;

SELECT * FROM shipments;

SELECT * FROM reviews;


-- ============================================
-- 15. VERIFY ORDER TOTALS
-- ============================================

SELECT
    o.order_id,
    o.order_status,
    SUM(oi.quantity * oi.unit_price) AS order_total

FROM orders AS o

INNER JOIN order_items AS oi
    ON o.order_id = oi.order_id

GROUP BY
    o.order_id,
    o.order_status

ORDER BY o.order_id;


-- ============================================
-- 16. VERIFY PAYMENT STATUS DISTRIBUTION
-- ============================================

SELECT
    payment_status,
    COUNT(*) AS total_payments,
    SUM(amount) AS total_amount

FROM payments

GROUP BY payment_status;


-- ============================================
-- 17. VERIFY ORDER STATUS DISTRIBUTION
-- ============================================

SELECT
    order_status,
    COUNT(*) AS total_orders

FROM orders

GROUP BY order_status;


-- ============================================
-- 18. VERIFY PAYMENT ACCURACY
-- Expected mismatched_payments = 0
-- ============================================

SELECT COUNT(*) AS mismatched_payments

FROM payments AS p

INNER JOIN (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS order_total
    FROM order_items
    GROUP BY order_id
) AS totals

ON p.order_id = totals.order_id

WHERE p.payment_status IN (
    'completed',
    'refunded'
)

AND p.amount <> totals.order_total;


-- ============================================
-- 19. VERIFY TOTAL RECORDS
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


-- End of sample data insertion script