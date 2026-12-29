-- Q5
/*Analyze the stability of monthly production for each production line throughout 2025,
 and identify the lines that experience the highest production volatility 
 from month to month.*/
 
 with lines_monthly_Production as
 (select line_id, date_format(production_date, '%Y-%m-01') as month_date,
 sum(quantity_produced) as total_production
 from production
 where production_date >='2025-01-01' and production_date< '2026-01-01'
 group by line_id, month_date),
 
previous_month_productions as 
 (select line_id, month_date, total_production,
 lag(total_production)
 over (partition by line_id order by month_date ) as previous_month_production
 from lines_monthly_Production),
 
line_stability as
 (select line_id, 
 sum(total_production) as total_production, count(*) as recorded_month,
 avg(total_production) as avg_monthly_productions,
 stddev_pop(total_production) as stddev_line_production,
 max(total_production) as max_total_production,
 min(total_production) as min_total_production,
stddev_pop(total_production)/ nullif(avg(total_production),0) *100 as CV_line_production,

(max(total_production) - min(total_production))/ 
nullif(min(total_production),0) *100
as RR_line_production,

avg(case
when previous_month_production > 0
then abs((total_production - previous_month_production)/
 nullif(previous_month_production,0))
 * 100 end) as MAMC_line_production 

from previous_month_productions
group by line_id)

select line_id, 
total_production,
 recorded_month,
round(avg_monthly_productions,2) as avg_monthly_productions,
round(stddev_line_production,2) as stddev_line_production,
 round(CV_line_production,3) as CV_line_production,
 round(RR_line_production,2) as RR_line_production,
 round(MAMC_line_production,2) as MAMC_line_production,
 dense_rank() over(order by CV_line_production desc) as production_volatility_rank
 from line_stability
 order by production_volatility_rank asc;

 
 
 /*production volatility 
 from month to month*/
 
 with lines_monthly_Production as
 (select line_id, date_format(production_date, '%Y-%m-01') as month_date,
 sum(quantity_produced) as total_production
 from production
 where production_date >='2025-01-01' and production_date< '2026-01-01'
 group by line_id, month_date),
 
previous_month_productions as 
 (select line_id,month_date, total_production,
 lag(total_production)
 over (partition by line_id order by month_date) as previous_month_production,
 avg(total_production) 
 over (partition by line_id ) as avg_monthly_productions,
 stddev_pop(total_production) 
 over (partition by line_id)  as stddev_line_production,
 max(total_production) over (partition by line_id ) as max_total_production,
 min(total_production) over (partition by line_id ) as min_total_production
 from lines_monthly_Production),
 
 cv_production as  
(select line_id, month_date, total_production, previous_month_production,
avg_monthly_productions,stddev_line_production,
stddev_line_production/ nullif(avg_monthly_productions,0) *100 as CV_line_production,
(max_total_production-min_total_production)/ nullif(min_total_production,0) *100
as RR_line_production,
avg(case
when previous_month_production > 0
then abs((total_production - previous_month_production)/ previous_month_production )
 * 100 end)
 over (partition by line_id) 
 as MAMC_line_production 
from previous_month_productions)

select line_id, month_date, 
total_production,
 previous_month_production,
round(avg_monthly_productions,2) as avg_monthly_productions,
round(stddev_line_production,2) as stddev_line_production,
 round(CV_line_production,3) as CV_line_production,
 round(RR_line_production,2) as RR_line_production,
 round(MAMC_line_production,2) as MAMC_line_production,
 dense_rank() over(order by CV_line_production desc)
 from cv_production
 order by CV_line_production desc;


