--SELECT * FROM [dbo].[uf_EXM_ClientTestLISt]('100813', NULL, '1/1/2014', '12/31/2015', NULL) WHERE EMPLOYEE_ID in ('3148889', '3136043')

DECLARE	@SourceID varchar(25)  -- employee_ID to merge INTO
DECLARE	@DestinID varchar(25)  -- merge INTO thIS EMPLOYEE_ID
DECLARE	@SuppressResultSETs varchar(10) = NULL  -- OptiONal - any value will suppress run-time result-SETs.

SET @SourceID	= '1723445'
SET @DestinID	= '1723446'

---------------------------------------------------------------------------------------------------------------------------------------------------
-- Start of Code set up already in SP
---------------------------------------------------------------------------------------------------------------------------------------------------
DECLARE @ErrORCode			INT
DECLARE	@Duplicate			INT
DECLARE	@Run_DATE			DATETIME
DECLARE	@MERGE_ID			INT
DECLARE	@EMPLOYEE_MERGE_ID	INT
DECLARE	@TABLE_NAME			VARCHAR(128)
DECLARE	@TEST_DATE			DATETIME
DECLARE	@TEST_TIME			DATETIME
DECLARE	@START_DATE			DATETIME
DECLARE	@END_DATE			DATETIME

SET @ErrORCode = 0
SET @Run_DATE = GETDATE()

SET @SuppressResultSets = COALESCE(@SuppressResultSets, 'NO')


IF EXISTS (select  * from tempdb.dbo.sysobjects o	where o.xtype in ('U')  and o.id = object_id(N'tempdb..#EXMPGM_ROWS'))						DROP TABLE #EXMPGM_ROWS;
IF EXISTS (SELECT  * FROM tempdb.dbo.sysobjects o    WHERE o.xtype in ('U')	AND o.id = object_id(N'tempdb..#MRG_EXMPGM_Exam_Cycle'))			DROP TABLE #MRG_EXMPGM_Exam_Cycle;
IF EXISTS (SELECT  * FROM tempdb.dbo.sysobjects o    WHERE o.xtype in ('U')	AND o.id = object_id(N'tempdb..#MRG_EXMPGM_Pers_PersonnelGroup'))	DROP TABLE #MRG_EXMPGM_Pers_PersonnelGroup;
IF EXISTS (SELECT  * FROM tempdb.dbo.sysobjects o    WHERE o.xtype in ('U')	AND o.id = object_id(N'tempdb..#MRG_EXMPGM_Required_Exam'))			DROP TABLE #MRG_EXMPGM_Required_Exam;

SELECT * INTO #MRG_EXMPGM_Exam_Cycle			FROM EXMPGM_Exam_Cycle			WHERE 1=2
SELECT * INTO #MRG_EXMPGM_Pers_PersonnelGroup	FROM EXMPGM_Pers_PersonnelGroup	WHERE 1=2
SELECT * INTO #MRG_EXMPGM_Required_Exam			FROM EXMPGM_Required_Exam		WHERE 1=2

------------------------------------------------------------------
CREATE TABLE #EXMPGM_ROWS 
(
	INSERT_ID			INT IDENTITY(1,1) 
	, TABLE_NAME		VARCHAR(40)
	, DateTimeConflict	BIT
	, DUPLICATE			BIT
	, EMPLOYEE_ID		VARCHAR(25)
	, START_DATE		DATETIME
	, END_DATE			DATETIME
	, ALT_START_DATE	DATETIME
)

	INSERT INTO dbo.EXM_MERGE_LOG (MERGE_TYPE, IS_COMPLETE, MOD_USR_NAME, MOD_USR_DATE, HostName)
	VALUES ('Employee Merge', 0, SYSTEM_USER, getdate(), Host_Name())
		
	SET @MERGE_ID = scope_identity()
		
	INSERT INTO dbo.EXM_EMPLOYEE_MERGE_LOG (MERGE_ID, Source_EMPLOYEE_ID, Destin_EMPLOYEE_ID
			, Source_ORG0_ID, Destin_ORG0_ID
			, Source_ORG1_ID, Destin_ORG1_ID
			, Source_ORG2_ID, Destin_ORG2_ID
			, Source_ORG3_ID, Destin_ORG3_ID
			, Source_ORG4_ID, Destin_ORG4_ID
			, Source_ORG5_ID, Destin_ORG5_ID
			, Source_ORG6_ID, Destin_ORG6_ID
			, Source_ORG7_ID, Destin_ORG7_ID
			, Source_ORG8_ID, Destin_ORG8_ID
			, Source_ORG9_ID, Destin_ORG9_ID)
	SELECT @MERGE_ID, S.EMPLOYEE_ID, D.EMPLOYEE_ID
			, S.Org0_id, D.org0_id
			, S.Org1_id, D.org1_id
			, S.Org2_id, D.org2_id
			, S.Org3_id, D.org3_id
			, S.Org4_id, D.org4_id
			, S.Org5_id, D.org5_id
			, S.Org6_id, D.org6_id
			, S.Org7_id, D.org7_id
			, S.Org8_id, D.org8_id
			, S.org9_id, D.org9_id
	FROM dbo.PERSONNEL S
		join dbo.PERSONNEL D on S.EMPLOYEE_ID = @sourceID 
							and D.EMPLOYEE_ID = @DestinID

	SET @EMPLOYEE_MERGE_ID =  scope_identity()

