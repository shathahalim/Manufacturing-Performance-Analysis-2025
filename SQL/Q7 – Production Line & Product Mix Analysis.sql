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
 
 
