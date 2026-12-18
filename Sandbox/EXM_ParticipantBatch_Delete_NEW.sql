--USE [DataPipe_PROD]

--GO

--/****** Object:  StoredProcedure [dbo].[up_EXM_ParticipantBatch_Delete]    Script Date: 6/18/2015 2:58:46 PM ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON
--GO

--ALTER PROCEDURE [dbo].[up_EXM_ParticipantBatch_Delete]
--		@PARM_INTERNALID	VARCHAR(25) = NULL,		-- participant on which to filter test copy
--		@PARM_BATCHID		VARCHAR(20) = NULL,		-- batch on which to filter test copy
--		@PARM_DATE			DATETIME	= NULL,		-- optional test date
--		@PARM_TIME			DATETIME	= NULL,		-- optional test time
--		@PARM_table			VARCHAR(40) = NULL,			-- table from which the tests will be copied
--		@PARM_delete		VARCHAR(20) = NULL		-- non-NULL deletes the persons and batches if no other tests exist?
--AS


DECLARE @PARM_INTERNALID	VARCHAR(25) = NULL		-- participant on which to filter test copy
DECLARE @PARM_BATCHID		VARCHAR(20) = NULL		-- batch on which to filter test copy
DECLARE @PARM_DATE			DATETIME	= NULL		-- optional test date
DECLARE @PARM_TIME			DATETIME	= NULL		-- optional test time
DECLARE @PARM_table			VARCHAR(40) = NULL			-- table from which the tests will be copied
DECLARE @PARM_delete		VARCHAR(20) = NULL		-- non-NULL deletes the persons and batches if no other tests exist?

--SET  @PARM_INTERNALID	= '15200762'	
SET  @PARM_BATCHID		= '4335604'
--SET  @PARM_DATE			= '6/16/2015'
--SET  @PARM_TIME			= '00:00'
--SET  @PARM_table		= 'SPIRO'
SET  @PARM_delete		= 'DELETE'

--BEGIN

-- check parameters
	IF @PARM_BATCHID IS NULL AND @PARM_INTERNALID IS NULL
		SELECT ( -1 )
	IF @PARM_BATCHID IS NOT NULL AND (SELECT BATCH_ID FROM dbo.BATCH WHERE BATCH_ID = @PARM_BATCHID) IS NULL
		SELECT ( -2 )
	IF @PARM_INTERNALID IS NOT NULL AND (SELECT EMPLOYEE_ID FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @PARM_INTERNALID) IS NULL
		SELECT ( -3 )

	DECLARE	@CONST_DELETEFLAG	VARCHAR(20)
	SET @CONST_DELETEFLAG = 'DELETE'

	IF @PARM_table IS NOT NULL
		SET @PARM_table = UPPER(@PARM_table)
-- =======================================================================================================================================
-- NEVER modify or delete the REFERENTIAL tables (DIAGNOSIS, INSTRUMENT, IMMUNSCHED, PPE, etc.)

-- =======================================================================================================================================
-- PERSONNEL - select a list of all relevant people table will be used to delete people without any other tests

IF OBJECT_ID('tempdb..#temp_PERSONS') IS NOT NULL
    DROP TABLE #temp_PERSONS

CREATE TABLE #temp_PERSONS
(
	EMPLOYEE_ID	VARCHAR(25)
)

IF OBJECT_ID('tempdb..#temp_TESTS') IS NOT NULL
    DROP TABLE #temp_TESTS

CREATE TABLE #temp_TESTS
(
	EMPLOYEE_ID	VARCHAR(25)
	, TableName	VARCHAR(100)
)

	IF (@PARM_BATCHID IS NOT NULL AND @PARM_INTERNALID IS NULL)
	BEGIN
		INSERT INTO #temp_PERSONS
			SELECT	P.EMPLOYEE_ID
			FROM dbo.PERSONNEL P
				INNER JOIN
					(
						SELECT	EMPLOYEE_ID
						FROM
						(
							SELECT EMPLOYEE_ID	FROM dbo.BLOODSAMPLE	WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL							    
							SELECT EMPLOYEE_ID	FROM dbo.EXM_Clearance	WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL											    
							SELECT EMPLOYEE_ID	FROM dbo.CVISIT			WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												   
							SELECT EMPLOYEE_ID	FROM dbo.ECG			WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.HEARING		WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.ILOX			WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.IMMUNIZATION	WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL													   
							SELECT EMPLOYEE_ID	FROM dbo.QUESTIONNAIRE	WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.RESPFIT		WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.SPIROMETRY		WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.SPUTUMSAMPLE	WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.URINESAMPLE	WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												    
							SELECT EMPLOYEE_ID	FROM dbo.VISION			WHERE BATCH_ID = @PARM_BATCHID
								UNION ALL												   
							SELECT EMPLOYEE_ID	FROM dbo.XRAY			WHERE BATCH_ID = @PARM_BATCHID
						) T 
						GROUP BY EMPLOYEE_ID
					) R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID	
	END
	ELSE
	BEGIN
		INSERT INTO #temp_PERSONS
			SELECT	@PARM_INTERNALID AS EMPLOYEE_ID
	END

SELECT * FROM #temp_PERSONS

BEGIN TRANSACTION 
	BEGIN TRY

-- =======================================================================================================================================
-- BLOOD-series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 5) = 'BLOOD'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.BLOODSAMPLE B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE LEFT(S.TABLE_REF, 5) = 'BLOOD'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	---- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.BLOODSAMPLE B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE LEFT(S.TABLE_REF, 5) = 'BLOOD'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	---- BLOODSAMPLE -- BLOODRESULT, BLOODNOTE, etc - deleted in cascade
		DELETE FROM	dbo.BLOODSAMPLE
		FROM dbo.BLOODSAMPLE B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- CVISIT-series tables (Vitals)
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 4) = 'CVIS'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.CVISIT B ON B.EMPLOYEE_ID = S .EMPLOYEE_ID 
									AND B.VISIT_DATE = S.TEST_DATE 
									AND B.VISIT_TIME = S.TEST_TIME 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE S.TABLE_REF = 'CVISIT'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.VISIT_DATE = @PARM_DATE AND B.VISIT_TIME = @PARM_TIME))	

	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.CVISIT B ON B.EMPLOYEE_ID = S .EMPLOYEE_ID 
									AND B.VISIT_DATE = S.TEST_DATE 
									AND B.VISIT_TIME = S.TEST_TIME 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE S.TABLE_REF = 'CVISIT'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.VISIT_DATE = @PARM_DATE AND B.VISIT_TIME = @PARM_TIME))	

	-- EXM_CVISIT
		DELETE FROM	dbo.EXM_CVISIT
		FROM dbo.EXM_CVISIT B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.VISIT_DATE = @PARM_DATE AND B.VISIT_TIME = @PARM_TIME))

	-- CVISIT -- CVISVITALS, CVISNOTE - deleted in cascade
		DELETE FROM	dbo.CVISIT
		FROM dbo.CVISIT B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.VISIT_DATE = @PARM_DATE AND B.VISIT_TIME = @PARM_TIME))

	-- CVISMEDPROB -- CVM* - deleted in cascade
		DELETE FROM	dbo.CVISMEDPROB
		FROM dbo.CVISMEDPROB B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.VISIT_DATE = @PARM_DATE AND B.VISIT_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- ECG -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 3) = 'ECG'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.ECG B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
								AND B.TEST_DATE = S.TEST_DATE 
								AND B.TEST_TIME = S.TEST_TIME 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE S.TABLE_REF = 'ECG'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_OptionsXRef = ECG classifications and findings
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
			INNER JOIN dbo.ECG B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
								AND B.TEST_DATE = S.TEST_DATE 
								AND B.TEST_TIME = S.TEST_TIME 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE S.TABLE_REF = 'ECG'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- ECG 	-- ECGNOTE - deleted in cascade
		DELETE FROM	dbo.ECG
		FROM dbo.ECG B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- EXM_CLEARANCE -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 5) = 'CLEAR'
	BEGIN
	-- EXM_MedicalReviewIssues for Clearances
		DELETE FROM	dbo.EXM_MedicalReviewIssues
		FROM dbo.EXM_MedicalReviewIssues S
			INNER JOIN dbo.EXM_Clearance B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME
										AND B.REVIEW_CATEGORY_ID = S.REVIEW_CATEGORY_ID 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

-- EXM_MedicalReviewFindings for Clearances
		DELETE FROM	dbo.EXM_MedicalReviewFindings
		FROM dbo.EXM_MedicalReviewFindings S
			INNER JOIN dbo.EXM_Clearance B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME 
										AND B.REVIEW_CATEGORY_ID = S.REVIEW_CATEGORY_ID 
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_CLEARANCE
		DELETE FROM	dbo.EXM_Clearance
		FROM dbo.EXM_Clearance B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- HEARING-series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 4) = 'HEAR'
	BEGIN
	-- EXM_MedicalReviewIssues for Hearing
		DELETE FROM	dbo.EXM_MedicalReviewIssues
		FROM dbo.EXM_MedicalReviewIssues S
			INNER JOIN dbo.HEARING B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.REVIEW_CATEGORY_ID = 15
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_MedicalReviewFindings for Hearing
		DELETE FROM	dbo.EXM_MedicalReviewFindings
		FROM dbo.EXM_MedicalReviewFindings S
			INNER JOIN dbo.HEARING B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.REVIEW_CATEGORY_ID = 15
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.HEARING B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'HEARING'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))
/*
		-- EXM_Hearing_Test_ID
		DELETE FROM EXM_Hearing_Test_ID
		FROM EXM_Hearing_Test_ID S
			INNER JOIN dbo.HEARING B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.Record_Date 
									AND B.TEST_TIME = S.Record_Time
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
*/
	-- EXM_HEARING
		DELETE FROM	dbo.EXM_HEARING
		FROM dbo.EXM_HEARING S
			INNER JOIN dbo.HEARING B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- HEARING -- HEARNOTE - deleted in cascade
		DELETE FROM dbo.HEARING
		FROM dbo.HEARING B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- ILOX -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 4) = 'ILOX'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.ILOX B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'ILOX'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_OptionsXRef = ILOX classifications and findings
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef S
			INNER JOIN dbo.ILOX B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'ILOX'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- ILOX -- ILOXNOTE - deleted in cascade
		DELETE FROM dbo.ILOX
		FROM dbo.ILOX B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- IMMUNIZATION -series tables
	IF @PARM_table IS NULL OR @PARM_table = 'IMMUNIZATION'
	BEGIN
	-- IMMUNIZATION
		DELETE FROM	dbo.IMMUNIZATION
		FROM dbo.IMMUNIZATION B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND (@PARM_DATE IS NULL OR B.IMMUNIZATION_DATE = @PARM_DATE)
	END

