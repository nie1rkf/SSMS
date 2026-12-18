DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_CINTAS		BIT
DECLARE @PARM_OVERDUE		BIT
DECLARE @PARM_SUBSCRIPTION	INT
DECLARE @PARM_EMAIL			INT

SET @PARM_CLIENTID		= '111626'
SET @PARM_FACILITYID	= '241405'
SET @PARM_CINTAS		= 0
SET @PARM_OVERDUE		= 1
SET @PARM_SUBSCRIPTION	= 1
SET @PARM_EMAIL			= 1

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Customer_No'))
DROP TABLE #TBL_Customer_No;

CREATE TABLE #TBL_Customer_No
(
	Company_No		VARCHAR(20)	COLLATE Latin1_General_100_CI_AS
	, Customer_No	VARCHAR(20)	COLLATE Latin1_General_100_CI_AS
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No					VARCHAR(20)
	, Company_Name				VARCHAR(50)
	, Customer_No				VARCHAR(230)
	, Customer_Name				VARCHAR(50)
	, Customer_Address			VARCHAR(50)
	, Customer_City				VARCHAR(30)
	, Customer_State			VARCHAR(30)
	, Customer_Postal_Code		VARCHAR(20)
	, Customer_Source			VARCHAR(20)
	, Collector_ID				VARCHAR(65)
	, Collector_Email			VARCHAR(80)
	, Customer_BillTo			VARCHAR(20)
	, Customer_Billing_Name		VARCHAR(50)
	, Customer_Billing_Email	VARCHAR(80)
	, Customer_Terms			VARCHAR(10)
	, Row_No					INT
	, InvoiceNo					VARCHAR(20)
	, Posting_Date				DATETIME
	, Due_Date					DATETIME
	, SubTotal					DEC(10,2)
	, Tax						DEC(10,2)
	, Total						DEC(10,2)
	, Balance					DEC(10,2)
	, Current_Status			DEC(10,2)
	, [31-60_Status]			DEC(10,2)
	, [61-90_Status]			DEC(10,2)
	, [Over90_Status]			DEC(10,2)
)

