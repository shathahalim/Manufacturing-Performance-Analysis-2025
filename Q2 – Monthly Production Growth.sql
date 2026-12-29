/*Q2 (Based on monthly production, calculate for each month:
- Total production.
-Previous month's production.
- Change in production.
- Percentage change from the previous month.
-performance treand
- Then identify the month with the largest growth and the month with 
the largest decrease.*/
 
with monthly_production as (
select sum(quantity_produced) as total_production ,
  date_format(production_date, '%Y-%m-01') as month_date
from production
where production_date >= '2025-01-01'
and production_date <'2026-01-01'
group by  month_date)
, month_copmareson as ( 
select total_production, month_date,
lag(total_production) 
over(order by month_date ) as previous_month_production
from monthly_production),

production_growth as (
select total_production,  month_date, previous_month_production,
(total_production - previous_month_production) as production_change,
case when previous_month_production is null then null
 else
 round((total_production - previous_month_production) /
 nullif(previous_month_production,0) * 100 ,2) end
 as production_change_pct 
 from month_copmareson),
 monthly_growth as
 (select total_production, month_date,
previous_month_production, production_change, production_change_pct,
 CASE
    WHEN production_change IS NULL THEN 'N/A'
    WHEN production_change > 0 THEN 'Increase'
    WHEN production_change < 0 THEN 'Decrease'
    WHEN production_change = 0 THEN 'No Change'
END as production_monthly_growth
 from production_growth ),
 
 monthly_ranking as
 (select total_production,  month_date,
previous_month_production, production_change, production_change_pct,
 production_monthly_growth,
 case
 when production_change_pct is null then null
 else 
  dense_rank() over (order by 
  case when
  production_change_pct is null then 1 else 0 end,
  production_change_pct desc) end as growth_rank,
  case
 when production_change_pct is null then null
 else
  dense_rank() over (order by
  case when production_change_pct is null then 1 else 0 end, 
  production_change_pct asc) end as decline_rank 
  from monthly_growth)
 
 select total_production,  month_date,
previous_month_production, production_change, production_change_pct,
 production_monthly_growth, growth_rank, decline_rank 
 from monthly_ranking 
 where growth_rank = 1 or decline_rank = 1
order by month_date asc ;
