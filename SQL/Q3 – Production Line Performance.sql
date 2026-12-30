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
 order by production_rank asc;
 
