 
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
