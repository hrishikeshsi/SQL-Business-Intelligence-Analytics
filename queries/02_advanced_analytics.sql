-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Advanced Analytics: CTEs and Window Functions
-- ============================================================

-- ============================================================
-- 1. MONTH-OVER-MONTH REVENUE GROWTH
-- ============================================================
/*
LOGIC BREAKDOWN:
Step 1: Aggregate revenue by month using CTE
Step 2: Use LAG() window function to get previous month's revenue
Step 3: Calculate growth rate as percentage change

WINDOW FUNCTION USED: LAG()
- LAG(column, offset) looks back 'offset' rows in the ordered result
- LAG(revenue, 1) gets the previous month's revenue
*/

WITH monthly_revenue AS (
    -- Step 1: Calculate total revenue per month
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        DATE_FORMAT(order_date, '%Y-%m-01') AS month_start,
        COUNT(*) AS total_orders,
        COUNT(DISTINCT customer_id) AS unique_customers,
        SUM(total_amount) AS revenue
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY DATE_FORMAT(order_date, '%Y-%m'), DATE_FORMAT(order_date, '%Y-%m-01')
),
revenue_with_growth AS (
    -- Step 2: Add previous month's revenue using LAG()
    SELECT 
        month,
        total_orders,
        unique_customers,
        revenue,
        LAG(revenue, 1) OVER (ORDER BY month_start) AS prev_month_revenue,
        LAG(total_orders, 1) OVER (ORDER BY month_start) AS prev_month_orders
    FROM monthly_revenue
)
-- Step 3: Calculate growth percentages
SELECT 
    month,
    total_orders,
    unique_customers,
    ROUND(revenue, 2) AS revenue,
    ROUND(prev_month_revenue, 2) AS prev_month_revenue,
    ROUND(revenue - COALESCE(prev_month_revenue, 0), 2) AS revenue_change,
    CASE 
        WHEN prev_month_revenue IS NULL THEN NULL
        WHEN prev_month_revenue = 0 THEN NULL
        ELSE ROUND(((revenue - prev_month_revenue) / prev_month_revenue) * 100, 2)
    END AS growth_rate_pct,
    -- Visual indicator
    CASE 
        WHEN prev_month_revenue IS NULL THEN '—'
        WHEN revenue > prev_month_revenue THEN '↑'
        WHEN revenue < prev_month_revenue THEN '↓'
        ELSE '→'
    END AS trend
FROM revenue_with_growth
ORDER BY month;

/*
SAMPLE OUTPUT:
+----------+-------------+------------------+----------+--------------------+----------------+-----------------+-------+
| month    | total_orders| unique_customers | revenue  | prev_month_revenue | revenue_change | growth_rate_pct | trend |
+----------+-------------+------------------+----------+--------------------+----------------+-----------------+-------+
| 2025-09  | 145         | 98               | 45230.50 | NULL               | 45230.50       | NULL            | —     |
| 2025-10  | 178         | 121              | 52180.75 | 45230.50           | 6950.25        | 15.37           | ↑     |
| 2025-11  | 312         | 189              | 98540.00 | 52180.75           | 46359.25       | 88.85           | ↑     |
| 2025-12  | 425         | 245              | 142350.25| 98540.00           | 43810.25       | 44.46           | ↑     |
| 2026-01  | 198         | 134              | 61230.80 | 142350.25          | -81119.45      | -56.98          | ↓     |
| 2026-02  | 87          | 62               | 28450.30 | 61230.80           | -32780.50      | -53.54          | ↓     |
+----------+-------------+------------------+----------+--------------------+----------------+-----------------+-------+

BUSINESS INSIGHT:
- Positive growth_rate_pct = business expanding
- Negative = contracting (investigate causes)
- Nov-Dec spike = holiday season
- Jan drop = post-holiday normalization
- Target: consistent 5-10% MoM growth
*/


-- ============================================================
-- 2. RUNNING TOTAL OF REVENUE (Cumulative Revenue)
-- ============================================================
/*
LOGIC BREAKDOWN:
Step 1: Get daily revenue
Step 2: Use SUM() with window frame to calculate cumulative sum
Step 3: Calculate what percentage of total revenue each day represents

WINDOW FUNCTION USED: SUM() OVER()
- SUM(column) OVER (ORDER BY date) creates a running total
- The window frame defaults to ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
*/

