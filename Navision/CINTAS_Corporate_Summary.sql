DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME
DECLARE @PARM_CTAS_REP	VARCHAR(20)

SET @PARM_START	= '1/1/2026' 
SET @PARM_STOP	= '12/31/2026'
SET @PARM_CTAS_REP	 = 'Zack Jones'

SELECT	YEAR_NUM
		, MON_NUM
		, MTH
		, MTH + ' ' + CONVERT(VARCHAR(4), YEAR_NUM) AS MTH_DISPLAY
		, Set_Code
		, Cust_Sort
		, Cust_Child
		, WOH_Customer_No
		, WOH_Customer_Name
      		  , WOC_Customer_No AS Customer_No	
		, Cust_Child + WOC_Customer_Name AS Customer_Name
		, WOC_Address AS Customer_Address
		, WOC_City		AS City	
		, WOC_ST		AS ST
		, Region_Name
		, Service_Start_Date
		, Service_End_Date
		, PREV_Service_End_Date
		, WO_Status
		, Service_Type
		, Service_Date
		, RPR_revenue 
     		, [Days]
		, WO_No
		, WO_Owner
		, WO_Owner_Email
		, New_Customer
		, Site_Contact
		, Site_Contact_Email
		, BILL_Contact + CHAR(10) + BILL_Address AS BILL_Contact
		, SalesPerson
		, CTAS_Loc
		, CTAS_Rep
		, CTAS_Position
		, CTAS_Email
		, Inactive
		, Reason_Code
		, Sales_Date
		, Charge_Type
		, Panels
		, Invoice_Date
		, CASE WHEN Cust_Child <> '*' THEN COALESCE(UNIT_No, '') ELSE '' END AS UNIT_No
		, CASE	WHEN Service_Type IN ('AUDIO', 'AUDIO NT', 'SSO') THEN 'Onsite Services' 
					+ CASE	WHEN CHARINDEX('Audio', Panels) > 0 THEN ' (Audio)'
							WHEN CHARINDEX('QNFT', Panels) > 0 OR CHARINDEX('QLFT', Panels) > 0 THEN ' (RespFit)'
							WHEN CHARINDEX('Audio', Panels) > 0 AND (CHARINDEX('QNFT', Panels) > 0 OR CHARINDEX('QLFT', Panels) > 0) THEN ' (Audio/RespFit)'
							ELSE '' END
				WHEN Service_Type = 'PROSVCS' THEN 'Clearances'
				WHEN Service_Type = 'ON DEMAND' THEN
					CASE WHEN CHARINDEX('3RD PARTY LOC KIT', Panels) > 0 OR CHARINDEX('3RD PARTY SALUX TEST', Panels) > 0 THEN 'SaluxPlus' ELSE 'Salux OnDemand' END
				ELSE Service_Type END AS Service_Performed
		, CASE	WO_Status
			WHEN 'Not Scheduled' 	THEN 1 
			WHEN 'Scheduled'		THEN 2 
			WHEN 'Test/Bill'		THEN 3
			WHEN 'Cancelled'		THEN 4 
			WHEN 'Lost'		THEN 5 END AS WO_Status_Sort
 
	--=============================================================================================================================================		
		, CASE	WHEN (DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) < 0			AND WO_Status = 'Not Scheduled') 
						OR (DATEDIFF(DAY, PREV_Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) > 365 AND WO_Status = 'Not Scheduled') THEN 'Past Due'
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 0 AND 44	AND WO_Status = 'Not Scheduled' THEN '0-44 Days'
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 45 AND 89	AND WO_Status = 'Not Scheduled' THEN '45-89 Days'
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 90 AND 119	AND WO_Status = 'Not Scheduled' THEN '90-119 Days'
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) > 120		AND WO_Status = 'Not Scheduled' THEN '> 120 Days'
				WHEN CHARINDEX('RespCLR', Panels) > 0								AND WO_Status = 'Not Scheduled' THEN 'ORMC/RMC'
				ELSE WO_Status END AS [Status]
 
		, CASE	WHEN (DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) < 0			AND WO_Status = 'Not Scheduled') 
						OR (DATEDIFF(DAY, PREV_Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) > 365 AND WO_Status = 'Not Scheduled') THEN 1	-- < 0 days
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 0 AND 44	AND WO_Status = 'Not Scheduled' THEN 2	-- 0-44 days 
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 45 AND 89	AND WO_Status = 'Not Scheduled' THEN 3	-- 45-89 days
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 90 AND 119	AND WO_Status = 'Not Scheduled' THEN 4	-- 90-119 days
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) > 120		AND WO_Status = 'Not Scheduled' THEN 5  	-- > 120 days
				WHEN CHARINDEX('RespCLR', Panels) > 0								AND WO_Status = 'Not Scheduled' THEN 6	-- ORMC/RMC
				WHEN WO_Status = 'Scheduled'	THEN 7
				WHEN WO_Status = 'Serviced'		THEN 8
				ELSE 9 END AS Status_Sort
 
		, CASE	WHEN (DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) < 0			AND WO_Status = 'Not Scheduled')
						OR (DATEDIFF(DAY, PREV_Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) > 365 AND WO_Status = 'Not Scheduled') THEN '#000000'	--Past Due <0 days Black Text
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 0 AND 44	AND WO_Status = 'Not Scheduled' THEN '#FF0000'	-- 0-44 days = Red Text
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 45 AND 89	AND WO_Status = 'Not Scheduled' THEN '#800080'	-- 45-89 days = Purple Text
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) BETWEEN 90 AND 119	AND WO_Status = 'Not Scheduled' THEN '#0000FF'	-- 90-119 days = Blue Text
				WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) > 120		AND WO_Status = 'Not Scheduled' THEN '#000000'	-- > 120 days = Black Text
				WHEN CHARINDEX('RespCLR', Panels) > 0								AND WO_Status = 'Not Scheduled' THEN '#FFA500'	-- ORMC/RMC
				WHEN WO_Status = 'Scheduled'	THEN '#0000FF'	-- Scheduled = Blue text
				WHEN WO_Status = 'Serviced'		THEN '#008000'	-- Serviced = Green text
				END AS Font_Color
		, CASE	WHEN (DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE())), Service_End_Date) < 0			AND WO_Status = 'Not Scheduled')
						OR (DATEDIFF(DAY, PREV_Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) > 365 AND WO_Status = 'Not Scheduled') THEN '#FAA0A0' --Past Due <0 days Pastel Red fill
				WHEN WO_Status = 'Scheduled'	THEN '#87CEEB'	-- Scheduled = Sky Blue fill
				WHEN WO_Status = 'Serviced'		THEN '#9FE2BF'	-- Serviced = Seaform Green fill
				END AS Background_Color
