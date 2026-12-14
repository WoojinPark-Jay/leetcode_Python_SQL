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







