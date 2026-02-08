-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Power BI Dashboard Design: Visuals & SQL Queries
-- ============================================================

/*
============================================================
POWER BI INTEGRATION ARCHITECTURE
============================================================

Connection Methods:
1. DirectQuery: Real-time data, slower performance
2. Import Mode: Scheduled refresh, faster visuals (RECOMMENDED)
3. Composite: Mix of both for large datasets

Recommended Approach:
- Use SQL Views for complex logic
- Import aggregated data for dashboards
- Schedule refresh every 1-4 hours
- Use DirectQuery only for real-time metrics

============================================================
*/


-- ============================================================
-- DASHBOARD 1: EXECUTIVE OVERVIEW
-- Purpose: C-suite snapshot of business health
-- ============================================================

/*
VISUAL 1.1: KPI Cards (Top Row)
Type: Card Visual (4 cards)
Metrics: Revenue, Orders, Customers, AOV
*/

-- Revenue This Month
SELECT 
    ROUND(SUM(total_amount), 0) AS revenue_mtd
FROM orders
WHERE order_date >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
  AND order_status NOT IN ('cancelled', 'refunded');

-- Total Orders This Month
SELECT 
    COUNT(*) AS orders_mtd
FROM orders
WHERE order_date >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
  AND order_status NOT IN ('cancelled', 'refunded');

-- Active Customers (Ordered in last 30 days)
SELECT 
    COUNT(DISTINCT customer_id) AS active_customers
FROM orders
WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
  AND order_status NOT IN ('cancelled', 'refunded');

-- Average Order Value
SELECT 
    ROUND(AVG(total_amount), 2) AS aov
FROM orders
WHERE order_date >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
  AND order_status NOT IN ('cancelled', 'refunded');


/*
VISUAL 1.2: Revenue Trend (Line Chart)
Type: Line Chart
X-Axis: Month
Y-Axis: Revenue
Comparison: Current Year vs Previous Year
*/

SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    YEAR(order_date) AS year,
    ROUND(SUM(total_amount), 2) AS revenue
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded')
  AND order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 24 MONTH)
GROUP BY DATE_FORMAT(order_date, '%Y-%m'), YEAR(order_date)
ORDER BY month;


/*
VISUAL 1.3: Revenue by Category (Donut Chart)
Type: Donut Chart
Legend: Category Name
Values: Revenue
*/

SELECT 
    pc.category_name,
    ROUND(SUM(oi.line_total), 2) AS revenue,
    ROUND(SUM(oi.line_total) * 100.0 / SUM(SUM(oi.line_total)) OVER(), 2) AS pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN product_categories pc ON p.category_id = pc.category_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
  AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY pc.category_name
ORDER BY revenue DESC;


/*
VISUAL 1.4: Orders by Status (Stacked Bar Chart)
Type: Stacked Bar Chart
X-Axis: Month
Y-Axis: Order Count
Legend: Order Status (Delivered, Processing, Shipped, etc.)
*/

SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    order_status,
    COUNT(*) AS order_count
FROM orders
WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)
GROUP BY DATE_FORMAT(order_date, '%Y-%m'), order_status
ORDER BY month, order_status;


/*
VISUAL 1.5: Top 5 Products (Horizontal Bar Chart)
Type: Horizontal Bar Chart
Y-Axis: Product Name
X-Axis: Revenue
*/

SELECT 
    p.product_name,
    ROUND(SUM(oi.line_total), 2) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
  AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 5;


/*
VISUAL 1.6: Geographic Revenue (Map Visual)
Type: Filled Map or Bubble Map
Location: State/Country
Size/Color: Revenue
*/

SELECT 
    ca.state,
    ca.country,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(o.total_amount), 2) AS revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN customer_addresses ca ON c.customer_id = ca.customer_id AND ca.is_default = TRUE
WHERE o.order_status NOT IN ('cancelled', 'refunded')
  AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY ca.state, ca.country
ORDER BY revenue DESC;


/*
VISUAL 1.7: MoM Growth Gauge (Gauge Visual)
Type: Gauge
Value: Growth %
Min: -20%, Max: +50%, Target: 10%
*/

WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        SUM(total_amount) AS revenue
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
growth AS (
    SELECT 
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS prev_revenue
    FROM monthly_revenue
)
SELECT 
    month,
    ROUND((revenue - prev_revenue) * 100.0 / prev_revenue, 2) AS growth_pct
FROM growth
WHERE month = DATE_FORMAT(CURRENT_DATE, '%Y-%m');


-- ============================================================
-- DASHBOARD 2: SALES PERFORMANCE
-- Purpose: Detailed sales analysis for sales managers
-- ============================================================

/*
VISUAL 2.1: Daily Sales Trend (Area Chart)
Type: Area Chart with Trend Line
X-Axis: Date
Y-Axis: Revenue
*/

SELECT 
    DATE(order_date) AS sale_date,
    DAYNAME(order_date) AS day_name,
    COUNT(*) AS orders,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(total_amount), 2) AS aov
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded')
  AND order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 90 DAY)
GROUP BY DATE(order_date), DAYNAME(order_date)
ORDER BY sale_date;


/*
VISUAL 2.2: Sales by Day of Week (Column Chart)
Type: Clustered Column Chart
X-Axis: Day of Week (Mon-Sun)
Y-Axis: Average Revenue
*/

SELECT 
    DAYNAME(order_date) AS day_of_week,
    DAYOFWEEK(order_date) AS day_num,
    COUNT(*) AS total_orders,
    ROUND(AVG(total_amount), 2) AS avg_order_value,
    ROUND(SUM(total_amount) / COUNT(DISTINCT DATE(order_date)), 2) AS avg_daily_revenue
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded')
  AND order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY day_num;


/*
VISUAL 2.3: Sales by Hour (Heatmap)
Type: Matrix Visual (Heatmap)
Rows: Day of Week
Columns: Hour of Day
Values: Order Count (color intensity)
*/

SELECT 
    DAYNAME(order_date) AS day_of_week,
    DAYOFWEEK(order_date) AS day_num,
    HOUR(order_date) AS hour_of_day,
    COUNT(*) AS order_count,
    ROUND(SUM(total_amount), 2) AS revenue
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded')
  AND order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date), HOUR(order_date)
ORDER BY day_num, hour_of_day;


/*
VISUAL 2.4: Discount Impact Analysis (Combo Chart)
Type: Line and Clustered Column Chart
Columns: Orders with Discount
Line: Average Discount %
X-Axis: Month
*/

SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN discount_amount > 0 THEN 1 END) AS discounted_orders,
    ROUND(COUNT(CASE WHEN discount_amount > 0 THEN 1 END) * 100.0 / COUNT(*), 2) AS discount_pct,
    ROUND(AVG(CASE WHEN discount_amount > 0 THEN discount_amount END), 2) AS avg_discount,
    ROUND(SUM(discount_amount), 2) AS total_discount_given
FROM orders
WHERE order_status NOT IN ('cancelled', 'refunded')
  AND order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;


/*
VISUAL 2.5: Coupon Performance Table (Table Visual)
Type: Table with Conditional Formatting
Columns: Coupon Code, Times Used, Revenue Generated, Discount Given, ROI
*/

SELECT 
    cp.coupon_code,
    cp.discount_type,
    cp.discount_value,
    COUNT(DISTINCT o.order_id) AS times_used,
    ROUND(SUM(o.subtotal), 2) AS gross_revenue,
    ROUND(SUM(o.discount_amount), 2) AS discount_given,
    ROUND(SUM(o.total_amount), 2) AS net_revenue,
    ROUND((SUM(o.subtotal) - SUM(o.discount_amount)) / NULLIF(SUM(o.discount_amount), 0), 2) AS roi
FROM coupons cp
LEFT JOIN orders o ON o.coupon_id = cp.coupon_id
    AND o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY cp.coupon_id, cp.coupon_code, cp.discount_type, cp.discount_value
ORDER BY times_used DESC;


/*
VISUAL 2.6: Payment Method Distribution (Pie Chart)
Type: Pie Chart
Legend: Payment Method
Values: Transaction Count
*/

