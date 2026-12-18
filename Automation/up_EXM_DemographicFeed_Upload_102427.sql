/*
UPDATE dbo.EXM_EMPLOYEE_FEED_102427
SET ORG9_ID = CASE LOG_ID
				WHEN 11 THEN '159050'
				WHEN 12 THEN '275172'
				WHEN 13 THEN '159035'
				WHEN 14 THEN '159044'
				WHEN 15 THEN '157716'
				WHEN 16 THEN '157710' END

WHERE LOG_ID > 10

UPDATE P
SET P.SECOND_ID = T.SECOND_ID
	, P.MOD_DATE_TIME = GETDATE()
	, P.MOD_USR_NAME = SYSTEM_USER
FROM dbo.EXM_EMPLOYEE_FEED_102427 T
	INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = '102427' 
							AND P.LAST_NAME = T.LAST_NAME
							AND P.FIRST_NAME = T.FIRST_NAME
							AND P.BIRTH_DATE = T.BIRTH_DATE
							AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
WHERE T.LOG_ID > 10
	AND T.EMPLOYEE_ID IS NULL

UPDATE T
SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
FROM dbo.EXM_EMPLOYEE_FEED_102427 T
	INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = '102427' 
							AND P.SECOND_ID = T.SECOND_ID
WHERE T.LOG_ID > 10
	AND T.EMPLOYEE_ID IS NULL

UPDATE dbo.PERSONNEL
SET EMPLOYMENT_STATUS = 'NLE'
	, MOD_DATE_TIME = getdate()
	, MOD_USR_NAME = SYSTEM_USER
WHERE ORG2_ID = '102427' 
	AND CHARINDEX('U', SECOND_ID) = 0
	AND EMPLOYMENT_STATUS <> 'NLE'
*/
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_UPDATE_PERSONNEL'))
		DROP TABLE #TMP_UPDATE_PERSONNEL

		CREATE TABLE #TMP_UPDATE_PERSONNEL
		(
			EMPLOYEE_ID			VARCHAR(25)  
			, SECOND_ID			VARCHAR(25) 
			, LAST_NAME			VARCHAR(30) 
			, FIRST_NAME		VARCHAR(30) 
			, ORG2_ID			VARCHAR(12) 
			, ORG9_ID			VARCHAR(12) 
			, BIRTH_DATE		DATETIME 
			, GENDER			VARCHAR(50) 
			, FIRST_START_DATE	DATETIME 
			, CURRENT_START_DATE DATETIME 
			, EMPLOYMENT_STATUS	VARCHAR(50) 
			, CompSTR			VARCHAR(8000)
		) 

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_EXISTING_PERSONNEL'))
		DROP TABLE #TMP_EXISTING_PERSONNEL

		CREATE TABLE #TMP_EXISTING_PERSONNEL
		(
			EMPLOYEE_ID			VARCHAR(25)  
			, SECOND_ID			VARCHAR(25) 
			, LAST_NAME			VARCHAR(30) 
			, FIRST_NAME		VARCHAR(30) 
			, MIDDLE_NAME		VARCHAR(30) 
			, NICKNAME			VARCHAR(30) 
			, ORG2_ID			VARCHAR(12) 
			, ORG9_ID			VARCHAR(12) 
			, BIRTH_DATE		DATETIME 
			, GENDER			VARCHAR(50) 
			, FIRST_START_DATE	DATETIME 
			, CURRENT_START_DATE DATETIME 
			, EMPLOYMENT_STATUS	VARCHAR(50) 
			, CompSTR			VARCHAR(8000)
		)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_NEW_PERSONNEL'))
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		ID INT IDENTITY(1,1)
		, EMPLOYEE_ID		VARCHAR(25) 
		, MOD_USR_NAME		VARCHAR(20) 
		, MOD_DATE_TIME		DATETIME 
		, SECOND_ID			VARCHAR(25) 
		, LAST_NAME			VARCHAR(30) 
		, FIRST_NAME		VARCHAR(30) 
		, EMPLOYMENT_STATUS VARCHAR(12) 
		, FIRST_START_DATE	DATETIME 
		, CURRENT_START_DATE DATETIME 
		, GENDER			VARCHAR(6)
		, BIRTH_DATE		DATETIME
		, ESTAB_NUM			VARCHAR(1)
		, EMPLOYEE_TYPE		VARCHAR(12)
		, ORG1_ID			VARCHAR(12) 
		, ORG2_ID			VARCHAR(12) 
		, ORG9_ID			VARCHAR(12) 
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_FEED_DEPT_JOB'))
	DROP TABLE #TMP_FEED_DEPT_JOB;

	CREATE TABLE #TMP_FEED_DEPT_JOB
	(
		EMPLOYEE_ID		VARCHAR(25)
		, DEPARTMENT	VARCHAR(50)
		, JOB			VARCHAR(50)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_DEPARTMENT'))
	DROP TABLE #TMP_DEPARTMENT;

	CREATE TABLE #TMP_DEPARTMENT
	(
		EMPLOYEE_ID		VARCHAR(25)
		, TASK_ID	VARCHAR(12)
		, FROM_DATE		DATETIME
		, DESCRIPTION	VARCHAR(50)
	)

/*
	-- ============================================================================================================
		-- Prepare to update Personnel records
		-- Create #TMP_UPDATE_PERSONNEL table
	-- ============================================================================================================
	PRINT 'Create #TMP_UPDATE_PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE
										, GENDER, FIRST_START_DATE, CURRENT_START_DATE, EMPLOYMENT_STATUS, CompSTR)
		SELECT	EMPLOYEE_ID			
				, SECOND_ID			
				, LAST_NAME			
				, FIRST_NAME		
				, ORG2_ID			
				, ORG9_ID			
				, BIRTH_DATE		
				, GENDER			
				, FIRST_START_DATE	
				, FIRST_START_DATE AS CURRENT_START_DATE
				, 'Active' AS EMPLOYMENT_STATUS	
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(ORG2_ID,'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE), '') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ CONVERT(VARCHAR(12), 'Active')
					AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_102427
		WHERE LOG_ID > 10
			AND EMPLOYEE_ID IS NOT NULL

	--SELECT * FROM #TMP_UPDATE_PERSONNEL

	-- ============================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Create #TMP_EXISTING_PERSONNEL table: ' +CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE
										, GENDER, FIRST_START_DATE, CURRENT_START_DATE, EMPLOYMENT_STATUS, CompSTR)
		SELECT	EMPLOYEE_ID			
				, SECOND_ID			
				, LAST_NAME			
				, FIRST_NAME		
				, ORG2_ID			
				, ORG9_ID			
				, BIRTH_DATE		
				, GENDER			
				, FIRST_START_DATE	
				, CURRENT_START_DATE
				, EMPLOYMENT_STATUS	
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(ORG2_ID,'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE), '') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ CONVERT(VARCHAR(12), EMPLOYMENT_STATUS)
					AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = '102427'

	--select * from #TMP_EXISTING_PERSONNEL

	-- ============================================================================================================
	-- Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	-- ============================================================================================================
	PRINT 'Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table:' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= SYSTEM_USER
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= U.SECOND_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.ORG9_ID				= U.ORG9_ID
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.GENDER				= U.GENDER
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	PRINT 'INSERT new employees to dbo.PERSONNEL table: ' +CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS
									, FIRST_START_DATE, CURRENT_START_DATE, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	EMPLOYEE_ID
				, SYSTEM_USER					AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')			AS SECOND_ID
				, NULLIF(LAST_NAME, '')			AS LAST_NAME
				, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF('Active','')			AS EMPLOYMENT_STATUS
				, NULLIF(FIRST_START_DATE, '')	AS FIRST_START_DATE
				, NULLIF(FIRST_START_DATE, '')	AS CURRENT_START_DATE
				, NULLIF(BIRTH_DATE, '')		AS BIRTH_DATE
				, NULLIF(GENDER,'')				AS GENDER
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, 'EXAMINETICS'					AS ORG1_ID
				, ORG2_ID						AS ORG2_ID
				, ORG9_ID						AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_102427
		WHERE LOG_ID > 10
			AND EMPLOYEE_ID IS NULL

		-- SELECT *  FROM #TMP_NEW_PERSONNEL

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_PERSONNEL)
	BEGIN
		BEGIN TRANSACTION 

		DECLARE @Count				INT 
		DECLARE @CurrentNumberOUT	INT
		DECLARE @NewSerialNumberLow INT

		SET @Count = (SELECT COUNT(*) FROM #TMP_NEW_PERSONNEL)

		EXEC dbo.up_EXM_GetSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT output

		IF @CurrentNumberOUT <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

		SET @NewSerialNumberLow = @CurrentNumberOUT - (@Count - 1)

		UPDATE #TMP_NEW_PERSONNEL 
		SET EMPLOYEE_ID = @NewSerialNumberLow + (ID - 1)

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS
									, FIRST_START_DATE, CURRENT_START_DATE, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS
					, FIRST_START_DATE, CURRENT_START_DATE, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END
	--select * from #TMP_NEW_PERSONNEL

	--===========================================================================================================================================
	-- 256 = Added new Employees into Personnel table.
	PRINT '256 = Added new Employees into Personnel table: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 256
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102427  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID > 10
		AND T.EMPLOYEE_ID IS NULL
	--===========================================================================================================================================
	-- END All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================

*/

	--=============================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
	--=============================================================================================================
	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	DECLARE @VAR_Effective_Date	DATETIME
	SET @VAR_Effective_Date		= GETDATE()

	--=============================================================================================================
	--  Create #TMP_FEED_DEPT_JOB table
	PRINT 'Create #TMP_FEED_DEPT_JOB table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_FEED_DEPT_JOB (EMPLOYEE_ID, DEPARTMENT)
		SELECT	EMPLOYEE_ID
				, DEPARTMENT AS DEPARTMENT
		FROM dbo.EXM_EMPLOYEE_FEED_102427
		WHERE LOG_ID > 10

		--SELECT * FROM #TMP_FEED_DEPT_JOB

	-- Add new Tasks to the dbo.TASKDEF table
	PRINT 'Add new Tasks to the dbo.TASKDEF table: ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @TASK_ID INT
	SET @TASK_ID = (SELECT TOP 1 CONVERT(INT, TASK_ID) FROM dbo.TASKDEF ORDER BY CONVERT(INT, TASK_ID) DESC)

	INSERT INTO dbo.TASKDEF (TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, T0)
		SELECT 	CONVERT(VARCHAR(12), @TASK_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS TASK_ID
				, VALID_START_DATE
				, MOD_USR_NAME
				, MOD_DATE_TIME
				, VALID_END_DATE
				, DESCRIPTION
				, T0
		FROM
		(
			SELECT	DISTINCT 
					 '1900-01-01 00:00:00.000'	AS VALID_START_DATE
					, SYSTEM_USER			AS MOD_USR_NAME
					, @VAR_Effective_Date		AS MOD_DATE_TIME
					, NULL						AS VALID_END_DATE
					, T.DEPARTMENT				AS DESCRIPTION
					, '102427'				AS T0
			FROM #TMP_FEED_DEPT_JOB T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = '102427'
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
			WHERE TD.DESCRIPTION IS NULL
				AND T.DEPARTMENT IS NOT NULL
		) X

	--=============================================================================================================
	--  Create #TMP_DEPARTMENT table
	PRINT 'Create #TMP_DEPARTMENT table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_DEPARTMENT
		SELECT	PT.EMPLOYEE_ID
				, PT.TASK_ID
				, PT.FROM_DATE
				, LTRIM(RTRIM(PD.DESCRIPTION)) AS DESCRIPTION
		FROM dbo.PERSTASK PT
			INNER JOIN dbo.TASKDEF PD ON PD.TASK_ID = PT.TASK_ID
			INNER JOIN 
					(
						SELECT	A.EMPLOYEE_ID
								, MAX(A.FROM_DATE) AS FROM_DATE
						FROM dbo.PERSTASK A
							INNER JOIN #TMP_FEED_DEPT_JOB B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
						GROUP BY A.EMPLOYEE_ID
					) LD ON LD.EMPLOYEE_ID = PT.EMPLOYEE_ID
							AND LD.FROM_DATE = PT.FROM_DATE
		WHERE COALESCE(PT.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))

		--SELECT * FROM #TMP_DEPARTMENT WHERE EMPLOYEE_ID = '15609207'

	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = SYSTEM_USER
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	FROM dbo.PERSTASK P
		INNER JOIN #TMP_FEED_DEPT_JOB F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN #TMP_DEPARTMENT T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND T.TASK_ID = P.TASK_ID
									AND T.FROM_DATE = P.FROM_DATE
	WHERE F.DEPARTMENT <> T.DESCRIPTION
		AND P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new job
	PRINT 'Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new job: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.TASK_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, SYSTEM_USER		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM #TMP_FEED_DEPT_JOB T
			INNER JOIN dbo.TASKDEF PD ON PD.T0 = '102427'
									AND LTRIM(RTRIM(PD.DESCRIPTION)) =  T.DEPARTMENT
									AND PD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSTASK PP 
				INNER JOIN #TMP_DEPARTMENT T1 ON T1.EMPLOYEE_ID = PP.EMPLOYEE_ID
											AND T1.TASK_ID = PP.TASK_ID
											AND T1.FROM_DATE = PP.FROM_DATE
				ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.EMPLOYEE_ID IS NOT NULL
			AND (PD.TASK_ID <> PP.TASK_ID
				OR PP.TASK_ID IS NULL)
	-- ============================================================================================================
	-- Done with DEPARTMENT process
	-- ============================================================================================================