-- =======================================================================================================================================
-- QUESTIONNAIRE -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 4) = 'QUES'
	BEGIN
	-- QUESTIONNAIRE
		DELETE FROM	dbo.QUESTIONNAIRE
		FROM dbo.QUESTIONNAIRE B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.APPLY_DATE = @PARM_DATE AND B.APPLY_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- RESPFIT -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 7) = 'RESPFIT'
	BEGIN
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.RESPFIT B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.START_DATE = S.TEST_DATE 
									AND B.START_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'RESPFIT'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- RESPFIT -- RESPFITNOTE, etc. - deleted in cascade
		DELETE FROM	dbo.RESPFIT
		FROM dbo.RESPFIT B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.START_DATE = @PARM_DATE AND B.START_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- SPRIROMETRY -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 5) = 'SPIRO'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.SPIROMETRY B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'SPIROMETRY'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.SPIROMETRY B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'SPIROMETRY'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- SPIROMETRY -- SPIROEFFORT, SPIRONOTE, etc. - deleted in cascade
		DELETE FROM	dbo.SPIROMETRY
		FROM dbo.SPIROMETRY B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- URINE -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 5) = 'URINE'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.URINESAMPLE B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'URINE'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.URINESAMPLE B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE LEFT(S.TABLE_REF, 5) = 'URINE'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- URINESAMPLE -- URINERESULT, URINENOTE, etc. - deleted in cascade
		DELETE FROM	dbo.URINESAMPLE
		FROM dbo.URINESAMPLE B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- SPUTUM -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 6) = 'SPUTUM'
	BEGIN
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.SPUTUMSAMPLE B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
										AND B.TEST_DATE = S.TEST_DATE 
										AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'SPUTUM'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))
			
		-- SPUTUM -- SPUTUMNOTE, etc. - deleted in cascade
		DELETE FROM	dbo.SPUTUMSAMPLE
		FROM dbo.SPUTUMSAMPLE B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- VISION -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 3) = 'VIS'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.VISION B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'VISION'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.VISION B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'VISION'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_VisionOther
		DELETE FROM	dbo.EXM_VisionOther
		FROM dbo.EXM_VisionOther B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))

	-- EXM_VISION
		DELETE FROM	dbo.EXM_VISION
		FROM dbo.EXM_VISION B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))

	-- VISION -- VISNNOTE, etc. - deleted in cascade
		DELETE FROM	dbo.VISION
		FROM dbo.VISION B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- XRAY -series tables
	IF @PARM_table IS NULL OR LEFT(@PARM_table, 4) = 'XRAY'
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM dbo.EXM_ResultAbnormalStatus
		FROM dbo.EXM_ResultAbnormalStatus S
			INNER JOIN dbo.XRAY B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'XRAY'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- EXM_OptionsXRef = XRAY classifications and findings
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM dbo.EXM_OptionsXRef S
			INNER JOIN dbo.XRAY B ON B.EMPLOYEE_ID = S.EMPLOYEE_ID 
									AND B.TEST_DATE = S.TEST_DATE 
									AND B.TEST_TIME = S.TEST_TIME
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
		WHERE S.TABLE_REF = 'XRAY'
			AND (@PARM_BATCHID IS NULL OR B.BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (S.TEST_DATE = @PARM_DATE AND S.TEST_TIME = @PARM_TIME))

	-- XRAY -- XRAYNOTE, etc. - deleted in cascade
		DELETE FROM	dbo.XRAY
		FROM dbo.XRAY B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
		WHERE (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID)
			AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (B.TEST_DATE = @PARM_DATE AND B.TEST_TIME = @PARM_TIME))
	END

