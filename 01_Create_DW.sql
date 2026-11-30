USE EcommerceDW;
GO

-- نمسح القديم (الفاكت الأول لأنه مربوط بالباقي)
DROP TABLE IF EXISTS dbo.FactSales;
DROP TABLE IF EXISTS dbo.DimDate;
DROP TABLE IF EXISTS dbo.DimCustomer;
DROP TABLE IF EXISTS dbo.DimProduct;
DROP TABLE IF EXISTS dbo.DimGeography;
DROP TABLE IF EXISTS dbo.DimPaymentMethod;
DROP TABLE IF EXISTS dbo.DimOrderStatus;
GO

CREATE TABLE dbo.DimPaymentMethod (
    PaymentMethodKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    PaymentMethodID  INT NOT NULL UNIQUE,
    MethodName       NVARCHAR(80) NOT NULL
);

CREATE TABLE dbo.DimOrderStatus (
    StatusKey  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    StatusID   INT NOT NULL UNIQUE,
    StatusName NVARCHAR(50) NOT NULL
);

CREATE TABLE dbo.DimGeography (
    GeographyKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CityID       INT NOT NULL UNIQUE,
    CityName     NVARCHAR(100) NOT NULL,
    CountryName  NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.DimProduct (
    ProductKey       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ProductID        INT NOT NULL UNIQUE,
    ProductName      NVARCHAR(150) NOT NULL,
    CategoryName     NVARCHAR(100) NOT NULL,
    CurrentUnitPrice DECIMAL(12,2) NOT NULL CHECK (CurrentUnitPrice >= 0),
    IsActive         BIT NOT NULL
);

CREATE TABLE dbo.DimCustomer (
    CustomerKey      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CustomerID       INT NOT NULL UNIQUE,
    CustomerName     NVARCHAR(150) NOT NULL,
    Email            NVARCHAR(200) NOT NULL,   -- الفاضي هنحط مكانه 'Unknown'
    Phone            NVARCHAR(30)  NOT NULL,
    CityName         NVARCHAR(100) NOT NULL,
    CountryName      NVARCHAR(100) NOT NULL,
    RegistrationDate DATE NOT NULL
);

CREATE TABLE dbo.DimDate (
    DateKey   INT NOT NULL PRIMARY KEY,  
    FullDate  DATE NOT NULL UNIQUE,
    [Year]    INT NOT NULL,
    [Quarter] INT NOT NULL,
    [Month]   INT NOT NULL,
    MonthName NVARCHAR(20) NOT NULL,
    DayName   NVARCHAR(20) NOT NULL
);

CREATE TABLE dbo.FactSales (
    SalesKey             INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    OrderItemID          INT NOT NULL UNIQUE,   -- يضمن صف واحد لكل سطر طلب (الـ Grain)
    OrderID              INT NOT NULL,
    DateKey              INT NOT NULL REFERENCES dbo.DimDate(DateKey),
    CustomerKey          INT NOT NULL REFERENCES dbo.DimCustomer(CustomerKey),
    ProductKey           INT NOT NULL REFERENCES dbo.DimProduct(ProductKey),
    ShippingGeographyKey INT NOT NULL REFERENCES dbo.DimGeography(GeographyKey),
    PaymentMethodKey     INT NOT NULL REFERENCES dbo.DimPaymentMethod(PaymentMethodKey),
    StatusKey            INT NOT NULL REFERENCES dbo.DimOrderStatus(StatusKey),
    Quantity             INT NOT NULL CHECK (Quantity > 0),
    UnitPrice            DECIMAL(12,2) NOT NULL CHECK (UnitPrice >= 0),
    LineTotal            DECIMAL(12,2) NOT NULL CHECK (LineTotal >= 0),
    LoadDate             DATETIME2 NOT NULL DEFAULT SYSDATETIME()  -- اتحمّل إمتى
);
GO

































































