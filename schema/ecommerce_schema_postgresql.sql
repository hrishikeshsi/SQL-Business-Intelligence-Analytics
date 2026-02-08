-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- E-Commerce Database Schema (PostgreSQL Version)
-- ============================================================

-- Enable UUID extension (optional, for future use)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- 1. CUSTOMERS TABLE
-- Stores customer profile and contact information
-- ============================================================
CREATE TABLE customers (
    customer_id         SERIAL PRIMARY KEY,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    email               VARCHAR(100) UNIQUE NOT NULL,
    phone               VARCHAR(20),
    password_hash       VARCHAR(255) NOT NULL,
    date_of_birth       DATE,
    gender              VARCHAR(10) CHECK (gender IN ('M', 'F', 'Other')),
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active           BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_created_at ON customers(created_at);

-- ============================================================
-- 2. CUSTOMER ADDRESSES TABLE
-- Supports multiple addresses per customer (billing/shipping)
-- ============================================================
CREATE TABLE customer_addresses (
    address_id          SERIAL PRIMARY KEY,
    customer_id         INT NOT NULL,
    address_type        VARCHAR(20) NOT NULL CHECK (address_type IN ('billing', 'shipping')),
    address_line1       VARCHAR(255) NOT NULL,
    address_line2       VARCHAR(255),
    city                VARCHAR(100) NOT NULL,
    state               VARCHAR(100),
    postal_code         VARCHAR(20) NOT NULL,
    country             VARCHAR(100) NOT NULL,
    is_default          BOOLEAN DEFAULT FALSE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_address_customer 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE
);

CREATE INDEX idx_customer_address ON customer_addresses(customer_id, address_type);

-- ============================================================
-- 3. PRODUCT CATEGORIES TABLE
-- Hierarchical category structure (supports subcategories)
-- ============================================================
CREATE TABLE product_categories (
    category_id         SERIAL PRIMARY KEY,
    category_name       VARCHAR(100) NOT NULL,
    parent_category_id  INT,
    description         TEXT,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_parent_category 
        FOREIGN KEY (parent_category_id) REFERENCES product_categories(category_id) ON DELETE SET NULL
);

CREATE INDEX idx_parent_category ON product_categories(parent_category_id);

-- ============================================================
-- 4. BRANDS TABLE
-- Product brand information
-- ============================================================
CREATE TABLE brands (
    brand_id            SERIAL PRIMARY KEY,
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
    product_id          SERIAL PRIMARY KEY,
    sku                 VARCHAR(50) UNIQUE NOT NULL,
    product_name        VARCHAR(255) NOT NULL,
    description         TEXT,
    category_id         INT,
    brand_id            INT,
    base_price          DECIMAL(10, 2) NOT NULL CHECK (base_price >= 0),
    cost_price          DECIMAL(10, 2) CHECK (cost_price >= 0),
    weight              DECIMAL(8, 2),
    dimensions          VARCHAR(50),
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_product_category 
        FOREIGN KEY (category_id) REFERENCES product_categories(category_id) ON DELETE SET NULL,
    CONSTRAINT fk_product_brand 
        FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE SET NULL
);

CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_brand ON products(brand_id);
CREATE INDEX idx_active_products ON products(is_active, created_at);

-- ============================================================
-- 6. PRODUCT INVENTORY TABLE
-- Stock levels and warehouse tracking
-- ============================================================
CREATE TABLE product_inventory (
    inventory_id        SERIAL PRIMARY KEY,
    product_id          INT NOT NULL,
    warehouse_location  VARCHAR(100),
    quantity_in_stock   INT NOT NULL DEFAULT 0 CHECK (quantity_in_stock >= 0),
    quantity_reserved   INT NOT NULL DEFAULT 0 CHECK (quantity_reserved >= 0),
    reorder_level       INT DEFAULT 10,
    reorder_quantity    INT DEFAULT 50,
    last_restocked_at   TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_inventory_product 
        FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

CREATE INDEX idx_product_inventory ON product_inventory(product_id);
CREATE INDEX idx_low_stock ON product_inventory(quantity_in_stock, reorder_level);

-- ============================================================
-- 7. ORDERS TABLE
-- Customer order header information
-- ============================================================
CREATE TYPE order_status_enum AS ENUM (
    'pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded'
);

CREATE TABLE orders (
    order_id            SERIAL PRIMARY KEY,
    customer_id         INT NOT NULL,
    order_number        VARCHAR(50) UNIQUE NOT NULL,
    order_date          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    order_status        order_status_enum DEFAULT 'pending',
    shipping_address_id INT,
    billing_address_id  INT,
    subtotal            DECIMAL(12, 2) NOT NULL CHECK (subtotal >= 0),
    shipping_cost       DECIMAL(10, 2) DEFAULT 0.00 CHECK (shipping_cost >= 0),
    tax_amount          DECIMAL(10, 2) DEFAULT 0.00 CHECK (tax_amount >= 0),
    discount_amount     DECIMAL(10, 2) DEFAULT 0.00 CHECK (discount_amount >= 0),
    total_amount        DECIMAL(12, 2) NOT NULL CHECK (total_amount >= 0),
    currency            VARCHAR(3) DEFAULT 'USD',
    notes               TEXT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_order_customer 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_order_shipping_address 
        FOREIGN KEY (shipping_address_id) REFERENCES customer_addresses(address_id) ON DELETE SET NULL,
    CONSTRAINT fk_order_billing_address 
        FOREIGN KEY (billing_address_id) REFERENCES customer_addresses(address_id) ON DELETE SET NULL
);

CREATE INDEX idx_customer_orders ON orders(customer_id, order_date);
CREATE INDEX idx_order_status ON orders(order_status);
CREATE INDEX idx_order_date ON orders(order_date);

-- ============================================================
-- 8. ORDER ITEMS TABLE
-- Individual line items within each order
-- ============================================================
CREATE TABLE order_items (
    order_item_id       SERIAL PRIMARY KEY,
    order_id            INT NOT NULL,
    product_id          INT NOT NULL,
    quantity            INT NOT NULL CHECK (quantity > 0),
    unit_price          DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    discount_percent    DECIMAL(5, 2) DEFAULT 0.00 CHECK (discount_percent >= 0 AND discount_percent <= 100),
    line_total          DECIMAL(12, 2) NOT NULL CHECK (line_total >= 0),
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_orderitem_order 
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_orderitem_product 
        FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT
);

CREATE INDEX idx_order_items ON order_items(order_id);
CREATE INDEX idx_product_orders ON order_items(product_id);

-- ============================================================
-- 9. PAYMENT METHODS TABLE
-- Supported payment types
-- ============================================================
CREATE TABLE payment_methods (
    payment_method_id   SERIAL PRIMARY KEY,
    method_name         VARCHAR(50) NOT NULL,
    description         VARCHAR(255),
    is_active           BOOLEAN DEFAULT TRUE
);

-- ============================================================
-- 10. PAYMENTS TABLE
-- Payment transactions linked to orders
-- ============================================================
CREATE TYPE payment_status_enum AS ENUM (
    'pending', 'completed', 'failed', 'refunded', 'cancelled'
);

CREATE TABLE payments (
    payment_id          SERIAL PRIMARY KEY,
    order_id            INT NOT NULL,
    payment_method_id   INT NOT NULL,
    transaction_id      VARCHAR(100) UNIQUE,
    amount              DECIMAL(12, 2) NOT NULL CHECK (amount >= 0),
    currency            VARCHAR(3) DEFAULT 'USD',
    payment_status      payment_status_enum DEFAULT 'pending',
    payment_date        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    gateway_response    JSONB,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_payment_order 
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE RESTRICT,
    CONSTRAINT fk_payment_method 
        FOREIGN KEY (payment_method_id) REFERENCES payment_methods(payment_method_id) ON DELETE RESTRICT
);

CREATE INDEX idx_order_payments ON payments(order_id);
CREATE INDEX idx_payment_status ON payments(payment_status);
CREATE INDEX idx_payment_date ON payments(payment_date);

-- ============================================================
-- 11. SHIPMENTS TABLE
-- Shipment tracking information
-- ============================================================
CREATE TYPE shipment_status_enum AS ENUM (
    'pending', 'shipped', 'in_transit', 'delivered', 'returned'
);

CREATE TABLE shipments (
    shipment_id         SERIAL PRIMARY KEY,
    order_id            INT NOT NULL,
    carrier             VARCHAR(100),
    tracking_number     VARCHAR(100),
    shipping_method     VARCHAR(50),
    shipped_date        TIMESTAMP,
    estimated_delivery  DATE,
    actual_delivery     TIMESTAMP,
    shipment_status     shipment_status_enum DEFAULT 'pending',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_shipment_order 
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

CREATE INDEX idx_order_shipment ON shipments(order_id);
CREATE INDEX idx_tracking ON shipments(tracking_number);

-- ============================================================
-- 12. PRODUCT REVIEWS TABLE
-- Customer reviews and ratings
-- ============================================================
CREATE TABLE product_reviews (
    review_id           SERIAL PRIMARY KEY,
    product_id          INT NOT NULL,
    customer_id         INT NOT NULL,
    order_id            INT,
    rating              SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_title        VARCHAR(255),
    review_text         TEXT,
    is_verified         BOOLEAN DEFAULT FALSE,
    is_approved         BOOLEAN DEFAULT FALSE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_review_product 
        FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_review_customer 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
    CONSTRAINT fk_review_order 
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE SET NULL
);

CREATE INDEX idx_product_reviews ON product_reviews(product_id, is_approved);
CREATE INDEX idx_customer_reviews ON product_reviews(customer_id);

-- ============================================================
-- 13. COUPONS TABLE
-- Discount codes and promotions
-- ============================================================
CREATE TYPE discount_type_enum AS ENUM ('percentage', 'fixed_amount');

CREATE TABLE coupons (
    coupon_id           SERIAL PRIMARY KEY,
    coupon_code         VARCHAR(50) UNIQUE NOT NULL,
    description         VARCHAR(255),
    discount_type       discount_type_enum NOT NULL,
    discount_value      DECIMAL(10, 2) NOT NULL CHECK (discount_value >= 0),
    min_order_amount    DECIMAL(10, 2) DEFAULT 0.00,
    max_discount_amount DECIMAL(10, 2),
    usage_limit         INT,
    times_used          INT DEFAULT 0,
    valid_from          TIMESTAMP NOT NULL,
    valid_until         TIMESTAMP NOT NULL,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT check_valid_dates CHECK (valid_until > valid_from)
);

CREATE INDEX idx_coupon_code ON coupons(coupon_code);
CREATE INDEX idx_coupon_validity ON coupons(valid_from, valid_until, is_active);

-- ============================================================
-- 14. ORDER COUPONS TABLE
-- Links coupons to orders (many-to-many)
-- ============================================================
CREATE TABLE order_coupons (
    order_coupon_id     SERIAL PRIMARY KEY,
    order_id            INT NOT NULL,
    coupon_id           INT NOT NULL,
    discount_applied    DECIMAL(10, 2) NOT NULL CHECK (discount_applied >= 0),
    applied_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_ordercoupon_order 
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_ordercoupon_coupon 
        FOREIGN KEY (coupon_id) REFERENCES coupons(coupon_id) ON DELETE RESTRICT,
    CONSTRAINT unique_order_coupon UNIQUE (order_id, coupon_id)
);

-- ============================================================
-- 15. MARKETING CAMPAIGNS TABLE
-- Track marketing initiatives
-- ============================================================
CREATE TYPE campaign_type_enum AS ENUM (
    'email', 'social', 'ppc', 'affiliate', 'seo', 'other'
);

CREATE TABLE marketing_campaigns (
    campaign_id         SERIAL PRIMARY KEY,
    campaign_name       VARCHAR(255) NOT NULL,
    campaign_type       campaign_type_enum NOT NULL,
    utm_source          VARCHAR(100),
    utm_medium          VARCHAR(100),
    utm_campaign        VARCHAR(100),
    budget              DECIMAL(12, 2) CHECK (budget >= 0),
    start_date          DATE NOT NULL,
    end_date            DATE,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT check_campaign_dates CHECK (end_date IS NULL OR end_date >= start_date)
);

-- ============================================================
-- 16. CUSTOMER SESSIONS TABLE
-- Website session tracking for analytics
-- ============================================================
CREATE TABLE customer_sessions (
    session_id          SERIAL PRIMARY KEY,
    customer_id         INT,
    session_token       VARCHAR(255) UNIQUE NOT NULL,
    campaign_id         INT,
    ip_address          INET,
    user_agent          TEXT,
    referrer_url        VARCHAR(500),
    landing_page        VARCHAR(500),
    session_start       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    session_end         TIMESTAMP,
    pages_viewed        INT DEFAULT 0 CHECK (pages_viewed >= 0),
    
    CONSTRAINT fk_session_customer 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE SET NULL,
    CONSTRAINT fk_session_campaign 
        FOREIGN KEY (campaign_id) REFERENCES marketing_campaigns(campaign_id) ON DELETE SET NULL
);

CREATE INDEX idx_customer_sessions ON customer_sessions(customer_id);
CREATE INDEX idx_session_date ON customer_sessions(session_start);

-- ============================================================
-- TRIGGER: Auto-update updated_at timestamp
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to tables with updated_at column
CREATE TRIGGER trg_customers_updated_at
    BEFORE UPDATE ON customers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_products_updated_at
    BEFORE UPDATE ON products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_orders_updated_at
    BEFORE UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_inventory_updated_at
    BEFORE UPDATE ON product_inventory
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_shipments_updated_at
    BEFORE UPDATE ON shipments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================
-- COMMENTS FOR DOCUMENTATION
-- ============================================================
COMMENT ON TABLE customers IS 'Core customer information and authentication';
COMMENT ON TABLE customer_addresses IS 'Customer shipping and billing addresses';
COMMENT ON TABLE product_categories IS 'Hierarchical product categorization';
COMMENT ON TABLE brands IS 'Product brand/manufacturer information';
COMMENT ON TABLE products IS 'Product catalog with pricing';
COMMENT ON TABLE product_inventory IS 'Stock levels across warehouses';
COMMENT ON TABLE orders IS 'Order header with totals and status';
COMMENT ON TABLE order_items IS 'Individual line items per order';
COMMENT ON TABLE payment_methods IS 'Supported payment types';
COMMENT ON TABLE payments IS 'Payment transactions and gateway responses';
COMMENT ON TABLE shipments IS 'Shipment tracking and delivery info';
COMMENT ON TABLE product_reviews IS 'Customer product ratings and reviews';
COMMENT ON TABLE coupons IS 'Discount codes and promotional offers';
COMMENT ON TABLE order_coupons IS 'Applied coupons per order';
COMMENT ON TABLE marketing_campaigns IS 'Marketing campaign tracking';
COMMENT ON TABLE customer_sessions IS 'Website session analytics';
