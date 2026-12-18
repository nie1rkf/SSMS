/*
--========================================================================================================================
-- Salux Large Client Call List >= 200 Tests
--========================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_NAVISION'))
DROP TABLE #TBL_NAVISION;

CREATE TABLE #TBL_NAVISION
(
	Company_No			VARCHAR(20)
	, Company_Name		VARCHAR(50)
	, Customer_No		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, Source			VARCHAR(20)
	, CSC				VARCHAR(65)
	, SalesPerson		VARCHAR(20)
	, SiteContactName	VARCHAR(50)
	, SiteContactPhone	VARCHAR(20)
	, SiteContactEmail	VARCHAR(80)
	, Prior_WO_No		VARCHAR(20)
	, WO_No				VARCHAR(20)
	, WO_Status			VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, Service_Date		DATETIME
	, Test_Category		VARCHAR(20)
	, WOL_Description	VARCHAR(800)
	, Warning_Reason	VARCHAR(20)
	, Revenue			DEC(10,2)
)

INSERT INTO #TBL_NAVISION
	SELECT	COMP.[Company No_]		AS Company_No
			, COMP.[Company Name]	AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.Source			AS Source
			, WOH.[Account Administrator]	AS CSC
			, CUS.[Salesperson Code]	AS SalesPerson
			, C.Name				AS SiteContactName
			, C.[Phone No_]			AS SiteContactPhone
			, C.[E-Mail]			AS SiteContactEmail
			, COALESCE((SELECT No_ FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type)
					--NULLIF(WOH.[Prior Work Order No_], '')
						, (	SELECT	TOP 1 A.No_ 
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A 
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
								--AND A.service_type IN ('AUDIO', 'COTTON DUST')
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			, WOH.No_ AS WO_No
			, S.WO_Status
			, WOH.service_type AS Service_Type
			, WOH.[Service Start Date] AS Service_Date
			, WOL.Test_Category
			, CASE	WHEN CHARINDEX('WRE', WOL.WOL_Description) > 0 THEN 'WRE'
					WHEN WOH.service_type IN ('DATASVCS', 'PROSVCS') AND WOL.Test_Category = 'HEARING' THEN 'Audio Client'
					ELSE WOL.WOL_Description END AS WOL_Description
			, WOH.warning_reason AS Warning_Reason
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Revenue
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Category
						, WOL_Description
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, CASE WHEN CHARINDEX(',', W.Description) > 1 THEN LEFT(W.Description, CHARINDEX(',', W.Description) - 1) ELSE W.Description END AS WOL_Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
						AND W.Type = 'PANEL'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
						AND CHARINDEX('cancel', W.Description) = 0
						AND W.No_ NOT IN ('10259') --CN (Councel Notify)

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, W.Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
						AND W.Type = 'TEST'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
						AND CHARINDEX('cancel', W.Description) = 0
						AND W.No_ NOT IN ('1131', '1100') -- Aduimetry:With Cotton Dust;Audiometry: Test
				) A
			) WOL ON WOL.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN '1/1/2021' AND '3/1/2023'
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'SERVICED')
		AND (WOH.service_type = 'AUDIO' 
			OR (WOH.service_type in ('PROSVCS', 'DATASVCS') AND WOL.Test_Category = 'HEARING'))
		AND WOH.[Customer No_] NOT IN ('100000', '100001')

--select distinct WO_No from #TBL_NAVISION

SELECT	X.Company_No
		, X.Company_Name
		, X.Customer_No
		, X.Customer_Name
		, X.Source
		, X.CSC
		, X.SalesPerson
		, X.SiteContactName
		, X.SiteContactPhone
		, X.SiteContactEmail
		, X.Service_Type
		, X.TestType
		, X.WO_No
		, X.WO_Status
		, X.Warning_Reason
		, X.Service_Date
		, CASE WHEN CHARINDEX('|', X.Test_Category) > 1 THEN 'X' ELSE '' END AS Special_Services
		, X.Unit_Tests + X.Client_Tests AS Prev_Employee_Ct
		, X.Unit_Tests		AS Prev_Unit_Tests
		, X.Client_Tests	AS Prev_Client_Tests
		, COALESCE(R.[DAY- 4M], 0)	AS [DAY- 4M]
		, COALESCE(R.[HDAY- 4M], 0)	AS [HDAY- 4M]
		, COALESCE(R.[DAY- 8M], 0)	AS [DAY- 8M]
		, COALESCE(R.[DAY- NUT], 0)	AS [DAY- NUT]
		, COALESCE(R.[TECH], 0)		AS [TECH]
		, X.Revenue
FROM
(
	SELECT	N.Company_No
			, N.Company_Name
			, N.Customer_No
			, N.Customer_Name
			, N.Source
			, N.CSC
			, N.SalesPerson		
			, N.SiteContactName	
			, N.SiteContactPhone	
			, N.SiteContactEmail	
			, N.Service_Type
			, T.WOL_Description AS TestType
			, N.WO_No
			, N.WO_Status
			, N.Warning_Reason
			, N.Service_Date
			, STUFF((SELECT DISTINCT '|' + Test_Category
						FROM #TBL_NAVISION 
						WHERE WO_No = N.WO_No 
						FOR XML PATH('')),1,1,''
					) AS Test_Category
			, SUM(CASE WHEN X.Source_Type = 'UNIT' THEN Audio_Ct ELSE 0 END) AS Unit_Tests
			, SUM(CASE WHEN X.Source_Type <> 'UNIT' THEN Audio_Ct ELSE 0 END) AS Client_Tests
			, SUM(N.Revenue) AS Revenue
	FROM #TBL_NAVISION N
		INNER JOIN
			(
				SELECT	WO_No
						, Test_Category
						, WOL_Description
				FROM #TBL_NAVISION
				WHERE Test_Category = 'HEARING'
			) T ON T.WO_No = N.WO_No
				AND T.Test_Category = N.Test_Category
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, 'HEARING' AS Test_Category
						, CASE WHEN B.Source_Type = 'UNIT' THEN B.Source_Type ELSE 'CLIENT' END AS Source_Type
						, COUNT(*) AS Audio_Ct
				FROM DataPipe_PROD.dbo.BATCH B
					INNER JOIN DataPipe_PROD.dbo.HEARING H ON H.BATCH_ID = B.BATCH_ID
				GROUP BY B.WO_No
						, CASE WHEN B.Source_Type = 'UNIT' THEN B.Source_Type ELSE 'CLIENT' END 
			) X ON X.WO_No = N.Prior_WO_No
				AND X.Test_Category = N.Test_Category
	WHERE T.WOL_Description <> 'WRE'
	GROUP BY N.Company_No
			, N.Company_Name
			, N.Customer_No
			, N.Customer_Name
			, N.Source
			, N.CSC
			, N.SalesPerson		
			, N.SiteContactName	
			, N.SiteContactPhone	
			, N.SiteContactEmail	
			, N.WO_No
			, N.WO_Status
			, N.Warning_Reason
			, N.Service_Type
			, N.Service_Date
			, T.WOL_Description
) X
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, COALESCE([DAY- 4M], 0)	AS [DAY- 4M]
					, COALESCE([HDAY- 4M], 0)	AS [HDAY- 4M]
					, COALESCE([DAY- 8M], 0)	AS [DAY- 8M]
					, COALESCE([DAY- NUT], 0)	AS [DAY- NUT]
					, COALESCE([TECH], 0)		AS [TECH]
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, CASE	WHEN CHARINDEX('NUT', WOL.No_) > 0 THEN 'DAY- NUT'
								WHEN LEFT(WOL.No_, 3) = 'DAY' THEN LEFT(WOL.No_, 7)
								WHEN LEFT(WOL.No_, 4) = 'HDAY' THEN LEFT(WOL.No_, 8)
								WHEN CHARINDEX('TECH', WOL.No_) > 0 THEN 'TECH'	ELSE WOL.No_ END AS WOL_No
						, CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
								CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
										ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
												CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
													ELSE WOL.[No_ Completed] END END END
								, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
										WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
										WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
										WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
										WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS OHS_Days
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				WHERE WOL.[Work Order No_] IN (SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_NAVISION)
					AND WOL.Type = 'CHARGE'
					AND (LEFT(WOL.No_, 3) = 'DAY'
						OR LEFT(WOL.No_, 4) = 'HDAY'
						OR CHARINDEX('TECH', WOL.No_) > 0)
			) X
			PIVOT (SUM(OHS_Days) FOR WOL_No IN ([DAY- 4M], [HDAY- 4M], [DAY- 8M], [DAY- NUT], [TECH])) P
		) R ON R.WO_No = X.WO_No COLLATE Latin1_General_100_CI_AS
--WHERE X.Unit_Tests + X.Client_Tests >= 120
*/

