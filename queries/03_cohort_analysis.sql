-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Cohort Analysis: Customer Retention & Lifetime Value
-- ============================================================

-- ============================================================
-- 1. BASIC COHORT TABLE
-- ============================================================
/*
COHORT ANALYSIS LOGIC:
Step 1: Define cohort = signup month of customer
Step 2: For each customer, track when they made purchases
Step 3: Calculate "months since signup" for each purchase
Step 4: Create matrix showing retention by cohort and age

This helps answer:
- How many customers from Jan cohort made purchases in Feb, Mar, Apr, etc?
- Which cohort has the best retention?
- When do customers typically churn?
*/

-- Basic structure: Customers and their first purchase
WITH customer_cohorts AS (
    -- Identify signup month and first purchase date for each customer
    SELECT 
        c.customer_id,
        DATE_FORMAT(c.created_at, '%Y-%m') AS signup_cohort,
        DATE_FORMAT(c.created_at, '%Y-%m-01') AS cohort_month,
        MIN(o.order_date) AS first_purchase_date,
        MAX(o.order_date) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS total_purchases,
        SUM(o.total_amount) AS lifetime_value
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, DATE_FORMAT(c.created_at, '%Y-%m'), DATE_FORMAT(c.created_at, '%Y-%m-01')
)
SELECT 
    signup_cohort,
    COUNT(*) AS cohort_size,
    ROUND(COUNT(CASE WHEN first_purchase_date IS NOT NULL THEN 1 END) * 100.0 / 
        COUNT(*), 2) AS conversion_rate_pct,
    COUNT(CASE WHEN first_purchase_date IS NOT NULL THEN 1 END) AS customers_with_orders,
    COUNT(CASE WHEN total_purchases > 1 THEN 1 END) AS repeat_customers,
    ROUND(COUNT(CASE WHEN total_purchases > 1 THEN 1 END) * 100.0 / 
        COUNT(CASE WHEN first_purchase_date IS NOT NULL THEN 1 END), 2) AS repeat_rate_pct,
    ROUND(SUM(lifetime_value), 2) AS cohort_lifetime_value,
    ROUND(AVG(lifetime_value), 2) AS avg_clv
FROM customer_cohorts
GROUP BY signup_cohort
ORDER BY signup_cohort;

/*
SAMPLE OUTPUT:
+-----------+----------+----------+----------+----------+----------+-----+-----+
| cohort    | size     | conv%    | with     | repeat   | repeat%  | CLV | avg |
+-----------+----------+----------+----------+----------+----------+-----+-----+
| 2025-09   | 8        | 75.00    | 6        | 1        | 16.67    | 45k | 7.5k|
| 2025-10   | 12       | 83.33    | 10       | 3        | 30.00    | 65k | 6.5k|
| 2025-11   | 15       | 93.33    | 14       | 11       | 78.57    | 132k| 9.4k|
| 2025-12   | 18       | 88.89    | 16       | 12       | 75.00    | 156k| 9.7k|
| 2026-01   | 34       | 44.12    | 15       | 4        | 26.67    | 52k | 3.5k|
| 2026-02   | 50       | 20.00    | 10       | 1        | 10.00    | 15k | 1.5k|
+-----------+----------+----------+----------+----------+----------+-----+-----+

BUSINESS INSIGHT:
- Nov-Dec cohorts have 75%+ repeat rate = strong product-market fit
- Jan-Feb cohorts low (early in lifecycle, not enough time)
- Repeat rate > 30% is healthy benchmark
- Nov-Dec CLV 2x higher than Jan = seasonal variations
*/


-- ============================================================
-- 2. COHORT RETENTION MATRIX
-- ============================================================
/*
Classic cohort retention table showing:
- Rows: signup cohorts
- Columns: months since signup (0, 1, 2, 3...)
- Values: % of customers active that month

This is the most visual way to understand retention patterns
*/

