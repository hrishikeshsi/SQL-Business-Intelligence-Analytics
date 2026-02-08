-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Key Business KPIs: CLV, Repeat Rate, Churn Analysis
-- ============================================================

-- ============================================================
-- 1. CUSTOMER LIFETIME VALUE (CLV)
-- ============================================================
/*
WHAT IS CLV?
Customer Lifetime Value is the total revenue a business can expect 
from a single customer account throughout their entire relationship.

WHY IT MATTERS:
- Determines how much to spend on customer acquisition (CAC)
- Identifies most valuable customer segments
- Guides retention investment decisions
- CLV:CAC ratio of 3:1 or higher = healthy business

CALCULATION METHODS:
1. Historical CLV = Sum of all past purchases
2. Predictive CLV = Historical + expected future purchases
3. Average CLV = Total Revenue / Total Customers
*/

-- ============================================================
-- 1A. HISTORICAL CLV (Simple - Actual Past Value)
-- ============================================================

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    DATE_FORMAT(c.created_at, '%Y-%m-%d') AS signup_date,
    -- Tenure in months
    TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE) AS customer_tenure_months,
    -- Order metrics
    COALESCE(COUNT(o.order_id), 0) AS total_orders,
    -- Historical CLV = sum of all purchases
    ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS historical_clv,
    -- Average order value
    ROUND(COALESCE(AVG(o.total_amount), 0), 2) AS avg_order_value,
    -- Last purchase info
    MAX(o.order_date) AS last_purchase_date,
    DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_last_purchase
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.created_at
ORDER BY historical_clv DESC;

/*
BUSINESS INSIGHT:
- Historical CLV shows proven value of each customer
- High CLV customers are VIPs - protect and nurture them
- Low CLV + long tenure = underperforming relationship
- Compare CLV to acquisition cost to measure ROI
*/


-- ============================================================
-- 1B. PREDICTED CLV (Based on Average Monthly Value)
-- ============================================================
/*
Formula: Predicted CLV = (AOV × Purchase Frequency × Avg Customer Lifespan)

Where:
- AOV = Average Order Value
- Purchase Frequency = Orders per month
- Lifespan = Expected months as customer (typically 24-36 for e-commerce)
*/

WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE) AS tenure_months,
        COUNT(o.order_id) AS total_orders,
        SUM(o.total_amount) AS total_revenue,
        AVG(o.total_amount) AS avg_order_value,
        -- Purchase frequency: orders per month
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
    total_orders,
    ROUND(COALESCE(total_revenue, 0), 2) AS historical_clv,
    ROUND(COALESCE(avg_order_value, 0), 2) AS avg_order_value,
    ROUND(COALESCE(orders_per_month, 0), 3) AS monthly_purchase_frequency,
    -- Predicted CLV (assuming 24-month average customer lifespan)
    ROUND(
        COALESCE(avg_order_value, 0) * 
        COALESCE(orders_per_month, 0) * 
        24,  -- Expected remaining lifespan in months
        2
    ) AS predicted_24m_clv,
    -- Combined CLV (historical + predicted)
    ROUND(
        COALESCE(total_revenue, 0) + 
        (COALESCE(avg_order_value, 0) * COALESCE(orders_per_month, 0) * 
         GREATEST(0, 24 - tenure_months)),  -- Remaining months to 24
        2
    ) AS total_expected_clv
FROM customer_metrics
WHERE total_orders > 0
ORDER BY total_expected_clv DESC;

/*
BUSINESS INSIGHT:
- predicted_24m_clv projects future value based on current behavior
- total_expected_clv = past + future (full relationship value)
- High predicted CLV justifies higher retention investment
- Compare new vs old customer CLV to spot trends
*/


-- ============================================================
-- 1C. CLV BY CUSTOMER SEGMENT
-- ============================================================

