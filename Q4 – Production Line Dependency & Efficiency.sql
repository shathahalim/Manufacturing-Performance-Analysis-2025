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
 

