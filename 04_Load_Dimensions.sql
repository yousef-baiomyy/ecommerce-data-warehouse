USE EcommerceDW;
GO


-- WE USE WHERE NOT EXISTS (SELECT 1 ..) TO PREVENT LOAD OLD DATA AGAIN


-- 1) طرق الدفع
INSERT INTO dbo.DimPaymentMethod (PaymentMethodID, MethodName)
SELECT s.PaymentMethodID, TRIM(s.MethodName)
FROM stg.PaymentMethods s
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimPaymentMethod d
                  WHERE d.PaymentMethodID = s.PaymentMethodID);

-- 2) حالة الطلب
INSERT INTO dbo.DimOrderStatus (StatusID, StatusName)
SELECT s.StatusID, TRIM(s.StatusName)
FROM stg.OrderStatuses s
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimOrderStatus d
                  WHERE d.StatusID = s.StatusID);

-- 3) المكان (المدينة + الدولة في صف واحد)
INSERT INTO dbo.DimGeography (CityID, CityName, CountryName)
SELECT ci.CityID, TRIM(ci.CityName), TRIM(co.CountryName)
FROM stg.Cities ci
JOIN stg.Countries co ON ci.CountryID = co.CountryID
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimGeography d
                  WHERE d.CityID = ci.CityID);

-- 4) المنتج (المنتج + الكاتيجوري في صف واحد)
INSERT INTO dbo.DimProduct (ProductID, ProductName, CategoryName, CurrentUnitPrice, IsActive)
SELECT p.ProductID, TRIM(p.ProductName), TRIM(c.CategoryName), p.CurrentUnitPrice, p.IsActive
FROM stg.Products p
JOIN stg.Categories c ON p.CategoryID = c.CategoryID
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimProduct d
                  WHERE d.ProductID = p.ProductID);

-- 5) العميل (+ مدينته ودولته) والفاضي يبقى Unknown
INSERT INTO dbo.DimCustomer (CustomerID, CustomerName, Email, Phone,
                             CityName, CountryName, RegistrationDate)
SELECT cu.CustomerID,
       TRIM(cu.CustomerName),
       ISNULL(TRIM(cu.Email), 'Unknown'),
       ISNULL(TRIM(cu.Phone), 'Unknown'),
       TRIM(ci.CityName),
       TRIM(co.CountryName),
       cu.RegistrationDate
FROM stg.Customers cu
JOIN stg.Cities ci     ON cu.CityID = ci.CityID
JOIN stg.Countries co  ON ci.CountryID = co.CountryID
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimCustomer d
                  WHERE d.CustomerID = cu.CustomerID);

-- 6) التاريخ: يوم بيوم من أول طلب لآخر طلب
DECLARE @d DATE   = (SELECT MIN(OrderDate) FROM stg.Orders);
DECLARE @end DATE = (SELECT MAX(OrderDate) FROM stg.Orders);

WHILE @d <= @end
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.DimDate WHERE FullDate = @d)
        INSERT INTO dbo.DimDate (DateKey, FullDate, [Year], [Quarter], [Month], MonthName, DayName)
        VALUES (YEAR(@d) * 10000 + MONTH(@d) * 100 + DAY(@d),   -- 20250128
                @d, YEAR(@d), DATEPART(QUARTER, @d), MONTH(@d),
                DATENAME(MONTH, @d), DATENAME(WEEKDAY, @d));
    SET @d = DATEADD(DAY, 1, @d);   -- اليوم اللي بعده
END;
GO

-- فحص سريع
SELECT 'DimPaymentMethod', COUNT(*) FROM dbo.DimPaymentMethod
UNION ALL SELECT 'DimOrderStatus', COUNT(*) FROM dbo.DimOrderStatus
UNION ALL SELECT 'DimGeography',   COUNT(*) FROM dbo.DimGeography
UNION ALL SELECT 'DimProduct',     COUNT(*) FROM dbo.DimProduct
UNION ALL SELECT 'DimCustomer',    COUNT(*) FROM dbo.DimCustomer
UNION ALL SELECT 'DimDate',        COUNT(*) FROM dbo.DimDate;


SELECT TOP 5 * FROM dbo.DimDate ORDER BY DateKey;

