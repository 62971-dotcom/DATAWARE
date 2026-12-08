-- ============================================================
-- Lab 05: Microsoft SQL Server Database (DDL, DML, DCL, TCL)
-- Student Name: Zain Mazhar
-- SAP ID: 62971
-- Course: Data Warehousing & Business Intelligence (DWBI)
-- ============================================================

-- ------------------------------------------------------------
-- 1. DDL (Data Definition Language): Database & Tables
-- ------------------------------------------------------------
IF DB_ID('DWBI_RetailDB') IS NULL
BEGIN
    CREATE DATABASE DWBI_RetailDB;
END
GO

USE DWBI_RetailDB;
GO

-- Drop tables in child-to-parent order if re-running the script
IF OBJECT_ID('dbo.OrderItems', 'U') IS NOT NULL DROP TABLE dbo.OrderItems;
IF OBJECT_ID('dbo.Orders', 'U')     IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.Products', 'U')   IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID('dbo.Customers', 'U')  IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID('dbo.Employees', 'U')  IS NOT NULL DROP TABLE dbo.Employees;
IF OBJECT_ID('dbo.Departments', 'U') IS NOT NULL DROP TABLE dbo.Departments;
GO

CREATE TABLE dbo.Departments (
    DeptID    INT IDENTITY(1,1) PRIMARY KEY,
    DeptName  NVARCHAR(60) NOT NULL UNIQUE,
    Location  NVARCHAR(60) NOT NULL
);

CREATE TABLE dbo.Employees (
    EmpID     INT IDENTITY(1,1) PRIMARY KEY,
    FullName  NVARCHAR(80) NOT NULL,
    Email     NVARCHAR(100) NOT NULL UNIQUE,
    Salary    DECIMAL(10, 2) NOT NULL CHECK (Salary > 0),
    HireDate  DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    DeptID    INT NOT NULL,
    CONSTRAINT FK_Employees_Departments FOREIGN KEY (DeptID)
        REFERENCES dbo.Departments(DeptID)
);

CREATE TABLE dbo.Customers (
    CustomerID    INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName  NVARCHAR(80) NOT NULL,
    Email         NVARCHAR(100) NOT NULL UNIQUE,
    Region        NVARCHAR(20) NOT NULL CHECK (Region IN ('East', 'North', 'South', 'West'))
);

CREATE TABLE dbo.Products (
    ProductID    INT IDENTITY(1,1) PRIMARY KEY,
    ProductName  NVARCHAR(80) NOT NULL,
    Category     NVARCHAR(40) NOT NULL,
    UnitPrice    DECIMAL(10, 2) NOT NULL CHECK (UnitPrice > 0),
    StockQty     INT NOT NULL CHECK (StockQty >= 0)
);

CREATE TABLE dbo.Orders (
    OrderID     INT IDENTITY(1,1) PRIMARY KEY,
    OrderDate   DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CustomerID  INT NOT NULL,
    EmpID       INT NOT NULL,
    Status      NVARCHAR(20) NOT NULL DEFAULT 'Pending'
                CHECK (Status IN ('Pending', 'Completed', 'Cancelled')),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Orders_Employees FOREIGN KEY (EmpID)
        REFERENCES dbo.Employees(EmpID)
);

CREATE TABLE dbo.OrderItems (
    OrderItemID  INT IDENTITY(1,1) PRIMARY KEY,
    OrderID      INT NOT NULL,
    ProductID    INT NOT NULL,
    Quantity     INT NOT NULL CHECK (Quantity > 0),
    UnitPrice    DECIMAL(10, 2) NOT NULL CHECK (UnitPrice > 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID)
        REFERENCES dbo.Orders(OrderID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductID)
        REFERENCES dbo.Products(ProductID)
);
GO

-- ALTER TABLE example: add Phone column to Customers
ALTER TABLE dbo.Customers
ADD Phone NVARCHAR(20) NULL;
GO

-- ------------------------------------------------------------
-- 2. DML (Data Manipulation Language): INSERT, UPDATE, DELETE
-- ------------------------------------------------------------
INSERT INTO dbo.Departments (DeptName, Location) VALUES
('Sales',      'Islamabad'),
('Operations', 'Lahore'),
('IT Support', 'Karachi');

INSERT INTO dbo.Employees (FullName, Email, Salary, HireDate, DeptID) VALUES
('Usman Tariq',   'usman@retail.pk',   95000.00, '2023-03-10', 1),
('Ayesha Khan',   'ayesha@retail.pk',  88000.00, '2023-06-15', 1),
('Fatima Noor',   'fatima@retail.pk',  82000.00, '2024-01-05', 1),
('Bilal Ahmed',   'bilal@retail.pk',   76000.00, '2024-02-20', 2);

