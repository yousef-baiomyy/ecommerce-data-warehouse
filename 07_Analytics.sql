

GO
SELECT * FROM FactSales;
GO
SELECT * FROM DimOrderStatus;
GO 
SELECT * FROM DimDate;
GO
SELECT * FROM DimProduct;
GO
SELECT * FROM DimCustomer;
GO
SELECT * FROM DimGeography;
GO
SELECT * FROM DimPaymentMethod;


-- Q1: Monthly completed sales
SELECT D.[Year], D.[Month], D.MonthName,
       FORMAT(SUM(F.LineTotal), 'C', 'en-US') AS Sales
FROM FactSales F
JOIN DimDate D         ON D.DateKey = F.DateKey
JOIN DimOrderStatus DO ON DO.StatusKey = F.StatusKey
WHERE DO.StatusName = 'Completed'
GROUP BY D.[Year], D.[Month], D.MonthName
ORDER BY D.[Year], D.[Month];


--2 Which product categories generate the highest sales?
SELECT  P.CategoryName,
		FORMAT(SUM(F.LineTotal), 'C', 'en-US') AS Sales
FROM FactSales F 
JOIN DimProduct P ON F.ProductKey = P.ProductKey
JOIN DimOrderStatus DO ON DO.StatusKey = F.StatusKey
WHERE DO.StatusName = 'Completed'
GROUP BY  P.CategoryName 
ORDER BY SUM(F.LineTotal) DESC;


--3 Who are the top customers based on sales value?
SELECT TOP 10 
       C.CustomerID,
	   C.CustomerName,
	   FORMAT(SUM(F.LineTotal), 'C', 'en-US') AS Sales
FROM FactSales F
JOIN DimCustomer C ON F.CustomerKey = C.CustomerKey
JOIN DimOrderStatus DO ON DO.StatusKey = F.StatusKey
WHERE DO.StatusName = 'Completed'
GROUP BY C.CustomerID, C.CustomerName
ORDER BY SUM(F.LineTotal) DESC;


--4 Which shipping cities generate the highest sales?
SELECT  TOP 20
		G.CityName,
		G.CountryName,
		FORMAT(SUM(F.LineTotal), 'C', 'en-US') AS Sales
FROM FactSales F
JOIN DimGeography G  ON G.GeographyKey = F.ShippingGeographyKey
JOIN DimOrderStatus DO ON DO.StatusKey = F.StatusKey
WHERE DO.StatusName = 'Completed'
GROUP BY G.CityName,
		G.CountryName
ORDER BY SUM(F.LineTotal) DESC


--5 Which products sell the most units?
SELECT
		P.ProductID,
		P.ProductName,
		SUM(F.Quantity) N_Quantity	
FROM FactSales F
JOIN DimProduct P  ON F.ProductKey = P.ProductKey
JOIN DimOrderStatus DO ON DO.StatusKey = F.StatusKey
WHERE DO.StatusName = 'Completed'
GROUP BY P.ProductID , P.ProductName
ORDER BY SUM(F.Quantity) DESC
;



-- Q6: Payment methods by number of orders  (all orders)
SELECT PM.MethodName,
       COUNT(DISTINCT F.OrderID) AS OrdersCount
FROM FactSales F
JOIN DimPaymentMethod PM ON F.PaymentMethodKey = PM.PaymentMethodKey
GROUP BY PM.MethodName
ORDER BY OrdersCount DESC;


-- Q7: Order cancellation rate  (all orders)
SELECT COUNT(DISTINCT CASE WHEN DO.StatusName = 'Cancelled' THEN F.OrderID END) AS CancelledOrders,
       COUNT(DISTINCT F.OrderID) AS TotalOrders,
       CAST(COUNT(DISTINCT CASE WHEN DO.StatusName = 'Cancelled' THEN F.OrderID END) * 100.0
            / COUNT(DISTINCT F.OrderID) AS DECIMAL(5,2)) AS CancellationRatePct
FROM FactSales F
JOIN DimOrderStatus DO ON DO.StatusKey = F.StatusKey;