SELECT 
    pm.method_name,
    COUNT(*) AS transactions,
    ROUND(SUM(p.amount), 2) AS total_amount,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct
FROM payments p
JOIN payment_methods pm ON p.payment_method_id = pm.payment_method_id
WHERE p.payment_status = 'completed'
GROUP BY pm.method_name
ORDER BY transactions DESC;


-- ============================================================
-- DASHBOARD 3: CUSTOMER ANALYTICS
-- Purpose: Customer behavior and segmentation insights
-- ============================================================

/*
VISUAL 3.1: Customer Acquisition Trend (Line Chart)
Type: Line Chart
X-Axis: Month
Y-Axis: New Customers
*/

SELECT 
    DATE_FORMAT(created_at, '%Y-%m') AS signup_month,
    COUNT(*) AS new_customers
FROM customers
WHERE created_at >= DATE_SUB(CURRENT_DATE, INTERVAL 24 MONTH)
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY signup_month;


/*
VISUAL 3.2: Customer Segment Distribution (Pie Chart)
Type: Pie Chart / Donut Chart
Segments: VIP, Frequent, Repeat, One-Time, Never Purchased
*/

SELECT 
    CASE 
        WHEN order_count = 0 THEN 'Never Purchased'
        WHEN order_count = 1 THEN 'One-Time'
        WHEN order_count BETWEEN 2 AND 3 THEN 'Repeat'
        WHEN order_count BETWEEN 4 AND 6 THEN 'Frequent'
        ELSE 'VIP'
    END AS segment,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct
FROM (
    SELECT 
        c.customer_id,
        COUNT(o.order_id) AS order_count
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id
) customer_orders
GROUP BY segment
ORDER BY customers DESC;


/*
VISUAL 3.3: CLV Distribution (Histogram)
Type: Histogram / Column Chart
X-Axis: CLV Range ($0-100, $100-250, etc.)
Y-Axis: Customer Count
*/

SELECT 
    CASE 
        WHEN clv = 0 THEN '$0'
        WHEN clv < 100 THEN '$1-$99'
        WHEN clv < 250 THEN '$100-$249'
        WHEN clv < 500 THEN '$250-$499'
        WHEN clv < 1000 THEN '$500-$999'
        WHEN clv < 2000 THEN '$1000-$1999'
        ELSE '$2000+'
    END AS clv_range,
    COUNT(*) AS customers,
    ROUND(SUM(clv), 2) AS total_clv
FROM (
    SELECT 
        c.customer_id,
        COALESCE(SUM(o.total_amount), 0) AS clv
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id
) customer_clv
GROUP BY clv_range
ORDER BY MIN(clv);


/*
VISUAL 3.4: Customer Lifecycle Funnel (Funnel Chart)
Type: Funnel Chart
Stages: Total → Active → At Risk → Churned
*/

SELECT 
    'Total Customers' AS stage, 1 AS stage_order, COUNT(*) AS customers
FROM customers
UNION ALL
SELECT 
    'Made Purchase' AS stage, 2 AS stage_order, COUNT(DISTINCT customer_id)
FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')
UNION ALL
SELECT 
    'Active (30d)' AS stage, 3 AS stage_order, COUNT(DISTINCT customer_id)
FROM orders 
WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
  AND order_status NOT IN ('cancelled', 'refunded')
UNION ALL
SELECT 
    'Repeat Buyers' AS stage, 4 AS stage_order, COUNT(*)
FROM (
    SELECT customer_id, COUNT(*) AS orders
    FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY customer_id HAVING orders >= 2
) repeat_buyers
ORDER BY stage_order;


/*
VISUAL 3.5: Cohort Retention Matrix (Matrix Visual)
Type: Matrix with Conditional Formatting (Heatmap)
Rows: Cohort Month
Columns: Month 0, Month 1, Month 2, ...
Values: Retention % (color gradient)
*/