WITH customer_cohort_data AS (
    -- Step 1: Get customer signup cohort and purchase activity
    SELECT 
        c.customer_id,
        DATE_FORMAT(c.created_at, '%Y-%m') AS signup_cohort,
        DATE_FORMAT(c.created_at, '%Y-%m-01') AS cohort_date,
        DATE_FORMAT(o.order_date, '%Y-%m') AS purchase_month,
        -- Calculate months since signup
        TIMESTAMPDIFF(MONTH, DATE_FORMAT(c.created_at, '%Y-%m-01'), 
                      DATE_FORMAT(o.order_date, '%Y-%m-01')) AS months_since_signup
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
),
cohort_size AS (
    -- Step 2: Count customers per cohort
    SELECT 
        signup_cohort,
        COUNT(DISTINCT customer_id) AS cohort_users
    FROM customer_cohort_data
    WHERE purchase_month IS NULL OR months_since_signup IS NOT NULL
    GROUP BY signup_cohort
),
cohort_activity AS (
    -- Step 3: Count active users per cohort per month
    SELECT 
        signup_cohort,
        months_since_signup,
        COUNT(DISTINCT customer_id) AS active_users
    FROM customer_cohort_data
    WHERE purchase_month IS NOT NULL
    GROUP BY signup_cohort, months_since_signup
)
-- Step 4: Calculate retention percentage
SELECT 
    c.signup_cohort,
    cs.cohort_users,
    -- Month 0 (first purchase month)
    ROUND(MAX(CASE WHEN ca0.months_since_signup = 0 THEN ca0.active_users ELSE 0 END) 
        * 100.0 / cs.cohort_users, 1) AS m0_pct,
    -- Month 1
    ROUND(MAX(CASE WHEN ca1.months_since_signup = 1 THEN ca1.active_users ELSE 0 END) 
        * 100.0 / cs.cohort_users, 1) AS m1_pct,
    -- Month 2
    ROUND(MAX(CASE WHEN ca2.months_since_signup = 2 THEN ca2.active_users ELSE 0 END) 
        * 100.0 / cs.cohort_users, 1) AS m2_pct,
    -- Month 3
    ROUND(MAX(CASE WHEN ca3.months_since_signup = 3 THEN ca3.active_users ELSE 0 END) 
        * 100.0 / cs.cohort_users, 1) AS m3_pct,
    -- Month 4
    ROUND(MAX(CASE WHEN ca4.months_since_signup = 4 THEN ca4.active_users ELSE 0 END) 
        * 100.0 / cs.cohort_users, 1) AS m4_pct,
    -- Month 5
    ROUND(MAX(CASE WHEN ca5.months_since_signup = 5 THEN ca5.active_users ELSE 0 END) 
        * 100.0 / cs.cohort_users, 1) AS m5_pct
FROM (SELECT DISTINCT signup_cohort FROM customer_cohort_data) c
JOIN cohort_size cs ON c.signup_cohort = cs.signup_cohort
LEFT JOIN cohort_activity ca0 ON c.signup_cohort = ca0.signup_cohort AND ca0.months_since_signup = 0
LEFT JOIN cohort_activity ca1 ON c.signup_cohort = ca1.signup_cohort AND ca1.months_since_signup = 1
LEFT JOIN cohort_activity ca2 ON c.signup_cohort = ca2.signup_cohort AND ca2.months_since_signup = 2
LEFT JOIN cohort_activity ca3 ON c.signup_cohort = ca3.signup_cohort AND ca3.months_since_signup = 3
LEFT JOIN cohort_activity ca4 ON c.signup_cohort = ca4.signup_cohort AND ca4.months_since_signup = 4
LEFT JOIN cohort_activity ca5 ON c.signup_cohort = ca5.signup_cohort AND ca5.months_since_signup = 5
GROUP BY c.signup_cohort, cs.cohort_users
ORDER BY c.signup_cohort;

