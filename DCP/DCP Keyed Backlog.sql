--================================================================================================================
-- XM_DataPipe
--================================================================================================================

DECLARE @PARM_PERIOD_STOP	DATETIME
DECLARE @PARM_UNIT	INT

SET @PARM_PERIOD_STOP	= '2015-12-26 00:00:00.000'
SET @PARM_UNIT = 1


DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = MIS_Reports.dbo.uf_NAV_AccountingPeriodStart(DATEADD(MONTH, DATEDIFF(MONTH, 0, @PARM_PERIOD_STOP) - 3, 0))
SET @PARM_STOP = @PARM_PERIOD_STOP

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TEST_CATEGORY	VARCHAR(20)
	, YR			INT
	, MON			INT
	, WO_No			VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, Source_Type	VARCHAR(20)
	, TEST_CT		INT
)

INSERT INTO #TBL_TEMP
	SELECT	'Blood' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.Blood_Sample_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.BLOODSAMPLE
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.BLOODSAMPLE
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.Blood_Sample_Tests_Expected, 0) > 0 AND COALESCE(B.Blood_Sample_Tests_Imported, 0) = 0 AND B.Blood_Sample_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'CVisit' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.Clinic_Visit_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.CVISIT
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.CVISIT
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.Clinic_Visit_Tests_Expected, 0) > 0 AND COALESCE(B.Clinic_Visit_Tests_Imported, 0) = 0 AND B.Clinic_Visit_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'ECG' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.ECG_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.ECG
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.ECG
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.ECG_Tests_Expected, 0) > 0 AND COALESCE(B.ECG_Tests_Imported, 0) = 0 AND B.ECG_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'Hearing' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.Hearing_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.HEARING
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.HEARING
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND B.Source_Type <> 'UNIT'
		AND (COALESCE(B.Hearing_Total_Participants, 0) > 0 AND COALESCE(B.Hearing_Tests_Expected, 0) > 0 AND COALESCE(B.Hearing_Tests_Imported, 0) = 0 AND B.Hearing_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'ILOX' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.ILOX_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.ILOX
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.ILOX
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.ILOX_Tests_Expected, 0) > 0 AND COALESCE(B.ILOX_Tests_Imported, 0) = 0 AND B.ILOX_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'Questionnaire' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.QUESTIONNAIRE_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.QUESTIONNAIRE
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.QUESTIONNAIRE
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.QUESTIONNAIRE_Tests_Expected, 0) > 0 AND COALESCE(B.QUESTIONNAIRE_Tests_Imported, 0) = 0 AND B.QUESTIONNAIRE_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'RespFit' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.RESPFIT_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.RESPFIT
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.RESPFIT
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.RESPFIT_Tests_Expected, 0) > 0 AND COALESCE(B.RESPFIT_Tests_Imported, 0) = 0 AND B.RESPFIT_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'Spirometry' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.SPIROMETRY_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.SPIROMETRY
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.SPIROMETRY
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.SPIROMETRY_Tests_Expected, 0) > 0 AND COALESCE(B.SPIROMETRY_Tests_Imported, 0) = 0 AND B.SPIROMETRY_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'Urine' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.Urine_Sample_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.URINESAMPLE
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.URINESAMPLE
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.Urine_Sample_Tests_Expected, 0) > 0 AND COALESCE(B.Urine_Sample_Tests_Imported, 0) = 0 AND B.Urine_Sample_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'Vision' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.VISION_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.VISION
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.VISION
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.VISION_Tests_Expected, 0) > 0 AND COALESCE(B.VISION_Tests_Imported, 0) = 0 AND B.VISION_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'XRAY' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.XRAY_Tests_Expected AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.XRAY
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.XRAY
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 AND COALESCE(B.XRAY_Tests_Expected, 0) > 0 AND COALESCE(B.XRAY_Tests_Imported, 0) = 0 AND B.XRAY_Tests_Keyed IS NULL)
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

	UNION ALL
	SELECT	'Clearance' AS TEST_CATEGORY
			, YEAR(B.Start) AS YR
			, MONTH(B.Start) AS MON
			, B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, COALESCE(B.Resp_Clearance_Tests_Expected, B.Other_Clearance_Tests_Expected, 0) AS TEST_CT
	FROM dbo.BATCH B
		LEFT OUTER JOIN 
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS X_CT
				FROM dbo.EXM_Clearance
				GROUP BY BATCH_ID
			)  X ON X.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN  
			(
				SELECT	BATCH_ID
						, COUNT(EMPLOYEE_ID) AS D_CT
				FROM DataPipe_Deleted.dbo.EXM_Clearance
				GROUP BY BATCH_ID
			)  D ON D.BATCH_ID = B.BATCH_ID
	WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND B.Company_No <> '100882'
		AND ((B.Source_Type <> 'UNIT' AND @PARM_UNIT = 0) OR @PARM_UNIT = 1)
		AND (COALESCE(B.MMP_Total_Participants, 0) > 0 
			AND COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0) > 0 
			AND COALESCE(B.Resp_Clearance_Tests_Imported, 0) + COALESCE(B.Other_Clearance_Tests_Imported, 0) = 0 
			AND (B.Resp_Clearance_Tests_Keyed IS NULL or B.Other_Clearance_Tests_Keyed IS NULL))
		AND COALESCE(X.X_CT, 0) = 0
		AND COALESCE(D.D_CT, 0) = 0

