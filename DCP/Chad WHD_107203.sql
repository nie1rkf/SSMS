/*
SELECT	B.Date_Received_DCP
		, COUNT(DISTINCT B.WO_No) AS WO_CT
		, COUNT(B.BATCH_ID)		AS BATCH_CT
		, CONVERT(DEC(10,2), SUM(CASE	WHEN WOH.service_type = 'AUDIO' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(B.WO_No, 'OPEN', NULL, 'NON') ELSE 0 END)) AS AUDIO_Revenue
		, CONVERT(DEC(10,2), SUM(CASE	WHEN WOH.service_type = 'MMP' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) ELSE 0 END)) AS MMP_Revenue
		, CONVERT(DEC(10,2), SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'))) AS CLEARANCE_Revenue
		, CONVERT(DEC(10,2), SUM(CASE	WHEN WOH.service_type = 'PROSVCS' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END)) AS PROSVCS_Revenue
		, CONVERT(DEC(10,2), SUM(CASE	WHEN WOH.service_type = 'DATASVCS' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END)) AS DATASVCS_Revenue
		, CONVERT(DEC(10,2), SUM(CASE	WHEN WOH.service_type IN ('NESS', 'OTHER') THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END)) AS OTHER_Revenue
FROM dbo.BATCH B
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
WHERE Date_Received_DCP = '12/4/2017'
GROUP BY Date_Received_DCP
*/

/*
SELECT	B.Date_Received_DCP
		, M.*
		--, Q.*
--select q.*
--INTO #TBL_TEMP1
FROM dbo.BATCH B
	INNER JOIN
		(
			SELECT Event_ID AS WO_No
					, Batch_ID
					, Table_Ref
					, DATEADD(DAY, 6, Rules_Date) AS Mail_Date
					, COUNT(*) AS CT
			FROM dbo.EXM_QCRulesLastRun
			WHERE Mail_Date IS NULL
			GROUP BY Event_ID
					, Batch_ID
					, Table_Ref
					, DATEADD(DAY, 6, Rules_Date)
		) M ON M.WO_No = B.WO_No
			--AND M.Batch_ID = B.BATCH_ID
	--INNER JOIN
	--	(
	--		SELECT Event_ID AS WO_No
	--				, Batch_ID
	--				, Table_Ref
	--				, Mail_Date
	--				, COUNT(*) AS CT
	--		FROM dbo.EXM_QCRulesLastRun
	--		WHERE Mail_Date IS NOT NULL
	--		GROUP BY Event_ID
	--				, Batch_ID
	--				, Table_Ref
	--				, Mail_Date
	--	) Q ON Q.WO_No = M.WO_No
	--		AND Q.Batch_ID = M.BATCH_ID
	--		AND Q.Table_Ref = M.Table_Ref
WHERE YEAR(B.Date_Received_DCP) = 2017
	and month(B.Date_Received_DCP) = 1
--	AND M.CT < q.ct
--	and m.ct < 3
--	and q.ct > 25
--ORDER BY B.WO_No
		--, B.BATCH_ID
*/
/*
--	drop table #TBL_TEMP1

SELECT *
UPDATE Q
SET Q.Mail_Date = T.Mail_Date
FROM dbo.EXM_QCRulesLastRun Q
	INNER JOIN #TBL_TEMP1 T ON T.WO_No = Q.Event_ID
							AND T.Batch_ID = Q.Batch_ID
							and T.Table_Ref = Q.Table_Ref
WHERE Q.Mail_Date IS NULL
ORDER BY Q.Event_ID, Q.Batch_ID
*/
/*
SELECT	B.Date_Received_DCP
		, B.WO_No AS WO_No
		, CONVERT(DEC(10,2), CASE	WHEN WOH.service_type = 'AUDIO' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(B.WO_No, 'OPEN', NULL, 'NON') ELSE 0 END) AS AUDIO_Revenue
		, CONVERT(DEC(10,2), CASE	WHEN WOH.service_type = 'MMP' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) ELSE 0 END) AS MMP_Revenue
		, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR')) AS CLEARANCE_Revenue
		, CONVERT(DEC(10,2), CASE	WHEN WOH.service_type = 'DATASVCS' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END) AS DATASVCS_Revenue
		, CONVERT(DEC(10,2), CASE	WHEN WOH.service_type IN ('PROSVCS', 'NESS', 'OTHER') THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END) AS OTHER_Revenue
FROM dbo.BATCH B
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN
		(
			SELECT DISTINCT Event_ID AS WO_No
					, Batch_ID
			FROM dbo.EXM_QCRulesLastRun
			WHERE Mail_Date IS NULL
		) Q ON Q.WO_No = B.WO_No
			AND Q.Batch_ID = B.BATCH_ID

WHERE YEAR(Date_Received_DCP) = 2017
--and month(B.Date_Received_DCP) = 1
ORDER BY Date_Received_DCP
*/

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 11, 0)
SET @PARM_STOP	= CONVERT(DATETIME, EOMONTH(GETDATE()))

