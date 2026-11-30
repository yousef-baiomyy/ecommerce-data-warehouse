USE EcommerceDW;
GO

-- ===== 1) مقارنة الأعداد والفلوس: المصدر vs الـ Warehouse =====
SELECT TestName, SourceValue, TargetValue,
       CASE WHEN SourceValue = TargetValue THEN 'PASS' ELSE 'FAIL' END AS Result
FROM (
    SELECT 'Count: Customers' AS TestName,
           (SELECT COUNT(*) FROM stg.Customers) AS SourceValue,
           (SELECT COUNT(*) FROM dbo.DimCustomer) AS TargetValue
    UNION ALL
    SELECT 'Count: Products',
           (SELECT COUNT(*) FROM stg.Products), (SELECT COUNT(*) FROM dbo.DimProduct)
    UNION ALL
    SELECT 'Count: Cities',
           (SELECT COUNT(*) FROM stg.Cities), (SELECT COUNT(*) FROM dbo.DimGeography)
    UNION ALL
    SELECT 'Count: Payment methods',
           (SELECT COUNT(*) FROM stg.PaymentMethods), (SELECT COUNT(*) FROM dbo.DimPaymentMethod)
    UNION ALL
    SELECT 'Count: Order statuses',
           (SELECT COUNT(*) FROM stg.OrderStatuses), (SELECT COUNT(*) FROM dbo.DimOrderStatus)
    UNION ALL
    SELECT 'Count: Order lines',
           (SELECT COUNT(*) FROM stg.OrderItems), (SELECT COUNT(*) FROM dbo.FactSales)
    UNION ALL
    SELECT 'Total sales',
           (SELECT SUM(LineTotal) FROM stg.OrderItems), (SELECT SUM(LineTotal) FROM dbo.FactSales)
) t;

-- ===== 2) فحوصات المشاكل: المفروض كلها 0 =====
SELECT TestName, Issues,
       CASE WHEN Issues = 0 THEN 'PASS' ELSE 'FAIL' END AS Result
FROM (
    SELECT 'Duplicate CustomerID in DimCustomer' AS TestName, COUNT(*) AS Issues
    FROM (SELECT CustomerID FROM dbo.DimCustomer GROUP BY CustomerID HAVING COUNT(*) > 1) d
    UNION ALL
    SELECT 'Duplicate OrderItemID in FactSales (grain)', COUNT(*)
    FROM (SELECT OrderItemID FROM dbo.FactSales GROUP BY OrderItemID HAVING COUNT(*) > 1) d
    UNION ALL
    SELECT 'Fact rows with unknown customer', COUNT(*)
    FROM dbo.FactSales f LEFT JOIN dbo.DimCustomer c ON f.CustomerKey = c.CustomerKey
    WHERE c.CustomerKey IS NULL
    UNION ALL
    SELECT 'Fact rows with unknown product', COUNT(*)
    FROM dbo.FactSales f LEFT JOIN dbo.DimProduct p ON f.ProductKey = p.ProductKey
    WHERE p.ProductKey IS NULL
    UNION ALL
    SELECT 'Wrong LineTotal in FactSales', COUNT(*)
    FROM dbo.FactSales WHERE LineTotal <> Quantity * UnitPrice
    UNION ALL
    SELECT 'Rejected rows (in staging, not in fact)', COUNT(*)
    FROM stg.OrderItems oi
    WHERE NOT EXISTS (SELECT 1 FROM dbo.FactSales f WHERE f.OrderItemID = oi.OrderItemID)
) t;

-- ===== 3) فحص عيّنة: طلب 1001 في المصدر vs الـ Warehouse =====
SELECT 'Source' AS Side, o.OrderID, c.CustomerName, p.ProductName, oi.Quantity, oi.LineTotal
FROM EcommerceOLTP.dbo.OrderItems oi
JOIN EcommerceOLTP.dbo.Orders o    ON oi.OrderID = o.OrderID
JOIN EcommerceOLTP.dbo.Customers c ON o.CustomerID = c.CustomerID
JOIN EcommerceOLTP.dbo.Products p  ON oi.ProductID = p.ProductID
WHERE o.OrderID = 1001
UNION ALL
SELECT 'Warehouse', f.OrderID, dc.CustomerName, dp.ProductName, f.Quantity, f.LineTotal
FROM dbo.FactSales f
JOIN dbo.DimCustomer dc ON f.CustomerKey = dc.CustomerKey
JOIN dbo.DimProduct dp  ON f.ProductKey = dp.ProductKey
WHERE f.OrderID = 1001;