-- =======================================================================================================================================
-- EXMPGM Tables
	IF (@PARM_table IS NULL OR LEFT(@PARM_table, 6) = 'EXMPGM') AND @PARM_delete = @CONST_DELETEFLAG
	BEGIN
		DELETE FROM dbo.EXMPGM_Exam_Cycle
		FROM dbo.EXMPGM_Exam_Cycle B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.EXMPGM_Required_Exam
		FROM dbo.EXMPGM_Required_Exam B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.EXMPGM_Pers_PersonnelGroup
		FROM dbo.EXMPGM_Pers_PersonnelGroup B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
	END

-- =======================================================================================================================================
-- Misc Tables
	IF @PARM_table IS NULL AND @PARM_delete = @CONST_DELETEFLAG
	BEGIN
		--DELETE FROM dbo.EXM_Attachment
		--FROM dbo.EXM_Attachment B
		--	INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.EXM_DECLINATION
		FROM dbo.EXM_DECLINATION B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.INJURYILLNESS
		FROM dbo.INJURYILLNESS B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.INSTRCOGPERSON
		FROM dbo.INSTRCOGPERSON B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.INSTRACTIVITY
		FROM dbo.INSTRACTIVITY B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.USER_EMPLOYEE_ID

		DELETE FROM dbo.ORGCONTACT
		FROM dbo.ORGCONTACT B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.ORGINFOCOGPERSON
		FROM dbo.ORGINFOCOGPERSON B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.PPEUSE
		FROM dbo.PPEUSE B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.ExmSchd_Personnel
		FROM dbo.ExmSchd_Personnel B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.ExmSchd_PersonnelRequiredExams
		FROM dbo.ExmSchd_PersonnelRequiredExams B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID

		DELETE FROM dbo.EXM_RuleLogTemplateTable
		FROM dbo.EXM_RuleLogTemplateTable B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.EmployeeID

		DELETE FROM dbo.NOISEEXP
		FROM dbo.NOISEEXP B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.EMPLOYEE_ID

		DELETE FROM dbo.NOISEMEAS
		FROM dbo.NOISEMEAS B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.EMPLOYEE_ID
	END

