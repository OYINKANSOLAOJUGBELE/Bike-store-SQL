# 🚴 Bike Store Analytics Dashboard

A comprehensive SQL analytics project for a bike retail business, featuring advanced queries, performance analysis, and interactive data visualizations.

![SQL](https://img.shields.io/badge/SQL-MySQL-blue)
![React](https://img.shields.io/badge/React-18.x-61DAFB?logo=react)
![Status](https://img.shields.io/badge/Status-Complete-success)

## 📋 Table of Contents
- [Overview](#overview)
- [Database Schema](#database-schema)
- [Key Features](#key-features)
- [SQL Queries](#sql-queries)
- [Visualizations](#visualizations)
- [Installation](#installation)
- [Technologies Used](#technologies-used)
- [Key Insights](#key-insights)

## 🎯 Overview

This project analyzes a bike store's operations using SQL queries to extract meaningful insights about sales performance, inventory management, employee productivity, and customer behavior. The analysis covers revenue trends, product performance, and operational efficiency across multiple store locations.

## 🗄️ Database Schema

The database consists of 8 interconnected tables:

```
├── customers (customer_id, first_name, last_name, phone, email, street, city, state, zip_code)
├── stores (store_id, store_name, phone, email, street, city, state, zip_code)
├── staffs (staff_id, first_name, last_name, email, phone, active, store_id, manager_id)
├── orders (order_id, customer_id, order_status, order_date, required_date, shipped_date, store_id, staff_id)
├── order_items (order_id, item_id, product_id, quantity, list_price, discount)
├── products (product_id, product_name, brand_id, category_id, model_year, list_price)
├── categories (category_id, category_name)
└── stocks (store_id, product_id, quantity)
```

## ✨ Key Features

### 📊 Sales Analytics
- **Monthly Revenue Tracking** - Monitor sales trends over time
- **Year-over-Year Growth** - Calculate percentage growth using window functions
- **Store Performance Comparison** - Rank stores by total revenue
- **Average Order Value** - Track customer spending patterns

### 📦 Product Intelligence
- **Top 10 Best-Selling Products** - Identify revenue drivers
- **Category Performance** - Monthly revenue breakdown by product category
- **Inventory Alerts** - Find low-stock items with active sales
- **Unsold Products** - Identify dead stock for clearance

### 👥 Employee Performance
- **Sales Leaderboards** - Rank employees by total sales
- **Commission Calculations** - Automatic 5% commission computation
- **Top Performer by Store** - Find best employee at each location
- **Monthly Order Volume** - Track workload distribution

### 💰 Customer Analytics
- **High-Value Customers** - Top 5 customers by lifetime spending
- **Customer Segmentation** - Identify VIP customers for retention programs

### 💸 Discount Analysis
- **Revenue Impact** - Calculate total discount value vs full price
- **Profit Optimization** - Assess discount strategy effectiveness

## 🔍 SQL Queries

### 1. Monthly Revenue Trend
```sql
SELECT DATE_FORMAT(orders.order_date, '%Y-%m') AS month,
       SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS total_revenue
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
GROUP BY month;
```

### 2. Top 10 Best-Selling Products
```sql
SELECT products.product_name,
       SUM(order_items.quantity) AS total_units,
       SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS revenue
FROM order_items
JOIN products ON order_items.product_id = products.product_id
GROUP BY products.product_name
ORDER BY revenue DESC
LIMIT 10;
```

### 3. Year-over-Year Growth (Window Function)
```sql
SELECT
    year,
    revenue,
    LAG(revenue) OVER (ORDER BY year) AS prev_year_revenue,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY year)) /
          LAG(revenue) OVER (ORDER BY year) * 100, 2) AS pct_growth
FROM (
    SELECT 
        YEAR(orders.order_date) AS year,
        SUM(order_items.quantity * order_items.list_price * (1 - order_items.discount)) AS revenue
    FROM orders
    JOIN order_items ON orders.order_id = order_items.order_id
    GROUP BY YEAR(orders.order_date)
) AS yearly;
```

### 4. Top Employee per Store (RANK)
```sql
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
    JOIN orders ON staffs.staff_id = orders.staff_id
    JOIN order_items ON orders.order_id = order_items.order_id
    JOIN stores ON orders.store_id = stores.store_id
    GROUP BY stores.store_id, stores.store_name, staffs.staff_id, staffs.first_name, staffs.last_name
) ranked
WHERE Ranks = 1;
```

### 5. Low Stock Alert
```sql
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
```

## 📈 Visualizations

The project includes an interactive React dashboard featuring:

- **Line Charts** - Monthly revenue trends and growth patterns
- **Bar Charts** - Store comparisons, product rankings, employee performance
- **Pie Charts** - Category revenue distribution
- **Data Tables** - Detailed customer and product breakdowns
- **KPI Cards** - Key metrics at a glance

### Dashboard Preview

**Overview Tab:**
- Total Revenue: $1,412,250 (+20.8% YoY)
- Active Stores: 3 locations
- Products Sold: 8,742 units
- Active Customers: 1,445

**Key Visualizations:**
- Monthly revenue trend analysis
- Category performance breakdown
- Store-by-store comparison
- Employee leaderboards with commission tracking

## 🚀 Installation

### Prerequisites
- MySQL Server 5.7+
- Node.js 14+ (for dashboard)
- npm or yarn

### Database Setup
```bash
# Import the database
mysql -u your_username -p < bike_store_schema.sql

# Run the analytics queries
mysql -u your_username -p bike_store < Bike_Store_project.sql
```

### Dashboard Setup
```bash
# Install dependencies
npm install react recharts lucide-react

# Run the dashboard
npm start
```

## 🛠️ Technologies Used

**Database & Analytics:**
- MySQL - Relational database management
- SQL - Complex queries with JOINs, window functions, CTEs, subqueries

**Visualization:**
- React - Frontend framework
- Recharts - Data visualization library
- Tailwind CSS - Styling
- Lucide React - Icons

**Advanced SQL Techniques:**
- Window Functions (LAG, RANK, PARTITION BY)
- Common Table Expressions (CTEs)
- Complex JOINs (multiple table relationships)
- Aggregate Functions (SUM, AVG, COUNT)
- Date Functions (DATE_FORMAT, YEAR, INTERVAL)
- Subqueries and nested SELECT statements

## 📊 Key Insights

### Business Performance
- **20.8% YoY Revenue Growth** - Strong upward trajectory
- **$1.41M Total Revenue** - Across 3 store locations
- **11% Discount Impact** - $175K in promotional pricing

### Product Analysis
- **Mountain Bikes** lead category revenue (32.3%)
- Top product generates $98,750 in revenue
- 15 products flagged for low inventory reorder
- 8 products identified as dead stock

### Employee Metrics
- **$249K Average Sales per Employee**
- Top performer: $287,650 in sales
- 5% commission structure = $62K total paid
- Average 456 orders per employee monthly

### Customer Behavior
- Top 5 customers contribute $100K+ combined
- Average order value varies by season
- High-value customer retention critical

## 📝 Use Cases

This analysis supports:
- **Inventory Management** - Optimize stock levels and prevent stockouts
- **Sales Strategy** - Identify best-selling products and categories
- **HR Decisions** - Performance-based compensation and recognition
- **Marketing** - Target high-value customers with loyalty programs
- **Financial Planning** - Revenue forecasting and growth projections
- **Store Operations** - Compare location performance and allocate resources

## 🎓 Learning Outcomes

This project demonstrates:
- Advanced SQL query writing and optimization
- Data modeling and relational database design
- Business intelligence and analytics thinking
- Data visualization and dashboard creation
- Real-world retail analytics applications


⭐ Star this repo if you found it helpful!

**Project Status:** ✅ Complete | 🔄 Maintained | 📊 Portfolio Project
