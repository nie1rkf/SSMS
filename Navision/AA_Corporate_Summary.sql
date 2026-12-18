
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(8000)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SERVICE		VARCHAR(20)
DECLARE @PARM_ALL_WOC		VARCHAR(20)

SET @PARM_CLIENTID		= '113020'
SET @PARM_FACILITYID	= '302964'
SET @PARM_START			= '1/1/2026'
SET @PARM_STOP			= '12/31/2026'
SET @PARM_SERVICE		= 'ON DEMAND'
SET @PARM_ALL_WOC		= 'ALL' 

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	MON						VARCHAR(20)
	, Set_Code				VARCHAR(30)
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, Cust_Sort				INT
	, Cust_No				VARCHAR(20)
	, Cust_Child			varchar(5)
	, Customer				VARCHAR(50)
	, City					VARCHAR(30)
	, State					VARCHAR(10)
	, Region_Type			VARCHAR(30)
	, WO_No					VARCHAR(20)
	, CSC					VARCHAR(65)
	, WOH_Prev				VARCHAR(20)
	, Service_Date			DATETIME
	, Service_Start			DATETIME
	, Service_End			DATETIME
	, Previous_Service_Date	DATETIME
	, Date_Shipped			DATETIME
	, WO_Status				VARCHAR(20)
	, NEW_WO_Status			VARCHAR(100)
	, Service_Type			VARCHAR(20)
	, No_Scheduled			INT
	, Description			VARCHAR(200)
	, Total_Days			DEC(10,1)
	, OHS_Days				DEC(10,1)
	, OHS_HDays				DEC(10,1)
	, SiteContact			VARCHAR(30)
	, AC_SiteContact		VARCHAR(30)
	, ReportContact			VARCHAR(30)
	, Regulatory_Agency		VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_WO_CAN') IS NOT NULL
	DROP TABLE #TBL_WO_CAN