WITH cohorts AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m') AS cohort_month
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY customer_id
),
monthly_activity AS (
    SELECT 
        o.customer_id,
        c.cohort_month,
        DATE_FORMAT(o.order_date, '%Y-%m') AS activity_month,
        PERIOD_DIFF(
            EXTRACT(YEAR_MONTH FROM o.order_date),
            EXTRACT(YEAR_MONTH FROM STR_TO_DATE(CONCAT(c.cohort_month, '-01'), '%Y-%m-%d'))
        ) AS month_number
    FROM orders o
    JOIN cohorts c ON o.customer_id = c.customer_id
    WHERE o.order_status NOT IN ('cancelled', 'refunded')
)
SELECT 
    cohort_month,
    month_number,
    COUNT(DISTINCT customer_id) AS customers,
    ROUND(
        COUNT(DISTINCT customer_id) * 100.0 / 
        FIRST_VALUE(COUNT(DISTINCT customer_id)) OVER (PARTITION BY cohort_month ORDER BY month_number),
        1
    ) AS retention_pct
FROM monthly_activity
GROUP BY cohort_month, month_number
ORDER BY cohort_month, month_number;


/*
VISUAL 3.6: RFM Segment Scatter (Scatter Chart)
Type: Scatter Plot
X-Axis: Recency (Days Since Last Order)
Y-Axis: Monetary (Total Spend)
Size: Frequency (Order Count)
Color: RFM Segment
*/

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS recency_days,
    COUNT(o.order_id) AS frequency,
    ROUND(SUM(o.total_amount), 2) AS monetary,
    CASE 
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 30 
             AND COUNT(o.order_id) >= 5 
             AND SUM(o.total_amount) >= 1000 THEN 'Champions'
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) <= 60 
             AND COUNT(o.order_id) >= 3 THEN 'Loyal'
        WHEN DATEDIFF(CURRENT_DATE, MAX(o.order_date)) > 90 
             AND SUM(o.total_amount) >= 500 THEN 'At Risk'
        WHEN COUNT(o.order_id) = 1 THEN 'New'
        ELSE 'Other'
    END AS rfm_segment
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY monetary DESC;


/*
VISUAL 3.7: Top Customers Table (Table Visual)
Type: Table with Data Bars
Columns: Rank, Customer, Orders, CLV, Last Order, Segment
*/

SELECT 
    ROW_NUMBER() OVER (ORDER BY SUM(o.total_amount) DESC) AS rank_num,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.total_amount), 2) AS lifetime_value,
    MAX(o.order_date) AS last_order,
    DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_order
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY lifetime_value DESC
LIMIT 100;


-- ============================================================
-- DASHBOARD 4: PRODUCT PERFORMANCE
-- Purpose: Product analytics for merchandising team
-- ============================================================

/*
VISUAL 4.1: Product Revenue Treemap (Treemap)
Type: Treemap
Group: Category → Product
Size: Revenue
Color: Growth Rate
*/

SELECT 
    pc.category_name,
    p.product_name,
    ROUND(SUM(oi.line_total), 2) AS revenue,
    SUM(oi.quantity) AS units_sold,
    COUNT(DISTINCT oi.order_id) AS orders
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN product_categories pc ON p.category_id = pc.category_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
  AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY pc.category_name, p.product_id, p.product_name
ORDER BY revenue DESC;


/*
VISUAL 4.2: Category Performance (Bar Chart with Data Labels)
Type: Clustered Bar Chart
Y-Axis: Category
X-Axis: Revenue
Data Labels: Percentage
*/

SELECT 
    pc.category_name,
    ROUND(SUM(oi.line_total), 2) AS revenue,
    SUM(oi.quantity) AS units,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(SUM(oi.line_total) * 100.0 / SUM(SUM(oi.line_total)) OVER(), 2) AS revenue_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN product_categories pc ON p.category_id = pc.category_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY pc.category_name
ORDER BY revenue DESC;


/*
VISUAL 4.3: Product Ratings Distribution (Column Chart)
Type: Clustered Column Chart
X-Axis: Rating (1-5 stars)
Y-Axis: Review Count
*/

SELECT 
    rating,
    COUNT(*) AS review_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct
FROM product_reviews
GROUP BY rating
ORDER BY rating;


/*
VISUAL 4.4: Best vs Worst Rated Products (Dual Bar Chart)
Type: Two Horizontal Bar Charts (side by side)
Top 10 Best Rated | Top 10 Worst Rated
*/

-- Best Rated
SELECT 
    'Best Rated' AS category,
    p.product_name,
    ROUND(AVG(pr.rating), 2) AS avg_rating,
    COUNT(pr.review_id) AS review_count
FROM product_reviews pr
JOIN products p ON pr.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(pr.review_id) >= 5
ORDER BY avg_rating DESC, review_count DESC
LIMIT 10;

-- Worst Rated
SELECT 
    'Worst Rated' AS category,
    p.product_name,
    ROUND(AVG(pr.rating), 2) AS avg_rating,
    COUNT(pr.review_id) AS review_count
FROM product_reviews pr
JOIN products p ON pr.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(pr.review_id) >= 5
ORDER BY avg_rating ASC, review_count DESC
LIMIT 10;


/*
VISUAL 4.5: Price vs Sales Scatter (Scatter Plot)
Type: Scatter Chart
X-Axis: Product Price
Y-Axis: Units Sold
Size: Revenue
*/

SELECT 
    p.product_name,
    p.base_price AS price,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.line_total), 2) AS revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY p.product_id, p.product_name, p.base_price
ORDER BY units_sold DESC;


/*
VISUAL 4.6: Inventory Status (Gauge Cards)
Type: Multi-row Card with Gauges
Metrics: In Stock, Low Stock, Out of Stock counts
*/

SELECT 
    COUNT(CASE WHEN pi.quantity_in_stock > pi.reorder_level THEN 1 END) AS in_stock,
    COUNT(CASE WHEN pi.quantity_in_stock > 0 AND pi.quantity_in_stock <= pi.reorder_level THEN 1 END) AS low_stock,
    COUNT(CASE WHEN pi.quantity_in_stock = 0 THEN 1 END) AS out_of_stock,
    COUNT(*) AS total_products
FROM products p
LEFT JOIN product_inventory pi ON p.product_id = pi.product_id
WHERE p.is_active = TRUE;


/*
VISUAL 4.7: Stock Alert Table (Table Visual with Icons)
Type: Table with Conditional Formatting
Columns: SKU, Product, Stock, Reorder Level, Status (Icon)
Filter: Low Stock / Out of Stock only
*/

SELECT 
    p.sku,
    p.product_name,
    pc.category_name,
    COALESCE(pi.quantity_in_stock, 0) AS stock,
    COALESCE(pi.reorder_level, 0) AS reorder_level,
    CASE 
        WHEN COALESCE(pi.quantity_in_stock, 0) = 0 THEN 'Out of Stock'
        WHEN pi.quantity_in_stock <= pi.reorder_level THEN 'Low Stock'
        ELSE 'OK'
    END AS status,
    pi.last_restocked_at
FROM products p
LEFT JOIN product_inventory pi ON p.product_id = pi.product_id
LEFT JOIN product_categories pc ON p.category_id = pc.category_id
WHERE p.is_active = TRUE
  AND (COALESCE(pi.quantity_in_stock, 0) <= COALESCE(pi.reorder_level, 10))
ORDER BY pi.quantity_in_stock ASC;


-- ============================================================
-- DASHBOARD 5: OPERATIONS & FULFILLMENT
-- Purpose: Order fulfillment and logistics tracking
-- ============================================================

/*
VISUAL 5.1: Order Fulfillment Pipeline (Funnel Chart)
Type: Funnel Chart
Stages: Received → Processing → Shipped → Delivered
*/

SELECT 
    order_status,
    COUNT(*) AS order_count,
    ROUND(SUM(total_amount), 2) AS order_value
FROM orders
WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
GROUP BY order_status
ORDER BY FIELD(order_status, 'pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded');


/*
VISUAL 5.2: Delivery Time Distribution (Histogram)
Type: Histogram / Column Chart
X-Axis: Days to Deliver (1, 2, 3, 4, 5+)
Y-Axis: Order Count
*/

