# Manufacturing-Performance-Analysis-2025
SQL-based analysis of 2025 manufacturing performance, focusing on production trends, production line efficiency, operational stability, product mix, and machine downtime to identify performance gaps and support data-driven operational decisions.

/* Q1 (Calculate the total production indicators for each month during 2025:
 Total production volume.
Total operating hours.
Total energy consumption.
 Number of production runs.
Number of active production lines.*/

select sum(quantity_produced) as total_production,
 date_format(production_date, '%Y-%m-01') as month_date,
round(sum(production_hours),2) as total_production_hours, 
round(sum(energy_consumption),2) as total_energy_consumption ,
count(distinct(line_id)) as actives_line ,count(production_id) as production_operations
from production
where production_date >= '2025-01-01' and production_date<'2026-01-01'
group by  date_format(production_date, '%Y-%m-01')
order by date_format(production_date, '%Y-%m-01');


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


/*Q3
Analyze the performance of each production line throughout the year?
 Calculate for each line ID:
Total production.
 Total operating hours.
 Average production per operation.
 Production per hour.
 Total energy consumption.
 Energy consumption per unit.*/

select *
from production;
with line_production as (
select sum(quantity_produced) as total_production , line_id, year(production_date) as yaer,
sum(production_hours) as total_operation_hours ,
count(production_id) as production_operations,
round(sum(quantity_produced)/count(production_id), 2)
 as Average_production_per_operation, 
 sum(energy_consumption) as total_energy_consumptions
from production
where production_date >= '2025-01-01' and production_date < '2026-01-01'
group by line_id, yaer),

total_production_hours as
 (select total_production, line_id, total_operation_hours, production_operations,
 yaer,
 Average_production_per_operation, total_energy_consumptions, round(
 total_production/total_operation_hours, 2) as Production_per_hour ,
 total_energy_consumptions / total_production as energy_per_unit
 from line_production),
 line_production_rank as(
select total_production, line_id, total_operation_hours,yaer,
 production_operations,
 Average_production_per_operation,Production_per_hour ,
 energy_per_unit,
 round( total_energy_consumptions,2) as total_energy_consumptions ,
 dense_rank() over (order by Production_per_hour desc) as production_rank
 from total_production_hours)
 
 select total_production, line_id,round(total_operation_hours,2) as total_operation_hours,
 production_operations,yaer,
 Average_production_per_operation,Production_per_hour,
 energy_per_unit,total_energy_consumptions,
 production_rank
 from line_production_rank
 where production_rank =1;
 
 -- Q4
 /*Does the factory rely heavily on a specific production line?
 Which line ranks first in productivity?
And:
Which line ranks first in energy efficiency?*/

 with line_production as (
select line_id, sum(quantity_produced) as total_production , 
 sum(energy_consumption) as total_energy_consumptions,
 sum(production_hours) as total_operation_hours
 from production
 where production_date >= '2025-01-01' 
and production_date < '2026-01-01'
group by line_id),

lines_production_share as
(select line_id,total_production,total_energy_consumptions,total_operation_hours,
total_production/nullif(total_operation_hours,0) as Production_per_hour ,
 total_energy_consumptions /nullif(total_production,0) as energy_per_unit,
 total_production/ nullif(sum(total_production) over(),0) *100 as line_production_share
from line_production)

select line_id,
round(total_production,2) as total_production ,
line_production_share,
round(total_energy_consumptions,2) as total_energy_consumptions,
round(total_operation_hours,2) as total_operation_hours,
round(Production_per_hour,2) as Production_per_hour,
 round(energy_per_unit,2) as energy_per_unit,
 
 dense_rank() over(order  by Production_per_hour desc) as line_productivity_rank,
 dense_rank() over(order by energy_per_unit asc) as line_energy_efficiency_rank
 from lines_production_share
 order by line_production_share desc;
 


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




/*Q6

(Which product types generated the highest production output per operating hour, 
and how does their energy efficiency compare across product types during 2025)?*/

with product_types_Production as
(select product_type, year(production_date) as Production_year,
 sum(quantity_produced) as total_production,
 sum(production_hours) as total_production_hours,
 sum(energy_consumption) as total_energy_consumption
 from production
 where production_date >= '2025-01-01' and production_date < '2026-01-01'
 group by product_type, Production_year),
 
Production_Efficiency as 
(select product_type,Production_year,
round(total_production,2) as total_production,
 round(total_production_hours,2) as total_production_hours,
 total_production/ nullif(total_production_hours,0) as Production_per_Hour,
 round(total_energy_consumption,2) as total_energy_consumption,
total_energy_consumption / nullif(total_production,0) as Energy_per_Unit
 from product_types_Production) 
 
 select product_type, Production_year,
round(total_production,2) as total_production,
 round(total_production_hours,2) as total_production_hours,
 round( Production_per_Hour,2) as Production_per_Hour,
 round(total_energy_consumption,2) as total_energy_consumption,
 round(Energy_per_Unit,3) as Energy_per_Unitd,
 dense_rank() over(order by Production_per_Hour asc) as Production_per_Hour_Rank ,
 dense_rank() over(order by Energy_per_Unit desc) as Energy_per_Unitd_Rank 
 from Production_Efficiency 
 order by Production_per_Hour_rank asc;

