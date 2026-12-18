DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_INVOICE		VARCHAR(20)
DECLARE @PARM_CANCELLED		INT
DECLARE @PARM_Subscription	INT
DECLARE @PARM_Late_Notice	INT

SET @PARM_CLIENTID	= '312655'
SET @PARM_FACILITYID = '313244'
SET @PARM_START		= '11/1/2025'
SET @PARM_STOP		= '11/30/2025'
SET @PARM_CANCELLED	= 1
SET @PARM_INVOICE	= '469135'
SET @PARM_Subscription	 = 0
SET @PARM_Late_Notice	= 0

--================================================================================================================================
--	EXAM_PROD_SUMMARY
--================================================================================================================================
/*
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
	, Customer_CS			VARCHAR(250)
	, Service_Type			VARCHAR(20)
	, WO_No					VARCHAR(20)
	, Invoice_No			VARCHAR(20)
	, Invoice_Month			INT
	, Invoice_Date			DATETIME
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, WOL_Description		VARCHAR(800)
	, Total_Price			DEC(10,2)
)

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]						AS Company_No
			, C.[Company Name]					AS Company_Name
			, C.No_								AS Customer_No
			, C.Name							AS Customer_Name
			, C.City + ', ' + C.County + ' ' + C.[Post Code] 		AS Customer_CS
			, WOH.service_type					AS Service_Type
			, WOH.No_							AS WO_No
			, SIH.No_							AS Invoice_No
			, MONTH(SIH.[Posting Date])			AS Invoice_Month
			, SIH.[Posting Date]				AS Invoice_Date
			, WOH.[Service Start Date]			AS Service_Start_Date
			, WOH.[Service End Date]			AS Service_End_Date
			, LTRIM(RTRIM(SIL.Description))		AS WOL_Description
			, CONVERT(DEC(10,2), SIL.[Amount Including VAT])	AS Total_Price
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH 
				INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
			ON SIH.[Work Order No_] = WOH.No_
	WHERE C.[Company No_] = @PARM_CLIENTID
		--AND (C.No_ IN (@PARM_FACILITYID) OR C.No_ = @PARM_CLIENTID)
		AND (SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP OR SIH.No_ = @PARM_INVOICE)
		AND ((S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') AND @PARM_CANCELLED = 0)
			OR (S.WO_Status NOT IN ('OPEN', 'LOST') AND @PARM_CANCELLED = 1))
	
	-- Source Link
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]						AS Company_No
			, C.[Company Name]					AS Company_Name
			, C.No_								AS Customer_No
			, C.Name							AS Customer_Name
			, C.City + ', ' + C.County + ' ' + C.[Post Code] 		AS Customer_CS
			, 'Source Link'						AS Service_Type
			, SIH.[Work Order No_]				AS WO_No
			, SIH.No_							AS Invoice_No
			, MONTH(SIH.[Posting Date])			AS Invoice_Month
			, SIH.[Posting Date]				AS Invoice_Date
			, NULLIF(SIH.[Injury Date], '17530101')	AS Service_Start_Date
			, NULLIF(SIH.[Injury Date], '17530101')	AS Service_End_Date
			, LTRIM(RTRIM(SIL.Description))		AS WOL_Description
			, CONVERT(DEC(10,2), SIL.[Amount Including VAT])	AS Total_Price
	FROM dbo.[Examinetics$Sales Invoice Header] SIH 
		INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = SIH.[Bill-to Customer No_]
	WHERE C.[Company No_] = @PARM_CLIENTID
		AND (C.No_ IN (@PARM_FACILITYID) OR C.No_ = @PARM_CLIENTID)
		AND (SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP OR SIH.No_ = @PARM_INVOICE)
		AND SIH.[Work Order No_] NOT IN (SELECT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)


--select * FROM #TBL_TEMP where Invoice_No = '364668'

SELECT	T.Company_No			
		, T.Company_Name		
		, T.Customer_No		
		, T.Customer_Name		
		, T.Customer_CS
		, T.Service_Type
		, T.Invoice_Month
		, CONVERT(VARCHAR(10), MIN(T.Service_Start_Date), 101)	+ ' - ' + CONVERT(VARCHAR(10), MAX(T.Service_End_Date), 101)	AS Service_Dates
		, T.WOL_Description
		, SUM(Total_Price) AS Total_Price
FROM #TBL_TEMP T
GROUP BY T.Company_No			
		, T.Company_Name		
		, T.Customer_No		
		, T.Customer_Name		
		, T.Customer_CS
		, T.Service_Type
		, T.Invoice_Month
		, T.WOL_Description
ORDER BY T.Invoice_Month
		, T.Customer_Name
*/

