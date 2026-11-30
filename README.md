# Customer_behaviour.data
data analytics project 

🛍️ Customer Buying Behaviour Analysis

An end-to-end data analysis project on 3,900 retail purchases, using Python, MySQL, Power BI and Gamma to uncover spending patterns, customer segments, product preferences and subscription behaviour, and to turn them into business recommendations.

Table of Contents
Business Problem
Dataset
Project Workflow
Tools & Technologies
Repository Structure
Step 1: Data Loading & Cleaning (Python)
Step 2: Exploratory Data Analysis (EDA)
Step 3: SQL Analysis (MySQL)
Step 4: Power BI Dashboard
Step 5: Presentation (Gamma)
Key Insights
Business Recommendations
How to Run This Project
Author


Business Problem

A retail business wants to understand how its customers buy so it can make better decisions on marketing, pricing and retention. This project answers questions such as:

Which customer groups (gender, age) generate the most revenue?
Do discounts attract high-spending customers, and which products rely on discounts most?
Which products are top-rated and which are best sellers in each category?
Does the shipping type or subscription status change how much customers spend?
How loyal are customers, and who are the repeat buyers worth rewarding?

Goal: uncover insights into spending patterns, customer segments, product preferences and subscription behaviour to guide strategic business decisions.

📂 Dataset
Item	Details
Source file	customer_shopping_behavior.csv (raw)
Rows	3,900
Columns	18
Missing values	37 in Review Rating

Column groups

Group	Columns
Customer demographics	Customer ID, Age, Gender, Location, Subscription Status
Purchase details	Item Purchased, Category, Purchase Amount (USD), Size, Color, Season
Shopping behaviour	Discount Applied, Promo Code Used, Previous Purchases, Frequency of Purchases, Review Rating, Shipping Type, Payment Method

Data files

Raw data: data/raw/customer_shopping_behavior.csv
Clean data: data/cleaned/customer_shopping_behavior_cleaned.csv (output of the Python notebook, also loaded into MySQL)
🔄 Project Workflow
Raw CSV  →  Python (clean + feature engineering + EDA)  →  MySQL (business queries)
                                                              ↓
                              Gamma presentation  ←  Power BI dashboard
🧰 Tools & Technologies
Python: pandas, (matplotlib / seaborn for EDA), SQLAlchemy / mysql-connector, Jupyter Notebook
MySQL: business-question analysis
Power BI: interactive dashboard
Gamma: final presentation
🗂️ Repository Structure
customer-buying-behaviour-analysis/
│
├── data/
│   ├── raw/
│   │   └── customer_shopping_behavior.csv
│   └── cleaned/
│       └── customer_shopping_behavior_cleaned.csv
│
├── notebooks/
│   └── customer_behaviour_analysis.ipynb      # loading, cleaning, feature engineering, EDA
│
├── sql/
│   └── business_queries.sql                   # all MySQL analysis queries
│
├── dashboard/
│   └── Custmomer_behavior_dashbaord.pbix      # Power BI dashboard
│
├── presentation/
│   └── Customer-Buying-Behaviour-Analysis.pdf # Gamma presentation (exported)
│
├── docs/
│   └── Summery_of_project.docx                # written project summary
│
└── README.md

Adjust the folder and file names above to match your repository.

Step 1: Data Loading & Cleaning (Python)

Done in a Jupyter Notebook:

Data loading: imported the CSV with pandas.
Initial inspection: used df.info() for structure and df.describe() for summary statistics.
Missing data handling: found 37 null values in Review Rating and filled them with the median rating of each product category.
Column standardisation: renamed columns to clean, consistent names (snake_case).
Feature engineering:
age_group: customer ages grouped into ranges.
purchase_frequency_days: the text purchase frequency (Weekly, Monthly, ...) converted into a number of days.
Data consistency check: confirmed discount_applied and promo_code_used carry the same information, so promo_code_used was dropped as redundant.
Database integration: connected Python to MySQL and loaded the cleaned DataFrame for SQL analysis.
python
import pandas as pd

