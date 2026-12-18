DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME


SET @PARM_START		= '8/28/2016'
SET @PARM_STOP		= '10/1/2016'

IF OBJECT_ID('tempdb..#TBL_UNIT_PROD') IS NOT NULL
    DROP TABLE #TBL_UNIT_PROD

CREATE TABLE #TBL_UNIT_PROD
(
	AE								VARCHAR(65)
	, WO_No							VARCHAR(20)
	, UNIT_PROD_Days				DEC(10,2)
	, REGION_DEPLOYMENT_PROD_Days	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_WOL') IS NOT NULL
    DROP TABLE #TBL_WOL

CREATE TABLE #TBL_WOL
(
	WO_No			VARCHAR(20)
	, WOL_No		VARCHAR(20)
	, No_Scheduled	DEC(10,2)
)

INSERT INTO #TBL_UNIT_PROD
	SELECT	A.AE
			, A.WO_No
			, A.PROD_Days AS UNIT_PROD_Days
			, B.UNIT_Days AS REGION_DEPLOYMENT_PROD_Days
	FROM
	(
		SELECT	AE
				, WO_No
				, SUM(PROD_Days) AS PROD_Days
		FROM
		(
			SELECT	 WOH.[Account Administrator]	AS AE
					, RSE.[Work Order No_] AS WO_No
					, CASE WHEN RSE.Purpose = 'SHIFT' AND SUM(dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) IS NOT NULL THEN
						CASE WHEN SUM(dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) 
									<= CONVERT(DEC(10,2), dbo.uf_NAV_Contract_DayHours(0.5, WOH.[Customer No_], WOH.[Service Start Date], 1)) THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS PROD_Days
			FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			WHERE Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
				AND (RSE.Type = 2 OR (RSE.Type = 1 and WOH.NUT_program = 1))
				AND RSE.No_ <> ''
				--AND RSE.Purpose = 'SHIFT'
				AND	((WOH.service_type = 'AUDIO'
						AND WOH.[Account Administrator] <> 'MTROIANO'
						AND WOH.Verbal <> 0)
					OR WOH.BoundRes <> '')
			GROUP BY WOH.[Account Administrator]
					, RSE.[Work Order No_]
					, RSE.[Date]
					, RSE.No_
					, WOH.[Customer No_]
					, WOH.[Service Start Date]
					, S.WO_Status
					, RSE.Purpose
		) T
		GROUP BY AE
				, WO_No
		HAVING SUM(PROD_Days) > 0
	) A

		INNER JOIN
			(
				SELECT	AE
						, WO_No
						, UNIT_Days
				FROM
				(
					SELECT	WOH.[Account Administrator]	AS AE
							, WOH.No_						AS WO_No
							, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS UNIT_Days
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
						AND WOH.service_type = 'AUDIO'
						AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
				) T

			) B ON B.WO_No = A.WO_No
	WHERE A.PROD_Days <> B.UNIT_Days

INSERT INTO #TBL_WOL
	SELECT	DISTINCT WOL.[Work Order No_] AS WO_No
			, WOL.No_ AS WOL_No
			, CASE WHEN WOL.No_ LIKE 'HDAY-%' THEN WOL.[No_ Scheduled] * .5 ELSE WOL.[No_ Scheduled] END AS No_Scheduled
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
		INNER JOIN #TBL_UNIT_PROD T ON T.WO_No = WOL.[Work Order No_] COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE WOL.Type = 'CHARGE'
		AND WOL.NO_ LIKE '%DAY%'

IF OBJECT_ID('tempdb..#TBL_RSE') IS NOT NULL
    DROP TABLE #TBL_RSE

CREATE TABLE #TBL_RSE
(
	WO_No	VARCHAR(20)
	, DTE	VARCHAR(10)
	, Screening_Times	VARCHAR(10)
	, Contract_HDay	DEC(10,2)
)

INSERT INTO #TBL_RSE
	SELECT	RSE.[Work Order No_] AS WO_No
			, CONVERT(VARCHAR(10), RSE.Date, 101) AS DTE
			, CONVERT(VARCHAR(5), dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) + ' Hrs' AS Screening_Times
			, dbo.uf_NAV_Contract_DayHours(0.5, WOH.[Customer No_], WOH.[Service Start Date], 1) AS Contract_HDay
	FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
		INNER JOIN #TBL_UNIT_PROD T ON T.WO_No = RSE.[Work Order No_] COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE (RSE.Type = 2 OR (RSE.Type = 1 and WOH.NUT_program = 1))
		AND RSE.Purpose = 'SHIFT'


SELECT	A.AE
		, A.WO_No
		, A.UNIT_PROD_Days
		, C.RSE_Line
		, C.Contract_HDay
		, A.REGION_DEPLOYMENT_PROD_Days
		, B.WOL_Line
FROM #TBL_UNIT_PROD A
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT WO_No
					, STUFF(
							(	SELECT '; ' + WOL_No + ' (' + CONVERT(VARCHAR, No_Scheduled) + ')'
								FROM #TBL_WOL 
								WHERE WO_No = T.WO_No 
								FOR XML PATH('')),1,1,''
							) AS WOL_Line
			FROM #TBL_WOL T	
		) B ON B.WO_No = A.WO_No
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT WO_No
					, STUFF(
							(	SELECT '; ' + DTE + ' (' + Screening_Times + ')'
								FROM #TBL_RSE 
								WHERE WO_No = T.WO_No 
								FOR XML PATH('')),1,1,''
							) AS RSE_Line
					, Contract_HDay
			FROM #TBL_RSE T
		) C ON C.WO_No = A.WO_No
ORDER BY A.AE
		, A.WO_No