--================================================================================================================================
--	EXAM_PROD
--================================================================================================================================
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
	Source					VARCHAR(20)
	, Company_No			VARCHAR(20)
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
	, PO_Number				VARCHAR(80)
	, Cost_Center			VARCHAR(50)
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
	, Employee_Name			VARCHAR(35)
	, Order_Type			VARCHAR(50)
	, Description			VARCHAR(35)
	, Injury_Date			DATETIME
	, Date_Reported			DATETIME
	, Chief_Complaint		VARCHAR(100)
	, Comments				VARCHAR(250)
	, Company_Required_Data VARCHAR(100)
	, Ordered_By			VARCHAR(50)
)

IF @PARM_Subscription = 0
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT DISTINCT	'Examinetics'	AS Source
				, C.[Company No_]		AS Company_No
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
				, STUFF((	SELECT DISTINCT ',' + Description
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 2
							FOR XML PATH('')),1,1,'') AS Unit

				, STUFF((	SELECT ',' + BATCH_ID
							FROM DataPipe_PROD.dbo.BATCH
							WHERE WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
							FOR XML PATH('')),1,1,'') AS Batch_Number
				, NULL AS Late_Notice

				-- Source Link Extra Needs
				, NULL	AS Employee_Name
				, NULL	AS Order_Type
				, NULL	AS Description
				, NULL	AS Injury_Date
				, NULL	AS Date_Reported
				, NULL	AS Chief_Complaint
				, NULL	AS Comments				
				, NULL	AS Company_Required_Data
				, NULL	AS Ordered_By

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
		WHERE C.[Company No_] = @PARM_CLIENTID
			--AND (C.No_ IN (@PARM_FACILITYID) OR C.No_ = @PARM_CLIENTID)
			AND ((SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP AND @PARM_START IS NOT NULL) OR SIH.No_ = @PARM_INVOICE)
			AND ((S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') AND @PARM_CANCELLED = 0)
				OR (S.WO_Status NOT IN ('OPEN', 'LOST') AND @PARM_CANCELLED = 1))

		-- Source Link
	--UNION ALL
	INSERT INTO #TBL_TEMP
		SELECT 	DISTINCT 'Source Link'	AS Source
				, C.[Company No_]		AS Company_No
				, C.[Company Name]			AS Company_Name
				, SIH.[Sell-to Customer No_]	AS Customer_No
				, SIH.[Sell-to Customer Name]	AS Customer_Name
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
				, CTR.global_po_no		 	AS PO_Number
				, BTC.cost_center			AS Cost_Center
				, SIL.[Line No_]				AS Line_No
				, CONVERT(INT, SIL.Quantity)	AS Completed_No
				, SIH.[Work Order No_]			AS WO_No
				, SIL.Description				AS WOL_Description
				, CONVERT(DEC(10,2), SIL.[Unit Price]) AS Unit_Price
				, CONVERT(DEC(10,2), SIL.Amount)	AS SubTotal_Price
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT] - SIL.Amount)	AS Tax
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT])	AS Total_Price
				, NULLIF(SIL.[Service Date], '17530101')	AS Service_Start_Date
				, NULLIF(SIL.[Service Date], '17530101')	AS Service_End_Date
				, NULL AS Unit
				, NULL AS Batch_Number
				, NULL AS Late_Notice

				-- Source Link Extra Needs
				, NULLIF(SIH.[Employee Name], '')		AS Employee_Name
				, NULLIF(SIH.[Order Type], '')			AS Order_Type
				, NULLIF(SIH.[Service Profile], '')		AS Description
				, NULLIF(SIH.[Injury Date], '17530101')	AS Injury_Date
				, NULLIF(SIH.[Date Reported], '17530101') AS Date_Reported
				, NULLIF(SIH.[Chief Complaint], '')		AS Chief_Complaint
				, NULLIF(SIH.Comments, '')				AS Comments				
				, NULLIF(SIH.[Company Required Data], '')	AS Company_Required_Data
				, NULLIF(SIH.[Ordered By], '')			AS Ordered_By
		FROM dbo.[Examinetics$Sales Invoice Header] SIH 
					INNER JOIN dbo.Examinetics$Contact CON 
						INNER JOIN dbo.Examinetics$Customer BTC ON BTC.No_ = CON.No_
								LEFT OUTER JOIN dbo.Examinetics$Contact BT on BT.No_ = BTC.[Billing Contact No_]
				ON CON.No_ = SIH.[Sell-to Customer No_]
			INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = SIH.[Sell-to Customer No_]
			INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
			LEFT OUTER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = MIS_Reports.[dbo].[uf_NAV_Contract_ForDate_V2] (SIH.[Sell-to Customer No_], SIH.[Posting Date])
		WHERE C.[Company No_] = @PARM_CLIENTID
			--AND (C.No_ IN (@PARM_FACILITYID) OR C.No_ = @PARM_CLIENTID)
			AND ((SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP AND @PARM_START IS NOT NULL) OR SIH.No_ = @PARM_INVOICE)
			AND SIH.[Work Order No_] NOT IN (SELECT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)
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
		WHERE C.[Company No_] = @PARM_CLIENTID
			AND CLE.[Customer No_] IN (@PARM_FACILITYID)
			AND CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) > 60 THEN CONVERT(DEC(10,2), X.Total_Price) ELSE 0 END > 0
			AND X.Due_Date > '1/1/2022'
			AND CLE.[Open] = 1

	INSERT INTO #TBL_TEMP
		SELECT DISTINCT	'Examinetics'		AS Source
				, C.[Company No_]			AS Company_No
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
				, STUFF((	SELECT DISTINCT ',' + Description
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 2
							FOR XML PATH('')),1,1,'') AS Unit

				, STUFF((	SELECT ',' + BATCH_ID
							FROM DataPipe_PROD.dbo.BATCH
							WHERE WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
							FOR XML PATH('')),1,1,'') AS Batch_Number
				, CASE WHEN DATEDIFF(DAY, SIH.[Due Date], @PARM_DATE) BETWEEN 61 AND 90 THEN 'To90Days' ELSE 'Greater90Days' END AS Late_Notice

				-- Source Link Extra Needs
				, NULL	AS Employee_Name
				, NULL	AS Order_Type
				, NULL	AS Description
				, NULL	AS Injury_Date
				, NULL	AS Date_Reported
				, NULL	AS Chief_Complaint
				, NULL	AS Comments				
				, NULL	AS Company_Required_Data 
				, NULL	AS Ordered_By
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
		-- Source Link
	INSERT INTO #TBL_TEMP
		SELECT DISTINCT	'Source Link'		AS Source
				, C.[Company No_]			AS Company_No
				, C.[Company Name]			AS Company_Name
				, SIH.[Sell-to Customer No_]	AS Customer_No
				, SIH.[Sell-to Customer Name]	AS Customer_Name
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
				, CTR.global_po_no		 	AS PO_Number
				, BTC.cost_center			AS Cost_Center
				, SIL.[Line No_]				AS Line_No
				, CONVERT(INT, SIL.Quantity)	AS Completed_No
				, SIH.[Work Order No_]			AS WO_No
				, SIL.Description				AS WOL_Description
				, CONVERT(DEC(10,2), SIL.[Unit Price]) AS Unit_Price
				, CONVERT(DEC(10,2), SIL.Amount)	AS SubTotal_Price
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT] - SIL.Amount)	AS Tax
				, CONVERT(DEC(10,2), SIL.[Amount Including VAT])	AS Total_Price
				, NULLIF(SIL.[Service Date], '17530101')	AS Service_Start_Date
				, NULLIF(SIL.[Service Date], '17530101')	AS Service_End_Date
				, NULL AS Unit
				, NULL AS Batch_Number
				, CASE WHEN DATEDIFF(DAY, SIH.[Due Date], @PARM_DATE) BETWEEN 61 AND 90 THEN 'To90Days' ELSE 'Greater90Days' END AS Late_Notice

				-- Source Link Extra Needs
				, NULLIF(SIH.[Employee Name], '')		AS Employee_Name
				, NULLIF(SIH.[Order Type], '')			AS Order_Type
				, NULLIF(SIH.[Service Profile], '')		AS Description
				, NULLIF(SIH.[Injury Date], '17530101')	AS Injury_Date
				, NULLIF(SIH.[Date Reported], '17530101') AS Date_Reported
				, NULLIF(SIH.[Chief Complaint], '')		AS Chief_Complaint
				, NULLIF(SIH.Comments, '')				AS Comments				
				, NULLIF(SIH.[Company Required Data], '')	AS Company_Required_Data
				, NULLIF(SIH.[Ordered By], '')			AS Ordered_By
		FROM dbo.[Examinetics$Sales Invoice Header] SIH 
			INNER JOIN dbo.Examinetics$Contact CON 
				INNER JOIN dbo.Examinetics$Customer BTC ON BTC.No_ = CON.No_
						LEFT OUTER JOIN dbo.Examinetics$Contact BT on BT.No_ = BTC.[Billing Contact No_]
			ON CON.No_ = SIH.[Bill-to Customer No_]
			INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
			INNER JOIN #TBL_INVOICES I ON I.Invoice_No = SIH.No_ COLLATE Latin1_General_100_CI_AS
									AND I.Late_Notice = @PARM_Late_Notice
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = SIH.[Sell-to Customer No_]
			INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
			LEFT OUTER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = MIS_Reports.[dbo].[uf_NAV_Contract_ForDate_V2] (SIH.[Sell-to Customer No_], SIH.[Posting Date])
		WHERE SIH.[Work Order No_] NOT IN (SELECT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)
END

SELECT	T.*
		, CASE	WHEN T.Source = 'Examinetics' 
				THEN 3.7 - (CT * .167)
				ELSE 2.0 - (CT * .167) END AS ROW_HEIGHT
		--, @PARM_ROW_HEIGHT - (CT * .167) AS ROW_HEIGHT
FROM #TBL_TEMP T
INNER JOIN
	(
		SELECT	Invoice_No
				, COUNT(*) CT
		FROM #TBL_TEMP
		GROUP BY Invoice_No
	) C ON C.Invoice_No = T.Invoice_No