WITH customer_clv AS (
    SELECT 
        c.customer_id,
        TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE) AS tenure_months,
        COUNT(o.order_id) AS total_orders,
        SUM(o.total_amount) AS clv,
        AVG(o.total_amount) AS aov
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, c.created_at
),
customer_segments AS (
    SELECT 
        customer_id,
        clv,
        aov,
        total_orders,
        CASE 
            WHEN total_orders = 0 THEN 'Never Purchased'
            WHEN total_orders = 1 THEN 'One-Time Buyer'
            WHEN total_orders BETWEEN 2 AND 3 THEN 'Repeat Buyer'
            WHEN total_orders BETWEEN 4 AND 6 THEN 'Frequent Buyer'
            ELSE 'VIP Customer'
        END AS customer_segment,
        NTILE(5) OVER (ORDER BY COALESCE(clv, 0)) AS clv_quintile
    FROM customer_clv
)
SELECT 
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers,
    ROUND(AVG(clv), 2) AS avg_clv,
    ROUND(MIN(clv), 2) AS min_clv,
    ROUND(MAX(clv), 2) AS max_clv,
    ROUND(SUM(clv), 2) AS total_revenue,
    ROUND(SUM(clv) * 100.0 / SUM(SUM(clv)) OVER (), 1) AS pct_of_revenue,
    ROUND(AVG(aov), 2) AS avg_order_value
FROM customer_segments
GROUP BY customer_segment
ORDER BY avg_clv DESC;

/*
SAMPLE OUTPUT:
+----------------+-------+------+--------+--------+--------+----------+------+------+
| segment        | count | %cust| avg_clv| min    | max    | tot_rev  | %rev | AOV  |
+----------------+-------+------+--------+--------+--------+----------+------+------+
| VIP Customer   | 5     | 10%  | 5234.50| 3200   | 8500   | 26172.50 | 35%  |650.00|
| Frequent Buyer | 8     | 16%  | 2156.75| 1200   | 3100   | 17254.00 | 23%  |430.00|
| Repeat Buyer   | 12    | 24%  | 856.33 | 400    | 1500   | 10276.00 | 14%  |320.00|
| One-Time Buyer | 15    | 30%  | 425.80 | 150    | 850    | 6387.00  | 9%   |425.80|
| Never Purchased| 10    | 20%  | 0.00   | 0      | 0      | 0.00     | 0%   | 0.00 |
+----------------+-------+------+--------+--------+--------+----------+------+------+

BUSINESS INSIGHT:
- VIPs are 10% of customers but 35% of revenue (Pareto effect)
- Focus on converting One-Time → Repeat (biggest opportunity)
- Never Purchased need onboarding optimization
- Target Different segments with different strategies
*/


-- ============================================================
-- 1D. COMPANY-WIDE AVERAGE CLV
-- ============================================================

SELECT 
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT CASE WHEN o.order_id IS NOT NULL THEN c.customer_id END) AS paying_customers,
    ROUND(SUM(o.total_amount), 2) AS total_revenue,
    -- Average CLV across ALL customers
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT c.customer_id), 2) AS avg_clv_all_customers,
    -- Average CLV across PAYING customers only
    ROUND(SUM(o.total_amount) / 
        COUNT(DISTINCT CASE WHEN o.order_id IS NOT NULL THEN c.customer_id END), 2) AS avg_clv_paying_customers,
    -- Median order value (approximation using percentile)
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_status NOT IN ('cancelled', 'refunded');

/*
BUSINESS INSIGHT:
- avg_clv_all_customers includes non-buyers (lower, more conservative)
- avg_clv_paying_customers focuses on actual buyers (higher, for marketing ROI)
- Use paying customer CLV for acquisition budget decisions
- If CLV = $500, can spend up to ~$166 on acquisition (3:1 ratio)
*/


-- ============================================================
-- 2. REPEAT PURCHASE RATE
-- ============================================================
/*
WHAT IS REPEAT PURCHASE RATE?
Percentage of customers who have made more than one purchase.
It's the most direct measure of customer loyalty and product satisfaction.

WHY IT MATTERS:
- Repeat customers cost 5x less to retain than acquiring new ones
- They spend 67% more than first-time buyers (on average)
- High repeat rate = strong product-market fit
- Low repeat rate = signals product or experience issues

BENCHMARK:
- Excellent: 40%+ repeat rate
- Good: 25-40%
- Average: 15-25%
- Poor: <15%
*/

-- ============================================================
-- 2A. OVERALL REPEAT PURCHASE RATE
-- ============================================================

WITH customer_orders AS (
    SELECT 
        customer_id,
        COUNT(*) AS order_count
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY customer_id
)
SELECT 
    COUNT(*) AS total_paying_customers,
    COUNT(CASE WHEN order_count = 1 THEN 1 END) AS one_time_buyers,
    COUNT(CASE WHEN order_count >= 2 THEN 1 END) AS repeat_buyers,
    COUNT(CASE WHEN order_count >= 3 THEN 1 END) AS multi_repeat_buyers,
    COUNT(CASE WHEN order_count >= 5 THEN 1 END) AS loyal_customers,
    -- Repeat Purchase Rate
    ROUND(COUNT(CASE WHEN order_count >= 2 THEN 1 END) * 100.0 / COUNT(*), 2) AS repeat_purchase_rate_pct,
    -- Multi-Repeat Rate
    ROUND(COUNT(CASE WHEN order_count >= 3 THEN 1 END) * 100.0 / COUNT(*), 2) AS multi_repeat_rate_pct,
    -- Average orders per customer
    ROUND(AVG(order_count), 2) AS avg_orders_per_customer
