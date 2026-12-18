USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_ParticipantBatch_Delete]    Script Date: 6/18/2015 2:58:46 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[up_EXM_ParticipantBatch_Delete]
		@PARM_INTERNALID	varchar(25) = NULL,		-- participant on which to filter test copy
		@PARM_BATCHID		varchar(20) = NULL,		-- batch on which to filter test copy
		@PARM_DATE			datetime = NULL,		-- optional test date
		@PARM_TIME			datetime = NULL,		-- optional test time
		@PARM_table			varchar(40) = NULL,			-- table from which the tests will be copied
		@PARM_delete		varchar(20) = NULL		-- non-NULL deletes the persons and batches if no other tests exist?
AS
-- =============================================
-- Author:		Jps
-- Create date: 11/21/2011
-- 
-- Deletes a series of batch-identified, 
-- person-identified (or both) records from the 
-- specified table from the target database.
--
-- Table is passed in by name to consolidate the 
-- code into a single area
--
-- RETURNS:
-- <0 on error, >0 on success
-- =============================================
BEGIN

/*
DECLARE		@PARM_table			varchar(40)
DECLARE		@PARM_BATCHID			varchar(40)
DECLARE		@PARM_INTERNALID	varchar(40)
--SET @PARM_table = 'VISION'
--SET @PARM_INTERNALID = '1039384'
SET @PARM_BATCHID = '113705'
*/
-- check parameters
	IF ((@PARM_BATCHID IS NULL) AND (@PARM_INTERNALID IS NULL))
		RETURN ( -1 )
	IF (@PARM_BATCHID IS NOT NULL) AND ((SELECT BATCH_ID FROM dbo.BATCH WHERE BATCH_ID = @PARM_BATCHID) IS NULL)
		RETURN ( -2 )
	IF (@PARM_INTERNALID IS NOT NULL) AND ((SELECT EMPLOYEE_ID FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @PARM_INTERNALID) IS NULL)
		RETURN ( -3 )

	DECLARE	@CONST_DELETEFLAG	VarChar(20)
	SET @CONST_DELETEFLAG = 'DELETE'

	IF @PARM_table IS NOT NULL
		SET @PARM_table = UPPER(@PARM_table)
-- =======================================================================================================================================
-- NEVER modify or delete the REFERENTIAL tables (DIAGNOSIS, INSTRUMENT, IMMUNSCHED, PPE, etc.)


-- =======================================================================================================================================
-- PERSONNEL - select a list of all relevant people
-- table will be used to delete people without any other tests
	SELECT		EMPLOYEE_ID
	INTO		#temp_PERSONS
	FROM		dbo.PERSONNEL
	WHERE		((@PARM_INTERNALID IS NOT NULL) AND (EMPLOYEE_ID = @PARM_INTERNALID))
				OR
				(EMPLOYEE_ID IN (SELECT Internal_ID FROM dbo.uf_EXM_BatchParticipantTests(NULL, @PARM_BATCHID, @PARM_INTERNALID)))


-- =======================================================================================================================================
-- BLOOD-series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 5) = 'BLOOD')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN
					(
						SELECT	*
						FROM	dbo.BLOODSAMPLE
						WHERE	( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
								AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND LEFT(S.TABLE_REF, 5) = 'BLOOD'
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN
					(
						SELECT	*
						FROM	dbo.BLOODSAMPLE
						WHERE	( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
								AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND LEFT(S.TABLE_REF, 5) = 'BLOOD'
	-- BLOODSAMPLE
		DELETE FROM	dbo.BLOODSAMPLE
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- BLOODRESULT, BLOODNOTE, etc - deleted in cascade
	END



-- =======================================================================================================================================
-- CVISIT-series tables (Vitals)
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 4) = 'CVIS')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.CVISIT AS S
						WHERE		( (@PARM_BATCHID IS NULL OR S.BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR S.EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (VISIT_DATE = @PARM_DATE AND VISIT_TIME = @PARM_TIME))
					)AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.VISIT_DATE AND S.TEST_TIME = B.VISIT_TIME AND S.TABLE_REF = 'CVISIT'
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.CVISIT AS S
						WHERE		( (@PARM_BATCHID IS NULL OR S.BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR S.EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (VISIT_DATE = @PARM_DATE AND VISIT_TIME = @PARM_TIME))
					)AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.VISIT_DATE AND S.TEST_TIME = B.VISIT_TIME AND S.TABLE_REF = 'CVISIT'
	-- EXM_CVISIT
		DELETE FROM	dbo.EXM_CVISIT
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (VISIT_DATE = @PARM_DATE AND VISIT_TIME = @PARM_TIME))
	-- CVISIT
		DELETE FROM	dbo.CVISIT
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (VISIT_DATE = @PARM_DATE AND VISIT_TIME = @PARM_TIME))
		-- CVISVITALS, CVISNOTE - deleted in cascade
	END



