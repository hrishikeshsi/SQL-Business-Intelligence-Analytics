-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- E-Commerce Database Schema
-- ============================================================

-- ============================================================
-- 1. CUSTOMERS TABLE
-- Stores customer profile and contact information
-- ============================================================
CREATE TABLE customers (
    customer_id         INT PRIMARY KEY AUTO_INCREMENT,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    email               VARCHAR(100) UNIQUE NOT NULL,
    phone               VARCHAR(20),
    password_hash       VARCHAR(255) NOT NULL,
    date_of_birth       DATE,
    gender              ENUM('M', 'F', 'Other'),
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active           BOOLEAN DEFAULT TRUE,
    
    INDEX idx_email (email),
    INDEX idx_created_at (created_at)
);

-- ============================================================
-- 2. CUSTOMER ADDRESSES TABLE
-- Supports multiple addresses per customer (billing/shipping)
-- ============================================================
CREATE TABLE customer_addresses (
    address_id          INT PRIMARY KEY AUTO_INCREMENT,
    customer_id         INT NOT NULL,
    address_type        ENUM('billing', 'shipping') NOT NULL,
    address_line1       VARCHAR(255) NOT NULL,
    address_line2       VARCHAR(255),
    city                VARCHAR(100) NOT NULL,
    state               VARCHAR(100),
    postal_code         VARCHAR(20) NOT NULL,
    country             VARCHAR(100) NOT NULL,
    is_default          BOOLEAN DEFAULT FALSE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
    INDEX idx_customer_address (customer_id, address_type)
);

-- ============================================================
-- 3. PRODUCT CATEGORIES TABLE
-- Hierarchical category structure (supports subcategories)
-- ============================================================
CREATE TABLE product_categories (
    category_id         INT PRIMARY KEY AUTO_INCREMENT,
    category_name       VARCHAR(100) NOT NULL,
    parent_category_id  INT,
    description         TEXT,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (parent_category_id) REFERENCES product_categories(category_id) ON DELETE SET NULL,
    INDEX idx_parent_category (parent_category_id)
);

