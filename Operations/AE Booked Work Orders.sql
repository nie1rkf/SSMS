DECLARE @PARM_PERIOD		VARCHAR(31)
DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_Service_Type	VARCHAR(20)

SET @PARM_PERIOD		= 'PERIOD 8 2016'
SET @PARM_CSC			= 'RANDI.SHAW'
SET @PARM_Service_Type	= 'AUDIO'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

--SELECT @PARM_START, @PARM_STOP	
IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(

	CSC						VARCHAR(65)
	, WO_No					VARCHAR(20)
	, Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Service_Type			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Verbal_Date			DATETIME
	, Verbal_Date_Delta		INT
	, Booked_Date			DATETIME
	, Booked_Date_Delta		INT
	, Less_Than_30			INT
	, Test_Category			VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Account Administrator]					AS CSC
			, WOH.no_									AS WO_No
			, C.[Company No_]							AS Company_No
			, C.[Company Name]							AS Company_Name
			, C.[No_]									AS Customer_No
			, C.[Name]									AS Customer_Name
			, WOH.service_type							AS Service_Type
			, S.WO_Status								AS WO_Status
			, S.Service_Start_Date						AS Service_Start_Date
			, NULLIF(S.Service_End_Date	, '1/1/1753')	AS Service_End_Date
			, NULLIF(WOH.date_verbal		, '1/1/1753')	AS Verbal_Date
			, CASE	WHEN NULLIF(WOH.date_verbal, '1/1/1753') IS NULL THEN NULL
					ELSE DATEDIFF(d, WOH.date_verbal, WOH.[Service Start Date]) END AS Verbal_Date_Delta
			, NULLIF(WOH.date_booked		, '1/1/1753')	AS Booked_Date
			, CASE	WHEN NULLIF(WOH.date_booked, '1/1/1753') IS NULL THEN NULL
					ELSE DATEDIFF(d, WOH.date_booked, WOH.[Service Start Date]) END AS Booked_Date_Delta
			, CASE WHEN DATEDIFF(d, WOH.date_booked, WOH.[Service Start Date]) < 30 THEN 1 ELSE 0 END AS Less_Than_30
			, WOL.Test_Category
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Category
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, CASE	WHEN T.dp_table = 'RESPFIT'	
										AND T.abbrev = 'QNFT'
										AND W.[Work Order No_] IN (	SELECT [Document No_] 
																	FROM EXAM_PROD.dbo.[Examinetics$Work Order Comment] 
																	WHERE Code = 'SSER' 
																		AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%')) THEN 'QNFT' 
									WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'QLFT' 
									ELSE T.dp_table END AS Test_Category
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('PANEL')
						AND (T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION')
							OR (T.dp_table = 'RESPFIT' AND T.abbrev = 'QLFT')
							OR (T.dp_table = 'RESPFIT' 
								AND T.abbrev = 'QNFT'
								AND W.[Work Order No_] IN (	SELECT [Document No_] 
															FROM EXAM_PROD.dbo.[Examinetics$Work Order Comment] 
															WHERE Code = 'SSER' 
																AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, CASE	WHEN T.dp_table = 'RESPFIT'	
										AND T.abbrev = 'QNFT'
										AND W.[Work Order No_] IN (	SELECT [Document No_] 
																	FROM EXAM_PROD.dbo.[Examinetics$Work Order Comment] 
																	WHERE Code = 'SSER' 
																		AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%')) THEN 'QNFT' 
									WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'QLFT' 
									ELSE T.dp_table END AS Test_Category
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('TEST')
						AND (T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION')
							OR (T.dp_table = 'RESPFIT' AND T.abbrev = 'QLFT')
							OR (T.dp_table = 'RESPFIT' 
								AND T.abbrev = 'QNFT'
								AND W.[Work Order No_] IN (	SELECT [Document No_] 
															FROM EXAM_PROD.dbo.[Examinetics$Work Order Comment] 
															WHERE Code = 'SSER' 
																AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
				) A
			) WOL ON WOL.WO_No = WOH.No_

	WHERE S.Service_Start_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN (@PARM_Service_Type)
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
		AND WOH.[Account Administrator] IN (@PARM_CSC)

SELECT	DISTINCT CSC					
		, WO_No				
		, Company_No		
		, Company_Name		
		, Customer_No		
		, Customer_Name		
		, Service_Type		
		, WO_Status			
		, Service_Start_Date
		, Service_End_Date	
		, Verbal_Date		
		, Verbal_Date_Delta	
		, Booked_Date		
		, Booked_Date_Delta	
		, Less_Than_30		
		, STUFF(
				(	SELECT DISTINCT ', ' + Test_Category
					FROM #TBL_TEMP 
					WHERE WO_No = T.WO_No 
					FOR XML PATH('')),1,1,''
				) AS Test_Category
FROM #TBL_TEMP T
ORDER BY CSC
		, Service_Type
		, Service_Start_Date