FROM
(
	SELECT	DISTINCT YEAR(S.Service_Date) AS YEAR_NUM
			, DATEPART(MONTH, S.Service_Date) AS MON_NUM
			, DATENAME(MONTH, S.Service_Date) AS MTH
			, CO.set_code								AS Set_Code
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN 1 ELSE 2 END AS Cust_Sort
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN '' ELSE '*' END AS Cust_Child
			, WOH.[Customer No_]					AS WOH_Customer_No
			, WOH.[Customer Name]					AS WOH_Customer_Name
			, WOC.[Customer No_]					AS WOC_Customer_No
			, WOC.[Customer Name]					AS WOC_Customer_Name
			, CO.Address							AS WOC_Address
			, CO.City								AS WOC_City
			, CO.County								AS WOC_ST
			, RM.name								AS Region_Name
			, S.Service_Start_Date						AS Service_Start_Date
			, S.Service_End_Date						AS Service_End_Date
			, CASE	WHEN S.WO_Status = 'CANCELLED'			THEN 'Cancelled'
					WHEN S.WO_Status = 'LOST'			THEN 'Lost'
					WHEN S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') OR (WOH.service_type = 'ON DEMAND' AND S.WO_Status = 'SCHEDULED')	THEN 'Not Scheduled' 
					WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN 'Scheduled'
					WHEN S.WO_Status = 'SERVICED'		THEN 'Serviced'
					WHEN S.WO_Status = 'CLOSED'			THEN 'Test/Bill'
					END					AS WO_Status
			, WOH.service_type						AS Service_Type
			, WOH.[Service Start Date]					AS Service_Date
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN CONVERT(DEC(12,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) END AS RPR_revenue 
     		, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN CASE WHEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) > 0 THEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) ELSE 0 END END AS 'Days'
			, WOH.No_									AS WO_No
			, CSC.WO_Owner								AS WO_Owner
			, CSC.Email									AS WO_Owner_Email
			, WOH.[New Customer]						AS New_Customer
			, CON.Name + ' '  + CON.[Phone No_]			AS Site_Contact
			, CON.[E-Mail]								AS Site_Contact_Email
			, BILLCON.Name		AS BILL_Contact
			, CASE WHEN NULLIF(BILLCON.County, '') IS NULL AND NULLIF(BILLCON.[Post Code], '') IS NULL 
					THEN BILL.Address + CASE WHEN NULLIF(BILL.[Address 2], '') IS NOT NULL THEN BILL.[Address 2] ELSE '' END + COALESCE(NULLIF(BILL.City, ''), '') + COALESCE(', ' + NULLIF(BILL.County, ''), '') + COALESCE(' ' + NULLIF(BILL.[Post Code], ''), '')
					ELSE BILLCON.Address + CASE WHEN NULLIF(BILLCON.[Address 2], '') IS NOT NULL THEN BILLCON.[Address 2] ELSE '' END + COALESCE(NULLIF(BILLCON.City, ''), '') + COALESCE(', ' + NULLIF(BILLCON.County, ''), '') + COALESCE(' ' + NULLIF(BILLCON.[Post Code], ''), '') END  AS BILL_Address
			, CO.[Salesperson Code]						AS SalesPerson
			, CO.CTAS_Loc								AS CTAS_Loc
			, CO.CTAS_Rep								AS CTAS_Rep
			, CO.CTAS_Position							AS CTAS_Position
			, CO.CTAS_Email								AS CTAS_Email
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
			, COALESCE((SELECT CASE WHEN SP.WO_No IS NULL THEN NULL ELSE [Service Start Date] END FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type COLLATE Latin1_General_100_CI_AS)
						, (	SELECT	TOP 1 S1.Service_Date
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.Lost = 0
								AND A.Cancelled = 0
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
							ORDER BY A.[Service Start Date] DESC)) AS PREV_Service_End_Date
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND (WOL.Type IN ('PANEL', 'CHARGE')
														OR WOL.Type IN ('TEST') AND WOL.No_ NOT IN ('5031', '5034', '5030'))
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.[No_]
		INNER JOIN dbo.Examinetics$Contact CO ON CO.[No_] = WOC.[Customer No_]
		INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no		
		INNER JOIN
			(
				SELECT	U.[User ID] AS CSC
						, E.[First Name] + ' ' + E.[Last Name] AS WO_Owner
						, E.[Company E-Mail] AS Email
				FROM dbo.[Examinetics$User Setup] U
					LEFT OUTER JOIN dbo.Examinetics$Employee E ON E.No_ = U.employee_no
			) CSC ON CSC.CSC = WOH.[Account Administrator]
		INNER JOIN dbo.Examinetics$Customer CUST
			LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
				ON CUST.[No_] = WOC.[Customer No_]
		INNER JOIN dbo.Examinetics$Customer BILL
		LEFT OUTER JOIN dbo.Examinetics$Contact BILLCON  ON BILLCON.No_ = BILL.[Billing Contact No_]
				ON BILL.[No_] = WOC.[Customer No_]
		LEFT OUTER JOIN
			(
				SELECT	No_ AS WO_No
						, service_type
				FROM dbo.[Examinetics$Work Order Header]
				WHERE Lost = 0
					AND Cancelled = 0
			) SP ON SP.WO_No = WOH.[Prior Work Order No_]
				AND SP.service_type	 = WOH.service_type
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
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.[Source] = 'CINTAS'
		AND (CO.CTAS_Rep IN (@PARM_CTAS_REP) OR CO.CTAS_Rep = '')
		--AND WOH.service_type IN (@PARM_SERVICE)
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
) X
ORDER BY New_Customer desc
		, YEAR_NUM
		, MON_NUM
		, Service_Date
		, WO_No
		, Cust_Sort