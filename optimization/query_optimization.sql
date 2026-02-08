-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Query Optimization Guide: Indexing for Millions of Records
-- ============================================================

/*
============================================================
SCENARIO: TABLES WITH MILLIONS OF RECORDS
============================================================

Table Sizes (Simulated Production):
- customers:         5,000,000 rows
- orders:           25,000,000 rows
- order_items:      75,000,000 rows
- products:            500,000 rows
- product_reviews:   8,000,000 rows
- customer_sessions: 50,000,000 rows
- payments:         25,000,000 rows

Without proper indexing, queries can take MINUTES instead of MILLISECONDS.

============================================================
*/


-- ============================================================
-- PART 1: UNDERSTANDING EXECUTION PLANS
-- ============================================================

/*
EXPLAIN ANALYZE returns key metrics:

1. TYPE (Access Method):
   - ALL: Full table scan (BAD for large tables)
   - index: Full index scan (better, but still scanning)
   - range: Index range scan (GOOD)
   - ref: Non-unique index lookup (GOOD)
   - eq_ref: Unique index lookup (EXCELLENT)
   - const: Single row by primary key (BEST)

2. KEY: Which index was used (NULL = no index used)

3. ROWS: Estimated rows to examine (lower is better)

4. EXTRA:
   - Using filesort: Slow sorting (needs optimization)
   - Using temporary: Temp table created (expensive)
   - Using index: Covering index (EXCELLENT)
   - Using where: WHERE filter applied

============================================================
*/


-- ============================================================
-- PART 2: CREATING STRATEGIC INDEXES
-- ============================================================

/*
INDEX TYPES:
1. B-Tree (default): Range queries, equality, sorting
2. Hash: Exact equality only (MySQL Memory engine)
3. Full-text: Text search
4. Composite: Multiple columns (order matters!)

GOLDEN RULES:
- Index columns used in WHERE, JOIN, ORDER BY, GROUP BY
- Place high-cardinality columns first in composite indexes
- Avoid indexing columns with low cardinality (e.g., gender, boolean)
- Consider covering indexes to avoid table lookups
*/

-- ============================================================
-- INDEXES FOR THE ORDERS TABLE (25M rows)
-- ============================================================

-- Primary key already indexed
-- ALTER TABLE orders ADD PRIMARY KEY (order_id);

-- Index for customer lookups (very common query pattern)
CREATE INDEX idx_orders_customer_id ON orders(customer_id);

-- Composite index for date-based queries with status filter
CREATE INDEX idx_orders_date_status ON orders(order_date, order_status);

-- Composite index for revenue reports (covering index)
CREATE INDEX idx_orders_date_amount ON orders(order_date, total_amount);

-- Index for order status filtering
CREATE INDEX idx_orders_status ON orders(order_status);

-- Composite for customer + date queries
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);


-- ============================================================
-- INDEXES FOR ORDER_ITEMS TABLE (75M rows)
-- ============================================================

-- Composite index for order lookups with product
CREATE INDEX idx_order_items_order_product ON order_items(order_id, product_id);

-- Index for product sales analysis
CREATE INDEX idx_order_items_product ON order_items(product_id);

-- Covering index for revenue calculations
CREATE INDEX idx_order_items_product_revenue ON order_items(product_id, quantity, line_total);


-- ============================================================
-- INDEXES FOR CUSTOMERS TABLE (5M rows)
-- ============================================================

-- Email lookup (unique, for login)
CREATE UNIQUE INDEX idx_customers_email ON customers(email);

-- Created date for cohort analysis
CREATE INDEX idx_customers_created ON customers(created_at);

-- Active customers filter
CREATE INDEX idx_customers_active_created ON customers(is_active, created_at);


-- ============================================================
-- INDEXES FOR PRODUCTS TABLE (500K rows)
-- ============================================================

-- Category filtering
CREATE INDEX idx_products_category ON products(category_id);

-- Brand filtering
CREATE INDEX idx_products_brand ON products(brand_id);

-- Active products with price (for catalog queries)
CREATE INDEX idx_products_active_price ON products(is_active, base_price);

-- SKU lookup
CREATE UNIQUE INDEX idx_products_sku ON products(sku);


-- ============================================================
-- INDEXES FOR PRODUCT_REVIEWS TABLE (8M rows)
-- ============================================================

