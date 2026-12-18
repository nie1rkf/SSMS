DECLARE	@PARM_CLIENTID		VARCHAR(12)
DECLARE	@PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE	@PARM_GROUP			VARCHAR(20)

SET @PARM_CLIENTID	= '110543'
SET @PARM_START		= '1/1/2015'
SET @PARM_STOP		= '12/31/2015'
--SET @PARM_GROUP		= 'FACILITY'

IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
    DROP TABLE #TBL_INITIAL

CREATE TABLE #TBL_INITIAL
(
	EMPLOYEE_ID			VARCHAR(25)
	, ORG2_ID			VARCHAR(12)
	, ORG9_ID			VARCHAR(12)
	, INT_EVENT_ID		VARCHAR(20)
	, INT_BATCH_ID		VARCHAR(20)
	, INT_SOURCE		VARCHAR(20)
	, INT_Received_DCP	DATETIME
	, INT_TEST_DATE		DATETIME
	, INT_TEST_TYPE		VARCHAR(10)
	, INT_TEST_DT		DATETIME
	, INT_L_STS			INT
	, INT_R_STS			INT
	, INT_L_PR			INT
	, INT_R_PR			INT
)

IF OBJECT_ID('tempdb..#TBL_VAL') IS NOT NULL
    DROP TABLE #TBL_VAL

CREATE TABLE #TBL_VAL
(
	EMPLOYEE_ID			VARCHAR(25)
	, VT_BATCH_ID		VARCHAR(20)
	, VT_SOURCE			VARCHAR(20)
	, VT_Received_DCP	DATETIME
	, VT_TEST_TYPE		VARCHAR(10)
	, VT_TEST_DT		DATETIME
	, VT_L_STS			INT
	, VT_R_STS			INT
	, VT_L_PR			INT
	, VT_R_PR			INT
)

IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
    DROP TABLE #TBL_RETEST

CREATE TABLE #TBL_RETEST
(
	EMPLOYEE_ID			VARCHAR(25)
	, RT_BATCH_ID		VARCHAR(20)
	, RT_SOURCE			VARCHAR(20)
	, RT_Received_DCP	DATETIME
	, RT_TEST_TYPE		VARCHAR(10)
	, RT_TEST_DT		DATETIME
	, RT_L_STS			INT
	, RT_R_STS			INT
	, RT_L_PR			INT
	, RT_R_PR			INT
)

IF OBJECT_ID('tempdb..#TBL_REVIEWDATE') IS NOT NULL
    DROP TABLE #TBL_REVIEWDATE

CREATE TABLE #TBL_REVIEWDATE
(
	EMPLOYEE_ID			VARCHAR(25)
	, MAX_TEST_DT		DATETIME
	, Last_Review_Date	DATETIME
)

INSERT INTO #TBL_INITIAL
	SELECT	EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, INT_EVENT_ID
			, INT_BATCH_ID
			, INT_SOURCE
			, INT_Received_DCP
			, INT_TEST_DATE
			, INT_TEST_TYPE
			, INT_TEST_DT
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
				, H.ORG2_ID				
				, H.ORG9_ID				
				, COALESCE(WO_No, 'B' + H.BATCH_ID) AS INT_EVENT_ID	
				, H.BATCH_ID				AS INT_BATCH_ID
				, B.Source_Type				AS INT_SOURCE	
				, B.Date_Received_DCP		AS INT_Received_DCP	
				, H.TEST_DATE				AS INT_TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
				, H.TEST_TYPE				AS INT_TEST_TYPE
				, Left_STS					AS INT_L_STS		
				, Right_STS					AS INT_R_STS		
				, Left_PR					AS INT_L_PR		
				, Right_PR					AS INT_R_PR
	FROM dbo.HEARING H
		INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	WHERE H.ORG2_ID = @PARM_CLIENTID
		--AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
		--	OR (COALESCE(H.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
		AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND (EH.Left_STS = 1 OR EH.Right_STS = 1)
		--AND TEST_TYPE IN ('B','P','A','H','T','O','R')
		AND H.TEST_TYPE = 'A'
	) T
	WHERE ROWNO = 1

--SELECT * FROM #TBL_INITIAL

INSERT INTO #TBL_VAL
	SELECT	EMPLOYEE_ID
			, VT_BATCH_ID
			, VT_SOURCE
			, VT_Received_DCP
			, VT_TEST_TYPE
			, VT_TEST_DT
			, VT_L_STS
			, VT_R_STS
			, VT_L_PR
			, VT_R_PR
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, H.BATCH_ID				AS VT_BATCH_ID
				, B.Source_Type				AS VT_SOURCE
				, B.Date_Received_DCP		AS VT_Received_DCP
				, H.TEST_TYPE				AS VT_TEST_TYPE
				, H.TEST_DATE + H.TEST_TIME AS VT_TEST_DT
				, Left_STS					AS VT_L_STS
				, Right_STS					AS VT_R_STS
				, Left_PR					AS VT_L_PR
				, Right_PR					AS VT_R_PR
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE	H.TEST_TYPE IN ('V')
			AND H.TEST_DATE + H.TEST_TIME BETWEEN T.INT_TEST_DT AND DATEADD(HH, 24, T.INT_TEST_DT)
	) T
	WHERE ROWNO = 1

