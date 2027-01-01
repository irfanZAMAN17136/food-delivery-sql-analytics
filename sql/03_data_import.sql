USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Replace E:\DeliveryCenter with your extracted folder in all four paths.
-- Windows CRLF files, comma separated, with one header row.
SET DATEFORMAT mdy;
SET XACT_ABORT ON;

IF EXISTS (SELECT 1 FROM dbo.orders) OR EXISTS (SELECT 1 FROM dbo.stores)
    OR EXISTS (SELECT 1 FROM dbo.hubs) OR EXISTS (SELECT 1 FROM dbo.channels)
    THROW 50000, 'Import needs empty tables. Check the current database.', 1;

BEGIN TRANSACTION;

BULK INSERT dbo.hubs
FROM 'E:\DeliveryCenter\hubs.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', CODEPAGE = '1252', MAXERRORS = 0);

BULK INSERT dbo.stores
FROM 'E:\DeliveryCenter\stores.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', CODEPAGE = '1252', MAXERRORS = 0);

BULK INSERT dbo.channels
FROM 'E:\DeliveryCenter\channels.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', CODEPAGE = '1252', MAXERRORS = 0);

BULK INSERT dbo.orders
FROM 'E:\DeliveryCenter\orders.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', CODEPAGE = '1252', MAXERRORS = 0);

IF (SELECT COUNT(*) FROM dbo.orders) <> 368999
    OR (SELECT COUNT(*) FROM dbo.stores) <> 951
    OR (SELECT COUNT(*) FROM dbo.channels) <> 40
    OR (SELECT COUNT(*) FROM dbo.hubs) <> 32
    THROW 50001, 'Unexpected row count. Check the files.', 1;

COMMIT;