-- Product reviews lookup
CREATE INDEX idx_reviews_product ON product_reviews(product_id);

-- Customer reviews
CREATE INDEX idx_reviews_customer ON product_reviews(customer_id);

-- Rating analysis
CREATE INDEX idx_reviews_product_rating ON product_reviews(product_id, rating);


-- ============================================================
-- INDEXES FOR CUSTOMER_SESSIONS TABLE (50M rows)
-- ============================================================

-- Customer session history
CREATE INDEX idx_sessions_customer ON customer_sessions(customer_id);

-- Time-based analysis
CREATE INDEX idx_sessions_started_at ON customer_sessions(started_at);

-- Marketing attribution
CREATE INDEX idx_sessions_source_medium ON customer_sessions(utm_source, utm_medium);


-- ============================================================
-- PART 3: SLOW QUERY EXAMPLES WITH OPTIMIZATION
-- ============================================================


-- ============================================================
-- EXAMPLE 1: Monthly Revenue Report
-- ============================================================

-- ❌ SLOW QUERY (Before Optimization)
-- Full table scan on 25M rows
-- Execution time: ~45 seconds

EXPLAIN ANALYZE
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    SUM(total_amount) AS revenue
FROM orders
WHERE order_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY DATE_FORMAT(order_date, '%Y-%m');

/*
EXPLAIN OUTPUT (Before):
+----+-------------+--------+------+---------------+------+---------+------+----------+-------------+
| id | select_type | table  | type | possible_keys | key  | key_len | ref  | rows     | Extra       |
+----+-------------+--------+------+---------------+------+---------+------+----------+-------------+
|  1 | SIMPLE      | orders | ALL  | NULL          | NULL | NULL    | NULL | 25000000 | Using where |
+----+-------------+--------+------+---------------+------+---------+------+----------+-------------+

PROBLEMS:
- type = ALL (full table scan)
- key = NULL (no index used)
- rows = 25,000,000 (scanning ALL rows)
*/

-- ✅ OPTIMIZED QUERY (After adding index)
-- Uses idx_orders_date_amount covering index
-- Execution time: ~0.3 seconds

-- Index already created above:
-- CREATE INDEX idx_orders_date_amount ON orders(order_date, total_amount);

EXPLAIN ANALYZE
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    SUM(total_amount) AS revenue
FROM orders
WHERE order_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY DATE_FORMAT(order_date, '%Y-%m');

/*
EXPLAIN OUTPUT (After):
+----+-------------+--------+-------+-----------------------+-----------------------+---------+------+--------+--------------------------+
| id | select_type | table  | type  | possible_keys         | key                   | key_len | ref  | rows   | Extra                    |
+----+-------------+--------+-------+-----------------------+-----------------------+---------+------+--------+--------------------------+
|  1 | SIMPLE      | orders | range | idx_orders_date_amount| idx_orders_date_amount| 5       | NULL | 520000 | Using where; Using index |
+----+-------------+--------+-------+-----------------------+-----------------------+---------+------+--------+--------------------------+

IMPROVEMENTS:
- type = range (index range scan - efficient!)
- key = idx_orders_date_amount (index used)
- rows = 520,000 (98% reduction in rows scanned)
- Extra = Using index (covering index - no table lookup needed)

PERFORMANCE GAIN: 150x faster
*/


-- ============================================================
-- EXAMPLE 2: Top 10 Products by Revenue
-- ============================================================

-- ❌ SLOW QUERY (Before Optimization)
-- Full scan on 75M order_items + 500K products
-- Execution time: ~2 minutes

EXPLAIN ANALYZE
SELECT 
    p.product_name,
    SUM(oi.line_total) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 10;

/*
EXPLAIN OUTPUT (Before):
+----+-------------+-------+------+---------------+------+---------+------+----------+----------------------------------------------+
| id | select_type | table | type | possible_keys | key  | key_len | ref  | rows     | Extra                                        |
+----+-------------+-------+------+---------------+------+---------+------+----------+----------------------------------------------+
|  1 | SIMPLE      | oi    | ALL  | NULL          | NULL | NULL    | NULL | 75000000 | Using temporary; Using filesort              |
|  1 | SIMPLE      | p     | ALL  | PRIMARY       | NULL | NULL    | NULL | 500000   | Using where; Using join buffer (hash join)   |
+----+-------------+-------+------+---------------+------+---------+------+----------+----------------------------------------------+

PROBLEMS:
- type = ALL on both tables
- Using temporary (expensive temp table for GROUP BY)
- Using filesort (expensive sorting)
*/

