USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 04/30/2019
-- Description:	Stored procedure to process AUDIO Injury Report for United Airlines
-- ======================================================================================================================


CREATE PROC [dbo].[EXMCDF_CONTROL_27a_V2] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 27
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)

	IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
	BEGIN
		--=========================================================================================================================================================================
		-- Insert starting record into dbo.EXMCDF_Execute_Log
		INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime)
			VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime)
		SET @Execute_Log_ID = @@IDENTITY		
		--=========================================================================================================================================================================
		SELECT	@DestinationID = Destination_ID
		FROM dbo.EXMCDF_Control
		WHERE ID = @ControlID

		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_EXMCDF_START_STATUS'))
		DROP TABLE #TMP_EXMCDF_START_STATUS;

		CREATE TABLE #TMP_EXMCDF_START_STATUS
		(
			Employee_ID			VARCHAR(25)
			, Record_Date		DATETIME
			, Record_Time		DATETIME
			, START_RECORD_ID	INT
			, isPersDeleted		INT
			, isSuperseded		INT
			, isLastStartRecord	INT
			, ActionID			INT
		)

		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
			DROP TABLE #TBL_INITIAL

		CREATE TABLE #TBL_INITIAL
		(
			MARKER			VARCHAR(5)
			, EMPLOYEE_ID	VARCHAR(25)
			, ORG9_ID		VARCHAR(12)
			, REG_AGENCY	VARCHAR(20)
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

		IF OBJECT_ID('tempdb..#TBL_ANNUALS') IS NOT NULL
			DROP TABLE #TBL_ANNUALS

		CREATE TABLE #TBL_ANNUALS
		(
			EMPLOYEE_ID		VARCHAR(25)
			, ORG9_ID		VARCHAR(12)
			, REG_AGENCY	VARCHAR(20)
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
			, VT_L_STS		BIT
			, VT_R_STS		BIT
			, VT_L_PR		BIT
			, VT_R_PR		BIT
			, VT_SOURCE		VARCHAR(20)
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

		IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
			DROP TABLE #TBL_RETEST

		CREATE TABLE #TBL_RETEST
		(
			EMPLOYEE_ID		VARCHAR(25)
			, INT_TEST_DT	DATETIME
			, RT_TEST_DT	DATETIME  
			, RT_TEST_TYPE	VARCHAR(10)
			, RT_L_STS		BIT
			, RT_R_STS		BIT
			, RT_L_PR		BIT
			, RT_R_PR		BIT
			, RT_SOURCE		VARCHAR(20)
		)

		IF OBJECT_ID('tempdb..#TBL_FINDINGS') IS NOT NULL
			DROP TABLE #TBL_FINDINGS

		CREATE TABLE #TBL_FINDINGS
		(
			EMPLOYEE_ID				VARCHAR(25)
			, INT_TEST_DT			DATETIME
			, MRI_TEST_DT			DATETIME
			, Type_ID				INT
			, Review_Name			VARCHAR(100)
			, Hearing_Ears_Affected	VARCHAR(5)
		)

		IF OBJECT_ID('tempdb..#TBL_RB_FLAG') IS NOT NULL
			DROP TABLE #TBL_RB_FLAG

		CREATE TABLE #TBL_RB_FLAG
		(
			EMPLOYEE_ID	VARCHAR(25)
			, RB_FLAG		INT
			, RB_FLAG_BOTH	INT
			, RB_FLAG_LEFT	INT
			, RB_FLAG_RIGHT	INT
		)
		--=============================================================================================================================================================================================
		-- Get all the status's for each record
		INSERT INTO #TMP_EXMCDF_START_STATUS
			SELECT	Employee_ID
					, Record_Date
					, Record_Time
					, START_RECORD_ID
					, isPersDeleted
					, isSuperseded
					, isLastStartRecord
					, ActionID
			FROM dbo.EXMCDF_START_STATUS
			WHERE CDF_ID = @ControlID
				AND isLiveStartRecord = 1
				AND isDelayExpired = 1
				AND ActionID <> 3
				AND Record_Type_ID = @RecordTypeID

				--=============================================================================================================================================================================================
		-- Get the most recent ANNUAL tests first.  A situation of an employee that had more than one ANNUAL test within a 12 month period
		INSERT INTO #TBL_INITIAL 
			SELECT	NULL AS MARKER
					, EMPLOYEE_ID
					, ORG9_ID
					, REG_AGENCY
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
						, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
						, H.ORG9_ID				
						, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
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
				FROM #TMP_EXMCDF_START_STATUS S
					INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = S.Employee_ID
												AND H.TEST_DATE = S.Record_Date
												AND H.TEST_TIME = S.Record_Time
												AND H.TEST_TYPE ='A'
					INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
					INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
					LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
				WHERE ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
					OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			) T
			WHERE ROWNO = 1

		-- Get the remaining most recent test that were not initially queried
		INSERT INTO #TBL_INITIAL 
			SELECT	NULL AS MARKER
					, EMPLOYEE_ID
					, ORG9_ID
					, REG_AGENCY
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
						, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
						, H.ORG9_ID				
						, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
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
				FROM #TMP_EXMCDF_START_STATUS S
					INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = S.Employee_ID
												AND H.TEST_DATE = S.Record_Date
												AND H.TEST_TIME = S.Record_Time
												AND H.TEST_TYPE IN ('B','P','H','T','O','R')
					INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
					INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
					LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
				WHERE H.EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_INITIAL)
					AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
						OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			) T
			WHERE ROWNO = 1

		--	SELECT * FROM #TBL_INITIAL WHERE employee_id = '18043931'
		--=========================================================================================================================================================================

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
				WHERE H.TEST_DATE + H.TEST_TIME > V.INT_TEST_DT AND H.TEST_DATE + H.TEST_TIME < (SELECT MAX(TEST_DATE) FROM #TBL_INITIAL)
					AND H.TEST_TYPE IN ('B','P','A','H','T','O')
					AND (Left_STS = 0 AND Right_STS = 0)
			) T
			WHERE ROWNO = 1)

 			--SELECT * FROM #TBL_INITIAL WHERE employee_id = '14736478'

		-- If any TEST_TYPE = 'R' in #TBL_INITIAL, then look backward to find the next annual test date to insert into #TBL_INITIAL.
		INSERT INTO #TBL_ANNUALS
			SELECT	EMPLOYEE_ID
					, ORG9_ID
					, REG_AGENCY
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
						, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
						, H.ORG9_ID				
						, I.REG_AGENCY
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
				AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(YEAR, -1, A.INT_TEST_DT))
				AND YEAR(H.TEST_DATE) = YEAR(A.INT_TEST_DT)
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')

		DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

		INSERT INTO #TBL_INITIAL
			SELECT	NULL AS MARKER
					, EMPLOYEE_ID
					, ORG9_ID
					, REG_AGENCY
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
					, ORG9_ID
					, REG_AGENCY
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
						, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
						, H.ORG9_ID				
						, I.REG_AGENCY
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
											AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(YEAR, -1, I.INT_TEST_DT))
											AND I.INT_TEST_TYPE = 'R'
				WHERE YEAR(H.TEST_DATE) = YEAR(I.INT_TEST_DT)
					AND (Left_STS = 1 OR Right_STS = 1)
					AND TEST_TYPE IN ('B','P','A','H','T','O')
			) T
			WHERE ROWNO = 1

		-- Update record to show it already has a Retest associated with it and will not need to find one later
		UPDATE I
		SET MARKER = '*'
		FROM #TBL_INITIAL I
			INNER JOIN #TBL_RETEST R ON R.EMPLOYEE_ID = I.EMPLOYEE_ID
								AND R.INT_TEST_DT = I.INT_TEST_DT

		--SELECT * FROM #TBL_INITIAL WHERE EMPLOYEE_ID = @PARM_INTERNALID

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

		--SELECT * FROM #TBL_VAL WHERE employee_id = '15674675'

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
					AND H.TEST_DATE <= '12/31/' + CONVERT(VARCHAR(4), YEAR(H.TEST_DATE))
		--			AND TEST_TYPE = 'R'  --  3/18/2013 - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R in the date range to determine the Retest Date and Retest Results. 
		--			AND TEST_TYPE IN ('V','R')  --  5/20/2013 - A change in the original criteria to - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R OR TEST TYPE V in the date range to determine the Retest Date and Retest Results. 
		--			AND TEST_TYPE NOT IN ('X') -- 5/23/2013 - A change NOW to include any test type as a retest with the exception of "X"
		--			AND TEST_TYPE NOT IN ('A', 'B', 'X') -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X) per Cindy
		--			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL) -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X)
					AND H.TEST_TYPE NOT IN ('B', 'X') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
					AND I.MARKER IS NULL
			) T
			WHERE ROWNO = 1

		-- select * from #TBL_RETEST where EMPLOYEE_ID = '15674675'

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

		 --	select * from #TBL_RETEST WHERE employee_id = '15674675'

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

		--	SELECT * FROM #TBL_FINDINGS WHERE employee_id = '14622831'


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
					AND (EH.Left_10dB_BL_Revision_Reason	= 'SHIFT'
						OR EH.Left_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
						OR EH.Left_25dB_BL_Revision_Reason 	= 'SHIFT'
						OR EH.Left_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
						OR EH.Right_10dB_BL_Revision_Reason	= 'SHIFT'
						OR EH.Right_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
						OR EH.Right_25dB_BL_Revision_Reason	= 'SHIFT'
						OR EH.Right_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT')
			) RB
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
			GROUP BY RB.EMPLOYEE_ID

		--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = 16600116

		--=========================================================================================================================================================================
		-- Create #TMP_CDF_CURRENT table of all records to be exported
		--=========================================================================================================================================================================
		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT	EMPLOYEE_ID
				, COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, CREATED), 101), '') + ','
					+ COALESCE(LOCATION, '') + ','
					+ COALESCE([STATE], '') + ','
					+ COALESCE(CITY, '') + ','
					+ COALESCE(EMPLOYEE_NAME, '') + ','
					+ COALESCE(LAST_NAME, '') + ','
					+ COALESCE(FIRST_NAME, '') + ','
					+ COALESCE(ID, '') + ','
					+ COALESCE(VENDRO_ID, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, BIRTH), 101), '') + ','
					+ COALESCE(GENDER, '') + ','
					+ COALESCE(DEPT, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101) + ' '  + CONVERT(VARCHAR(5), TEST_DATE, 108), '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), LAST_RETEST, 101) + ' '  + CONVERT(VARCHAR(5), LAST_RETEST, 108), '') + ','
					+ COALESCE(RHS_LEFT, '') + ','
					+ COALESCE(RHS_RIGHT, '') AS LINE
		INTO #TMP_CDF_CURRENT
		FROM
		(
			SELECT	P.EMPLOYEE_ID
					, GETDATE()			AS CREATED
					, C.[Name 2] COLLATE Latin1_General_100_CI_AS	AS LOCATION
					, C.County COLLATE Latin1_General_100_CI_AS		AS [STATE]
					, C.City COLLATE Latin1_General_100_CI_AS		AS CITY
					, '"' + P.LAST_NAME + ', ' + P.FIRST_NAME + '"'  AS EMPLOYEE_NAME
					, P.LAST_NAME
					, P.FIRST_NAME
					, P.SECOND_ID		AS ID
					, P.EMPLOYEE_ID		AS VENDRO_ID
					, P.BIRTH_DATE		AS BIRTH
					, P.GENDER			AS GENDER
					, TD.DESCRIPTION	AS DEPT
					, R.INT_TEST_DT		AS TEST_DATE
					, COALESCE(R.RT_TEST_DT, R.VT_TEST_DT) AS LAST_RETEST
					, CASE	WHEN R.L_INT_STATUS = 'REC' AND R.VT_TEST_DT IS NULL AND R.RT_TEST_DT IS NULL THEN 'Y'
							WHEN R.L_INT_STATUS = 'REC' AND (R.L_RT_STATUS = 'L_REC_ELIM' OR (R.L_RT_STATUS IS NULL AND R.L_VT_STATUS = 'L_REC_ELIM')) THEN 'E'
							WHEN (R.L_INT_STATUS = 'REC' OR R.L_INT_STATUS IS NULL) AND (R.L_RT_STATUS = 'L_REC_CONF' OR (R.L_RT_STATUS IS NULL AND R.L_VT_STATUS = 'L_REC_CONF')) THEN 'C'
							WHEN R.INT_TEST_DT IS NULL OR NULLIF(R.L_INT_STATUS, 'STS') IS NULL THEN 'N'
							END AS RHS_LEFT

					, CASE	WHEN R.R_INT_STATUS = 'REC' AND R.VT_TEST_DT IS NULL AND R.RT_TEST_DT IS NULL THEN 'Y'
							WHEN R.R_INT_STATUS = 'REC' AND (R.R_RT_STATUS = 'R_REC_ELIM' OR (R.R_RT_STATUS IS NULL AND R.R_VT_STATUS = 'R_REC_ELIM')) THEN 'E'
							WHEN (R.R_INT_STATUS = 'REC' OR R.R_INT_STATUS IS NULL) AND (R.R_RT_STATUS = 'R_REC_CONF' OR (R.R_RT_STATUS IS NULL AND R.R_VT_STATUS = 'R_REC_CONF')) THEN 'C'
							WHEN R.INT_TEST_DT IS NULL OR NULLIF(R.R_INT_STATUS, 'STS') IS NULL THEN 'N'
							END AS RHS_RIGHT
					, COALESCE(R.Review_Type_ID, 0) AS Review_Type_ID
			FROM dbo.PERSONNEL P
				INNER JOIN dbo.EXM_ORGINFO O9 
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = O9.ORG_ID COLLATE Latin1_General_100_CI_AS
						ON O9.ORG_ID = P.ORG9_ID
				LEFT OUTER JOIN dbo.PERSTASK PT
					INNER JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
					ON PT.EMPLOYEE_ID = P.EMPLOYEE_ID
						AND (GETDATE() BETWEEN PT.FROM_DATE AND PT.TO_DATE
							OR GETDATE() >= PT.FROM_DATE AND PT.TO_DATE IS NULL)
				INNER JOIN
					(
						SELECT	IT.EMPLOYEE_ID
								, IT.INT_TEST_TYPE
								, IT.INT_TEST_DT
								, IT.INT_L_STS
								, IT.INT_L_PR
								, IT.INT_R_STS
								, IT.INT_R_PR
								, CASE	WHEN IT.INT_L_STS = 1 AND IT.INT_L_PR = 0 THEN 'STS'
										WHEN IT.INT_L_PR = 1 THEN 'REC' END AS L_INT_STATUS
								, CASE	WHEN IT.INT_R_STS = 1 AND IT.INT_R_PR = 0 THEN 'STS'
										WHEN IT.INT_R_PR = 1 THEN 'REC' END AS R_INT_STATUS

								, VT.VT_TEST_TYPE
								, VT.VT_TEST_DT
								, VT.VT_L_STS
								, VT.VT_L_PR
								, VT.VT_R_STS
								, VT.VT_R_PR
								, CASE --'STS Only - Repealed By Validation'
										WHEN (INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) THEN 'L_STS_ELIM'
								
									-- 'STS Only - Confirmed By Validation'
										WHEN (VT_L_STS = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0)
											OR ((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) <> 0) AND (INT_L_PR = 0 AND VT_L_STS = 0))
											OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND VT_TEST_DT IS NULL) THEN 'L_STS_CONF'
								
									-- 'Recordable - Repealed By Validation'
										WHEN (INT_L_PR = 1 AND VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) THEN 'L_REC_ELIM'
								
									-- 'Recordable - Confirmed By Validation'
										WHEN VT_L_PR = 1
											OR (INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0)
											OR (INT_L_PR = 1 AND VT_TEST_DT IS NULL) THEN 'L_REC_CONF' 
										END AS L_VT_STATUS
						
								, CASE --'STS Only - Repealed By Validation'
										WHEN (INT_R_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0) THEN 'R_STS_ELIM'

									-- 'STS Only - Confirmed By Validation'
										WHEN (VT_R_STS = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)
											OR ((INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) <> 0) AND (INT_R_PR = 0 AND VT_R_STS = 0))
											OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL) THEN 'R_STS_CONF'

									-- 'Recordable - Repealed By Validation'
										WHEN (INT_R_PR = 1 AND VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0) THEN 'R_REC_ELIM'

									-- 'Recordable - Confirmed By Validation'
										WHEN VT_R_PR = 1
											OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)
											OR (INT_R_PR = 1 AND VT_TEST_DT IS NULL) THEN 'R_REC_CONF' 
										END AS R_VT_STATUS

								, RT.RT_TEST_TYPE
								, RT.RT_TEST_DT
								, RT.RT_L_STS
								, RT.RT_L_PR
								, RT.RT_R_STS
								, RT.RT_R_PR
								, CASE 
									-- 'STS Only - Repealed By Retest'
										WHEN (((INT_L_STS = 1 AND INT_L_PR = 0) OR (VT_L_STS = 1 AND VT_L_PR = 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0))
											OR ((((INT_L_STS = 1 AND INT_L_PR = 0) AND VT_TEST_DT IS NULL) AND (RT_L_STS = 0 AND RT_L_PR = 0)) AND COALESCE(RB_FLAG_LEFT, 0) = 0) THEN 'L_STS_ELIM'

									-- 'STS Only - Confirmed By Retest'
										WHEN (RT_L_STS = 1 AND RT_L_PR = 0)
											OR ((VT_L_STS = 1 AND VT_L_PR = 0) AND RT_TEST_DT IS NULL)
											OR (VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0)
											OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND VT_TEST_DT IS NULL)
											OR (INT_L_STS = 1 AND INT_L_PR = 0 AND VT_L_STS = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0)
											OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL) THEN 'L_STS_CONF'

										-- 'Recordable - Repealed By Retest'
										WHEN (VT_L_PR = 1 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0)
											OR ((INT_L_PR = 1 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND VT_TEST_DT IS NULL) THEN 'L_REC_ELIM'

										-- 'Recordable - Confirmed By Retest'
										WHEN RT_L_PR = 1
											OR (VT_L_PR = 1 AND RT_TEST_DT IS NULL)
											OR ((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_L_STS = 0 AND RT_L_PR = 0))
											OR ((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_L_PR = 0 OR VT_TEST_DT IS NULL) AND (RT_L_PR = 0 OR RT_TEST_DT IS NULL))
											OR (INT_L_PR = 1 AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL) THEN 'L_REC_CONF'
										END AS L_RT_STATUS

								, CASE 
									-- 'STS Only - Repealed By Retest'
										WHEN (((INT_R_STS = 1 AND INT_R_PR = 0) OR (VT_R_STS = 1 AND VT_R_PR = 0)) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
											OR ((((INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL) AND (RT_R_STS = 0 AND RT_R_PR = 0)) AND COALESCE(RB_FLAG_RIGHT, 0) = 0) THEN 'R_STS_ELIM'

									-- 'STS Only - Confirmed By Retest'
										WHEN (RT_R_STS = 1 AND RT_R_PR = 0)
											OR ((VT_R_STS = 1 AND VT_R_PR = 0) AND RT_TEST_DT IS NULL)
											OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)
											OR ((INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
											OR (INT_R_STS = 1 AND INT_R_PR = 0 AND VT_R_STS = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)
											OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL) THEN 'R_STS_CONF'

										-- 'Recordable - Repealed By Retest'
										WHEN (VT_R_PR = 1 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)
											OR ((INT_R_PR = 1 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0) AND VT_TEST_DT IS NULL) THEN 'R_REC_ELIM'

										-- 'Recordable - Confirmed By Retest'
										WHEN RT_R_PR = 1
											OR (VT_R_PR = 1 AND RT_TEST_DT IS NULL)
											OR ((VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0))
											OR ((INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND (VT_R_PR = 0 OR VT_TEST_DT IS NULL) AND (RT_R_PR = 0 OR RT_TEST_DT IS NULL))
											OR (INT_R_PR = 1 AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL) THEN 'R_REC_CONF'
										END AS R_RT_STATUS
								, F.Type_ID AS Review_Type_ID
						FROM #TBL_INITIAL IT
							LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
							LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
														AND VT.INT_TEST_DT = IT.INT_TEST_DT
							LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID
														AND RT.INT_TEST_DT = IT.INT_TEST_DT
							LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
														AND F.INT_TEST_DT = IT.INT_TEST_DT
					) R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID
		) X
		WHERE COALESCE(X.Review_Type_ID, 0) = 48
			OR (LAST_RETEST IS NULL AND (RHS_LEFT = 'Y' OR RHS_RIGHT = 'Y') AND DATEDIFF(DAY, TEST_DATE, GETDATE()) > 30)
		ORDER BY LAST_NAME
				, FIRST_NAME

		--SELECT * FROM #TMP_CDF_CURRENT
		--=========================================================================================================================================================================
		-- Update RECORD_COUNT record in dbo.EXMCDF_Execute_Log table
		--=========================================================================================================================================================================
		UPDATE dbo.EXMCDF_Execute_Log
		SET RECORD_COUNT = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT)
		WHERE ID = @Execute_Log_ID 

		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
			SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)

			SET @FileName = (	SELECT	DISTINCT 'UA_HEARING_Injury_Reporting_'
										+ convert(varchar(4), DATEPART(YEAR, GETDATE()))
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
											+ '_'
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
											+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' and db_name() = 'DataPipe_Prod' THEN '_A'
													WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' and db_name() = 'DataPipe_Prod' THEN '_T'
													WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' and db_name() = 'DataPipe_Prod' THEN '_D'
													ELSE '_Z' END
											+ '.csv')

			SET @PathAndFilename = @Path + '\' + @Filename

			--=========================================================================================================================================================================
			-- Create temp table #DataToExport with header for exporting to file
			--=========================================================================================================================================================================
			IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
				DROP TABLE #DataToExport

			CREATE TABLE #DataToExport
			(
				Sort	INT IDENTITY
				, Line	VARCHAR(MAX)
			)

			INSERT INTO #DataToExport (Line)
				SELECT 'CREATED,LOCATION,STATE,CITY,EMPLOYEE_NAME,LAST_NAME,FIRST_NAME,ID,VENDRO_ID,BIRTH,GENDER,DEPT,TEST_DATE,LAST_RETEST,RHS_LEFT,RHS_RIGHT'

				UNION ALL
				SELECT	LINE
				FROM #TMP_CDF_CURRENT

				--SELECT * FROM #DataToExport

			--=========================================================================================================================================================================
			-- Export file
			--=========================================================================================================================================================================
				DECLARE @fso	INT
				DECLARE @hr		INT
				DECLARE @ts		INT
				DECLARE @IOMode	INT				;SET @IOMode = 2 
				DECLARE @src	VARCHAR(255)
				DECLARE @desc	VARCHAR(255)

				-- Create a filesystem object
				EXEC @hr = sp_OACreate 'Scripting.FileSystemObject', @fso OUT
				IF @hr <> 0
				BEGIN
					EXEC sp_OAGetErrorInfo @fso, @src OUT, @desc OUT
					SELECT hr = CONVERT(varbinary(4),@hr), Source = @src, Description = @desc
					RETURN
				END
					
				--Open a text file
				--Parameters are object.OpenTextFile(filename[, iomode[, create[,format]]])
				--ioMode constants are: 1 (readint), 2 (writing), 8 (appending)
				EXEC @hr = sp_OAMethod @fso, 'OpenTextFile', @ts OUT, @PathAndFilename, @IOMode, true
				IF @hr <> 0
				BEGIN
					SELECT 'Error opening text file: ' + @PathAndFilename AS ReportStatus
					EXECUTE sp_OADestroy @fso
					RETURN
				END

				--Write out the custom data.
				DECLARE @DataLine VARCHAR(MAX)
				DECLARE Line_Cursor CURSOR FOR
			
				SELECT Line 
				FROM #DataToExport
				ORDER BY Sort

				OPEN Line_Cursor
				FETCH NEXT FROM Line_Cursor INTO @DataLine

				WHILE @@FETCH_STATUS = 0
				BEGIN
					EXEC @hr = sp_OAMethod @ts, 'WriteLine', NULL, @DataLine
					IF @hr <> 0
					BEGIN
						SELECT 'Error writing text file: ' + @PathAndFilename AS ReportStatus
						EXECUTE sp_OADestroy @ts
						EXECUTE sp_OADestroy @fso
						RETURN
					END
				
					FETCH NEXT FROM Line_Cursor INTO @DataLine
				END
				CLOSE Line_Cursor
				DEALLOCATE Line_Cursor

				-- Close the text stream.
				EXEC @hr = sp_OAMethod @ts, 'Close', NULL
				IF @hr <> 0
				BEGIN
					SELECT 'Error closing text file: ' + @PathAndFilename AS ReportStatus
					EXECUTE sp_OADestroy @ts
					EXECUTE sp_OADestroy @fso
					RETURN
				END

				-- Clean up. 
				EXECUTE sp_OADestroy @ts
				EXECUTE sp_OADestroy @fso
		END

		--=========================================================================================================================================================================
		-- Insert records into dbo.EXMCDF_Record_Log table
		--=========================================================================================================================================================================
		INSERT INTO dbo.EXMCDF_Record_Log (Execute_Log_ID, Record_id, Record_Execute_Status, FileName) 
			SELECT	@Execute_Log_ID
					, START_RECORD_ID AS Record_id
					, CASE	WHEN isPersDeleted = 1 
								AND isSuperseded <> 1
								AND isLastStartRecord = 1               -- LAST ACTION for Respfit Batch or clearance. 
							THEN 0 ELSE 
								CASE WHEN isPersDeleted <> 1	THEN 1 ELSE 0 END	-- Personnel Record is Missing
								+ CASE WHEN ActionID = 3		THEN 2 ELSE 0 END	-- Test Record was deleted
								+ CASE WHEN ActionID <> 3		THEN 4 ELSE 0 END	-- Second_ID is not populated or is a duplicate, keep trying
								+ CASE WHEN isSuperseded = 1	THEN 8 ELSE 0 END 	-- Superseded record...
								+ CASE WHEN isSuperseded <> 1 AND ActionID <> 3	THEN 16 ELSE 0 END	-- Missing Batch_id...
							END AS 'Record_Execute_Status'

						, CASE WHEN isLastStartRecord = 1 THEN @PathAndFilename ELSE 
							CASE WHEN isSuperseded = 1		THEN '[Superseded Record] '			ELSE '' END 
							+ CASE WHEN isPersDeleted <> 1	THEN '[Personnel Record Deleted] '  ELSE '' END 
							+ CASE WHEN ActionID = 3		THEN '[Test Record Deleted] '		ELSE '' END
							+ CASE WHEN ActionID <> 3		THEN '[Second_ID Error] '			ELSE '' END + 
							+ CASE WHEN isSuperseded <> 1 and ActionID <> 3 	THEN '[Batch_ID Error] '			ELSE '' END END AS 'FileName'
			FROM #TMP_EXMCDF_START_STATUS

		--=========================================================================================================================================================================
		-- Update End_DateTime, Execute_Status and FILENAME records in dbo.EXMCDF_EXECUTE_LOG table
		--=========================================================================================================================================================================
		UPDATE dbo.EXMCDF_EXECUTE_LOG 
		SET End_DateTime = GETDATE()
			, Execute_Status = 0
			, FILENAME = @PathAndFilename
		WHERE ID = @Execute_Log_ID

		--=========================================================================================================================================================================
		-- Create email to send to Client that there is a file for them to retreive
		--=========================================================================================================================================================================
		DECLARE @Output_Name VARCHAR(50)
		SET @Output_Name = 'UnitedAirlines_AUDIO_Test_Export'

		IF	EXISTS (SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0)
		BEGIN
			DECLARE @EmailSubject		VARCHAR(255)
			DECLARE @EmailTO			VARCHAR(500)
			DECLARE @EmailCC			VARCHAR(500)
			DECLARE @EmailBC			VARCHAR(500)
			DECLARE @EmailProfileName	VARCHAR(255)
			DECLARE @EmailFrom			VARCHAR(255)
			DECLARE @EmailImportance	VARCHAR(40)
			DECLARE @EmailSensitivity	VARCHAR(40)
			DECLARE @EmailBody			NVARCHAR(MAX)
			DECLARE @CT					INT

			SET @CT = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT)

			SELECT	@EmailSubject		= EmailSubject
					--, @EmailTO = 'randy.frain@examinetics.com'
					, @EmailTO			= EmailTo
					, @EmailCC			= EmailCC
					, @EmailBC			= EmailBC
					, @EmailProfileName = EmailProfileName 
					, @EmailFrom		= NULLIF(EmailFrom , 'Default')
					, @EmailImportance	= EmailImportance 
					, @EmailSensitivity = EmailSensitivity 
			FROM dbo.EXM_ClientEmail_DESTINATION
			WHERE Output_Server = @@SERVERNAME 
				AND Output_Name = @Output_Name
				AND Output_Type = 'Email'
				AND GETDATE() BETWEEN Start_Date AND End_Date 
				AND Deleted = 0  

			IF @CT > 0
			BEGIN
				SET @EmailBody = '<p style="font-family:arial,serif;font-size:14px;">A weekly Injury Report file for United Airlines from Examinetics has been upload to the SFTP server.'
			END
			ELSE
			BEGIN
				SET @EmailBody = '<p style="font-family:arial,serif;font-size:14px;">There were no new employees with WRD to send to United Airlines from Examinetics'
			END

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = @EmailSubject
				, @body = @EmailBody
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
		END
	END
END
GO