--SELECT @PARM_START, @PARM_STOP


IF OBJECT_ID('tempdb..#TBL_MAILDATES') IS NOT NULL
    DROP TABLE #TBL_MAILDATES

CREATE TABLE #TBL_MAILDATES
(
	WO_No				VARCHAR(20)
	, Date_Received_DCP	DATETIME
	, MAIL_DATE			DATETIME
	, NOT_MAIL			INT
	, MAIL_PARTIAL		INT
	, MAIL_COMPLETE		INT
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	WO_No				VARCHAR(20)
	, WE_Received_DCP	DATETIME
	, Date_Received_DCP	DATETIME
	, WE_MAIL_DATE		DATETIME
	, MAIL_DATE			DATETIME
	, NOT_MAIL			INT
	, MAIL_PARTIAL		INT
	, MAIL_COMPLETE		INT
	, AUDIO_Revenue		DEC(10,1)
	, MMP_Revenue		DEC(10,1)
	, CLEARANCE_Revenue	DEC(10,1)
	, DATASVCS_Revenue	DEC(10,1)
	, OTHER_Revenue		DEC(10,1)
)

INSERT INTO #TBL_MAILDATES
	SELECT	WO_No
			, MIN(Date_Received_DCP) AS Date_Received_DCP
			, MAIL_DATE
			, NULL AS NOT_MAIL
			, NULL AS MAIL_PARTIAL
			, NULL AS MAIL_COMPLETE
	FROM
	(
		SELECT	B.WO_No
				, CONVERT(DATETIME, CONVERT(DATE, MIN(B.Date_Received_DCP))) AS Date_Received_DCP
				, CONVERT(DATETIME, CONVERT(DATE, MAX(Q.MAIL_DATE))) AS MAIL_DATE
		FROM dbo.BATCH B
			INNER JOIN dbo.EXM_QCRulesLastRun Q ON Q.Event_ID = B.WO_No
											AND Q.BATCH_ID = B.BATCH_ID
		WHERE B.Date_Received_DCP BETWEEN @PARM_START AND @PARM_STOP
			AND Q.Mail_Date IS NOT NULL
		GROUP BY B.WO_No

		UNION ALL
		SELECT	B.WO_No
				, CONVERT(DATETIME, CONVERT(DATE, MIN(B.Date_Received_DCP))) AS Date_Received_DCP
				, NULL AS MAIL_DATE
		FROM dbo.BATCH B
			INNER JOIN dbo.EXM_QCRulesLastRun Q ON Q.Event_ID = B.WO_No
											AND Q.BATCH_ID = B.BATCH_ID
		WHERE B.Date_Received_DCP BETWEEN @PARM_START AND @PARM_STOP
			AND Q.Mail_Date IS NULL
		GROUP BY B.WO_No
	) T
	GROUP BY WO_No
			, MAIL_DATE