SELECT Source_Type_SORT
		, Source_Type
		, TEST_CATEGORY
		, YR
		, MON
		, BATCH_CT
		, TEST_CT
		, RPR_Revenue
FROM
(
	SELECT	CASE Source_Type
				WHEN 'UNIT'		THEN 1
				WHEN 'CLINIC'	THEN 2
				WHEN 'CLIENT'	THEN 3
				WHEN '3RD_PARTY'THEN 4
				WHEN 'ONLINE'	THEN 5
				WHEN 'OTHER'	THEN 6 END AS Source_Type_SORT
			, Source_Type
			, TEST_CATEGORY
			, YR
			, MON
			, SUM(BATCH_CT) AS BATCH_CT
			, SUM(TEST_CT) AS TEST_CT
			, SUM(RPR_Revenue) AS RPR_Revenue
	FROM
	(
		SELECT	T1.TEST_CATEGORY
				, T1.YR
				, T1.MON
				, T1.Source_Type
				, COUNT(T1.BATCH_ID) AS BATCH_CT
				, SUM(T1.TEST_CT) AS TEST_CT
				, T2.RPR_Revenue
		FROM #TBL_TEMP T1
			INNER JOIN
				(
					SELECT	DISTINCT T.WO_No
							, T.YR
							, T.MON
							, T.TEST_CATEGORY
							, R.RPR_Revenue / R.TEST_CATEGORY_CT AS RPR_Revenue
					FROM #TBL_TEMP T
						INNER JOIN
							(
								SELECT	WO_No
										, COUNT(DISTINCT TEST_CATEGORY) AS TEST_CATEGORY_CT
										, CONVERT(INT, ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO_No, 0, 0), 0)) AS RPR_Revenue
								FROM #TBL_TEMP
								GROUP BY WO_No
							) R ON R.WO_No = T.WO_No
			) T2 ON T2.TEST_CATEGORY = T1.TEST_CATEGORY
				AND T2.WO_No = T1.WO_No
		GROUP BY T1.TEST_CATEGORY
				, T1.YR
				, T1.MON
				, T1.Source_Type
				, T2.RPR_Revenue
	) X
	GROUP BY Source_Type
			, TEST_CATEGORY
			, YR
			, MON

	UNION ALL
	SELECT	0 AS Source_Type_SORT
			, 'All' AS Source_Type
			, TEST_CATEGORY
			, YR
			, MON
			, SUM(BATCH_CT) AS BATCH_CT
			, SUM(TEST_CT) AS TEST_CT
			, SUM(RPR_Revenue) AS RPR_Revenue
	FROM
	(
		SELECT	T1.TEST_CATEGORY
				, T1.YR
				, T1.MON
				, T1.Source_Type
				, COUNT(T1.BATCH_ID) AS BATCH_CT
				, SUM(T1.TEST_CT) AS TEST_CT
				, T2.RPR_Revenue
		FROM #TBL_TEMP T1
			INNER JOIN
				(
					SELECT	DISTINCT T.WO_No
							, T.YR
							, T.MON
							, T.TEST_CATEGORY
							, R.RPR_Revenue / R.TEST_CATEGORY_CT AS RPR_Revenue
					FROM #TBL_TEMP T
						INNER JOIN
							(
								SELECT	WO_No
										, COUNT(DISTINCT TEST_CATEGORY) AS TEST_CATEGORY_CT
										, CONVERT(INT, ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO_No, 0, 0), 0)) AS RPR_Revenue
								FROM #TBL_TEMP
								GROUP BY WO_No
							) R ON R.WO_No = T.WO_No
			) T2 ON T2.TEST_CATEGORY = T1.TEST_CATEGORY
				AND T2.WO_No = T1.WO_No
		GROUP BY T1.TEST_CATEGORY
				, T1.YR
				, T1.MON
				, T1.Source_Type
				, T2.RPR_Revenue
	) X
	GROUP BY TEST_CATEGORY
			, YR
			, MON
) F
ORDER BY Source_Type_SORT
		, TEST_CATEGORY
		, YR
		, MON