--========================================================================================================================
-- Salux Lost Business HDAY List
--========================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_NAVISION'))
DROP TABLE #TBL_NAVISION;

CREATE TABLE #TBL_NAVISION
(
	Company_No			VARCHAR(20)
	, Company_Name		VARCHAR(50)
	, Customer_No		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, Source			VARCHAR(20)
	, CSC				VARCHAR(65)
	, SalesPerson		VARCHAR(20)
	, SiteContactName	VARCHAR(50)
	, SiteContactPhone	VARCHAR(20)
	, SiteContactEmail	VARCHAR(80)
	, CurrentStatus		INT
	, WO_No				VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, Service_Date		DATETIME
	, Lost_Date			DATETIME
	, Test_Category		VARCHAR(20)
	, WOL_Description	VARCHAR(800)
	, Warning_Reason	VARCHAR(20)
	, Lost_Reason_Code	VARCHAR(20)
	, Revenue			DEC(10,2)
)

INSERT INTO #TBL_NAVISION
	SELECT	COMP.[Company No_]		AS Company_No
			, COMP.[Company Name]	AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.Source			AS Source
			, WOH.[Account Administrator]	AS CSC
			, CUS.[Salesperson Code]	AS SalesPerson
			, C.Name				AS SiteContactName
			, C.[Phone No_]			AS SiteContactPhone
			, C.[E-Mail]			AS SiteContactEmail
			, COMP.Inactive			AS CurrentStatus
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, WOH.[Service Start Date] AS Service_Date
			, WOH.date_lost			AS Lost_Date
			, WOL.Test_Category
			, CASE	WHEN CHARINDEX('WRE', WOL.WOL_Description) > 0 THEN 'WRE'
					WHEN WOH.service_type IN ('DATASVCS', 'PROSVCS') AND WOL.Test_Category = 'HEARING' THEN 'Audio Client'
					ELSE WOL.WOL_Description END AS WOL_Description
			, WOH.warning_reason	AS Warning_Reason
			, WOH.[Reason Code]		AS Lost_Reason_Code
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Revenue
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Category
						, WOL_Description
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, CASE WHEN CHARINDEX(',', W.Description) > 1 THEN LEFT(W.Description, CHARINDEX(',', W.Description) - 1) ELSE W.Description END AS WOL_Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
						AND W.Type = 'PANEL'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
						AND CHARINDEX('cancel', W.Description) = 0
						AND W.No_ NOT IN ('10259') --CN (Councel Notify)

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, W.Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
						AND W.Type = 'TEST'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
						AND CHARINDEX('cancel', W.Description) = 0
						AND W.No_ NOT IN ('1131', '1100') -- Aduimetry:With Cotton Dust;Audiometry: Test
				) A
			) WOL ON WOL.WO_No = WOH.No_
	WHERE YEAR(S.Service_Date) IN (2022, 2021, 2020, 2019, 2018)
		AND S.WO_Status = 'LOST'
		AND WOH.service_type = 'AUDIO' 
		AND WOH.[Customer No_] NOT IN ('100000', '100001')