with product_production as
(select product_type, sum(quantity_produced) as total_production,
 sum(production_hours) as total_production_hours,
 sum(energy_consumption) as total_energy_consumption,
 date_format(production_date, '%Y-%m-01') as month_date
from production
where production_date >= '2025-01-01' and production_date < '2026-01-01'
group by product_type, month_date),

Monthly_production_efficincy as 
 (select product_type, month_date ,total_production, total_energy_consumption, 
 (total_production/ nullif(total_production_hours,0)) as Production_per_Hour,
(total_energy_consumption /nullif(total_production,0)) as Energy_per_Unit
from product_production),

Efficiency_Rank as
(select product_type ,month_date, total_production, total_energy_consumption,
Production_per_Hour,Energy_per_Unit,
dense_rank() over(partition by month_date order by Production_per_Hour desc)
 as Monthly_Production_per_Hour_Rank,
dense_rank() over(partition by month_date order by Energy_per_Unit asc) 
as Monthly_Energy_per_Unit_Rank
from Monthly_production_efficincy)

select product_type ,month_date, 
round(total_production,2) as  total_production,
round(Production_per_Hour,2) as Production_per_Hour,
round( total_energy_consumption,2) as total_energy_consumption,
 round(Energy_per_Unit,2) as Energy_per_Unit,
Monthly_Production_per_Hour_Rank,
Monthly_Energy_per_Unit_Rank
from Efficiency_Rank
order by month_date, Monthly_Production_per_Hour_Rank asc;


/* Q7 — Production Line & Product Mix Analysis
 Business Question
Which production lines are most dependent on specific product types, 
 and how does product mix affect their production performance during 2025?*/

with Total_Production as
(select line_id, product_type,sum(quantity_produced) as total_production,
 sum(production_hours) as total_production_hours
 from production
 where production_date >= '2025-01-01' and production_date< '2026-01-01'
 group by line_id,product_type),
 
 
 lines_total_productions as
 (select line_id, product_type, total_production, total_production_hours,
 (total_production/ total_production_hours) as Production_per_Hour,
 sum(total_production) over(partition by line_id) as line_total_production
 from Total_Production),
 
 per_product_Production_from_Line_Production as
 (select line_id, product_type, total_production, total_production_hours,
 Production_per_Hour,line_total_production,
 round((total_production/line_total_production) *100, 2) as per_product_of_Line_Production
 from lines_total_productions),
 
 Product_Mix_Ranks as
 (select line_id, product_type, total_production, total_production_hours,
 Production_per_Hour,line_total_production,per_product_of_Line_Production,
 dense_rank() 
 over(partition by line_id order by per_product_of_Line_Production desc) as Product_Mix_Rank
 from per_product_Production_from_Line_Production)
 
 select line_id, product_type, total_production,line_total_production,
 Production_per_Hour,per_product_of_Line_Production, Product_Mix_Rank
 , case 
 when per_product_of_Line_Production = 0 then "no_production"
 when per_product_of_Line_Production <= 30 then "Minor"
 when per_product_of_Line_Production <= 60 then "Major"
 else "Dominant" 
 end as Product_Mix_Classification
 from Product_Mix_Ranks
 ;
 
 
 
/* Q8
How is production trending over time, and which months show signs 
  of sustained improvement or decline in production performance during 2025?*/
 
 with total_production as 
 (select sum(quantity_produced) as Total_Monthly_Production,
 date_format(production_date,'%Y-%m-01') as month_date
 from production
 where production_date >= '2025-01-01' and production_date <'2026-01-01'
 group by month_date 
 ),
 
 Previous_Month_Production as 
 (select Total_Monthly_Production, month_date,
 lag(Total_Monthly_Production) over(order by month_date) as Previous_Month_Production
 from total_production),
 
 Monthly_Growth as 
 (select Total_Monthly_Production, month_date
,Previous_Month_Production,

 case
 when Previous_Month_Production is null then null
 else round(
 ((Total_Monthly_Production - Previous_Month_Production)/
 nullif(Previous_Month_Production,0))*100 , 2)
 end as Monthly_growth_per,
 
 avg(Total_Monthly_Production) over(order by month_date
 rows between 2 preceding and current row) as three_month_moving_average,
 
 count(*) over(order by  month_date rows between 2 preceding and current row)
 as months_on_window

 from Previous_Month_Production),
 
 growth_trends as(
    SELECT*,
lag(monthly_growth_per, 1) over (order by month_date) as previous_month_growth,

lag(monthly_growth_per, 2) over(ORDER BY month_date) as two_months_ago_growth
    from monthly_growth
)

