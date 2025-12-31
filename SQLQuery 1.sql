--STEP 1: Create Source & Target Databases

IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'SourceDB')
    CREATE DATABASE SourceDB;
GO

IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'TargetDB')
    CREATE DATABASE TargetDB;
GO

--STEP 2: Create Customers Table in SourceDB

USE SourceDB;
GO

IF OBJECT_ID('dbo.Customers', 'U') IS NOT NULL
    DROP TABLE dbo.Customers;
GO

CREATE TABLE dbo.Customers (
    CustomerID INT PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    City VARCHAR(50)
);
GO

--STEP 3: Create Customers Table in TargetDB

USE TargetDB;
GO

IF OBJECT_ID('dbo.Customers', 'U') IS NOT NULL
    DROP TABLE dbo.Customers;
GO

CREATE TABLE dbo.Customers (
    CustomerID INT PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    City VARCHAR(50)
);
GO

--STEP 4: Insert Source Data

USE SourceDB;
GO

INSERT INTO dbo.Customers VALUES
(1,'Aniket Sharma','aniket@gmail.com','Delhi'),
(2,'Rahul Verma','rahul@gmail.com','Mumbai'),
(3,'Neha Singh','neha@gmail.com','Pune'),
(4,'Amit Kumar','amit@gmail.com','Chennai');
GO

--STEP 5: Insert Target Data

USE TargetDB;
GO

INSERT INTO dbo.Customers VALUES
(1,'Aniket Sharma','aniket@gmail.com','Delhi'),
(2,'Rahul Verma','rahul@gmail.com','Mumbai'),
(3,'Neha Singh','neha123@gmail.com','Pune');
GO

--STEP 6: Record Count Validation Summary

SELECT
    'Customers' AS Table_Name,
    (SELECT COUNT(*) FROM SourceDB.dbo.Customers) AS Source_Count,
    (SELECT COUNT(*) FROM TargetDB.dbo.Customers) AS Target_Count,
    CASE
        WHEN (SELECT COUNT(*) FROM SourceDB.dbo.Customers)
           = (SELECT COUNT(*) FROM TargetDB.dbo.Customers)
        THEN '✔ Match'
        ELSE '❌ Mismatch'
    END AS Status;
GO

--STEP 7: Missing & Extra Records Summary

SELECT 'Missing in Target' AS Issue_Type, COUNT(*) AS Count
FROM SourceDB.dbo.Customers s
LEFT JOIN TargetDB.dbo.Customers t
ON s.CustomerID = t.CustomerID
WHERE t.CustomerID IS NULL

UNION ALL

SELECT 'Extra in Target', COUNT(*)
FROM TargetDB.dbo.Customers t
LEFT JOIN SourceDB.dbo.Customers s
ON t.CustomerID = s.CustomerID
WHERE s.CustomerID IS NULL;
GO

--STEP 8: Column-Level Data Mismatch Report

SELECT
    s.CustomerID,
    'Email' AS Column_Name,
    s.Email AS Source_Value,
    t.Email AS Target_Value
FROM SourceDB.dbo.Customers s
JOIN TargetDB.dbo.Customers t
ON s.CustomerID = t.CustomerID
WHERE s.Email <> t.Email;
GO




