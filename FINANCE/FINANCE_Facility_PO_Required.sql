
DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_START = '1/1/2023'
SET @PARM_STOP = '12/31/2023'


--M Laird 10/10/2011 Created report for Finance that pulls Work order,Service Type, Status, AA, Customer No, Customer Name, Start Date, End Date, Company,
-- Site Contact and email
-- RKF 12/26/2012 - Added criteria to not include the Source of CINTAS
-- RKF 6/13/2014  - Eliminated duplicate entries by using the MAX contract date that has not expired 

SELECT	WO_No
		, Service_Type
		, WO_status
		, CSC
		, Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, New_Customer
		, Region_Name
		, Service_Start_Date
		, Contract_No
		, Start_Date
		, Payment_Method_Code
		--, Facility_PO
		, Global_PO_No
		, Customer_PO
		, Cost_Center
		, Site_Contact_No
		, Search_Email
		, WO_Source
		, Portal_Billing
FROM
(
	SELECT	WOH.[No_]					AS WO_No
			, WOH.[service_type]		AS Service_Type
			, WOH.[Account Administrator]		AS CSC
			, CON.[Company No_]			AS Company_No
			, CON.[Company Name]		AS Company_Name
			, WOH.[customer No_]		AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[New Customer]		AS New_Customer
			, RM.name					AS Region_Name
			, CONT.Contract_No			AS Contract_No
			, CONT.start_date			AS Start_Date
			, CTM.[Payment Method Code]	AS Payment_Method_Code
			, CONT.Facility_PO			AS Facility_PO
			, CONT.Global_PO_No			AS Global_PO_No
			, CTM.cost_center			AS Cost_Center
			, WOC.[Customer_PO]			AS Customer_PO
			, CTM.[site contact no_]	AS Site_Contact_No
			, CON2.[search e-mail]		AS Search_Email
			, WOH.[Source]				AS WO_Source
			, S.WO_Status				AS WO_Status
			, CASE WHEN COMP.Portal_Billing = 0 THEN 'No' ELSE 'Yes' END	AS Portal_Billing
	FROM dbo.[Examinetics$Work Order Header] WOH
		LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.[No_]
							AND WOC.[Customer No_] = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Contact] CON 
				INNER JOIN dbo.[Examinetics$Contact] COMP ON COMP.[No_] = CON.[Company No_]
			ON CON.[No_] = WOH.[customer No_]
		INNER JOIN dbo.[Examinetics$Customer] CTM ON CTM.[No_] = CON.[No_]
		INNER JOIN dbo.[Examinetics$Contact] CON2 ON CON2.[No_] = CTM.[Site Contact No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
				INNER JOIN dbo.Examinetics$Contract CONT ON CONT.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date  BETWEEN @PARM_START AND @PARM_STOP 
		AND WOH.[service_type] IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL', 'CLOSED')
		AND WOH.[Source] NOT IN ('CINTAS')
		AND CONT.Facility_PO = 1
		AND CON.[Company No_] <> '100001'
) T
ORDER BY Service_Start_Date
		, Customer_Name

/*
--===================================================================================================================
-- Subscription to send out emails to customers to request PO's
--===================================================================================================================
DECLARE @VAR_CurrentDateTime	DATETIME
DECLARE @PARM_START				DATETIME
DECLARE @PARM_STOP				DATETIME

SET @VAR_CurrentDateTime = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @VAR_CurrentDateTime = '4/1/2022'

SET @PARM_START = @VAR_CurrentDateTime
SET @PARM_STOP = EOMONTH(@VAR_CurrentDateTime)

SELECT	WOH.[No_]						AS WO_No
		, WOH.[service_type]			AS Service_Type
		, CON.[Company No_]				AS Company_No
		, CON.[Company Name]			AS Company_Name
		, WOH.[customer No_]			AS Customer_No
		, WOH.[Customer Name]			AS Customer_Name
		, WOH.[Service Start Date]		AS Service_Start_Date
		, CON2.[search e-mail]			AS Search_Email
		, CTR.Contract_No				AS Contract_No
		, 2								AS Contract_View -- Performa Only
		, 'false'						AS Include_LetterHead
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.[No_]
	INNER JOIN dbo.[Examinetics$Contact] CON ON CON.[No_] = WOH.[customer No_]
	INNER JOIN dbo.[Examinetics$Customer] CUST 
			INNER JOIN dbo.[Examinetics$Contact] CON2 ON CON2.[No_] = CUST.[Site Contact No_]
		ON CUST.[No_] = CON.[No_]
	INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	INNER JOIN
		(
			SELECT	customer_no			AS Customer_No
					, global_po_no		AS Global_PO_No
					, MAX(start_date)	AS Start_Date
			FROM dbo.[Examinetics$Contract]
			WHERE end_date >=  DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()) + 1, -1)
				AND [facility_po] = 1
			GROUP BY customer_no
					, Global_PO_No
		) EC ON EC.[customer_no] = CON.[Company No_]
WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP 
	AND WOH.[service_type] IN ('AUDIO', 'MMP', 'XRAY')
	AND WOH.[status] NOT IN ('CANCELLED', 'LOST', 'OPEN')
	AND WOH.[Source] NOT IN ('CINTAS')
	AND NULLIF(WOC.[Customer_PO], '') IS NULL
	AND NULLIF(EC.Global_PO_No, '')	  IS NULL
	AND NULLIF(CUST.cost_center, '')  IS NULL
*/