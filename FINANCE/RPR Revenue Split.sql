DECLARE @PARM_PERIOD_START	VARCHAR(30)
DECLARE @PARM_PERIOD_STOP	VARCHAR(30)
SET @PARM_PERIOD_START	= 'PERIOD 1 2020'
SET @PARM_PERIOD_STOP	= 'PERIOD 12 2020'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
SET @PARM_START	= (SELECT TOP 1 AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD_START)
SET @PARM_STOP	= (SELECT TOP 1 AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE  AccountingPeriodName = @PARM_PERIOD_STOP)
--SELECT @PARM_START, @PARM_STOP

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FlowRates'))
DROP TABLE #TBL_FlowRates;

CREATE TABLE #TBL_FlowRates
(
	TestNo		VARCHAR(20)
	, TestName	VARCHAR(75)
	, Unit_Size	VARCHAR(20)
	, FlowRate	DEC(10,4)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(30)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(30)
	, CSC					VARCHAR(65)
	, WO_No					VARCHAR(20)
	, Unit_No				VARCHAR(20)
	, Unit_Size				VARCHAR(20)
	, PeriodName			VARCHAR(30)
	, PeriodYear			INT
	, PeriodNumber			INT
	, Service_Date			DATETIME
	, WO_RPR_Revenue		DEC(10,2)
	, TEST_CATEGORY_SORT	INT
	, TEST_CATEGORY			VARCHAR(20)
	, WOL_Type				VARCHAR(20)
	, WOL_No				VARCHAR(20)
	, WOL_TestNo			VARCHAR(20)
	, WOL_TestName			VARCHAR(75)
	, Volume				INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Company_No				VARCHAR(30)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(30)
	, CSC					VARCHAR(65)
	, WO_No					VARCHAR(20)
	, PeriodName			VARCHAR(30)
	, PeriodYear			INT
	, PeriodNumber			INT
	, Service_Date			DATETIME
	, WO_RPR_Revenue		DEC(10,2)
	, TEST_CATEGORY_SORT	INT
	, TEST_CATEGORY			VARCHAR(20)
	, Volume				INT
	, FlowRate_Mins			DEC(10,2)
)

