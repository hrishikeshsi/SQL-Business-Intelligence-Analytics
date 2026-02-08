-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Production Views: Reusable Business Intelligence Layer
-- ============================================================

/*
============================================================
WHY USE VIEWS IN PRODUCTION SYSTEMS?
============================================================

1. ABSTRACTION & SIMPLIFICATION
   - Hide complex JOIN logic from end users
   - Business analysts can query simple view names instead of writing complex SQL
   - Example: SELECT * FROM vw_monthly_sales vs 10-table JOIN

2. SECURITY & ACCESS CONTROL
   - Expose only specific columns (hide sensitive data like passwords, SSN)
   - Grant SELECT on views without granting access to underlying tables
   - Row-level security through WHERE clauses in views

3. CONSISTENCY & SINGLE SOURCE OF TRUTH
   - Business logic defined once, used everywhere
   - "Revenue" calculation is consistent across all reports
   - Changes to logic only need to happen in one place

4. PERFORMANCE (Materialized Views)
   - Some databases support materialized views (pre-computed)
   - Regular views don't store data but can use indexes on base tables
   - Can add indexes to materialized views for faster queries

5. BACKWARD COMPATIBILITY
   - When table schema changes, views can maintain old interface
   - Applications don't break when underlying tables are modified
   - Provides stable API for BI tools and dashboards

6. DOCUMENTATION
   - View names describe business concepts
   - Self-documenting data layer
   - Easier onboarding for new team members

============================================================
*/


-- ============================================================
-- 1. MONTHLY SALES SUMMARY VIEW
-- ============================================================
/*
PURPOSE:
Provides a comprehensive monthly snapshot of sales performance.
Used for: Executive dashboards, monthly reports, trend analysis.

USAGE:
SELECT * FROM vw_monthly_sales_summary ORDER BY year DESC, month DESC;
SELECT * FROM vw_monthly_sales_summary WHERE year = 2026;
*/

CREATE OR REPLACE VIEW vw_monthly_sales_summary AS
SELECT 
    -- Time dimensions
    YEAR(o.order_date) AS year,
    MONTH(o.order_date) AS month,
    DATE_FORMAT(o.order_date, '%Y-%m') AS year_month,
    DATE_FORMAT(o.order_date, '%M %Y') AS month_name,
    
    -- Order metrics
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(oi.quantity) AS total_units_sold,
    
    -- Revenue metrics
    ROUND(SUM(o.subtotal), 2) AS gross_revenue,
    ROUND(SUM(o.discount_amount), 2) AS total_discounts,
    ROUND(SUM(o.shipping_cost), 2) AS shipping_revenue,
    ROUND(SUM(o.tax_amount), 2) AS tax_collected,
    ROUND(SUM(o.total_amount), 2) AS net_revenue,
    
    -- Averages
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.customer_id), 2) AS revenue_per_customer,
    ROUND(AVG(oi.quantity), 2) AS avg_items_per_order,
    
    -- Order status breakdown
    COUNT(CASE WHEN o.order_status = 'delivered' THEN 1 END) AS delivered_orders,
    COUNT(CASE WHEN o.order_status = 'cancelled' THEN 1 END) AS cancelled_orders,
    COUNT(CASE WHEN o.order_status = 'refunded' THEN 1 END) AS refunded_orders,
    
    -- Fulfillment rate
    ROUND(
        COUNT(CASE WHEN o.order_status = 'delivered' THEN 1 END) * 100.0 / 
        NULLIF(COUNT(DISTINCT o.order_id), 0), 2
    ) AS fulfillment_rate_pct,
    
    -- New vs returning customers
    COUNT(DISTINCT CASE 
        WHEN o.order_date = (
            SELECT MIN(o2.order_date) 
            FROM orders o2 
            WHERE o2.customer_id = o.customer_id
        ) THEN o.customer_id 
    END) AS new_customers,
    
    -- Discount usage
    COUNT(CASE WHEN o.discount_amount > 0 THEN 1 END) AS orders_with_discount,
    ROUND(
        COUNT(CASE WHEN o.discount_amount > 0 THEN 1 END) * 100.0 / 
        NULLIF(COUNT(DISTINCT o.order_id), 0), 2
    ) AS discount_usage_pct

FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY 
    YEAR(o.order_date),
    MONTH(o.order_date),
    DATE_FORMAT(o.order_date, '%Y-%m'),
    DATE_FORMAT(o.order_date, '%M %Y');

/*
SAMPLE QUERY USAGE:

-- Get last 6 months performance
SELECT year_month, total_orders, net_revenue, avg_order_value
FROM vw_monthly_sales_summary
ORDER BY year_month DESC
LIMIT 6;

-- Compare year-over-year
SELECT 
    month,
    MAX(CASE WHEN year = 2025 THEN net_revenue END) AS revenue_2025,
    MAX(CASE WHEN year = 2026 THEN net_revenue END) AS revenue_2026
FROM vw_monthly_sales_summary
GROUP BY month;
*/


-- ============================================================
-- 2. MONTHLY SALES WITH GROWTH (Enhanced View)
-- ============================================================
/*
PURPOSE:
Adds month-over-month growth calculations to the monthly summary.
Useful for trend analysis and forecasting.
*/

CREATE OR REPLACE VIEW vw_monthly_sales_with_growth AS
SELECT 
    ms.*,
    -- Previous month metrics (using subquery since MySQL doesn't support window in views well)
    (
        SELECT ms2.net_revenue 
        FROM vw_monthly_sales_summary ms2 
        WHERE ms2.year_month = DATE_FORMAT(DATE_SUB(STR_TO_DATE(CONCAT(ms.year_month, '-01'), '%Y-%m-%d'), INTERVAL 1 MONTH), '%Y-%m')
    ) AS prev_month_revenue,
    
    -- Growth calculation
    ROUND(
        (ms.net_revenue - COALESCE((
            SELECT ms2.net_revenue 
            FROM vw_monthly_sales_summary ms2 
            WHERE ms2.year_month = DATE_FORMAT(DATE_SUB(STR_TO_DATE(CONCAT(ms.year_month, '-01'), '%Y-%m-%d'), INTERVAL 1 MONTH), '%Y-%m')
        ), 0)) * 100.0 / 
        NULLIF((
            SELECT ms2.net_revenue 
            FROM vw_monthly_sales_summary ms2 
            WHERE ms2.year_month = DATE_FORMAT(DATE_SUB(STR_TO_DATE(CONCAT(ms.year_month, '-01'), '%Y-%m-%d'), INTERVAL 1 MONTH), '%Y-%m')
        ), 0), 2
    ) AS revenue_growth_pct

FROM vw_monthly_sales_summary ms;


-- ============================================================
-- 3. TOP PRODUCTS BY REVENUE VIEW
-- ============================================================
/*
PURPOSE:
Ranks products by revenue contribution with detailed performance metrics.
Used for: Product strategy, inventory planning, merchandising decisions.

USAGE:
SELECT * FROM vw_top_products_by_revenue WHERE revenue_rank <= 10;
SELECT * FROM vw_top_products_by_revenue WHERE category_name = 'Electronics';
*/

CREATE OR REPLACE VIEW vw_top_products_by_revenue AS
SELECT 
    -- Product identification
    p.product_id,
    p.sku,
    p.product_name,
    
    -- Category and brand
    pc.category_name,
    COALESCE(pc_parent.category_name, pc.category_name) AS parent_category,
    b.brand_name,
    
    -- Pricing
    p.base_price AS current_price,
    p.cost_price,
    ROUND(p.base_price - COALESCE(p.cost_price, 0), 2) AS gross_margin_per_unit,
    ROUND((p.base_price - COALESCE(p.cost_price, 0)) * 100.0 / NULLIF(p.base_price, 0), 2) AS margin_pct,
    
    -- Sales metrics
    COUNT(DISTINCT oi.order_id) AS times_ordered,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.line_total), 2) AS total_revenue,
    ROUND(AVG(oi.unit_price), 2) AS avg_selling_price,
    ROUND(AVG(oi.discount_percent), 2) AS avg_discount_given,
    
    -- Profitability (estimated)
    ROUND(SUM(oi.quantity) * (p.base_price - COALESCE(p.cost_price, 0)), 2) AS estimated_gross_profit,
    
    -- Revenue contribution
    ROUND(
        SUM(oi.line_total) * 100.0 / 
        (SELECT SUM(line_total) FROM order_items), 2
    ) AS pct_of_total_revenue,
    
    -- Cumulative revenue percentage (for Pareto analysis)
    ROUND(
        SUM(SUM(oi.line_total)) OVER (ORDER BY SUM(oi.line_total) DESC) * 100.0 /
        (SELECT SUM(line_total) FROM order_items), 2
    ) AS cumulative_revenue_pct,
    
    -- Ranking
    RANK() OVER (ORDER BY SUM(oi.line_total) DESC) AS revenue_rank,
    RANK() OVER (ORDER BY SUM(oi.quantity) DESC) AS units_sold_rank,
    RANK() OVER (PARTITION BY pc.category_name ORDER BY SUM(oi.line_total) DESC) AS category_rank,
    
    -- Inventory status
    COALESCE(pi.quantity_in_stock, 0) AS current_stock,
    COALESCE(pi.quantity_reserved, 0) AS reserved_stock,
    COALESCE(pi.reorder_level, 0) AS reorder_level,
    CASE 
        WHEN COALESCE(pi.quantity_in_stock, 0) <= COALESCE(pi.reorder_level, 0) THEN 'LOW STOCK'
        WHEN COALESCE(pi.quantity_in_stock, 0) = 0 THEN 'OUT OF STOCK'
        ELSE 'IN STOCK'
    END AS stock_status,
    
    -- Time-based metrics
    MIN(o.order_date) AS first_sale_date,
    MAX(o.order_date) AS last_sale_date,
    DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_last_sale,
    
    -- Product status
    p.is_active

FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.order_status NOT IN ('cancelled', 'refunded')
LEFT JOIN product_categories pc ON p.category_id = pc.category_id
LEFT JOIN product_categories pc_parent ON pc.parent_category_id = pc_parent.category_id
LEFT JOIN brands b ON p.brand_id = b.brand_id
LEFT JOIN product_inventory pi ON p.product_id = pi.product_id
GROUP BY 
    p.product_id, p.sku, p.product_name, p.base_price, p.cost_price, p.is_active,
    pc.category_name, pc_parent.category_name, b.brand_name,
    pi.quantity_in_stock, pi.quantity_reserved, pi.reorder_level;

/*
SAMPLE QUERY USAGE:

-- Top 10 revenue generating products
SELECT product_name, total_revenue, revenue_rank, pct_of_total_revenue
FROM vw_top_products_by_revenue
WHERE revenue_rank <= 10
ORDER BY revenue_rank;

-- Products generating 80% of revenue (Pareto)
SELECT product_name, total_revenue, cumulative_revenue_pct
FROM vw_top_products_by_revenue
WHERE cumulative_revenue_pct <= 80
ORDER BY revenue_rank;

-- Low stock high performers (need reorder)
SELECT product_name, total_revenue, current_stock, stock_status
FROM vw_top_products_by_revenue
WHERE revenue_rank <= 20 AND stock_status = 'LOW STOCK';
*/


-- ============================================================
-- 4. TOP PRODUCTS BY CATEGORY VIEW
-- ============================================================
/*
PURPOSE:
Shows best-selling products within each category.
Useful for category managers and merchandising teams.
*/

CREATE OR REPLACE VIEW vw_top_products_by_category AS
SELECT 
    category_name,
    product_id,
    product_name,
    brand_name,
    total_units_sold,
    total_revenue,
    category_rank,
    CASE 
        WHEN category_rank = 1 THEN 'Category Leader'
        WHEN category_rank <= 3 THEN 'Top 3'
        WHEN category_rank <= 5 THEN 'Top 5'
        ELSE 'Other'
    END AS category_position