FROM customer_orders;

/*
SAMPLE OUTPUT:
+-------+----------+--------+-------+-------+--------+--------+------+
| total | one_time | repeat | multi | loyal | rpr%   | mrr%   | avg  |
+-------+----------+--------+-------+-------+--------+--------+------+
| 35    | 28       | 7      | 3     | 1     | 20.00  | 8.57   | 1.43 |
+-------+----------+--------+-------+-------+--------+--------+------+

BUSINESS INSIGHT:
- 20% repeat rate = average (room for improvement)
- 80% are one-time buyers = conversion opportunity
- Focus on moving one-time → repeat (biggest lever)
- Loyal customers (5+) are your brand advocates
*/


-- ============================================================
-- 2B. REPEAT RATE BY TIME PERIOD
-- ============================================================

WITH customer_first_order AS (
    -- Get each customer's first order month
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m') AS first_order_month
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY customer_id
),
customer_order_counts AS (
    SELECT 
        cfo.first_order_month,
        cfo.customer_id,
        COUNT(o.order_id) AS order_count
    FROM customer_first_order cfo
    JOIN orders o ON cfo.customer_id = o.customer_id
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY cfo.first_order_month, cfo.customer_id
)
SELECT 
    first_order_month AS cohort_month,
    COUNT(*) AS customers_acquired,
    COUNT(CASE WHEN order_count >= 2 THEN 1 END) AS repeat_customers,
    ROUND(COUNT(CASE WHEN order_count >= 2 THEN 1 END) * 100.0 / COUNT(*), 2) AS repeat_rate_pct,
    ROUND(AVG(order_count), 2) AS avg_orders
FROM customer_order_counts
GROUP BY first_order_month
ORDER BY first_order_month;

/*
BUSINESS INSIGHT:
- Tracks repeat rate by acquisition cohort
- Seasonal patterns (holiday buyers may not repeat)
- Did a marketing change improve repeat rate?
- Newer cohorts will have lower rates (less time)
*/


-- ============================================================
-- 2C. TIME TO SECOND PURCHASE
-- ============================================================

WITH first_two_orders AS (
    SELECT 
        customer_id,
        order_date,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS order_num
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'refunded')
)
SELECT 
    CASE 
        WHEN days_to_second <= 7 THEN '0-7 days'
        WHEN days_to_second <= 14 THEN '8-14 days'
        WHEN days_to_second <= 30 THEN '15-30 days'
        WHEN days_to_second <= 60 THEN '31-60 days'
        WHEN days_to_second <= 90 THEN '61-90 days'
        ELSE '90+ days'
    END AS time_to_repeat,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS percentage
FROM (
    SELECT 
        f1.customer_id,
        DATEDIFF(f2.order_date, f1.order_date) AS days_to_second
    FROM first_two_orders f1
    JOIN first_two_orders f2 ON f1.customer_id = f2.customer_id
    WHERE f1.order_num = 1 AND f2.order_num = 2
) repeat_timing
GROUP BY 
    CASE 
        WHEN days_to_second <= 7 THEN '0-7 days'
        WHEN days_to_second <= 14 THEN '8-14 days'
        WHEN days_to_second <= 30 THEN '15-30 days'
        WHEN days_to_second <= 60 THEN '31-60 days'
        WHEN days_to_second <= 90 THEN '61-90 days'
        ELSE '90+ days'
    END
ORDER BY MIN(days_to_second);

/*
BUSINESS INSIGHT:
- Shows optimal window for re-engagement campaigns
- If most repeats happen in 15-30 days, send reminder at day 20
- Fast repeats (0-7 days) = immediate need or impulse buyers
- Slow repeats (90+ days) = seasonal or considered purchases
*/


