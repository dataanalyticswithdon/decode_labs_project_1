-- ============================================================
-- PROJECT 3: SQL DATA ANALYSIS
-- Dataset: orders (1,200 rows) — ABU e-commerce order data
-- ============================================================

-- ------------------------------------------------------------
-- SECTION 1: BASIC SELECT + WHERE (row-level filtering)
-- ------------------------------------------------------------

-- 1.1 All Laptop orders placed with Credit Card
SELECT Order_ID, Date, Product, Quantity, Unit_Price, Total_Price
FROM orders
WHERE Product = 'Laptop' AND Payment_Method = 'Credit Card'
ORDER BY Date;

-- 1.2 High-value orders over $2,500, most expensive first
SELECT Order_ID, Product, Total_Price, Order_Status
FROM orders
WHERE Total_Price > 2500
ORDER BY Total_Price DESC;

-- 1.3 Cancelled or Returned orders from 2024
SELECT Order_ID, Date, Product, Order_Status, Total_Price
FROM orders
WHERE Order_Status IN ('Cancelled', 'Returned')
  AND Date BETWEEN '2024-01-01' AND '2024-12-31'
ORDER BY Date;

-- 1.4 Orders that used a coupon (pattern/NULL matching)
SELECT Order_ID, Product, Coupon_Code, Total_Price
FROM orders
WHERE Coupon_Code IS NOT NULL
ORDER BY Total_Price DESC
LIMIT 10;

-- ------------------------------------------------------------
-- SECTION 2: GROUP BY + AGGREGATIONS (COUNT, SUM, AVG)
-- ------------------------------------------------------------

-- 2.1 Orders, revenue, and average order value by product
SELECT
    Product,
    COUNT(*)              AS order_count,
    SUM(Total_Price)       AS total_revenue,
    ROUND(AVG(Total_Price), 2) AS avg_order_value
FROM orders
GROUP BY Product
ORDER BY total_revenue DESC;

-- 2.2 Revenue and order count by payment method
SELECT
    Payment_Method,
    COUNT(*)               AS order_count,
    SUM(Total_Price)        AS total_revenue,
    ROUND(AVG(Total_Price), 2) AS avg_order_value
FROM orders
GROUP BY Payment_Method
ORDER BY total_revenue DESC;

-- 2.3 Order status breakdown with % share of total orders
SELECT
    Order_Status,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS pct_of_orders,
    ROUND(AVG(Total_Price), 2) AS avg_order_value
FROM orders
GROUP BY Order_Status
ORDER BY order_count DESC;

-- 2.4 Referral source performance
SELECT
    Referral_Source,
    COUNT(*)               AS order_count,
    SUM(Total_Price)        AS total_revenue,
    ROUND(AVG(Total_Price), 2) AS avg_order_value
FROM orders
GROUP BY Referral_Source
ORDER BY total_revenue DESC;

-- 2.5 Monthly revenue trend
SELECT
    strftime('%Y-%m', Date) AS order_month,
    COUNT(*)                 AS order_count,
    SUM(Total_Price)          AS total_revenue
FROM orders
GROUP BY order_month
ORDER BY order_month;

-- ------------------------------------------------------------
-- SECTION 3: HAVING (filtering aggregated groups)
-- ------------------------------------------------------------

-- 3.1 Products that generated more than $180,000 in revenue
SELECT
    Product,
    COUNT(*) AS order_count,
    SUM(Total_Price) AS total_revenue
FROM orders
GROUP BY Product
HAVING SUM(Total_Price) > 180000
ORDER BY total_revenue DESC;

-- 3.2 Months with fewer than 35 orders (low-activity months)
SELECT
    strftime('%Y-%m', Date) AS order_month,
    COUNT(*) AS order_count,
    SUM(Total_Price) AS total_revenue
FROM orders
GROUP BY order_month
HAVING COUNT(*) < 35
ORDER BY order_count ASC;

-- 3.3 Referral sources with an average order value above $1,050
SELECT
    Referral_Source,
    COUNT(*) AS order_count,
    ROUND(AVG(Total_Price), 2) AS avg_order_value
FROM orders
GROUP BY Referral_Source
HAVING AVG(Total_Price) > 1050
ORDER BY avg_order_value DESC;

-- ------------------------------------------------------------
-- SECTION 4: MULTI-COLUMN GROUP BY
-- ------------------------------------------------------------

-- 4.1 Revenue by product AND payment method
SELECT
    Product,
    Payment_Method,
    COUNT(*) AS order_count,
    SUM(Total_Price) AS total_revenue
FROM orders
GROUP BY Product, Payment_Method
ORDER BY Product, total_revenue DESC;

-- 4.2 Order status by product (where products under-perform)
SELECT
    Product,
    Order_Status,
    COUNT(*) AS order_count
FROM orders
GROUP BY Product, Order_Status
ORDER BY Product, order_count DESC;

-- ------------------------------------------------------------
-- SECTION 5: BUSINESS QUESTIONS (combining everything)
-- ------------------------------------------------------------

-- 5.1 Top 5 highest-value orders overall
SELECT Order_ID, Date, Customer_ID, Product, Quantity, Total_Price
FROM orders
ORDER BY Total_Price DESC
LIMIT 5;

-- 5.2 Which coupon code is used most, and its avg order value?
SELECT
    COALESCE(Coupon_Code, 'No Coupon') AS coupon,
    COUNT(*) AS order_count,
    ROUND(AVG(Total_Price), 2) AS avg_order_value
FROM orders
GROUP BY coupon
ORDER BY order_count DESC;

-- 5.3 Overall KPIs (single-row summary)
SELECT
    COUNT(*)                          AS total_orders,
    COUNT(DISTINCT Customer_ID)       AS unique_customers,
    SUM(Total_Price)                  AS total_revenue,
    ROUND(AVG(Total_Price), 2)        AS avg_order_value,
    ROUND(AVG(Quantity), 2)           AS avg_quantity,
    MIN(Date)                         AS first_order_date,
    MAX(Date)                         AS last_order_date
FROM orders;
