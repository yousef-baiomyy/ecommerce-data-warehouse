USE EcommerceDW;
GO

SELECT 'Customers: NULL Email' AS CheckName, COUNT(*) AS Issues
FROM stg.Customers WHERE Email IS NULL  --10
UNION ALL
SELECT 'Customers: NULL Phone', COUNT(*) 
FROM stg.Customers WHERE Phone IS NULL  --7
UNION ALL
SELECT 'Customers: extra spaces in name', COUNT(*) 
FROM stg.Customers WHERE DATALENGTH(CustomerName) <> DATALENGTH(TRIM(CustomerName))   --0
UNION ALL
SELECT 'Cities: extra spaces in name', COUNT(*) 
FROM stg.Cities WHERE DATALENGTH(CityName) <> DATALENGTH(TRIM(CityName))  --0
UNION ALL
SELECT 'Products: extra spaces in name', COUNT(*) AS EX_SP_Pname
FROM stg.Products WHERE DATALENGTH(ProductName) <> DATALENGTH(TRIM(ProductName))
UNION ALL
SELECT 'OrderItems: duplicate OrderItemID', COUNT(*) AS D_OrderItem
FROM (SELECT OrderItemID FROM stg.OrderItems GROUP BY OrderItemID HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'Orders: unknown customer', COUNT(*) AS unknown_customer
FROM stg.Orders o LEFT JOIN stg.Customers c ON o.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL
UNION ALL
SELECT 'Orders: unknown shipping city', COUNT(*) AS unknown_shipping_city
FROM stg.Orders o LEFT JOIN stg.Cities ci ON o.ShippingCityID = ci.CityID
WHERE ci.CityID IS NULL
UNION ALL
SELECT 'OrderItems: unknown product', COUNT(*) AS unknown_product
FROM stg.OrderItems oi LEFT JOIN stg.Products p ON oi.ProductID = p.ProductID
WHERE p.ProductID IS NULL
UNION ALL
SELECT 'OrderItems: wrong LineTotal', COUNT(*) AS wrong_LineTotal
FROM stg.OrderItems WHERE LineTotal <> Quantity * UnitPriceAtSale;
