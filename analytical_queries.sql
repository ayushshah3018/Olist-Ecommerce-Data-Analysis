-- =============================================================================
-- Olist Brazilian E-Commerce Analytical SQL Queries (SQLite: data/olist.db)
-- Author: Senior Data Analyst ETL & BI Pipeline
-- Note: fact_orders is strictly 1 row per order_id (pre-aggregated items,
--       pre-aggregated payments, deduplicated latest review) to prevent fan-out.
-- =============================================================================

-- 1. Executive KPI Summary (Delivered Orders)
SELECT
    COUNT(*)                                                                  AS delivered_orders,
    COUNT(DISTINCT customer_unique_id)                                        AS unique_customers,
    ROUND(SUM(product_revenue), 2)                                            AS product_revenue_brl,
    ROUND(SUM(freight_value), 2)                                              AS freight_value_brl,
    ROUND(SUM(total_order_value), 2)                                          AS total_order_value_brl,
    ROUND(SUM(total_payment_value), 2)                                        AS total_payment_value_brl,
    ROUND(SUM(total_order_value) / COUNT(*), 2)                               AS avg_order_value_brl,
    ROUND(AVG(review_score), 3)                                               AS avg_review_score,
    ROUND(AVG(CASE WHEN valid_delivery_record = 1 THEN delivery_days END), 2) AS avg_delivery_days,
    ROUND(
        100.0 * SUM(CASE WHEN valid_delivery_record = 1 AND delivery_delay_days <= 0 THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN valid_delivery_record = 1 THEN 1 ELSE 0 END), 0),
        2
    )                                                                         AS on_time_delivery_pct
FROM fact_orders
WHERE order_status = 'delivered';

-- 2. Order Status Breakdown (All Orders)
SELECT
    order_status,
    COUNT(*)                                               AS orders,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM fact_orders), 2) AS pct_of_orders,
    ROUND(SUM(total_order_value), 2)                       AS total_item_plus_freight_brl
FROM fact_orders
GROUP BY order_status
ORDER BY orders DESC;