df = pd.read_csv("data/raw/customer_shopping_behavior.csv")
df.info()
df.describe()

# Fill missing ratings with the median rating of each category
df["Review Rating"] = df.groupby("Category")["Review Rating"].transform(
    lambda x: x.fillna(x.median())
)
Step 2: Exploratory Data Analysis (EDA)

EDA was used to understand the data before writing SQL:

Structure, data types and summary statistics (info(), describe())
Missing value and duplicate checks
Distribution of age, purchase amount and review rating
Category, season, shipping type, payment method and subscription breakdowns
Relationship checks between discounts, subscriptions and spending

📓 See notebooks/customer_behaviour_analysis.ipynb for the full code and charts.

Step 3: SQL Analysis (MySQL)

The cleaned data was queried in MySQL to answer 10 business questions:

#	Business question	Output
1	Revenue by gender: total revenue from male vs female customers	Revenue per gender

2	High-spending discount users: customers who used a discount but spent more than the average purchase amount	Customer list

3	Highest rated products: top 5 products by average review rating	Top 5 list

4	Shipping type: average purchase amount for Standard vs Express shipping	Average per type

5	Subscription value: average spend and total revenue, subscribers vs non-subscribers	Comparison table

6	Discount-dependent products: top 5 products with the highest % of purchases using a discount	Top 5 list

7	Customer loyalty: segment customers into New, Returning and Loyal by previous purchases, with a count per segment	Segment counts

8	Best sellers: top 3 most purchased products within each category	Top 3 per category

9	Repeat buyers: customers with more than 5 previous purchases and whether they subscribe	Repeat buyer list

10	Age-group revenue: revenue contribution of each age group	Revenue per group

Example queries (table and column names assume the cleaned schema, so adjust them to yours):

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


Step 4: Power BI Dashboard

An interactive dashboard (dashboard/Custmomer_behavior_dashbaord.pbix) built on the cleaned data to explore:

Revenue and average purchase amount (KPIs)
Revenue by gender and age group
Top products by rating and by sales, per category
Discount usage
Shipping type analysis
Subscription metrics
Customer segments (New / Returning / Loyal)

To open it: download the .pbix file and open it with Power BI Desktop.

📸 Add a dashboard screenshot here: ![Dashboard](dashboard/dashboard_preview.png)

Step 5: Presentation (Gamma)

The findings are packaged as a 10-slide presentation made with Gamma: presentation/Customer-Buying-Behaviour-Analysis.pdf

Slides: Title → Project & Dataset Snapshot → Python Cleaning & Feature Engineering → SQL Revenue & Demographics → Discounts & High-Spenders → Product Ratings & Best Sellers → Shipping & Subscription → Customer Loyalty & Repeat Buyers → Interactive Dashboard → Business Recommendations

📊 Key Insights

Headline figures computed directly from the raw dataset (re-run the notebook and SQL to confirm against the cleaned data):

Total revenue: about $233,081, with an average purchase of about $59.76.
Gender: male customers account for about $157,890 (roughly 68%) versus about $75,191 for female customers.
Category: Clothing is the biggest revenue driver (about $104K), followed by Accessories (about $74K).
Age: the 55+ group contributes the most revenue (about $65K).
Subscription: subscribers (1,053) and non-subscribers (2,847) have a very similar average spend (about $59.49 vs $59.87).
Shipping: average spend differs only slightly across shipping types (about $58 to $61).
💡 Business Recommendations
Boost subscriptions: make the subscription more attractive (perks, exclusive offers) to lift average spend and retention. Note: current data shows subscribers do not spend more per order, so the offer should be designed to change that.
Review discount policy: balance sales uplift with margin control; target discounts at high-converting items.
Product positioning: feature top-rated and best-selling products in campaigns.
Targeted marketing: focus on high-revenue age groups and express-shipping customers.
Customer loyalty program: reward repeat buyers to move them into the Loyal segment and raise lifetime value.


👤 Author

Vipin A 📫 Connect with me: LinkedIn · GitHub