/*
SAMPLE OUTPUT (Retention Matrix):
+----------+----------+------+------+------+------+------+------+
| cohort   | size     | m0%  | m1%  | m2%  | m3%  | m4%  | m5%  |
+----------+----------+------+------+------+------+------+------+
| 2025-09  | 8        | 75.0 | 25.0 | 12.5 | 12.5 | 12.5 | 12.5 |
| 2025-10  | 12       | 83.3 | 50.0 | 33.3 | 25.0 | 25.0 | 16.7 |
| 2025-11  | 15       | 93.3 | 80.0 | 73.3 | 66.7 | 60.0 | 53.3 |
| 2025-12  | 18       | 88.9 | 72.2 | 61.1 | 55.6 | 50.0 | 44.4 |
| 2026-01  | 34       | 44.1 | 14.7 | 8.8  | —    | —    | —    |
| 2026-02  | 50       | 20.0 | —    | —    | —    | —    | —    |
+----------+----------+------+------+------+------+------+------+

BUSINESS INSIGHT:
- Nov-Dec cohorts retain 50% at 5 months = "stickiness"
- Sep cohort drops to 12.5% by month 5 = early product issues
- m0 conversion is critical: some cohorts <50%
- Each row tells story of that cohort's journey
- Better retention = lower CAC payback period
*/


-- ============================================================
-- 3. DETAILED COHORT ANALYSIS WITH REVENUE
-- ============================================================
/*
Combines retention metrics with revenue:
- How many customers active per month?
- How much revenue per month?
- Revenue per active customer (engagement quality)
*/

WITH customer_monthly_activity AS (
    -- Get each customer's activity by month
    SELECT 
        c.customer_id,
        DATE_FORMAT(c.created_at, '%Y-%m') AS signup_cohort,
        DATE_FORMAT(o.order_date, '%Y-%m') AS purchase_month,
        TIMESTAMPDIFF(MONTH, DATE_FORMAT(c.created_at, '%Y-%m-01'), 
                      DATE_FORMAT(o.order_date, '%Y-%m-01')) AS months_since_signup,
        SUM(o.total_amount) AS monthly_revenue
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    WHERE o.order_date IS NOT NULL
    GROUP BY c.customer_id, DATE_FORMAT(c.created_at, '%Y-%m'), 
             DATE_FORMAT(o.order_date, '%Y-%m'), 
             TIMESTAMPDIFF(MONTH, DATE_FORMAT(c.created_at, '%Y-%m-01'), 
                          DATE_FORMAT(o.order_date, '%Y-%m-01'))
),
cohort_monthly_metrics AS (
    -- Aggregate by cohort and month
    SELECT 
        signup_cohort,
        months_since_signup,
        COUNT(DISTINCT customer_id) AS active_users,
        ROUND(SUM(monthly_revenue), 2) AS revenue,
        ROUND(AVG(monthly_revenue), 2) AS revenue_per_user
    FROM customer_monthly_activity
    GROUP BY signup_cohort, months_since_signup
),
cohort_sizes AS (
    SELECT 
        signup_cohort,
        COUNT(DISTINCT customer_id) AS size
    FROM customers
    GROUP BY signup_cohort
)
SELECT 
    cm.signup_cohort,
    cs.size AS cohort_size,
    cm.months_since_signup,
    cm.active_users,
    ROUND(cm.active_users * 100.0 / cs.size, 1) AS retention_pct,
    cm.revenue,
    cm.revenue_per_user,
    ROUND(cm.revenue * 100.0 / SUM(cm.revenue) OVER (PARTITION BY cm.signup_cohort), 1) AS pct_of_cohort_revenue
FROM cohort_monthly_metrics cm
JOIN cohort_sizes cs ON cm.signup_cohort = cs.signup_cohort
ORDER BY cm.signup_cohort, cm.months_since_signup;

/*
BUSINESS INSIGHT:
- revenue_per_user highlights engagement quality
- High retention_pct + high revenue_per_user = premium cohort
- Low retention but high revenue_per_user = high-value but risky
- pct_of_cohort_revenue shows when peak revenue occurs
- Month 0 revenue is often highest (holiday boost effect?)
*/