--SELECT * FROM #TBL_NAVISION WHERE Company_No = '100293'

SELECT	X.Company_No
		, X.Company_Name
		, X.Customer_No
		, X.Customer_Name
		, X.Source
		, X.CSC
		, X.SalesPerson		
		, X.SiteContactName	
		, X.SiteContactPhone	
		, X.SiteContactEmail
		, CASE WHEN X.CurrentStatus = 1 THEN 'Inactive' ELSE 'Active' END CurrentStatus
		, X.Service_Type
		, X.TestType
		, X.WO_No
		, X.Warning_Reason
		, X.Lost_Reason_Code
		, X.Service_Date
		, X.Lost_Date
		, CASE WHEN CHARINDEX('|', X.Test_Category) > 1 THEN 'X' ELSE '' END AS Special_Services
		, COALESCE(R.[DAY- 4M], 0)	AS [DAY- 4M]
		, COALESCE(R.[HDAY- 4M], 0)	AS [HDAY- 4M]
		, COALESCE(R.[DAY- 8M], 0)	AS [DAY- 8M]
		, COALESCE(R.[TECH], 0)		AS [TECH]
		, X.Revenue
FROM
(
	SELECT	N.Company_No
			, N.Company_Name
			, N.Customer_No
			, N.Customer_Name
			, N.Source
			, N.CSC
			, N.SalesPerson		
			, N.SiteContactName	
			, N.SiteContactPhone	
			, N.SiteContactEmail	
			, N.CurrentStatus
			, N.Service_Type
			, T.WOL_Description AS TestType
			, N.WO_No
			, N.Warning_Reason
			, N.Lost_Reason_Code
			, N.Service_Date
			, N.Lost_Date
			, STUFF((SELECT DISTINCT '|' + Test_Category
						FROM #TBL_NAVISION 
						WHERE WO_No = N.WO_No 
						FOR XML PATH('')),1,1,''
					) AS Test_Category
			, SUM(N.Revenue) AS Revenue
	FROM #TBL_NAVISION N
		INNER JOIN
			(
				SELECT	WO_No
						, Test_Category
						, WOL_Description
				FROM #TBL_NAVISION
				WHERE Test_Category = 'HEARING'
			) T ON T.WO_No = N.WO_No
				AND T.Test_Category = N.Test_Category
	GROUP BY N.Company_No
			, N.Company_Name
			, N.Customer_No
			, N.Customer_Name
			, N.Source
			, N.CSC
			, N.SalesPerson		
			, N.SiteContactName	
			, N.SiteContactPhone	
			, N.SiteContactEmail	
			, N.CurrentStatus
			, N.WO_No
			, N.Service_Type
			, N.Service_Date
			, N.Lost_Date
			, T.WOL_Description
			, N.Warning_Reason
			, N.Lost_Reason_Code
) X
	INNER JOIN
		(
			SELECT	WO_No
					, COALESCE([DAY- 4M], 0)	AS [DAY- 4M]
					, COALESCE([HDAY- 4M], 0)	AS [HDAY- 4M]
					, COALESCE([DAY- 8M], 0)	AS [DAY- 8M]
					, COALESCE([TECH], 0)		AS [TECH]
			FROM
			(
				SELECT	WOH.No_		AS WO_No
						, CASE WHEN LEFT(WOL.No_, 4) = 'HDAY' THEN LEFT(WOL.No_, 8) ELSE LEFT(WOL.No_, 7) END	AS WOL_No
						, CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
								CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
										ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
												CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
													ELSE WOL.[No_ Completed] END END END
								, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
										WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
										WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
										WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
										WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS OHS_Days
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				WHERE WOL.Type = 'CHARGE'
					AND (CHARINDEX('DAY', WOL.No_) > 0
						OR CHARINDEX('TECH', WOL.No_) > 0)
			) X
			PIVOT (SUM(OHS_Days) FOR WOL_No IN ([DAY- 4M], [HDAY- 4M], [DAY- 8M], [TECH])) P
		) R ON R.WO_No = X.WO_No COLLATE Latin1_General_100_CI_AS