CREATE TABLE #TBL_WO_CAN
(
	WOH_Can_WO_No		VARCHAR(20)
	, WOH_NEXT_WO_No	VARCHAR(20)
	, NEXT_Service_Date	DATETIME
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT DATENAME(MONTH, S.Service_Date) AS MON
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN WOC_CUST.[Set_Code] ELSE WOH_CUST.[Set_Code] END AS Set_Code
			, C.[Company No_]					AS ORG2_ID
			, C.[Company Name]					AS ORG2_NAME
			, WOH.[Customer No_]				AS ORG9_ID
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN
					CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN 1 ELSE 2 END 
					ELSE 1 END AS Cust_Sort
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN WOC.[Customer No_] ELSE WOH.[Customer No_] END AS Cust_No
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN
					CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN '' ELSE '*' END 
					ELSE '' END AS Cust_Child
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN WOC_CUST.Name	ELSE WOH_CUST.Name 	END AS Customer
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN WOC_CUST.City	ELSE WOH.[Service City]	END AS City
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN WOC_CUST.County	ELSE WOH.[Service State]	END AS State
			, CASE WHEN CHARINDEX('ON DEMAND', RM.name) > 0 THEN 'ON DEMAND' ELSE RM.type END AS Region_Type
			, WOH.No_							AS WO_No
			, WOH.[Account Administrator]		AS CSC
			--, WOH_Prev.PREV_WO_No				AS WOH_Prev
			, (	SELECT	TOP 1 A.No_ 
				FROM dbo.[Examinetics$Work Order Header] A 
					INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
				WHERE S1.WO_Status = 'CLOSED'
					AND A.[Customer No_] = WOH.[Customer No_]
					AND A.[Service Start Date] < WOH.[Service Start Date]
					AND A.variance <> 'MAKEUP'
					AND A.service_type IN ('AUDIO', 'MMP', 'XRAY')
				ORDER BY A.[Service Start Date] DESC) AS WOH_Prev
			, S.Service_Date
			-- Change per Charleee
			--, CASE WHEN WOH.service_type = 'ON DEMAND' THEN SCP.[Start Date] ELSE NULLIF(WOH.[Service Start Date], '17530101') END AS Service_Start
			--, CASE WHEN WOH.service_type = 'ON DEMAND' THEN SCP.[End Date] ELSE NULLIF(WOH.[Service End Date], '17530101') END	AS Service_End
			, NULLIF(WOH.[Service Start Date], '17530101') AS Service_Start
			, NULLIF(WOH.[Service End Date], '17530101') AS Service_End
			--, WOH_Prev.Previous_Service_Date	AS Previous_Service_Date
			, (	SELECT	TOP 1 [Service End Date] 
				FROM dbo.[Examinetics$Work Order Header] A 
					INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
				WHERE S1.WO_Status = 'CLOSED'
					AND A.[Customer No_] = WOH.[Customer No_]
					AND A.[Service Start Date] < WOH.[Service Start Date]
					AND A.variance <> 'MAKEUP'
					AND A.service_type IN ('AUDIO', 'MMP', 'XRAY')
				ORDER BY A.[Service Start Date] DESC) AS Previous_Service_Date
			, WOH.date_shipped AS Date_Shipped
			, S.WO_Status
			, CASE	WHEN WOH.service_type = 'ON DEMAND' THEN
						CASE WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) < S.Service_Start_Date THEN 'SCHEDULED'
							 WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN S.Service_Start_Date AND S.Service_End_Date THEN 'ACTIVE'
							 WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) > S.Service_End_Date THEN 'TESTING COMPLETED' END
					WHEN S.WO_Status IN ('LOST')				THEN COALESCE(NULLIF(WOH.[Reason Code], 0), 'LOST')
					WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
					WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
					WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
																ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS NEW_WO_Status

			, CASE	WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY = 'HEARING' THEN 'AUDIO' -- AUDIO Only
					WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY  = 'RESPFIT' THEN 'RESPFIT' -- RESPFIT Only
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 'MMP'
					ELSE WOH.service_type END AS Service_Type
			, CASE WHEN
				CASE	WHEN WOH.service_type IN ('AUDIO', 'AUDIO NT') AND T1.TEST_CATEGORY = 'HEARING' THEN 'AUDIO' -- AUDIO Only
					WHEN WOH.service_type IN ('AUDIO', 'AUDIO NT') AND T1.TEST_CATEGORY  = 'RESPFIT' THEN 'RESPFIT' -- RESPFIT Only
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 'MMP'
					ELSE WOH.service_type END IN ('AUDIO', 'AUDIO NT') AND CHARINDEX('Audio', WOL.Description) > 0 THEN WOL.[No_ Scheduled] END AS No_Scheduled
			, WOL.Description

			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN
					-- Do not want to duplicate the number of DAYS for the Cust_Child 
					CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN COALESCE(OHS.OHS_Days, 0) + COALESCE(OHS.OHS_HDays, 0) ELSE 0 END
					ELSE COALESCE(OHS.OHS_Days, 0) + COALESCE(OHS.OHS_HDays, 0) END AS Total_OHS_Days
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN
					-- Do not want to duplicate the number of DAYS for the Cust_Child 
					CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN COALESCE(OHS.OHS_Days, 0) ELSE 0 END
					ELSE COALESCE(OHS.OHS_Days, 0) END AS OHS_Days
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN
					-- Do not want to duplicate the number of DAYS for the Cust_Child 
					CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN COALESCE(OHS.OHS_HDays, 0) ELSE 0 END
					ELSE COALESCE(OHS.OHS_HDays, 0) END AS OHS_HDays

			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN CON.[Name]	ELSE WOH_CON.[Name]		END AS SiteContact
			, AC.AC_Contact_Name AS AC_SiteContact
			, CASE	WHEN @PARM_ALL_WOC = 'ALL' THEN REPT.[Name] ELSE WOH_REPT.[Name]	END AS ReportContact
			, COALESCE(REG.regulatory_agency, 'OSHA') AS Regulatory_Agency
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]

		INNER JOIN dbo.[Examinetics$Customer] WOH_CUST 
				INNER JOIN dbo.Examinetics$Contact REG ON REG.No_ = WOH_CUST.No_
				LEFT OUTER JOIN dbo.Examinetics$Contact WOH_CON ON WOH_CON.No_ = WOH_CUST.[Site Contact No_]
				LEFT OUTER JOIN dbo.Examinetics$Contact WOH_REPT ON WOH_REPT.No_ = WOH_CUST.[Report-To Contact No_]
			ON WOH_CUST.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type IN ('PANEL', 'TEST') AND WOH.service_type <> 'ON DEMAND')
														OR  (WOL.Type = 'CHARGE' AND WOH.service_type =	 'ON DEMAND'))
		LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		LEFT OUTER JOIN dbo.Examinetics$EXM_SaluxCustomerProgram SCP ON SCP.[Work Order No_] = WOH.No_
		-- Add Test Categories
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
					, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM dbo.[Examinetics$Work Order Line] W
						INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.Type IN ('PANEL')
						AND T.dp_table <> ''

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM dbo.[Examinetics$Work Order Line] W
						INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.Type IN ('TEST')
						AND T.dp_table <> ''

					UNION ALL
					SELECT	DISTINCT W.[Work Order No_] AS WO_No
							, 'HEARING' AS TEST_CATEGORY
					FROM dbo.[Examinetics$Work Order Line] W
					WHERE W.Type IN ('CHARGE')
						AND CHARINDEX('SALUX', W.No_) > 0
				) A
			) T1 ON T1.WO_No = WOH.No_

		-- Add all Customers in the WO
		-- Add Primary SITE and REPORT-TO Contacts
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC 
				INNER JOIN dbo.[Examinetics$Customer] WOC_CUST 
					LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = WOC_CUST.[Site Contact No_]
					LEFT OUTER JOIN dbo.Examinetics$Contact REPT ON REPT.No_ = WOC_CUST.[Report-To Contact No_]
				ON WOC_CUST.No_ = WOC.[Customer No_]
			ON WOC.[Work Order No_] = WOH.No_

		-- Add Alternate SITE Contact for each Work Order Customer
		LEFT OUTER JOIN 
			(
				SELECT	AC1.WO_No
						, AC1.AC_Customer_No
						, AC1.AC_Contact_No
						, AC_CON.Name AS AC_Contact_Name
				FROM dbo.[Examinetics$Contact] AC_CON  
						INNER JOIN
							(
								SELECT	AC_WOC.[Work Order No_] AS WO_No
										, AC_WOC.[Customer No_] AS AC_Customer_No
										, A.contact_no AS AC_Contact_No
								FROM dbo.[Examinetics$Work Order Customers] AC_WOC
									INNER JOIN dbo.[Examinetics$Additional Contacts] A 
										INNER JOIN
											(
												SELECT	A.customer_no 
														, MAX(CONVERT(BIGINT, A.timestamp)) AS TS
												FROM dbo.[Examinetics$Additional Contacts] A
													INNER JOIN dbo.Examinetics$Customer C ON C.No_ = A.customer_no
																AND C.[Site Contact No_] <> A.contact_no			
												WHERE A.type = 'SITE'
												GROUP BY A.customer_no 
											) B ON B.customer_no = A.customer_no
												AND B.TS = CONVERT(BIGINT, A.timestamp)
										ON A.customer_no = AC_WOC.[Customer No_]
							) AC1 ON AC1.AC_Contact_No = AC_CON.No_
				WHERE AC_CON.Inactive = 0
			) AC ON AC.WO_No = WOC.[Work Order No_]
			AND ((AC.AC_Customer_No = WOC.[Customer No_] AND @PARM_ALL_WOC = 'ALL')
				OR (AC.AC_Customer_No = WOH.[Customer No_] AND @PARM_ALL_WOC IS NULL))

		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(OHS_Days))		AS OHS_Days
						, CONVERT(DEC(10,1), SUM(OHS_HDays))	AS OHS_HDays
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND (WOL_Item LIKE 'DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS OHS_Days
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Item LIKE 'HDAY-%' 
									THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS OHS_HDays
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, S.WO_Status
								, WOL.Type AS WOL_Type
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_

	WHERE WOH.[Customer No_]  IN (@PARM_FACILITYID)
		--C.[Company No_] = @PARM_CLIENTID
		AND (WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
			OR WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP)
		AND WOH.Service_Type IN (@PARM_SERVICE)
		AND S.WO_Status <> 'LOST'
		--AND WOH.No_ = '689135'

--SELECT * FROM #TBL_FINAL

INSERT INTO #TBL_WO_CAN
	SELECT	DISTINCT T.WO_No AS WOH_Can_WO_No
			, WOH_Can.WO_No AS WOH_NEXT_WO_No
			, WOH_Can.NEXT_Service_Date AS NEXT_Service_Date
	FROM #TBL_FINAL T
		INNER JOIN
			(
				SELECT	No_ AS WO_No
						, [Customer No_] AS Customer_No
						, [Service Start Date] AS NEXT_Service_Date
						, S.WO_Status
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE S.WO_Status NOT IN ('CANCELLED', 'LOST')
					AND WOH.service_type NOT IN ('DATASVCS', 'PROSVCS')
			) WOH_Can ON WOH_Can.Customer_No = T.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE T.WO_Status = 'CANCELLED'
		AND WOH_Can.NEXT_Service_Date BETWEEN DATEADD(DAY, 1, T.Service_Start) AND DATEADD(DAY, 90, T.Service_Start)

 --SELECT * FROM #TBL_WO_CAN

SELECT	DISTINCT 
		-- 103145 = ConAgra; 111225 = SWA
		CASE WHEN X.ORG2_ID = '103145' THEN X.ORG2_NAME ELSE CONVERT(VARCHAR(10), X.Service_Date, 101) END AS SORT1 
		, CASE WHEN X.ORG2_ID IN ('103145', '111225') THEN X.Customer ELSE CONVERT(VARCHAR(10), X.Service_Date, 101) END AS SORT2
		, CASE WHEN X.ORG2_ID = '103145' THEN X.ORG2_ID ELSE X.MON END AS GROUPBY
		, X.MON				
		, X.Set_Code
		, X.ORG2_ID
		, X.ORG2_NAME
		, X.ORG9_ID	
		, X.Cust_Sort		
		, X.Cust_No
		, X.Cust_Child
		, X.Customer		
		, X.City			
		, X.State
		, X.Region_Type
		, X.WOH_Can_WO_No
		, X.WO_No
		, X.CSC
		--, X.WOH_Prev			
		, X.Service_Start	
		, CASE WHEN X.NEW_WO_Status = 'MAKEUP NOT SCHEDULED' THEN NULL ELSE X.Service_End END AS Service_End
		, X.Previous_Service_Date
		, X.WO_Status		
		, X.NEW_WO_Status		
		, LTRIM(RTRIM(X.Service_Type)) AS Service_Type
		, LTRIM(RTRIM(X.Description)) AS Description
		, X.Service_Date	
		, X.Total_Days
		, X.OHS_Days
		, X.OHS_HDays
		, X.No_Serviced
		, X.SiteContact
		, X.AC_SiteContact
		, X.ReportContact
		, X.Regulatory_Agency
FROM
(
	SELECT	DISTINCT T.MON				
			, T.Set_Code
			, T.ORG2_ID
			, T.ORG2_NAME
			, T.ORG9_ID	
			, T.Cust_Sort		
			, T.Cust_No
			, T.Cust_Child
			, T.Customer		
			, T.City			
			, T.State
			, T.Region_Type
			, C.WOH_Can_WO_No
			, T.WO_No
			, T.CSC
			--, T.WOH_Prev			
			, T.Service_Start	
			, T.Service_End	
			, CASE WHEN T.Service_Type = 'ON DEMAND' THEN  NULLIF(T.Date_Shipped, '17530101') ELSE T.Previous_Service_Date END AS Previous_Service_Date
			, T.WO_Status
			, T.NEW_WO_Status		
			, STUFF((SELECT DISTINCT ', ' + Service_Type
					FROM #TBL_FINAL 
					WHERE WO_no = T.WO_no 
					FOR XML PATH('')),1,1,'') AS Service_Type
			, STUFF((SELECT DISTINCT ', ' + Description
					FROM #TBL_FINAL 
					WHERE WO_no = T.WO_no 
					FOR XML PATH('')),1,1,'') AS Description
			, T.Service_Date	
			, T.Total_Days
			, T.OHS_Days
			, T.OHS_HDays
			, S.No_Scheduled AS No_Serviced
			--, CASE WHEN @PARM_IsScheduled = 0 AND ORG2_ID = '100813' THEN  T.ReportContact ELSE T.SiteContact END AS SiteContact
			, T.SiteContact
			, T.AC_SiteContact
			, T.ReportContact
			, T.Regulatory_Agency
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_WO_CAN C ON C.WOH_Can_WO_No = T.WO_No
		LEFT OUTER JOIN
			(
				SELECT	WO_no
						, SUM(COALESCE(No_Scheduled, 0)) AS No_Scheduled
				FROM #TBL_FINAL
				GROUP BY WO_no
			) S ON S.WO_No = T.WO_No
	WHERE C.WOH_Can_WO_No IS NULL
) X
ORDER BY SORT1
		, SORT2
		, X.Service_Start
		, X.WO_no
		, X.Cust_Sort
		, X.Cust_No
/*
--==============================================================================================
-- XM_IsScheduled
--==============================================================================================
SELECT	0 AS VAL, 'No' AS Label
UNION ALL
SELECT	1 AS VAL, 'Yes' AS Label
UNION ALL
SELECT	2 AS VAL, 'Koch PKG' AS Label
UNION ALL
SELECT	3 AS VAL, 'Koch C&C' AS Label
UNION ALL
SELECT	4 AS VAL, 'Koch NACP' AS Label
UNION ALL
SELECT	5 AS VAL, 'Koch BLDG' AS Label
UNION ALL
SELECT	6 AS VAL, 'Koch WFS' AS Label
UNION ALL
SELECT	7 AS VAL, 'Leigh Hansen South' AS Label
UNION ALL
SELECT	8 AS VAL, 'Leigh Hansen North' AS Label
UNION ALL
SELECT	9 AS VAL, 'Ardagh Glass Facilities (247198) only' AS Label
UNION ALL
SELECT	12 AS VAL, 'CEM-Cement Division (211847) only' AS Label
UNION ALL
SELECT	13 AS VAL, 'PIPE-Concrete Pipe Division (211848) only' AS Label
UNION ALL
SELECT	14 AS VAL, 'CEM-State of Florida Locations only' AS Label
UNION ALL
SELECT	15 AS VAL, 'Coca Cola CCNA Locations only' AS Label
UNION ALL
SELECT	16 AS VAL, 'Coca Cola CCR Locations only' AS Label
UNION ALL
SELECT	17 AS VAL, 'Quckrete Rinker Locations only' AS Label
UNION ALL
SELECT	18 AS VAL, 'Arconic Kawneer Division only' AS Label
UNION ALL
SELECT	19 AS VAL, 'CEM- NO State of Florida Locations only' AS Label
UNION ALL
SELECT	21 AS VAL, 'WestRock Consumer Packaging Mills Division (230081) only' AS Label
UNION ALL
SELECT	22 AS VAL, 'WestRock Corrugated Mills Division (230090) only' AS Label
UNION ALL
SELECT	23 AS VAL, 'WestRock Corrugated Packaging Division (230085) only' AS Label
UNION ALL
SELECT	24 AS VAL, 'WestRock Folding Carton Division (230080) only' AS Label
UNION ALL
SELECT	25 AS VAL, 'WestRock Meadwestvaco Division (249501) only' AS Label
UNION ALL
SELECT	26 AS VAL, 'WestRock Merchandising Display Division (230084) only' AS Label
UNION ALL
SELECT	27 AS VAL, 'WestRock Recycling Division (230092) only' AS Label
UNION ALL
SELECT	28 AS VAL, 'WestRock RTS Packaging Division (230083) only' AS Label
UNION ALL
SELECT	29 AS VAL, 'WestRock Specialty Chemicals Division (230086) only' AS Label
UNION ALL
SELECT	30 AS VAL, 'Exxon Mobile XTO Energy  Division (262320) only' AS Label
UNION ALL
SELECT	31 AS VAL, 'Conti Group Wayne Farms Division (103512) only' AS Label
UNION ALL
SELECT	32 AS VAL, 'WestRock Multi Package Solutions Division (261391) only' AS Label
UNION ALL
SELECT	33 AS VAL, 'MidAmerican Energy exluding the Northern Natural Gas Division' AS Label
UNION ALL
SELECT	34 AS VAL, 'MICHIGAN GAS UTILITIES (274107)' AS Label
UNION ALL
SELECT	35 AS VAL, 'MINNESOTA ENERGY RESOURCE CORP (277313)' AS Label
UNION ALL
SELECT	36 AS VAL, 'PGL / NSG DIVISION (273865)' AS Label
UNION ALL
SELECT	37 AS VAL, 'WE ENERGIES (273569)' AS Label
UNION ALL
SELECT	38 AS VAL, 'WEC ELECTRIC OPERATIONS (279083)' AS Label
UNION ALL
SELECT	39 AS VAL, 'WISCONSIN PUBLIC SERVICES (273413)' AS Label
UNION ALL
SELECT	40 AS VAL, 'NORTHERN NATURAL GAS (103471) Division' AS Label
UNION ALL
SELECT	41 AS VAL, 'Mid American Energy Holdings (280750) Division' AS Label
UNION ALL
SELECT	42 AS VAL, 'Walmart Landscape Warehouse (290288) Division' AS Label
UNION ALL
SELECT 	43 AS VAL, 'Air Liquide with the Exception of ADVANCED MATERIALS Division' AS Label
UNION ALL
SELECT 	44 AS VAL, 'Enbridge GTM Division' AS Label
UNION ALL
SELECT 	45 AS VAL, 'Ardaugh Special Request' AS Label
UNION ALL
SELECT 	46 AS VAL, 'Enbridge EGNC and EGUWI Division' AS Label

*/
--==============================================================================================
-- XM_Subscription_Facility
--==============================================================================================
/*
DECLARE @PARM_CLIENTID	VARCHAR(12)
SET @PARM_CLIENTID = '110752'

DECLARE @PARM_IsScheduled	INT
SET @PARM_IsScheduled = 0	-- No
SET @PARM_IsScheduled = 1	-- Yes
SET @PARM_IsScheduled = 2	-- Koch PKG	110432
SET @PARM_IsScheduled = 3	-- Koch C&C 216987
SET @PARM_IsScheduled = 4	-- Koch NACP 211709
SET @PARM_IsScheduled = 5	-- Koch BLDG 102179
SET @PARM_IsScheduled = 6	-- Koch WFS	223007
SET @PARM_IsScheduled = 7	-- Leigh Hansen South only
SET @PARM_IsScheduled = 8	-- Leigh Hansen North only
SET @PARM_IsScheduled = 9	-- Ardagh Glass Facilities (247198) only
SET @PARM_IsScheduled = 12	-- CEM-Cement Division (211847) only
SET @PARM_IsScheduled = 13	-- PIPE-Concrete Pipe Division (211848) only
SET @PARM_IsScheduled = 14	-- CEM-State of Florida Locations only
SET @PARM_IsScheduled = 15	-- Coca Cola CCNA Locations only
SET @PARM_IsScheduled = 16	-- Coca Cola CCR Locations only
SET @PARM_IsScheduled = 17	-- Quckrete Rinker Locations only
SET @PARM_IsScheduled = 18	-- Arconic Kawneer Division only
SET @PARM_IsScheduled = 19 	-- CEM- NO State of Florida Locations only
SET @PARM_IsScheduled = 21	-- WestRock Consumer Packaging Mills Division (230081) only
SET @PARM_IsScheduled = 22	-- WestRock Corrugated Mills Division (230090) only
SET @PARM_IsScheduled = 23	-- WestRock Corrugated Packaging Division (230085) only
SET @PARM_IsScheduled = 24	-- WestRock Folding Carton Division (230080) only
SET @PARM_IsScheduled = 25	-- WestRock Meadwestvaco Division (249501) only
SET @PARM_IsScheduled = 26	-- WestRock Merchandising Display Division (230084) only
SET @PARM_IsScheduled = 27	-- WestRock Recycling Division (230092) only
SET @PARM_IsScheduled = 28	-- WestRock RTS Packaging Division (230083) only
SET @PARM_IsScheduled = 29	-- WestRock Specialty Chemicals Division (230086) only
SET @PARM_IsScheduled = 30	-- Exxon Mobile XTO Energy  Division (262320) only
SET @PARM_IsScheduled = 31	-- Conti Group Wayne Farms Division (103512) only
SET @PARM_IsScheduled = 32	-- WestRock Multi Package Solutions Division (261391) only
SET @PARM_IsScheduled = 33	-- MidAmerican Energy exluding the Northern Natural Gas division
SET @PARM_IsScheduled = 34	-- MICHIGAN GAS UTILITIES (274107)
SET @PARM_IsScheduled = 35	-- MINNESOTA ENERGY RESOURCE CORP (277313)
SET @PARM_IsScheduled = 36	-- PGL / NSG DIVISION (273865)
SET @PARM_IsScheduled = 37	-- WE ENERGIES (273569)
SET @PARM_IsScheduled = 38	-- WEC ELECTRIC OPERATIONS (279083)
SET @PARM_IsScheduled = 39	-- WISCONSIN PUBLIC SERVICES (273413)
SET @PARM_IsScheduled = 40	-- Berkshire Hathaway Energy - Northern Natural Gas division
SET @PARM_IsScheduled = 41	-- Berkshire Hathaway Energy - Mid American Energy Holdings division
SET @PARM_IsScheduled = 41	-- Berkshire Hathaway Energy - Mid American Energy Holdings division
SET @PARM_IsScheduled = 42	-- Walmart Landscape Warehouse Division (290288) Only
SET @PARM_IsScheduled = 43	-- Air Liquide with the Exception of ADVANCED MATERIALS Division
SET @PARM_IsScheduled = 44	-- Enbridge GTM Division
SET @PARM_IsScheduled = 45	-- Ardaugh Special Request
SET @PARM_IsScheduled = 46	-- Enbridge EGNC and EGUWI Division

IF @PARM_IsScheduled = 0  -- No
BEGIN
	SELECT	O9.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM DataPipe_PROD.dbo.EXM_ORGINFO O9
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = O9.ORG_ID
	WHERE O9.PARENT_ORG_ID = @PARM_CLIENTID
		AND O9.INACTIVE = 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 1 AND @PARM_CLIENTID NOT IN ('110582', '111248') -- Yes except for Leigh Hansen North & South and Ardagh Glass
BEGIN
	SELECT	O9.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM DataPipe_PROD.dbo.EXM_ORGINFO O9
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = O9.ORG_ID
	WHERE O9.PARENT_ORG_ID = @PARM_CLIENTID
		AND O9.INACTIVE = 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 2	-- Koch PKG 110432
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('110432') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 3	-- Koch C&C 216987
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('216987') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 4	-- Koch NACP 211709
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('211709') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 5	-- Koch BLDG (102179)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 6	-- Koch WFS (223007)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('223007') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 7 AND @PARM_CLIENTID = '110582' -- Yes for Leigh Hansen South only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('221401') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 8 AND @PARM_CLIENTID = '110582' -- Yes for Leigh Hansen North only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('217199') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 9 AND @PARM_CLIENTID = '111248' -- Yes for Ardagh Glass Facilities (247198) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('247198') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 12	-- CEM-Cement Division only (211847)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('211847') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 13	-- PIPE-Concrete Pipe Division only (211848)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('211848') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 14	-- CEM-State of Florida Locations only
BEGIN
	SELECT EX.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM DataPipe_PROD.dbo.EXM_ORGINFO EX
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = EX.ORG_ID COLLATE Latin1_General_100_CI_AS
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = EX.ORG_ID
	WHERE EX.COMPANY = @PARM_CLIENTID
		AND EX.ORG_ID <> @PARM_CLIENTID
		AND EX.INACTIVE = 0
		AND C.County = 'FL'
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 15	--Coca Cola CCNA Locations only (110007)
BEGIN
	SELECT ORG_ID FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('110007')
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('103512') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 16	--Coca Cola CCR Locations only (218570)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('218570') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 17	-- Quckrete Rinker Locations only (258660)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('258660') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 18	-- Arconic Kawneer Division only (258337)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('258337') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 19	-- CEM-with NO State of Florida Locations only
BEGIN
	SELECT EX.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM DataPipe_PROD.dbo.EXM_ORGINFO EX
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = EX.ORG_ID COLLATE Latin1_General_100_CI_AS
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = EX.ORG_ID
	WHERE EX.COMPANY = @PARM_CLIENTID
		AND EX.ORG_ID <> @PARM_CLIENTID
		AND EX.INACTIVE = 0
		AND C.County <> 'FL'
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 21	-- WestRock Consumer Packaging Mills Division (230081) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230081') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 22	-- WestRock Corrugated Mills Division (230090) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230090') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 23	-- WestRock Corrugated Packaging Division (230085) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230085') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 24	-- WestRock Folding Carton Division (230080) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230080') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 25	-- WestRock Meadwestvaco Division (249501) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('249501') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 26	-- WestRock Merchandising Display Division (230084) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230084') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 27	-- WestRock Recycling Division (230092) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230092') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 28	-- WestRock RTS Packaging Division (230083) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230083') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 29	-- WestRock Specialty Chemicals Division (230086) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230086') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 30	-- Exxon Mobile XTO Energy  Division (262320) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('262320') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 31	-- Conti Group Wayne Farms Division (103512) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('103512') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 32	-- WestRock Multi Package Solutions Division (261391) only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('261391') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 33	-- MidAmerican Energy exluding the Northern Natural Gas division
BEGIN
	SELECT ORG_ID, LinedName + ' (' + ORG_ID + ')'  AS ORG_LABEL
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3
	WHERE COMPANY = @PARM_CLIENTID
		AND HIERARCHY NOT LIKE '110752\103471%'
		AND ORG_NUM = '9'
	ORDER BY SORT
END
ELSE
IF @PARM_IsScheduled = 34	-- MICHIGAN GAS UTILITIES (274107)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('274107') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 35	-- MINNESOTA ENERGY RESOURCE CORP (277313)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('277313') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 36	-- PGL / NSG DIVISION (273865)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('273865') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 37	-- WE ENERGIES (273569)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('273569') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 38	-- WEC ELECTRIC OPERATIONS (279083)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('279083') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 39	-- WISCONSIN PUBLIC SERVICES (273413)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('273413') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 40	-- Berkshire Hathaway Energy - Northern Natural Gas division
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('103471') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 41	-- Berkshire Hathaway Energy - Mid American Energy Holding division
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('280750') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 42	-- Walmart Landscape Warehouse Division Only
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('290288') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('300505') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
END
ELSE
IF @PARM_IsScheduled = 43	-- Air Liquide with the Exception of ADVANCED MATERIALS Division
BEGIN
	SELECT ORG_ID, LinedName + ' (' + ORG_ID + ')'  AS ORG_LABEL
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL
	WHERE COMPANY = '103180'
		AND ORG_ID NOT IN (SELECT ORG_ID FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('290298'))
END
IF @PARM_IsScheduled = 44	-- Enbridge GTM DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('319909') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
IF @PARM_IsScheduled = 45	-- Ardaugh Special Request
BEGIN
SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
FROM DataPipe_PROD.dbo.EXM_ORGINFO
WHERE COMPANY = '111248'
	AND INACTIVE = 0
	AND (ORG_NAME LIKE '%BEV-%'
		OR ORG_ID IN ('255939', '289794', '255940'))
END
IF @PARM_IsScheduled = 46	-- Enbridge EGNC and EGUWI Division
SELECT ORG_ID, ORG_LABEL
FROM
(
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('325739') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('325741') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
) X
END


*/
declare @PARM_IsScheduled int
SET @PARM_IsScheduled = 46	-- Ardaugh Special Request

SELECT ORG_ID, ORG_LABEL
FROM
(
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('325739') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
	
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('325741') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL B ON B.ORG_ID = A.ORG_ID
) X
ORDER BY SORT