-- =======================================================================================================================================
-- ECG -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 3) = 'ECG')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.ECG AS S
						WHERE		( (@PARM_BATCHID IS NULL OR S.BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR S.EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					)AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.TABLE_REF = 'ECG'
	-- EXM_OptionsXRef = ECG classifications and findings
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.ECG AS S
						WHERE		( (@PARM_BATCHID IS NULL OR S.BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR S.EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					)AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.TABLE_REF = 'ECG'
	-- ECG
		DELETE FROM	dbo.ECG
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- ECGNOTE - deleted in cascade
	END



-- =======================================================================================================================================
-- EXM_CLEARANCE -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 5) = 'CLEAR')
	BEGIN
	-- EXM_MedicalReviewIssues for Clearances
		DELETE FROM	dbo.EXM_MedicalReviewIssues
		FROM		dbo.EXM_MedicalReviewIssues AS S
					INNER JOIN 
					(
						SELECT	*
						FROM	dbo.EXM_Clearance
						WHERE	( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
								AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.REVIEW_CATEGORY_ID = B.REVIEW_CATEGORY_ID
	-- EXM_MedicalReviewFindings for Clearances
		DELETE FROM	dbo.EXM_MedicalReviewFindings
		FROM		dbo.EXM_MedicalReviewFindings AS S
					INNER JOIN 
					(
						SELECT	*
						FROM	dbo.EXM_Clearance
						WHERE	( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
								AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.REVIEW_CATEGORY_ID = B.REVIEW_CATEGORY_ID
	-- EXM_CLEARANCE
		DELETE FROM	dbo.EXM_Clearance
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
	END



-- =======================================================================================================================================
-- HEARING-series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 4) = 'HEAR')
	BEGIN
	-- EXM_MedicalReviewIssues for Hearing
		DELETE FROM	dbo.EXM_MedicalReviewIssues
		FROM		dbo.EXM_MedicalReviewIssues AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.HEARING
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.REVIEW_CATEGORY_ID = 15
	-- EXM_MedicalReviewFindings for Hearing
		DELETE FROM	dbo.EXM_MedicalReviewFindings
		FROM		dbo.EXM_MedicalReviewFindings AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.HEARING
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.REVIEW_CATEGORY_ID = 15
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.HEARING
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.TABLE_REF = 'HEARING'
	-- EXM_HEARING
		DELETE FROM	dbo.EXM_HEARING
		FROM		dbo.EXM_HEARING AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.HEARING
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME
	-- HEARING
		DELETE FROM	dbo.HEARING
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- HEARNOTE - deleted in cascade
	END



-- =======================================================================================================================================
-- ILOX -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 4) = 'ILOX')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.ILOX
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.TABLE_REF = 'ILOX'
	-- EXM_OptionsXRef = ILOX classifications and findings
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.ILOX
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.BATCH_ID = B.BATCH_ID AND S.TABLE_REF = 'ILOX'
	-- ILOX
		DELETE FROM dbo.ILOX
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- ILOXNOTE - deleted in cascade
	END



-- =======================================================================================================================================
-- IMMUNIZATION -series tables
	IF (@PARM_table IS NULL) OR (@PARM_table = 'IMMUNIZATION')
	BEGIN
	-- IMMUNIZATION
		DELETE FROM	dbo.IMMUNIZATION
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND (@PARM_DATE IS NULL OR IMMUNIZATION_DATE = @PARM_DATE)
	END



-- =======================================================================================================================================
-- QUESTIONNAIRE -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 4) = 'QUES')
	BEGIN
	-- QUESTIONNAIRE
		DELETE FROM	dbo.QUESTIONNAIRE
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (APPLY_DATE = @PARM_DATE AND APPLY_TIME = @PARM_TIME))
	END



-- =======================================================================================================================================
-- RESPFIT -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 7) = 'RESPFIT')
	BEGIN
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.RESPFIT
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (START_DATE = @PARM_DATE AND START_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.START_DATE AND S.TEST_TIME = B.START_TIME AND S.BATCH_ID = B.BATCH_ID AND S.TABLE_REF = 'RESPFIT'
	-- RESPFIT
		DELETE FROM	dbo.RESPFIT
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (START_DATE = @PARM_DATE AND START_TIME = @PARM_TIME))
		-- RESPFITNOTE, etc. - deleted in cascade
	END