INSERT INTO #TBL_FlowRates
VALUES  ('1100', 'Audiometry: Test', '4-MAN UNIT', 3)
		, ('1100', 'Audiometry: Test', '8-MAN UNIT', 1.875)
		, ('1110', 'Audiometry: Train', '4-MAN UNIT', 3)
		, ('1110', 'Audiometry: Train', '8-MAN UNIT', 2.5)
		, ('1120', 'Audiometry: Counsel', '4-MAN UNIT', 5)
		, ('1120', 'Audiometry: Counsel', '8-MAN UNIT', 3.125)
		, ('1130', 'Audiometry: Notify', '4-MAN UNIT', 3.75)
		, ('1130', 'Audiometry: Notify', '8-MAN UNIT', 2.5)
		, ('1131', 'Audiometry: OccuScan', '4-MAN UNIT', 3.35)
		, ('1131', 'Audiometry: OccuScan', '8-MAN UNIT', 3.35)
		, ('1100|1120', 'Audio TC', '4-MAN UNIT', 4)
		, ('1100|1120', 'Audio TC', '8-MAN UNIT', 2.5)
		, ('1100|1130', 'Audio TN', '4-MAN UNIT', 3.375)
		, ('1100|1130', 'Audio TN', '8-MAN UNIT', 2.1875)
		, ('1100|1110', 'Audio TT', '4-MAN UNIT', 3)
		, ('1100|1110', 'Audio TT', '8-MAN UNIT', 2.1875)
		, ('1100|1110|1120', 'Audio TTC', '4-MAN UNIT', 7.5)
		, ('1100|1110|1120', 'Audio TTC', '8-MAN UNIT', 3.75)
		, ('1100|1110|1130', 'Audio TTN', '4-MAN UNIT', 3.75)
		, ('1100|1110|1130', 'Audio TTN', '8-MAN UNIT', 3.125)
		, ('1100|1110|1120|1130', 'Audio TTCN', '4-MAN UNIT', 1.25)
		, ('1100|1110|1120|1130', 'Audio TTCN', '8-MAN UNIT', 1.25)
		, ('1650', 'Pulmonary Function Test', '4-MAN UNIT', 10)
		, ('1650', 'Pulmonary Function Test', '8-MAN UNIT', 10)
		, ('1650|3130', 'RC|PFT', '4-MAN UNIT', 15)
		, ('1650|3130', 'RC|PFT', '8-MAN UNIT', 15)
		, ('1930', 'Respirator Fit: QLFT', '4-MAN UNIT', 15)
		, ('1930', 'Respirator Fit: QLFT', '8-MAN UNIT', 15)
		, ('1940', 'Respirator Fit: QNFT', '4-MAN UNIT', 12.5)
		, ('1940', 'Respirator Fit: QNFT', '8-MAN UNIT', 12.5)
		, ('2270', 'Vision ', '4-MAN UNIT', 10)
		, ('2270', 'Vision ', '8-MAN UNIT', 10)
		, ('2335', 'Vision: Jaeger ', '4-MAN UNIT', 10)
		, ('2335', 'Vision: Jaeger ', '8-MAN UNIT', 10)
		, ('2336', 'Vision: Keystone ', '4-MAN UNIT', 10)
		, ('2336', 'Vision: Keystone ', '8-MAN UNIT', 10)
		, ('2346', 'Vision: Ishihara 38 Plate ', '4-MAN UNIT', 10)
		, ('2346', 'Vision: Ishihara 38 Plate ', '8-MAN UNIT', 10)
		, ('2335|2336|2346', 'Vision ', '4-MAN UNIT', 10)
		, ('2335|2336|2346', 'Vision ', '8-MAN UNIT', 10)
		, ('2350', 'Vitals: Blood Pressure ', '4-MAN UNIT', 5)
		, ('2350', 'Vitals: Blood Pressure ', '8-MAN UNIT', 5)
		, ('3130', 'Clearance: Respirator', '4-MAN UNIT', 10)
		, ('3130', 'Clearance: Respirator', '8-MAN UNIT', 10)

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]				AS Company_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Account Administrator]	AS CSC
			, WOH.No_					AS WO_No
			, WOH.[Primary Unit No_]	AS Unit_No
			, COALESCE(FA.[Resource Group No_], '4-MAN UNIT') AS Unit_Size
			, D.AccountingPeriodName	AS PeriodName	
			, D.AccountingPeriodYear	AS PeriodYear	
			, D.AccountingPeriodNumber	AS PeriodNumber
			, S.Service_Date			AS Service_Date
			, COALESCE(RPR.WO_RPR_Revenue, 0)	AS WO_RPR_Revenue
			, COALESCE(WOL.TEST_CATEGORY_SORT, 9) AS TEST_CATEGORY_SORT
			, COALESCE(WOL.TEST_CATEGORY, 'NO VOLUME') AS TEST_CATEGORY
			, WOL.WOL_Type
			, WOL.WOL_No
			, WOL.WOL_TestNo
			, WOL.WOL_TestName
			, COALESCE(WOL.Volume, 0) AS Volume
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Fixed Asset] FA ON FA.No_ = WOH.[Primary Unit No_]
																AND FA.[Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT')
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, SUM(COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
									CASE	WHEN (WH.Invoiced = 0 AND WH.Closed = 0) OR (A.Price <= 0) THEN NULL
										ELSE CASE WHEN A.[Billing Option] = 'BILLABLE' THEN 
												CASE WHEN A.[No_ Invoiced] > 0 THEN A.[No_ Invoiced] 
													ELSE A.[No_ Completed] END END END
									, CASE	WHEN (A.[No_ Completed] > 0) THEN A.[No_ Completed]
											WHEN (A.[No_ Invoiced] > 0) THEN A.[No_ Invoiced]
											WHEN (A.invoice_ready > 0) THEN A.invoice_ready
											WHEN (A.[No_ Serviced] > 0) THEN A.[No_ Serviced]
											WHEN (A.[No_ Scheduled] > 0) THEN A.[No_ Scheduled] ELSE A.[No_ Sold]	END) * Price) AS WO_RPR_Revenue
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] A
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WH ON WH.No_ = A.[Work Order No_]
				WHERE A.[Billing Option] = 'BILLABLE'
					AND NOT (A.[Type] = 'PANEL' AND A.[No_] IN (SELECT Clearance_Item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE Compare = 'PANEL'))
					AND NOT (A.[Type] = 'TEST'  AND A.[No_] IN (SELECT Clearance_Item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE Compare = 'TEST'))
				GROUP BY [Work Order No_]
			) RPR ON RPR.WO_No = WOH.No_
		LEFT OUTER JOIN 
			(
				SELECT	DISTINCT W.[Work Order No_]	AS WO_No
						, CASE	WHEN T.test_no IN ('1100', '1110', '1120', '1130', '1131') THEN 1
								WHEN T.test_no IN ('1930', '1940')	THEN 2
								WHEN T.test_no = '2350'				THEN 3
								WHEN T.test_no IN ('1650', '3130')	THEN 4
								WHEN T.test_no IN ('2270', '2335', '2336', '2346')	THEN 5 END AS TEST_CATEGORY_SORT
						, CASE	WHEN T.test_no IN ('1100', '1110', '1120', '1130', '1131') THEN 'HEARING'
								WHEN T.test_no = '1930'				THEN 'QLFT'
								WHEN T.test_no = '1940'				THEN 'QNFT'
								WHEN T.test_no = '2350'				THEN 'CVISIT'
								WHEN T.test_no IN ('1650', '3130')	THEN 'SPIROMETRY'
								WHEN T.test_no IN ('2270', '2335', '2336', '2346')	THEN 'VISION' END AS TEST_CATEGORY
						, W.Type			AS WOL_Type
						, W.No_				AS WOL_No
						, T.test_no			AS WOL_TestNo
						, T.name			AS WOL_TestName
						, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
											CASE	WHEN (WH.Invoiced = 0 AND WH.Closed = 0) OR (W.Price <= 0) THEN NULL
												ELSE CASE WHEN W.[Billing Option] = 'BILLABLE' THEN 
														CASE WHEN W.[No_ Invoiced] > 0 THEN W.[No_ Invoiced] 
															ELSE W.[No_ Completed] END END END
										, CASE WHEN W.[Billing Option] = 'CANCELLED' THEN 0 ELSE
											CASE WHEN (W.[No_ Completed] > 0) THEN W.[No_ Completed]
												WHEN (W.[No_ Invoiced] > 0) THEN W.[No_ Invoiced]
												WHEN (W.invoice_ready > 0) THEN W.invoice_ready
												WHEN (W.[No_ Serviced] > 0) THEN W.[No_ Serviced]
												WHEN (W.[No_ Scheduled] > 0) THEN W.[No_ Scheduled] ELSE W.[No_ Sold] END END) AS Volume
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WH ON WH.No_ = W.[Work Order No_]
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE TYPE = 'PANEL'
					--AND W.[Billing Option] <> 'CANCELLED'
					AND T.test_no IN ('1100', '1110', '1120', '1130', '1131', '1650', '1930', '1940', '2270', '2335', '2336', '2346', '2350', '3130')

				UNION ALL
				SELECT	DISTINCT W.[Work Order No_]	AS WO_No
						, CASE	WHEN T.test_no IN ('1100', '1110', '1120', '1130', '1131') THEN 1
								WHEN T.test_no IN ('1930', '1940')	THEN 2
								WHEN T.test_no = '2350'				THEN 3
								WHEN T.test_no IN ('1650', '3130')	THEN 4
								WHEN T.test_no IN ('2270', '2335', '2336', '2346')	THEN 5 END AS TEST_CATEGORY_SORT
						, CASE	WHEN T.test_no IN ('1100', '1110', '1120', '1130', '1131') THEN 'HEARING'
								WHEN T.test_no = '1930'				THEN 'QLFT'
								WHEN T.test_no = '1940'				THEN 'QNFT'
								WHEN T.test_no = '2350'				THEN 'CVISIT'
								WHEN T.test_no IN ('1650', '3130')	THEN 'SPIROMETRY'
								WHEN T.test_no IN ('2270', '2335', '2336', '2346')	THEN 'VISION' END AS TEST_CATEGORY
						, W.Type			AS WOL_Type
						, W.No_				AS WOL_No
						, T.test_no			AS WOL_TestNo
						, T.name			AS WOL_TestName
						, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
											CASE WHEN (WH.Invoiced = 0 AND WH.Closed = 0) OR (W.Price <= 0) THEN NULL
												ELSE CASE WHEN W.[Billing Option] = 'BILLABLE' THEN 
														CASE WHEN W.[No_ Invoiced] > 0 THEN W.[No_ Invoiced] 
															ELSE W.[No_ Completed] END END END
										, CASE WHEN W.[Billing Option] = 'CANCELLED' THEN 0 ELSE
											CASE WHEN (W.[No_ Completed] > 0) THEN W.[No_ Completed]
												WHEN (W.[No_ Invoiced] > 0) THEN W.[No_ Invoiced]
												WHEN (W.invoice_ready > 0) THEN W.invoice_ready
												WHEN (W.[No_ Serviced] > 0) THEN W.[No_ Serviced]
												WHEN (W.[No_ Scheduled] > 0) THEN W.[No_ Scheduled] ELSE W.[No_ Sold]	END END) AS Volume
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WH ON WH.No_ = W.[Work Order No_]
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE TYPE = 'TEST'
					--AND W.[Billing Option] <> 'CANCELLED'
					AND T.test_no IN ('1100', '1110', '1120', '1130', '1131', '1650', '1930', '1940', '2270', '2335', '2336', '2346', '2350', '3130')

			) WOL ON WOL.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type = 'AUDIO'
		AND S.WO_Status  NOT IN ('OPEN', 'LOST', 'CANCELLED', 'VERBAL', 'REQUESTED')
		AND C.[Company No_] NOT IN ('100001', '100010')