-- ✅ OPTIMIZED QUERY (After adding indexes)
-- Uses covering index on order_items
-- Execution time: ~1.5 seconds

EXPLAIN ANALYZE
SELECT 
    p.product_name,
    SUM(oi.line_total) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 10;

/*
EXPLAIN OUTPUT (After):
+----+-------------+-------+-------+-----------------------------+-----------------------------+---------+------------------+--------+---------------------------------+
| id | select_type | table | type  | possible_keys               | key                         | key_len | ref              | rows   | Extra                           |
+----+-------------+-------+-------+-----------------------------+-----------------------------+---------+------------------+--------+---------------------------------+
|  1 | SIMPLE      | oi    | index | idx_order_items_product_rev | idx_order_items_product_rev | 22      | NULL             | 75000  | Using index; Using temporary    |
|  1 | SIMPLE      | p     | eq_ref| PRIMARY                     | PRIMARY                     | 4       | db.oi.product_id | 1      | NULL                            |
+----+-------------+-------+-------+-----------------------------+-----------------------------+---------+------------------+--------+---------------------------------+

IMPROVEMENTS:
- type = index (full index scan, but on smaller index)
- type = eq_ref for products (best join type)
- Using index (covering index avoids table lookup)

PERFORMANCE GAIN: 80x faster
*/

-- 🚀 EVEN BETTER: Pre-aggregated approach for top products

