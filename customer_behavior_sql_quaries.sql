select * from customer limit 20;

-- Total revenue generated male vs female

select gender, SUM(purchase_amount) as revenue
from customer
group by gender;

-- Which customer used discound but still spend more than average purchase amount?

select customer_id, purchase_amount
from customer
where discount_applied = 'Yes'
and purchase_amount >= (select AVG(purchase_amount)from customer)

-- Top 5 product with highest avg reviewing rating

select item_purchased, AVG(review_rating) as "Average Product Rating"
from customer
group by item_purchased
order by AVG (review_rating) desc
limit 5

-- Comparing the average Purchase Amounts between Standard and Express Shipping. 

select shipping_type ,
AVG(purchase_amount)
FROM customer
where shipping_type in ('Standard','Express')
group by shipping_type;

-- Do subscribed customers spend more? Compare average spend and total revenue between subscribers and non-subscribers.

select subscription_status ,
COUNT (customer_id) as total_customers,
AVG(purchase_amount ) as avg_spend ,
sum(purchase_amount) as total_revenue
from customer
group by subscription_status
order by total_revenue, avg_spend desc;

-- 5 products have the highest percentage of purchases with discounts applied

select item_purchased, 
100 * SUM (CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) /COUNT (*)  AS discount_rate
from customer
group by item_purchased
order by discount_rate desc
limit 5;

-- Segment customers into New, Returning, and Loyal based on their total number of previous purchases, and show the count of each segment.

with customer_type as (
select customer_id, previous_purchases,
CASE 
    WHEN previous_purchases =1 THEN 'New'
	WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
    ELSE 'Loyal'
	END AS customer_segment
from customer
)

select customer_segment, count(*) as "Number of Customer"
from customer_type
group by customer_segment

-- The top 3 most purchased products within each category. 

with item_counts as (

select category,
item_purchased, 
COUNT(customer_id) as total_orders,
ROW_NUMBER() over(partition by category order by count(customer_id)Desc) as item_rank
from customer
group by category, item_purchased
)

select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank  <= 3 ;

-- Customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe.

SELECT subscription_status,
       COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

-- Revenue contribution of each age group.

select age_group,
SUM (purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc ;

