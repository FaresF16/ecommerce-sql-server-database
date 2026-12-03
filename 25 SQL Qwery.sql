CREATE DATABASE E_commerce
USE E_commerce
-- ====================================================================================
-- ====================================== team 3 ======================================
-- ====================================================================================




-- ============== 1. Top 10 best-selling products by quantity and revenue==============
SELECT TOP 10
    p.product_name,
    SUM(od.quantity) AS total_quantity,
    SUM(od.quantity * od.unit_price * (1 - od.discount)) AS total_revenue
FROM Products p
inner JOIN [Order Details] od ON p.product_id = od.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC
--======================================================================================--

--============== 2. Total sales for each category ==============
SELECT 
    c.category_name,
    SUM(od.quantity * od.unit_price * (1 - od.discount)) AS total_sales
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN [Order Details] od ON p.product_id = od.product_id
GROUP BY c.category_name
ORDER BY total_sales DESC
--======================================================================================--

-- ============== 3. Monthly sales (number of orders and total revenue per month) ==============
SELECT 
    YEAR(order_date) AS sales_year,
    MONTH(order_date) AS sales_month,
    COUNT(order_id) AS orders_count,
    SUM(total_amount) AS total_revenue
FROM Orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY sales_year, sales_month
--======================================================================================--


-- ============== 4. Top 10 customers by total spending ==============
SELECT TOP 10 
    c.customer_id,
    c.first_name + ' ' + c.last_name AS customer_name,
    SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o 
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
--======================================================================================--


-- ============== 5. Products that have never been ordered ==============
SELECT 
    p.product_id,
    p.product_name
FROM Products p
LEFT JOIN [Order Details] od 
    ON p.product_id = od.product_id
WHERE od.product_id IS NULL
--======================================================================================--


-- ============== 6. Total sales for each supplier ==============
SELECT 
    s.supplier_name,
    SUM(od.quantity * od.unit_price * (1 - od.discount)) AS total_sales
FROM Suppliers s
JOIN Products p 
    ON s.supplier_id = p.supplier_id
JOIN [Order Details] od 
    ON p.product_id = od.product_id
GROUP BY s.supplier_name
ORDER BY total_sales DESC
--======================================================================================--


-- ============== 7. Stock status for each product ==============
SELECT 
    product_name,
    stock_quantity,
    CASE 
        WHEN stock_quantity = 0 THEN 'Out of Stock'
        WHEN stock_quantity < 50 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS inventory_status
FROM Products
--======================================================================================--


-- ============== 8. Number and total value of orders by order status ==============
SELECT 
    status,
    COUNT(order_id) AS orders_count,
    SUM(total_amount) AS total_value
FROM Orders
GROUP BY status
--======================================================================================--


-- ============== 9. Top 10 products by revenue (and whether the ranking differs from quantity) ==============
SELECT TOP 10 
    p.product_name,
    SUM(od.quantity * od.unit_price * (1 - od.discount)) 
    AS total_revenue,
    SUM(od.quantity) AS total_quantity
FROM Products p
JOIN [Order Details] od 
    ON p.product_id = od.product_id
GROUP BY p.product_name
ORDER BY total_revenue DESC
--======================================================================================--


-- ============== 10. Top 2 products most frequently ordered together in the same order ==============
SELECT TOP 1 
    od1.product_id AS product_1,
    od2.product_id AS product_2,
    COUNT(*) AS times_together
FROM [Order Details] od1
JOIN [Order Details] od2 
    ON od1.order_id = od2.order_id
   AND od1.product_id < od2.product_id
GROUP BY od1.product_id, od2.product_id
ORDER BY times_together DESC
--======================================================================================--


-- ============== 11. Percentage share of each category in total sales ==============
SELECT 
    c.category_name,
    SUM(od.quantity * od.unit_price * (1 - od.discount)) AS category_sales,
    SUM(od.quantity * od.unit_price * (1 - od.discount)) * 100.0 /
    (SELECT SUM(quantity * unit_price * (1 - discount)) FROM [Order Details]) AS sales_percentage
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN [Order Details] od ON p.product_id = od.product_id
GROUP BY c.category_name
ORDER BY sales_percentage DESC
--======================================================================================--


-- ============== 12. Average unit price of sold products in each category ==============
SELECT 
    c.category_name,
    AVG(od.unit_price) AS avg_sold_unit_price
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN [Order Details] od ON p.product_id = od.product_id
GROUP BY c.category_name
ORDER BY avg_sold_unit_price DESC
--======================================================================================--


-- ============== 13. Category with the highest average discount percentage ==============
SELECT TOP 1
    c.category_name,
    AVG(od.discount) * 100.0 AS avg_discount_pct
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN [Order Details] od ON p.product_id = od.product_id
GROUP BY c.category_name
ORDER BY avg_discount_pct DESC
--======================================================================================--