WITH daily_revenue AS (
    -- Step 1: Aggregate revenue by day
    SELECT 
        DATE(order_date) AS order_day,
        COUNT(*) AS orders,
        SUM(total_amount) AS daily_revenue
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY DATE(order_date)
)
-- Step 2 & 3: Calculate running total and cumulative percentage
SELECT 
    order_day,
    orders,
    ROUND(daily_revenue, 2) AS daily_revenue,
    -- Running total: sum of all revenue from start up to current row
    ROUND(
        SUM(daily_revenue) OVER (
            ORDER BY order_day 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS running_total,
    -- 7-day moving average for trend smoothing
    ROUND(
        AVG(daily_revenue) OVER (
            ORDER BY order_day 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg_7day,
    -- Cumulative percentage of total
    ROUND(
        SUM(daily_revenue) OVER (ORDER BY order_day) * 100.0 / 
        SUM(daily_revenue) OVER (), 2
    ) AS cumulative_pct
FROM daily_revenue
ORDER BY order_day;

/*
SAMPLE OUTPUT:
+------------+--------+---------------+---------------+-----------------+----------------+
| order_day  | orders | daily_revenue | running_total | moving_avg_7day | cumulative_pct |
+------------+--------+---------------+---------------+-----------------+----------------+
| 2026-01-17 | 1      | 1473.75       | 1473.75       | 1473.75         | 3.21           |
| 2026-01-18 | 1      | 212.14        | 1685.89       | 842.95          | 3.67           |
| 2026-01-19 | 1      | 305.56        | 1991.45       | 663.82          | 4.34           |
| 2026-01-20 | 1      | 786.00        | 2777.45       | 694.36          | 6.05           |
| ...        | ...    | ...           | ...           | ...             | ...            |
| 2026-02-08 | 2      | 1522.87       | 45890.23      | 1423.56         | 100.00         |
+------------+--------+---------------+---------------+-----------------+----------------+

BUSINESS INSIGHT:
- running_total shows cumulative revenue growth trajectory
- moving_avg_7day smooths daily fluctuations to show true trend
- cumulative_pct helps identify when you hit revenue milestones
- Use for: monthly targets, forecasting, investor reporting
*/


-- ============================================================
-- 2B. RUNNING TOTAL BY MONTH (More Common Use Case)
-- ============================================================

WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        SUM(total_amount) AS monthly_revenue
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT 
    month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (ORDER BY month), 2
    ) AS ytd_revenue,  -- Year-to-date running total
    ROUND(
        AVG(monthly_revenue) OVER (ORDER BY month), 2
    ) AS avg_monthly_to_date,
    -- Running order count
    ROW_NUMBER() OVER (ORDER BY month) AS month_number
FROM monthly_revenue
ORDER BY month;

/*
BUSINESS INSIGHT:
- ytd_revenue: tracks progress toward annual revenue goals
- avg_monthly_to_date: normalizes for seasonality
- Useful for quarterly business reviews
*/


-- ============================================================
-- 3. RANK TOP CUSTOMERS BY SPENDING
-- ============================================================
/*
LOGIC BREAKDOWN:
Step 1: Calculate total spending per customer
Step 2: Use RANK(), DENSE_RANK(), or ROW_NUMBER() to assign rankings
Step 3: Calculate percentage of total revenue and cumulative percentage

WINDOW FUNCTIONS USED:
- RANK(): Assigns same rank for ties, skips next (1,2,2,4)
- DENSE_RANK(): Assigns same rank for ties, no gaps (1,2,2,3)
- ROW_NUMBER(): Unique number for each row (1,2,3,4)
- PERCENT_RANK(): Relative position as percentage (0 to 1)
- NTILE(n): Divides into n equal groups
*/

WITH customer_spending AS (
    -- Step 1: Calculate total spending per customer
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.email,
        c.created_at AS customer_since,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(o.total_amount) AS total_spent,
        AVG(o.total_amount) AS avg_order_value,
        MAX(o.order_date) AS last_order_date,
        DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_last_order
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.created_at
),
ranked_customers AS (
    -- Step 2: Apply ranking functions
    SELECT 
        customer_id,
        customer_name,
        email,
        total_orders,
        ROUND(total_spent, 2) AS total_spent,
        ROUND(avg_order_value, 2) AS avg_order_value,
        last_order_date,
        days_since_last_order,
        -- Different ranking methods
        ROW_NUMBER() OVER (ORDER BY total_spent DESC) AS spending_rank,
        RANK() OVER (ORDER BY total_spent DESC) AS spending_rank_with_ties,
        DENSE_RANK() OVER (ORDER BY total_spent DESC) AS dense_spending_rank,
        -- Percentile ranking (0 = lowest, 1 = highest)
        ROUND(PERCENT_RANK() OVER (ORDER BY total_spent) * 100, 2) AS spending_percentile,
        -- Divide customers into 10 equal groups (deciles)
        NTILE(10) OVER (ORDER BY total_spent DESC) AS spending_decile,
        -- What % of total revenue this customer represents
        ROUND(total_spent * 100.0 / SUM(total_spent) OVER (), 2) AS pct_of_total_revenue
    FROM customer_spending
)
-- Step 3: Final output with cumulative percentage
SELECT 
    spending_rank,
    customer_name,
    email,
    total_orders,
    total_spent,
    avg_order_value,
    days_since_last_order,
    pct_of_total_revenue,
    -- Cumulative percentage (shows Pareto distribution)
    ROUND(
        SUM(pct_of_total_revenue) OVER (ORDER BY spending_rank), 2
    ) AS cumulative_revenue_pct,
    spending_percentile,
    -- Customer tier based on decile
    CASE spending_decile
        WHEN 1 THEN 'VIP (Top 10%)'
        WHEN 2 THEN 'Premium (Top 20%)'
        WHEN 3 THEN 'Gold (Top 30%)'
        WHEN 4 THEN 'Silver (Top 40%)'
        ELSE 'Standard'
    END AS customer_tier
FROM ranked_customers
ORDER BY spending_rank
LIMIT 20;

/*
SAMPLE OUTPUT:
+-------+------------------+---------------------------+--------+------------+-------+------+----------+-----------+--------+-----------------+
| rank  | customer_name    | email                     | orders | total_spent| AOV   | days | pct_rev  | cum_pct   | %ile   | customer_tier   |
+-------+------------------+---------------------------+--------+------------+-------+------+----------+-----------+--------+-----------------+
| 1     | Christopher Miller| chris.miller@email.com   | 1      | 2056.74    | 2056.74| 3   | 13.51    | 13.51     | 97.96  | VIP (Top 10%)   |
| 2     | John Smith       | john.smith@email.com      | 2      | 1670.22    | 835.11 | 0   | 10.97    | 24.48     | 95.92  | VIP (Top 10%)   |
| 3     | Benjamin Carter  | benjamin.carter@email.com | 1      | 1473.75    | 1473.75| 22  | 9.68     | 34.16     | 93.88  | Premium (Top 20%)|
| 4     | Zachary Wright   | zachary.wright@email.com  | 1      | 1277.25    | 1277.25| 13  | 8.39     | 42.55     | 91.84  | Premium (Top 20%)|
| 5     | Joshua Anderson  | joshua.anderson@email.com | 1      | 1080.75    | 1080.75| 8   | 7.10     | 49.65     | 89.80  | Gold (Top 30%)  |
+-------+------------------+---------------------------+--------+------------+-------+------+----------+-----------+--------+-----------------+

BUSINESS INSIGHT:
- Pareto Principle: Often 20% of customers generate 80% of revenue
- VIP tier customers deserve special treatment (dedicated support, early access)
- cumulative_revenue_pct shows revenue concentration
- days_since_last_order identifies at-risk VIPs for retention outreach
- Use tiers for targeted marketing and loyalty programs
*/


-- ============================================================
-- 4. CUSTOMER LIFETIME VALUE (CLV) RANKING
-- ============================================================
/*
Advanced customer analysis combining:
- Total spending (historical value)
- Purchase frequency (engagement)
- Recency (active vs churned)
- Customer tenure
*/

WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        -- Tenure in months
        TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE) AS tenure_months,
        -- Order metrics
        COUNT(o.order_id) AS total_orders,
        SUM(o.total_amount) AS total_revenue,
        AVG(o.total_amount) AS avg_order_value,
        -- Recency
        MAX(o.order_date) AS last_order,
        DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_order,
        -- Frequency (orders per month)
        COUNT(o.order_id) / NULLIF(TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE), 0) AS orders_per_month
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, c.first_name, c.last_name, c.created_at
)
SELECT 
    customer_id,
    customer_name,
    tenure_months,
    COALESCE(total_orders, 0) AS total_orders,
    ROUND(COALESCE(total_revenue, 0), 2) AS total_revenue,
    ROUND(COALESCE(avg_order_value, 0), 2) AS avg_order_value,
    days_since_order,
    ROUND(COALESCE(orders_per_month, 0), 2) AS orders_per_month,
    -- CLV Score (weighted combination)
    ROUND(
        COALESCE(total_revenue, 0) * 0.4 +                    -- 40% weight: historical value
        COALESCE(orders_per_month, 0) * 100 * 0.3 +           -- 30% weight: frequency
        (1.0 / NULLIF(days_since_order + 1, 0)) * 1000 * 0.3, -- 30% weight: recency
        2
    ) AS clv_score,
    -- Rank by CLV score
    RANK() OVER (
        ORDER BY 
            COALESCE(total_revenue, 0) * 0.4 + 
            COALESCE(orders_per_month, 0) * 100 * 0.3 + 
            (1.0 / NULLIF(days_since_order + 1, 0)) * 1000 * 0.3 
        DESC
    ) AS clv_rank