--SELECT * FROM #TBL_TEMP where WO_No = '560467'
--select * from #TBL_FINAL where WO_No = '560467'

INSERT #TBL_FINAL
	SELECT	X.Company_No			
			, X.Company_Name		
			, X.Customer_No		
			, X.Customer_Name		
			, X.CSC				
			, X.WO_No				
			--, X.Unit_Size				
			, X.PeriodName		
			, X.PeriodYear		
			, X.PeriodNumber		
			, X.Service_Date		
			, X.WO_RPR_Revenue	
			, X.TEST_CATEGORY_SORT
			, CASE WHEN X.TEST_CATEGORY_SORT = 2 THEN 'RESPFIT' ELSE X.TEST_CATEGORY END AS TEST_CATEGORY
			, SUM(X.Volume) AS Volume
			, COALESCE(CONVERT(INT, ROUND(SUM(X.Volume * FR.FlowRate), 0)), 0) AS FlowRate_Mins
	FROM
	(
		SELECT	DISTINCT Company_No			
				, Company_Name		
				, Customer_No		
				, Customer_Name		
				, CSC				
				, WO_No
				, Unit_Size				
				, PeriodName		
				, PeriodYear		
				, PeriodNumber		
				, Service_Date		
				, WO_RPR_Revenue	
				, TEST_CATEGORY_SORT
				, TEST_CATEGORY		
				, STUFF((SELECT DISTINCT '|' + WOL_TestNo
					FROM #TBL_TEMP 
					WHERE WO_No = T.WO_No
						AND TEST_CATEGORY = T.TEST_CATEGORY 
					FOR XML PATH('')),1,1,'') AS WOL_TestNo
				, Volume			
		FROM #TBL_TEMP T
	) X
		LEFT OUTER JOIN #TBL_FlowRates FR ON FR.TestNo = X.WOL_TestNo
										AND FR.Unit_Size = X.Unit_Size
	GROUP BY X.Company_No			
			, X.Company_Name		
			, X.Customer_No		
			, X.Customer_Name		
			, X.CSC				
			, X.WO_No				
			, X.PeriodName		
			, X.PeriodYear		
			, X.PeriodNumber		
			, X.Service_Date		
			, X.WO_RPR_Revenue	
			, X.TEST_CATEGORY_SORT
			, CASE WHEN X.TEST_CATEGORY_SORT = 2 THEN 'RESPFIT' ELSE X.TEST_CATEGORY END

