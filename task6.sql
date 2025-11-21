-- ===============================================
-- TASK 6: Subqueries and Nested Queries
-- ===============================================

-- Drop tables if they exist
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Customers;
ALTER TABLE orderdetails 
DROP FOREIGN KEY orderdetails_ibfk_2;
DROP TABLE IF EXISTS Products;

-- ========================
-- 1. Create Tables
-- ========================

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    price INT
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    quantity INT
);

-- ========================
-- 2. Insert Sample Data
-- ========================

INSERT INTO Customers VALUES
(1, 'Amit', 'Pune'),
(2, 'Manasi', 'Mumbai'),
(3, 'Riya', 'Delhi'),
(4, 'Karan', 'Chennai');

INSERT INTO Products VALUES
(101, 'Laptop', 50000),
(102, 'Mouse', 700),
(103, 'Keyboard', 1200),
(104, 'Monitor', 8000);

INSERT INTO Orders VALUES
(1001, 1, 101, 1),
(1002, 1, 102, 2),
(1003, 2, 103, 1),
(1004, 3, 104, 1),
(1005, 2, 104, 2);

-- ========================
-- 3. Subquery Examples
-- ========================

-- 1. Scalar subquery: find total quantity of all orders
SELECT (SELECT SUM(quantity) FROM Orders) AS Total_Quantity;

-- 2. Subquery in WHERE: customers who ordered product_id 104
SELECT name FROM Customers
WHERE customer_id IN (
    SELECT customer_id FROM Orders WHERE product_id = 104
);

-- 3. Correlated subquery: customers with orders more than average quantity
SELECT name FROM Customers c
WHERE EXISTS (
    SELECT 1 FROM Orders o
    WHERE o.customer_id = c.customer_id
    AND o.quantity > (SELECT AVG(quantity) FROM Orders)
);

-- 4. Subquery in SELECT: total amount spent by each customer
SELECT 
    name,
    (SELECT SUM(o.quantity * p.price)
     FROM Orders o
     JOIN Products p ON o.product_id = p.product_id
     WHERE o.customer_id = c.customer_id) AS Total_Spent
FROM Customers c;

-- 5. Subquery with IN: products ordered by Amit
SELECT product_name FROM Products
WHERE product_id IN (
    SELECT product_id FROM Orders
    WHERE customer_id = 1
);

-- 6. Subquery in FROM clause (derived table)
SELECT customer_id, Total_Orders
FROM (
    SELECT customer_id, COUNT(*) AS Total_Orders
    FROM Orders
    GROUP BY customer_id
) AS OrderSummary
WHERE Total_Orders > 1;

-- 7. EXISTS: check which customers placed any orders
SELECT name FROM Customers c
WHERE EXISTS (
    SELECT 1 FROM Orders o
    WHERE o.customer_id = c.customer_id
);

-- 8. Subquery with comparison (=): find customer with max total quantity
SELECT name FROM Customers
WHERE customer_id = (
    SELECT customer_id FROM Orders
    GROUP BY customer_id
    ORDER BY SUM(quantity) DESC
    LIMIT 1
);

-- 9. Correlated subquery: products with quantity above average
SELECT product_name FROM Products p
WHERE EXISTS (
    SELECT 1 FROM Orders o
    WHERE o.product_id = p.product_id
    AND o.quantity > (SELECT AVG(quantity) FROM Orders)
);

-- 10. Nested subquery: customers who ordered the most expensive product
SELECT name FROM Customers
WHERE customer_id IN (
    SELECT customer_id FROM Orders
    WHERE product_id = (
        SELECT product_id FROM Products
        ORDER BY price DESC
        LIMIT 1
    )
);

-- ========================
-- END OF SCRIPT
-- ========================
