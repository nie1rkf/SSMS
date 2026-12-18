
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE	@PARM_Source		VARCHAR(20)
DECLARE @PARM_service_type	VARCHAR(20)
DECLARE @PARM_Report_Use	VARCHAR(20)

SET @PARM_START			= '1/1/2026'
SET @PARM_STOP			= '1/31/2026'
SET @PARM_Source		= 'THOMPSON SAFETY'
SET @PARM_service_type	= 'AUDIO'
SET @PARM_Report_Use	= 'CUSTOMER'


SELECT	YEAR_NUM
		, MON_NUM
		, MTH
		, MTH + ' ' + CONVERT(VARCHAR(4), YEAR_NUM) AS MTH_DISPLAY
		, Set_Code
		, Cust_Sort
		, Cust_Child
		, WOH_Customer_No
		, WOH_Customer_Name
        		, WOC_Customer_No		AS Customer_No	
		, Cust_Child + WOC_Customer_Name		AS Customer_Name
		, City
		, ST
		, Service_Start_Date
		, Service_End_Date
		, PREV_Service_End_Date
		, WO_Status
		, Service_Type
		, Service_Date
		, RPR_revenue 
     		, [Days]
		, WO_No
		, CSC
		, New_Customer
		, Site_Contact
		, BILL_Contact + CHAR(10) + BILL_Address AS BILL_Contact
		, SalesPerson
		, CTAS_Loc
		, CTAS_Rep
		, CTAS_Position
		, Inactive
		, Reason_Code
		, Sales_Date
		, Charge_Type
		, Panels
		, Invoice_Date
		, CASE WHEN Cust_Child <> '*' THEN COALESCE(UNIT_No, '') ELSE '' END AS UNIT_No
		, CASE	WO_Status
				WHEN 'Not Scheduled' 		THEN 1 
				WHEN 'Scheduled'			THEN 2 
				WHEN 'Testing Completed'	THEN 3
				WHEN 'Cancelled'			THEN 4 
				WHEN 'Lost'					THEN 5 END AS WO_Status_Sort
		, CASE	WHEN CHARINDEX('RespCLR', Panels) > 0 AND WO_Status = 'Not Scheduled' THEN 'ORMC/RMC'
				WHEN Sales_Date BETWEEN DATEADD(DAY, -30, GETDATE()) AND @PARM_STOP AND New_Customer = 'NEW' AND WO_Status = 'Not Scheduled' THEN 'Working'
				WHEN Service_End_Date < GETDATE()  AND WO_Status = 'Not Scheduled' THEN 'Past Due'
				WHEN MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))  AND WO_Status = 'Not Scheduled' THEN '30 Days'
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN '60 Days'
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN '90 Days'
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN '120 Days'
				WHEN WO_Status = 'Scheduled' THEN 'Test/Bill'
				END AS [Status]
		, CASE	WHEN CHARINDEX('RespCLR', Panels) > 0 AND WO_Status = 'Not Scheduled'							THEN 6
				WHEN Sales_Date BETWEEN DATEADD(DAY, -30, GETDATE()) AND @PARM_STOP AND New_Customer = 'NEW' AND WO_Status = 'Not Scheduled'	THEN 5
				WHEN Service_End_Date < GETDATE()  AND WO_Status = 'Not Scheduled' 	THEN 1
				WHEN MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)) AND WO_Status = 'Not Scheduled'				THEN 2
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN 3
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN 4
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN 5
				WHEN WO_Status = 'Scheduled' THEN 7
				ELSE 9 END AS Status_Sort
		, CASE	WHEN CHARINDEX('RespCLR', Panels) > 0 AND WO_Status = 'Not Scheduled' THEN 'Blue'
				WHEN Sales_Date BETWEEN DATEADD(DAY, -30, GETDATE()) AND @PARM_STOP AND New_Customer = 'NEW' AND WO_Status = 'Not Scheduled' THEN 'Green'