-- 3. Monthly Revenue, Orders, AOV, and MoM Growth % (Core Operating Window: Jan 2017 - Aug 2018)
WITH monthly AS (
    SELECT
        purchase_month,
        COUNT(*)                         AS orders,
        ROUND(SUM(product_revenue), 2)   AS product_revenue,
        ROUND(SUM(freight_value), 2)     AS freight_value,
        ROUND(SUM(total_order_value), 2) AS total_revenue
    FROM fact_orders
    WHERE order_status = 'delivered'
      AND is_core_period = 1
    GROUP BY purchase_month
)
SELECT
    purchase_month,
    orders,
    product_revenue,
    freight_value,
    total_revenue,
    ROUND(total_revenue / orders, 2) AS aov,
    ROUND(
        100.0 * (total_revenue - LAG(total_revenue) OVER (ORDER BY purchase_month))
        / NULLIF(LAG(total_revenue) OVER (ORDER BY purchase_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly
ORDER BY purchase_month;

-- 4. Top 10 Product Categories by Delivered Revenue (from fact_order_items — no payment fan-out)
SELECT
    category,
    COUNT(DISTINCT order_id)         AS orders,
    COUNT(*)                         AS units_sold,
    ROUND(SUM(price), 2)             AS product_revenue_brl,
    ROUND(SUM(freight_value), 2)     AS freight_brl,
    ROUND(SUM(item_total_value), 2)  AS total_revenue_brl,
    ROUND(AVG(price), 2)             AS avg_unit_price_brl,
    ROUND(AVG(review_score), 2)      AS avg_review_score
FROM fact_order_items
WHERE is_delivered = 1
GROUP BY category
ORDER BY total_revenue_brl DESC
LIMIT 10;

-- 5. Revenue & Delivery Performance by Brazilian State
SELECT
    customer_state,
    customer_state_name,
    customer_region,
    COUNT(*)                                                                  AS orders,
    COUNT(DISTINCT customer_unique_id)                                        AS unique_customers,
    ROUND(SUM(total_order_value), 2)                                          AS total_revenue_brl,
    ROUND(SUM(total_order_value) / COUNT(*), 2)                               AS aov_brl,
    ROUND(AVG(CASE WHEN valid_delivery_record = 1 THEN delivery_days END), 2) AS avg_delivery_days,
    ROUND(AVG(review_score), 2)                                               AS avg_review_score
FROM fact_orders
WHERE is_delivered = 1
GROUP BY customer_state, customer_state_name, customer_region
ORDER BY total_revenue_brl DESC;

-- 6. Payment Method Distribution & Average Installments (Delivered Orders)
SELECT
    payment_type,
    COUNT(*)                                                         AS payment_records,
    COUNT(DISTINCT order_id)                                         AS orders,
    ROUND(SUM(payment_value), 2)                                     AS total_payment_brl,
    ROUND(AVG(payment_value), 2)                                     AS avg_payment_brl,
    ROUND(AVG(payment_installments), 2)                              AS avg_installments,
    ROUND(100.0 * SUM(payment_value) / SUM(SUM(payment_value)) OVER (), 2) AS revenue_share_pct
FROM fact_payments
WHERE is_delivered = 1
GROUP BY payment_type
ORDER BY total_payment_brl DESC;

-- 7. Repeat Customer Rate & Orders per Customer (Delivered Orders)
WITH cust_stats AS (
    SELECT
        customer_unique_id,
        COUNT(*) AS order_count,
        SUM(total_order_value) AS lifetime_value
    FROM fact_orders
    WHERE is_delivered = 1
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*)                                                            AS unique_customers,
    SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END)                   AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_rate_pct,
    ROUND(AVG(order_count), 3)                                          AS avg_orders_per_customer,
    ROUND(AVG(lifetime_value), 2)                                       AS avg_customer_ltv_brl
FROM cust_stats;

-- 8. Top 10 Sellers by Delivered Revenue & Share of Total
WITH seller_rev AS (
    SELECT
        seller_id,
        seller_city,
        seller_state,
        COUNT(DISTINCT order_id)        AS orders,
        COUNT(*)                        AS items_sold,
        ROUND(SUM(price), 2)            AS product_revenue_brl,
        ROUND(SUM(item_total_value), 2) AS total_revenue_brl,
        ROUND(AVG(review_score), 2)     AS avg_review_score
    FROM fact_order_items
    WHERE is_delivered = 1
    GROUP BY seller_id, seller_city, seller_state
)
SELECT
    *,
    ROUND(100.0 * total_revenue_brl / (SELECT SUM(total_revenue_brl) FROM seller_rev), 2) AS share_of_revenue_pct
FROM seller_rev
ORDER BY total_revenue_brl DESC
LIMIT 10;

-- 9. Delivery Delay Buckets vs Average Review Score
SELECT
    CASE
        WHEN delivery_delay_days <= -10 THEN '1. 10+ days early'
        WHEN delivery_delay_days <= -1  THEN '2. 1-9 days early'
        WHEN delivery_delay_days = 0    THEN '3. On exact due date'
        WHEN delivery_delay_days <= 3   THEN '4. 1-3 days late'
        WHEN delivery_delay_days <= 7   THEN '5. 4-7 days late'
        WHEN delivery_delay_days <= 14  THEN '6. 8-14 days late'
        ELSE '7. 15+ days late'
    END                                    AS delay_bucket,
    COUNT(*)                               AS orders,
    ROUND(AVG(delivery_days), 2)           AS avg_delivery_days,
    ROUND(AVG(review_score), 2)            AS avg_review_score,
    ROUND(100.0 * SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) / NULLIF(COUNT(review_score), 0), 2) AS pct_low_reviews_1_2
FROM fact_orders
WHERE valid_delivery_record = 1
GROUP BY delay_bucket
ORDER BY delay_bucket;

-- 10. Freight Ratio & Price Analysis by Top Categories
SELECT
    category,
    COUNT(*)                                         AS items_sold,
    ROUND(AVG(price), 2)                             AS avg_price_brl,
    ROUND(AVG(freight_value), 2)                     AS avg_freight_brl,
    ROUND(100.0 * SUM(freight_value) / NULLIF(SUM(price), 0), 2) AS freight_to_price_pct
FROM fact_order_items
WHERE is_delivered = 1
GROUP BY category
HAVING COUNT(*) >= 500
ORDER BY freight_to_price_pct DESC;
