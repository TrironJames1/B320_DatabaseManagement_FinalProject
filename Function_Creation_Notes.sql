-- Terrance Dessaure

DROP FUNCTION IF EXISTS dbo.fn_GetInvoiceCount;
GO

CREATE FUNCTION dbo.fn_GetInvoiceCount
(
	@VendorID INT,
	@Year INT

)
RETURNS INT
AS 
BEGIN
	DECLARE @InvoiceCount INT;

	SELECT @InvoiceCount = ISNULL(COUNT(*), 0)
	FROM Invoices
	WHERE VendorID = @VendorID
		AND YEAR(InvoiceDate) = @Year

	RETURN @InvoiceCount;
END;
GO

-- Use the Function
CREATE VIEW vICE_16_1
AS
SELECT VendorID,
		dbo.fn_GetInvoiceCount (VendorID, 2022) AS InvoiceCoint_2022,
		dbo.fn_GetInvoiceCount (VendorID, 2023) AS InvoiceCoint_2023	
FROM Invoices
ORDER BY VendorID