-- ============================================================
-- 4. BRANDS TABLE
-- Product brand information
-- ============================================================
CREATE TABLE brands (
    brand_id            INT PRIMARY KEY AUTO_INCREMENT,
    brand_name          VARCHAR(100) NOT NULL UNIQUE,
    logo_url            VARCHAR(500),
    description         TEXT,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- 5. PRODUCTS TABLE
-- Core product catalog
-- ============================================================
CREATE TABLE products (
    product_id          INT PRIMARY KEY AUTO_INCREMENT,
    sku                 VARCHAR(50) UNIQUE NOT NULL,
    product_name        VARCHAR(255) NOT NULL,
    description         TEXT,
    category_id         INT,
    brand_id            INT,
    base_price          DECIMAL(10, 2) NOT NULL,
    cost_price          DECIMAL(10, 2),
    weight              DECIMAL(8, 2),
    dimensions          VARCHAR(50),
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (category_id) REFERENCES product_categories(category_id) ON DELETE SET NULL,
    FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE SET NULL,
    INDEX idx_sku (sku),
    INDEX idx_category (category_id),
    INDEX idx_brand (brand_id),
    INDEX idx_active_products (is_active, created_at)
);

-- ============================================================
-- 6. PRODUCT INVENTORY TABLE
-- Stock levels and warehouse tracking
-- ============================================================
CREATE TABLE product_inventory (
    inventory_id        INT PRIMARY KEY AUTO_INCREMENT,
    product_id          INT NOT NULL,
    warehouse_location  VARCHAR(100),
    quantity_in_stock   INT NOT NULL DEFAULT 0,
    quantity_reserved   INT NOT NULL DEFAULT 0,
    reorder_level       INT DEFAULT 10,
    reorder_quantity    INT DEFAULT 50,
    last_restocked_at   TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    INDEX idx_product_inventory (product_id),
    INDEX idx_low_stock (quantity_in_stock, reorder_level)
);

-- ============================================================
-- 7. ORDERS TABLE
-- Customer order header information
-- ============================================================
CREATE TABLE orders (
    order_id            INT PRIMARY KEY AUTO_INCREMENT,
    customer_id         INT NOT NULL,
    order_number        VARCHAR(50) UNIQUE NOT NULL,
    order_date          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    order_status        ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded') DEFAULT 'pending',
    shipping_address_id INT,
    billing_address_id  INT,
    subtotal            DECIMAL(12, 2) NOT NULL,
    shipping_cost       DECIMAL(10, 2) DEFAULT 0.00,
    tax_amount          DECIMAL(10, 2) DEFAULT 0.00,
    discount_amount     DECIMAL(10, 2) DEFAULT 0.00,
    total_amount        DECIMAL(12, 2) NOT NULL,
    currency            VARCHAR(3) DEFAULT 'USD',
    notes               TEXT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT,
    FOREIGN KEY (shipping_address_id) REFERENCES customer_addresses(address_id) ON DELETE SET NULL,
    FOREIGN KEY (billing_address_id) REFERENCES customer_addresses(address_id) ON DELETE SET NULL,
    INDEX idx_customer_orders (customer_id, order_date),
    INDEX idx_order_status (order_status),
    INDEX idx_order_date (order_date)
);

-- ============================================================
-- 8. ORDER ITEMS TABLE
-- Individual line items within each order
-- ============================================================
CREATE TABLE order_items (
    order_item_id       INT PRIMARY KEY AUTO_INCREMENT,
    order_id            INT NOT NULL,
    product_id          INT NOT NULL,
    quantity            INT NOT NULL,
    unit_price          DECIMAL(10, 2) NOT NULL,
    discount_percent    DECIMAL(5, 2) DEFAULT 0.00,
    line_total          DECIMAL(12, 2) NOT NULL,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT,
    INDEX idx_order_items (order_id),
    INDEX idx_product_orders (product_id)
);

-- ============================================================
-- 9. PAYMENT METHODS TABLE
-- Supported payment types
-- ============================================================
CREATE TABLE payment_methods (
    payment_method_id   INT PRIMARY KEY AUTO_INCREMENT,
    method_name         VARCHAR(50) NOT NULL,
    description         VARCHAR(255),
    is_active           BOOLEAN DEFAULT TRUE
);

-- ============================================================
-- 10. PAYMENTS TABLE
-- Payment transactions linked to orders
-- ============================================================
CREATE TABLE payments (
    payment_id          INT PRIMARY KEY AUTO_INCREMENT,
    order_id            INT NOT NULL,
    payment_method_id   INT NOT NULL,
    transaction_id      VARCHAR(100) UNIQUE,
    amount              DECIMAL(12, 2) NOT NULL,
    currency            VARCHAR(3) DEFAULT 'USD',
    payment_status      ENUM('pending', 'completed', 'failed', 'refunded', 'cancelled') DEFAULT 'pending',
    payment_date        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    gateway_response    JSON,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE RESTRICT,
    FOREIGN KEY (payment_method_id) REFERENCES payment_methods(payment_method_id) ON DELETE RESTRICT,
    INDEX idx_order_payments (order_id),
    INDEX idx_payment_status (payment_status),
    INDEX idx_payment_date (payment_date)
);

-- ============================================================
-- 11. SHIPPING TABLE
-- Shipment tracking information
-- ============================================================
CREATE TABLE shipments (
    shipment_id         INT PRIMARY KEY AUTO_INCREMENT,
    order_id            INT NOT NULL,
    carrier             VARCHAR(100),
    tracking_number     VARCHAR(100),
    shipping_method     VARCHAR(50),
    shipped_date        TIMESTAMP,
    estimated_delivery  DATE,
    actual_delivery     TIMESTAMP,
    shipment_status     ENUM('pending', 'shipped', 'in_transit', 'delivered', 'returned') DEFAULT 'pending',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    INDEX idx_order_shipment (order_id),
    INDEX idx_tracking (tracking_number)
);

-- ============================================================
-- 12. PRODUCT REVIEWS TABLE
-- Customer reviews and ratings
-- ============================================================
CREATE TABLE product_reviews (
    review_id           INT PRIMARY KEY AUTO_INCREMENT,
    product_id          INT NOT NULL,
    customer_id         INT NOT NULL,
    order_id            INT,
    rating              TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_title        VARCHAR(255),
    review_text         TEXT,
    is_verified         BOOLEAN DEFAULT FALSE,
    is_approved         BOOLEAN DEFAULT FALSE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE SET NULL,
    INDEX idx_product_reviews (product_id, is_approved),
    INDEX idx_customer_reviews (customer_id)
);

-- ============================================================
-- 13. COUPONS TABLE
-- Discount codes and promotions
-- ============================================================
CREATE TABLE coupons (
    coupon_id           INT PRIMARY KEY AUTO_INCREMENT,
    coupon_code         VARCHAR(50) UNIQUE NOT NULL,
    description         VARCHAR(255),
    discount_type       ENUM('percentage', 'fixed_amount') NOT NULL,
    discount_value      DECIMAL(10, 2) NOT NULL,
    min_order_amount    DECIMAL(10, 2) DEFAULT 0.00,
    max_discount_amount DECIMAL(10, 2),
    usage_limit         INT,
    times_used          INT DEFAULT 0,
    valid_from          TIMESTAMP NOT NULL,
    valid_until         TIMESTAMP NOT NULL,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_coupon_code (coupon_code),
    INDEX idx_coupon_validity (valid_from, valid_until, is_active)
);

-- ============================================================
-- 14. ORDER COUPONS TABLE
-- Links coupons to orders
-- ============================================================
CREATE TABLE order_coupons (
    order_coupon_id     INT PRIMARY KEY AUTO_INCREMENT,
    order_id            INT NOT NULL,
    coupon_id           INT NOT NULL,
    discount_applied    DECIMAL(10, 2) NOT NULL,
    applied_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (coupon_id) REFERENCES coupons(coupon_id) ON DELETE RESTRICT,
    UNIQUE KEY unique_order_coupon (order_id, coupon_id)
);

-- ============================================================
-- 15. MARKETING CAMPAIGNS TABLE
-- Track marketing initiatives
-- ============================================================
CREATE TABLE marketing_campaigns (
    campaign_id         INT PRIMARY KEY AUTO_INCREMENT,
    campaign_name       VARCHAR(255) NOT NULL,
    campaign_type       ENUM('email', 'social', 'ppc', 'affiliate', 'seo', 'other') NOT NULL,
    utm_source          VARCHAR(100),
    utm_medium          VARCHAR(100),
    utm_campaign        VARCHAR(100),
    budget              DECIMAL(12, 2),
    start_date          DATE NOT NULL,
    end_date            DATE,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- 16. CUSTOMER SESSIONS TABLE
-- Website session tracking for analytics
-- ============================================================
CREATE TABLE customer_sessions (
    session_id          INT PRIMARY KEY AUTO_INCREMENT,
    customer_id         INT,
    session_token       VARCHAR(255) UNIQUE NOT NULL,
    campaign_id         INT,
    ip_address          VARCHAR(45),
    user_agent          TEXT,
    referrer_url        VARCHAR(500),
    landing_page        VARCHAR(500),
    session_start       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    session_end         TIMESTAMP,
    pages_viewed        INT DEFAULT 0,
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE SET NULL,
    FOREIGN KEY (campaign_id) REFERENCES marketing_campaigns(campaign_id) ON DELETE SET NULL,
    INDEX idx_customer_sessions (customer_id),
    INDEX idx_session_date (session_start)
);

-- ============================================================
-- ENTITY RELATIONSHIP SUMMARY
-- ============================================================
/*
RELATIONSHIPS:

1. customers (1) ─────< (M) customer_addresses
   - One customer can have multiple addresses

2. customers (1) ─────< (M) orders
   - One customer can place multiple orders

3. orders (1) ─────< (M) order_items
   - One order contains multiple line items

4. products (1) ─────< (M) order_items
   - One product can appear in multiple order items

5. orders (1) ─────< (M) payments
   - One order can have multiple payment attempts

6. orders (1) ─────< (M) shipments
   - One order can have multiple shipments (split orders)

7. product_categories (1) ─────< (M) products
   - One category contains multiple products

8. product_categories (1) ─────< (M) product_categories (self-referencing)
   - Hierarchical category structure

9. brands (1) ─────< (M) products
   - One brand has multiple products

10. products (1) ─────< (M) product_inventory
    - One product can have inventory in multiple warehouses

11. products (1) ─────< (M) product_reviews
    - One product can have multiple reviews

12. customers (1) ─────< (M) product_reviews
    - One customer can write multiple reviews

13. orders (1) ─────< (M) order_coupons
    - One order can use multiple coupons

14. coupons (1) ─────< (M) order_coupons
    - One coupon can be used in multiple orders

15. marketing_campaigns (1) ─────< (M) customer_sessions
    - One campaign drives multiple sessions

PRIMARY KEYS:
- All tables use AUTO_INCREMENT integer primary keys for performance
- Named consistently as {table_name_singular}_id

FOREIGN KEYS:
- Enforce referential integrity
- CASCADE on dependent data (addresses, order_items)
- RESTRICT on financial records (payments, orders)
- SET NULL for optional relationships (categories, campaigns)

INDEXES:
- Primary keys (automatic)
- Foreign keys for join optimization
- Frequently queried columns (email, order_date, status)
- Composite indexes for common query patterns
*/