SELECT 
    CASE 
        WHEN DATEDIFF(s.delivered_at, o.order_date) <= 1 THEN '1 day'
        WHEN DATEDIFF(s.delivered_at, o.order_date) <= 2 THEN '2 days'
        WHEN DATEDIFF(s.delivered_at, o.order_date) <= 3 THEN '3 days'
        WHEN DATEDIFF(s.delivered_at, o.order_date) <= 5 THEN '4-5 days'
        WHEN DATEDIFF(s.delivered_at, o.order_date) <= 7 THEN '6-7 days'
        ELSE '7+ days'
    END AS delivery_time,
    COUNT(*) AS orders
FROM orders o
JOIN shipments s ON o.order_id = s.order_id
WHERE s.shipment_status = 'delivered'
  AND s.delivered_at IS NOT NULL
GROUP BY delivery_time
ORDER BY MIN(DATEDIFF(s.delivered_at, o.order_date));


/*
VISUAL 5.3: Carrier Performance (Table with Sparklines)
Type: Table with KPIs
Columns: Carrier, Shipments, Avg Delivery Days, On-Time %, Sparkline
*/

SELECT 
    sc.carrier_name,
    COUNT(*) AS total_shipments,
    ROUND(AVG(DATEDIFF(s.delivered_at, s.shipped_at)), 1) AS avg_delivery_days,
    ROUND(
        COUNT(CASE WHEN s.delivered_at <= s.estimated_delivery THEN 1 END) * 100.0 / 
        COUNT(CASE WHEN s.delivered_at IS NOT NULL THEN 1 END), 2
    ) AS on_time_pct,
    ROUND(SUM(s.shipping_cost), 2) AS total_shipping_cost
FROM shipments s
JOIN shipping_carriers sc ON s.carrier_id = sc.carrier_id
WHERE s.shipment_status = 'delivered'
GROUP BY sc.carrier_name
ORDER BY on_time_pct DESC;


/*
VISUAL 5.4: Pending Orders by Age (Stacked Bar Chart)
Type: 100% Stacked Bar Chart
X-Axis: Order Age (Today, 1-2 days, 3-5 days, 5+ days)
Legend: Order Status
*/

SELECT 
    CASE 
        WHEN DATEDIFF(CURRENT_DATE, order_date) = 0 THEN 'Today'
        WHEN DATEDIFF(CURRENT_DATE, order_date) BETWEEN 1 AND 2 THEN '1-2 days'
        WHEN DATEDIFF(CURRENT_DATE, order_date) BETWEEN 3 AND 5 THEN '3-5 days'
        ELSE '5+ days'
    END AS order_age,
    order_status,
    COUNT(*) AS orders
FROM orders
WHERE order_status IN ('pending', 'confirmed', 'processing')
GROUP BY order_age, order_status
ORDER BY MIN(DATEDIFF(CURRENT_DATE, order_date)), order_status;


/*
VISUAL 5.5: Return/Refund Rate (KPI Card + Trend)
Type: Card with Trend Arrow
Metric: Refund Rate %, Change from Last Month
*/

SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN order_status = 'refunded' THEN 1 END) AS refunded_orders,
    ROUND(
        COUNT(CASE WHEN order_status = 'refunded' THEN 1 END) * 100.0 / COUNT(*), 2
    ) AS refund_rate_pct
FROM orders
WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;


-- ============================================================
-- DASHBOARD 6: MARKETING & CAMPAIGNS
-- Purpose: Marketing ROI and campaign effectiveness
-- ============================================================

/*
VISUAL 6.1: Campaign Performance Table (Table Visual)
Type: Table with Conditional Formatting
Columns: Campaign, Spend, Revenue, Orders, ROI, ROAS
*/

SELECT 
    mc.campaign_name,
    mc.channel,
    mc.budget AS spend,
    COUNT(DISTINCT o.order_id) AS attributed_orders,
    ROUND(SUM(o.total_amount), 2) AS attributed_revenue,
    ROUND(SUM(o.total_amount) / NULLIF(mc.budget, 0), 2) AS roas,
    ROUND((SUM(o.total_amount) - mc.budget) / NULLIF(mc.budget, 0) * 100, 2) AS roi_pct
