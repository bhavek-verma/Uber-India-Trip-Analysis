create database uber_project

use uber_project

select * from uber_trips limit 10

select round(sum(fare_inr),2) as revenue from uber_trips

select city,round(sum(fare_inr),2) as revenue from uber_trips
group by city
order by revenue desc
limit 5

select ride_type, count(*) as trips from uber_trips
group by ride_type
order by trips desc

select trip_status, count(*) from uber_trips
group by trip_status 
order by count(*) desc

select max(fare_inr),min(fare_inr),round(avg(fare_inr),1) from uber_trips

select ride_type,round(avg(distance_km),1) from uber_trips
where trip_status = "Completed"
group by ride_type

with payment_count as (select city,payment_method , count(*) as total,
rank() over(partition by city order by count(*) desc) as rnk from uber_trips
group by city,payment_method)

select city,payment_method,total from payment_count
where rnk = 1

select city,count(*) as Trips from uber_trips
where surge_multiplier > 1.0 and fare_inr >=500
group by city
order by Trips desc

SELECT 
    city,
    COUNT(*) AS total_trips,
    SUM(CASE WHEN trip_status LIKE 'Cancelled%' THEN 1 ELSE 0 END) AS cancelled_trips,
    ROUND(
        SUM(CASE WHEN trip_status LIKE 'Cancelled%' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
    2) AS cancellation_rate_pct
FROM uber_trips
GROUP BY city
ORDER BY cancellation_rate_pct DESC;

select city,round(avg(driver_rating),2),
rank() over(order by avg(driver_rating) desc) as city_rank
from uber_trips
group by city

SELECT
    COUNT(DISTINCT trip_id) AS unique_high_fare_trips
FROM uber_trips
WHERE fare_inr > 1000;

WITH city_ride_revenue AS (
    SELECT
        city,
        ride_type,
        SUM(fare_inr) AS revenue
    FROM uber_trips
    GROUP BY city, ride_type
),

ranked_revenue AS (
    SELECT *,
           ROW_NUMBER() OVER(
               PARTITION BY city
               ORDER BY revenue DESC
           ) AS rn
    FROM city_ride_revenue
)

SELECT
    city,
    ride_type,
    revenue
FROM ranked_revenue
WHERE rn = 1;

WITH monthly_revenue AS (
    SELECT
        trip_year,
        trip_month,
        SUM(fare_inr) AS revenue
    FROM uber_trips
    GROUP BY trip_year, trip_month
)

SELECT *
FROM (
    SELECT *,
           ROW_NUMBER() OVER(
               PARTITION BY trip_year
               ORDER BY revenue DESC
           ) AS rn
    FROM monthly_revenue
) t
WHERE rn = 1;

SELECT city,
round(AVG(driver_rating),2) AS avg_rating
FROM uber_trips
GROUP BY city
ORDER BY avg_rating DESC;

SELECT payment_method,
COUNT(*) AS total_transactions
FROM uber_trips
GROUP BY payment_method;

select city, round(sum(fare_inr),2),
dense_rank() over(order by sum(fare_inr) desc) as revenue
from uber_trips
group by city

with monthly_revenue as( select trip_year,trip_month, 
round(sum(fare_inr),2) as revenue from uber_trips
group by trip_year,trip_month
)

select trip_year,trip_month,
revenue,
lag(revenue) over( order by trip_year,trip_month ) as previous_month
from monthly_revenue

with monthly_revenue as( select trip_year,trip_month, 
round(sum(fare_inr),2) as revenue from uber_trips
group by trip_year,trip_month
)

select trip_year,trip_month,
revenue,
lead(revenue) over( order by trip_year,trip_month ) as next_month
from monthly_revenue