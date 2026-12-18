USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_WRE_Retest_EmailsToSend]    Script Date: 4/3/2025 7:49:39 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
-- ====================================================================================
-- Author:		RKF
-- Create date: 3/7/2023
-- Description:	Retest and WRE Emails To Send
-- ====================================================================================
-- ====================================================================================
-- Modification: RKF
-- Modified date: 1/14/2024
-- Description:	Only include Amazon in this process
-- ====================================================================================
-- ====================================================================================
-- Modification: RKF
-- Modified date: 4/4/2025
-- Description:	Starting to only include WREs in emails going out
-- ====================================================================================
CREATE PROCEDURE [dbo].[up_WRE_EmailsToSend]

AS
BEGIN
	SET NOCOUNT on
	DECLARE @ReportTo					VARCHAR(800)
			, @Org2Id					VARCHAR(20)
			, @Org2Name					VARCHAR(50)
			, @Org9Id					VARCHAR(20)
			, @Org9Name					VARCHAR(MAX)
			, @ReportToName				VARCHAR(800)
			, @currentBody				VARCHAR(MAX)
			, @emailSubject				VARCHAR(MAX)
			, @emailTemplate			VARCHAR(MAX)
			, @bodyContent				VARCHAR(MAX)
			, @bccRecipients			VARCHAR(800)
			, @notificationEmailSubject VARCHAR(MAX)
			, @CleansedOrg2Name			VARCHAR(MAX)
			, @WhichEmailBodyToUse		INT
			, @emailbodyRecordableShiftOnly	VARCHAR(MAX)
			, @emailbodyRecordableShiftAndWRE	VARCHAR(MAX)
			, @emailbodyWREOnly			VARCHAR(MAX)
			, @PARM_DATE				DATETIME
			, @PARM_START				DATETIME
			, @PARM_STOP				DATETIME

	SET @PARM_DATE		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	-- Set first of the year and the end of the date range for the SFUR report
	SET @PARM_START	= DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_DATE), 0)
	SET @PARM_STOP	= DATEADD(WEEK, -1, DATEADD(DAY, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))

	--SELECT @PARM_DATE, @PARM_START, @PARM_STOP

	--====================================================================================================================================
	-- Start the process to find the WRE email candidates using the SFUR calculations
	--====================================================================================================================================
	PRINT 'Start the process to find the WRE email candidates using the SFUR calculations : ' + CONVERT(VARCHAR(27), GETDATE())
	IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
		DROP TABLE #TBL_INITIAL

	CREATE TABLE #TBL_INITIAL
	(
		MARKER			VARCHAR(5)
		, EMPLOYEE_ID	VARCHAR(25)
		, ORG2_ID		VARCHAR(12)
		, ORG9_ID		VARCHAR(12)
		, REG_AGENCY	VARCHAR(20)
		, WO_No			VARCHAR(20)
		, TEST_DATE		DATETIME
		, INT_TEST_DT	DATETIME
		, INT_TEST_TYPE	VARCHAR(10)
		, INT_L_STS		INT
		, INT_R_STS		INT
		, INT_L_PR		INT
		, INT_R_PR		INT
		, INT_SOURCE	VARCHAR(20)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		INT
	)

	IF OBJECT_ID('tempdb..#TBL_ANNUALS') IS NOT NULL
		DROP TABLE #TBL_ANNUALS

	CREATE TABLE #TBL_ANNUALS
	(
		EMPLOYEE_ID		VARCHAR(25)
		, ORG2_ID		VARCHAR(12)
		, ORG9_ID		VARCHAR(12)
		, REG_AGENCY	VARCHAR(20)
		, WO_No			VARCHAR(20)
		, TEST_DATE		DATETIME
		, INT_TEST_DT	DATETIME
		, INT_TEST_TYPE	VARCHAR(10)
		, INT_L_STS		BIT
		, INT_R_STS		BIT
		, INT_L_PR		BIT
		, INT_R_PR		BIT
		, INT_SOURCE	VARCHAR(20)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		BIT
	)

	IF OBJECT_ID('tempdb..#TBL_VAL') IS NOT NULL
		DROP TABLE #TBL_VAL

	CREATE TABLE #TBL_VAL
	(
		EMPLOYEE_ID		VARCHAR(25)
		, REG_AGENCY	VARCHAR(20)
		, INT_TEST_DT	DATETIME
		, VT_TEST_DT	DATETIME  
		, VT_TEST_TYPE	VARCHAR(10)
		, VT_L_STS		INT
		, VT_R_STS		INT
		, VT_L_PR		INT
		, VT_R_PR		INT
		, VT_SOURCE		VARCHAR(20)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		INT
	)

	IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
		DROP TABLE #TBL_RETEST

	CREATE TABLE #TBL_RETEST
	(
		EMPLOYEE_ID		VARCHAR(25)
		, INT_TEST_DT	DATETIME
		, RT_TEST_DT	DATETIME  
		, RT_TEST_TYPE	VARCHAR(10)
		, RT_L_STS		INT
		, RT_R_STS		INT
		, RT_L_PR		INT
		, RT_R_PR		INT
		, RT_SOURCE		VARCHAR(20)
	)

	IF OBJECT_ID('tempdb..#TBL_FINDINGS') IS NOT NULL
		DROP TABLE #TBL_FINDINGS

	CREATE TABLE #TBL_FINDINGS
	(
		EMPLOYEE_ID				VARCHAR(25)
		, INT_TEST_DT			DATETIME
		, MRI_TEST_DT			DATETIME
		, MRI_TYPE_ID			INT
		, Review_Type_Name		VARCHAR(100)
		, Hearing_Ears_Affected	VARCHAR(5)
	)

	IF OBJECT_ID('tempdb..#TBL_FINDINGS_DELETE') IS NOT NULL
		DROP TABLE #TBL_FINDINGS_DELETE

	CREATE TABLE #TBL_FINDINGS_DELETE
	(
		EMPLOYEE_ID	VARCHAR(25)
	)

	IF OBJECT_ID('tempdb..#TBL_REVIEWDATE') IS NOT NULL
		DROP TABLE #TBL_REVIEWDATE

	CREATE TABLE #TBL_REVIEWDATE
	(
		EMPLOYEE_ID			VARCHAR(25)
		, MAX_TEST_DT		DATETIME
		, Last_Review_Date	DATETIME
	)

	IF OBJECT_ID('tempdb..#TBL_RB_FLAG') IS NOT NULL
		DROP TABLE #TBL_RB_FLAG

	CREATE TABLE #TBL_RB_FLAG
	(
		EMPLOYEE_ID		VARCHAR(25)
		, RB_FLAG		INT
		, RB_FLAG_BOTH	INT
		, RB_FLAG_LEFT	INT
		, RB_FLAG_RIGHT	INT
	)

	IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
		DROP TABLE #TBL_FINAL

	CREATE TABLE #TBL_FINAL
	(
		ORG2_ID					VARCHAR(12)
		, ORG2_NAME				VARCHAR(50)
		, ORG9_ID				VARCHAR(12)
		, ORG9_NAME				VARCHAR(50)
		, WO_No					VARCHAR(20)
		, EMPLOYEE_ID			VARCHAR(25)
		, INT_TEST_DATE			DATETIME
		, VT_TEST_DATE			DATETIME
		, VT_RESULT				VARCHAR(20)
		, RT_TEST_DATE			DATETIME
		, RT_RESULT				VARCHAR(20)
		, Last_Review_Date		DATETIME
		, PENDING_QUEST			INT
	)
	--====================================================================================================================================
	-- List of Clients that will not receive the WRE Emails
	--====================================================================================================================================
	IF OBJECT_ID('tempdb..#TBL_Client_Exceptions') IS NOT NULL
		DROP TABLE #TBL_Client_Exceptions

	CREATE TABLE #TBL_Client_Exceptions
	(
		ORG2_ID		VARCHAR(12)
		, ORG2_NAME	VARCHAR(50)
		, REASON	VARCHAR(50)
	)

	PRINT 'INSERT INTO #TBL_Client_Exceptions: ' + CONVERT(VARCHAR(27), GETDATE())
		--100692 - Ameren, 102293 - Amtrak, 102457 - BNSF, 111016 - Duke, 102154 - Exxon, 203910 - G Hake
		--112151 - Google, 110544	- KCSR, 110522 - Spirit Aero, 100500 - UP, 110390 - CSX, 110511 - KCSR
		--113004 - Dominion Energy, 164579 - American Airlines, 100313 - Owens Corning , 103984 - Tyson, 113020 - Amazon
	INSERT INTO #TBL_Client_Exceptions (ORG2_ID)
		VALUES  ('100692'), ('102293'), ('102457'), ('111016'), ('102154'), ('203910'), ('112151'), ('110544')
				, ('110522'), ('100500'), ('110390'), ('110511'), ('113004'), ('164579'), ('100313'), ('103984'), ('113020')
	
	UPDATE #TBL_Client_Exceptions
	SET REASON = 'Requested' 

	INSERT INTO #TBL_Client_Exceptions (ORG2_ID, REASON)
		SELECT	DISTINCT No_ AS ORG2_ID, Source
		FROM EXM_NAVISION.dbo.Examinetics$Contact
		WHERE Source IN ('ENVIROMED', 'IHI', 'OTG', 'CHR', 'CORE HEALTH', 'DUNSON', 'NJ ASSOC', 'OCCUMED', 'OHD', 'PREMISE', 'PROCARE', 'WC / WORKCARE')
			AND Type = 0

	UPDATE T
	SET T.ORG2_NAME = O.ORG_NAME
	FROM #TBL_Client_Exceptions T
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG2_ID

	-- SELECT * FROM #TBL_Client_Exceptions
	--=============================================================================================================================================================================================
	-- #TBL_INITIAL
	--=============================================================================================================================================================================================
	INSERT INTO #TBL_INITIAL 
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, B.WO_No
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, COALESCE(EH.Left_STS, 0)	AS INT_L_STS		
					, COALESCE(EH.Right_STS, 0) AS INT_R_STS		
					, COALESCE(EH.Left_PR, 0)	AS INT_L_PR		
					, COALESCE(EH.Right_PR, 0)	AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
									AND B.Historical = 0
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
			WHERE H.ORG2_ID NOT IN (SELECT ORG2_ID FROM #TBL_Client_Exceptions)
				AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
				AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
					OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
				AND H.TEST_TYPE IN ('B','P','A','H','T','O','R')
		) T
		WHERE ROWNO = 1

	--	SELECT * FROM #TBL_INITIAL WHERE employee_id = '20718643'

	--=============================================================================================================================================================================================
	-- If there are any TEST_TYPE = 'R' in the Initial Tests, delete any future tests within the date range where TEST_TYPE IN (B, P, A, H, T, O) that show NO STS
	DELETE 
	FROM #TBL_INITIAL
	WHERE EMPLOYEE_ID IN (
		SELECT	DISTINCT EMPLOYEE_ID
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND V.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_DATE + H.TEST_TIME > V.INT_TEST_DT AND H.TEST_DATE < (SELECT MAX(TEST_DATE) FROM #TBL_INITIAL)
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND (EXM.Left_STS = 0 AND EXM.Right_STS = 0)
		) T
		WHERE ROWNO = 1)

	-- If any TEST_TYPE = 'R' in #TBL_INITIAL, then look backward to find the next annual test date to insert into #TBL_INITIAL.
	INSERT INTO #TBL_ANNUALS
		SELECT	EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.REG_AGENCY
					, B.WO_No
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, Left_STS AS INT_L_STS		
					, Right_STS AS INT_R_STS		
					, Left_PR AS INT_L_PR		
					, Right_PR AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND I.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND H.TEST_DATE + H.TEST_TIME < I.INT_TEST_DT
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_ANNUALS WHERE employee_id = '1061035'

	INSERT INTO #TBL_RETEST
		SELECT	I.EMPLOYEE_ID
				, A.INT_TEST_DT	
				, I.INT_TEST_DT		AS RT_TEST_DT
				, I.INT_TEST_TYPE	AS RT_TEST_TYPE
				, I.INT_L_STS		AS RT_L_STS
				, I.INT_R_STS		AS RT_R_STS
				, I.INT_L_PR		AS RT_L_PR
				, I.INT_R_PR		AS RT_R_PR
				, I.INT_SOURCE		AS RT_SOURCE
		FROM #TBL_INITIAL I
			INNER JOIN #TBL_ANNUALS A ON A.EMPLOYEE_ID = I.EMPLOYEE_ID
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.EMPLOYEE_ID
		WHERE I.INT_TEST_TYPE = 'R'
			AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
			AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND H.TEST_TYPE IN ('B','P','A','H','T','O')

	DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

	INSERT INTO #TBL_INITIAL
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, L_10dB
				, L_10dB_Age
				, L_25dB
				, L_25dB_Age
				, R_10dB
				, R_10dB_Age
				, R_25dB
				, R_25dB_Age
				, Age_Corr
		FROM #TBL_ANNUALS

	--	Ticket 64392 
	--	If any TEST_TYPE = 'R' in #TBL_INITIAL, then look foreward to find the next annual test date to insert into #TBL_INITIAL.
	--	In the case there is another SHIFT in future testing within that date range 
	--	This may cause multiple line entries for the individual.
	INSERT INTO #TBL_INITIAL
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.REG_AGENCY
					, B.WO_No
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, EH.Left_STS AS INT_L_STS		
					, EH.Right_STS AS INT_R_STS		
					, EH.Left_PR AS INT_L_PR		
					, EH.Right_PR AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
										AND I.INT_TEST_TYPE = 'R'
			WHERE H.TEST_DATE + H.TEST_TIME BETWEEN @PARM_START AND @PARM_STOP
				AND (EH.Left_STS = 1 OR EH.Right_STS = 1)
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')
		) T
		WHERE ROWNO = 1

	-- Update record to show it already has a Retest associated with it and will not need to find one later
	UPDATE I
	SET MARKER = '*'
	FROM #TBL_INITIAL I
		INNER JOIN #TBL_RETEST R ON R.EMPLOYEE_ID = I.EMPLOYEE_ID
							AND R.INT_TEST_DT = I.INT_TEST_DT

		--SELECT * FROM #TBL_INITIAL WHERE employee_id = '20718643'

	--=============================================================================================================================================================================================
	-- Get Validation test after the initial test
	-- Validation Test are only counted if within 24 hrs of the Initial Test
	INSERT INTO #TBL_VAL
		SELECT	EMPLOYEE_ID
				, REG_AGENCY
				, INT_TEST_DT
				, VT_TEST_DT
				, VT_TEST_TYPE
				, VT_L_STS
				, VT_R_STS
				, VT_L_PR
				, VT_R_PR
				, VT_SOURCE
				, L_10dB	
				, L_10dB_Age
				, L_25dB	
				, L_25dB_Age
				, R_10dB	
				, R_10dB_Age
				, R_25dB	
				, R_25dB_Age
				, Age_Corr	
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, I.REG_AGENCY
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT						AS INT_TEST_DT
					, H.TEST_DATE + H.TEST_TIME			AS VT_TEST_DT
					, H.TEST_TYPE						AS VT_TEST_TYPE
					, EXM.Left_STS						AS VT_L_STS
					, EXM.Right_STS						AS VT_R_STS
					, EXM.Left_PR						AS VT_L_PR
					, EXM.Right_PR						AS VT_R_PR
					, B.Source_Type						AS VT_SOURCE
					, EXM.Left_10dB_Baseline			AS L_10dB
					, EXM.Left_10dB_Baseline_Age_Corr	AS L_10dB_Age
					, EXM.Left_25dB_Baseline			AS L_25dB
					, EXM.Left_25dB_Baseline_Age_Corr	AS L_25dB_Age
					, EXM.Right_10dB_Baseline			AS R_10dB
					, EXM.Right_10dB_Baseline_Age_Corr	AS R_10dB_Age
					, EXM.Right_25dB_Baseline			AS R_25dB
					, EXM.Right_25dB_Baseline_Age_Corr	AS R_25dB_Age
					, EXM.Age_Correction_Applied		AS Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE	H.TEST_TYPE IN ('V')
				AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(HOUR, 24, I.INT_TEST_DT)
		) T
		WHERE ROWNO = 1

		--SELECT * FROM #TBL_VAL WHERE employee_id = '20718643'

	--=============================================================================================================================================================================================
	-- If Test Type = 'R' does not exist
	-- Get Retest after the Validation test, even if the TEST_TYPE <> 'R' but as least 13 months out
	-- Always look at the last test in the date range (other than B or X) 
	INSERT INTO #TBL_RETEST
		SELECT	EMPLOYEE_ID
				, INT_TEST_DT
				, RT_TEST_DT
				, RT_TEST_TYPE
				, RT_L_STS
				, RT_R_STS
				, RT_L_PR
				, RT_R_PR
				, RT_SOURCE
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT
					, V.VT_TEST_DT
					, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
					, H.TEST_TYPE AS RT_TEST_TYPE
					, EXM.Left_STS AS RT_L_STS
					, EXM.Right_STS AS RT_R_STS
					, EXM.Left_PR AS RT_L_PR
					, EXM.Right_PR AS RT_R_PR
					, B.Source_Type AS RT_SOURCE
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
				LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = I.EMPLOYEE_ID
										AND V.INT_TEST_DT = I.INT_TEST_DT
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
				AND H.TEST_DATE <= @PARM_STOP
	--			AND TEST_TYPE = 'R'  --  3/18/2013 - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE IN ('V','R')  --  5/20/2013 - A change in the original criteria to - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R OR TEST TYPE V in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE NOT IN ('X') -- 5/23/2013 - A change NOW to include any test type as a retest with the exception of "X"
	--			AND TEST_TYPE NOT IN ('A', 'B', 'X') -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X) per Cindy
	--			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL) -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X)
				AND H.TEST_TYPE NOT IN ('B', 'X') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1

	 --select * from #TBL_RETEST where EMPLOYEE_ID = '20718643'

	-- If there is no other test in the date range after the initial and/or validation test, get the Retest after the Validation test, 
	-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
	INSERT INTO #TBL_RETEST
		SELECT	EMPLOYEE_ID
				, INT_TEST_DT
				, RT_TEST_DT
				, RT_TEST_TYPE
				, RT_L_STS
				, RT_R_STS
				, RT_L_PR
				, RT_R_PR
				, RT_SOURCE
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT
					, INT_RB_FLAG
					, VT_RB_FLAG
					, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
					, H.TEST_TYPE AS RT_TEST_TYPE
					, Left_STS AS RT_L_STS
					, Right_STS AS RT_R_STS
					, Left_PR AS RT_L_PR
					, Right_PR AS RT_R_PR
					, Source_Type AS RT_SOURCE
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, INT_TEST_DT
								, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
										OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
									THEN 1 END AS INT_RB_FLAG
								, MARKER
						FROM #TBL_INITIAL
					) I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID	
				LEFT OUTER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, VT_TEST_DT
								, VT_L_STS
								, VT_R_STS
								, VT_L_PR
								, VT_R_PR
								, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
										OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
									THEN 1 END AS VT_RB_FLAG
						FROM #TBL_VAL
					) V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
				AND H.TEST_DATE + H.TEST_TIME <= COALESCE(DATEADD(MONTH, 13, V.VT_TEST_DT), DATEADD(MONTH, 13, I.INT_TEST_DT))
				AND H.TEST_TYPE NOT IN ('X') -- 3/18/2013 - If there are no test types R subsequent to the initial test date, look for the last test 13 months out from the initial test date – this date will be the Retest Date
				AND (((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_L_PR = 1 OR V.VT_R_PR = 1) OR V.VT_TEST_DT IS NULL) 
					OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)	-- 2/23/2016 - Per Cassie - If the employee does have a Validation test but there are no Shifts look for RB's in the Initial and Validation tests 
																-- to query for other tests up to 13 months out from the COALESCE(Validation, Initial) dates
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1
			AND EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_RETEST)

	 --select * from #TBL_RETEST where EMPLOYEE_ID = '20718643'

	--=============================================================================================================================================================================================
	-- Get MAX Medical Review Findings