-- =======================================================================================================================================
-- Double check before deleting from the dbo.PERSONNEL table
	IF (@PARM_INTERNALID IS NOT NULL AND @PARM_table IS NULL AND @PARM_BATCHID IS NULL AND @PARM_delete = @CONST_DELETEFLAG)
	BEGIN
		INSERT INTO #temp_TESTS
			SELECT	DISTINCT EMPLOYEE_ID, TableName
			FROM
			(
				SELECT S.EMPLOYEE_ID, 'BLOODATTCH' AS TableName
				FROM dbo.BLOODATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'BLOODITEM' AS TableName
				FROM dbo.BLOODITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'BLOODNOTE' AS TableName
				FROM dbo.BLOODNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'BLOODRESULT' AS TableName
				FROM dbo.BLOODRESULT S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'BLOODSAMPLE' AS TableName
				FROM dbo.BLOODSAMPLE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'BLOODWORKFLOW' AS TableName
				FROM dbo.BLOODWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISATTCH' AS TableName
				FROM dbo.CVISATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISDIAGNOSIS' AS TableName
				FROM dbo.CVISDIAGNOSIS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISIT' AS TableName
				FROM dbo.CVISIT S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISITEM' AS TableName
				FROM dbo.CVISITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISMEDPROB' AS TableName
				FROM dbo.CVISMEDPROB S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISNOTE' AS TableName
				FROM dbo.CVISNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISSERVICE' AS TableName
				FROM dbo.CVISSERVICE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISVITAL' AS TableName
				FROM dbo.CVISVITAL S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVISWORKFLOW' AS TableName
				FROM dbo.CVISWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVMPROBATTCH' AS TableName
				FROM dbo.CVMPROBATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVMPROBITEM' AS TableName
				FROM dbo.CVMPROBITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVMPROBNOTE' AS TableName
				FROM dbo.CVMPROBNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'CVMPROBWORKFLOW' AS TableName
				FROM dbo.CVMPROBWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ECG' AS TableName
				FROM dbo.ECG S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ECGATTCH' AS TableName
				FROM dbo.ECGATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ECGITEM' AS TableName
				FROM dbo.ECGITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ECGNOTE' AS TableName
				FROM dbo.ECGNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ECGVITALS' AS TableName
				FROM dbo.ECGVITALS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ECGWORKFLOW' AS TableName
				FROM dbo.ECGWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				--SELECT S.EMPLOYEE_ID, 'EXM_Attachment' AS TableName
				--FROM dbo.EXM_Attachment S
				--	INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				--UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_ClearanceAttch' AS TableName
				FROM dbo.EXM_ClearanceAttch S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_Clearance' AS TableName
				FROM dbo.EXM_Clearance S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_DECLINATION' AS TableName
				FROM dbo.EXM_DECLINATION S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_CVisit' AS TableName
				FROM dbo.EXM_CVisit S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_Hearing' AS TableName
				FROM dbo.EXM_Hearing S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				--SELECT S.EMPLOYEE_ID, 'EXM_Hearing_Test_ID' AS TableName
				--FROM dbo.EXM_Hearing_Test_ID S
				--	INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				--UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_HearingBaselineRevisionHistory' AS TableName
				FROM dbo.EXM_HearingBaselineRevisionHistory S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_MedicalReviewFindings' AS TableName
				FROM dbo.EXM_MedicalReviewFindings S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_MedicalReviewIssues' AS TableName
				FROM dbo.EXM_MedicalReviewIssues S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_OptionsXref' AS TableName
				FROM dbo.EXM_OptionsXref S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_ResultAbnormalStatus' AS TableName
				FROM dbo.EXM_ResultAbnormalStatus S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEEID, 'EXM_RuleLogTemplateTable' AS TableName
				FROM dbo.EXM_RuleLogTemplateTable S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEEID
				UNION ALL

				--SELECT S.EMPLOYEE_ID, 'EXM_VendorTestRef' AS TableName
				--FROM dbo.EXM_VendorTestRef S
				--	INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				--UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_Vision' AS TableName
				FROM dbo.EXM_Vision S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXM_VisionOther' AS TableName
				FROM dbo.EXM_VisionOther S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXMPGM_Exam_Cycle' AS TableName
				FROM dbo.EXMPGM_Exam_Cycle S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXMPGM_Pers_PersonnelGroup' AS TableName
				FROM dbo.EXMPGM_Pers_PersonnelGroup S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'EXMPGM_Required_Exam' AS TableName
				FROM dbo.EXMPGM_Required_Exam S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ExmSchd_Personnel' AS TableName
				FROM dbo.ExmSchd_Personnel S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ExmSchd_PersonnelRequiredExams' AS TableName
				FROM dbo.ExmSchd_PersonnelRequiredExams S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARATTCH' AS TableName
				FROM dbo.HEARATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARDIAGNOSIS' AS TableName
				FROM dbo.HEARDIAGNOSIS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARING' AS TableName
				FROM dbo.HEARING S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARITEM' AS TableName
				FROM dbo.HEARITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARJOB' AS TableName
				FROM dbo.HEARJOB S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARNOTE' AS TableName
				FROM dbo.HEARNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARPOSITION' AS TableName
				FROM dbo.HEARPOSITION S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARTASK' AS TableName
				FROM dbo.HEARTASK S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'HEARWORKFLOW' AS TableName
				FROM dbo.HEARWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ILOX' AS TableName
				FROM dbo.ILOX S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ILOXATTCH' AS TableName
				FROM dbo.ILOXATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ILOXDIAGNOSIS' AS TableName
				FROM dbo.ILOXDIAGNOSIS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ILOXITEM' AS TableName
				FROM dbo.ILOXITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ILOXNOTE' AS TableName
				FROM dbo.ILOXNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ILOXWORKFLOW' AS TableName
				FROM dbo.ILOXWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'IMMUNIZATION' AS TableName
				FROM dbo.IMMUNIZATION S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'IMUNATTCH' AS TableName
				FROM dbo.IMUNATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'IMUNITEM' AS TableName
				FROM dbo.IMUNITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'IMUNNOTE' AS TableName
				FROM dbo.IMUNNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'IMUNWORKFLOW' AS TableName
				FROM dbo.IMUNWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'INJURYILLNESS' AS TableName
				FROM dbo.INJURYILLNESS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.USER_EMPLOYEE_ID, 'INSTRACTIVITY' AS TableName
				FROM dbo.INSTRACTIVITY S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.USER_EMPLOYEE_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'INSTRCOGPERSON' AS TableName
				FROM dbo.INSTRCOGPERSON S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'NOISEEXP' AS TableName
				FROM dbo.NOISEEXP S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'NOISEMEAS' AS TableName
				FROM dbo.NOISEMEAS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'NOIXATTCH' AS TableName
				FROM dbo.NOIXATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'NOIXITEM' AS TableName
				FROM dbo.NOIXITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'NOIXNOTE' AS TableName
				FROM dbo.NOIXNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'NOIXWORKFLOW' AS TableName
				FROM dbo.NOIXWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ORGCONTACT' AS TableName
				FROM dbo.ORGCONTACT S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'ORGINFOCOGPERSON' AS TableName
				FROM dbo.ORGINFOCOGPERSON S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'PPEUSE' AS TableName
				FROM dbo.PPEUSE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'PPEUSEATTACH' AS TableName
				FROM dbo.PPEUSEATTACH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'PPEUSEISSUED' AS TableName
				FROM dbo.PPEUSEISSUED S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'PPEUSEITEM' AS TableName
				FROM dbo.PPEUSEITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'PPEUSENOTE' AS TableName
				FROM dbo.PPEUSENOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'PPEUSEWORKFLOW' AS TableName
				FROM dbo.PPEUSEWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'QUESASK' AS TableName
				FROM dbo.QUESASK S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'QUESATTCH' AS TableName
				FROM dbo.QUESATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'QUESITEM' AS TableName
				FROM dbo.QUESITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'QUESTIONNAIRE' AS TableName
				FROM dbo.QUESTIONNAIRE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'RESPFIT' AS TableName
				FROM dbo.RESPFIT S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'RESPFITATTCH' AS TableName
				FROM dbo.RESPFITATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'RESPFITITEM' AS TableName
				FROM dbo.RESPFITITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'RESPFITNOTE' AS TableName
				FROM dbo.RESPFITNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'RESPFITWORKFLOW' AS TableName
				FROM dbo.RESPFITWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPIROATTCH' AS TableName
				FROM dbo.SPIROATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPIRODIAGNOSIS' AS TableName
				FROM dbo.SPIRODIAGNOSIS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPIROEFFORT' AS TableName
				FROM dbo.SPIROEFFORT S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPIROITEM' AS TableName
				FROM dbo.SPIROITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPIROMETRY' AS TableName
				FROM dbo.SPIROMETRY S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPIRONOTE' AS TableName
				FROM dbo.SPIRONOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPIROWORKFLOW' AS TableName
				FROM dbo.SPIROWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPUTUMATTCH' AS TableName
				FROM dbo.SPUTUMATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPUTUMITEM' AS TableName
				FROM dbo.SPUTUMITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPUTUMNOTE' AS TableName
				FROM dbo.SPUTUMNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPUTUMSAMPLE' AS TableName
				FROM dbo.SPUTUMSAMPLE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'SPUTUMWORKFLOW' AS TableName
				FROM dbo.SPUTUMWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'URINEATTCH' AS TableName
				FROM dbo.URINEATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'URINEITEM' AS TableName
				FROM dbo.URINEITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'URINENOTE' AS TableName
				FROM dbo.URINENOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'URINERESULT' AS TableName
				FROM dbo.URINERESULT S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'URINESAMPLE' AS TableName
				FROM dbo.URINESAMPLE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'URINEWORKFLOW' AS TableName
				FROM dbo.URINEWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'VISION' AS TableName
				FROM dbo.VISION S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'VISNATTCH' AS TableName
				FROM dbo.VISNATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'VISNDIAGNOSIS' AS TableName
				FROM dbo.VISNDIAGNOSIS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'VISNITEM' AS TableName
				FROM dbo.VISNITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'VISNNOTE' AS TableName
				FROM dbo.VISNNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'VISNWORKFLOW' AS TableName
				FROM dbo.VISNWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'XRAY' AS TableName
				FROM dbo.XRAY S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'XRAYATTCH' AS TableName
				FROM dbo.XRAYATTCH S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'XRAYBODYPART' AS TableName
				FROM dbo.XRAYBODYPART S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'XRAYDIAGNOSIS' AS TableName
				FROM dbo.XRAYDIAGNOSIS S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'XRAYITEM' AS TableName
				FROM dbo.XRAYITEM S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'XRAYNOTE' AS TableName
				FROM dbo.XRAYNOTE S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
				UNION ALL

				SELECT S.EMPLOYEE_ID, 'XRAYWORKFLOW' AS TableName
				FROM dbo.XRAYWORKFLOW S
					INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.Employee_ID
			) T
	END

