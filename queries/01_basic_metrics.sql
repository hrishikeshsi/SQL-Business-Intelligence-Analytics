-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Basic Data Exploration Queries
-- ============================================================

-- ============================================================
-- 1. TOTAL CUSTOMERS
-- ============================================================
-- Count of all registered customers in the system

SELECT COUNT(*) AS total_customers
FROM customers;

/*
BUSINESS INSIGHT:
- Shows the size of your customer base
- Track this monthly to measure acquisition growth
- Compare with marketing spend to calculate Customer Acquisition Cost (CAC)
- A healthy e-commerce business should see consistent growth in this metric
*/

-- Active vs Inactive Customers
SELECT 
    is_active,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM customers
GROUP BY is_active;

/*
BUSINESS INSIGHT:
- High inactive rate may indicate churn problems
- Inactive customers are targets for re-engagement campaigns
- Industry benchmark: aim for <20% inactive customers
*/


-- ============================================================
-- 2. TOTAL ORDERS
-- ============================================================
-- Count of all orders placed

SELECT COUNT(*) AS total_orders
FROM orders;

/*
BUSINESS INSIGHT:
- Measures overall transaction volume
- More orders = more operational load (fulfillment, support)
- Compare year-over-year to track business growth
*/

-- Orders by Status
SELECT 
    order_status,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

/*
BUSINESS INSIGHT:
- 'pending' orders need attention - potential revenue at risk
- High 'cancelled' rate indicates checkout or inventory issues
- High 'refunded' rate signals product quality or description problems
- Target: >90% delivered, <3% cancelled, <2% refunded
*/


-- ============================================================
-- 3. TOTAL REVENUE
-- ============================================================
-- Sum of all completed order totals

SELECT 
    SUM(total_amount) AS total_revenue,
    CONCAT('$', FORMAT(SUM(total_amount), 2)) AS formatted_revenue
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded');

/*
BUSINESS INSIGHT:
- The most critical metric - actual money earned
- Excludes cancelled/refunded orders for accurate picture
- This is your "Gross Revenue" (before COGS and expenses)
- Track daily, weekly, monthly for trend analysis
*/

-- Revenue with Breakdown
SELECT 
    SUM(subtotal) AS gross_product_revenue,
    SUM(shipping_cost) AS shipping_revenue,
    SUM(tax_amount) AS tax_collected,
    SUM(discount_amount) AS discounts_given,
    SUM(total_amount) AS net_revenue
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded');

/*
BUSINESS INSIGHT:
- gross_product_revenue: what customers paid for products
- shipping_revenue: can be profit center or cost center
- discounts_given: monitor discount dependency (high = margin erosion)
- Target: discounts should be <10% of gross revenue
*/


-- ============================================================
-- 4. AVERAGE ORDER VALUE (AOV)
-- ============================================================
-- Average amount spent per order

SELECT 
    ROUND(AVG(total_amount), 2) AS average_order_value,
    ROUND(MIN(total_amount), 2) AS min_order,
    ROUND(MAX(total_amount), 2) AS max_order,
    ROUND(STDDEV(total_amount), 2) AS std_deviation
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded');

/*
BUSINESS INSIGHT:
- AOV is key profitability driver
- Higher AOV = more revenue per transaction = better margins
- Standard deviation shows order value consistency
- Strategies to increase AOV:
  * Product bundling
  * Free shipping thresholds
  * Cross-sell recommendations
  * Tiered discounts (spend more, save more)
- Industry benchmark: varies by niche, but aim for month-over-month growth
*/


-- ============================================================
-- 5. COMBINED DASHBOARD QUERY
-- ============================================================
-- All key metrics in one view

SELECT 
    (SELECT COUNT(*) FROM customers) AS total_customers,
    (SELECT COUNT(*) FROM customers WHERE is_active = TRUE) AS active_customers,
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'delivered') AS delivered_orders,
    (SELECT ROUND(SUM(total_amount), 2) FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')) AS total_revenue,
    (SELECT ROUND(AVG(total_amount), 2) FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')) AS avg_order_value,
    (SELECT COUNT(DISTINCT product_id) FROM products WHERE is_active = TRUE) AS active_products,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'pending') AS pending_orders;

/*
BUSINESS INSIGHT:
This "executive dashboard" query provides:
- Customer health: total vs active shows engagement
- Order funnel: total → delivered shows fulfillment efficiency
- Financial health: revenue and AOV show monetary performance
- Operational alerts: pending orders need immediate action
- Catalog health: active products available for sale

Run this daily for operational monitoring.
*/


-- ============================================================
-- 6. CUSTOMER METRICS
-- ============================================================

-- Customers Who Have Ordered vs Never Ordered
SELECT 
    CASE 
        WHEN o.customer_id IS NOT NULL THEN 'Has Ordered'
        ELSE 'Never Ordered'
    END AS customer_type,
    COUNT(DISTINCT c.customer_id) AS customer_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY CASE WHEN o.customer_id IS NOT NULL THEN 'Has Ordered' ELSE 'Never Ordered' END;

/*
BUSINESS INSIGHT:
- "Never Ordered" customers are leads, not customers yet
- Target them with first-purchase incentives
- High "Never Ordered" count means acquisition without conversion
- Goal: convert leads to buyers within 30 days of signup
*/

-- Orders Per Customer Distribution
SELECT 
    order_count,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY customer_id
) customer_orders
GROUP BY order_count
ORDER BY order_count;