--SELECT * FROM #TBL_VAL

INSERT INTO #TBL_RETEST
	SELECT	EMPLOYEE_ID
			, RT_BATCH_ID
			, RT_SOURCE
			, RT_Received_DCP
			, RT_TEST_TYPE
			, RT_TEST_DT
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, H.BATCH_ID				AS RT_BATCH_ID
				, B.Source_Type				AS RT_SOURCE
				, B.Date_Received_DCP		AS RT_Received_DCP
				, H.TEST_TYPE				AS RT_TEST_TYPE
				, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
				, EH.Left_STS				AS RT_L_STS
				, EH.Right_STS				AS RT_R_STS
				, EH.Left_PR				AS RT_L_PR
				, EH.Right_PR				AS RT_R_PR
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID	
			LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(VT_TEST_DT, INT_TEST_DT)
			AND H.TEST_DATE <= @PARM_STOP
--			AND TEST_TYPE = 'R'  --  3/18/2013 - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R in the date range to determine the Retest Date and Retest Results. 
--			AND TEST_TYPE IN ('V','R')  --  5/20/2013 - A change in the original criteria to - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R OR TEST TYPE V in the date range to determine the Retest Date and Retest Results. 
--			AND TEST_TYPE NOT IN ('X') -- 5/23/2013 - A change NOW to include any test type as a retest with the exception of "X"
--			AND TEST_TYPE NOT IN ('A', 'B', 'X') -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X) per Cindy
--			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL) -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X)
			AND TEST_TYPE NOT IN ('B', 'X') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
	) T
	WHERE ROWNO = 1

-- If there is no other test in the date range after the initial and/or validation test, get the Retest after the Validation test, 
-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
INSERT INTO #TBL_RETEST
	SELECT	EMPLOYEE_ID
			, RT_BATCH_ID
			, RT_SOURCE
			, RT_Received_DCP
			, RT_TEST_TYPE
			, RT_TEST_DT
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, H.BATCH_ID				AS RT_BATCH_ID
				, B.Source_Type				AS RT_SOURCE
				, B.Date_Received_DCP		AS RT_Received_DCP
				, H.TEST_TYPE				AS RT_TEST_TYPE
				, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
				, Left_STS					AS RT_L_STS
				, Right_STS					AS RT_R_STS
				, Left_PR					AS RT_L_PR
				, Right_PR					AS RT_R_PR
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID	
			LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(VT_TEST_DT, INT_TEST_DT)
			AND H.TEST_DATE + H.TEST_TIME <= COALESCE(DATEADD(M, 13, VT_TEST_DT), DATEADD(M, 13, INT_TEST_DT))
			AND H.TEST_TYPE NOT IN ('X') -- 3/18/2013 - If there are no test types R subsequent to the initial test date, look for the last test 13 months out from the initial test date – this date will be the Retest Date
			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL)
	) T
	WHERE ROWNO = 1
		AND EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID FROM #TBL_RETEST)

--SELECT * FROM #TBL_RETEST