INSERT INTO dbo.Customers (CustomerName, Email, Region, Phone) VALUES
('Alpha Corp', 'contact@alphacorp.pk', 'East',  '0300-1112233'),
('Beta Ltd',   'orders@betaltd.pk',    'North', '0321-4445566'),
('Gamma Inc',  'sales@gammainc.pk',    'South', '0333-7778899'),
('Delta LLC',  'info@deltallc.pk',     'West',  '0345-9990011'),
('Epsilon Co', 'buy@epsilon.pk',       'East',  '0301-2223344');

INSERT INTO dbo.Products (ProductName, Category, UnitPrice, StockQty) VALUES
('Business Laptop',   'Electronics', 145000.00, 20),
('27-inch Monitor',   'Electronics',  42000.00, 35),
('Ergonomic Chair',   'Furniture',    28000.00, 25),
('Office Desk',       'Furniture',    36000.00, 15),
('A4 Paper Box',      'Stationery',    3500.00, 120),
('Wireless Mouse',    'Electronics',   4500.00, 60);

INSERT INTO dbo.Orders (OrderDate, CustomerID, EmpID, Status) VALUES
('2026-01-10', 1, 1, 'Completed'),
('2026-01-15', 2, 2, 'Completed'),
('2026-01-22', 3, 1, 'Completed'),
('2026-02-02', 2, 3, 'Completed'),
('2026-02-08', 4, 2, 'Pending'),
('2026-02-12', 5, 1, 'Cancelled');

INSERT INTO dbo.OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1, 1, 145000.00),
(1, 6, 2,   4500.00),
(2, 2, 3,  42000.00),
(2, 3, 2,  28000.00),
(3, 4, 2,  36000.00),
(3, 5, 5,   3500.00),
(4, 1, 2, 145000.00),
(5, 2, 1,  42000.00),
(6, 5, 4,   3500.00);

-- UPDATE example: 5% price revision on A4 Paper Box and mark Order 5 Completed
UPDATE dbo.Products
SET UnitPrice = 3700.00
WHERE ProductName = 'A4 Paper Box';

UPDATE dbo.Orders
SET Status = 'Completed'
WHERE OrderID = 5;

-- DELETE example: remove the cancelled order (OrderItems cascade-delete automatically)
DELETE FROM dbo.Orders
WHERE OrderID = 6 AND Status = 'Cancelled';
GO

-- ------------------------------------------------------------
-- 3. Advanced Retrieval Queries (JOINs, GROUP BY, HAVING, Subqueries)
-- ------------------------------------------------------------

-- Q1: Multi-table INNER JOIN showing full order details
SELECT
    o.OrderID,
    o.OrderDate,
    c.CustomerName,
    c.Region,
    e.FullName AS Salesperson,
    p.ProductName,
    oi.Quantity,
    oi.UnitPrice,
    (oi.Quantity * oi.UnitPrice) AS LineTotal
FROM dbo.Orders o
INNER JOIN dbo.Customers c   ON o.CustomerID = c.CustomerID
INNER JOIN dbo.Employees e   ON o.EmpID = e.EmpID
INNER JOIN dbo.OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN dbo.Products p    ON oi.ProductID = p.ProductID
ORDER BY o.OrderID, p.ProductName;

-- Q2: LEFT JOIN to inspect all customers (including any with zero active orders)
SELECT
    c.CustomerID,
    c.CustomerName,
    c.Region,
    COUNT(o.OrderID) AS TotalOrders
FROM dbo.Customers c
LEFT JOIN dbo.Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Region
ORDER BY TotalOrders DESC;

-- Q3: GROUP BY + HAVING to find high-revenue product categories (> 50,000 PKR)
SELECT
    p.Category,
    COUNT(DISTINCT oi.OrderID) AS OrdersCount,
    SUM(oi.Quantity) AS UnitsSold,
    SUM(oi.Quantity * oi.UnitPrice) AS CategoryRevenue,
    AVG(oi.Quantity * oi.UnitPrice) AS AvgLineValue
FROM dbo.OrderItems oi
INNER JOIN dbo.Products p ON oi.ProductID = p.ProductID
GROUP BY p.Category
HAVING SUM(oi.Quantity * oi.UnitPrice) > 50000
ORDER BY CategoryRevenue DESC;

-- Q4: Subquery in WHERE - products priced above overall average price
SELECT
    ProductID,
    ProductName,
    Category,
    UnitPrice
FROM dbo.Products
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM dbo.Products)
ORDER BY UnitPrice DESC;