--	SELECT * FROM #TBL_FINAL WHERE WO_No = '502935' --FlowRate_Mins IS NULL
select WO_No
		, sum(WO_RPR_Revenue) as WO_RPR_Revenue
		, sum(Test_Revenue) as Test_Revenue
from
(
SELECT	DISTINCT T.Company_No				
		, T.Company_Name			
		, T.Customer_No			
		, T.Customer_Name			
		, T.WO_No					
		, T.PeriodName	
		, T.PeriodYear	
		, T.PeriodNumber
		, T.Service_Date			
		, T.WO_RPR_Revenue
		, CASE WHEN T2.Total_Volume = 0 THEN 9 ELSE T.TEST_CATEGORY_SORT END AS TEST_CATEGORY_SORT
		, CASE WHEN T2.Total_Volume = 0 THEN 'NO VOLUME' ELSE T.TEST_CATEGORY END AS TEST_CATEGORY
		, T.Volume				
		, T.FlowRate_Mins
		, CASE WHEN T2.Total_Volume = 0 THEN T.WO_RPR_Revenue ELSE
			CASE WHEN T1.Total_FlowRate_Mins = 0 THEN 0 ELSE CONVERT(DEC(10,2), ROUND((T.WO_RPR_Revenue) * (T.FlowRate_Mins * 1.0) / T1.Total_FlowRate_Mins, 2)) END END AS Test_Revenue
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	WO_No
					, SUM(FlowRate_Mins) AS Total_FlowRate_Mins
			FROM #TBL_FINAL
			GROUP BY WO_No
		) T1 ON T1.WO_No = T.WO_No
	INNER JOIN
		(
			SELECT	WO_No
					, SUM(WO_RPR_Revenue) AS Total_WO_RPR_Revenue
					, SUM(Volume) AS Total_Volume
			FROM #TBL_FINAL
			GROUP BY WO_No
		) T2 ON T2.WO_No = T.WO_No
) x
where PeriodNumber = 11
group by WO_No
order by wo_no
--ORDER BY PeriodNumber
--		, TEST_CATEGORY_SORT
--		, Company_Name
--		, Customer_Name