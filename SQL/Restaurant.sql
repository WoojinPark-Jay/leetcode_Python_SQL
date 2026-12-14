select restaurant_id,
  count(*) as total_orders.
  sum(case when status ='done' then 1 else 0 end) as completed_orders,
  round(100.0 * sum(case when status ='done' then 1 else 0 end)/ nullif(count(*),0),1) as completion_pct
from orders
group by restaurant_id


--pandas에서는 COALESCE가 fillna(), NULLIF가 replace(0, np.nan)이에요.

-- orders 
| order_id | restaurant_id | amount | status    |
| -------- | ------------- | ------ | --------- |
| 1        | R1            | 100    | done      |
| 2        | R1            | 200    | done      |
| 3        | R2            | 300    | done      |
| 4        | R3            | 250    | done      |
| 5        | R4            | 150    | done      |
| 6        | R4            | 100    | done      |
| 7        | R5            | 100    | done      |
| 8        | R5            | 500    | cancelled |
| 9        | R6            | 400    | cancelled |

with revenue as (
  select 
    restaurant_id,
    sum(amount) as revenue
  from orders
  where status = 'done'
  group by restaurant_id
),
ranked as (
  select *,
    row_number() over (order by revenue desc, restaurant_id) as rn
    rank() over (order by revenue desc) as rnk
    dense_rank() over (order by revenue desc) as drnk
  from revenue
)
select * 
from ranked 
order by revenue desc, restaurant_id 


  
| restaurant_id | revenue | rn (ROW_NUMBER) | rnk (RANK) | drnk (DENSE_RANK) |
| ------------- | ------- | --------------- | ---------- | ----------------- |
| R1            | 300     | 1               | 1          | 1                 |
| R2            | 300     | 2               | 1          | 1                 |
| R3            | 250     | 3               | 3          | 2                 |
| R4            | 250     | 4               | 3          | 2                 |
| R5            | 100     | 5               | 5          | 3                 |



with t as (
  select *, row_number() over (partition by user_id order by ts) as rn
  from transactions
)
select * from t where rn =1 ; 

| user_id | ts    | amount | rn     |
| ------- | ----- | ------ | ------ |
| A       | 11-01 | 20     | 1 ← 선택 |
| A       | 11-03 | 250    | 2      |
| B       | 11-02 | 15     | 1 ← 선택 |



-- transactions

| user_id | ts    | amount |
| ------- | ----- | ------ |
| A       | 11-01 | 20     |
| A       | 11-03 | 50     |
| A       | 11-10 | 30     |
| B       | 11-02 | 100    |
| B       | 11-05 | 80     |



SELECT user_id, ts, amount,
  LAG(amount)  OVER (PARTITION BY user_id ORDER BY ts) AS prev_amount,
  LEAD(amount) OVER (PARTITION BY user_id ORDER BY ts) AS next_amount
FROM transactions;

| user_id | ts    | amount | prev_amount (LAG) | next_amount (LEAD) |
| ------- | ----- | ------ | ----------------- | ------------------ |
| A       | 11-01 | 20     | NULL              | 50                 |
| A       | 11-03 | 50     | 20                | 30                 |
| A       | 11-10 | 30     | 50                | NULL               |
| B       | 11-02 | 100    | NULL              | 80                 |
| B       | 11-05 | 80     | 100               | NULL               |



-- monthly_revenue

| restaurant_id | month   | revenue |
| ------------- | ------- | ------- |
| R1            | 2026-01 | 100     |
| R1            | 2026-02 | 120     |
| R1            | 2026-03 | 90      |


select restaurant_id, month,
  lag(revenue) over (partition by restuarant_id order by month) as prev_rev,
  round (100.0 * (revenue - lag(revenue) over (partition by restuarant_id order by month)) 
  / nullif( lag(revenue) over (partition by restuarant_id order by month),0) ,1) as mon_pct 
from monthly_revenue






| store_id | orders |
| -------- | ------ |
| S1       | 10     |
| S2       | 0      |
| S3       | NULL   |
| S4       | 5      |


  
SELECT
  store_id,
  orders,
  NULLIF(orders, 0)                       AS nullif_0,
  COALESCE(orders, 0)                     AS coalesce_0,
  COALESCE(NULLIF(orders, 0), -1)         AS both_combined,
  100.0 / NULLIF(orders, 0)               AS safe_div,
  COALESCE(100.0 / NULLIF(orders, 0), 0)  AS safe_div_filled
