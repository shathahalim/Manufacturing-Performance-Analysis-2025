/*Q9
  Which production lines record the highest downtime,
  and what are the primary causes of this downtime disrupting operations?
  Is high downtime linked to reduced production efficiency?*/
 Part 1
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
 
 Part 2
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

Part 3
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
