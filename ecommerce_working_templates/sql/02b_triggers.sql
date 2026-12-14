-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 02b_triggers.sql
-- MySQL Server 8.4
-- ============================================

USE ecommerce_db;


-- ============================================
-- REMOVE PREVIOUS VERSIONS OF PROJECT TRIGGERS
-- ============================================

DROP TRIGGER IF EXISTS trg_order_items_before_insert;
DROP TRIGGER IF EXISTS trg_order_items_before_update;
DROP TRIGGER IF EXISTS trg_order_items_before_delete;

DROP TRIGGER IF EXISTS trg_payments_before_insert;
DROP TRIGGER IF EXISTS trg_payments_before_update;
DROP TRIGGER IF EXISTS trg_payments_before_delete;

DROP TRIGGER IF EXISTS trg_reviews_before_insert;
DROP TRIGGER IF EXISTS trg_reviews_before_update;


DELIMITER $$


-- ============================================
-- TRIGGER 1: PROTECT ORDER ITEM INSERTION
-- ============================================

CREATE TRIGGER trg_order_items_before_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM orders
        WHERE order_id = NEW.order_id
        AND order_status = 'pending'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Items can only be added to pending orders';

    END IF;

    IF EXISTS (
        SELECT 1
        FROM payments
        WHERE order_id = NEW.order_id
        AND payment_status IN ('completed', 'refunded')
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot add items to a settled order';

    END IF;

END$$


-- ============================================
-- TRIGGER 2: PROTECT ORDER ITEM UPDATES
-- ============================================

CREATE TRIGGER trg_order_items_before_update
BEFORE UPDATE ON order_items
FOR EACH ROW
BEGIN

    IF NEW.order_id <> OLD.order_id THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Order items cannot be transferred between orders';

    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM orders
        WHERE order_id = OLD.order_id
        AND order_status = 'pending'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Only pending order items can be modified';

    END IF;

    IF EXISTS (
        SELECT 1
        FROM payments
        WHERE order_id = OLD.order_id
        AND payment_status IN ('completed', 'refunded')
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot modify items in a settled order';

    END IF;

END$$


-- ============================================
-- TRIGGER 3: PROTECT ORDER ITEM DELETION
-- ============================================

CREATE TRIGGER trg_order_items_before_delete
BEFORE DELETE ON order_items
FOR EACH ROW
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM orders
        WHERE order_id = OLD.order_id
        AND order_status = 'pending'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Only pending order items can be deleted';

    END IF;

    IF EXISTS (
        SELECT 1
        FROM payments
        WHERE order_id = OLD.order_id
        AND payment_status IN ('completed', 'refunded')
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete items from a settled order';

    END IF;

END$$


-- ============================================
-- TRIGGER 4: VALIDATE PAYMENT INSERTION
-- ============================================

CREATE TRIGGER trg_payments_before_insert
BEFORE INSERT ON payments
FOR EACH ROW
BEGIN

    DECLARE calculated_total DECIMAL(30,2);

    IF NEW.payment_status = 'refunded' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'A refunded payment cannot be inserted directly';

    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM orders
        WHERE order_id = NEW.order_id
        AND order_status = 'pending'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'New payment attempts require a pending order';

    END IF;

    IF NEW.payment_status = 'completed' THEN

        SELECT COALESCE(
            SUM(quantity * unit_price), 0
        )
        INTO calculated_total
        FROM order_items
        WHERE order_id = NEW.order_id;

        IF calculated_total <= 0 THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Cannot complete payment for an empty order';

        END IF;

        IF NEW.amount <> calculated_total THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Payment amount does not match the order total';

        END IF;

    END IF;

END$$


-- ============================================
-- TRIGGER 5: VALIDATE PAYMENT UPDATES
-- ============================================

CREATE TRIGGER trg_payments_before_update
BEFORE UPDATE ON payments
FOR EACH ROW
BEGIN

    DECLARE calculated_total DECIMAL(30,2);

    -- Prevent changes to payment identity

    IF NEW.payment_id <> OLD.payment_id
       OR NEW.order_id <> OLD.order_id THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Payment identity cannot be changed';

    END IF;


    -- Protect refunded payments

    IF OLD.payment_status = 'refunded' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Refunded payments cannot be modified';

    END IF;


    -- Protect completed payment history

    IF OLD.payment_status = 'completed' THEN

        IF NEW.amount <> OLD.amount
           OR NEW.payment_method <> OLD.payment_method
           OR NEW.payment_date <> OLD.payment_date
           OR NOT (
               NEW.transaction_reference
               <=> OLD.transaction_reference
           ) THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Historical payment details cannot be modified';

        END IF;

        IF NEW.payment_status <> 'refunded' THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Completed payments can only transition to refunded';

        END IF;

        IF NEW.refunded_at IS NULL THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Refunded payments require a refund timestamp';

        END IF;

    END IF;


    -- Prevent reuse of failed payment attempts

    IF OLD.payment_status = 'failed'
       AND NEW.payment_status <> 'failed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Failed payments require a new payment attempt';

    END IF;


    -- Validate pending payment transitions

    IF OLD.payment_status = 'pending'
       AND NEW.payment_status NOT IN (
           'pending',
           'completed',
           'failed'
       ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Invalid pending payment status transition';

    END IF;


    -- Validate successful payment amount

    IF NEW.payment_status = 'completed'
       AND OLD.payment_status <> 'completed' THEN

        IF NOT EXISTS (
            SELECT 1
            FROM orders
            WHERE order_id = NEW.order_id
            AND order_status = 'pending'
        ) THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Payment completion requires a pending order';

        END IF;

        SELECT COALESCE(
            SUM(quantity * unit_price), 0
        )
        INTO calculated_total
        FROM order_items
        WHERE order_id = NEW.order_id;

        IF calculated_total <= 0 THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Cannot complete payment for an empty order';

        END IF;

        IF NEW.amount <> calculated_total THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Payment amount does not match the order total';

        END IF;

    END IF;

END$$


-- ============================================
-- TRIGGER 6: PROTECT PAYMENT AUDIT HISTORY
-- ============================================

CREATE TRIGGER trg_payments_before_delete
BEFORE DELETE ON payments
FOR EACH ROW
BEGIN

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT =
        'Payment records cannot be deleted due to audit requirements';

END$$


-- ============================================
-- TRIGGER 7: VALIDATE VERIFIED PURCHASE REVIEWS
-- ============================================

CREATE TRIGGER trg_reviews_before_insert
BEFORE INSERT ON reviews
FOR EACH ROW
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM orders AS o

        INNER JOIN order_items AS oi
            ON o.order_id = oi.order_id

        WHERE o.customer_id = NEW.customer_id
        AND oi.product_id = NEW.product_id
        AND o.order_status = 'delivered'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Reviews require a verified delivered purchase';

    END IF;

END$$


-- ============================================
-- TRIGGER 8: VALIDATE REVIEW UPDATES
-- ============================================

CREATE TRIGGER trg_reviews_before_update
BEFORE UPDATE ON reviews
FOR EACH ROW
BEGIN

    IF NEW.customer_id <> OLD.customer_id
       OR NEW.product_id <> OLD.product_id THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Review customer and product cannot be changed';

    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM orders AS o

        INNER JOIN order_items AS oi
            ON o.order_id = oi.order_id

        WHERE o.customer_id = NEW.customer_id
        AND oi.product_id = NEW.product_id
        AND o.order_status = 'delivered'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Review updates require a verified delivered purchase';

    END IF;

END$$


DELIMITER ;


-- ============================================
-- FINAL TRIGGER VERIFICATION
-- ============================================

SHOW TRIGGERS FROM ecommerce_db;


SELECT
    TRIGGER_NAME,
    EVENT_OBJECT_TABLE AS table_name,
    ACTION_TIMING AS trigger_timing,
    EVENT_MANIPULATION AS trigger_event
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'ecommerce_db'
ORDER BY EVENT_OBJECT_TABLE, EVENT_MANIPULATION;


-- Verify trigger distribution

SELECT
    EVENT_OBJECT_TABLE AS table_name,
    COUNT(*) AS total_triggers
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'ecommerce_db'
GROUP BY EVENT_OBJECT_TABLE
ORDER BY EVENT_OBJECT_TABLE;


-- Verify total number of triggers

SELECT COUNT(*) AS total_triggers
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'ecommerce_db';


-- Success indicator

SELECT
    CASE
        WHEN COUNT(*) = 8
        THEN 'PASS: Eight triggers exist'
        ELSE 'REVIEW: Unexpected trigger count'
    END AS verification_status
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'ecommerce_db';


-- End of trigger creation script