SELECT
    month_date,
    round(total_monthly_production, 2) as total_monthly_production,

    round(previous_month_production, 2) as previous_month_production,

    monthly_growth_per,

    round(three_month_moving_average, 2) as three_month_moving_average,

    CASE
        when months_on_window = 3
        then round(three_month_moving_average, 2)
        else null
    end as complete_three_month_moving_average,

    previous_month_growth,
    two_months_ago_growth,

    case
        when monthly_growth_per is null
            then 'Insufficient Data'

        when monthly_growth_per > 2
         and previous_month_growth > 2
         and two_months_ago_growth > 2
            then 'Sustained Improvement'

        when monthly_growth_per < -2
         and previous_month_growth < -2
         and two_months_ago_growth < -2
            then 'Sustained Decline'

        when monthly_growth_per > 2
            then 'Improving'

        when monthly_growth_per >= -2
            then 'Stable'

        else 'Declining'
    end as production_trend_classification

from growth_trends
order by month_date;
 

 
 
/*Q9
  Which production lines record the highest downtime,
  and what are the primary causes of this downtime disrupting operations?
  Is high downtime linked to reduced production efficiency?*/
 
with hole_production_hours as 
 (select sum(production_hours) as total_production_hours, 
 line_id
 from production
 where production_date >= '2025-01-01' and production_date < '2026-01-01'
 group by line_id),
 
 lines_downtime as
 (select MD.line_id as  line_id_M , sum(downtime_hours) as total_downtime_hours,
count(downtime_id) as downtime_events ,
 avg(downtime_hours) as average_downtime_hours
 from machine_downtime as MD inner join production as P
 on MD.production_id = P.production_id
 where P.production_date >= '2025-01-01' and P.production_date < '2026-01-01'
 group by MD.line_id 
 ),
 
 line_downtime_ratio as
(select  total_production_hours, total_downtime_hours, line_id_M,
downtime_events, average_downtime_hours,
(total_downtime_hours/nullif(total_production_hours,0 ))*100 as downtime_ratio
from hole_production_hours  as h  left join lines_downtime as l
on h.line_id= l.line_id_M
)

select line_id_M,
round(total_production_hours,2) as total_production_hours , 
round(total_downtime_hours, 2) as total_downtime_hours,
round( downtime_events,2) as downtime_events,
round(average_downtime_hours,2) as average_downtime_hours, 
round(downtime_ratio,2) as downtime_ratio,
case
 when total_downtime_hours is null then 'no downtime recorded'
 when downtime_ratio <= 10 then 'low'
 when downtime_ratio <= 20 then 'medium'
 else 'high' 
 end as downtime_classification
 from line_downtime_ratio
 order by total_downtime_hours desc;
 
 
 with downtime_hours_by_reasons as
 (select sum(downtime_hours) as total_downtime_hours_by_reason, 
 downtime_reason, MD.line_id
 from machine_downtime as md inner join production as p
 on md.production_id = p.production_id
 where production_date >='2025-01-01' and production_date <'2026-01-01'
 group by downtime_reason, MD.line_id
 ),
 
 downtime_hours_for_line as
 
 (select  total_downtime_hours_by_reason,
sum(total_downtime_hours_by_reason) over (partition by line_id)
 as total_downtime_hours_for_line ,
 line_id, downtime_reason
from downtime_hours_by_reasons)


(select line_id,
round(total_downtime_hours_by_reason,2) as total_downtime_hours_by_reason ,
round(total_downtime_hours_for_line, 2) as total_downtime_hours_for_line, 
downtime_reason
, round((total_downtime_hours_by_reason/ 
nullif(total_downtime_hours_for_line,0))* 100, 2) as downtime_per_cause_by_reason
from downtime_hours_for_line 
order by downtime_per_cause_by_reason desc);


with line_production_efficiency as
  (select  line_id,  product_type, sum(quantity_produced) as total_production,
 sum(production_hours) as total_production_hours,
 sum(energy_consumption) as total_energy_consumption,
 sum(quantity_produced)/nullif(sum(production_hours),0) as production_per_hours,
 sum(energy_consumption)/nullif(sum(quantity_produced),0) as energy_per_unit
 from production
 where production_date >= '2025-01-01' and production_date < '2026-01-01'
 group by line_id,product_type),
 
 line_downtime_hours_by_Product_type as
 (select  MD.line_id, product_type,
sum(downtime_hours) as total_downtime_hours
from machine_downtime  as MD
inner join production as P
on MD.production_id = P.production_id
 where production_date >= '2025-01-01' and production_date < '2026-01-01'
group by line_id,  product_type)

select E.line_id, E.product_type, round(total_production,2) as total_production,
round(total_production_hours,2) as total_production_hours,
round( total_energy_consumption,2) as  total_energy_consumption,
round(production_per_hours,2) as production_per_hours,
round( energy_per_unit,2) as  energy_per_unit,
round(total_downtime_hours,2) as total_downtime_hours,
round(l. total_downtime_hours/
 nullif(E.total_production_hours,0) *100,2) as downtime_ratio
from line_production_efficiency as E inner join line_downtime_hours_by_Product_type as L
on E.line_id = L.line_id and E.product_type = L.product_type
order by downtime_ratio desc;