-- ============== 14. Monthly sales growth or drop percentage compared to the previous month ==============
WITH MonthlySales AS (
    SELECT 
        YEAR(order_date) AS sales_year,
        MONTH(order_date) AS sales_month,
        SUM(total_amount) AS monthly_sales
    FROM Orders
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT 
    sales_year,
    sales_month,
    monthly_sales,
    LAG(monthly_sales) OVER (ORDER BY sales_year, sales_month) AS prev_month_sales,
    (monthly_sales - LAG(monthly_sales) OVER (ORDER BY sales_year, sales_month)) * 100.0 /
    NULLIF(LAG(monthly_sales) OVER (ORDER BY sales_year, sales_month), 0) AS growth_pct
FROM MonthlySales
ORDER BY sales_year, sales_month
--======================================================================================--


-- ============== 15. Highest and lowest sales months, plus average order value per month ==============
SELECT 
    YEAR(order_date) AS sales_year,
    MONTH(order_date) AS sales_month,
    SUM(total_amount) AS monthly_sales,
    AVG(total_amount) AS avg_order_value
FROM Orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY monthly_sales DESC
--======================================================================================--


-- ============== 16. Number of repeat customers (more than one order) and their percentage ==============
SELECT 
    COUNT(CASE WHEN orders_count > 1 THEN 1 END) AS repeat_customers,
    COUNT(*) AS ordering_customers,
    COUNT(CASE WHEN orders_count > 1 THEN 1 END) * 100.0 / COUNT(*) AS repeat_pct
FROM (
    SELECT customer_id, COUNT(order_id) AS orders_count
    FROM Orders
    GROUP BY customer_id
) t

--======================================================================================--

-- ============== 17. Distribution of customers and total sales across cities ==============
SELECT 
    c.city,
    COUNT(DISTINCT c.customer_id) AS customers_count,
    ISNULL(SUM(o.total_amount), 0) AS total_sales
FROM Customers c
LEFT JOIN Orders o 
    ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY total_sales DESC
--======================================================================================--


-- ============== 18. Slow-moving products with low sales and high stock ==============
SELECT 
    p.product_name,
    p.stock_quantity,
    ISNULL(SUM(od.quantity), 0) AS sold_quantity
FROM Products p
LEFT JOIN [Order Details] od 
    ON p.product_id = od.product_id
GROUP BY p.product_name, p.stock_quantity
HAVING ISNULL(SUM(od.quantity), 0) <= 10 
   AND p.stock_quantity >= 150--======================================================================================--


-- ============== 19. Suppliers whose products have never been sold ==============
SELECT 
    s.supplier_name
FROM Suppliers s
JOIN Products p 
    ON s.supplier_id = p.supplier_id
LEFT JOIN [Order Details] od 
    ON p.product_id = od.product_id
GROUP BY s.supplier_name
HAVING ISNULL(SUM(od.quantity), 0) = 0
--======================================================================================--


-- ============== 20. Supplier covering the largest number of product categories ==============
SELECT TOP 1 
    s.supplier_name,
    COUNT(DISTINCT p.category_id) AS categories_count
FROM Suppliers s
JOIN Products p 
    ON s.supplier_id = p.supplier_id
GROUP BY s.supplier_name
ORDER BY categories_count DESC
--======================================================================================--


-- ============== 21. Low-stock products along with supplier contact details ==============
SELECT 
    p.product_name,
    p.stock_quantity,
    s.supplier_name,
    s.phone,
    s.email
FROM Products p
JOIN Suppliers s 
    ON p.supplier_id = s.supplier_id
WHERE p.stock_quantity < 50
ORDER BY p.stock_quantity ASC
--======================================================================================--


-- ============== 22. Total inventory value for each category ==============
SELECT 
    c.category_name,
    SUM(p.stock_quantity * p.unit_price) AS total_inventory_value
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
GROUP BY c.category_name
ORDER BY total_inventory_value DESC
--======================================================================================--


-- ============== 23. Cancelled orders: total count, total value, and the month with the most cancellations ==============
SELECT 
    COUNT(order_id) AS cancelled_orders_count,
    SUM(total_amount) AS cancelled_orders_value
FROM Orders
WHERE status = 'Cancelled'

SELECT TOP 1 
    YEAR(order_date) AS cancel_year,
    MONTH(order_date) AS cancel_month,
    COUNT(order_id) AS cancelled_count
FROM Orders
WHERE status = 'Cancelled'
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY cancelled_count DESC
--======================================================================================--


-- ============== 24. Delivered orders where payment is still Pending or Failed ==============
SELECT 
    o.order_id,
    o.status AS order_status,
    p.payment_status,
    p.amount
FROM Orders o
JOIN Payments p 
    ON o.order_id = p.order_id
WHERE o.status = 'Delivered'
  AND p.payment_status IN ('Pending', 'Failed')
  --======================================================================================--


-- ============== 25. Carrier performance: average delivery days and count of delayed shipments ==============
SELECT 
    carrier,
    AVG(DATEDIFF(DAY, shipping_date, delivery_date)) AS avg_delivery_days,
    SUM(CASE WHEN DATEDIFF(DAY, shipping_date, delivery_date) > 5 
    THEN 1 ELSE 0 END) AS delayed_shipments
FROM Shipments
WHERE delivery_date IS NOT NULL
GROUP BY carrier
ORDER BY avg_delivery_days ASC