FROM vw_top_products_by_revenue
WHERE total_revenue > 0
ORDER BY category_name, category_rank;


-- ============================================================
-- 5. CUSTOMER PERFORMANCE METRICS VIEW
-- ============================================================
/*
PURPOSE:
360-degree view of each customer's value, behavior, and engagement.
Used for: Customer segmentation, CLV analysis, retention targeting.

USAGE:
SELECT * FROM vw_customer_performance WHERE customer_segment = 'VIP';
SELECT * FROM vw_customer_performance ORDER BY lifetime_value DESC LIMIT 100;
*/

CREATE OR REPLACE VIEW vw_customer_performance AS
SELECT 
    -- Customer identification
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    c.gender,
    
    -- Account age
    c.created_at AS signup_date,
    TIMESTAMPDIFF(DAY, c.created_at, CURRENT_DATE) AS customer_age_days,
    TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE) AS customer_age_months,
    
    -- Order metrics
    COALESCE(COUNT(DISTINCT o.order_id), 0) AS total_orders,
    COALESCE(SUM(oi.quantity), 0) AS total_items_purchased,
    
    -- Revenue metrics (CLV)
    ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS lifetime_value,
    ROUND(COALESCE(AVG(o.total_amount), 0), 2) AS avg_order_value,
    ROUND(COALESCE(MIN(o.total_amount), 0), 2) AS min_order_value,
    ROUND(COALESCE(MAX(o.total_amount), 0), 2) AS max_order_value,
    
    -- Frequency metrics
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_last_order,
    CASE 
        WHEN COUNT(o.order_id) > 1 
        THEN ROUND(DATEDIFF(MAX(o.order_date), MIN(o.order_date)) / (COUNT(o.order_id) - 1), 0)
        ELSE NULL 
    END AS avg_days_between_orders,
    
    -- Monthly value
    ROUND(
        COALESCE(SUM(o.total_amount), 0) / 
        NULLIF(TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE), 0), 2
    ) AS avg_monthly_value,
    
    -- Purchase frequency per month
    ROUND(
        COALESCE(COUNT(o.order_id), 0) / 
        NULLIF(TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE), 0), 3
    ) AS orders_per_month,
    
    -- Customer segmentation by orders
    CASE 
        WHEN COUNT(o.order_id) = 0 THEN 'Never Purchased'
        WHEN COUNT(o.order_id) = 1 THEN 'One-Time Buyer'
        WHEN COUNT(o.order_id) BETWEEN 2 AND 3 THEN 'Repeat Buyer'
        WHEN COUNT(o.order_id) BETWEEN 4 AND 6 THEN 'Frequent Buyer'
        ELSE 'VIP Customer'
    END AS customer_segment,
    
    -- Customer lifecycle stage
    CASE 
        WHEN COUNT(o.order_id) = 0 THEN 'Lead'
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 30 THEN 'Active'
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 60 THEN 'At Risk'
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 90 THEN 'Dormant'
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 180 THEN 'Churned'
        ELSE 'Lapsed'
    END AS lifecycle_stage,
    
    -- RFM components (for scoring)
    CASE 
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 30 THEN 5
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 60 THEN 4
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 90 THEN 3
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 180 THEN 2
        ELSE 1
    END AS recency_score,
    CASE 
        WHEN COUNT(o.order_id) >= 7 THEN 5
        WHEN COUNT(o.order_id) >= 5 THEN 4
        WHEN COUNT(o.order_id) >= 3 THEN 3
        WHEN COUNT(o.order_id) >= 2 THEN 2
        ELSE 1
    END AS frequency_score,
    CASE 
        WHEN SUM(o.total_amount) >= 2000 THEN 5
        WHEN SUM(o.total_amount) >= 1000 THEN 4
        WHEN SUM(o.total_amount) >= 500 THEN 3
        WHEN SUM(o.total_amount) >= 200 THEN 2
        ELSE 1
    END AS monetary_score,
    
    -- Discount behavior
    ROUND(
        COUNT(CASE WHEN o.discount_amount > 0 THEN 1 END) * 100.0 / 
        NULLIF(COUNT(o.order_id), 0), 2
    ) AS discount_usage_pct,
    ROUND(SUM(o.discount_amount), 2) AS total_discounts_received,
    
    -- Average shipping
    ROUND(AVG(o.shipping_cost), 2) AS avg_shipping_paid,
    
    -- Engagement (reviews)
    (SELECT COUNT(*) FROM product_reviews pr WHERE pr.customer_id = c.customer_id) AS reviews_written,
    (SELECT ROUND(AVG(rating), 2) FROM product_reviews pr WHERE pr.customer_id = c.customer_id) AS avg_rating_given,
    
    -- Account status
    c.is_active AS account_active

FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_status NOT IN ('cancelled', 'refunded')
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY 
    c.customer_id, c.first_name, c.last_name, c.email, c.phone, 
    c.gender, c.created_at, c.is_active;

/*
SAMPLE QUERY USAGE:

-- Top 20 customers by lifetime value
SELECT customer_name, lifetime_value, total_orders, customer_segment
FROM vw_customer_performance
ORDER BY lifetime_value DESC
LIMIT 20;

-- Customers at risk of churning (high value, dormant)
SELECT customer_name, email, lifetime_value, days_since_last_order
FROM vw_customer_performance
WHERE lifecycle_stage IN ('At Risk', 'Dormant')
AND lifetime_value > 500
ORDER BY lifetime_value DESC;

-- Customer segment distribution
SELECT customer_segment, COUNT(*) AS count, ROUND(AVG(lifetime_value), 2) AS avg_clv
FROM vw_customer_performance
GROUP BY customer_segment;
*/


-- ============================================================
-- 6. CUSTOMER RFM SCORE VIEW
-- ============================================================
/*
PURPOSE:
Calculates RFM (Recency, Frequency, Monetary) score for each customer.
Classic marketing segmentation technique.
*/

CREATE OR REPLACE VIEW vw_customer_rfm AS
SELECT 
    customer_id,
    customer_name,
    email,
    lifetime_value,
    days_since_last_order,
    total_orders,
    recency_score,
    frequency_score,
    monetary_score,
    -- Combined RFM score (concatenated)
    CONCAT(recency_score, frequency_score, monetary_score) AS rfm_score,
    -- RFM segment name
    CASE 
        WHEN recency_score >= 4 AND frequency_score >= 4 AND monetary_score >= 4 THEN 'Champions'
        WHEN recency_score >= 4 AND frequency_score >= 3 AND monetary_score >= 3 THEN 'Loyal Customers'
        WHEN recency_score >= 4 AND frequency_score <= 2 AND monetary_score <= 2 THEN 'New Customers'
        WHEN recency_score >= 3 AND frequency_score >= 3 AND monetary_score >= 4 THEN 'Potential Loyalists'
        WHEN recency_score <= 2 AND frequency_score >= 4 AND monetary_score >= 4 THEN 'At Risk Champions'
        WHEN recency_score <= 2 AND frequency_score >= 3 AND monetary_score >= 3 THEN 'At Risk'
        WHEN recency_score <= 2 AND frequency_score <= 2 AND monetary_score >= 3 THEN 'Hibernating'
        WHEN recency_score <= 2 AND frequency_score <= 2 AND monetary_score <= 2 THEN 'Lost'
        ELSE 'Other'
    END AS rfm_segment,
    -- Recommended action
    CASE 
        WHEN recency_score >= 4 AND frequency_score >= 4 THEN 'Reward loyalty, exclusive access'
        WHEN recency_score >= 4 AND frequency_score <= 2 THEN 'Onboard, encourage 2nd purchase'
        WHEN recency_score <= 2 AND frequency_score >= 3 THEN 'Win-back campaign, special offer'
        WHEN recency_score <= 2 AND frequency_score <= 2 AND monetary_score >= 3 THEN 'Reactivation email series'
        ELSE 'Standard nurture campaign'
    END AS recommended_action
