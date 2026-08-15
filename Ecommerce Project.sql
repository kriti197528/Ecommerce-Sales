USE ecommerce;

SELECT COUNT(*) AS total_rows
FROM ecommerce_sales;
DESCRIBE ecommerce_sales;

SELECT *
FROM ecommerce_sales
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(category IS NULL) AS missing_category,
    SUM(price IS NULL) AS missing_price,
    SUM(quantity IS NULL) AS missing_quantity,
    SUM(order_date IS NULL) AS missing_order_date,
    SUM(total_amount IS NULL) AS missing_total_amount,
    SUM(region IS NULL) AS missing_region,
    SUM(returned IS NULL) AS missing_return_status
FROM ecommerce_sales;

SELECT COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders
FROM ecommerce_sales;

SELECT
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    MIN(quantity) AS min_quantity,
    MAX(quantity) AS max_quantity,
    MIN(discount) AS min_discount,
    MAX(discount) AS max_discount,
    MIN(total_amount) AS min_total_amount,
    MAX(total_amount) AS max_total_amount
FROM ecommerce_sales;


SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(DISTINCT YEAR(order_date)) AS number_of_years
FROM ecommerce_sales;

SELECT DISTINCT category
FROM ecommerce_sales
ORDER BY category;

SELECT DISTINCT region
FROM ecommerce_sales
ORDER BY region;

# Monthly Revenue Trend

SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM ecommerce_sales
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;

#Revenue Growth Year-over-Year

WITH yearly_sales AS (
    SELECT
        YEAR(order_date) AS order_year,
        SUM(total_amount) AS revenue
    FROM ecommerce_sales
    GROUP BY YEAR(order_date)
)

SELECT
    order_year,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY order_year))
        * 100.0 /
        LAG(revenue) OVER (ORDER BY order_year),
        2
    ) AS revenue_growth_percentage
FROM yearly_sales
ORDER BY order_year;


SELECT
    MIN(discount) AS min_discount,
    MAX(discount) AS max_discount,
    MIN(profit_margin) AS min_profit_margin,
    MAX(profit_margin) AS max_profit_margin
FROM ecommerce_sales;

SELECT DISTINCT returned
FROM ecommerce_sales;


# Profitability by Category

SELECT
    category,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(profit_margin), 2) AS average_profit_margin,
    ROUND(
        SUM(total_amount * profit_margin / 100),
        2
    ) AS estimated_profit
FROM ecommerce_sales
GROUP BY category
ORDER BY estimated_profit DESC;


# Profitability by Region
SELECT
    region,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(profit_margin), 2) AS average_profit_margin,
    ROUND(
        SUM(total_amount * profit_margin / 100),
        2
    ) AS estimated_profit
FROM ecommerce_sales
GROUP BY region
ORDER BY estimated_profit DESC;


# Discount vs Profitability

SELECT
    CASE
        WHEN discount = 0 THEN 'No Discount'
        WHEN discount <= 10 THEN 'Low Discount'
        WHEN discount <= 25 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS discount_group,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(profit_margin), 2) AS average_profit_margin,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM ecommerce_sales
GROUP BY discount_group
ORDER BY average_profit_margin DESC;

# Return Rate by Category
SELECT
    category,
    COUNT(*) AS total_orders,
    SUM(returned = 'Yes') AS returned_orders,
    ROUND(
        AVG(returned = 'Yes') * 100,
        2
    ) AS return_rate_percentage
FROM ecommerce_sales
GROUP BY category
ORDER BY return_rate_percentage DESC;

# Delivery Performance by Region
SELECT
    region,
    COUNT(*) AS total_orders,
    ROUND(AVG(delivery_time_days), 2) AS average_delivery_days,
    MIN(delivery_time_days) AS fastest_delivery,
    MAX(delivery_time_days) AS slowest_delivery
FROM ecommerce_sales
GROUP BY region
ORDER BY average_delivery_days;


WITH delivery_analysis AS (
    SELECT
        CASE
            WHEN delivery_time_days <= 3 THEN '1-3 Days'
            WHEN delivery_time_days <= 7 THEN '4-7 Days'
            WHEN delivery_time_days <= 14 THEN '8-14 Days'
            ELSE '15+ Days'
        END AS delivery_group,
        returned
    FROM ecommerce_sales
),

delivery_summary AS (
    SELECT
        delivery_group,
        COUNT(*) AS total_orders,
        SUM(returned = 'Yes') AS returned_orders
    FROM delivery_analysis
    GROUP BY delivery_group
)

# Delivery Time vs Returns
SELECT
    delivery_group,
    total_orders,
    returned_orders,
    ROUND(
        returned_orders * 100.0 / total_orders,
        2
    ) AS return_rate_percentage
FROM delivery_summary
ORDER BY
    CASE delivery_group
        WHEN '1-3 Days' THEN 1
        WHEN '4-7 Days' THEN 2
        WHEN '8-14 Days' THEN 3
        WHEN '15+ Days' THEN 4
    END;
    
    # Customer Gender Analysis
    SELECT
    customer_gender,
    COUNT(DISTINCT customer_id) AS customers,
    COUNT(*) AS orders,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM ecommerce_sales
GROUP BY customer_gender
ORDER BY revenue DESC;

#Customer Value Segmentation
WITH customer_value AS (
    SELECT
        customer_id,
        SUM(total_amount) AS revenue
    FROM ecommerce_sales
    GROUP BY customer_id
)

SELECT
    CASE
        WHEN revenue >= 500 THEN 'High Value'
        WHEN revenue >= 250 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment,
    COUNT(*) AS customers,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(revenue), 2) AS average_customer_revenue
FROM customer_value
GROUP BY customer_segment
ORDER BY total_revenue DESC;


#Shipping Cost Analysis
SELECT
    region,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(SUM(shipping_cost), 2) AS total_shipping_cost,
    ROUND(AVG(shipping_cost), 2) AS average_shipping_cost,
    ROUND(
        SUM(shipping_cost) * 100.0 / SUM(total_amount),
        2
    ) AS shipping_cost_percentage
FROM ecommerce_sales
GROUP BY region
ORDER BY shipping_cost_percentage DESC;


# Product-Level Performance

SELECT
    product_id,
    category,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(AVG(profit_margin), 2) AS average_profit_margin
FROM ecommerce_sales
GROUP BY product_id, category
ORDER BY revenue DESC
LIMIT 10;