FROM customer_metrics
ORDER BY clv_rank
LIMIT 15;

/*
BUSINESS INSIGHT:
- CLV score balances historical value with recent engagement
- High revenue but low recency = at-risk customer needing re-engagement
- High frequency + recent = loyal customer, maintain relationship
- Use for: personalized marketing, retention prioritization
*/


-- ============================================================
-- 5. REVENUE RANKING BY PRODUCT CATEGORY
-- ============================================================

WITH category_sales AS (
    SELECT 
        pc.category_id,
        pc.category_name,
        pc.parent_category_id,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(oi.quantity) AS units_sold,
        SUM(oi.line_total) AS revenue
    FROM product_categories pc
    JOIN products p ON pc.category_id = p.category_id
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY pc.category_id, pc.category_name, pc.parent_category_id
)
SELECT 
    category_name,
    orders,
    units_sold,
    ROUND(revenue, 2) AS revenue,
    -- Ranking within all categories
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
    -- Percentage of total revenue
    ROUND(revenue * 100.0 / SUM(revenue) OVER (), 2) AS pct_of_revenue,
    -- Cumulative percentage
    ROUND(
        SUM(revenue) OVER (ORDER BY revenue DESC) * 100.0 / SUM(revenue) OVER (), 2
    ) AS cumulative_pct
