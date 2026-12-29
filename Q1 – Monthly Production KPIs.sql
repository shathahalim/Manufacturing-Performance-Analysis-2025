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
