-- Model 2: depends on stg_orders via ref(), so dbt always builds it second.
select
    customer,
    count(*)    as orders,
    sum(amount) as revenue,
    '{{ target.name }}' as built_for   -- shows which environment built this table
from {{ ref('stg_orders') }}
group by customer
order by revenue desc