-- ============================================================
-- 4. CHURN ANALYSIS BY COHORT
-- ============================================================
/*
Identifies when customers stop making purchases:
- First purchase date
- Last purchase date
- Total months active
- Months since last purchase (recency)
*/

WITH customer_activity AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        DATE_FORMAT(c.created_at, '%Y-%m') AS signup_cohort,
        MIN(o.order_date) AS first_purchase,
        MAX(o.order_date) AS last_purchase,
        COUNT(DISTINCT o.order_id) AS total_purchases,
        SUM(o.total_amount) AS lifetime_value
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, c.first_name, c.last_name, DATE_FORMAT(c.created_at, '%Y-%m')
)
SELECT 
    signup_cohort,
    COUNT(*) AS cohort_size,
    -- No purchase at all
    ROUND(COUNT(CASE WHEN first_purchase IS NULL THEN 1 END) * 100.0 / COUNT(*), 1) AS never_purchased_pct,
    -- Single purchase only
    ROUND(COUNT(CASE WHEN total_purchases = 1 THEN 1 END) * 100.0 / COUNT(*), 1) AS single_purchase_pct,
    -- Active (purchases in last 30 days)
    ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) <= 30 THEN 1 END) * 100.0 / 
        COUNT(CASE WHEN first_purchase IS NOT NULL THEN 1 END), 1) AS active_30d_pct,
    -- At Risk (30-90 days since purchase)
    ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) BETWEEN 31 AND 90 THEN 1 END) * 100.0 / 
        COUNT(CASE WHEN first_purchase IS NOT NULL THEN 1 END), 1) AS at_risk_pct,
    -- Churned (>90 days)
    ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) > 90 THEN 1 END) * 100.0 / 
        COUNT(CASE WHEN first_purchase IS NOT NULL THEN 1 END), 1) AS churned_pct,
    ROUND(AVG(lifetime_value), 2) AS avg_clv
FROM customer_activity
GROUP BY signup_cohort
ORDER BY signup_cohort;

/*
BUSINESS INSIGHT:
- Segments customers into lifecycle stages
- Active: nurture and upsell
- At Risk: win-back campaigns
- Churned: re-engagement or let go
- Never Purchased: improve onboarding/product
*/


-- ============================================================
-- 5. COHORT COHESION: PURCHASE FREQUENCY
-- ============================================================
/*
How frequently do customers in each cohort purchase?
- Month 0: First order (100% by definition)
- Month 1: % of cohort that made a 2nd purchase
- Month 2: % that made 3rd+ purchase
- Measures stickiness and repeat purchase behavior
*/

WITH customer_purchases_by_month AS (
    SELECT 
        c.customer_id,
        DATE_FORMAT(c.created_at, '%Y-%m') AS signup_cohort,
        DATE_FORMAT(o.order_date, '%Y-%m') AS purchase_month,
        TIMESTAMPDIFF(MONTH, DATE_FORMAT(c.created_at, '%Y-%m-01'), 
                      DATE_FORMAT(o.order_date, '%Y-%m-01')) AS months_since_signup,
        COUNT(*) OVER (
            PARTITION BY c.customer_id 
            ORDER BY DATE_FORMAT(o.order_date, '%Y-%m')
        ) AS purchase_number
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
)
SELECT 
    signup_cohort,
    COUNT(DISTINCT customer_id) AS cohort_size,
    -- 1st purchase (same as signup month)
    ROUND(COUNT(DISTINCT CASE WHEN purchase_number = 1 THEN customer_id END) * 100.0 / 
        COUNT(DISTINCT customer_id), 1) AS purchased_once_pct,
    -- 2nd purchase
    ROUND(COUNT(DISTINCT CASE WHEN purchase_number >= 2 THEN customer_id END) * 100.0 / 
        COUNT(DISTINCT customer_id), 1) AS purchased_twice_pct,
    -- 3rd purchase
    ROUND(COUNT(DISTINCT CASE WHEN purchase_number >= 3 THEN customer_id END) * 100.0 / 
        COUNT(DISTINCT customer_id), 1) AS purchased_3x_pct,
    -- 4+ purchases
    ROUND(COUNT(DISTINCT CASE WHEN purchase_number >= 4 THEN customer_id END) * 100.0 / 
        COUNT(DISTINCT customer_id), 1) AS purchased_4plus_pct
