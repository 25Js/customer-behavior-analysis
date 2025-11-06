create database onlineshopping; 
use onlineshopping;
drop table cutomer_behavior;
-- what is the total revenue generated based on gender?
SELECT
    gender,
    SUM(`purchase_amount_(usd)`) AS revenue
FROM
    customer_behavior
GROUP BY
    gender;
-- which customer used discount but still spend more puchase(avg)?
select customer_id, `purchase_amount_(usd)`
from customer_behavior
where discount_applied='Yes' and `purchase_amount_(usd)`>=(select avg(`purchase_amount_(usd)`) from customer_behavior);

-- what are the top 5 product with the average review rating?
select item_purchased, round(avg(review_rating),2) as "average product rating"
from customer_behavior
group by item_purchased
order by avg(review_rating) desc
limit 5;
 
 
 select shipping_type, avg(`purchase_amount_(usd)`)
 from customer_behavior
 where shipping_type in ('Sandard', 'Express')
 group by shipping_type;
 -- do subscribe customer spend more? compare avg spend vs total revenue between subscribed and not subscribed?
 select subscription_status,
 count(customer_id) as total_customer,
 round(avg(`purchase_amount_(usd)`),2) as average_spend,
 round(sum(`purchase_amount_(usd)`),2) as total_revenue
 from customer_behavior
 group by subscription_status
 order by total_revenue,average_spend desc;
 
 
 -- segment customers into new returning and loyal on their total number of previous purchases
SELECT 
  item_purchased,
  ROUND(
    100.0 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)
    / COUNT(*),
    2
  ) AS discount_rate
FROM customer_behavior
GROUP BY item_purchased
ORDER BY discount_rate DESC
LIMIT 5;

-- what are the top 3 purchase products within each category
WITH customer_type AS (
  SELECT
    customer_id,
    previous_purchases,
    CASE
      WHEN previous_purchases = 1 THEN 'New'
      WHEN previous_purchases BETWEEN 2 AND 10 THEN 'returning'
      ELSE 'loyal'
    END AS customer_segment
  FROM customer_behavior
)
SELECT
  customer_segment,
  COUNT(*) AS number_of_customers
FROM customer_type
GROUP BY customer_segment;


WITH item_counts AS (
  SELECT
    category,
    item_purchased,
    COUNT(customer_id) AS total_orders,
    ROW_NUMBER() OVER (
      PARTITION BY category
      ORDER BY COUNT(customer_id) DESC
    ) AS item_rank
  FROM customer_behavior
  GROUP BY category, item_purchased
)
SELECT *
FROM item_counts
WHERE item_rank = 1;  

-- are the customer who are repeate buyers(more than 5 purchases) also likely to subscribe?

select
 subscription_status,
count(customer_id) as repeat_buyers
from customer_behavior
where previous_purchases>5
group by subscription_status;



-- what is the revenue contribution of each group?
select aged_group,
sum(`purchase_amount_(usd)`) as total_revenue
from customer_behavior
group by aged_group
order by total_revenue desc;


