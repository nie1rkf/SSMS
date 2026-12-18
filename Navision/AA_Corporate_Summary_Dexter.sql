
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
	, Cust_No				VARCHAR(30)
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
	, Description			VARCHAR(300)
	, Total_Days			DEC(10,1)
	, OHS_Days				DEC(10,1)
	, OHS_HDays				DEC(10,1)
	, SiteContact			VARCHAR(50)
	, AC_SiteContact		VARCHAR(50)
	, ReportContact			VARCHAR(50)
	, Regulatory_Agency		VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_WO_CANCELLED') IS NOT NULL
	DROP TABLE #TBL_WO_CANCELLED

CREATE TABLE #TBL_WO_CANCELLED
(
	WOH_Can_WO_No		VARCHAR(20)
	, WOH_NEXT_WO_No	VARCHAR(20)
	, NEXT_Service_Date	DATETIME
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT DATENAME(MONTH, S.Service_Date) AS MON
			, WOC_CUST.[Set_Code]				AS Set_Code
			, C.[Company No_]					AS ORG2_ID
			, C.[Company Name]					AS ORG2_NAME
			, WOH.[Customer No_]				AS ORG9_ID
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN 1 ELSE 2 END AS Cust_Sort
			, WOC.[Customer No_]				AS Cust_No
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN '' ELSE '*' END AS Cust_Child
			, WOC_CUST.Name						AS Customer
			, WOC_CUST.City						AS City
			, WOC_CUST.County					AS State
			, CASE WHEN CHARINDEX('ON DEMAND', RM.name) > 0 THEN 'ON DEMAND' ELSE RM.type END AS Region_Type
			, WOH.No_							AS WO_No
			, WOH.[Account Administrator]		AS CSC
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
			, NULLIF(WOH.[Service Start Date], '17530101') AS Service_Start
			, NULLIF(WOH.[Service End Date], '17530101') AS Service_End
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
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN COALESCE(OHS.OHS_Days, 0) + COALESCE(OHS.OHS_HDays, 0) ELSE 0 END AS Total_OHS_Days
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN COALESCE(OHS.OHS_Days, 0) ELSE 0 END AS OHS_Days
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN COALESCE(OHS.OHS_HDays, 0) ELSE 0 END AS OHS_HDays

			, CON.[Name]	AS SiteContact
			, AC.AC_Contact_Name AS AC_SiteContact
			, REPT.[Name]	AS ReportContact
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
			AND AC.AC_Customer_No = WOC.[Customer No_]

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
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, THEN use the Invoiced or Completed value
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
	WHERE WOH.[Service Start Date] BETWEEN '1/1/2022' AND '12/31/2026'
		AND WOH.Lost <> 1

--SELECT * FROM #TBL_FINAL

INSERT INTO #TBL_WO_CANCELLED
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
			, T.SiteContact
			, T.AC_SiteContact
			, T.ReportContact
			, T.Regulatory_Agency
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_WO_CANCELLED C ON C.WOH_Can_WO_No = T.WO_No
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
