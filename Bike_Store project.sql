USE bike_store;

-- SALES TRENDS AND PERFORMANCES
-- Monthly Revenue Trend
#Total revenue for each month.

SELECT DATE_FORMAT(orders.order_date, '%Y-%m') AS month,
       SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_revenue
FROM orders
JOIN order_items 
ON orders.order_id = order_items.order_id
GROUP BY month;

-- What is the total revenue per store?
SELECT 
    stores.store_id,
    stores.store_name,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_revenue
FROM stores
JOIN orders     
 ON stores.store_id = orders.store_id
JOIN order_items 
ON orders.order_id = order_items.order_id
GROUP BY stores.store_id, stores.store_name
ORDER BY total_revenue DESC;

-- Yearly Growth
#Total revenue per year and the percentage growth compared to the previous year.

SELECT
    year,
    revenue,
    LAG(revenue) OVER (ORDER BY year) AS prev_year_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year)) /
         LAG(revenue) OVER (ORDER BY year) * 100, 2
    ) AS pct_growth
FROM (
    SELECT 
        YEAR(orders.order_date) AS year,
        SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS revenue
    FROM orders
    JOIN order_items
    ON orders.order_id = order_items.order_id
    GROUP BY YEAR(orders.order_date)
) AS yearly;

-- Top 10 Best-Selling Products
#10 products with the highest total revenue.

SELECT products.product_name,
       SUM(order_items.quantity) AS total_units,
       SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS revenue
FROM order_items
JOIN products 
 ON order_items.product_id = products.product_id
GROUP BY products.product_name
ORDER BY revenue DESC
LIMIT 10;

-- Category Performance Over Time
#Monthly revenue by product category.

SELECT DATE_FORMAT(orders.order_date, '%Y-%m') AS month,
       categories.category_name,
       SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS revenue
FROM orders 
JOIN order_items ON orders.order_id = order_items.order_id
JOIN products ON order_items.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
GROUP BY month, categories.category_name
ORDER BY month, revenue DESC;

-- Store Ranking
#Rank stores by Total Rvenue

SELECT stores.store_name,
       SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_sales
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
JOIN stores ON orders.store_id = stores.store_id
GROUP BY stores.store_name
ORDER BY total_sales DESC;

-- High Value Customers
#Top 5 customers by lifetime spending
SELECT 
customers.first_name,
    customers.last_name,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_spent
FROM customers
JOIN orders ON customers.customer_id = orders.customer_id
JOIN order_items ON orders.order_id = order_items.order_id
GROUP BY customers.customer_id,
		  customers.first_name,
		  customers.last_name
ORDER BY total_spent DESC
LIMIT 5;

-- Average Order Value by Month
#Calculate the average order value per month.

SELECT DATE_FORMAT(orders.order_date, '%Y-%m') AS month,
       SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) / 
       COUNT(DISTINCT orders.order_id) AS avg_order_value
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
GROUP BY month;

-- How much revenue was lost due to discounts overall.

SELECT 
    SUM(order_items.quantity * order_items.list_price * order_items.discount) AS total_discount_value,
    SUM(order_items.quantity * order_items.list_price) AS total_full_price,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS actual_revenue
FROM order_items;

-- Products that have never been part of an order.

SELECT 
		products.product_id, 
        products.product_name
FROM products
LEFT JOIN order_items ON products.product_id = order_items.product_id
WHERE order_items.product_id IS NULL;

-- Inventory & Sales
#Find products running low on stock in each store (stock less than 10 units) but with sales in the past 10 years.

SELECT stores.store_id, stores.store_name, products.product_name,
       stocks.quantity AS current_stock
FROM stocks
JOIN products ON stocks.product_id = products.product_id
JOIN stores ON stocks.store_id = stores.store_id
WHERE stocks.quantity < 10
  AND products.product_id IN (
        SELECT DISTINCT product_id
        FROM orders
        JOIN order_items ON orders.order_id = order_items.order_id
        WHERE orders.order_date >= CURDATE() - INTERVAL 10 YEAR
      );

#Employees & Sales Performance
-- Which employee generates the most sales?

SELECT 
    staffs.staff_id,
    CONCAT(staffs.first_name, ' ', staffs.last_name) AS employee_name,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_sales
FROM staffs
JOIN orders
      ON staffs.staff_id = orders.staff_id        
JOIN order_items
      ON orders.order_id = order_items.order_id         
GROUP BY staffs.staff_id, staffs.first_name, staffs.last_name
ORDER BY total_sales DESC;

SELECT 
    AVG(employee_total) AS avg_sales_per_employee
FROM (
    SELECT 
        staffs.staff_id,
        SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS employee_total
    FROM staffs
    JOIN orders
          ON staffs.staff_id = orders.staff_id         
    JOIN order_items
          ON orders.order_id = order_items.order_id        
    GROUP BY staffs.staff_id                      
) AS per_employee;

-- each employee’s total with their overall average
SELECT 
    staffs.staff_id,
    CONCAT(staffs.first_name, ' ', staffs.last_name) AS employee_name,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_sales
FROM staffs
JOIN orders ON staffs.staff_id = orders.staff_id
JOIN order_items ON orders.order_id = order_items.order_id
GROUP BY staffs.staff_id, staffs.first_name, staffs.last_name;

-- Which store location has the highest performing staff?

SELECT 
    stores.store_id,
    stores.store_name,
    CONCAT(staffs.first_name, ' ', staffs.last_name) AS top_employee,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS employee_sales
FROM staffs
JOIN orders      
		ON staffs.staff_id = orders.staff_id
JOIN order_items 
		ON orders.order_id = order_items.order_id
JOIN stores    
		ON stores.store_id = stores.store_id
GROUP BY stores.store_id, stores.store_name, staffs.staff_id, staffs.first_name, staffs.last_name
ORDER BY employee_sales DESC
LIMIT 1;

-- the top employee within each store
SELECT *
FROM (
    SELECT 
        stores.store_id,
        stores.store_name,
        CONCAT(staffs.first_name,' ',staffs.last_name) AS employee_name,
        SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS employee_sales,
        RANK() OVER (PARTITION BY stores.store_id 
        ORDER BY SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) DESC) AS Ranks
    FROM staffs
    JOIN orders 
    ON staffs.staff_id = orders.staff_id
    JOIN order_items
    ON orders.order_id = order_items.order_id
    JOIN stores
    ON orders.store_id = stores.store_id
    GROUP BY stores.store_id, stores.store_name, staffs.staff_id, staffs.first_name, staffs.last_name
) ranked
WHERE Ranks = 1;


-- How many orders are handled by each employee monthly?
SELECT 
    staffs.staff_id,
    CONCAT(staffs.first_name, ' ', staffs.last_name) AS employee_name,
    DATE_FORMAT(orders.order_date, '%Y-%m') AS month,
    COUNT(DISTINCT orders.order_id) AS orders_handled
FROM staffs
JOIN orders 
		ON staffs.staff_id = orders.staff_id
GROUP BY staffs.staff_id, employee_name, month
ORDER BY staffs.staff_id, month;

-- What is the commission earned per employee?
SELECT 
    staffs.staff_id,
    CONCAT(staffs.first_name, ' ', staffs.last_name) AS employee_name,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_sales,
    SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) * 0.05 AS commission_earned
FROM staffs
JOIN orders 
		ON staffs.staff_id = orders.staff_id
JOIN order_items
ON orders.order_id = order_items.order_id
GROUP BY staffs.staff_id, employee_name
ORDER BY commission_earned DESC;





	