/*
32 - Not Recordable/Reportable based on Examinetics determination
34 - Not recordable/reportable based on outside determination
39 - Workplace Noise Exposure Insufficient to Cause Shift
47 - Not Recordable/Reportable due to audiogram configuration
48 - Work relatedness cannot be ruled out
49 - Recordable/reportable pending additional information
53 - Work relatedness was not ruled out (outside source) 
54 - Recordable Shift Repealed by Baseline Revision
55 - Standard Threshold Shift (STS) Repealed by Baseline Revision
57 - Recordable/reportable pending receipt of retest
58 - Recordable/reportable pending receipt of valid retest
59 - Recordable/reportable pending receipt of workplace noise exposure levels for this employee
60 - Recordable/reportable pending earwax removal and retest for this employee
61 - Recordable/reportable pending receipt of historical hearing test data for this employee
62 - Recordable Shift - Logged
63 - Recordable Shift - Did Not Log
*/
	INSERT INTO #TBL_FINDINGS
		SELECT  MR.EMPLOYEE_ID
				, RF.INT_TEST_DT
				, MAX(MR.TEST_DATE + MR.TEST_TIME) AS TEST_DATETIME
				, MR.Type_ID
				, MRT.Review_Type_Name
				, MIN(MR.Hearing_Ears_Affected) AS Hearing_Ears_Affected
		FROM dbo.EXM_MedicalReviewIssues MR
			INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
			INNER JOIN
				(
					SELECT	 EMPLOYEE_ID	
							, INT_TEST_DT
							, MIN(TEST_DT) AS MIN_TEST_DT
							, MAX(TEST_DT) AS MAX_TEST_DT
					FROM
					(
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, INT_TEST_DT AS TEST_DT
						FROM #TBL_INITIAL
						UNION ALL
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, VT_TEST_DT AS TEST_DT
						FROM #TBL_VAL
						UNION ALL
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, RT_TEST_DT AS TEST_DT
						FROM #TBL_RETEST
					) T
					GROUP BY EMPLOYEE_ID
							, INT_TEST_DT
				) RF ON MR.EMPLOYEE_ID = RF.EMPLOYEE_ID
					AND MR.TEST_DATE + MR.TEST_TIME >= RF.MIN_TEST_DT
					AND MR.TEST_DATE + MR.TEST_TIME <= RF.MAX_TEST_DT
		WHERE MR.review_category_id = 15
			AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53, 57, 58, 59, 60, 61, 62, 63) 
			AND MF.REVIEW_ACTION = 2 
			AND MF.REVIEW_STATUS = 2
		GROUP BY MR.EMPLOYEE_ID
				, RF.INT_TEST_DT
				, MR.Type_ID
				, MRT.Review_Type_Name

	--SELECT * FROM #TBL_FINDINGS WHERE employee_id = '20718643'

	--===========================================================================================================================
	-- RKF - 11/16/2015 - Get the latest Review Date per WHD Ticket 62774
	--===========================================================================================================================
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
															--AND MRF.REVIEW_ACTION = 2		-- (WHD Ticket #115366 - Per Cassie, every employee should have a Last Review Date)
															--AND MRF.REVIEW_STATUS = 2
		GROUP BY X.EMPLOYEE_ID
				, X.MAX_TEST_DT

		--SELECT * FROM #TBL_REVIEWDATE WHERE EMPLOYEE_ID = '20718643'

	-- If there are any tests where Medical Review_Type_ID IN (54, 55) on the same ear as the shift, delete tests and not show on report
	DELETE 
	FROM #TBL_INITIAL
	WHERE EMPLOYEE_ID IN 
		(
			SELECT T.EMPLOYEE_ID
			FROM #TBL_FINDINGS T
				INNER JOIN dbo.EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = T.EMPLOYEE_ID
															AND MRI.TEST_DATE + MRI.TEST_TIME = T.MRI_TEST_DT
															AND MRI.Hearing_Ears_Affected = T.Hearing_Ears_Affected
				INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
			WHERE MRI.Review_Category_ID = 15
				AND MRI.TYPE_ID IN (54, 55)
				AND MRF.REVIEW_ACTION = 2 
				AND MRF.REVIEW_STATUS = 2
		)

	--=============================================================================================================================================================================================
	-- Create a Revised Baseline table to get all the Revised Baselines for all the participants.  Used later in the main query, below.
	INSERT INTO #TBL_RB_FLAG
		SELECT	RB.EMPLOYEE_ID
				, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA') 
								OR (RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA') 
								OR (RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG
				, SUM(CASE WHEN ((((RB.Left_10dB_Baseline = 'RB'  AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
							OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
						AND ((((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
							OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
					THEN 1 ELSE 0 END) AS RB_FLAG_BOTH
				, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG_LEFT
				, SUM(CASE WHEN (((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG_RIGHT
		FROM
		(
			SELECT	EH.EMPLOYEE_ID
					, EH.TEST_DATE + EH.TEST_TIME AS TEST_DATE_TIME
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
					, S.MIN_TEST_DATE_TIME
					, S.MAX_TEST_DATE_TIME
			FROM dbo.EXM_HEARING EH
				INNER JOIN
					(
						SELECT	EMPLOYEE_ID
								, MIN(TEST_DATE_TIME) AS MIN_TEST_DATE_TIME
								, MAX(TEST_DATE_TIME) AS MAX_TEST_DATE_TIME
						FROM
						(
							SELECT	EMPLOYEE_ID		
									, INT_TEST_DT AS TEST_DATE_TIME
							FROM #TBL_INITIAL
							UNION ALL 
							SELECT	EMPLOYEE_ID		
									, VT_TEST_DT  AS TEST_DATE_TIME
							FROM #TBL_VAL
							UNION ALL 
							SELECT	EMPLOYEE_ID		
									, RT_TEST_DT AS TEST_DATE_TIME
							FROM #TBL_RETEST
						) T
						GROUP BY EMPLOYEE_ID
					) S ON S.EMPLOYEE_ID = EH.EMPLOYEE_ID
			WHERE (EH.TEST_DATE + EH.TEST_TIME >= S.MIN_TEST_DATE_TIME
				AND EH.TEST_DATE + EH.TEST_TIME <=S.MAX_TEST_DATE_TIME)
				AND (EH.Left_10dB_BL_Revision_Reason = 'SHIFT'
					OR EH.Left_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
					OR EH.Left_25dB_BL_Revision_Reason = 'SHIFT'
					OR EH.Left_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
					OR EH.Right_10dB_BL_Revision_Reason	= 'SHIFT'
					OR EH.Right_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
					OR EH.Right_25dB_BL_Revision_Reason	= 'SHIFT'
					OR EH.Right_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT')
		) RB
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
		GROUP BY RB.EMPLOYEE_ID

	--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = 20718643

	INSERT INTO #TBL_FINAL
		SELECT	DISTINCT ORG2_ID
				, ORG2_NAME
				, ORG9_ID
				, ORG9_NAME
				, WO_No
				, EMPLOYEE_ID
				, CONVERT(DATETIME, INT_TEST_DT)	AS INT_TEST_DATE
				, CONVERT(DATETIME, VT_TEST_DT)		AS VT_TEST_DATE
				, VT_RESULT_SHORT					AS VT_RESULT
				, CONVERT(DATETIME, RT_TEST_DT)		AS RT_TEST_DATE
				, RT_RESULT_SHORT					AS RT_RESULT
				, Last_Review_Date
				, CASE WHEN (RT_RESULT_SHORT = 'REC' AND RT_TEST_DT IS NOT NULL) 
							AND COALESCE(MRI_TYPE_ID, 0) NOT IN  (32, 34, 39, 47, 49, 57, 58, 59, 60, 61, 62, 63)
							AND QUEST_DATE IS NULL THEN 1 ELSE 0 END AS PENDING_QUEST
		FROM
		(
			SELECT	IT.ORG2_ID
					, O2.ORG_NAME AS ORG2_NAME
					, IT.ORG9_ID
					, O9.ORG_NAME AS ORG9_NAME
					, IT.EMPLOYEE_ID
					, LEFT(LTRIM(RTRIM(LAST_NAME)), 1) + LOWER(RIGHT(LTRIM(RTRIM(LAST_NAME)), LEN(LTRIM(RTRIM(LAST_NAME))) - 1)) + COALESCE(' ' + LTRIM(RTRIM(NICKNAME)), '') + ', ' + LEFT(LTRIM(RTRIM(FIRST_NAME)), 1) + LOWER(RIGHT(LTRIM(RTRIM(FIRST_NAME)), LEN(LTRIM(RTRIM(FIRST_NAME))) - 1))  AS LNF_NAME
					, IT.REG_AGENCY
					, IT.WO_No
					, IT.INT_SOURCE
					, IT.INT_TEST_TYPE
					, IT.INT_TEST_DT	
					, IT.INT_L_STS
					, IT.INT_R_STS
					, IT.INT_L_PR
					, IT.INT_R_PR
					, VT.VT_SOURCE
					, VT.VT_TEST_TYPE
					, VT.VT_TEST_DT
					, VT.VT_L_STS
					, VT.VT_R_STS
					, VT.VT_L_PR
					, VT.VT_R_PR
					, RT.RT_SOURCE
					, RT.RT_TEST_TYPE
					, RT.RT_TEST_DT
					, RT.RT_L_STS
					, RT.RT_R_STS
					, RT.RT_L_PR
					, RT.RT_R_PR
					, F.MRI_TYPE_ID
					, F.Review_Type_Name
					, F.Hearing_Ears_Affected
					, EVAL.QUEST_DATE
					, COALESCE(RB.RB_FLAG, 0) AS RB_FLAG
					, COALESCE(RB.RB_FLAG_BOTH, 0) AS RB_FLAG_BOTH
					, COALESCE(RB.RB_FLAG_LEFT, 0) AS RB_FLAG_LEFT
					, COALESCE(RB.RB_FLAG_RIGHT, 0) AS RB_FLAG_RIGHT

					, CASE -- 'STS Only - Repealed By Validation'
						WHEN ((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) 
								AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'STS_REP'

						-- 'STS Only - Confirmed By Validation'
						-- 'STS Only - Test Not Done By Examinetics'
						-- 'STS Only - Validation Not Conducted'
						WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
								OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT'))
							THEN 'STS'

						-- 'Recordable - Repealed By Validation'
						WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'REC_REP'
				
						-- 'Recordable - Confirmed By Validation'
						-- 'Recordable - Test Not Done By Examinetics'
						-- 'Recordable - Validation Not Conducted'
						WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') )
							THEN 'REC'
						END AS VT_RESULT_SHORT

					, CASE WHEN (VT_L_PR = 1 AND VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL) 
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
							THEN 'Both Ears'
							WHEN VT_L_PR = 1
								OR (INT_L_PR = 1 AND VT_TEST_DT IS NULL) 
								OR (INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) 
							THEN 'Left Ear' 
							WHEN VT_R_PR = 1
								OR (INT_R_PR = 1 AND VT_TEST_DT IS NULL) 
								OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) 
							THEN 'Right Ear' END AS VT_REC_EARS

					, CASE --'STS Only - Repealed By Validation'
						WHEN ((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) 
								AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'STS Only - Repealed By Validation'

						-- 'STS Only - Confirmed By Validation'
						WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
								OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
							THEN 'STS Only - Confirmed By Validation'

						--'STS Only - Test Not Done By Examinetics'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT')
							THEN 'STS Only - Test Not Done By Examinetics'

						-- 'STS Only - Validation Not Conducted'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT')
							THEN 'STS Only - Validation Not Conducted'

						-- 'Recordable - Repealed By Validation'
						WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'Recordable - Repealed By Validation'
				
						-- 'Recordable - Confirmed By Validation'
						WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							THEN 'Recordable - Confirmed By Validation'

						-- 'Recordable - Test Not Done By Examinetics'
						WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT') 
							THEN 'Recordable - Test Not Done By Examinetics'
	
						-- 'Recordable - Validation Not Conducted'
						WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') 
							THEN 'Recordable - Validation Not Conducted' 
						END AS VT_RESULT
			
					, CASE -- 'STS Only - Repealed By Retest'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG, 0) = 0)
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'STS_REP' 

						-- 'STS Only - Confirmed By Retest'
						WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
								OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
							THEN 'STS'

						-- 'Recordable - Repealed By Retest'
						WHEN ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)) AND VT_TEST_DT IS NULL)
							THEN 'REC_REP'

						-- 'Recordable - Confirmed By Retest'
						WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
								OR (((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
								OR (((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
							THEN 'REC'

						-- 'Not Needed'
						WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'NA'
						END AS RT_RESULT_SHORT

					, CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
								OR ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND RT_R_PR = 1)
								OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND RT_TEST_DT IS NULL)
								OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND RT_TEST_DT IS NULL)
								OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
						THEN 'Both Ears' 
						WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
								OR (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0)
								OR ((VT_L_PR = 1  ) AND RT_TEST_DT IS NULL)
								OR ((VT_L_PR = 1  ) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND RT_TEST_DT IS NULL)
								OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_PR = 1 ) AND VT_L_PR = 1 AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
						THEN 'Left Ear' 
						WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
								OR (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)
								OR ((VT_R_PR = 1  ) AND RT_TEST_DT IS NULL)
								OR ((VT_R_PR = 1  ) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND RT_TEST_DT IS NULL)
								OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_PR = 1 ) AND VT_R_PR = 1 AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
						THEN 'Right Ear' END AS RT_REC_EARS
							
					, CASE -- 'STS Only - Repealed By Retest'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG, 0) = 0)
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'STS Only - Repealed By Retest' 

						-- 'STS Only - Confirmed By Retest'
						WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
							OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
							THEN 'STS Only - Confirmed By Retest'

						-- 'Recordable - Repealed By Retest'
						WHEN ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)) AND VT_TEST_DT IS NULL)
							THEN 'Recordable - Repealed By Retest'

						-- 'Recordable - Confirmed By Retest'
						WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
								OR (((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
								OR (((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
							THEN 'Recordable - Confirmed By Retest'

						-- 'Not Needed'
						WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'Not Needed'
							END AS RT_RESULT

					, F.MRI_TEST_DT
					, RD.Last_Review_Date
			FROM #TBL_INITIAL IT
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = IT.EMPLOYEE_ID
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = IT.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = IT.ORG9_ID
				INNER JOIN #TBL_REVIEWDATE RD ON RD.EMPLOYEE_ID = IT.EMPLOYEE_ID
				LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
				LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
												AND VT.INT_TEST_DT = IT.INT_TEST_DT
				LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID
												AND RT.INT_TEST_DT = IT.INT_TEST_DT
				LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
												AND F.INT_TEST_DT = IT.INT_TEST_DT
				LEFT OUTER JOIN
					(
						SELECT EX.EMPLOYEE_ID
							, MAX(Date_Work_Relatedness_Evaluation_Received) AS QUEST_DATE
						FROM dbo.EXM_Hearing EX
							INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
						WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
						GROUP BY EX.EMPLOYEE_ID
					) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
			) FINAL
		WHERE CASE WHEN (RT_RESULT_SHORT = 'REC' AND RT_TEST_DT IS NOT NULL) 
							AND COALESCE(MRI_TYPE_ID, 0) NOT IN  (32, 34, 39, 47, 49, 57, 58, 59, 60, 61, 62, 63)
							AND QUEST_DATE IS NULL THEN 1 ELSE 0 END  = 1
	
	--SELECT * FROM #TBL_FINAL order by ORG2_NAME, INT_TEST_DATE

	--===============================================================================================================================================
	-- Start emailing process
	--===============================================================================================================================================
	PRINT 'Start the process to email candidates for followup: ' + CONVERT(VARCHAR(27), GETDATE())

	SET @emailTemplate = '<!DOCTYPE html><html lang="en" xmlns="http://www.w3.org/1999/xhtml">'
						 + '<head> <meta http-equiv="Content-Type" content="text/html; charSET=utf-8"/> <meta name="viewport" content="width=device-width, initial-scale=1.0"/>'
						 + '<title>Recordable Hearing Shifts Need Retesting</title>'
						 + '<style type="text/css">#outlook a{padding: 0;}'
						 + 'body{width: 100% !important; -webkit-text-size-adjust: 100%; -ms-text-size-adjust: 100%; margin: 0; padding: 0;}'
						 + '.ExternalClass{width: 100%;} .ExternalClass, .ExternalClass p, .ExternalClass span, .ExternalClass font, .ExternalClass td, .ExternalClass div{line-height: 100%;}'
						 + '#backgroundTable{margin: 0; padding: 0; width: 100% !important; line-height: 100% !important;}'
						 + 'img{outline: none; text-decoration: none; -ms-interpolation-mode: bicubic;} a img{border: none;}.image_fix{display: block;}'
						 + 'p{margin: .5em 0;} h1, h2, h3, h4, h5, h6{color: black !important;}h1 a, h2 a, h3 a, h4 a, h5 a, h6 a{color: blue !important;}h1 a:active, h2 a:active, h3 a:active, h4 a:active, h5 a:active, h6 a:active{color: red !important;},'
						 + 'h1 a:visited, h2 a:visited, h3 a:visited, h4 a:visited, h5 a:visited, h6 a:visited{color: purple !important;}'
						 + 'table td{border-collapse: collapse;}'
						 + 'table{border-collapse: collapse; mso-table-lspace: 0pt; mso-table-rspace: 0pt;}'
						 + 'a{color: orange;}'
						 + '</style>'
						 + '</head>'
						 + '<body class="fallback-text" style="padding:20px;font-family:Calibri, Arial, sans-serif !important;">[[body content]]</body></html>'

	DECLARE OrgReportToCursor CURSOR FOR
		SELECT	ORG2_ID
				, ORG2_NAME
				, Contact_Name
				, Contact_Email
				, ORG9_ID
				, ORG9_NAME
				, 3 AS WhichEmailBodyToUse
		FROM
		(
			SELECT	ORG2_ID
					, ORG2_NAME
					, C.Name		AS Contact_Name
					, C.[E-Mail]	AS Contact_Email
					, ORG9_ID
					, ORG9_NAME
					, SUM(PENDING_QUEST)	AS PENDING_QUEST
			FROM #TBL_FINAL T
				INNER JOIN EXM_Navision.dbo.Examinetics$Customer CUS 
					INNER JOIN EXM_Navision.dbo.Examinetics$Contact C ON C.No_ = CUS.[Report-To Contact No_]
				ON CUS.[No_] = t.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE NULLIF(C.[E-Mail], '') IS NOT NULL
			GROUP BY ORG2_ID
					, ORG2_NAME
					, C.Name
					, C.[E-Mail]
					, ORG9_ID
					, ORG9_NAME
			HAVING SUM(PENDING_QUEST) > 0
		) X
		ORDER BY ORG9_NAME

		OPEN OrgReportToCursor

		FETCH NEXT FROM OrgReportToCursor 
		INTO @Org2Id, @Org2Name, @ReportToName, @ReportTo, @Org9Id, @Org9Name, @WhichEmailBodyToUse

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			SET @CleansedOrg2Name = @Org2Name
			SET @notificationEmailSubject = @CleansedOrg2Name + ' - Confirmed Hearing Shifts Needing Work-Relatedness Evaluation'

			SET @emailSubject = @CleansedOrg2Name  + '(#' + @Org2Id + ') — {{Enter Facility City}}'

			--===================================================================================
			-- WREs Only
			--===================================================================================
			SET @emailbodyWREOnly = 
				'<html><head><style>body {font-family: Arial; font-size: 16px;}</style></head>'
					+ '<body><table style="width:640px;"><tr><td><p>Hi:  ' + @ReportToName + '</p>'
					+ '<p>Our records indicate that you have employee(s) with <b>confirmed recordable hearing shifts that should be evaluated for work relatedness to ensure accurate reporting of only work related hearing shifts.</b></p>'
					+ '<p>Sites affected:<b><blockquote>' + @Org9Name + '</blockquote></b></p>'
					+ '<p>Our staff of full-time occupational audiologists and physicians can perform these '
					+ 'Work-Relatedness Evaluations for you.</p>'
					+ '<p>The evaluation is done with an easy-to-use questionnaire which can be accessed on the Shift Follow-up Report on XM Solutions.</p><br>'
					+ '<table style="margin:auto;width:100%"><tr><td style="text-align:center;border-right:1px solid black;width:100px;width:25%">'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '">'
					+ '<img src="https://xm.xmnetwork.com/Images/paper.jpg?&Org2=110630" alt="Shift FollowUp Report"  width="50" height="50"></a><br>'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '" style="color:#002096;"><b>Access Shift Follow-up Report</b></a></td>'
					+ '<td style="width:75%;padding-left:15px">'
					+ '<p>Please click the icon to the left to see the detailed list of <br>'
					+ 'employees who need work-relatedness evaluations and to access <br>'
					+ 'the questionnaire.</p></td></tr></table>'
					+ '<br><p>Once those forms are completed, click the link below to submit them for review:<br>'
					+ '<a href="mailto:wre@examinetics.com" style="color:#002096;"><b>Email WRE Forms</b></a></p>'
					+ '<p>If you have already had a work relatedness determination performed by someone other than Examinetics, please forward that information to '
					+ '<a href="mailto:audiology@examinetics.com" style="color:#002096;"><b>audiology@examinetics.com</b></a>'
					+ ' so the determination(s) can be accurately reflected on your reports.'
					+ '<br><p>Thank you for trusting Examinetics as your hearing conservation partner. We are dedicated to the health and safety of your workplace and employees.</p>'
					+ '<p>PLEASE NOTE: <i><span style="font-family:Arial;font-size:12px;">If there are employees listed on the report for whom you have already submitted recordable shift questonnaires, '
					+ 'it does not mean that we did not receive those submissions at Examinetics. It means those questionnaires have not yet been reviewed by the audiology team. '
					+ 'The report is updated once the questionnaire has been reviewed and that will normally take approximately 10 working days. Please ignore this notice for any submissions in the past 10 days.'

			SET @bodyContent = @emailbodyWREOnly

			SET @currentBody = REPLACE(@emailTemplate,'[[body content]]', @bodyContent)
			SET @bccRecipients = 'cassie.ford@examinetics.com'

			EXEC msdb.dbo.sp_send_dbmail @profile_name				= 'WRE_Notification_Profile'
										, @subject					= @notificationEmailSubject
										, @recipients				= @ReportTo
										, @body_format				= 'html'
										, @body						= @currentBody
										, @blind_copy_recipients	= @bccRecipients

		FETCH NEXT FROM OrgReportToCursor 
		INTO @Org2Id, @Org2Name, @ReportToName, @ReportTo, @Org9Id, @Org9Name, @WhichEmailBodyToUse
	END

	CLOSE OrgReportToCursor
	DEALLOCATE OrgReportToCursor

END

GO


