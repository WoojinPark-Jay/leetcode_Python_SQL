select restaurant_id,
  count(*) as total_orders.
  sum(case when status ='done' then 1 else 0 end) as completed_orders,
  round(100.0 * sum(case when status ='done' then 1 else 0 end)/ nullif(count(*),0),1) as completion_pct
from orders
group by restaurant_id