IF (SELECT COUNT(EMPLOYEE_ID) FROM #temp_TESTS) > 0
BEGIN

	SELECT * , 'Employee still has tests in this table' AS Comments FROM #temp_TESTS
	ROLLBACK
	PRINT 'An Unexpected error occurred during delete. The TRANSACTION has been rolled back.'
END
ELSE
BEGIN
-- =======================================================================================================================================
-- PERSONNEL 
	-- if they've provided a SPECIFIC person without other filters, DELETE it
	IF (@PARM_INTERNALID IS NOT NULL AND @PARM_table IS NULL AND @PARM_BATCHID IS NULL AND @PARM_delete = @CONST_DELETEFLAG)
	BEGIN
		DELETE FROM dbo.PERSONNEL
		FROM dbo.PERSONNEL B
			INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = B.Employee_ID
	END

-- =======================================================================================================================================
-- BATCH or BATCHes
	-- if they've provided a SPECIFIC batch without other filters, make sure it is DELETED 
	IF (@PARM_BATCHID IS NOT NULL AND @PARM_table IS NULL AND @PARM_INTERNALID IS NULL AND @PARM_delete = @CONST_DELETEFLAG)
	BEGIN
		DELETE FROM dbo.BATCH
		FROM dbo.BATCH
		WHERE BATCH_ID = @PARM_BATCHID
	END
-- =======================================================================================================================================
END
	END TRY

	BEGIN CATCH
		IF @@TRANCOUNT > 0 
		BEGIN
			ROLLBACK
			PRINT 'An Unexpected error occurred during delete. The TRANSACTION has been rolled back.'
			SELECT 4
		END
	END CATCH

	COMMIT
	PRINT 'EMPLOYEE(s) DELETED'

-- =======================================================================================================================================
-- CLEANUP
	DROP TABLE #temp_PERSONS
	DROP TABLE #temp_TESTS

--END
--GO

--SELECT * FROM dbo.uf_EXM_ParticipantExams('1000510')
