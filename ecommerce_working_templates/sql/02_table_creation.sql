-- ============================================
-- B103 DATABASES & BIG DATA
-- E-Commerce Database Management System
-- File: 02_table_creation.sql
-- MySQL Server 8.4
-- ============================================

CREATE DATABASE IF NOT EXISTS ecommerce_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE ecommerce_db;


-- ============================================
-- TABLE 1: CUSTOMERS
-- ============================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(25) DEFAULT NULL,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255) DEFAULT NULL,
    city VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) DEFAULT NULL,
    country VARCHAR(100) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_customers_email
        UNIQUE (email),

    CONSTRAINT chk_customers_is_active
        CHECK (is_active IN (0, 1))

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- COMPLETE EXISTING PARTIAL CUSTOMERS TABLE
-- ============================================

SET @customer_columns = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = 'ecommerce_db'
    AND TABLE_NAME = 'customers'
);

SET @customer_base_columns = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = 'ecommerce_db'
    AND TABLE_NAME = 'customers'
    AND COLUMN_NAME IN (
        'customer_id',
        'first_name',
        'last_name',
        'email'
    )
);

SET @customer_rows = (
    SELECT COUNT(*) FROM customers
);

SET @customer_sql = CASE

    WHEN @customer_columns = 4
    AND @customer_base_columns = 4
    AND @customer_rows = 0

    THEN 'ALTER TABLE customers
        ADD COLUMN phone VARCHAR(25) DEFAULT NULL,
        ADD COLUMN address_line1 VARCHAR(255) NOT NULL,
        ADD COLUMN address_line2 VARCHAR(255) DEFAULT NULL,
        ADD COLUMN city VARCHAR(100) NOT NULL,
        ADD COLUMN postal_code VARCHAR(20) DEFAULT NULL,
        ADD COLUMN country VARCHAR(100) NOT NULL,
        ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE,
        ADD COLUMN created_at DATETIME NOT NULL
            DEFAULT CURRENT_TIMESTAMP,
        ADD CONSTRAINT chk_customers_is_active
            CHECK (is_active IN (0, 1))'

    WHEN @customer_columns = 12

    THEN 'SELECT ''Customers has 12 columns''
        AS migration_status'

    ELSE 'SELECT ''Unexpected customer structure.
        Manual review required.''
        AS migration_status'

END;

PREPARE customer_statement FROM @customer_sql;

EXECUTE customer_statement;

DEALLOCATE PREPARE customer_statement;


-- ============================================
-- TABLE 2: CATEGORIES
-- ============================================

CREATE TABLE IF NOT EXISTS categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_categories_name
        UNIQUE (category_name)

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- TABLE 3: SUPPLIERS
-- ============================================

CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100) DEFAULT NULL,
    email VARCHAR(255) DEFAULT NULL,
    phone VARCHAR(25) DEFAULT NULL,
    city VARCHAR(100) DEFAULT NULL,
    country VARCHAR(100) DEFAULT NULL,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_suppliers_email
        UNIQUE (email)

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- TABLE 4: PRODUCTS
-- ============================================

CREATE TABLE IF NOT EXISTS products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    sku VARCHAR(50) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_products_sku
        UNIQUE (sku),

    CONSTRAINT chk_products_price
        CHECK (price > 0),

    CONSTRAINT chk_products_stock
        CHECK (stock_quantity >= 0),

    CONSTRAINT chk_products_is_active
        CHECK (is_active IN (0, 1)),

    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_products_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- TABLE 5: ORDERS
-- ============================================

CREATE TABLE IF NOT EXISTS orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    order_status ENUM(
        'pending',
        'paid',
        'shipped',
        'delivered',
        'cancelled',
        'refunded'
    ) NOT NULL DEFAULT 'pending',

    shipping_address_line1 VARCHAR(255) NOT NULL,
    shipping_address_line2 VARCHAR(255) DEFAULT NULL,
    shipping_city VARCHAR(100) NOT NULL,
    shipping_postal_code VARCHAR(20) DEFAULT NULL,
    shipping_country VARCHAR(100) NOT NULL,

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- TABLE 6: ORDER ITEMS
-- ============================================

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,

    CONSTRAINT uq_order_items_product
        UNIQUE (order_id, product_id),

    CONSTRAINT chk_order_items_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_order_items_price
        CHECK (unit_price > 0),

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- TABLE 7: PAYMENTS
-- ============================================

CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,

    payment_method ENUM(
        'card',
        'bank_transfer',
        'paypal',
        'cash_on_delivery'
    ) NOT NULL,

    payment_status ENUM(
        'pending',
        'completed',
        'failed',
        'refunded'
    ) NOT NULL DEFAULT 'pending',

    amount DECIMAL(10,2) NOT NULL,
    transaction_reference VARCHAR(100) DEFAULT NULL,

    payment_date DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    refunded_at DATETIME DEFAULT NULL,

    settled_order_id INT GENERATED ALWAYS AS (
        CASE
            WHEN payment_status IN (
                'completed',
                'refunded'
            )
            THEN order_id
            ELSE NULL
        END
    ) VIRTUAL,

    CONSTRAINT uq_payments_transaction
        UNIQUE (transaction_reference),

    CONSTRAINT uq_payments_settled_order
        UNIQUE (settled_order_id),

    CONSTRAINT chk_payments_amount
        CHECK (amount > 0),

    CONSTRAINT chk_payments_refund_status
        CHECK (
            (
                payment_status = 'refunded'
                AND refunded_at IS NOT NULL
            )
            OR
            (
                payment_status <> 'refunded'
                AND refunded_at IS NULL
            )
        ),

    CONSTRAINT chk_payments_refund_date
        CHECK (
            refunded_at IS NULL
            OR refunded_at >= payment_date
        ),

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- TABLE 8: SHIPMENTS
-- ============================================

CREATE TABLE IF NOT EXISTS shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    carrier VARCHAR(100) NOT NULL,
    tracking_number VARCHAR(100) DEFAULT NULL,

    shipment_status ENUM(
        'pending',
        'in_transit',
        'delivered',
        'returned'
    ) NOT NULL DEFAULT 'pending',

    shipped_at DATETIME DEFAULT NULL,
    delivered_at DATETIME DEFAULT NULL,

    CONSTRAINT uq_shipments_order
        UNIQUE (order_id),

    CONSTRAINT uq_shipments_tracking
        UNIQUE (tracking_number),

    CONSTRAINT chk_shipments_dates
        CHECK (
            delivered_at IS NULL
            OR (
                shipped_at IS NOT NULL
                AND delivered_at >= shipped_at
            )
        ),

    CONSTRAINT chk_shipments_status
        CHECK (
            (
                shipment_status = 'pending'
                AND shipped_at IS NULL
                AND delivered_at IS NULL
            )
            OR
            (
                shipment_status = 'in_transit'
                AND shipped_at IS NOT NULL
                AND delivered_at IS NULL
            )
            OR
            (
                shipment_status = 'delivered'
                AND shipped_at IS NOT NULL
                AND delivered_at IS NOT NULL
            )
            OR
            (
                shipment_status = 'returned'
                AND shipped_at IS NOT NULL
            )
        ),

    CONSTRAINT fk_shipments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- TABLE 9: REVIEWS
-- ============================================

CREATE TABLE IF NOT EXISTS reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    rating TINYINT NOT NULL,
    comment TEXT,

    review_date DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_reviews_customer_product
        UNIQUE (customer_id, product_id),

    CONSTRAINT chk_reviews_rating
        CHECK (rating BETWEEN 1 AND 5),

    CONSTRAINT fk_reviews_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_reviews_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT

) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_unicode_ci;


-- ============================================
-- FINAL VERIFICATION
-- ============================================

SELECT DATABASE() AS current_database;

SHOW TABLES;

DESCRIBE customers;

SHOW TABLE STATUS FROM ecommerce_db;

SELECT
    TABLE_NAME,
    COUNT(*) AS total_columns
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'ecommerce_db'
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;


-- Verify all constraints

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'ecommerce_db'
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;


-- Verify foreign key relationships

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;


-- Verify generated payment column

SHOW CREATE TABLE payments;


-- Verify total number of tables

SELECT COUNT(*) AS total_tables
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND TABLE_TYPE = 'BASE TABLE';


-- End of table creation script