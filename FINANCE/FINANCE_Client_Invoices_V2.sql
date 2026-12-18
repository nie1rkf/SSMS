
DECLARE @PARM_CLIENTID		VARCHAR(20)
DECLARE @PARM_FACILITYID	VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_CANCELLED		INT
DECLARE @PARM_Subscription	INT
DECLARE @PARM_Invoice		VARCHAR(20)
DECLARE @PARM_Late_Notice	VARCHAR(20)

SET @PARM_CLIENTID		= '110697'
SET @PARM_FACILITYID	= '268531'
SET @PARM_START			= '4/29/2022'
SET @PARM_STOP			= '5/31/2022'
set @PARM_CANCELLED = 1
SET @PARM_Subscription = 0 -- 0 = No; 1 = Yes
SET @PARM_Subscription = 1 -- 0 = No; 1 = Yes
SET @PARM_Late_Notice = 'Greater90Days'
--SET @PARM_Late_Notice = 'To90Days'

DECLARE @PARM_ROW_HEIGHT	DEC(10,2)
DECLARE @PARM_DATE	DATETIME

SET @PARM_ROW_HEIGHT = 3.7
SET @PARM_DATE = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_INVOICES'))
DROP TABLE #TBL_INVOICES;

CREATE TABLE #TBL_INVOICES
(
	 Invoice_No		VARCHAR(20)
	 , Late_Notice	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;
CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Customer_Address		VARCHAR(50)
	, Customer_CSZ			VARCHAR(200)
	, BillToNo				VARCHAR(20)
	, BillToName			VARCHAR(50)
	, BillToName2			VARCHAR(50)
	, BillToAddress			VARCHAR(50)
	, BillToCSZ				VARCHAR(200)
	, Invoice_No			VARCHAR(30)
	, Invoice_Date			DATETIME
	, Due_Date				DATETIME
	, Payment_Terms_Code	VARCHAR(10)
	, PO_Number				VARCHAR(20)
	, Cost_Center			VARCHAR(20)
	, Line_No				VARCHAR(20)
	, Completed_No			INT
	, WO_No					VARCHAR(20)
	, WOL_Description		VARCHAR(200)
	, Unit_Price			DEC(10,2)
	, SubTotal_Price		DEC(10,2)
	, Tax					DEC(10,2)
	, Total_Price			DEC(10,2)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Unit					VARCHAR(30)
	, Batch_Number			VARCHAR(800)
	, Late_Notice			VARCHAR(20)
)

