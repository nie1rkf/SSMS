--SELECT *
--FROM MIS_Reports.[dbo].[RPR_WO_DailyLog]
--where WO_no = '682000'
--AND date_booked IS NOT NULL
--order by Log_ID

--111755010
--113693547
/*
SELECT *
FROM
(
	SELECT A.*
			, LEAD(A.date_booked) OVER (PARTITION BY A.WO_no ORDER BY A.LOG_ID) AS LEAD_date_booked
	FROM MIS_Reports.[dbo].[RPR_WO_DailyLog] A
	WHERE WO_no IN (

	SELECT A.WO_no
			--, A.date_booked
			--, LEAD(A.date_booked) OVER (PARTITION BY A.WO_no ORDER BY A.LOG_ID) AS LEAD_date_booked
	FROM MIS_Reports.[dbo].[RPR_WO_DailyLog] A
		INNER JOIN
			(
				SELECT WO_no, MIN(LOG_ID) AS MIN_LOGID
				FROM MIS_Reports.[dbo].[RPR_WO_DailyLog]
				where service_type in ('AUDIO', 'AUDIO NT', 'SSO')
					AND service_start BETWEEN '2/1/2026' AND '2/28/2026'
					AND date_booked IS NOT NULL
				GROUP BY WO_no
			) X ON X.MIN_LOGID = A.Log_ID)
	AND date_booked IS NOT NULL
) X
WHERE date_booked <> LEAD_date_booked
ORDER BY WO_no, LOG_ENTRY
*/
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_START'))
DROP TABLE #TBL_START;

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CHANGE'))
DROP TABLE #TBL_CHANGE;

SELECT 'CHANGE' AS Category
		, *
INTO #TBL_CHANGE
FROM
(
	SELECT A.*
			, LAG(A.date_booked) OVER (PARTITION BY A.WO_no ORDER BY A.LOG_ID) AS LEAD_date_booked
	FROM MIS_Reports.[dbo].[RPR_WO_DailyLog] A
	where service_type in ('AUDIO', 'AUDIO NT', 'SSO')
		AND service_start BETWEEN '2/1/2026' AND '2/28/2026'
		AND date_booked IS NOT NULL
) X
WHERE date_booked <> LEAD_date_booked

SELECT	'START' AS Category
		, A.*
		, NULL AS LEAD_date_booked
INTO #TBL_START
FROM MIS_Reports.[dbo].[RPR_WO_DailyLog] A
	INNER JOIN
		(
			SELECT WO_no, MIN(LOG_ID) AS MIN_LOGID
			FROM MIS_Reports.[dbo].[RPR_WO_DailyLog]
			where WO_no IN (SELECT DISTINCT WO_no FROM #TBL_CHANGE)
				AND date_booked IS NOT NULL

			GROUP BY WO_no
		) X ON X.MIN_LOGID = A.Log_ID

SELECT *
FROM #TBL_START
UNION ALL
SELECT *
FROM #TBL_CHANGE
ORDER BY WO_no, LOG_ENTRY