-- Q5: Customers whose total spend is above average customer spend
SELECT
    c.CustomerName,
    c.Region,
    SUM(oi.Quantity * oi.UnitPrice) AS CustomerSpend
FROM dbo.Customers c
INNER JOIN dbo.Orders o      ON c.CustomerID = o.CustomerID
INNER JOIN dbo.OrderItems oi ON o.OrderID = oi.OrderID
GROUP BY c.CustomerName, c.Region
HAVING SUM(oi.Quantity * oi.UnitPrice) > (
    SELECT AVG(CustTotal)
    FROM (
        SELECT SUM(oi2.Quantity * oi2.UnitPrice) AS CustTotal
        FROM dbo.Orders o2
        INNER JOIN dbo.OrderItems oi2 ON o2.OrderID = oi2.OrderID
        GROUP BY o2.CustomerID
    ) AS CustomerTotals
)
ORDER BY CustomerSpend DESC;
GO

-- ------------------------------------------------------------
-- 4. DCL (Data Control Language): Users, GRANT, DENY, REVOKE
-- ------------------------------------------------------------
IF USER_ID('bi_analyst') IS NULL
    CREATE USER bi_analyst WITHOUT LOGIN;

IF USER_ID('sales_clerk') IS NULL
    CREATE USER sales_clerk WITHOUT LOGIN;
GO

-- Read-only access for BI analyst on reporting tables
GRANT SELECT ON dbo.Customers  TO bi_analyst;
GRANT SELECT ON dbo.Products   TO bi_analyst;
GRANT SELECT ON dbo.Orders     TO bi_analyst;
GRANT SELECT ON dbo.OrderItems TO bi_analyst;

-- Clerk can view, insert, and update orders, but cannot delete them
GRANT SELECT, INSERT, UPDATE ON dbo.Orders TO sales_clerk;
DENY DELETE ON dbo.Orders TO sales_clerk;

-- Revoke UPDATE privilege if no longer needed
REVOKE UPDATE ON dbo.Orders FROM sales_clerk;
GO

-- Verify granted/denied permissions in the current database
SELECT
    dp.name AS UserName,
    p.permission_name AS Permission,
    p.state_desc AS State,
    OBJECT_NAME(p.major_id) AS TableName
FROM sys.database_permissions p
INNER JOIN sys.database_principals dp ON p.grantee_principal_id = dp.principal_id
WHERE dp.name IN ('bi_analyst', 'sales_clerk')
ORDER BY dp.name, TableName;
GO

-- ------------------------------------------------------------
-- 5. TCL (Transaction Control Language): Multi-Step Operations
-- ------------------------------------------------------------

-- Example A: Atomic order creation + stock deduction with TRY/CATCH
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @NewOrderID INT;
    DECLARE @TargetProduct INT = 2; -- 27-inch Monitor
    DECLARE @OrderQty INT = 2;
    DECLARE @Price DECIMAL(10, 2);

    SELECT @Price = UnitPrice
    FROM dbo.Products
    WHERE ProductID = @TargetProduct;

    -- Insert order header
    INSERT INTO dbo.Orders (OrderDate, CustomerID, EmpID, Status)
    VALUES (CAST(GETDATE() AS DATE), 1, 1, 'Completed');

    SET @NewOrderID = SCOPE_IDENTITY();

    -- Insert order line item
    INSERT INTO dbo.OrderItems (OrderID, ProductID, Quantity, UnitPrice)
    VALUES (@NewOrderID, @TargetProduct, @OrderQty, @Price);

    -- Deduct inventory (CHECK StockQty >= 0 enforces stock safety)
    UPDATE dbo.Products
    SET StockQty = StockQty - @OrderQty
    WHERE ProductID = @TargetProduct;

    COMMIT TRANSACTION;
    PRINT 'Order placed and stock updated successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'Transaction rolled back: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Example B: Partial rollback using SAVE TRANSACTION (Savepoint)
BEGIN TRANSACTION;

    UPDATE dbo.Products
    SET StockQty = StockQty + 10
    WHERE ProductID = 5; -- Restock A4 Paper Box

    SAVE TRANSACTION BeforeMistakenPriceChange;

    -- Accidental price change
    UPDATE dbo.Products
    SET UnitPrice = 1.00
    WHERE ProductID = 1;

    -- Undo only the accidental price change, keeping the restock
    ROLLBACK TRANSACTION BeforeMistakenPriceChange;

COMMIT TRANSACTION;
GO

-- Final check of Products after TCL operations
SELECT ProductID, ProductName, UnitPrice, StockQty
FROM dbo.Products
ORDER BY ProductID;
GO