-- =======================================================================================================================================
-- SPRIROMETRY -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 5) = 'SPIRO')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.SPIROMETRY
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.TABLE_REF = 'SPIROMETRY'
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.SPIROMETRY
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.BATCH_ID = B.BATCH_ID AND S.TABLE_REF = 'SPIROMETRY'
	-- SPIROMETRY
		DELETE FROM	dbo.SPIROMETRY
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- SPIROEFFORT, SPIRONOTE, etc. - deleted in cascade
	END



-- =======================================================================================================================================
-- URINE -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 5) = 'URINE')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN
					(
						SELECT		S.EMPLOYEE_ID, S.TEST_DATE, S.TEST_TIME, S.BATCH_ID
						FROM		dbo.URINESAMPLE AS S
						WHERE		( (@PARM_BATCHID IS NULL OR S.BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR S.EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND LEFT(S.TABLE_REF, 5) = 'URINE'
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
--		SELECT		S.option_type, S.option_id, S.table_ref, S.EMPLOYEE_ID, S.TEST_DATE, S.TEST_TIME, S.BATCH_ID, S.other_key2, S.created, S.created_by, S.MOD_DATE_TIME, S.MOD_USR_NAME, S.notes, S.date_start, S.date_stop, S.owner
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN
					(
						SELECT		S.EMPLOYEE_ID, S.TEST_DATE, S.TEST_TIME, S.BATCH_ID
						FROM		dbo.URINESAMPLE AS S
						WHERE		( (@PARM_BATCHID IS NULL OR S.BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR S.EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND LEFT(S.TABLE_REF, 5) = 'URINE'
	-- URINESAMPLE
		DELETE		
		FROM		dbo.URINESAMPLE
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- URINERESULT, URINENOTE, etc. - deleted in cascade
	END



-- =======================================================================================================================================
-- SPUTUM -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 6) = 'SPUTUM')
	BEGIN
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.SPUTUMSAMPLE
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.BATCH_ID = B.BATCH_ID AND LEFT(S.TABLE_REF, 6) = 'SPUTUM'
	-- SPUTUM
		DELETE FROM	dbo.SPUTUMSAMPLE
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- SPUTUMNOTE, etc. - deleted in cascade
	END



-- =======================================================================================================================================
-- VISION -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 3) = 'VIS')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM	dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN
					(
						SELECT		*
						FROM		dbo.VISION
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.TABLE_REF = 'VISION'
	-- EXM_OptionsXRef = QCS codes
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.VISION
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.BATCH_ID = B.BATCH_ID AND S.TABLE_REF = 'VISION'
	-- EXM_VISION
		DELETE FROM	dbo.EXM_VISION
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))

	-- EXM_VisionOther
		DELETE FROM	dbo.EXM_VisionOther
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))

	-- VISION
		DELETE FROM	dbo.VISION
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- VISNNOTE, etc. - deleted in cascade
	END



-- =======================================================================================================================================
-- XRAY -series tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 4) = 'XRAY')
	BEGIN
	-- EXM_ResultAbnormalStatus = Abnormal Flags
		DELETE FROM dbo.EXM_ResultAbnormalStatus
		FROM		dbo.EXM_ResultAbnormalStatus AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.XRAY
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.TABLE_REF = 'XRAY'
	-- EXM_OptionsXRef = XRAY classifications and findings
		DELETE FROM	dbo.EXM_OptionsXRef
		FROM		dbo.EXM_OptionsXRef AS S
					INNER JOIN 
					(
						SELECT		*
						FROM		dbo.XRAY
						WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
									AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
					) AS B ON S.EMPLOYEE_ID = B.EMPLOYEE_ID AND S.TEST_DATE = B.TEST_DATE AND S.TEST_TIME = B.TEST_TIME AND S.BATCH_ID = B.BATCH_ID AND S.TABLE_REF = 'XRAY'
	-- XRAY
		DELETE FROM	dbo.XRAY
		WHERE		( (@PARM_BATCHID IS NULL OR BATCH_ID = @PARM_BATCHID) AND (@PARM_INTERNALID IS NULL OR EMPLOYEE_ID = @PARM_INTERNALID) )
					AND ((@PARM_DATE IS NULL AND @PARM_TIME IS NULL) OR (TEST_DATE = @PARM_DATE AND TEST_TIME = @PARM_TIME))
		-- XRAYNOTE, etc. - deleted in cascade
	END

