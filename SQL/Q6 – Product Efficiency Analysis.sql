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
