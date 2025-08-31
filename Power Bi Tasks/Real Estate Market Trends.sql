/* Real Estate Market Trends — Fixed T-SQL script for SQL Server
   Run this inside the database you want to use (open the DB in SSMS and execute).
   Do NOT run a USE <nonexistent_db> line.
*/

SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO

-- ============ 0. Prepare month series in a temp table (2024-01-01 .. 2025-12-01) ============
IF OBJECT_ID('tempdb..#Months') IS NOT NULL DROP TABLE #Months;
CREATE TABLE #Months (MonthStart DATE);

DECLARE @StartDate DATE = '2024-01-01';
DECLARE @i INT = 0;
WHILE @i < 24
BEGIN
    INSERT INTO #Months (MonthStart) VALUES (DATEADD(MONTH, @i, @StartDate));
    SET @i = @i + 1;
END
GO

-- ============ 1. Drop old objects (safe to re-run) ============
IF OBJECT_ID('dbo.vw_MarketSummary', 'V') IS NOT NULL DROP VIEW dbo.vw_MarketSummary;
IF OBJECT_ID('dbo.vw_RentalYields', 'V') IS NOT NULL DROP VIEW dbo.vw_RentalYields;
IF OBJECT_ID('dbo.vw_TransactionsEnriched', 'V') IS NOT NULL DROP VIEW dbo.vw_TransactionsEnriched;

IF OBJECT_ID('dbo.EconomicIndicator', 'U') IS NOT NULL DROP TABLE dbo.EconomicIndicator;
IF OBJECT_ID('dbo.Listing', 'U') IS NOT NULL DROP TABLE dbo.Listing;
IF OBJECT_ID('dbo.Rental', 'U') IS NOT NULL DROP TABLE dbo.Rental;
IF OBJECT_ID('dbo.PropertyTransaction', 'U') IS NOT NULL DROP TABLE dbo.PropertyTransaction;
IF OBJECT_ID('dbo.Property', 'U') IS NOT NULL DROP TABLE dbo.Property;
GO

-- ============ 2. Create tables ============
CREATE TABLE dbo.Property (
    PropertyID INT IDENTITY(1,1) PRIMARY KEY,
    PropertyCode NVARCHAR(20) NOT NULL,
    Address NVARCHAR(200),
    Neighborhood NVARCHAR(100),
    Latitude FLOAT,
    Longitude FLOAT,
    BuiltYear INT,
    AreaSqFt INT,
    PropertyType NVARCHAR(50) -- e.g., Apartment, House, Commercial
);

CREATE TABLE dbo.PropertyTransaction (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    PropertyID INT NOT NULL REFERENCES dbo.Property(PropertyID),
    TransactionDate DATE NOT NULL,
    SalePrice DECIMAL(18,2) NOT NULL,
    Bedrooms INT NULL,
    Bathrooms INT NULL
);

CREATE TABLE dbo.Rental (
    RentalID INT IDENTITY(1,1) PRIMARY KEY,
    PropertyID INT NOT NULL REFERENCES dbo.Property(PropertyID),
    RentStartDate DATE NOT NULL,
    RentEndDate DATE NULL,
    MonthlyRent DECIMAL(18,2) NOT NULL,
    TenantCount INT
);

CREATE TABLE dbo.Listing (
    ListingID INT IDENTITY(1,1) PRIMARY KEY,
    PropertyID INT NOT NULL REFERENCES dbo.Property(PropertyID),
    ListingDate DATE NOT NULL,
    Status NVARCHAR(20) NOT NULL -- e.g., Active, UnderContract, Sold, Withdrawn
);

CREATE TABLE dbo.EconomicIndicator (
    IndicatorID INT IDENTITY(1,1) PRIMARY KEY,
    IndicatorDate DATE NOT NULL,
    UnemploymentRate DECIMAL(5,2),
    CPI DECIMAL(7,2),
    InterestRate DECIMAL(5,2)
);
GO

-- ============ 3. Seed Properties (neighborhoods + coordinates) ============
INSERT INTO dbo.Property (PropertyCode, Address, Neighborhood, Latitude, Longitude, BuiltYear, AreaSqFt, PropertyType)
VALUES
('P-DT-001','12 Main St','Downtown', 40.7128, -74.0060, 1998, 850, 'Apartment'),
('P-DT-002','24 Main St','Downtown', 40.7133, -74.0055, 2005, 950, 'Apartment'),
('P-MT-001','101 Central Ave','Midtown', 40.7300, -73.9950, 2010, 1200, 'Apartment'),
('P-RS-001','5 River Rd','Riverside', 40.7200, -74.0200, 1990, 1600, 'House'),
('P-SB-001','77 Oak Lane','Suburbia', 40.7500, -73.9800, 2000, 2000, 'House'),
('P-UP-001','300 Hill St','Uptown', 40.7600, -73.9750, 2015, 1100, 'Apartment'),
('P-RS-002','12 Water St','Riverside', 40.7185, -74.0220, 1985, 1400, 'House'),
('P-MT-002','150 Central Ave','Midtown', 40.7310, -73.9940, 2008, 1000, 'Apartment'),
('P-SB-002','90 Maple Dr','Suburbia', 40.7480, -73.9820, 1995, 2200, 'House'),
('P-UP-002','310 Hill St','Uptown', 40.7610, -73.9740, 2018, 900, 'Apartment');
GO

