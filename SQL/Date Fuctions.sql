select * from orders
where orders_ts > TIMESTAMP '2026-01-01 00:00:00' 
  and orders_ts < TIMESTAMP '2026-02-01 00:00:00';

-- WHERE order_ts BETWEEN '2026-01-01' AND '2026-01-31'  (x) 


SELECT
    SUM(amount) AS revenue
FROM orders
WHERE order_ts >= CURRENT_DATE - INTERVAL '7 days'
  AND order_ts <  CURRENT_DATE;


SELECT
    SUM(amount) AS revenue
FROM orders
WHERE order_ts >= CURRENT_TIMESTAMP - INTERVAL '168 hours' 
  AND order_ts <  CURRENT_TIMESTAMP;


SELECT
    DATE_TRUNC('month', order_ts) AS sales_month,
    SUM(amount) AS revenue,
    COUNT(DISTINCT user_id) AS purchasing_users
FROM orders
GROUP BY DATE_TRUNC('month', order_ts)
ORDER BY sales_month;


-- 해당 파트만 뽑는 케이스 함수 
EXTRACT(MONTH FROM order_ts)   -- 2
EXTRACT(DAY   FROM order_ts)   -- 20
EXTRACT(YEAR  FROM order_ts)   -- 2026
EXTRACT(HOUR  FROM order_ts)   -- 18
EXTRACT(DOW   FROM order_ts)   -- 요일 (0 = 일요일 ~ 6 = 토요일)

TO_CHAR(order_ts, 'MM')       -- '02'
TO_CHAR(order_ts, 'DD')       -- '20'
TO_CHAR(order_ts, 'YYYY-MM')  -- '2026-02'
TO_CHAR(order_ts, 'Dy')       -- 'Fri'



with order_history as (
select user_id,
  order_id,
  order_ts,
  LAG(order_ts) OVER ( PARTITION BY user_id 
    ORDER BY order_ts, order_id) as prev_order_ts
from orders
)
SELECT
    user_id,
    order_id,
    order_ts,
    prev_order_ts,
    CAST(order_ts AS DATE)
        - CAST(prev_order_ts AS DATE) AS days_since_prev_order
FROM order_history
ORDER BY user_id, order_ts, order_id;





