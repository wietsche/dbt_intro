-- Model 1: clean the raw seed and keep only completed orders.
select
    order_id,
    upper(customer) as customer,
    amount
from {{ ref('raw_orders') }}
where status = 'completed'