INSERT INTO #TBL_REVIEWDATE
	SELECT	X.EMPLOYEE_ID
			, X.MAX_TEST_DT
			, CONVERT(DATE, MAX(MRF.Review_Date)) AS Last_Review_Date
	FROM
	(
		SELECT	 EMPLOYEE_ID	
				, MAX(TEST_DT) AS MAX_TEST_DT
		FROM
		(
			SELECT	EMPLOYEE_ID, INT_TEST_DT AS TEST_DT
			FROM #TBL_INITIAL
			UNION ALL
			SELECT	EMPLOYEE_ID, VT_TEST_DT AS TEST_DT
			FROM #TBL_VAL
			UNION ALL
			SELECT	EMPLOYEE_ID, RT_TEST_DT AS TEST_DT
			FROM #TBL_RETEST
		) T
		GROUP BY EMPLOYEE_ID
	) X
		LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Employee_ID = X.EMPLOYEE_ID
														AND MRF.Test_Date + MRF.Test_Time = X.MAX_TEST_DT
														AND MRF.Review_Category_ID = 15
														AND MRF.REVIEW_ACTION = 2 
														AND MRF.REVIEW_STATUS = 2
	GROUP BY X.EMPLOYEE_ID
			, X.MAX_TEST_DT

--SELECT * FROM #TBL_REVIEWDATE

SELECT	IT.ORG2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, IT.ORG9_ID
		, O9.ORG_NAME AS ORG9_NAME
		, IT.EMPLOYEE_ID
		, O9.USE_ID
		, CASE O9.USE_ID
			WHEN 'EID' THEN SECOND_ID
			WHEN 'GID' THEN SOCIAL_ID	
			WHEN 'NONE' THEN ''
			ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
		, P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') + ', ' + P.FIRST_NAME  AS LNF_NAME
		, INT_EVENT_ID
		, INT_BATCH_ID
		, INT_SOURCE
		, INT_Received_DCP
		, INT_TEST_TYPE
		, INT_TEST_DT
		, INT_L_STS
		, INT_R_STS
		, INT_L_PR
		, INT_R_PR
		, VT_BATCH_ID
		, VT_SOURCE
		, VT_Received_DCP
		, VT_TEST_TYPE
		, VT_TEST_DT
		, VT_L_STS
		, VT_R_STS
		, VT_L_PR
		, VT_R_PR
		, RT_BATCH_ID
		, RT_SOURCE
		, RT_Received_DCP
		, RT_TEST_TYPE
		, RT_TEST_DT
		, RT_L_STS
		, RT_R_STS
		, RT_L_PR
		, RT_R_PR
		, DATEDIFF(d, COALESCE(VT_TEST_DT, INT_TEST_DT), RT_TEST_DT) AS RT_DATEDIFF
		, DATEDIFF(d, RT_TEST_DT, RT_Received_DCP) AS RT_Received_DCP_DATEDIFF
		, RD.Last_Review_Date
		, DATEDIFF(d, COALESCE(RT_Received_DCP, vT_Received_DCP, INT_Received_DCP), RD.Last_Review_Date) AS Last_Review_Date_DATEDIFF
		, CASE WHEN @PARM_GROUP	= 'FACILITY' THEN O9.ORG_NAME END AS GROUP_BY
FROM #TBL_INITIAL IT
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = IT.EMPLOYEE_ID
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = IT.ORG2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = IT.ORG9_ID
	LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID 
	LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID 
	LEFT OUTER JOIN #TBL_REVIEWDATE RD ON RD.EMPLOYEE_ID = IT.EMPLOYEE_ID
--WHERE IT.EMPLOYEE_ID = '1016798'
ORDER BY CASE WHEN @PARM_GROUP	= 'FACILITY' THEN O9.ORG_NAME END
		, P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') + ', ' + P.FIRST_NAME

/*
select	h.employee_id
		, H.ORG2_ID
		, H.ORG9_ID
		, h.test_date + h.test_time as test_date_time
		, test_type
		, Left_STS
		, Right_STS
		, Left_PR 
		, Right_PR
		, Left_10dB_Baseline
		, Left_10dB_Baseline_Age_Corr
		, Left_10dB_BL_DateTime
		, Left_25dB_Baseline
		, Left_25dB_Baseline_Age_Corr
		, Left_25dB_BL_DateTime
		, Right_10dB_Baseline
		, Right_10dB_Baseline_Age_Corr
		, Right_10dB_BL_DateTime
		, Right_10dB_BL_Revision_Date
		, Right_25dB_Baseline
		, Right_25dB_Baseline_Age_Corr
		, Right_25dB_BL_DateTime
		, Right_25dB_BL_Revision_Date
		, Age_Correction_Applied
		, H.*
FROM	dbo.HEARING H
	INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
									AND	EH.TEST_DATE = H.TEST_DATE
									AND EH.TEST_TIME = H.TEST_TIME
WHERE h.employee_id = '1016798'
	and h.test_date > '1/1/2014'

*/
