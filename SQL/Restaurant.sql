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