IF @PARM_Subscription = 0
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT DISTINCT	C.[Company No_]		AS Company_No
				, C.[Company Name]			AS Company_Name
				, WOH.[Customer No_]		AS Customer_No
				, WOH.[Customer Name]		AS Customer_Name
				, C.Address					AS Customer_Address
				, CASE WHEN NULLIF(C.City, '') IS NULL THEN '' ELSE C.City + ', ' END + C.County + ' ' + C.[Post Code] AS Customer_CSZ
				-- BillTo Information
				, CON.No_					AS BillToNo
				, CON.Name					AS BillToName
				, BT.Name					AS BillToName2
				, CON.Address				AS BillToAddress
				, CASE WHEN NULLIF(CON.City, '') IS NULL THEN '' ELSE CON.City + ', ' END + CON.County + ' ' + CON.[Post Code] AS BillToCSZ
				, SIH.No_					AS Invoice_No
				, SIH.[Posting Date]		AS Invoice_Date
				, CASE WHEN LEFT(CUS.[Payment Terms Code], 3) = 'NET' THEN DATEADD(d, CONVERT(INT, RIGHT(CUS.[Payment Terms Code], 2)), SIH.[Posting Date]) END AS Due_Date
				, CUS.[Payment Terms Code]	AS Payment_Terms_Code
				, COALESCE(WOC.Customer_PO, CTR.global_po_no) 	AS PO_Number
				, BTC.cost_center			AS Cost_Center
				, SIL.[Line No_]				AS Line_No
				, CONVERT(INT, SIL.Quantity)	AS Completed_No
				, WOH.No_						AS WO_No
				, SIL.Description				AS WOL_Description
				, CONVERT(DEC(10,2), SIL.[Unit Price]) AS Unit_Price
				, CONVERT(DEC(10,2), SIL.Amount)	AS SubTotal_Price
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT] - SIL.Amount)	AS Tax
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT])	AS Total_Price
				, WOH.[Service Start Date]	AS Service_Start_Date
				, WOH.[Service End Date]	AS Service_End_Date
				, COALESCE(RSE.Unit, WOH.service_type)	AS Unit
				, STUFF((	SELECT ',' + BATCH_ID
							FROM DataPipe_PROD.dbo.BATCH
							WHERE WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
							FOR XML PATH('')),1,1,'') AS Batch_Number
				, NULL AS Late_Notice
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
			LEFT OUTER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
			
			INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH 
					INNER JOIN dbo.Examinetics$Contact CON 
						INNER JOIN dbo.Examinetics$Customer BTC ON BTC.No_ = CON.No_
								LEFT OUTER JOIN dbo.Examinetics$Contact BT on BT.No_ = BTC.[Billing Contact No_]
					ON CON.No_ = SIH.[Bill-to Customer No_]
					LEFT OUTER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = SIH.[Work Order No_]
																			AND WOC.[Customer No_] = SIH.[Bill-to Customer No_]
					INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
				ON SIH.[Work Order No_] = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT DISTINCT [Work Order No_] AS WO_No
							, Description			AS Unit
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 2
				) RSE ON RSE.WO_No = WOH.No_
		WHERE C.[Company No_] = @PARM_CLIENTID
			AND (C.No_ IN (@PARM_FACILITYID) OR C.No_ = @PARM_CLIENTID)
			AND SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
			AND ((S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') AND @PARM_CANCELLED = 0)
				OR (S.WO_Status NOT IN ('OPEN', 'LOST') AND @PARM_CANCELLED = 1))
END
ELSE
IF @PARM_Subscription = 1
BEGIN
	INSERT INTO #TBL_INVOICES
		SELECT	DISTINCT X.Invoice_No
				, CASE WHEN DATEDIFF(DAY, X.Due_Date, @PARM_DATE) BETWEEN 61 AND 90 THEN 'To90Days' ELSE 'Greater90Days' END AS Late_Notice
		FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CLE.[Customer No_]
			INNER JOIN
				(
					SELECT	A.[Customer No_]	AS Customer_No
							, A.[Cust_ Ledger Entry No_]	 AS CLEN
							, A.[Document No_]	AS Invoice_No
							, SIH.[Due Date]	AS Due_Date
							, A.Amount			AS Total_Price
					FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] A
						LEFT OUTER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B ON B.[Cust_ Ledger Entry No_] = A.[Cust_ Ledger Entry No_]
																			AND B.[Entry Type] = 2
						INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.No_ = A.[Document No_]
					WHERE A.[Document Type] = 2	
			) X ON X.Customer_No = CLE.[Customer No_]
				AND X.CLEN = CLE.[Entry No_]
		WHERE CLE.[Open] = 1
			AND CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) > 60 THEN CONVERT(DEC(10,2), X.Total_Price) ELSE 0 END > 0
			AND X.Due_Date > '1/1/2022'
			AND C.[Company No_] = @PARM_CLIENTID
			AND CLE.[Customer No_] = @PARM_FACILITYID

	INSERT INTO #TBL_TEMP
		SELECT DISTINCT	C.[Company No_]		AS Company_No
				, C.[Company Name]			AS Company_Name
				, WOH.[Customer No_]		AS Customer_No
				, WOH.[Customer Name]		AS Customer_Name
				, C.Address					AS Customer_Address
				, CASE WHEN NULLIF(C.City, '') IS NULL THEN '' ELSE C.City + ', ' END + C.County + ' ' + C.[Post Code] AS Customer_CSZ
				-- BillTo Information
				, CON.No_					AS BillToNo
				, CON.Name					AS BillToName
				, BT.Name					AS BillToName2
				, CON.Address				AS BillToAddress
				, CASE WHEN NULLIF(CON.City, '') IS NULL THEN '' ELSE CON.City + ', ' END + CON.County + ' ' + CON.[Post Code] AS BillToCSZ
				, SIH.No_					AS Invoice_No
				, SIH.[Posting Date]		AS Invoice_Date
				, SIH.[Due Date]			AS Due_Date
				, CUS.[Payment Terms Code]	AS Payment_Terms_Code
				, COALESCE(WOC.Customer_PO, CTR.global_po_no) 	AS PO_Number
				, BTC.cost_center			AS Cost_Center
				, SIL.[Line No_]				AS Line_No
				, CONVERT(INT, SIL.Quantity)	AS Completed_No
				, WOH.No_						AS WO_No
				, SIL.Description				AS WOL_Description
				, CONVERT(DEC(10,2), SIL.[Unit Price]) AS Unit_Price
				, CONVERT(DEC(10,2), SIL.Amount)	AS SubTotal_Price
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT] - SIL.Amount)	AS Tax
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT])	AS Total_Price
				, WOH.[Service Start Date]	AS Service_Start_Date
				, WOH.[Service End Date]	AS Service_End_Date
				, COALESCE(RSE.Unit, WOH.service_type)	AS Unit
				, STUFF((	SELECT ',' + BATCH_ID
							FROM DataPipe_PROD.dbo.BATCH
							WHERE WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
							FOR XML PATH('')),1,1,'') AS Batch_Number
				, CASE WHEN DATEDIFF(DAY, SIH.[Due Date], @PARM_DATE) BETWEEN 61 AND 90 THEN 'To90Days' ELSE 'Greater90Days' END AS Late_Notice
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
			LEFT OUTER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
			INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH 
					INNER JOIN dbo.Examinetics$Contact CON 
						INNER JOIN dbo.Examinetics$Customer BTC ON BTC.No_ = CON.No_
								LEFT OUTER JOIN dbo.Examinetics$Contact BT on BT.No_ = BTC.[Billing Contact No_]
					ON CON.No_ = SIH.[Bill-to Customer No_]
					LEFT OUTER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = SIH.[Work Order No_]
																			AND WOC.[Customer No_] = SIH.[Bill-to Customer No_]
					INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
					INNER JOIN #TBL_INVOICES I ON I.Invoice_No = SIH.No_ COLLATE Latin1_General_100_CI_AS
											AND I.Late_Notice = @PARM_Late_Notice
				ON SIH.[Work Order No_] = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT DISTINCT [Work Order No_] AS WO_No
							, Description			AS Unit
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 2
				) RSE ON RSE.WO_No = WOH.No_
END

SELECT	T.*
		, @PARM_ROW_HEIGHT - (CT * .167) AS ROW_HEIGHT
FROM #TBL_TEMP T
INNER JOIN
	(
		SELECT	Invoice_No
				, COUNT(*) CT
		FROM #TBL_TEMP
		GROUP BY Invoice_No
	) C ON C.Invoice_No = T.Invoice_No