-- ============================================================
-- 3. CHURNED CUSTOMERS (No Order in Last 90 Days)
-- ============================================================
/*
WHAT IS CHURN?
Customers who haven't made a purchase within a defined period (typically 90 days).
In e-commerce, "churn" is different from SaaS - customers may simply be dormant.

WHY IT MATTERS:
- Identifies customers at risk of leaving permanently
- Win-back campaigns can recover 5-15% of churned customers
- Prevents over-investment in "dead" customer relationships
- Churn rate directly impacts CLV and revenue forecasts

CUSTOMER LIFECYCLE STAGES:
- Active: Purchased in last 30 days
- At Risk: 31-60 days since purchase
- Dormant: 61-90 days since purchase
- Churned: 90+ days since purchase
- Lapsed: 180+ days since purchase (likely lost)
*/

-- ============================================================
-- 3A. CUSTOMER LIFECYCLE SEGMENTATION
-- ============================================================

WITH customer_recency AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.email,
        COUNT(o.order_id) AS total_orders,
        SUM(o.total_amount) AS lifetime_value,
        MAX(o.order_date) AS last_purchase_date,
        DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_purchase
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, c.first_name, c.last_name, c.email
)
SELECT 
    CASE 
        WHEN total_orders = 0 THEN '1. Never Purchased'
        WHEN days_since_purchase <= 30 THEN '2. Active (0-30 days)'
        WHEN days_since_purchase <= 60 THEN '3. At Risk (31-60 days)'
        WHEN days_since_purchase <= 90 THEN '4. Dormant (61-90 days)'
        WHEN days_since_purchase <= 180 THEN '5. Churned (91-180 days)'
        ELSE '6. Lapsed (180+ days)'
    END AS lifecycle_stage,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers,
    ROUND(AVG(lifetime_value), 2) AS avg_clv,
    ROUND(SUM(lifetime_value), 2) AS total_clv_at_risk
FROM customer_recency
GROUP BY 
    CASE 
        WHEN total_orders = 0 THEN '1. Never Purchased'
        WHEN days_since_purchase <= 30 THEN '2. Active (0-30 days)'
        WHEN days_since_purchase <= 60 THEN '3. At Risk (31-60 days)'
        WHEN days_since_purchase <= 90 THEN '4. Dormant (61-90 days)'
        WHEN days_since_purchase <= 180 THEN '5. Churned (91-180 days)'
        ELSE '6. Lapsed (180+ days)'
    END
ORDER BY lifecycle_stage;

/*
SAMPLE OUTPUT:
+------------------------+-------+------+--------+----------+
| lifecycle_stage        | count | %    | avg_clv| total_clv|
+------------------------+-------+------+--------+----------+
| 1. Never Purchased     | 15    | 30%  | 0.00   | 0.00     |
| 2. Active (0-30 days)  | 12    | 24%  | 856.50 | 10278.00 |
| 3. At Risk (31-60 days)| 5     | 10%  | 523.40 | 2617.00  |
| 4. Dormant (61-90 days)| 3     | 6%   | 412.00 | 1236.00  |
| 5. Churned (91-180 days)| 10   | 20%  | 678.90 | 6789.00  |
| 6. Lapsed (180+ days)  | 5     | 10%  | 345.20 | 1726.00  |
+------------------------+-------+------+--------+----------+

BUSINESS INSIGHT:
- Active = nurture with new products, loyalty rewards
- At Risk = urgent win-back campaigns (high-value $5K at risk)
- Dormant = aggressive re-engagement offers
- Churned = final win-back attempt (discounts, surveys)
- Lapsed = deprioritize, focus resources elsewhere
*/


-- ============================================================
-- 3B. CHURNED CUSTOMERS LIST (For Win-Back Campaigns)
-- ============================================================

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    COUNT(o.order_id) AS historical_orders,
    ROUND(SUM(o.total_amount), 2) AS historical_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    MAX(o.order_date) AS last_purchase_date,
    DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_purchase,
    -- Favorite category (most purchased)
    (SELECT pc.category_name 
     FROM order_items oi2 
     JOIN products p ON oi2.product_id = p.product_id
     JOIN product_categories pc ON p.category_id = pc.category_id
     JOIN orders o2 ON oi2.order_id = o2.order_id
     WHERE o2.customer_id = c.customer_id
     GROUP BY pc.category_name
     ORDER BY COUNT(*) DESC
     LIMIT 1) AS favorite_category
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_status NOT IN ('cancelled', 'refunded')
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.phone
HAVING DATEDIFF(CURRENT_DATE, MAX(o.order_date)) > 90
ORDER BY historical_revenue DESC;