FROM category_sales
ORDER BY revenue_rank;

/*
BUSINESS INSIGHT:
- Identifies best-performing categories for investment
- Categories in top 3 driving most revenue - protect and grow
- Low-performing categories: optimize or deprecate
- cumulative_pct shows category concentration
*/


-- ============================================================
-- 6. ORDER VALUE QUARTILE ANALYSIS
-- ============================================================

WITH order_quartiles AS (
    SELECT 
        order_id,
        order_number,
        customer_id,
        total_amount,
        -- Assign quartile (1=lowest 25%, 4=highest 25%)
        NTILE(4) OVER (ORDER BY total_amount) AS value_quartile,
        -- Percentile within all orders
        PERCENT_RANK() OVER (ORDER BY total_amount) AS percentile_rank
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
)
SELECT 
    value_quartile,
    CASE value_quartile
        WHEN 1 THEN 'Low Value (0-25%)'
        WHEN 2 THEN 'Medium-Low (25-50%)'
        WHEN 3 THEN 'Medium-High (50-75%)'
        WHEN 4 THEN 'High Value (75-100%)'
    END AS quartile_name,
    COUNT(*) AS order_count,
    ROUND(MIN(total_amount), 2) AS min_order_value,
    ROUND(MAX(total_amount), 2) AS max_order_value,
    ROUND(AVG(total_amount), 2) AS avg_order_value,
    ROUND(SUM(total_amount), 2) AS total_revenue,
    ROUND(SUM(total_amount) * 100.0 / SUM(SUM(total_amount)) OVER (), 2) AS pct_of_revenue
