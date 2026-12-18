DECLARE @PARM_ContractNum	VARCHAR(20)
DECLARE @PARM_Yr	INT

SET @PARM_ContractNum = '133530'
SET @PARM_Yr = 2021
--SET @PARM_Yr = 2019

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_NAVISION'))
DROP TABLE #TBL_NAVISION;

CREATE TABLE #TBL_NAVISION
(
	Customer_No		VARCHAR(20)
	, Customer_Name	VARCHAR(50)
	, WO_No			VARCHAR(20)
	, Service_Type	VARCHAR(20)
	, Service_Date	DATETIME
	, Test_Category	VARCHAR(20)
	, WOL_Description VARCHAR(800)
	, Revenue	DEC(10,2)
)

INSERT INTO #TBL_NAVISION
	SELECT	T.Customer_No AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, WOH.[Service Start Date] AS Service_Date
			, WOL.Test_Category
			, CASE	WHEN CHARINDEX('WRE', WOL.WOL_Description) > 0 THEN 'WRE'
					WHEN WOH.service_type IN ('DATASVCS', 'PROSVCS') AND WOL.Test_Category = 'HEARING' THEN 'Audio Client'
					ELSE WOL.WOL_Description END AS WOL_Description
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Revenue
	FROM MIS_Reports.dbo.Tableau_DimContracts T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			ON WOH.[Customer No_] = T.Customer_No COLLATE Latin1_General_100_CI_AS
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
	WHERE T.Contract_No = @PARM_ContractNum
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED') --, 'OPEN', 'VERBAL', 'REQUESTED')
		AND MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) > 0
		AND (WOH.service_type = 'AUDIO' 
			OR (WOH.service_type in ('PROSVCS', 'DATASVCS') AND WOL.Test_Category = 'HEARING'))

	--SELECT * FROM #TBL_NAVISION WHERE WO_No = '542310'

SELECT	X.Customer_No
		, X.Customer_Name
		, X.WO_No
		, X.Service_Type
		, X.Service_Date
		, X.WOL_Description
		, CASE WHEN CHARINDEX('|', X.Test_Category) > 1 THEN 'X' ELSE ''END AS Special_Services
		, X.Unit_Tests
		, X.Client_Tests
		, COALESCE(R.[DAY- 4M], 0)	AS [DAY- 4M]
		, COALESCE(R.[HDAY- 4M], 0)	AS [HDAY- 4M]
		, COALESCE(R.[DAY- 8M], 0)	AS [DAY- 8M]
		, COALESCE(R.[TECH], 0)		AS [TECH]
		, X.Revenue
FROM
(
	SELECT	N.Customer_No
			, N.Customer_Name
			, N.WO_No
			, N.Service_Type
			, N.Service_Date
			, T.WOL_Description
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
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_NAVISION)
				GROUP BY B.WO_No
						, CASE WHEN B.Source_Type = 'UNIT' THEN B.Source_Type ELSE 'CLIENT' END 
			) X ON X.WO_No = N.WO_No
				AND X.Test_Category = N.Test_Category
	GROUP BY N.Customer_No
			, N.Customer_Name
			, N.WO_No
			, N.Service_Type
			, N.Service_Date
			, T.Test_Category
			, T.WOL_Description
) X
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, COALESCE([DAY- 4M], 0)	AS [DAY- 4M]
					, COALESCE([HDAY- 4M], 0)	AS [HDAY- 4M]
					, COALESCE([DAY- 8M], 0)	AS [DAY- 8M]
					, COALESCE([TECH], 0)		AS [TECH]
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, CASE	WHEN CHARINDEX('DAY', WOL.No_) > 0 THEN LEFT(WOL.No_, CHARINDEX('/', WOL.No_) - 1) 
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
					AND (CHARINDEX('DAY', WOL.No_) > 0
						OR CHARINDEX('TECH', WOL.No_) > 0)
			) X
			PIVOT (SUM(OHS_Days) FOR WOL_No IN ([DAY- 4M], [HDAY- 4M], [DAY- 8M], [TECH])) P
		) R ON R.WO_No = X.WO_No COLLATE Latin1_General_100_CI_AS	