FROM stores;

| store_id | orders | nullif_0 | coalesce_0 | both_combined | safe_div | safe_div_filled |
| -------- | ------ | -------- | ---------- | ------------- | -------- | --------------- |
| S1       | 10     | 10       | 10         | 10            | 10.0     | 10.0            |
| S2       | 0      | NULL     | 0          | −1            | NULL     | 0               |
| S3       | NULL   | NULL     | 0          | −1            | NULL     | 0               |
| S4       | 5      | 5        | 5          | 5             | 20.0     | 20.0            |

| 컬럼              | 하는 일                     | 값이 바뀐 행        |
| --------------- | ------------------------ | -------------- |
| nullif_0        | 0 → NULL                 | S2 (0 → NULL)  |
| coalesce_0      | NULL → 0                 | S3 (NULL → 0)  |
| both_combined   | 0을 NULL로 바꾼 뒤, NULL을 −1로 | S2, S3 둘 다 −1  |
| safe_div        | 0으로 나누기 방지               | S2는 에러 대신 NULL |
| safe_div_filled | 위 결과의 NULL을 0으로          | S2, S3 둘 다 0   |





--tx 
| tx_id | user_id | ts (DATETIME)       | amount |
| ----- | ------- | ------------------- | ------ |
| 1     | U1      | 2026-03-01 09:15:00 | 20     |
| 2     | U1      | 2026-03-01 09:17:00 | 20     |
| 3     | U1      | 2026-03-03 22:40:00 | 50     |
| 4     | U2      | 2026-03-02 14:00:00 | 100    |
| 5     | U2      | 2026-03-09 10:30:00 | 30     |
| 6     | U1      | 2026-03-10 08:00:00 | 15     |
| 7     | U2      | 2026-04-05 19:45:00 | 60     |


select 
  tx_id, ts,
  date(ts) as d,
  year(ts) as y,
  month(ts) as m,
  day(ts) as  dd,
  hour(ts) as h,
  minute(ts) as mi,
  quarter(ts) as q
from tx 
| tx_id | d          | y    | m | dd | h  | mi | q |
| ----- | ---------- | ---- | - | -- | -- | -- | - |
| 1     | 2026-03-01 | 2026 | 3 | 1  | 9  | 15 | 1 |
| 2     | 2026-03-01 | 2026 | 3 | 1  | 9  | 17 | 1 |
| 3     | 2026-03-03 | 2026 | 3 | 3  | 22 | 40 | 1 |
| 4     | 2026-03-02 | 2026 | 3 | 2  | 14 | 0  | 1 |
| 5     | 2026-03-09 | 2026 | 3 | 9  | 10 | 30 | 1 |
| 6     | 2026-03-10 | 2026 | 3 | 10 | 8  | 0  | 1 |
| 7     | 2026-04-05 | 2026 | 4 | 5  | 19 | 45 | 2 |


select 
  tx_id,date(ts) as d,
  dayofweek(ts) as dow,
  weekday(ts) as wd,
  dayname(ts) as dname
from tx

| tx_id | d     | dow | wd | dname   |
| ----- | ----- | --- | -- | ------- |
| 1     | 03-01 | 1   | 6  | Sunday  |
| 3     | 03-03 | 3   | 1  | Tuesday |
| 4     | 03-02 | 2   | 0  | Monday  |
| 7     | 04-05 | 1   | 6  | Sunday  |



select 
  tx_id,
  date_format(ts, '%Y-%m') as ym
from tx


-- 최근 30일
WHERE ts >= CURRENT_DATE - INTERVAL 30 DAY

-- 오늘 하루
WHERE ts >= CURRENT_DATE
  AND ts <  CURRENT_DATE + INTERVAL 1 DAY

-- 지난달 전체
WHERE ts >= DATE_FORMAT(CURRENT_DATE - INTERVAL 1 MONTH, '%Y-%m-01')
  AND ts <  DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')

-- 가입 후 경과 일수
SELECT user_id, DATEDIFF(CURRENT_DATE, signup_date) AS days_since_signup
where order_date between current_date - interval 6 day and current_date










