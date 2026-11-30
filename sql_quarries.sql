-- Q1. what is the total reveanue genergated by male vs. female customers?

use customer_data;
select gender, sum(purchase_amount) as revanue
from customer
group by gender;

-- Q2. which customer used a discount but still spent more then the average purchase amount?

 select customer_id, purchase_amount
 from customer
 where discount_applied = "yes" and purchase_amount >= (select avg(purchase_amount)from customer);
 
-- Q3. which are the top 5 product with the highest average review rating?

select item_purchased, Round(avg(review_rating),2)as "average product rating"
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5;

-- Q4.  Compare the averegae purchase amount between standard and express shipping. 

select shipping_type,
round(avg(purchase_amount),2)
from customer
where shipping_type in ('standard','express')
group by shipping_type;

-- Q5. Do susbscribe customer spend more?Compare 
-- average spend and total revenue between subscribers and non-subscribers


select subscription_status,
count(customer_id) as total_customers,
round(avg(purchase_amount),2) as avg_spend,
round(sum(purchase_amount),2)  as total_revenue
from customer
group by subscription_status
order by total_revenue, avg_spend desc;

-- Q6. Which 5 product have the highest percentage of purchase with discount applied?

select item_purchased,
round(sum(case when discount_applied = "yes" then 1 else 0 end)/count(*) * 100,2) as discount_rate
from customer
group by item_purchased
order by discount_rate desc
limit 5;

-- Q7. Segment customer into new, returning, and loyal based on their total
-- number of previous purchase, and show the count of each segment.

with customer_type as (
select customer_id, previous_purchases,
case
when previous_purchases = 1 then 'new'
when previous_purchases between 2 and 10 then "returning"
else 'Loyal'
end as customer_segment
from customer
)
select customer_segment, count(*) as "number of customers"
from customer_type
group by customer_segment;

-- Q8. what are the top 3 most purchase product within each category?
with item_counts as (
select category,
item_purchased,
count(customer_id) as total_orders,
row_number() over(partition by category order by count(customer_id) desc) as Item_rank
from customer
group by category, Item_purchased
)
select item_rank, category, Item_purchased, total_orders
from item_counts
where item_rank <= 3;

-- Q9. Are customers who are repeat buyers 
-- (more then 5 previous purchases) also likely to subscribe?

select subscription_status,
count(customer_id) as repeat_buyers 
from customer
where previous_purchases > 5
group by subscription_status;

-- Q10 what is the revenue contribution of each age group?
select age_group,
sum(purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc;
