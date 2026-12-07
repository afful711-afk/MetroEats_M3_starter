-- Ensure customer history has valid, non-overlapping periods.
with versions as (
    select *,
        lead(effective_date) over (
            partition by customer_id
            order by effective_date, customer_key
        ) as next_effective_date
    from {{ ref('dim_customer') }}
)
select *
from versions
where effective_date is null
   or expiration_date <= effective_date
   or (
       next_effective_date is not null
       and (
           expiration_date is null
           or expiration_date > next_effective_date
       )
   )
