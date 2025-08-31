-- ✅ Ensure QUOTED_IDENTIFIER is ON
SET QUOTED_IDENTIFIER ON;
GO

-- ✅ Switch to your working database (replace with your DB name)
USE YourDatabaseName;
GO

-- ===============================
-- 1. Drop old tables if they exist
-- ===============================
IF OBJECT_ID('dbo.IncomeStatement', 'U') IS NOT NULL DROP TABLE dbo.IncomeStatement;
IF OBJECT_ID('dbo.BalanceSheet', 'U') IS NOT NULL DROP TABLE dbo.BalanceSheet;
IF OBJECT_ID('dbo.CashFlow', 'U') IS NOT NULL DROP TABLE dbo.CashFlow;
GO

-- ===============================
-- 2. Create tables
-- ===============================
CREATE TABLE IncomeStatement (
    RecordID INT IDENTITY PRIMARY KEY,
    ReportDate DATE NOT NULL,
    Revenue DECIMAL(18,2) NOT NULL,
    Expenses DECIMAL(18,2) NOT NULL,
    NetIncome AS (Revenue - Expenses) PERSISTED
);

CREATE TABLE BalanceSheet (
    RecordID INT IDENTITY PRIMARY KEY,
    ReportDate DATE NOT NULL,
    Assets DECIMAL(18,2) NOT NULL,
    Liabilities DECIMAL(18,2) NOT NULL,
    Equity AS (Assets - Liabilities) PERSISTED
);

CREATE TABLE CashFlow (
    RecordID INT IDENTITY PRIMARY KEY,
    ReportDate DATE NOT NULL,
    OperatingCF DECIMAL(18,2) NOT NULL,
    InvestingCF DECIMAL(18,2) NOT NULL,
    FinancingCF DECIMAL(18,2) NOT NULL,
    NetCashFlow AS (OperatingCF + InvestingCF + FinancingCF) PERSISTED
);
GO

-- ===============================
-- 3. Insert sample data
-- ===============================
INSERT INTO IncomeStatement (ReportDate, Revenue, Expenses)
VALUES 
('2025-01-31', 50000, 30000),
('2025-02-28', 60000, 35000),
('2025-03-31', 70000, 40000);

INSERT INTO BalanceSheet (ReportDate, Assets, Liabilities)
VALUES 
('2025-01-31', 200000, 120000),
('2025-02-28', 220000, 140000),
('2025-03-31', 250000, 150000);

INSERT INTO CashFlow (ReportDate, OperatingCF, InvestingCF, FinancingCF)
VALUES 
('2025-01-31', 15000, -5000, 2000),
('2025-02-28', 20000, -7000, 3000),
('2025-03-31', 25000, -8000, 4000);
GO

-- ===============================
-- 4. Queries for dashboard
-- ===============================

-- 📊 Income statement trend
SELECT 
    ReportDate,
    Revenue,
    Expenses,
    NetIncome
FROM IncomeStatement
ORDER BY ReportDate;

-- 📊 Balance sheet equity trend
SELECT 
    ReportDate,
    Assets,
    Liabilities,
    Equity
FROM BalanceSheet
ORDER BY ReportDate;

-- 📊 Cash flow trend
SELECT 
    ReportDate,
    OperatingCF,
    InvestingCF,
    FinancingCF,
    NetCashFlow
FROM CashFlow
ORDER BY ReportDate;

-- 📊 Profitability over last 3 months
SELECT 
    ReportDate,
    NetIncome
FROM IncomeStatement
WHERE ReportDate >= DATEADD(MONTH, -3, GETDATE())
ORDER BY ReportDate;

-- 📊 Simple forecast (project NetIncome forward by 3 months using AVG)
SELECT 
    DATEADD(MONTH, n, MAX(ReportDate)) AS ForecastDate,
    AVG(NetIncome) AS ForecastNetIncome
FROM IncomeStatement
CROSS JOIN (VALUES (1),(2),(3)) AS t(n)
GROUP BY n
ORDER BY ForecastDate;