FROM vw_customer_performance
WHERE total_orders > 0;


-- ============================================================
-- 7. DAILY SALES SUMMARY VIEW
-- ============================================================
/*
PURPOSE:
Daily aggregation for operational dashboards.
*/

CREATE OR REPLACE VIEW vw_daily_sales_summary AS
SELECT 
    DATE(o.order_date) AS sale_date,
    DAYNAME(o.order_date) AS day_of_week,
    COUNT(DISTINCT o.order_id) AS orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    ROUND(SUM(o.total_amount), 2) AS revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    SUM(oi.quantity) AS units_sold
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY DATE(o.order_date), DAYNAME(o.order_date);


-- ============================================================
-- 8. INVENTORY HEALTH VIEW
-- ============================================================
/*
PURPOSE:
Monitors stock levels and identifies products needing attention.
*/

CREATE OR REPLACE VIEW vw_inventory_health AS
SELECT 
    p.product_id,
    p.sku,
    p.product_name,
    pc.category_name,
    b.brand_name,
    pi.quantity_in_stock,
    pi.quantity_reserved,
    pi.quantity_in_stock - pi.quantity_reserved AS available_stock,
    pi.reorder_level,
    pi.reorder_quantity,
    pi.last_restocked_at,
    DATEDIFF(CURRENT_DATE, pi.last_restocked_at) AS days_since_restock,
    
    -- Stock status
    CASE 
        WHEN pi.quantity_in_stock = 0 THEN 'Out of Stock'
        WHEN pi.quantity_in_stock <= pi.reorder_level THEN 'Low Stock - Reorder Now'
        WHEN pi.quantity_in_stock <= pi.reorder_level * 1.5 THEN 'Medium Stock'
        ELSE 'Healthy Stock'
    END AS stock_status,
    
    -- Days of inventory (based on avg daily sales)
    ROUND(
        pi.quantity_in_stock / 
        NULLIF((
            SELECT SUM(oi2.quantity) / NULLIF(DATEDIFF(CURRENT_DATE, MIN(o2.order_date)), 0)
            FROM order_items oi2
            JOIN orders o2 ON oi2.order_id = o2.order_id
            WHERE oi2.product_id = p.product_id
            AND o2.order_status NOT IN ('cancelled', 'refunded')
        ), 0), 0
    ) AS days_of_inventory,
    
    p.is_active

FROM products p
LEFT JOIN product_inventory pi ON p.product_id = pi.product_id
LEFT JOIN product_categories pc ON p.category_id = pc.category_id
LEFT JOIN brands b ON p.brand_id = b.brand_id
WHERE p.is_active = TRUE;


-- ============================================================
-- 9. PAYMENT ANALYTICS VIEW
-- ============================================================
/*
PURPOSE:
Analyzes payment method preferences and success rates.
*/

CREATE OR REPLACE VIEW vw_payment_analytics AS
SELECT 
    pm.method_name AS payment_method,
    COUNT(*) AS total_transactions,
    COUNT(CASE WHEN p.payment_status = 'completed' THEN 1 END) AS successful_transactions,
    COUNT(CASE WHEN p.payment_status = 'failed' THEN 1 END) AS failed_transactions,
    COUNT(CASE WHEN p.payment_status = 'refunded' THEN 1 END) AS refunded_transactions,
    ROUND(SUM(CASE WHEN p.payment_status = 'completed' THEN p.amount ELSE 0 END), 2) AS total_processed,
    ROUND(AVG(CASE WHEN p.payment_status = 'completed' THEN p.amount END), 2) AS avg_transaction_amount,
    ROUND(
        COUNT(CASE WHEN p.payment_status = 'completed' THEN 1 END) * 100.0 / 
        NULLIF(COUNT(*), 0), 2
    ) AS success_rate_pct,
    ROUND(
        SUM(CASE WHEN p.payment_status = 'completed' THEN p.amount ELSE 0 END) * 100.0 /
        NULLIF((SELECT SUM(amount) FROM payments WHERE payment_status = 'completed'), 0), 2
    ) AS pct_of_total_revenue