FROM marketing_campaigns mc
LEFT JOIN customer_sessions cs ON cs.utm_campaign = mc.campaign_name
LEFT JOIN orders o ON cs.customer_id = o.customer_id 
    AND o.order_date >= mc.start_date 
    AND o.order_date <= COALESCE(mc.end_date, CURRENT_DATE)
    AND o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY mc.campaign_id, mc.campaign_name, mc.channel, mc.budget
ORDER BY attributed_revenue DESC;


/*
VISUAL 6.2: Traffic Source Breakdown (Treemap)
Type: Treemap
Group: Source → Medium
Size: Sessions
Color: Conversion Rate
*/

SELECT 
    COALESCE(utm_source, 'Direct') AS source,
    COALESCE(utm_medium, 'none') AS medium,
    COUNT(*) AS sessions,
    COUNT(DISTINCT customer_id) AS unique_visitors,
    ROUND(
        COUNT(DISTINCT CASE WHEN session_id IN (
            SELECT DISTINCT cs2.session_id FROM customer_sessions cs2
            JOIN orders o ON cs2.customer_id = o.customer_id 
            WHERE o.order_status NOT IN ('cancelled', 'refunded')
        ) THEN session_id END) * 100.0 / COUNT(*), 2
    ) AS conversion_rate
FROM customer_sessions
WHERE started_at >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
GROUP BY utm_source, utm_medium
ORDER BY sessions DESC;


/*
VISUAL 6.3: Channel Revenue Attribution (Pie Chart)
Type: Pie Chart
Legend: Channel (Email, Social, Paid, Organic, Direct)
Values: Revenue
*/

SELECT 
    CASE 
        WHEN cs.utm_medium = 'email' THEN 'Email'
        WHEN cs.utm_medium IN ('cpc', 'ppc', 'paid') THEN 'Paid'
        WHEN cs.utm_medium IN ('social', 'facebook', 'instagram') THEN 'Social'
        WHEN cs.utm_medium = 'organic' THEN 'Organic'
        WHEN cs.utm_source IS NULL THEN 'Direct'
        ELSE 'Other'
    END AS channel,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(o.total_amount), 2) AS revenue
FROM customer_sessions cs
JOIN orders o ON cs.customer_id = o.customer_id
    AND DATE(o.order_date) = DATE(cs.started_at)
WHERE o.order_status NOT IN ('cancelled', 'refunded')
  AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY channel
ORDER BY revenue DESC;


/*
VISUAL 6.4: Marketing Spend vs Revenue (Dual Axis Line Chart)
Type: Line Chart with Two Y-Axes
X-Axis: Month
Left Y-Axis: Marketing Spend
Right Y-Axis: Revenue
*/

SELECT 
    DATE_FORMAT(mc.start_date, '%Y-%m') AS month,
    SUM(mc.budget) AS marketing_spend,
    (
        SELECT ROUND(SUM(o.total_amount), 2)
        FROM orders o
        WHERE DATE_FORMAT(o.order_date, '%Y-%m') = DATE_FORMAT(mc.start_date, '%Y-%m')
        AND o.order_status NOT IN ('cancelled', 'refunded')
    ) AS revenue
FROM marketing_campaigns mc
GROUP BY DATE_FORMAT(mc.start_date, '%Y-%m')
ORDER BY month;


-- ============================================================
-- DASHBOARD 7: REAL-TIME MONITORING
-- Purpose: Live operational dashboard (DirectQuery recommended)
-- ============================================================

/*
VISUAL 7.1: Live Order Counter (Card Visual)
Type: Big Number Card with Auto-Refresh
Metric: Orders Today
*/

SELECT 
    COUNT(*) AS orders_today,
    ROUND(SUM(total_amount), 2) AS revenue_today
FROM orders
WHERE DATE(order_date) = CURRENT_DATE
  AND order_status NOT IN ('cancelled', 'refunded');


