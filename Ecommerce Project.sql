USE ecommerce;
Select * from ecommerce_sales;
CREATE TABLE ecommerce_orders
(
order_id INT,
customer_id INT,
product_id INT,
category VARCHAR(50),
price DECIMAL(10,2),
discount DECIMAL(5,2),
quantity INT,
payment_method VARCHAR(50),
order_date DATE,
delivery_time_days INT,
region VARCHAR(50),
returned VARCHAR(10),
total_amount DECIMAL(10,2),
shipping_cost DECIMAL(10,2),
profit_margin DECIMAL(5,2),
customer_age INT,
customer_gender VARCHAR(20)
);

SELECT * FROM ecommerce_orders LIMIT 10;
select Count(*) As Total_Orders from ecommerce_sales;
# Total Orders 34500
SELECT round(sum(total_amount),2) AS Total_Revenue FROM ecommerce_sales;
# Total Revenues 5865293.05
select round(avg(total_amount),2) As Average_Order_Value from ecommerce_sales;
# Average Order Value 170.01
Select count(distinct customer_id) As Total_Customers From ecommerce_sales;
#Total Customers 7903


select category,
round(sum(total_amount),2) As revenue
from ecommerce_sales
Group by category
order by revenue desc;
# Electronics with higher revenue

select payment_method,
count(*) As Orders
from ecommerce_sales
group by payment_method
order by Orders desc;
# Credit Card - Most Used Payment Method

select returned,
count(*) As Orders
from ecommerce_sales
Group by returned;
#returned Orders - 1903
#Non Returned Items - 32597

Select distinct year(order_date) as Order_Year from ecommerce_sales order by Order_Year desc;

select year(order_date) As order_year, 
count(*) as Total_orders
from ecommerce_sales
group by year(order_date)
order by Order_Year desc;
# 2023 - 5228, 2024 - 17133, 2025 - 12139

select customer_age, 
Case
when customer_age<25 then 'Young'
when customer_age between 25 and 40 then 'Adult'
else 'Senior'
end as Age_Group
from ecommerce_sales;

select customer_id,
sum(total_amount) as Revenue,
rank() over(
order by sum(total_amount) desc
) as Ranking
from ecommerce_sales
group by customer_id;

# customers Ranking- Ranking of revenue generated per customer.
# Top 10 Customers
select customer_id,
sum(total_amount) as Revenue,
dense_rank() over(
order by sum(total_amount) desc
) as DENSERANK
from ecommerce_sales
group by customer_id
limit 10;

# Best Selling Categories - Electronics
select category,
sum(quantity) as units_sold,
rank() over(
order by sum(quantity) desc
) as Category_Rank
from ecommerce_sales
group by category;


# Highest Revenue Region  - South 
select region,
sum(total_amount) as Revenue,
row_number() over(
order by sum(total_amount) desc
) as region_rank

from ecommerce_sales
group by region;
