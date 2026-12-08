-- ============================================================
-- Lab 06: Power BI & SQL Server (AdventureWorks) Helper Queries
-- Student Name: Zain Mazhar
-- SAP ID: 62971
-- Course: Data Warehousing & Business Intelligence (DWBI)
-- ============================================================
-- Use these queries in SSMS to inspect tables or create clean views,
-- or paste them into Power BI Desktop -> Get Data -> SQL Server -> Advanced options.

USE AdventureWorks2022; -- Change to AdventureWorks2019 / AdventureWorks if needed
GO

-- 1. Fact Sales (Order Header + Order Detail)
SELECT
    sod.SalesOrderID,
    sod.SalesOrderDetailID,
    CAST(soh.OrderDate AS DATE) AS OrderDate,
    soh.CustomerID,
    soh.TerritoryID,
    sod.ProductID,
    sod.OrderQty,
    sod.UnitPrice,
    sod.UnitPriceDiscount,
    sod.LineTotal,
    soh.Freight,
    soh.OnlineOrderFlag
FROM Sales.SalesOrderDetail AS sod
INNER JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID;
GO

-- 2. Dim Product (Product + Subcategory + Category)
SELECT
    p.ProductID,
    p.Name AS ProductName,
    p.ProductNumber,
    ISNULL(pc.Name, 'Uncategorized') AS CategoryName,
    ISNULL(ps.Name, 'Uncategorized') AS SubcategoryName,
    p.Color,
    p.StandardCost,
    p.ListPrice
FROM Production.Product AS p
LEFT JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN Production.ProductCategory AS pc
    ON ps.ProductCategoryID = pc.ProductCategoryID;
GO

-- 3. Dim Territory (Region / Country)
SELECT
    TerritoryID,
    Name AS TerritoryName,
    CountryRegionCode,
    [Group] AS RegionGroup
FROM Sales.SalesTerritory;
GO

-- 4. Dim Customer (Customer + Person Name)
SELECT
    c.CustomerID,
    c.AccountNumber,
    c.TerritoryID,
    CASE
        WHEN p.FirstName IS NOT NULL THEN p.FirstName + ' ' + p.LastName
        ELSE 'Store Account (' + c.AccountNumber + ')'
    END AS CustomerName
FROM Sales.Customer AS c
LEFT JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID;
GO