INSERT INTO #TBL_TEMP	
	SELECT	DISTINCT COM.No_	AS Company_No
			, COM.Name			AS Company_Name
			, CUS.No_			AS Customer_No
			, CUS.Name			AS Customer_Name
			, CUS.Address		AS Customer_Address
			, CUS.City			AS Customer_City
			, CUS.County		AS Customer_State
			, CUS.[Post Code]	AS Customer_Postal_Code
			, CUS.Source		AS Customer_Source
			, CUS.CollectorId	AS Collector_ID
			, LTRIM(RTRIM(E.[Company E-Mail])) AS Collector_Email
			, CUS.[Billing Contact No_]	AS Customer_BillTo
			, LTRIM(RTRIM(REPLACE(BT.Name, CHAR(10), '')))	AS Customer_Billing_Name
			, LTRIM(RTRIM(BT.[E-Mail])) AS Customer_Billing_Email
			, CUS.[Payment Terms Code]	AS Customer_Terms
			, ROW_NUMBER() OVER (PARTITION BY CUS.No_ ORDER BY CLE.[Posting Date]) AS Row_No
			, CLE.[Document No_]		AS InvoiceNo
			, CLE.[Posting Date]		AS Posting_Date
			, CLE.[Due Date]			AS Due_Date
			--, CLE.[Sales (LCY)]			AS Amount
			, SIL.SubTotal
			, SIL.Tax
			, SIL.Total
			, CONVERT(DEC(10,2), SUM(SIL.Total) OVER (PARTITION BY CUS.No_ ORDER BY CLE.[Document No_], CLE.[Posting Date])) AS Balance
			, CONVERT(DEC(10,2), CASE WHEN CLE.[Posting Date] > DATEADD(DAY, -30, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) THEN SIL.Total ELSE 0 END) AS Current_Status
			, CONVERT(DEC(10,2), CASE WHEN CLE.[Posting Date] BETWEEN DATEADD(DAY, -60, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND DATEADD(DAY, -31, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) THEN SIL.Total ELSE 0 END) AS [31-60_Status]
			, CONVERT(DEC(10,2), CASE WHEN CLE.[Posting Date] BETWEEN DATEADD(DAY, -90, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND DATEADD(DAY, -61, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) THEN SIL.Total ELSE 0 END) AS [61-90_Status]
			, CONVERT(DEC(10,2), CASE WHEN CLE.[Posting Date] < DATEADD(DAY, -91, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) THEN SIL.Total ELSE 0 END) AS [Over90_Status]
	FROM EXM_NAVISION.dbo.Examinetics$Customer CUS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer COM ON COM.No_ = CUS.company_no
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.company_no
														AND C.Monthly_Billing = 0
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$User Setup] U 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Employee] E ON E.No_ = U.employee_no
			ON U.[User ID] = CUS.CollectorId
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact BT ON BT.No_ = CUS.[Billing Contact No_]
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Cust_ Ledger Entry] CLE ON CLE.[Customer No_] = CUS.No_
																		AND CLE.[Document Type] = 2
																		AND CLE.[Sales (LCY)] > 0
																		AND CLE.[Open] = 1
		INNER JOIN 
			(
				SELECT	[Sell-to Customer No_] AS Customer_No
						, [Document No_]  AS InvoiceNo
						, CONVERT(DEC(10,2), SUM(Amount)) AS SubTotal
						, CONVERT(DEC(10,2), SUM([Amount Including VAT] - Amount)) AS Tax
						, CONVERT(DEC(10,2), SUM([Amount Including VAT])) AS Total				
				FROM EXM_NAVISION.dbo.[Examinetics$Sales Invoice Line] 
				GROUP BY [Sell-to Customer No_]
						, [Document No_]
			) SIL ON SIL.InvoiceNo = CLE.[Document No_]
				AND SIL.Customer_No = CLE.[Customer No_]
	WHERE COM.No_ = @PARM_CLIENTID
		--AND CUS.No_ IN (@PARM_FACILITYID)
		--AND CUS.[Print Statements] = 1
		AND NULLIF(CLE.[Closed at Date], '17530101') IS NULL
		--AND ((CUS.Source <> 'CINTAS' AND @PARM_CINTAS = 0) OR @PARM_CINTAS = 1)
		--AND ((NULLIF(BT.[E-Mail], '') IS NOT NULL AND @PARM_EMAIL = 1) OR (NULLIF(BT.[E-Mail], '') IS NULL AND @PARM_EMAIL = 0) OR @PARM_EMAIL IS NULL)

--select * from #TBL_TEMP 

SELECT	T.Company_No
		, T.Company_Name
		, T.Customer_No
		, T.Customer_Name
		, T.Customer_Address
		, T.Customer_City
		, T.Customer_State
		, T.Customer_Postal_Code
		, T.Customer_Source
		, T.Collector_ID
		, T.Collector_Email
		, T.Customer_BillTo
		, T.Customer_Billing_Name
		, T.Customer_Billing_Email
		, T.Customer_Terms
		, 4.75 - (M.MAX_ROW_NO * .20) AS ROW_HEIGHT
		, T.InvoiceNo
		, T.Posting_Date
		, T.Due_Date
		, T.SubTotal
		, T.Tax
		, T.Total
		, T.Balance
		, M.MAX_Balance
		, T.Current_Status
		, T.[31-60_Status]
		, T.[61-90_Status]
		, T.[Over90_Status]
FROM #TBL_TEMP T
	INNER JOIN
		(
			SELECT	Customer_No
					, MAX(Row_No) AS MAX_Row_No
					, SUM(Total) AS MAX_Balance
					, SUM([31-60_Status]) AS [SUM_31-60_Status]
					, SUM([61-90_Status]) AS [SUM_61-90_Status]
					, SUM([Over90_Status]) AS [SUM_Over90_Status]
			FROM #TBL_TEMP
			GROUP BY Customer_No
		) M ON M.Customer_No = T.Customer_No
WHERE M.MAX_Balance > 0
	AND (([SUM_31-60_Status] + [SUM_61-90_Status] + [SUM_Over90_Status] > 0 AND @PARM_OVERDUE = 1) OR @PARM_OVERDUE = 0)
ORDER BY Company_Name
		, Customer_Name
		, Posting_Date