/*
VISUAL 7.2: Orders by Hour - Today (Area Chart)
Type: Area Chart
X-Axis: Hour (0-23)
Y-Axis: Orders, Revenue
*/

SELECT 
    HOUR(order_date) AS hour,
    COUNT(*) AS orders,
    ROUND(SUM(total_amount), 2) AS revenue
FROM orders
WHERE DATE(order_date) = CURRENT_DATE
GROUP BY HOUR(order_date)
ORDER BY hour;


/*
VISUAL 7.3: Live Inventory Alerts (Table Visual)
Type: Table with Icons
Auto-refresh: 5 minutes
Filter: Critical items only
*/

SELECT 
    'CRITICAL' AS priority,
    p.sku,
    p.product_name,
    pi.quantity_in_stock AS stock,
    (SELECT SUM(oi.quantity) FROM order_items oi 
     JOIN orders o ON oi.order_id = o.order_id 
     WHERE oi.product_id = p.product_id 
     AND o.order_status IN ('pending', 'confirmed', 'processing')) AS pending_demand
FROM products p
JOIN product_inventory pi ON p.product_id = pi.product_id
WHERE pi.quantity_in_stock = 0
   OR pi.quantity_in_stock < (
       SELECT SUM(oi.quantity) FROM order_items oi 
       JOIN orders o ON oi.order_id = o.order_id 
       WHERE oi.product_id = p.product_id 
       AND o.order_status IN ('pending', 'confirmed', 'processing')
   );


/*
VISUAL 7.4: Payment Failure Alert (KPI Card)
Type: Card with Conditional Color
Red if > 5%, Yellow if > 2%, Green otherwise
*/

SELECT 
    COUNT(*) AS total_attempts,
    COUNT(CASE WHEN payment_status = 'failed' THEN 1 END) AS failed,
    ROUND(
        COUNT(CASE WHEN payment_status = 'failed' THEN 1 END) * 100.0 / COUNT(*), 2
    ) AS failure_rate_pct
FROM payments
WHERE processed_at >= DATE_SUB(NOW(), INTERVAL 1 HOUR);


-- ============================================================
-- POWER BI IMPLEMENTATION TIPS
-- ============================================================

/*
============================================================
1. DATA MODEL BEST PRACTICES
============================================================

Star Schema Design:
- FACT TABLES: orders, order_items, payments, customer_sessions
- DIMENSION TABLES: customers, products, categories, dates

Create a Date Dimension:
- Enables time intelligence (YTD, QTD, MTD, YoY)
- Pre-built calendar table with fiscal periods

Relationships:
- One-to-Many from dimensions to facts
- Single direction filtering (star schema)
- Avoid bidirectional unless necessary

============================================================
2. DAX MEASURES (Examples)
============================================================

-- Total Revenue
Total Revenue = SUM(orders[total_amount])

-- YoY Growth
YoY Growth = 
VAR CurrentYear = [Total Revenue]
VAR LastYear = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR(Dates[Date]))
RETURN DIVIDE(CurrentYear - LastYear, LastYear, 0)

-- Running Total
Running Total = CALCULATE([Total Revenue], FILTER(ALL(Dates), Dates[Date] <= MAX(Dates[Date])))

-- Customer Count
Unique Customers = DISTINCTCOUNT(orders[customer_id])

-- Average Order Value
AOV = DIVIDE([Total Revenue], COUNTROWS(orders), 0)

============================================================
3. PERFORMANCE OPTIMIZATION
============================================================

- Use aggregated views instead of raw tables
- Limit date ranges with parameters
- Use Import mode for historical data
- Use DirectQuery only for real-time dashboards
- Create composite models for large datasets
- Disable auto date/time to reduce model size

============================================================
4. REFRESH SCHEDULE
============================================================

Dashboard Type          | Refresh Frequency
------------------------|------------------
Executive Overview      | Every 4 hours
Sales Performance       | Every 1 hour
Customer Analytics      | Daily
Product Performance     | Daily
Operations              | Every 15 minutes
Real-time Monitoring    | DirectQuery (live)

============================================================
*/