FROM order_quartiles
GROUP BY value_quartile
ORDER BY value_quartile;

/*
SAMPLE OUTPUT:
+----------+----------------------+-------+--------+--------+--------+----------+-------------+
| quartile | quartile_name        | count | min    | max    | avg    | revenue  | pct_revenue |
+----------+----------------------+-------+--------+--------+--------+----------+-------------+
| 1        | Low Value (0-25%)    | 7     | 103.91 | 203.49 | 165.32 | 1157.21  | 7.60        |
| 2        | Medium-Low (25-50%)  | 7     | 227.34 | 422.45 | 315.67 | 2209.72  | 14.52       |
| 3        | Medium-High (50-75%) | 7     | 432.99 | 638.60 | 528.45 | 3699.15  | 24.30       |
| 4        | High Value (75-100%) | 7     | 786.00 | 2056.74| 1162.38| 8136.65  | 53.45       |
+----------+----------------------+-------+--------+--------+--------+----------+-------------+

BUSINESS INSIGHT:
- High value quartile (top 25% of orders) typically generates 50%+ of revenue
- Focus on upselling Medium-High to High Value
- Low Value quartile: candidates for cross-sell, bundling
*/


-- ============================================================
-- 7. COMPARATIVE PERIOD ANALYSIS (This Month vs Last Month)
-- ============================================================

WITH current_month AS (
    SELECT 
        COUNT(*) AS orders,
        COUNT(DISTINCT customer_id) AS customers,
        SUM(total_amount) AS revenue,
        AVG(total_amount) AS aov
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    AND DATE_FORMAT(order_date, '%Y-%m') = DATE_FORMAT(CURRENT_DATE, '%Y-%m')
),
previous_month AS (
    SELECT 
        COUNT(*) AS orders,
        COUNT(DISTINCT customer_id) AS customers,
        SUM(total_amount) AS revenue,
        AVG(total_amount) AS aov
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    AND DATE_FORMAT(order_date, '%Y-%m') = DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL 1 MONTH), '%Y-%m')
)
SELECT 
    'Orders' AS metric,
    cm.orders AS current_month,
    pm.orders AS previous_month,
    cm.orders - pm.orders AS difference,
    ROUND((cm.orders - pm.orders) * 100.0 / NULLIF(pm.orders, 0), 2) AS growth_pct
FROM current_month cm, previous_month pm
UNION ALL
SELECT 
    'Customers',
    cm.customers,
    pm.customers,
    cm.customers - pm.customers,
    ROUND((cm.customers - pm.customers) * 100.0 / NULLIF(pm.customers, 0), 2)
FROM current_month cm, previous_month pm
UNION ALL
SELECT 
    'Revenue',
    ROUND(cm.revenue, 0),
    ROUND(pm.revenue, 0),
    ROUND(cm.revenue - pm.revenue, 0),
    ROUND((cm.revenue - pm.revenue) * 100.0 / NULLIF(pm.revenue, 0), 2)
FROM current_month cm, previous_month pm
UNION ALL
SELECT 
    'AOV',
    ROUND(cm.aov, 2),
    ROUND(pm.aov, 2),
    ROUND(cm.aov - pm.aov, 2),
    ROUND((cm.aov - pm.aov) * 100.0 / NULLIF(pm.aov, 0), 2)
FROM current_month cm, previous_month pm;

/*
BUSINESS INSIGHT:
- Quick comparison for monthly business reviews
- Positive growth_pct across all metrics = healthy business
- If orders up but revenue down = AOV problem (more discounts?)
- If customers up but orders same = new customers not converting
*/