/*
BUSINESS INSIGHT:
- Export this list for email/SMS win-back campaigns
- Prioritize high historical revenue customers
- Use favorite_category for personalized product recommendations
- Segment by days_since_purchase for tiered urgency
*/


-- ============================================================
-- 3C. CHURN RATE CALCULATION
-- ============================================================

WITH monthly_snapshots AS (
    -- For each month, count active customers (ordered in last 90 days)
    SELECT 
        DATE_FORMAT(o.order_date, '%Y-%m') AS month,
        COUNT(DISTINCT o.customer_id) AS active_customers
    FROM orders o
    WHERE o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
),
churn_calculation AS (
    SELECT 
        month,
        active_customers,
        LAG(active_customers, 1) OVER (ORDER BY month) AS prev_month_active,
        LAG(active_customers, 1) OVER (ORDER BY month) - active_customers AS customers_lost
    FROM monthly_snapshots
)
SELECT 
    month,
    active_customers,
    prev_month_active,
    GREATEST(0, customers_lost) AS customers_churned,
    -- Churn Rate = Customers Lost / Previous Month Active
    ROUND(
        CASE 
            WHEN prev_month_active > 0 AND customers_lost > 0 
            THEN (customers_lost * 100.0 / prev_month_active)
            ELSE 0 
        END, 2
    ) AS monthly_churn_rate_pct,
    -- Retention Rate = 1 - Churn Rate
    ROUND(
        CASE 
            WHEN prev_month_active > 0 
            THEN ((prev_month_active - GREATEST(0, customers_lost)) * 100.0 / prev_month_active)
            ELSE 100 
        END, 2
    ) AS retention_rate_pct
FROM churn_calculation
ORDER BY month;

/*
BUSINESS INSIGHT:
- Monthly churn rate shows rate of customer loss
- Target: <5% monthly churn for e-commerce
- High churn after holidays = seasonal buyers (expected)
- Increasing churn trend = product/service issues
- Retention rate = inverse metric (higher is better)
*/


-- ============================================================
-- 3D. CHURN RISK SCORING
-- ============================================================
/*
Predict which active customers are likely to churn based on:
- Recency: Days since last purchase
- Frequency: Purchase frequency declining?
- Monetary: Spending trending down?
- Engagement: Reviews, sessions, etc.
*/

WITH customer_behavior AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.email,
        COUNT(o.order_id) AS total_orders,
        SUM(o.total_amount) AS lifetime_value,
        AVG(o.total_amount) AS avg_order_value,
        MAX(o.order_date) AS last_purchase,
        DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_purchase,
        TIMESTAMPDIFF(MONTH, c.created_at, CURRENT_DATE) AS tenure_months,
        -- Average days between orders
        CASE 
            WHEN COUNT(o.order_id) > 1 
            THEN DATEDIFF(MAX(o.order_date), MIN(o.order_date)) / (COUNT(o.order_id) - 1)
            ELSE NULL 
        END AS avg_days_between_orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.created_at
    -- Only customers with at least 1 order
    HAVING COUNT(o.order_id) >= 1
)
SELECT 
    customer_id,
    customer_name,
    email,
    total_orders,
    ROUND(lifetime_value, 2) AS lifetime_value,
    days_since_purchase,
    ROUND(avg_days_between_orders, 0) AS typical_order_interval,
    -- Churn Risk Score (0-100, higher = more likely to churn)
    ROUND(
        -- Recency component (40% weight): higher days = higher risk
        LEAST(40, days_since_purchase * 0.4) +
        -- Frequency component (30% weight): fewer orders = higher risk
        GREATEST(0, 30 - (total_orders * 5)) +
        -- Overdue component (30% weight): past typical interval = higher risk
        CASE 
            WHEN avg_days_between_orders IS NOT NULL 
                AND days_since_purchase > avg_days_between_orders * 1.5
            THEN 30
            WHEN avg_days_between_orders IS NOT NULL 
                AND days_since_purchase > avg_days_between_orders
            THEN 15
            ELSE 0
        END,
        0
    ) AS churn_risk_score,
    -- Risk Category
    CASE 
        WHEN LEAST(40, days_since_purchase * 0.4) +
             GREATEST(0, 30 - (total_orders * 5)) +
             CASE 
                WHEN avg_days_between_orders IS NOT NULL 
                    AND days_since_purchase > avg_days_between_orders * 1.5 THEN 30
                WHEN avg_days_between_orders IS NOT NULL 
                    AND days_since_purchase > avg_days_between_orders THEN 15
                ELSE 0
             END >= 70 THEN 'HIGH RISK'
        WHEN LEAST(40, days_since_purchase * 0.4) +
             GREATEST(0, 30 - (total_orders * 5)) +
             CASE 
                WHEN avg_days_between_orders IS NOT NULL 
                    AND days_since_purchase > avg_days_between_orders * 1.5 THEN 30
                WHEN avg_days_between_orders IS NOT NULL 
                    AND days_since_purchase > avg_days_between_orders THEN 15
                ELSE 0
             END >= 40 THEN 'MEDIUM RISK'
        ELSE 'LOW RISK'
    END AS risk_category,
    -- Recommended Action
    CASE 
        WHEN days_since_purchase > 90 THEN 'Win-back campaign with discount'
        WHEN days_since_purchase > 60 THEN 'Re-engagement email with new products'
        WHEN days_since_purchase > 30 THEN 'Loyalty program reminder'
        ELSE 'Continue nurturing'
    END AS recommended_action