-- ============ 4. Generate synthetic Transactions ============
-- We'll insert rows by cross joining properties with months, but only keep a random subset as actual transactions.
INSERT INTO dbo.PropertyTransaction (PropertyID, TransactionDate, SalePrice, Bedrooms, Bathrooms)
SELECT
    p.PropertyID,
    DATEADD(DAY, (ABS(CHECKSUM(NEWID())) % 25) + 1, m.MonthStart) AS TransactionDate,
    ROUND(
        (
            (CASE p.Neighborhood
                WHEN 'Downtown' THEN 450
                WHEN 'Midtown' THEN 380
                WHEN 'Riverside' THEN 420
                WHEN 'Suburbia' THEN 300
                WHEN 'Uptown' THEN 360
                ELSE 350 END)
            * p.AreaSqFt
        ) * (1 + ((CAST(ABS(CHECKSUM(NEWID())) % 40 AS FLOAT) - 20.0) / 1000.0))
    ,2) AS SalePrice,
    (CASE WHEN p.AreaSqFt < 950 THEN 1 WHEN p.AreaSqFt < 1400 THEN 2 ELSE 3 END)
        + (ABS(CHECKSUM(NEWID())) % 2) AS Bedrooms,
    (CASE WHEN p.AreaSqFt < 950 THEN 1 ELSE 2 END) AS Bathrooms
FROM dbo.Property p
CROSS JOIN #Months m
WHERE (ABS(CHECKSUM(NEWID())) % 100) < 40; -- ~40% chance per (property,month)
GO

-- ============ 5. Generate synthetic Rentals ============
INSERT INTO dbo.Rental (PropertyID, RentStartDate, RentEndDate, MonthlyRent, TenantCount)
SELECT
    p.PropertyID,
    DATEADD(DAY, (ABS(CHECKSUM(NEWID())) % 25) + 1, m.MonthStart) AS RentStartDate,
    NULL AS RentEndDate,
    ROUND(
        p.AreaSqFt
        * (CASE p.Neighborhood WHEN 'Downtown' THEN 2.2 WHEN 'Midtown' THEN 1.8 WHEN 'Riverside' THEN 2.0 WHEN 'Suburbia' THEN 1.4 WHEN 'Uptown' THEN 1.7 ELSE 1.6 END)
        * (1 + ((CAST(ABS(CHECKSUM(NEWID())) % 30 AS FLOAT) - 15.0) / 1000.0))
    ,2) AS MonthlyRent,
    1 + (ABS(CHECKSUM(NEWID())) % 3) AS TenantCount
FROM dbo.Property p
CROSS JOIN #Months m
WHERE (ABS(CHECKSUM(NEWID())) % 100) < 30; -- ~30% chance
GO

-- ============ 6. Generate synthetic Listings ============
INSERT INTO dbo.Listing (PropertyID, ListingDate, Status)
SELECT
    p.PropertyID,
    DATEADD(DAY, (ABS(CHECKSUM(NEWID())) % 25) + 1, m.MonthStart) AS ListingDate,
    CASE
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 5 THEN 'Withdrawn'
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 45 THEN 'Active'
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 75 THEN 'UnderContract'
        ELSE 'Sold'
    END AS Status
FROM dbo.Property p
CROSS JOIN #Months m
WHERE (ABS(CHECKSUM(NEWID())) % 100) < 60; -- ~60% chance
GO

-- ============ 7. Economic indicators monthly ============
INSERT INTO dbo.EconomicIndicator (IndicatorDate, UnemploymentRate, CPI, InterestRate)
SELECT
    m.MonthStart,
    ROUND(3.5 + (CAST(ABS(CHECKSUM(NEWID())) % 50 AS FLOAT) / 100.0), 2) AS UnemploymentRate,
    ROUND(260 + (CAST(ABS(CHECKSUM(NEWID())) % 120 AS FLOAT) / 10.0), 2) AS CPI,
    ROUND(3.0 + (CAST(ABS(CHECKSUM(NEWID())) % 80 AS FLOAT) / 100.0), 2) AS InterestRate
FROM #Months m;
GO