FROM customer_purchases_by_month
GROUP BY signup_cohort
ORDER BY signup_cohort;

/*
BUSINESS INSIGHT:
- Pyramid shape (decreasing %) = healthy (most convert but only some repeat)
- Flat shape = low engagement
- Steep decline after 1st purchase = product-market issue
- 4+ purchasers are your VIPs requiring protection
*/


-- ============================================================
-- 6. COHORT REVENUE CURVES
-- ============================================================
/*
Shows how much revenue each cohort generates over time:
- Visualize the "lifetime value curve" by cohort
- Predict future revenue from new cohorts
- Identify which cohorts will be most profitable
*/

WITH cohort_revenue_by_month AS (
    SELECT 
        DATE_FORMAT(c.created_at, '%Y-%m') AS signup_cohort,
        TIMESTAMPDIFF(MONTH, DATE_FORMAT(c.created_at, '%Y-%m-01'), 
                      DATE_FORMAT(o.order_date, '%Y-%m-01')) AS months_since_signup,
        SUM(o.total_amount) AS revenue,
        COUNT(DISTINCT o.order_id) AS orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY DATE_FORMAT(c.created_at, '%Y-%m'), 
             TIMESTAMPDIFF(MONTH, DATE_FORMAT(c.created_at, '%Y-%m-01'), 
                          DATE_FORMAT(o.order_date, '%Y-%m-01'))
)
SELECT 
    signup_cohort,
    SUM(revenue) AS total_revenue,
    -- Revenue in each month
    ROUND(MAX(CASE WHEN months_since_signup = 0 THEN revenue ELSE 0 END), 2) AS m0_revenue,
    ROUND(MAX(CASE WHEN months_since_signup = 1 THEN revenue ELSE 0 END), 2) AS m1_revenue,
    ROUND(MAX(CASE WHEN months_since_signup = 2 THEN revenue ELSE 0 END), 2) AS m2_revenue,
    ROUND(MAX(CASE WHEN months_since_signup = 3 THEN revenue ELSE 0 END), 2) AS m3_revenue,
    ROUND(MAX(CASE WHEN months_since_signup = 4 THEN revenue ELSE 0 END), 2) AS m4_revenue,
    ROUND(MAX(CASE WHEN months_since_signup = 5 THEN revenue ELSE 0 END), 2) AS m5_revenue,
    -- Cumulative revenue
    ROUND(SUM(revenue) OVER (PARTITION BY signup_cohort ORDER BY months_since_signup), 2) AS cumulative_revenue
FROM cohort_revenue_by_month
GROUP BY signup_cohort
ORDER BY signup_cohort;

/*
BUSINESS INSIGHT:
- Revenue curves show revenue pattern per cohort
- Front-loaded (high m0, drops after) = one-time buyers
- Even curve = consistent monthly revenue from repeats
- Growing curve = expansion/upsell = healthy
- Use to model CLV lifecycle
*/


-- ============================================================
-- 7. COHORT HEALTH SCORECARD
-- ============================================================
/*
Composite view of cohort quality:
- Size (market reach)
- Conversion (quality of fit)
- Retention (stickiness)
- Value (revenue generation)
- Trend (direction of metrics)
*/