--------------------------------------------------------------------------------------------------------------------------------------------------
-- End of Code set up already in SP
---------------------------------------------------------------------------------------------------------------------------------------------------

		---------------------------------------------------------------------------------------------------
		------------------------------ EXMPGM_Pers_PersonnelGroup --------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		TRUNCATE TABLE #EXMPGM_ROWS 
				
			INSERT #EXMPGM_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE, EMPLOYEE_ID, START_DATE, END_DATE) 
				SELECT	'EXMPGM_Pers_PersonnelGroup'
						, CASE WHEN EXISTS (SELECT 1 
											FROM dbo.EXMPGM_Pers_PersonnelGroup Dest 
											WHERE Dest.EMPLOYEE_ID = @DestinID 
												AND Dest.Start_Date = T1.START_DATE
												AND Dest.End_Date = T1.END_DATE) THEN 1 ELSE 0 END 'DateTimeConflict'
						, 0				AS 'DUPLICATE'
						, @SourceID		AS 'EMPLOYEE_ID'
						, T1.START_DATE
						, T1.END_DATE
					FROM 
					(
						SELECT	Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @SourceID
					
						EXCEPT

						SELECT  Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @DestinID
					) T1

				UNION 
				SELECT 'EXMPGM_Pers_PersonnelGroup'
						, CASE WHEN EXISTS (SELECT 1 
											FROM dbo.EXMPGM_Pers_PersonnelGroup Dest 
											WHERE Dest.EMPLOYEE_ID = @DestinID 
												AND Dest.Start_Date = T2.START_DATE
												AND Dest.End_Date = T2.END_DATE) THEN 1 ELSE 0 END 'DateTimeConflict'
						, 1 AS 'DUPLICATE'
						, @SourceID AS 'EMPLOYEE_ID'
						, T2.START_DATE
						, T2.END_DATE
					FROM 
					(
						SELECT  Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @SourceID
							
						INTERSECT  
					
						SELECT  Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @DestinID
					) T2

		--SELECT * FROM #TEST_ROWS

		DECLARE TEST_CURSOR CURSOR FOR	SELECT START_DATE, END_DATE
										FROM #EXMPGM_ROWS 
										WHERE DUPLICATE = 1
		OPEN TEST_CURSOR

		FETCH NEXT FROM TEST_CURSOR INTO @START_DATE, @END_DATE
		WHILE @@FETCH_status = 0 
			BEGIN 
				SET @Duplicate = 1 
					IF @Duplicate = 1 AND EXISTS 
						(
							SELECT 1
							FROM dbo.EXMPGM_Exam_Cycle Source
								LEFT OUTER JOIN dbo.EXMPGM_Exam_Cycle Destin ON Source.Group_ID = Destin.Group_ID
							WHERE Source.EMPLOYEE_ID = @SourceID
								AND COALESCE(Destin.EMPLOYEE_ID, @Destinid) = @Destinid
								AND Source.Start_Date = @START_DATE 
								AND Source.End_Date = @END_DATE 
								AND (Destin.employee_id IS NULL
									OR (BINARY_CHECKSUM(Source.Definition_Type, Source.Org2_ID, Source.Org9_ID, Source.Group_ID, Source.TEST_ID, Source.Years, Source.Months,Source.Days
														, Source.DefaultScheduleWindowDays, Source.Date_Created, Source.Created_By, Source.Deleted, Source.Deleted_Date, Source. MOD_USR_NAME, Source.MOD_DATE_TIME)
										<> BINARY_CHECKSUM(Destin.Definition_Type, Destin.Org2_ID, Destin.Org9_ID, Destin.Group_ID, Destin.TEST_ID, Destin.Years, Destin.Months,Destin.Days
															, Destin.DefaultScheduleWindowDays, Destin.Date_Created, Destin.Created_By, Destin.Deleted, Destin.Deleted_Date, Destin. MOD_USR_NAME, Destin.MOD_DATE_TIME)))
						)
							BEGIN
								UPDATE #EXMPGM_ROWS 
								SET DUPLICATE = 0 
								WHERE START_DATE = @START_DATE
									AND END_DATE = @END_DATE

								SET @Duplicate = 0
							END

					IF @Duplicate = 1 AND EXISTS 
						(
							SELECT 1
							FROM dbo.EXMPGM_Required_Exam Source
								LEFT OUTER JOIN dbo.EXMPGM_Required_Exam Destin ON Source.Group_ID = Destin.Group_ID
							WHERE Source.EMPLOYEE_ID = @SourceID
								AND COALESCE(Destin.EMPLOYEE_ID, @Destinid) = @Destinid
								AND Source.Start_Date = @TEST_DATE 
								AND Source.End_Date = @END_DATE 
								AND (Destin.EMPLOYEE_ID IS NULL
									OR (BINARY_CHECKSUM(Source.Definition_Type, Source.org2_id, Source.org9_id, Source.GROUP_ID, Source.Requirement_Type, Source.Requirement_ID
														, Source.Exclusive, Source.Date_Created, Source.Created_By, Source.Deleted, Source.Deleted_Date, Source.MOD_USR_NAME, Source.MOD_DATE_TIME)
										<> BINARY_CHECKSUM(Destin.Definition_Type, Destin.org2_id, Destin.org9_id, Destin.GROUP_ID, Destin.Requirement_Type, Destin.Requirement_ID
															, Destin.Exclusive, Destin.Date_Created, Destin.Created_By, Destin.Deleted, Destin.Deleted_Date, Destin.MOD_USR_NAME, Destin.MOD_DATE_TIME)))
						)
							BEGIN
								UPDATE #EXMPGM_ROWS 
								SET DUPLICATE = 0 
								WHERE START_DATE = @START_DATE
									AND END_DATE = @END_DATE

								SET @Duplicate = 0
							END

				FETCH NEXT FROM TEST_CURSOR INTO @START_DATE, @END_DATE
			END 								 

		CLOSE TEST_CURSOR
		DEALLOCATE TEST_CURSOR

		IF @SuppressResultSets = 'NO'
			BEGIN
				SELECT * FROM #EXMPGM_ROWS
			END 
			WHILE EXISTS (
				SELECT 1 
				FROM #EXMPGM_ROWS T
				WHERE DUPLICATE = 0 
					AND DateTimeConflict = 1
					AND (COALESCE(T.ALT_START_DATE, T.START_DATE) IN (SELECT COALESCE(TR2.ALT_START_DATE, TR2.START_DATE) FROM #EXMPGM_ROWS TR2 WHERE INSERT_ID <> T.INSERT_ID)
						OR COALESCE(T.ALT_START_DATE, T.START_DATE) IN (SELECT START_DATE FROM dbo.EXMPGM_Pers_PersonnelGroup WHERE EMPLOYEE_ID = @DestinID))
						
						)
				BEGIN
					UPDATE T
					SET ALT_START_DATE = DATEADD(MINUTE, 1, CONVERT(DATETIME, CONVERT(VARCHAR(16), COALESCE(ALT_START_DATE, START_DATE), 100)))
					FROM #EXMPGM_ROWS T
					WHERE DUPLICATE = 0 
						AND DateTimeConflict = 1 

				END -- while

		IF @SuppressResultSets = 'NO'
			BEGIN
				SELECT * FROM #EXMPGM_ROWS
			END 

			INSERT INTO dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, IS_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				SELECT @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, START_DATE, END_DATE, ALT_START_DATE
				FROM #EXMPGM_ROWS

			INSERT INTO  #MRG_EXMPGM_Pers_PersonnelGroup 
						(EMPLOYEE_ID, GROUP_ID, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	@DestinID AS 'EMPLOYEE_ID', TEST.GROUP_ID, TEST.Start_Date, TEST.End_Date, TEST.Date_Created, TEST.Created_By, TEST.Deleted, TEST.Deleted_Date, TEST.MOD_USR_NAME, TEST.MOD_DATE_TIME
				FROM dbo.EXMPGM_Pers_PersonnelGroup TEST
					JOIN #EXMPGM_ROWS TR ON TEST.EMPLOYEE_ID = @SourceID
										AND TEST.Start_Date = TR.START_DATE
										AND TEST.End_Date = TR.END_DATE
										AND TR.DUPLICATE = 0 
										
			INSERT INTO  #MRG_EXMPGM_Exam_Cycle
						(Definition_Type, Org2_ID, Org9_ID, Group_ID, EMPLOYEE_ID, TEST_ID, Years, Months, Days, DefaultScheduleWindowDays, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	TEST.Definition_Type, TEST.Org2_ID, TEST.Org9_ID, TEST.GROUP_ID,@DestinID AS 'EMPLOYEE_ID', TEST.TEST_ID
						, TEST.Years, TEST.Months, TEST.Days, TEST.DefaultScheduleWindowDays, TEST.Start_Date, TEST.End_Date, TEST.Date_Created, TEST.Created_By, TEST.Deleted, TEST.Deleted_Date, TEST.MOD_USR_NAME, TEST.MOD_DATE_TIME
				FROM dbo.EXMPGM_Exam_Cycle TEST
					JOIN #EXMPGM_ROWS TR ON TEST.EMPLOYEE_ID = @SourceID
										AND TEST.Start_Date = TR.START_DATE
										AND TEST.End_Date = TR.END_DATE
										AND TR.DUPLICATE = 0 

			INSERT INTO  #MRG_EXMPGM_Required_Exam
						(Definition_Type, org2_id, org9_id, GROUP_ID, EMPLOYEE_ID, Requirement_Type, Requirement_ID, Exclusive, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	TEST.Definition_Type, TEST.org2_id, TEST.org9_id, TEST.GROUP_ID, @DestinID AS 'EMPLOYEE_ID'
						, TEST.Requirement_Type, TEST.Requirement_ID, TEST.Exclusive, TEST.Start_Date, TEST.End_Date, TEST.Date_Created, TEST.Created_By, TEST.Deleted, TEST.Deleted_Date,TEST. MOD_USR_NAME, TEST.MOD_DATE_TIME
				FROM dbo.EXMPGM_Required_Exam TEST
					JOIN #EXMPGM_ROWS TR ON TEST.EMPLOYEE_ID = @SourceID
										AND TEST.Start_Date = TR.START_DATE
										AND TEST.End_Date = TR.END_DATE
										AND TR.DUPLICATE = 0 

			UPDATE dbo.EXM_TABLE_MERGE_LOG
				SET Inserted = 1 
				WHERE EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID 
					AND	MERGE_ID = @MERGE_ID 
					AND	TABLE_NAME = 'EXMPGM_Pers_PersonnelGroup'
					AND IS_Duplicate = 0 
					AND Test_Date IN (	SELECT Start_Date
										FROM #MRG_EXMPGM_Pers_PersonnelGroup 
										WHERE employee_id = @DestinID
									)

		print '  END EXMPGM: ' + CONVERT(VARCHAR(24), GETDATE(), 121)


		INSERT INTO dbo.EXMPGM_Pers_PersonnelGroup	SELECT * FROM #MRG_EXMPGM_Pers_PersonnelGroup
		INSERT INTO dbo.EXMPGM_Exam_Cycle			SELECT * FROM #MRG_EXMPGM_Exam_Cycle
		INSERT INTO dbo.EXMPGM_Required_Exam		SELECT * FROM #MRG_EXMPGM_Required_Exam

SELECT * FROM #MRG_EXMPGM_Pers_PersonnelGroup
SELECT * FROM #MRG_EXMPGM_Exam_Cycle
SELECT * FROM #MRG_EXMPGM_Required_Exam



		--	select * from EXM_MERGE_LOG
		--	SELECT * FROM EXM_EMPLOYEE_MERGE_LOG
		--	select * from dbo.EXM_TABLE_MERGE_LOG