-- ============ 8. Views: Transactions enriched (price per sqft) ============
CREATE VIEW dbo.vw_TransactionsEnriched
AS
SELECT
    t.TransactionID,
    t.PropertyID,
    p.PropertyCode,
    p.Neighborhood,
    t.TransactionDate,
    t.SalePrice,
    p.AreaSqFt,
    CASE WHEN p.AreaSqFt > 0 THEN ROUND(t.SalePrice / CAST(p.AreaSqFt AS FLOAT), 2) ELSE NULL END AS PricePerSqFt
FROM dbo.PropertyTransaction t
JOIN dbo.Property p ON p.PropertyID = t.PropertyID;
GO

-- ============ 9. View: Rental yields (using latest sale price per property) ============
CREATE VIEW dbo.vw_RentalYields
AS
SELECT
    r.RentalID,
    r.PropertyID,
    p.PropertyCode,
    p.Neighborhood,
    r.RentStartDate,
    r.MonthlyRent,
    p.AreaSqFt,
    -- latest sale price for the property (NULL if none)
    (
        SELECT TOP (1) pt.SalePrice
        FROM dbo.PropertyTransaction pt
        WHERE pt.PropertyID = r.PropertyID
        ORDER BY pt.TransactionDate DESC, pt.TransactionID DESC
    ) AS LatestSalePrice,
    CASE
        WHEN p.AreaSqFt > 0
             AND (SELECT TOP (1) pt.SalePrice FROM dbo.PropertyTransaction pt WHERE pt.PropertyID = r.PropertyID ORDER BY pt.TransactionDate DESC, pt.TransactionID DESC) > 0
        THEN ROUND((r.MonthlyRent * 12.0) /
                (SELECT TOP (1) pt.SalePrice FROM dbo.PropertyTransaction pt WHERE pt.PropertyID = r.PropertyID ORDER BY pt.TransactionDate DESC, pt.TransactionID DESC)
            , 4)
        ELSE NULL
    END AS RentalYieldPct
FROM dbo.Rental r
JOIN dbo.Property p ON p.PropertyID = r.PropertyID;
GO

-- ============ 10. Latest listing per property (use ROW_NUMBER to avoid nested window functions) ============
IF OBJECT_ID('tempdb..#LatestListings') IS NOT NULL DROP TABLE #LatestListings;
SELECT
    l.ListingID,
    l.PropertyID,
    p.Neighborhood,
    l.ListingDate,
    l.Status,
    ROW_NUMBER() OVER (PARTITION BY l.PropertyID ORDER BY l.ListingDate DESC, l.ListingID DESC) AS rn
INTO #LatestListings
FROM dbo.Listing l
JOIN dbo.Property p ON p.PropertyID = l.PropertyID;

-- Keep only latest per property
;WITH Latest AS (
    SELECT ListingID, PropertyID, Neighborhood, ListingDate, Status
    FROM #LatestListings WHERE rn = 1
)
-- We can use Latest CTE in following queries (no persistent table created)
SELECT TOP (0) * FROM Latest; -- noop to ensure CTE compiles (safe)
GO

-- ============ 11. Market summary view (monthly per neighborhood) ============
CREATE VIEW dbo.vw_MarketSummary
AS
SELECT
    CAST(DATEADD(DAY, 0, DATEFROMPARTS(YEAR(t.TransactionDate), MONTH(t.TransactionDate), 1)) AS DATE) AS MonthStart,
    t.Neighborhood,
    COUNT(DISTINCT t.TransactionID) AS SalesCount,
    COUNT(DISTINCT CASE WHEN l.Status = 'Active' THEN l.ListingID END) AS ActiveListings,
    ROUND(AVG(CAST(t.SalePrice AS FLOAT)), 2) AS AvgSalePrice,
    ROUND(AVG(CAST(t.PricePerSqFt AS FLOAT)), 2) AS AvgPricePerSqFt,
    ROUND(AVG(CAST(r.MonthlyRent AS FLOAT)), 2) AS AvgMonthlyRent,
    ROUND(AVG(
        CASE
            WHEN t.SalePrice > 0 THEN (r.MonthlyRent * 12.0) / t.SalePrice
            ELSE NULL
        END
    ), 4) AS AvgRentalYieldPct
FROM dbo.vw_TransactionsEnriched t
LEFT JOIN dbo.Property p ON p.PropertyID = t.PropertyID
LEFT JOIN dbo.Rental r ON r.PropertyID = t.PropertyID
LEFT JOIN dbo.Listing l ON l.PropertyID = t.PropertyID
GROUP BY DATEFROMPARTS(YEAR(t.TransactionDate), MONTH(t.TransactionDate), 1), t.Neighborhood;
GO

-- ============ 12. Example queries for dashboard ============