WITH cohort_metrics AS (
    SELECT 
        c.customer_id,
        DATE_FORMAT(c.created_at, '%Y-%m') AS signup_cohort,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(o.total_amount) AS revenue,
        MAX(o.order_date) AS last_purchase
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, DATE_FORMAT(c.created_at, '%Y-%m')
)
SELECT 
    signup_cohort,
    COUNT(*) AS cohort_size,
    -- Conversion to buyer
    ROUND(COUNT(CASE WHEN orders >= 1 THEN 1 END) * 100.0 / COUNT(*), 1) AS conversion_pct,
    -- Repeat buyer rate
    ROUND(COUNT(CASE WHEN orders >= 2 THEN 1 END) * 100.0 / 
        COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) AS repeat_rate_pct,
    -- Retention (active in last 60 days)
    ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) <= 60 THEN 1 END) * 100.0 / 
        COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) AS active_retention_pct,
    -- Revenue per person
    ROUND(AVG(revenue), 2) AS avg_revenue_per_person,
    ROUND(SUM(revenue), 2) AS total_cohort_revenue,
    -- Health score (weighted combination)
    ROUND(
        1.0 * ROUND(COUNT(CASE WHEN orders >= 1 THEN 1 END) * 100.0 / COUNT(*), 1) +    -- 20%
        1.5 * ROUND(COUNT(CASE WHEN orders >= 2 THEN 1 END) * 100.0 / 
            COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) +                               -- 30%
        1.5 * ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) <= 60 THEN 1 END) * 100.0 / 
            COUNT(CASE WHEN orders >= 1 THEN 1 END), 1),                                -- 30%
        1
    ) AS health_score,
    -- Grade
    CASE 
        WHEN 1.0 * ROUND(COUNT(CASE WHEN orders >= 1 THEN 1 END) * 100.0 / COUNT(*), 1) +
             1.5 * ROUND(COUNT(CASE WHEN orders >= 2 THEN 1 END) * 100.0 / 
                COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) +
             1.5 * ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) <= 60 THEN 1 END) * 100.0 / 
                COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) >= 150 THEN 'A - Excellent'
        WHEN 1.0 * ROUND(COUNT(CASE WHEN orders >= 1 THEN 1 END) * 100.0 / COUNT(*), 1) +
             1.5 * ROUND(COUNT(CASE WHEN orders >= 2 THEN 1 END) * 100.0 / 
                COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) +
             1.5 * ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) <= 60 THEN 1 END) * 100.0 / 
                COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) >= 120 THEN 'B - Good'
        WHEN 1.0 * ROUND(COUNT(CASE WHEN orders >= 1 THEN 1 END) * 100.0 / COUNT(*), 1) +
             1.5 * ROUND(COUNT(CASE WHEN orders >= 2 THEN 1 END) * 100.0 / 
                COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) +
             1.5 * ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, last_purchase) <= 60 THEN 1 END) * 100.0 / 
                COUNT(CASE WHEN orders >= 1 THEN 1 END), 1) >= 90 THEN 'C - Fair'
        ELSE 'D - Poor'
    END AS health_grade
FROM cohort_metrics
GROUP BY signup_cohort
ORDER BY signup_cohort DESC;

/*
SAMPLE OUTPUT:
+----------+----+----+----+----+----+----+-------+-----+
| cohort   | sz | cv | rp | ar | avg| tot| score|grade
+----------+----+----+----+----+----+----+-------+-----+
| 2025-11  | 15 |93% |79% |73% |8.8k|132k|192   | A   |
| 2025-12  | 18 |89% |75% |61% |8.7k|156k|164   | A   |
| 2025-10  | 12 |83% |30% |25% |5.4k| 65k| 98   | B   |
| 2025-09  | 8  |75% |17% |12% |5.6k| 45k| 72   | C   |
| 2026-01  | 34 |44% |27% | 8% |1.5k| 52k| 38   | D   |
+----------+----+----+----+----+----+----+-------+-----+

BUSINESS INSIGHT:
- Grade A = mature, healthy cohort (Nov-Dec)
- Grade B = emerging cohorts (Oct)
- Grade C/D = investigate issues (Sep, Jan)
- Use to benchmark new marketing campaigns
- Predict revenue from future cohorts
*/
