/*
SELECT	WOH.WO_No						AS WO_No
		, WOH.CSC						AS CSC
		, WOH.[Region No]				AS Region_No
		, RM.name						AS Region_Name
		, WOH.[Cust No]					AS Customer_No
		, WOH.[Customer Name]			AS Customer_Name
		, WOH.[Service Address]			AS Service_Address
		, WOH.[Service City]			AS Service_City
		, WOH.[Service State]			AS Service_State
		, WOH.[Service Post Code]		AS Service_Postal_Code
		, WOH.[Service Start Date]		AS Service_Start_Date
		, WOH.[Service End Date]		AS Service_End_Date
		, WOH.service_type				AS Service_Type
		, S.WO_Status					AS WO_Status
		, R.Total_Revenue				AS Total_Revenue
		, R.Invoiced_Revenue			AS Invoiced_Revenue
		, R.Clearance_Revenue			AS Clearance_Revenue
		, R.Cancelled_Revenue			AS Cancelled_Revenue
		, SIH.Invoice_No				AS Invoice_No
		, SIH.Invoice_Date				AS Invoice_Date
		, OHS.WOL_OHS_Days				AS OHS_Days
		, OHS.WOL_Unit_Days				AS Unit_Days
FROM dbo.uv_WO_Header WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.WO_No
	LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.[Region No]
	LEFT OUTER JOIN dbo.uv_WO_Revenue R ON R.WO_No = WOH.WO_No
	LEFT OUTER JOIN dbo.uv_WOL_OHS_Unit_Days OHS ON OHS.WO_No = WOH.WO_No
	LEFT OUTER JOIN 
		(
			SELECT	[Work Order No_] AS WO_No
					, MAX(No_)		AS Invoice_No
					, MAX([Posting Date]) AS Invoice_Date
			FROM dbo.[Examinetics$Sales Invoice Header]
			GROUP BY [Work Order No_]
		) SIH ON SIH.WO_No = WOH.WO_No
WHERE WOH.[Service Start Date] > '1/1/2020'
	AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
*/
/*
SELECT RSE.*
FROM dbo.uv_WO_Header WOH
	LEFT OUTER JOIN dbo.uv_WO_RSE RSE ON RSE.WO_No = WOH.WO_No
WHERE WOH.[Service Start Date] > '1/1/2020'
	AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
	AND RSE.WO_No IS NOT NULL
*/
SELECT	DISTINCT WOH.WO_No					AS WO_No
		, WOL.Type							AS WOL_Type
		, WOL.No_							AS WOL_No
		, WOL.Description					AS WOL_Description
		, CONVERT(INT, WOL.[No_ Scheduled]) AS No_Scheduled
		, CONVERT(INT, WOL.[No_ Serviced])	AS No_Serviced
		, CONVERT(INT, WOL.invoice_ready)	AS No_Invoice_Ready
		, CONVERT(INT, WOL.[No_ Completed])	AS No_Completed
		, CONVERT(INT, WOL.[No_ Invoiced])	AS No_Invoiced
		, CONVERT(DEC(10,2), WOL.Price)		AS Price
		, CONVERT(DEC(10,2), WOL.Amount)	AS Amount
		, WOL.flowrate						AS FlowRate
		, WOL.division_code					AS Division_Code
		, WOL.department_code				AS Department_Code
		, WOL.gl_account_no					AS GL_Account_No
FROM dbo.uv_WO_Header WOH
	INNER JOIN dbo.uv_WO_Line WOL ON WOL.[Work Order No_] = WOH.WO_No
WHERE WOH.[Service Start Date] > '1/1/2020'
	AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