-- =======================================================================================================================================
-- EXMPGM Tables
	IF (@PARM_table IS NULL) OR (LEFT(@PARM_table, 6) = 'EXMPGM')
	BEGIN
		-- if they've provided a SPECIFIC person without other filters, DELETE it
		IF (@PARM_INTERNALID IS NOT NULL AND @PARM_BATCHID IS NULL AND (@PARM_delete IS NOT NULL AND @PARM_delete = @CONST_DELETEFLAG))
		BEGIN
			DELETE
			FROM	dbo.EXMPGM_Exam_Cycle
			WHERE	EMPLOYEE_ID = @PARM_INTERNALID

			DELETE
			FROM	dbo.EXMPGM_Required_Exam
			WHERE	EMPLOYEE_ID = @PARM_INTERNALID

			DELETE
			FROM	dbo.EXMPGM_Pers_PersonnelGroup
			WHERE	EMPLOYEE_ID = @PARM_INTERNALID
		END
	END




-- =======================================================================================================================================
-- PERSONNEL and EXMPGM tables
	-- if they've provided a SPECIFIC person without other filters, DELETE it
	IF (@PARM_INTERNALID IS NOT NULL AND @PARM_table IS NULL AND @PARM_BATCHID IS NULL AND (@PARM_delete IS NOT NULL AND @PARM_delete = @CONST_DELETEFLAG))
	BEGIN

		DELETE
		FROM	dbo.EXMPGM_Exam_Cycle
		WHERE	EMPLOYEE_ID = @PARM_INTERNALID

		DELETE
		FROM	dbo.EXMPGM_Required_Exam
		WHERE	EMPLOYEE_ID = @PARM_INTERNALID

		DELETE
		FROM	dbo.EXMPGM_Pers_PersonnelGroup
		WHERE	EMPLOYEE_ID = @PARM_INTERNALID

		DELETE
		FROM	dbo.PERSONNEL
		WHERE	EMPLOYEE_ID = @PARM_INTERNALID
		-- PERSPOSITION, etc. - deleted in cascade
	END
	-- if they've selected a batch and there are affected people who have no other tests
	IF (@PARM_BATCHID IS NOT NULL AND (SELECT COUNT(EMPLOYEE_ID) FROM #temp_PERSONS) > 0 AND (@PARM_delete IS NOT NULL AND @PARM_delete = @CONST_DELETEFLAG))
	BEGIN
		-- DELETE all people without tests
		DELETE
		FROM	dbo.EXMPGM_Exam_Cycle
		WHERE	EMPLOYEE_ID IN (
									SELECT	EMPLOYEE_ID
									FROM	(
												SELECT	EMPLOYEE_ID, (SELECT SUM(ISNULL(tests, 0)) FROM dbo.uf_EXM_ParticipantExams(EMPLOYEE_ID)) as tests 
												FROM	#temp_PERSONS
											) AS X
									WHERE	ISNULL(tests, 0) = 0
								)
		DELETE
		FROM	dbo.EXMPGM_Required_Exam
		WHERE	EMPLOYEE_ID IN (
									SELECT	EMPLOYEE_ID
									FROM	(
												SELECT	EMPLOYEE_ID, (SELECT SUM(ISNULL(tests, 0)) FROM dbo.uf_EXM_ParticipantExams(EMPLOYEE_ID)) as tests 
												FROM	#temp_PERSONS
											) AS X
									WHERE	ISNULL(tests, 0) = 0
								)
		DELETE
		FROM	dbo.EXMPGM_Pers_PersonnelGroup
		WHERE	EMPLOYEE_ID IN (
									SELECT	EMPLOYEE_ID
									FROM	(
												SELECT	EMPLOYEE_ID, (SELECT SUM(ISNULL(tests, 0)) FROM dbo.uf_EXM_ParticipantExams(EMPLOYEE_ID)) as tests 
												FROM	#temp_PERSONS
											) AS X
									WHERE	ISNULL(tests, 0) = 0
								)
		DELETE
		FROM	dbo.PERSONNEL
		WHERE	EMPLOYEE_ID IN (
									SELECT	EMPLOYEE_ID
									FROM	(
												SELECT	EMPLOYEE_ID, (SELECT SUM(ISNULL(tests, 0)) FROM dbo.uf_EXM_ParticipantExams(EMPLOYEE_ID)) as tests 
												FROM	#temp_PERSONS
											) AS X
									WHERE	ISNULL(tests, 0) = 0
								)
	END
				

-- =======================================================================================================================================
-- BATCH or BATCHes
	-- if they've provided a SPECIFIC batch without other filters, make sure it is DELETED 
	IF (@PARM_BATCHID IS NOT NULL AND @PARM_table IS NULL AND @PARM_INTERNALID IS NULL AND (@PARM_delete IS NOT NULL AND @PARM_delete = @CONST_DELETEFLAG))
	BEGIN
		DELETE
		FROM	dbo.BATCH
		WHERE	BATCH_ID = @PARM_BATCHID
	END


-- =======================================================================================================================================
-- CLEANUP
	DROP TABLE #temp_PERSONS


	-- report SUCCESS
	RETURN	( 1 )		
END

/*
 TEST BENCH
EXEC @result = up_EXM_ParticipantBatch_Delete @PARM_INTERNALID, @PARM_BATCHID, @PARM_DATE, @PARM_TIME, @PARM_table, @PARM_delete

up_EXM_ParticipantBatch_Delete NULL, @PARM_BATCHID, NULL, NULL, NULL, NULL							Delete tests from all tables for all personnel in batch, and deletes the batch


EXEC  up_EXM_ParticipantBatch_Delete '1309296', '183069', Null, Null, 'RESPFIT', Null


DECLARE @result varchar(20)
EXEC @result = DataPipe_TEST.dbo.up_EXM_ParticipantBatch_Copy '1232298', NULL, NULL, 'DataPipe_DELETED', NULL, NULL, NULL, NULL		-- all for person to DELETED (same ID's)
SELECT @result
EXEC DataPipe_DELETED.dbo.up_EXM_ParticipantBatch_Delete '1232298', NULL, NULL, NULL, NULL, 'DELETE P&Bs'

DECLARE @result varchar(20)
EXEC @result = DataPipe_TEST.dbo.up_EXM_ParticipantBatch_Copy NULL, '148313', NULL, 'DataPipe_DELETED', NULL, NULL, NULL, NULL		-- all for batch to DELETED (same ID's)
SELECT @result
EXEC DataPipe_DELETED.dbo.up_EXM_ParticipantBatch_Delete NULL, '148313', NULL, NULL, NULL, 'DELETE P&Bs'

DECLARE @result varchar(20)
EXEC @result = DataPipe_TEST.dbo.up_EXM_ParticipantBatch_Copy '1232308', NULL, NULL, 'DataPipe_DELETED', NULL, NULL, NULL, NULL			-- all for person to DELETED (same ID's)
SELECT @result
EXEC @result = DataPipe_DELETED.dbo.up_EXM_ParticipantBatch_Delete '1232308', '148313', NULL, NULL, 'VISION', 'DELETE P&Bs'						-- removes 6/1/2006 from vision
SELECT @result
EXEC @result = DataPipe_DELETED.dbo.up_EXM_ParticipantBatch_Delete '1232308', NULL, '2005-06-23', '00:00:00.000', NULL, 'DELETE P&Bs'			-- removes 6/23/2005 from all
SELECT @result
EXEC @result = DataPipe_DELETED.dbo.up_EXM_ParticipantBatch_Delete '1232308', NULL, NULL, NULL, NULL, 'DELETE P&Bs'			-- removes  all
SELECT @result

-- see and clean results
select	* from	DataPipe_DELETED.dbo.PERSONNEL
select	* from	DataPipe_DELETED.dbo.BATCH
select	* from	DataPipe_DELETED.dbo.BLOODSAMPLE
select	* from	DataPipe_DELETED.dbo.BLOODRESULT
select	* from	DataPipe_DELETED.dbo.CVISIT
select	* from	DataPipe_DELETED.dbo.CVISVITAL
select	* from	DataPipe_DELETED.dbo.EXM_CLEARANCE
select	* from	DataPipe_DELETED.dbo.ECG
select	* from	DataPipe_DELETED.dbo.HEARING
select	* from	DataPipe_DELETED.dbo.ILOX
select	* from	DataPipe_DELETED.dbo.RESPFIT
select	* from	DataPipe_DELETED.dbo.SPIROMETRY
select	* from	DataPipe_DELETED.dbo.URINESAMPLE
select	* from	DataPipe_DELETED.dbo.URINERESULT
select	* from	DataPipe_DELETED.dbo.VISION
select	* from	DataPipe_DELETED.dbo.XRAY
select	* from	DataPipe_DELETED.dbo.EXM_ResultAbnormalStatus
select	* from	DataPipe_DELETED.dbo.EXM_OptionsXRef

*/







GO


