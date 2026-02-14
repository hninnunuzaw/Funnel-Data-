---funnel stages 
WITH funnel_stages AS (
  SELECT
    COUNT(DISTINCT CASE WHEN event_type = "page_view" THEN user_id END) AS stage_1_views,
    COUNT(DISTINCT CASE WHEN event_type = "add_to_cart" THEN user_id END) AS stage_2_carts,
    COUNT(DISTINCT CASE WHEN event_type = "checkout_start" THEN user_id END) AS stage_3_checkout,
    COUNT(DISTINCT CASE WHEN event_type = "payment_info" THEN user_id END) AS stage_4_payment,
    COUNT(DISTINCT CASE WHEN event_type = "purchase" THEN user_id END) AS stage_5_purchase
  FROM `subtle-torus-477212-v9.SQL_practice.user_events`
  WHERE event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY))
)

SELECT
  stage_1_views,
  stage_2_carts,
  ROUND(stage_2_carts * 100.0 / stage_1_views, 2) AS view_to_cart_rate,

  stage_3_checkout,
  ROUND(stage_3_checkout * 100.0 / stage_2_carts, 2) AS cart_to_checkout_rate,

  stage_4_payment,
  ROUND(stage_4_payment * 100.0 / stage_3_checkout, 2) AS checkout_to_payment_rate,

  stage_5_purchase,
  ROUND(stage_5_purchase * 100.0 / stage_4_payment, 2) AS payment_to_purchase_rate,

  ROUND(stage_5_purchase * 100.0 / stage_1_views, 2) AS overall_conversion_rate
FROM funnel_stages;

---funnel revenue
WITH  funnel_revenue AS (
  SELECT 
 ROUND(COUNT(DISTINCT CASE WHEN event_type = "page_view" THEN user_id END ),2) AS total_visitors,
  ROUND(COUNT(DISTINCT CASE WHEN event_type = "purchase" THEN user_id END ),2) AS total_buyers,
  ROUND(SUM(CASE WHEN event_type = "purchase" THEN amount END),2) AS total_revenue,
   ROUND(COUNT(CASE WHEN event_type = "purchase" THEN 1 END ),2)AS  total_orders

  FROM `subtle-torus-477212-v9.SQL_practice.user_events`
  WHERE event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY))
   
)
SELECT total_visitors,
total_buyers,
total_orders,
total_revenue,
ROUND(total_revenue / total_orders,2) AS avg_order_value,
ROUND(total_revenue / total_buyers,2) AS revenue_per_buyers,
ROUND(total_revenue / total_visitors,2) AS revenue_per_visitors

FROM funnel_revenue

---conventation rate by traffic source
WITH  source_funnel AS (
  SELECT 
traffic_source,
    COUNT(DISTINCT CASE WHEN event_type = "page_view" THEN user_id END) AS views,
    COUNT(DISTINCT CASE WHEN event_type = "add_to_cart" THEN user_id END) AS carts,
    COUNT(DISTINCT CASE WHEN event_type = "purchase" THEN user_id END) AS purchase,
  FROM `subtle-torus-477212-v9.SQL_practice.user_events`
  WHERE event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY))
  GROUP BY traffic_source
)

SELECT 
traffic_source,
views,
carts,
purchase,
 ROUND(carts * 100.0 / views, 2) AS cart_converation_rate,
  ROUND(purchase * 100.0 / views, 2) AS purchase_converation_rate,
  ROUND(purchase * 100.0 / carts, 2) AS cart_to_purchase_converation_rate,

  FROM source_funnel
  ORDER BY purchase DESC

---user journey per minutes 

WITH  user_journey AS (
  SELECT 
user_id,
  MIN(CASE WHEN event_type = "page_view" THEN event_date END) AS view_time,
    MIN(CASE WHEN event_type = "add_to_cart" THEN event_date END) AS carts_time,
    MIN(CASE WHEN event_type = "purchase" THEN event_date END) AS purchase_time
  FROM `subtle-torus-477212-v9.SQL_practice.user_events`
  WHERE event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY))
  GROUP BY user_id
  HAVING  MIN( CASE WHEN event_type = "purchase" THEN event_date END) IS NOT NULL 
)

SELECT 
COUNT(*) AS converted_users,
ROUND(AVG(TIMESTAMP_DIFF(carts_time,view_time, MINUTE)),2) AS avg_view_to_cart_minutes,
ROUND(AVG(TIMESTAMP_DIFF(purchase_time, carts_time, MINUTE)),2) AS avg_cart_to_purchase_minutes,
ROUND(AVG(TIMESTAMP_DIFF(carts_time, view_time, MINUTE)),2) AS total_journey_minutes
FROM user_journey