/*
BUSINESS INSIGHT:
- Shows single vs repeat buyer distribution
- Healthy business: >30% of customers are repeat buyers
- Single-order customers are candidates for retention campaigns
- Repeat buyers are 5x cheaper to retain than acquire new ones
*/


-- ============================================================
-- 7. TIME-BASED BASIC METRICS
-- ============================================================

-- Orders and Revenue by Month
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*) AS orders,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(total_amount), 2) AS avg_order_value,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded')
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month DESC;

/*
BUSINESS INSIGHT:
- Identifies seasonal patterns and trends
- Month-over-month comparison shows growth trajectory
- Unique customers per month measures market reach
- Compare AOV across months to spot discount impact
*/

-- Orders by Day of Week
SELECT 
    DAYNAME(order_date) AS day_of_week,
    DAYOFWEEK(order_date) AS day_number,
    COUNT(*) AS orders,
    ROUND(SUM(total_amount), 2) AS revenue
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded')
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY day_number;

/*
BUSINESS INSIGHT:
- Identifies peak shopping days
- Schedule marketing campaigns on high-traffic days
- Staff customer support accordingly
- Flash sales on slower days to balance demand
*/


-- ============================================================
-- 8. PRODUCT METRICS
-- ============================================================

-- Product Catalog Summary
SELECT 
    COUNT(*) AS total_products,
    COUNT(CASE WHEN is_active = TRUE THEN 1 END) AS active_products,
    ROUND(AVG(base_price), 2) AS avg_price,
    ROUND(MIN(base_price), 2) AS min_price,
    ROUND(MAX(base_price), 2) AS max_price
FROM products;

/*
BUSINESS INSIGHT:
- Shows catalog size and price range
- Wide price range = serves multiple customer segments
- Inactive products may need removal or revival
*/


-- ============================================================
-- 9. PAYMENT METRICS
-- ============================================================

-- Payment Method Distribution
SELECT 
    pm.method_name,
    COUNT(*) AS transaction_count,
    ROUND(SUM(p.amount), 2) AS total_processed,
    ROUND(AVG(p.amount), 2) AS avg_transaction
FROM payments p
JOIN payment_methods pm ON p.payment_method_id = pm.payment_method_id
WHERE p.payment_status = 'completed'
GROUP BY pm.method_name
ORDER BY total_processed DESC;

/*
BUSINESS INSIGHT:
- Shows customer payment preferences
- High credit card usage = standard behavior
- Growing digital wallet usage (Apple/Google Pay) = mobile-first customers
- Ensure popular methods have lowest fees
*/


-- ============================================================
-- 10. QUICK HEALTH CHECK
-- ============================================================

-- Business KPIs Snapshot
SELECT 'Total Customers' AS metric, COUNT(*) AS value FROM customers
UNION ALL
SELECT 'Active Customers', COUNT(*) FROM customers WHERE is_active = TRUE
UNION ALL
SELECT 'Total Orders', COUNT(*) FROM orders
UNION ALL
SELECT 'Delivered Orders', COUNT(*) FROM orders WHERE order_status = 'delivered'
UNION ALL
SELECT 'Cancelled Orders', COUNT(*) FROM orders WHERE order_status = 'cancelled'
UNION ALL
SELECT 'Refunded Orders', COUNT(*) FROM orders WHERE order_status = 'refunded'
UNION ALL
SELECT 'Active Products', COUNT(*) FROM products WHERE is_active = TRUE
UNION ALL
SELECT 'Low Stock Products', COUNT(*) FROM product_inventory WHERE quantity_in_stock <= reorder_level;

/*
BUSINESS INSIGHT:
This vertical format is ideal for:
- Daily ops meetings
- Executive email summaries
- Dashboard API endpoints
- Quick anomaly detection (compare with previous day)
*/
