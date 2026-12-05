-- Data Transformer: MySQL 8.0 corporate data analysis project
-- Run this script from top to bottom in MySQL Workbench or another MySQL client.
-- NOTE: The reset below drops and recreates the data_transformer database.

DROP DATABASE IF EXISTS data_transformer;
CREATE DATABASE data_transformer CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE data_transformer;

CREATE TABLE Customers (
    CustomerID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    Email VARCHAR(254) NOT NULL,
    RegistrationDate DATE NOT NULL,
    PRIMARY KEY (CustomerID),
    UNIQUE KEY uq_customers_email (Email)
) ENGINE=InnoDB;

CREATE TABLE Orders (
    OrderID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    CustomerID INT UNSIGNED NOT NULL,
    OrderDate DATE NOT NULL,
    TotalAmount DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (OrderID),
    KEY ix_orders_customer (CustomerID),
    CONSTRAINT fk_orders_customer FOREIGN KEY (CustomerID)
        REFERENCES Customers (CustomerID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_orders_total_nonnegative CHECK (TotalAmount >= 0)
) ENGINE=InnoDB;

CREATE TABLE Employees (
    EmployeeID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    Department VARCHAR(100) NOT NULL,
    HireDate DATE NOT NULL,
    Salary DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (EmployeeID),
    CONSTRAINT chk_employees_salary_nonnegative CHECK (Salary >= 0)
) ENGINE=InnoDB;

-- Sample customers from the assignment, plus records for meaningful join coverage.
INSERT INTO Customers (CustomerID, FirstName, LastName, Email, RegistrationDate) VALUES
(1, 'John', 'Doe', ' john.doe@email.com ', '2022-03-15'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '2021-11-02'),
(3, 'Priya', 'Shah', 'priya.shah@email.com', '2023-01-12'),
(4, 'Omar', 'Khan', 'omar.khan@email.com', '2022-08-30');

-- The two assignment sample orders plus extra orders for ranking, running totals,
-- discounts, above-average subqueries, and unmatched-customer joins.
INSERT INTO Orders (OrderID, CustomerID, OrderDate, TotalAmount) VALUES
(101, 1, '2023-07-01', 150.50),
(102, 2, '2023-07-03', 200.75),
(103, 1, '2023-07-10', 725.00),
(104, 3, '2023-08-01', 1250.00),
(105, 3, '2023-08-15', 510.00);

-- Assignment sample employees plus examples around salary category thresholds.
INSERT INTO Employees (EmployeeID, FirstName, LastName, Department, HireDate, Salary) VALUES
(1, 'Mark', 'Johnson', 'Sales', '2020-01-15', 50000.00),
(2, 'Susan', 'Lee', 'HR', '2021-03-20', 55000.00),
(3, 'Daniel', 'Wong', 'Engineering', '2019-06-10', 82000.00),
(4, 'Aisha', 'Patel', 'Finance', '2022-09-05', 48000.00),
(5, 'Elena', 'Garcia', 'Sales', '2023-02-01', 68000.00);

-- 1. INNER JOIN: orders with their matching customer details.
SELECT o.OrderID, o.OrderDate, o.TotalAmount,
       c.CustomerID, c.FirstName, c.LastName, c.Email
FROM Orders AS o
INNER JOIN Customers AS c ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;

-- 2. LEFT JOIN: all customers and any matching orders.
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.OrderDate, o.TotalAmount
FROM Customers AS c
LEFT JOIN Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY c.CustomerID, o.OrderID;

-- 3. RIGHT JOIN: all orders and corresponding customers, when present.
SELECT o.OrderID, o.OrderDate, o.TotalAmount,
       c.CustomerID, c.FirstName, c.LastName
FROM Customers AS c
RIGHT JOIN Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY o.OrderID;

-- 4. FULL OUTER JOIN equivalent in MySQL: combine left-only rows with right-only rows.
-- UNION removes duplicate matched rows; the second branch keeps unmatched orders.
SELECT c.CustomerID, c.FirstName, c.LastName,
       o.OrderID, o.OrderDate, o.TotalAmount
FROM Customers AS c
LEFT JOIN Orders AS o ON o.CustomerID = c.CustomerID
UNION
SELECT c.CustomerID, c.FirstName, c.LastName,
       o.OrderID, o.OrderDate, o.TotalAmount
FROM Customers AS c
RIGHT JOIN Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY CustomerID, OrderID;

-- 5. Customers with orders greater than the average order amount.
SELECT DISTINCT c.CustomerID, c.FirstName, c.LastName
FROM Customers AS c
JOIN Orders AS o ON o.CustomerID = c.CustomerID
WHERE o.TotalAmount > (SELECT AVG(TotalAmount) FROM Orders)
ORDER BY c.CustomerID;

-- 6. Employees with salaries above the company average.
SELECT EmployeeID, FirstName, LastName, Department, Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees)
ORDER BY Salary DESC;

