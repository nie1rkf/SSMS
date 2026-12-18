DECLARE @PARM_Start AS DATETIME
DECLARE @PARM_End AS DATETIME
DECLARE @PARM_NEW AS INT
DECLARE @PARM_INVOICE AS INT
DECLARE @PARM_Salesperson AS VARCHAR(25)

SET @PARM_Start = '1/1/2021'
SET @PARM_End = '12/31/2021'
SET @PARM_Salesperson = 'All'
SET @PARM_NEW = 0		-- 0 = All New & Existing Customers, 1 = New Customers Only
SET @PARM_INVOICE = 0	-- 0 = All WO's regardless of Invoiced or not, 1 = WO's that ARE Invoiced WO's Only, 2 = WO's that are NOT Invoiced

SELECT	ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, CITY 
		, STATE
		, Creation_Date
		, SALES_CODE
		, WO_No
		, INVOICE
		, SERVICE_TYPE
		, STATUS
		, START_DATE
		, END_DATE
		, POSTING_DATE
		, RPRTOTAL
		, CUST_TYPE
FROM
(
	SELECT	DISTINCT O2.No_ AS ORG2_ID
			, O2.Name AS ORG2_NAME
			, WOH.[Customer No_] AS ORG9_ID
			, WOH.[Customer Name] AS ORG9_NAME
			, O9.city AS CITY
			, O9.county AS STATE
			, O9.creation_date	AS Creation_Date
			, O9.[salesperson code] AS SALES_CODE
			, WOH.No_ AS WO_No
			, WOL.INVOICE_No AS INVOICE
			, WOH.service_type AS SERVICE_TYPE
			, WOH.Status AS STATUS
			, WOH.[Service Start Date] AS START_DATE
			, WOH.[Service End Date] AS END_DATE
			, SH.POSTING_DATE AS POSTING_DATE
			, CASE WHEN WOL.INVOICE_No = '' THEN WOL.AMOUNT ELSE SH.Amount END AS RPRTOTAL
			--, CASE WHEN WOL.INVOICE_No = '' THEN WOL.AMOUNT ELSE MIS_Reports.dbo.uf_NAV_Invoice_Amount_Total(WOL.INVOICE_No) END AS RPRTOTAL
			, WOH.[New Customer] AS CUST_TYPE
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Contact] O9 ON O9.[No_] = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Contact] O2 ON O2.NO_ = O9.[COMPANY NO_]
		INNER JOIN 
			(
				SELECT	[Work Order No_]	AS WO_No
						, [Invoice No_]		AS INVOICE_No
						, SUM(Amount)		AS AMOUNT
				FROM dbo.[Examinetics$Work Order Line]
				WHERE NOT (Type = 'CHARGE' AND (No_ = 'SAFETY SANI FUEL' OR No_ = 'ENERGY'))
				GROUP BY [Work Order No_]
						 , [Invoice No_]	
			) WOL ON WOL.WO_No = WOH.[No_]
		LEFT OUTER JOIN 
			(	
				SELECT	SIH.[Work Order No_] AS WO_No
						, SIH.No_ AS INVOICE_No
						, SIH.[Posting Date] AS POSTING_DATE
						, SUM(SIL.Amount) AS Amount
				FROM dbo.[Examinetics$Sales Invoice Header] SIH
					INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
				WHERE NOT (SIL.product_no = 'SAFETY SANI FUEL' OR SIL.product_no = 'ENERGY')
				GROUP BY SIH.[Work Order No_]
						, SIH.No_
						, SIH.[Posting Date]
			) SH ON SH.WO_No = WOL.WO_No
				AND SH.INVOICE_No = WOL.INVOICE_No
	WHERE ((WOH.[New Customer]= 'New' AND @PARM_NEW = 1) OR @PARM_NEW = 0)
		AND (((@PARM_INVOICE = 0 OR (@PARM_INVOICE = 2 AND WOL.INVOICE_No = '')) 
				AND (WOH.[Service Start Date] >= @PARM_Start AND (WOH.[Service End Date] <= @PARM_End OR WOH.[Service End Date] = '1753-01-01')))
			OR ((@PARM_INVOICE = 1 AND WOL.INVOICE_No <> '') AND SH.POSTING_DATE BETWEEN @PARM_Start AND @PARM_End))
		AND (@PARM_Salesperson = O9.[salesperson code] OR @PARM_Salesperson = 'All')
) T
WHERE RPRTOTAL > 0
ORDER BY START_DATE
		, WO_No



--SELECT * FROM dbo.[Examinetics$Work Order Header] WHERE No_ = '555622'

--SELECT DATEADD(YEAR, 1, Creation_Date), creation_date, * FROM dbo.[Examinetics$Contact] WHERE No_ = '203493'