FROM customer_behavior
ORDER BY churn_risk_score DESC;

/*
BUSINESS INSIGHT:
- HIGH RISK customers need immediate attention
- Score factors in recency, frequency, and behavior patterns
- "Overdue" customers (past their typical interval) are at risk
- Export for CRM targeting and automated campaigns
- Track if interventions reduce churn risk over time
*/


-- ============================================================
-- 4. COMBINED KPI DASHBOARD
-- ============================================================

SELECT 
    -- CLV Metrics
    'Customer Lifetime Value (Avg)' AS metric,
    CONCAT('$', ROUND(AVG(clv_data.total_revenue), 2)) AS value,
    'Average revenue per customer' AS description
FROM (
    SELECT c.customer_id, COALESCE(SUM(o.total_amount), 0) AS total_revenue
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id
    HAVING COALESCE(SUM(o.total_amount), 0) > 0
) clv_data

UNION ALL

SELECT 
    'Repeat Purchase Rate',
    CONCAT(ROUND(
        COUNT(CASE WHEN order_count >= 2 THEN 1 END) * 100.0 / COUNT(*), 1
    ), '%'),
    'Percentage with 2+ orders'
FROM (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY customer_id
) rpr_data

UNION ALL

SELECT 
    'Churned Customers (90+ days)',
    CAST(COUNT(*) AS CHAR),
    'No purchase in last 90 days'
FROM (
    SELECT customer_id, MAX(order_date) AS last_purchase
    FROM orders WHERE order_status NOT IN ('cancelled', 'refunded')
    GROUP BY customer_id
    HAVING DATEDIFF(CURRENT_DATE, MAX(order_date)) > 90
) churn_data

UNION ALL

SELECT 
    'Active Customers (30 days)',
    CAST(COUNT(DISTINCT customer_id) AS CHAR),
    'Purchased in last 30 days'
FROM orders 
WHERE order_status NOT IN ('cancelled', 'refunded')
AND order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)

UNION ALL

SELECT 
    'At-Risk Revenue',
    CONCAT('$', ROUND(SUM(total_revenue), 2)),
    'CLV of churned customers'
FROM (
    SELECT c.customer_id, SUM(o.total_amount) AS total_revenue, MAX(o.order_date) AS last_order
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status NOT IN ('cancelled', 'refunded')
    GROUP BY c.customer_id
    HAVING DATEDIFF(CURRENT_DATE, MAX(o.order_date)) > 90
) risk_data;

/*
SAMPLE OUTPUT:
+-------------------------------+----------+--------------------------------+
| metric                        | value    | description                    |
+-------------------------------+----------+--------------------------------+
| Customer Lifetime Value (Avg) | $523.45  | Average revenue per customer   |
| Repeat Purchase Rate          | 20.0%    | Percentage with 2+ orders      |
| Churned Customers (90+ days)  | 15       | No purchase in last 90 days    |
| Active Customers (30 days)    | 12       | Purchased in last 30 days      |
| At-Risk Revenue               | $6789.00 | CLV of churned customers       |
+-------------------------------+----------+--------------------------------+

BUSINESS INSIGHT:
This dashboard provides executive-level KPI snapshot:
- CLV shows customer value (are we attracting quality customers?)
- Repeat Rate shows loyalty (are customers satisfied?)
- Churn Count shows attrition (are we losing customers?)
- Active Count shows engagement (is business healthy?)
- At-Risk Revenue quantifies churn impact in dollars
*/