-- A) Price trend by neighborhood (time series)
SELECT MonthStart, Neighborhood, SalesCount, AvgSalePrice, AvgPricePerSqFt
FROM dbo.vw_MarketSummary
ORDER BY MonthStart, Neighborhood;

-- B) Rental yield by neighborhood (aggregated)
SELECT Neighborhood,
       AVG(AvgMonthlyRent * 12) AS AvgAnnualRent,
       AVG(AvgSalePrice) AS AvgSalePrice,
       CASE WHEN AVG(AvgSalePrice) > 0 THEN ROUND(AVG(AvgMonthlyRent * 12) / AVG(AvgSalePrice), 4) ELSE NULL END AS AvgRentalYieldPct
FROM dbo.vw_MarketSummary
GROUP BY Neighborhood
ORDER BY AvgRentalYieldPct DESC;

-- C) Supply vs Demand (Active listings vs SalesCount)
SELECT MonthStart, Neighborhood, ActiveListings, SalesCount,
       CASE WHEN SalesCount = 0 THEN NULL ELSE CAST(ActiveListings AS FLOAT) / SalesCount END AS ListingToSalesRatio
FROM dbo.vw_MarketSummary
ORDER BY MonthStart DESC, Neighborhood;

-- D) Hotspots / Heatmap data: use latest 12 months, group by rounded lat/lon bucket
SELECT
    p.Neighborhood,
    ROUND(p.Latitude, 3) AS LatBucket,
    ROUND(p.Longitude, 3) AS LonBucket,
    COUNT(pt.TransactionID) AS SalesCount,
    ROUND(AVG(CAST(pt.SalePrice AS FLOAT)), 2) AS AvgSalePrice,
    ROUND(AVG(CAST(pt.SalePrice AS FLOAT) / NULLIF(p.AreaSqFt, 0)), 2) AS AvgPricePerSqFt,
    MIN(p.Latitude) AS LatSample,
    MIN(p.Longitude) AS LonSample
FROM dbo.PropertyTransaction pt
JOIN dbo.Property p ON p.PropertyID = pt.PropertyID
WHERE pt.TransactionDate >= DATEADD(MONTH, -12, GETDATE())
GROUP BY p.Neighborhood, ROUND(p.Latitude, 3), ROUND(p.Longitude, 3)
ORDER BY SalesCount DESC;

-- E) Vacancy proxy: (Active listings / total properties) per neighborhood (latest snapshot)
;WITH LatestListingPerProperty AS (
    SELECT PropertyID, Neighborhood, Status
    FROM (
        SELECT l.PropertyID, p.Neighborhood, l.Status,
               ROW_NUMBER() OVER (PARTITION BY l.PropertyID ORDER BY l.ListingDate DESC, l.ListingID DESC) AS rn
        FROM dbo.Listing l
        JOIN dbo.Property p ON p.PropertyID = l.PropertyID
    ) x
    WHERE x.rn = 1
)
SELECT ll.Neighborhood,
       COUNT(*) AS PropertiesInNeighborhood,
       SUM(CASE WHEN ll.Status = 'Active' THEN 1 ELSE 0 END) AS ActiveListings,
       CAST(SUM(CASE WHEN ll.Status = 'Active' THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*) AS VacancyProxy
FROM LatestListingPerProperty ll
GROUP BY ll.Neighborhood
ORDER BY VacancyProxy DESC;

-- F) Correlate monthly avg price with economic indicators
;WITH PriceMonth AS (
    SELECT MonthStart, Neighborhood, AVG(AvgSalePrice) AS AvgSalePrice
    FROM dbo.vw_MarketSummary
    GROUP BY MonthStart, Neighborhood
)
SELECT pm.MonthStart, pm.Neighborhood, pm.AvgSalePrice, ei.UnemploymentRate, ei.CPI, ei.InterestRate
FROM PriceMonth pm
LEFT JOIN dbo.EconomicIndicator ei ON YEAR(ei.IndicatorDate) = YEAR(pm.MonthStart) AND MONTH(ei.IndicatorDate) = MONTH(pm.MonthStart)
ORDER BY pm.MonthStart;
GO

-- ============ 13. Cleanup temporary objects ============
IF OBJECT_ID('tempdb..#Months') IS NOT NULL DROP TABLE #Months;
IF OBJECT_ID('tempdb..#LatestListings') IS NOT NULL DROP TABLE #LatestListings;
GO

/* Usage notes:
   - Run this script in the database you already opened (do not run a USE to a DB name that doesn't exist).
   - In Power BI: Get Data -> SQL Server -> choose the same server + database. Import views: vw_MarketSummary, vw_TransactionsEnriched, vw_RentalYields.
   - For heatmaps, use LatSample/LonSample or the Property table lat/long.
*/