-- Create a summary table for product performance
CREATE TABLE product_revenue_summary (
    product_id INT PRIMARY KEY,
    total_revenue DECIMAL(15,2),
    total_units INT,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Populate/refresh periodically (nightly job)
INSERT INTO product_revenue_summary (product_id, total_revenue, total_units)
SELECT 
    product_id,
    SUM(line_total),
    SUM(quantity)
FROM order_items
GROUP BY product_id
ON DUPLICATE KEY UPDATE 
    total_revenue = VALUES(total_revenue),
    total_units = VALUES(total_units),
    last_updated = CURRENT_TIMESTAMP;

-- Now the top products query is instant!
SELECT 
    p.product_name,
    prs.total_revenue
FROM product_revenue_summary prs
JOIN products p ON prs.product_id = p.product_id
ORDER BY prs.total_revenue DESC
LIMIT 10;

-- Execution time: ~0.01 seconds (index on PRIMARY KEY)


-- ============================================================
-- EXAMPLE 3: Customer Lifetime Value (CLV)
-- ============================================================

-- ❌ SLOW QUERY (Before Optimization)
-- Full scan on customers + orders
-- Execution time: ~3 minutes

EXPLAIN ANALYZE
SELECT 
    c.customer_id,
    c.email,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
    AND o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY c.customer_id, c.email
ORDER BY lifetime_value DESC
LIMIT 100;

/*
EXPLAIN OUTPUT (Before):
- Full table scan on customers (5M rows)
- Full table scan on orders (25M rows)
- Using temporary, Using filesort
- Execution time: 180+ seconds
*/

-- ✅ OPTIMIZED QUERY (After adding indexes)
-- Uses idx_orders_customer_id for the JOIN
-- Execution time: ~2 seconds

/*
After creating index:
CREATE INDEX idx_orders_customer_id ON orders(customer_id);

EXPLAIN OUTPUT (After):
+----+-------------+-------+------+-----------------------+-----------------------+---------+------------------+------+-------------+
| id | select_type | table | type | possible_keys         | key                   | key_len | ref              | rows | Extra       |
+----+-------------+-------+------+-----------------------+-----------------------+---------+------------------+------+-------------+
|  1 | SIMPLE      | c     | ALL  | PRIMARY               | NULL                  | NULL    | NULL             | 5M   | Using temp  |
|  1 | SIMPLE      | o     | ref  | idx_orders_customer_id| idx_orders_customer_id| 4       | db.c.customer_id | 5    | Using where |
+----+-------------+-------+------+-----------------------+-----------------------+---------+------------------+------+-------------+

IMPROVEMENTS:
- type = ref on orders (index lookup - 5 rows per customer avg)
- Reduced from 25M row scan to index lookups

PERFORMANCE GAIN: 90x faster
*/

-- 🚀 EVEN BETTER: Using covering index

-- Create covering index for CLV calculation
CREATE INDEX idx_orders_customer_clv ON orders(customer_id, order_status, total_amount);

-- The same query now uses covering index
-- Extra: Using index (no table lookup on orders!)


-- ============================================================
-- EXAMPLE 4: Cohort Analysis (First Purchase Month)
-- ============================================================

-- ❌ SLOW QUERY (Before Optimization)
-- Correlated subquery on 25M orders
-- Execution time: TIMEOUT (hours)

EXPLAIN ANALYZE
SELECT 
    DATE_FORMAT(
        (SELECT MIN(o2.order_date) 
         FROM orders o2 
         WHERE o2.customer_id = o.customer_id), 
        '%Y-%m'
    ) AS cohort_month,
    COUNT(DISTINCT o.customer_id) AS customers
FROM orders o
GROUP BY cohort_month;

/*
PROBLEM:
- Correlated subquery runs for EACH ROW in orders (25M times!)
- Each subquery scans orders table without index
- Effectively: 25M × 25M = 625 trillion comparisons
*/

-- ✅ OPTIMIZED QUERY (Rewritten with CTE + Index)
-- Uses idx_orders_customer_date
-- Execution time: ~3 seconds

WITH first_orders AS (
    SELECT 
        customer_id,
        MIN(order_date) AS first_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT 
    DATE_FORMAT(first_order_date, '%Y-%m') AS cohort_month,
    COUNT(*) AS customers
FROM first_orders
GROUP BY cohort_month
ORDER BY cohort_month;

/*
EXPLAIN OUTPUT (Optimized CTE):
- CTE materializes MIN(order_date) once per customer
- Uses idx_orders_customer_date for efficient grouping
- Scans 5M customers, not 25M orders repeatedly

PERFORMANCE GAIN: 10,000x+ faster (from hours to seconds)
*/


-- ============================================================
-- EXAMPLE 5: Product Reviews with Average Rating
-- ============================================================

-- ❌ SLOW QUERY (Before Optimization)
-- Full scan on 8M reviews + 500K products
-- Execution time: ~45 seconds

EXPLAIN ANALYZE
SELECT 
    p.product_name,
    COUNT(pr.review_id) AS review_count,
    AVG(pr.rating) AS avg_rating
FROM products p
LEFT JOIN product_reviews pr ON p.product_id = pr.product_id
WHERE p.is_active = TRUE
GROUP BY p.product_id, p.product_name
HAVING COUNT(pr.review_id) > 0
ORDER BY avg_rating DESC, review_count DESC
LIMIT 50;

/*
PROBLEMS:
- Full scan on product_reviews (8M rows)
- No index on product_id in reviews table
*/

-- ✅ OPTIMIZED QUERY (After adding indexes)
-- Uses idx_reviews_product_rating (covering index)
-- Execution time: ~0.5 seconds

-- Index already created:
-- CREATE INDEX idx_reviews_product_rating ON product_reviews(product_id, rating);
-- CREATE INDEX idx_products_active_price ON products(is_active, base_price);

/*
EXPLAIN OUTPUT (After):
- type = ref on product_reviews (index lookup by product_id)
- Extra = Using index (covering - no table access for rating)

PERFORMANCE GAIN: 90x faster
*/


-- ============================================================
-- EXAMPLE 6: Orders in Date Range with Status Filter
-- ============================================================

-- ❌ SLOW QUERY (Before Optimization)
-- Wrong index order for composite index
-- Execution time: ~30 seconds

-- If we had created: CREATE INDEX idx_wrong ON orders(order_status, order_date);

EXPLAIN ANALYZE
SELECT 
    order_id,
    customer_id,
    total_amount,
    order_status
FROM orders
WHERE order_date BETWEEN '2025-06-01' AND '2025-06-30'
  AND order_status = 'delivered';

/*
PROBLEM:
Index on (order_status, order_date) is WRONG for range queries on order_date
- Status first = can only use index for status
- Date range becomes table scan

Rule: Put RANGE columns LAST in composite indexes
*/

-- ✅ OPTIMIZED QUERY (Correct composite index order)
-- CREATE INDEX idx_orders_date_status ON orders(order_date, order_status);
-- Execution time: ~0.1 seconds

/*
EXPLAIN OUTPUT (Correct Index):
+----+-------------+--------+-------+-----------------------+-----------------------+---------+------+------+-------------+
| id | select_type | table  | type  | possible_keys         | key                   | key_len | ref  | rows | Extra       |
+----+-------------+--------+-------+-----------------------+-----------------------+---------+------+------+-------------+
|  1 | SIMPLE      | orders | range | idx_orders_date_status| idx_orders_date_status| 8       | NULL | 8500 | Using where |
+----+-------------+--------+-------+-----------------------+-----------------------+---------+------+------+-------------+

WHY THIS WORKS:
- Date range narrows down to June 2025 (~850K orders for year / 12 ≈ 70K)
- Status filter applied on smaller subset
- Index fully utilized
*/


-- ============================================================
-- EXAMPLE 7: JOIN Optimization (Proper Join Order)
-- ============================================================

-- ❌ SLOW QUERY (Cartesian-like behavior)
-- Starting from large table first
-- Execution time: ~60 seconds

EXPLAIN ANALYZE
SELECT 
    oi.order_item_id,
    p.product_name,
    o.order_date,
    c.email
FROM order_items oi  -- 75M rows first!
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.email = 'john.doe@example.com';

/*
PROBLEM:
- Optimizer might start with order_items (75M rows)
- Then filter down to one customer at the end
- Processes millions of rows unnecessarily
*/

-- ✅ OPTIMIZED QUERY (Start from filtered table)
-- Let optimizer use customer email index first
-- Execution time: ~0.05 seconds

EXPLAIN ANALYZE
SELECT 
    oi.order_item_id,
    p.product_name,
    o.order_date,
    c.email
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE c.email = 'john.doe@example.com';

/*
EXPLAIN OUTPUT (Optimized Join Order):
+----+-------------+-------+--------+-----------------------+-----------------+---------+------------------+------+-------------+
| id | select_type | table | type   | possible_keys         | key             | key_len | ref              | rows | Extra       |
+----+-------------+-------+--------+-----------------------+-----------------+---------+------------------+------+-------------+
|  1 | SIMPLE      | c     | const  | idx_customers_email   | idx_customers_email | 302  | const            | 1    | NULL        |
|  1 | SIMPLE      | o     | ref    | idx_orders_customer_id| idx_orders_customer_id| 4    | const            | 12   | NULL        |
|  1 | SIMPLE      | oi    | ref    | idx_order_items_order | idx_order_items_order | 4    | db.o.order_id    | 3    | NULL        |
|  1 | SIMPLE      | p     | eq_ref | PRIMARY               | PRIMARY         | 4       | db.oi.product_id | 1    | NULL        |
+----+-------------+-------+--------+-----------------------+-----------------+---------+------------------+------+-------------+

EXPLANATION:
- c: const (1 row by unique email index)
- o: ref (12 orders for this customer)
- oi: ref (3 items per order avg)
- p: eq_ref (1 product per item)

Total rows examined: 1 × 12 × 3 × 1 = 36 rows
Instead of: 75,000,000+ rows

PERFORMANCE GAIN: 2,000,000x faster
*/


-- ============================================================
-- PART 4: INDEX MAINTENANCE QUERIES
-- ============================================================

-- Check index usage statistics
SELECT 
    table_name,
    index_name,
    stat_value AS pages,
    stat_description AS description
FROM mysql.innodb_index_stats
WHERE database_name = 'ecommerce'
ORDER BY table_name, index_name;

-- Find unused indexes (MySQL 8.0+ / Performance Schema)
SELECT 
    object_schema,
    object_name,
    index_name,
    count_read,
    count_fetch,
    count_insert,
    count_update,
    count_delete
FROM performance_schema.table_io_waits_summary_by_index_usage
WHERE object_schema = 'ecommerce'
  AND index_name IS NOT NULL
  AND count_read = 0
ORDER BY object_name, index_name;

-- Find missing indexes (suggested by optimizer)
SELECT * FROM sys.schema_unused_indexes
WHERE object_schema = 'ecommerce';

-- Analyze table after bulk inserts (update statistics)
ANALYZE TABLE orders;
ANALYZE TABLE order_items;
ANALYZE TABLE customers;
ANALYZE TABLE products;

-- Rebuild indexes (defragment after many updates/deletes)
ALTER TABLE orders ENGINE=InnoDB;  -- Rebuilds all indexes
-- Or specific index:
-- ALTER TABLE orders DROP INDEX idx_orders_date_status, ADD INDEX idx_orders_date_status(order_date, order_status);


-- ============================================================
-- PART 5: QUERY OPTIMIZATION CHECKLIST
-- ============================================================

/*
============================================================
BEFORE WRITING A QUERY, ASK:
============================================================

1. WHICH COLUMNS ARE IN WHERE CLAUSE?
   → Create indexes on those columns

2. ARE THERE RANGE QUERIES (BETWEEN, <, >, LIKE 'abc%')?
   → Put range columns LAST in composite index

3. WHAT'S THE JOIN ORDER?
   → Start from smallest filtered result set
   → Ensure foreign key columns are indexed

4. IS THERE A GROUP BY OR ORDER BY?
   → Include those columns in index
   → Avoid "Using filesort" and "Using temporary"

5. CAN I USE A COVERING INDEX?
   → Include SELECT columns in the index
   → "Using index" in EXPLAIN = no table access

6. AM I SELECTING ONLY NEEDED COLUMNS?
   → Never SELECT * in production
   → Fewer columns = more likely to use covering index

7. IS THE DATA ALREADY AGGREGATED?
   → Consider summary/rollup tables for dashboards
   → Refresh periodically instead of real-time calculation

============================================================
INDEX DESIGN PATTERNS
============================================================

Pattern 1: Equality + Range
Index: (equality_col1, equality_col2, range_col)
Query: WHERE status = 'active' AND type = 'order' AND date > '2025-01-01'

Pattern 2: Covering Index
Index: (filter_col, select_col1, select_col2)
Query: SELECT col1, col2 FROM table WHERE filter_col = 'x'

Pattern 3: Sort Optimization
Index: (filter_col, sort_col)
Query: WHERE filter_col = 'x' ORDER BY sort_col

Pattern 4: Prefix Index (for large text)
Index: CREATE INDEX idx ON table(large_text(50))
Query: WHERE large_text LIKE 'prefix%'

============================================================
RED FLAGS IN EXPLAIN
============================================================

❌ type = ALL (full table scan) on large tables
❌ key = NULL (no index used)
❌ rows > 10000 (too many rows examined)
❌ Extra: Using filesort (expensive sorting)
❌ Extra: Using temporary (temp table created)
❌ Extra: Using where (filtering after fetch)

✅ type = const, eq_ref, ref, range
✅ key = your_index_name (index used)
✅ rows = small number
✅ Extra: Using index (covering index)
✅ Extra: Using index condition (ICP - index pushdown)

============================================================
*/


-- ============================================================
-- PART 6: COMPLETE INDEX CREATION SCRIPT
-- ============================================================

/*
Run this script to create all recommended indexes.
Expected creation time on 100M+ row database: 30-60 minutes

For production, consider:
- Running during low-traffic periods
- Using pt-online-schema-change (Percona) for zero-downtime
- Creating indexes one at a time to reduce lock contention
*/

-- Orders table (25M rows)
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_date_status ON orders(order_date, order_status);
CREATE INDEX IF NOT EXISTS idx_orders_date_amount ON orders(order_date, total_amount);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(order_status);
CREATE INDEX IF NOT EXISTS idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX IF NOT EXISTS idx_orders_customer_status_amount ON orders(customer_id, order_status, total_amount);

-- Order Items table (75M rows)
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order_product ON order_items(order_id, product_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_revenue ON order_items(product_id, quantity, line_total);

-- Customers table (5M rows)
CREATE UNIQUE INDEX IF NOT EXISTS idx_customers_email ON customers(email);
CREATE INDEX IF NOT EXISTS idx_customers_created ON customers(created_at);
CREATE INDEX IF NOT EXISTS idx_customers_active ON customers(is_active);
CREATE INDEX IF NOT EXISTS idx_customers_active_created ON customers(is_active, created_at);

-- Products table (500K rows)
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_brand ON products(brand_id);
CREATE INDEX IF NOT EXISTS idx_products_active ON products(is_active);
CREATE INDEX IF NOT EXISTS idx_products_active_price ON products(is_active, base_price);
CREATE UNIQUE INDEX IF NOT EXISTS idx_products_sku ON products(sku);

-- Product Reviews table (8M rows)
CREATE INDEX IF NOT EXISTS idx_reviews_product ON product_reviews(product_id);
CREATE INDEX IF NOT EXISTS idx_reviews_customer ON product_reviews(customer_id);
CREATE INDEX IF NOT EXISTS idx_reviews_product_rating ON product_reviews(product_id, rating);
CREATE INDEX IF NOT EXISTS idx_reviews_created ON product_reviews(created_at);

-- Customer Sessions table (50M rows)
CREATE INDEX IF NOT EXISTS idx_sessions_customer ON customer_sessions(customer_id);
CREATE INDEX IF NOT EXISTS idx_sessions_started ON customer_sessions(started_at);
CREATE INDEX IF NOT EXISTS idx_sessions_source_medium ON customer_sessions(utm_source, utm_medium);

-- Payments table (25M rows)
CREATE INDEX IF NOT EXISTS idx_payments_order ON payments(order_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(payment_status);
CREATE INDEX IF NOT EXISTS idx_payments_method_status ON payments(payment_method_id, payment_status);
CREATE INDEX IF NOT EXISTS idx_payments_processed ON payments(processed_at);

-- Shipments table
CREATE INDEX IF NOT EXISTS idx_shipments_order ON shipments(order_id);
CREATE INDEX IF NOT EXISTS idx_shipments_carrier ON shipments(carrier_id);
CREATE INDEX IF NOT EXISTS idx_shipments_status ON shipments(shipment_status);

-- Coupons table
CREATE INDEX IF NOT EXISTS idx_coupons_code ON coupons(coupon_code);
CREATE INDEX IF NOT EXISTS idx_coupons_dates ON coupons(start_date, end_date);

-- Marketing Campaigns
CREATE INDEX IF NOT EXISTS idx_campaigns_dates ON marketing_campaigns(start_date, end_date);
CREATE INDEX IF NOT EXISTS idx_campaigns_channel ON marketing_campaigns(channel);


-- ============================================================
-- PART 7: MONITORING SLOW QUERIES
-- ============================================================

-- Enable slow query log (MySQL)
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 1;  -- Log queries taking > 1 second
SET GLOBAL slow_query_log_file = '/var/log/mysql/slow-query.log';

-- View recent slow queries (Performance Schema)
SELECT 
    DIGEST_TEXT AS query_pattern,
    COUNT_STAR AS executions,
    ROUND(AVG_TIMER_WAIT/1000000000, 2) AS avg_ms,
    ROUND(MAX_TIMER_WAIT/1000000000, 2) AS max_ms,
    SUM_ROWS_EXAMINED AS total_rows_examined,
    SUM_ROWS_SENT AS total_rows_sent
FROM performance_schema.events_statements_summary_by_digest
WHERE SCHEMA_NAME = 'ecommerce'
  AND AVG_TIMER_WAIT > 1000000000  -- > 1 second
ORDER BY AVG_TIMER_WAIT DESC
LIMIT 20;


/*
============================================================
SUMMARY: EXPECTED PERFORMANCE IMPROVEMENTS
============================================================

| Query Type              | Before (sec) | After (sec) | Improvement |
|-------------------------|--------------|-------------|-------------|
| Monthly Revenue         | 45           | 0.3         | 150x        |
| Top Products            | 120          | 1.5         | 80x         |
| Customer CLV            | 180          | 2.0         | 90x         |
| Cohort Analysis         | 3600+        | 3.0         | 1000x+      |
| Product Reviews         | 45           | 0.5         | 90x         |
| Date Range Filter       | 30           | 0.1         | 300x        |
| Customer Order Lookup   | 60           | 0.05        | 1200x       |

Key Techniques:
1. B-Tree indexes on filter columns
2. Composite indexes with correct column order
3. Covering indexes to avoid table lookups
4. Query rewriting (CTEs vs correlated subqueries)
5. Summary tables for heavy aggregations
6. Proper join ordering
7. Regular ANALYZE TABLE for fresh statistics

============================================================
*/