UPDATE A
SET A.MAIL_PARTIAL = CASE WHEN B.WO_No IS NULL THEN 0 ELSE 1 END 
FROM #TBL_MAILDATES A
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, COUNT(*) AS CT
			FROM #TBL_MAILDATES
			GROUP BY WO_No 
			HAVING COUNT(*) > 1
		) B ON B.WO_No = A.WO_No

UPDATE #TBL_MAILDATES
SET MAIL_COMPLETE = CASE WHEN MAIL_PARTIAL = 0 AND MAIL_DATE IS NOT NULL THEN 1 ELSE 0 END
	, NOT_MAIL = CASE WHEN MAIL_PARTIAL = 0 AND MAIL_DATE IS NULL THEN 1 ELSE 0 END


TRUNCATE TABLE MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out

INSERT INTO MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(Date_Received_DCP) AS Period_Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Date_Received_DCP) AS Period
			, WO_No
			, DATEADD(DAY, 7 - DATEPART(WEEKDAY, Date_Received_DCP), Date_Received_DCP) AS WE_Received_DCP
			, Date_Received_DCP
			, COALESCE(DATEADD(DAY, 7 - DATEPART(WEEKDAY, MAIL_DATE), MAIL_DATE), DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))) AS WE_MAIL_DATE	
			, COALESCE(MAIL_DATE, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AS MAIL_DATE
			, NOT_MAIL			
			, MAIL_PARTIAL		
			, MAIL_COMPLETE		
			, CONVERT(DEC(10,2), SUM(CASE WHEN WOH.service_type = 'AUDIO' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(B.WO_No, 'OPEN', NULL, 'NON') ELSE 0 END)) AS AUDIO_Revenue
			, CONVERT(DEC(10,2), SUM(CASE WHEN WOH.service_type = 'MMP' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) ELSE 0 END)) AS MMP_Revenue
			, CONVERT(DEC(10,2), SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'))) AS CLEARANCE_Revenue
			, CONVERT(DEC(10,2), SUM(CASE WHEN WOH.service_type = 'DATASVCS' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END)) AS DATASVCS_Revenue
			, CONVERT(DEC(10,2), SUM(CASE WHEN WOH.service_type IN ('PROSVCS', 'NESS', 'OTHER') THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END)) AS OTHER_Revenue
	FROM #TBL_MAILDATES B
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
	WHERE ((MAIL_DATE IS NOT NULL AND (MAIL_PARTIAL = 1 OR MAIL_COMPLETE = 1))
		OR (MAIL_DATE IS NULL AND NOT_MAIL = 1))
	GROUP BY WO_No
			, DATEADD(DAY, 7 - DATEPART(WEEKDAY, Date_Received_DCP), Date_Received_DCP)
			, Date_Received_DCP
			, COALESCE(DATEADD(DAY, 7 - DATEPART(WEEKDAY, MAIL_DATE), MAIL_DATE), DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
			, COALESCE(MAIL_DATE, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
			, NOT_MAIL			
			, MAIL_PARTIAL		
			, MAIL_COMPLETE		
	ORDER BY WE_Received_DCP

select * from  MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out ORDER BY WE_Received_DCP DESC
/*

select	DISTINCT A.Event_ID
		, A.Table_Ref
		, A.Batch_ID
from dbo.EXM_QCRulesLastRun A
	INNER JOIN #TBL_MAILDATES B ON B.WO_No = A.Event_ID
								AND B.MAIL_PARTIAL = 1
WHERE A.Mail_Date IS NULL


SELECT	A.Event_ID AS WO_No
		, A.Table_Ref
		--, A.Batch_ID
		, C.Date_Received_DCP
		, SUM(CASE WHEN A.Mail_Date IS NOT NULL THEN 1 ELSE 0 END) AS MAIL_COMPLETED
		, SUM(CASE WHEN A.Mail_Date IS NULL THEN 1 ELSE 0 END) AS NOT_MAILED
from dbo.EXM_QCRulesLastRun A
	INNER JOIN 
		(
			SELECT WO_No
					, MIN(Date_Received_DCP) AS Date_Received_DCP
			FROM dbo.BATCH
			GROUP BY WO_No
		) C ON C.WO_No = A.Event_ID
	INNER JOIN 
		(
			SELECT DISTINCT WO_No
			FROM #TBL_MAILDATES 
			WHERE MAIL_PARTIAL = 1
		) B ON B.WO_No = A.Event_ID
WHERE MONTH(C.Date_Received_DCP) = 9
GROUP BY A.Event_ID
		, A.Table_Ref
		--, A.Batch_ID
		, C.Date_Received_DCP
ORDER BY A.Event_ID --, A.Batch_ID

SELECT * FROM #TBL_MAILDATES WHERE WO_No = '375342'

SELECT * FROM EXM_QCRulesLastRun WHERE Event_ID = '375342'

--select * from BATCH where BATCH_ID = '4438805'
*/
/*
SELECT	Date_Received_DCP
		, DATEADD(DAY, 7 - DATEPART(WEEKDAY, Date_Received_DCP), Date_Received_DCP) AS WE
		, SUM(AUDIO_Revenue)		AS AUDIO_Revenue
		, SUM(MMP_Revenue)			AS MMP_Revenue
		, SUM(CLEARANCE_Revenue)	AS CLEARANCE_Revenue	
		, SUM(DATASVCS_Revenue)		AS DATASVCS_Revenue
		, SUM(OTHER_Revenue)		AS OTHER_Revenue
		, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) + SUM(OTHER_Revenue) AS TOTAL_Revenue
FROM #TBL_FINAL
WHERE Date_Received_DCP = CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, -1, GETDATE())))
GROUP BY Date_Received_DCP


SELECT	MAIL_DATE
		, SUM(AUDIO_Revenue)		AS AUDIO_Revenue
		, SUM(MMP_Revenue)			AS MMP_Revenue
		, SUM(CLEARANCE_Revenue)	AS CLEARANCE_Revenue	
		, SUM(DATASVCS_Revenue)		AS DATASVCS_Revenue
		, SUM(OTHER_Revenue)		AS OTHER_Revenue
		, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) + SUM(OTHER_Revenue) AS TOTAL_Revenue
FROM #TBL_FINAL
WHERE MAIL_DATE between '12/17/2017' and '12/19/2017'
GROUP BY MAIL_DATE

SELECT	 'NOT_MAIL'					AS MAIL_CATEGORY
		, SUM(AUDIO_Revenue)		AS AUDIO_Revenue
		, SUM(MMP_Revenue)			AS MMP_Revenue
		, SUM(CLEARANCE_Revenue)	AS CLEARANCE_Revenue	
		, SUM(DATASVCS_Revenue)		AS DATASVCS_Revenue
		, SUM(OTHER_Revenue)		AS OTHER_Revenue
		, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) + SUM(OTHER_Revenue) AS TOTAL_Revenue
FROM #TBL_FINAL
WHERE NOT_MAIL = 1

SELECT	'MAIL_PARTIAL'				AS MAIL_CATEGORY
		, SUM(AUDIO_Revenue)		AS AUDIO_Revenue
		, SUM(MMP_Revenue)			AS MMP_Revenue
		, SUM(CLEARANCE_Revenue)	AS CLEARANCE_Revenue	
		, SUM(DATASVCS_Revenue)		AS DATASVCS_Revenue
		, SUM(OTHER_Revenue)		AS OTHER_Revenue
		, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) + SUM(OTHER_Revenue) AS TOTAL_Revenue
FROM #TBL_FINAL
WHERE MAIL_PARTIAL = 1
*/
