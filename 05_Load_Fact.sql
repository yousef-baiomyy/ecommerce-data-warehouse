USE EcommerceDW;
GO

INSERT INTO dbo.FactSales (OrderItemID, OrderID, DateKey, CustomerKey, ProductKey,
                           ShippingGeographyKey, PaymentMethodKey, StatusKey,
                           Quantity, UnitPrice, LineTotal)
SELECT oi.OrderItemID,
       o.OrderID,
       dd.DateKey,
       dc.CustomerKey,
       dp.ProductKey,
       dg.GeographyKey,
       dpm.PaymentMethodKey,
       ds.StatusKey,
       oi.Quantity,
       oi.UnitPriceAtSale,
       oi.LineTotal
FROM stg.OrderItems oi                                                      -- السطر (الـ Grain)
JOIN stg.Orders o              ON oi.OrderID = o.OrderID                    -- بيانات الطلب
JOIN dbo.DimDate dd            ON dd.FullDate = o.OrderDate                 -- lookup التاريخ
JOIN dbo.DimCustomer dc        ON dc.CustomerID = o.CustomerID              -- lookup العميل
JOIN dbo.DimProduct dp         ON dp.ProductID = oi.ProductID               -- lookup المنتج
JOIN dbo.DimGeography dg       ON dg.CityID = o.ShippingCityID              -- lookup مدينة الشحن
JOIN dbo.DimPaymentMethod dpm  ON dpm.PaymentMethodID = o.PaymentMethodID   -- lookup الدفع
JOIN dbo.DimOrderStatus ds     ON ds.StatusID = o.StatusID                  -- lookup الحالة
WHERE NOT EXISTS (SELECT 1 FROM dbo.FactSales f
                  WHERE f.OrderItemID = oi.OrderItemID);
GO

-- المطابقة: المصدر vs الـ Warehouse
SELECT 'Staging' AS Source, COUNT(*) AS Rows, SUM(LineTotal) AS TotalSales FROM stg.OrderItems
UNION ALL
SELECT 'FactSales', COUNT(*), SUM(LineTotal) FROM dbo.FactSales;