--				WHEN MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)) AND WO_Status = 'Not Scheduled' THEN 'Red'
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN 'Red'
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN 'Red'
				WHEN YEAR(Service_End_Date) = YEAR(DATEADD(MONTH, 3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND MONTH(Service_End_Date) = MONTH(DATEADD(MONTH, 3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AND WO_Status = 'Not Scheduled' THEN 'Red'
				WHEN WO_Status = 'Scheduled' THEN 'Purple'
				END AS Font_Color
FROM
(
	SELECT	DISTINCT CASE WHEN @PARM_Report_Use = 'CUSTOMER' 
						THEN YEAR(S.Service_Date) 
						ELSE MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) END AS YEAR_NUM
			, CASE	WHEN @PARM_Report_Use = 'CUSTOMER' 
					THEN DATEPART(MONTH, S.Service_Date) 
					ELSE MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) END AS MON_NUM
			, CASE	WHEN @PARM_Report_Use	= 'CUSTOMER' 
					THEN DATENAME(MONTH, S.Service_Date) COLLATE SQL_Latin1_General_CP1_CI_AS
					ELSE MIS_Reports.dbo.uf_NAV_AccountingPeriod(S.Service_Date) END AS MTH
			, CO.set_code								AS Set_Code
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN 1 ELSE 2 END AS Cust_Sort
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN '' ELSE '*' END AS Cust_Child
			, WOH.[Customer No_]						AS WOH_Customer_No
			, WOH.[Customer Name]						AS WOH_Customer_Name
			, WOC.[Customer No_]						AS WOC_Customer_No
			, WOC.[Customer Name]						AS WOC_Customer_Name
			, CO.City									AS City
			, CO.County									AS ST
			, S.Service_Start_Date						AS Service_Start_Date
			, S.Service_End_Date						AS Service_End_Date
			, CASE	WHEN S.WO_Status = 'CANCELLED'				THEN 'Cancelled'
					WHEN S.WO_Status = 'LOST'					THEN 'Lost'
					WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN 'Scheduled'
					WHEN S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')	THEN 'Not Scheduled' 
					WHEN S.WO_Status IN ('CLOSED', 'SERVICED')	THEN 'Testing Completed'
					END									AS WO_Status
			, WOH.service_type							AS Service_Type
			, S.Service_Date							AS Service_Date
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN CONVERT(DEC(12,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) END AS RPR_revenue 
		--, CASE WHEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) > 0 THEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) ELSE 0 END AS 'Days'  -- Replace with function below to allow Technician Fees to be included
     		, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN CASE WHEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) > 0 THEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) ELSE 0 END END AS 'Days'
			, WOH.No_									AS WO_No
			, WOH.[Account Administrator]				AS CSC
			, WOH.[New Customer]						AS New_Customer
			, CON.Name + ' '  + CON.[Phone No_]		AS Site_Contact
			, BILLCON.Name		AS BILL_Contact
			, CASE WHEN NULLIF(BILLCON.County, '') IS NULL AND NULLIF(BILLCON.[Post Code], '') IS NULL 
					THEN BILL.Address + CASE WHEN NULLIF(BILL.[Address 2], '') IS NOT NULL THEN BILL.[Address 2] ELSE '' END + COALESCE(NULLIF(BILL.City, ''), '') + COALESCE(', ' + NULLIF(BILL.County, ''), '') + COALESCE(' ' + NULLIF(BILL.[Post Code], ''), '')
					ELSE BILLCON.Address + CASE WHEN NULLIF(BILLCON.[Address 2], '') IS NOT NULL THEN BILLCON.[Address 2] ELSE '' END + COALESCE(NULLIF(BILLCON.City, ''), '') + COALESCE(', ' + NULLIF(BILLCON.County, ''), '') + COALESCE(' ' + NULLIF(BILLCON.[Post Code], ''), '') END  AS BILL_Address
			, CO.[Salesperson Code]						AS SalesPerson
			, CO.CTAS_Loc								AS CTAS_Loc
			--, CO.CTAS_Rep								AS CTAS_Rep
			, CASE WHEN PATINDEX('%[0-9]%', CO.CTAS_Rep) > 0 AND LEN(LEFT(CO.CTAS_Rep, PATINDEX('%[0-9]%', CO.CTAS_Rep))) > 2
				THEN LEFT(CO.CTAS_Rep, PATINDEX('%[0-9]%', CO.CTAS_Rep) - 2) + CHAR(10) + RIGHT(CO.CTAS_Rep, LEN(CO.CTAS_Rep) - PATINDEX('%[0-9]%', CO.CTAS_Rep) + 1)
				ELSE CO.CTAS_Rep END AS CTAS_Rep
			, CO.CTAS_Position							AS CTAS_Position
			, CO.Inactive								AS Inactive
			, WOH.[Reason Code]							AS Reason_Code
			, CO.creation_date							AS Sales_Date
			, STUFF((SELECT DISTINCT ',' +  WOL.Type
					FROM dbo.[Examinetics$Work Order Line] WOL
					WHERE WOL.[Work Order No_] = WOH.No_
					FOR XML PATH('')),1,1,'')			AS Charge_Type
			, STUFF((SELECT DISTINCT ',' +  WOL.Description
					FROM dbo.[Examinetics$Work Order Line] WOL
					WHERE WOL.[Work Order No_] = WOH.No_
						AND WOL.Type IN ('PANEL', 'CHARGE', 'TEST')
						AND WOL.No_ NOT LIKE '%OHS%'
						AND WOL.No_ <> ''
					FOR XML PATH('')),1,1,'')			AS Panels
			, INV.Invoice_Date							AS Invoice_Date
			, STUFF((SELECT DISTINCT CHAR(10) +  REPLACE(No_, 'UN', '')
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE [Work Order No_] = WOH.No_
						AND Type = 2
						AND No_ <> ''
					FOR XML PATH('')),1,1,'') AS UNIT_No
			, (SELECT [Service End Date] FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_]) AS PREV_Service_End_Date
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND (WOL.Type IN ('PANEL', 'CHARGE')
														OR WOL.Type IN ('TEST') AND WOL.No_ NOT IN ('5031', '5034', '5030'))
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.[No_]
		INNER JOIN dbo.Examinetics$Contact CO ON CO.[No_] = WOC.[Customer No_]
		INNER JOIN dbo.Examinetics$Customer CUST
			LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
				ON CUST.[No_] = WOC.[Customer No_]
		INNER JOIN dbo.Examinetics$Customer BILL
			LEFT OUTER JOIN dbo.Examinetics$Contact BILLCON  ON BILLCON.No_ = BILL.[Billing Contact No_]
				ON BILL.[No_] = WOC.[Customer No_]
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, MIN([Posting Date]) AS Invoice_Date
				FROM dbo.[Examinetics$Sales Invoice Header]
				GROUP BY [Work Order No_] 
			) INV ON INV.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT DISTINCT [Work Order No_] AS WO_No
						,  No_ AS UNIT_No
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 2
					AND No_ <> ''
			) RSE ON RSE.WO_No = WOH.No_
	--WHERE ((@PARM_Report_Use = 'CUSTOMER' 
	--		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP)
	--	OR (@PARM_Report_Use = 'SALES' 
	--		AND INV.Invoice_Date BETWEEN @PARM_START AND @PARM_STOP))
	--	AND WOH.[Source] IN (@PARM_Source)
	--	AND WOH.service_type IN (@PARM_Service_Type)
	--	--AND WOH.[Reason Code] <> 'VARIANCE'
		WHERE WOH.No_ = '737920'
) X
ORDER BY New_Customer desc
		, YEAR_NUM
		, MON_NUM
		, CASE WHEN @PARM_Report_Use	= 'CUSTOMER'  THEN Service_Date ELSE Invoice_Date END
		, WO_No
		, Cust_Sort