FROM payments p
JOIN payment_methods pm ON p.payment_method_id = pm.payment_method_id
GROUP BY pm.method_name;


-- ============================================================
-- 10. EXECUTIVE DASHBOARD VIEW (Combined KPIs)
-- ============================================================
/*
PURPOSE:
Single view with all key metrics for executive reporting.
Designed for quick business health assessment.
*/

CREATE OR REPLACE VIEW vw_executive_dashboard AS
SELECT 
    -- Current period metrics (last 30 days)
    (SELECT COUNT(DISTINCT customer_id) FROM orders 
     WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
     AND order_status NOT IN ('cancelled', 'refunded')) AS active_customers_30d,
     
    (SELECT COUNT(*) FROM orders 
     WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
     AND order_status NOT IN ('cancelled', 'refunded')) AS orders_30d,
     
    (SELECT ROUND(SUM(total_amount), 2) FROM orders 
     WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
     AND order_status NOT IN ('cancelled', 'refunded')) AS revenue_30d,
     
    (SELECT ROUND(AVG(total_amount), 2) FROM orders 
     WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
     AND order_status NOT IN ('cancelled', 'refunded')) AS aov_30d,
    
    -- All-time metrics
    (SELECT COUNT(*) FROM customers) AS total_customers,
    (SELECT COUNT(*) FROM customers WHERE is_active = TRUE) AS active_accounts,
    (SELECT COUNT(*) FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')) AS total_orders,
    (SELECT ROUND(SUM(total_amount), 2) FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')) AS total_revenue,
    (SELECT ROUND(AVG(total_amount), 2) FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')) AS overall_aov,
    
    -- Customer health
    (SELECT COUNT(*) FROM vw_customer_performance WHERE lifecycle_stage = 'Active') AS active_customers,
    (SELECT COUNT(*) FROM vw_customer_performance WHERE lifecycle_stage = 'At Risk') AS at_risk_customers,
    (SELECT COUNT(*) FROM vw_customer_performance WHERE lifecycle_stage = 'Churned') AS churned_customers,
    
    -- Repeat rate
    (SELECT ROUND(
        COUNT(CASE WHEN total_orders >= 2 THEN 1 END) * 100.0 / COUNT(*), 2
    ) FROM vw_customer_performance WHERE total_orders > 0) AS repeat_rate_pct,
    
    -- Inventory alerts
    (SELECT COUNT(*) FROM vw_inventory_health WHERE stock_status = 'Out of Stock') AS out_of_stock_products,
    (SELECT COUNT(*) FROM vw_inventory_health WHERE stock_status = 'Low Stock - Reorder Now') AS low_stock_products,
    
    -- Pending orders
    (SELECT COUNT(*) FROM orders WHERE order_status = 'pending') AS pending_orders,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'processing') AS processing_orders;


/*
============================================================
VIEW NAMING CONVENTIONS USED:
============================================================

Prefix: vw_ (identifies as a view)

Categories:
- vw_monthly_*     : Monthly aggregated data
- vw_daily_*       : Daily aggregated data
- vw_customer_*    : Customer-centric views
- vw_product_*     : Product-centric views
- vw_top_*         : Ranked/top performer views
- vw_inventory_*   : Stock and inventory views
- vw_payment_*     : Payment and transaction views
- vw_executive_*   : High-level summary views

============================================================
BEST PRACTICES IMPLEMENTED:
============================================================

1. Descriptive column names (snake_case)
2. Calculated metrics with ROUND() for readability
3. NULL handling with COALESCE and NULLIF
4. Consistent date/time formatting
5. Business logic embedded (segments, stages)
6. Defensive coding (avoid division by zero)
7. Filter cancelled/refunded where appropriate

============================================================
*/