-- 7. Extract the year and month from each order date.
SELECT OrderID, OrderDate,
       YEAR(OrderDate) AS OrderYear,
       MONTH(OrderDate) AS OrderMonth
FROM Orders
ORDER BY OrderID;

-- 8. Days between each order date and today.
SELECT OrderID, OrderDate, DATEDIFF(CURDATE(), OrderDate) AS DaysSinceOrder
FROM Orders
ORDER BY OrderID;

-- 9. Format order date as DD-MMM-YYYY (example: 01-Jul-2023).
SELECT OrderID, OrderDate,
       DATE_FORMAT(OrderDate, '%d-%b-%Y') AS FormattedOrderDate
FROM Orders
ORDER BY OrderID;

-- 10. Concatenate first and last name to form a full name.
SELECT CustomerID, CONCAT(FirstName, ' ', LastName) AS FullName
FROM Customers
ORDER BY CustomerID;

-- 11. Replace 'John' with 'Jonathan' in customer first names for display.
SELECT CustomerID, FirstName,
       REPLACE(FirstName, 'John', 'Jonathan') AS UpdatedFirstName
FROM Customers
ORDER BY CustomerID;

-- 12. Convert first names to uppercase and last names to lowercase.
SELECT CustomerID, UPPER(FirstName) AS FirstNameUpper,
       LOWER(LastName) AS LastNameLower
FROM Customers
ORDER BY CustomerID;

-- 13. Trim leading and trailing spaces from email addresses in query output.
SELECT CustomerID, TRIM(Email) AS CleanEmail
FROM Customers
ORDER BY CustomerID;

-- 14. Running total of order amounts, in order-date and order-ID sequence.
SELECT OrderID, OrderDate, TotalAmount,
       SUM(TotalAmount) OVER (
           ORDER BY OrderDate, OrderID
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS RunningTotal
FROM Orders
ORDER BY OrderDate, OrderID;

-- 15. Rank orders by total amount (ties receive the same rank).
SELECT OrderID, TotalAmount,
       RANK() OVER (ORDER BY TotalAmount DESC) AS AmountRank
FROM Orders
ORDER BY AmountRank, OrderID;

-- 16. Discount by order total: >1000 gives 10%, >500 gives 5%, otherwise none.
SELECT OrderID, TotalAmount,
       CASE
           WHEN TotalAmount > 1000 THEN TotalAmount * 0.10
           WHEN TotalAmount > 500 THEN TotalAmount * 0.05
           ELSE 0.00
       END AS DiscountAmount,
       TotalAmount - CASE
           WHEN TotalAmount > 1000 THEN TotalAmount * 0.10
           WHEN TotalAmount > 500 THEN TotalAmount * 0.05
           ELSE 0.00
       END AS AmountAfterDiscount
FROM Orders
ORDER BY OrderID;

-- 17. Categorize employees: high >= 70000, medium >= 50000, otherwise low.
SELECT EmployeeID, FirstName, LastName, Salary,
       CASE
           WHEN Salary >= 70000 THEN 'High'
           WHEN Salary >= 50000 THEN 'Medium'
           ELSE 'Low'
       END AS SalaryCategory
FROM Employees
ORDER BY EmployeeID;
