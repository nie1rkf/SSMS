USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_DemographicFeed_Upload_100313]    Script Date: 6/15/2017 9:11:53 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 5/22/2017
-- Description:	Stored procedure to process Owens Corning Demographic file.
-- ======================================================================================================================
alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_100313]
	@PARM_LOGID	INT
AS
BEGIN
	SET NOCOUNT ON;

	-- ======================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= UPDATED Record
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file
	-- 8		= No LAST_NAME or FIRST_NAME
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= Employee currently not in Personnel table.  Do Not Add.
	-- 128		= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- 256		= Employee could not be matched - re-process
	-- 512		= ORG9_ID to not to be updated as they are not in NAV and no future tests will be performed at these locations
	-- >= 16384	= Do not reuse - records manually set
	-- ======================================================================================================================

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= 1

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 110630

	SET @VAR_CurrentUser	= 'OC_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '100313'		-- Default ORG2_ID

	IF OBJECT_ID('tempdb..#TBL_CC_Dups') IS NOT NULL
		DROP TABLE #TBL_CC_Dups

	CREATE TABLE #TBL_CC_Dups
	(
		ORG_ID			VARCHAR(12)
		, ClientCode	VARCHAR(30)
	)
	
	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		[EMPLOYEE_ID]	VARCHAR(25) 
		, [SECOND_ID]	VARCHAR(25) 
		, [SOCIAL_ID]	VARCHAR(25) 
		, [LAST_NAME]	VARCHAR(30) 
		, [FIRST_NAME]	VARCHAR(30) 
		, [MIDDLE_NAME] VARCHAR(30) 
		, [NICKNAME]	VARCHAR(30) 
		, [ORG2_ID]		VARCHAR(12) 
		, [ORG9_ID]		VARCHAR(12) 
		, [GENDER]		VARCHAR(6) 
		, [BIRTH_DATE]	DATETIME
		, [EMPLOYMENT_STATUS] VARCHAR(12) 
		, CompSTR		VARCHAR(8000)
	) 
	
	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		[EMPLOYEE_ID]	VARCHAR(25) 
		, [SECOND_ID]	VARCHAR(25) 
		, [SOCIAL_ID]	VARCHAR(25) 
		, [LAST_NAME]	VARCHAR(30) 
		, [FIRST_NAME]	VARCHAR(30) 
		, [MIDDLE_NAME] VARCHAR(30) 
		, [NICKNAME]	VARCHAR(30) 
		, [ORG2_ID]		VARCHAR(12) 
		, [ORG9_ID]		VARCHAR(12) 
		, [GENDER]		VARCHAR(6) 
		, [BIRTH_DATE]	DATETIME
		, [EMPLOYMENT_STATUS] VARCHAR(12) 
		, CompSTR		VARCHAR(8000)
	) 
	
	--===========================================================================================================================================
	-- Trim All Fields and update GENDER, RACE and EMPLOYMENT_STATUS
	--===========================================================================================================================================

	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET SECOND_ID					= LTRIM(RTRIM(SECOND_ID))					
		, SOCIAL_ID					= LTRIM(RTRIM(SOCIAL_ID))					
		, LAST_NAME					= LTRIM(RTRIM(LAST_NAME))					
		, FIRST_NAME				= LTRIM(RTRIM(FIRST_NAME))				
		, MIDDLE_NAME				= LTRIM(RTRIM(MIDDLE_NAME))
		, NICKNAME					= LTRIM(RTRIM(NICKNAME))
		, LOCATION					= LTRIM(RTRIM(LOCATION))
		, GENDER					= LTRIM(RTRIM(GENDER))			
	WHERE LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE NULLIF(SECOND_ID, '') IS NULL
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 4 = Duplicate record in file
	UPDATE T
	SET T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_100313 T
			INNER JOIN 	
				(
					SELECT	LOG_ID
							, SECOND_ID
					FROM dbo.EXM_EMPLOYEE_FEED_112936
					GROUP BY LOG_ID
							, SECOND_ID
					HAVING COUNT(SECOND_ID) > 1
				) DUP ON DUP.LOG_ID = T.LOG_ID
					AND DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update PERSONNEL SECOND_ID to what came in the feed based on the criteria set below
	--===========================================================================================================================================
	UPDATE P
	SET P.SECOND_ID = T.SECOND_ID
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_100313 T ON P.ORG2_ID = T.ORG2_ID
												AND P.LAST_NAME = T.LAST_NAME
												AND P.FIRST_NAME = T.FIRST_NAME
												AND P.BIRTH_DATE = T.BIRTH_DATE
												AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(T.Processedstatus, 0) & 14 <> 14 -- Don't include 2, 4, or 8
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_100313 T
		INNER JOIN
			(
				SELECT SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = @VAR_ORG2_ID
					AND SECOND_ID IS NOT NULL
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	--===========================================================================================================================================
	UPDATE T
	SET T.EMPLOYEE_ID = X.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_100313 T
		INNER JOIN dbo.PERSONNEL X ON T.SECOND_ID = X.SECOND_ID
								AND T.ORG2_ID = X.ORG2_ID
	WHERE COALESCE(T.ProcessedStatus, 0) = 0
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 64	= Employee currently not in Personnel table.  Do Not Add.
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 64
	WHERE EMPLOYEE_ID IS NULL
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Get ORG9_ID
	--===========================================================================================================================================
	-- Update ClientCode field with LEFT(LOCATION, 4)
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET ClientCode = LEFT(LOCATION, 4)
	WHERE LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Get Duplicate Client Codes to be excluded in updating the ORG9_ID
	INSERT INTO #TBL_CC_Dups
		SELECT	A.ORG_ID
				, Split.A.value('.', 'varchar(10)') AS ClientCode
		FROM
		(
			SELECT	ORG_ID	
					, ClientCode
					, CONVERT(XML, '<M>' + REPLACE(ClientCode, '|', '</M><M>') + '</M>') AS STRING
			FROM dbo.EXM_ORGINFO
			WHERE COMPANY = @VAR_ORG2_ID
				--AND Inactive = 0
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	--===========================================================================================================================================
	-- 128 =	Duplicate Client Codes
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
	FROM dbo.EXM_EMPLOYEE_FEED_100313 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.ClientCode
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 512		= ORG9_ID to not to be updated as they are not in NAV and no future tests will be performed at these locations
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 512
	WHERE LOG_ID = @PARM_LOGID
		AND (LOCATION LIKE '%Resident%'	OR ClientCode IN ('1216', '1217', '2304', '2615', '2621'))
	-- 2304 - Washington Govnt Office
	-- 2615 - Mooresville NC Sales Office
	-- 1217 - Toledo World Headquarters
	-- 2621 - Gastonia Technology Center
	-- 1216 - Granville Science & Technology

	--===========================================================================================================================================
	-- Pass #1 -- Match the ClientCodes
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_100313 T
		INNER JOIN #TBL_CC_Dups C1
			INNER JOIN
				(
					SELECT	ClientCode
					FROM #TBL_CC_Dups 
					GROUP BY ClientCode
					HAVING COUNT(*) = 1
				) CC ON CC.ClientCode = C1.ClientCode
			ON C1.ClientCode = T.ClientCode		
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 704 = 0 -- 64 + 128 + 512
	
	--===========================================================================================================================================
	-- 32 =	No ORG9_ID
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	FROM dbo.EXM_EMPLOYEE_FEED_100313
	WHERE ORG9_ID IS NULL
		AND COALESCE(Processedstatus, 0) & 704 = 0 -- 64 + 128 + 512
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, ORG2_ID, ORG9_ID, GENDER, BIRTH_DATE, EMPLOYMENT_STATUS, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
				, ORG2_ID
				, ORG9_ID
				, GENDER
				, BIRTH_DATE
				, EMPLOYMENT_STATUS
				, COALESCE(UPPER(LTRIM(RTRIM(SOCIAL_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), EMPLOYMENT_STATUS),'')
					AS CompSTR
		FROM
		(
			SELECT	E.EMPLOYEE_ID
					, E.SECOND_ID
					, NULLIF(E.SOCIAL_ID,'')	AS SOCIAL_ID
					-- Per Leonard, Owens Corning requests the NICKNAME be combined into the LAST_NAME
					, NULLIF(E.LAST_NAME,'') + ' ' + COALESCE(NULLIF(E.NICKNAME,''), '') AS LAST_NAME
					, NULLIF(E.FIRST_NAME,'')	AS FIRST_NAME
					, NULLIF(E.MIDDLE_NAME,'')	AS MIDDLE_NAME
					, NULL						AS NICKNAME
					, NULLIF(E.ORG2_ID,'')		AS ORG2_ID
					-- Keep Personnel ORG9_ID if ProcessedStatus = 1024 because of duplicate clientcode
					, CASE WHEN COALESCE(E.ProcessedStatus, 0) & 128 = 128 OR E.ORG9_ID IS NULL THEN P.ORG9_ID ELSE E.ORG9_ID END AS ORG9_ID
					, NULLIF(CASE WHEN E.GENDER = 'F' THEN 'Female' ELSE 'Male' END,'') AS GENDER
					, NULLIF(E.BIRTH_DATE,'')	AS BIRTH_DATE
					, 'Active'					AS EMPLOYMENT_STATUS
			FROM dbo.EXM_EMPLOYEE_FEED_100313 E
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = E.EMPLOYEE_ID
			WHERE COALESCE(ProcessedStatus, 0) & 94 = 0  -- Do not include 2, 4, 8, 16, 64
				AND LOG_ID = @PARM_LOGID		
		) X

	CREATE INDEX tmp_ix1 ON #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--===========================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, ORG2_ID, ORG9_ID, GENDER, BIRTH_DATE, EMPLOYMENT_STATUS, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
				, ORG2_ID
				, ORG9_ID
				, GENDER
				, BIRTH_DATE
				, EMPLOYMENT_STATUS
				, COALESCE(UPPER(LTRIM(RTRIM(SOCIAL_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), EMPLOYMENT_STATUS),'')
					AS CompSTR
		FROM
		(
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, NULLIF(SOCIAL_ID,'')		AS SOCIAL_ID
					, NULLIF(LAST_NAME,'')		AS LAST_NAME
					, NULLIF(FIRST_NAME,'')		AS FIRST_NAME
					, NULLIF(MIDDLE_NAME,'')	AS MIDDLE_NAME
					, NULLIF(NICKNAME,'')		AS NICKNAME
					, NULLIF(ORG2_ID,'')		AS ORG2_ID
					, NULLIF(ORG9_ID,'')		AS ORG9_ID
					, NULLIF(GENDER,'')			AS GENDER
					, NULLIF(BIRTH_DATE,'')		AS BIRTH_DATE
					, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
			FROM dbo.PERSONNEL
			WHERE ORG2_ID = @VAR_ORG2_ID
		) X

	CREATE INDEX tmp_ix1 ON #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--===========================================================================================================================================
	-- Compare the ##TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	--===========================================================================================================================================
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SOCIAL_ID			= F.SOCIAL_ID		
		, P.LAST_NAME			= F.LAST_NAME
		, P.FIRST_NAME			= F.FIRST_NAME
		, P.MIDDLE_NAME			= F.MIDDLE_NAME
		, P.NICKNAME			= F.NICKNAME
		, P.ORG2_ID				= F.ORG2_ID
		, P.ORG9_ID				= F.ORG9_ID
		, P.GENDER				= F.GENDER
		, P.BIRTH_DATE			= F.BIRTH_DATE
		, P.EMPLOYMENT_STATUS	= F.EMPLOYMENT_STATUS
	FROM dbo.PERSONNEL P
		INNER JOIN
			(
				SELECT	U.EMPLOYEE_ID
						, U.SOCIAL_ID
						, U.LAST_NAME
						, U.FIRST_NAME
						, U.MIDDLE_NAME
						, U.NICKNAME
						, U.ORG2_ID
						, U.ORG9_ID
						, U.GENDER
						, U.BIRTH_DATE
						, U.EMPLOYMENT_STATUS
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID

	--=============================================================================================================
	-- 1 = UPDATED Record
	UPDATE F
	SET F.ProcessedStatus = 1
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_100313 F
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = F.EMPLOYEE_ID
	WHERE COALESCE(F.ProcessedStatus, 0) = 0
		AND LOG_ID = @PARM_LOGID

	--=============================================================================================================
	-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL where the employee does not exist in the staging table
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_100313 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(T.Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16 
		AND COALESCE(P.EMPLOYMENT_STATUS, '') <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	-- 256 = Employee could not be matched - re-process
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET ProcessedStatus = 256
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND EMPLOYEE_ID IS NULL
		AND ProcessedStatus IS NULL

	--===========================================================================================================================================
	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_100313
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND ProcessedStatus IS NULL

	--===========================================================================================================================================
	--  DECLARE and set variables for email parameters
	--===========================================================================================================================================
	DECLARE @Output_Name		VARCHAR(50)
			, @EmailSubject		VARCHAR(255)
			, @EmailTO			VARCHAR(500)
			, @EmailCC			VARCHAR(500)
			, @EmailBC			VARCHAR(500)
			, @EmailProfileName	VARCHAR(255)
			, @EmailFrom		VARCHAR(255)
			, @EmailImportance	VARCHAR(40)
			, @EmailSensitivity VARCHAR(40)
			, @tableHTML		NVARCHAR(MAX)
			, @ReportCount		VARCHAR(40)
			, @SourceFileName	VARCHAR(128)

	SET @Output_Name = 'OwensCorning_Demographics'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_100313
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus &		2	= 2
								OR ProcessedStatus &	4	= 4
								OR ProcessedStatus &	8	= 8
								OR ProcessedStatus &	16	= 16
								OR ProcessedStatus &	32	= 32
								OR ProcessedStatus &	128 = 128
								OR ProcessedStatus &	256 = 256)
							AND LOG_ID = @PARM_LOGID)

	SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_100313 WHERE id = @PARM_LOGID)

	IF @ReportCount > 0
		AND 
		EXISTS	(
					SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0 
				)
	BEGIN
		SELECT	@EmailSubject = EmailSubject
				--, @EmailTO = 'randy.frain@examinetics.com'
				, @EmailTO = EmailTo
				, @EmailCC = EmailCC
				, @EmailBC = EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom = NULLIF(EmailFrom , 'Default')
				, @EmailImportance = EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM dbo.EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date AND End_Date 
			AND Deleted = 0  

		SET @tableHTML =
			N'<H1><u>Owens Corning Demographic Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the Owens Corning  Demographic update.<br>'
			+ N'<H4>File Name ' + @SourceFileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>SECOND_ID</th>'
			+ N'<th>ORG9_ID</th>'
			+ N'<th>ClientCode</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>ProcessStatus</th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'			AS "@style",
							COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
							COALESCE(SECOND_ID, '')			AS "td"	, '',
							COALESCE(ORG9_ID, '')			AS "td"	, '',
							COALESCE(ClientCode, '')		AS "td"	, '',
							COALESCE(LAST_NAME, '')			AS "td"	, '',
							COALESCE(FIRST_NAME, '')		AS "td"	, '',
							COALESCE(ProcessStatus, '')		AS "td"	, ''
					FROM      
					(
						SELECT	EMPLOYEE_ID
								, SECOND_ID
								, ORG9_ID
								, ClientCode
								, LAST_NAME
								, FIRST_NAME
								, CASE	WHEN PROCESSEDSTATUS &  2	= 2		THEN 'Conflicting or BAD SecondID'				ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  4	= 4		THEN 'Duplicate record in file'					ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  8	= 8		THEN 'No LAST_NAME or FIRST_NAME'				ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  16	= 16	THEN 'Duplicate SECOND_ID in Personnel table'	ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  32	= 32	THEN 'No ORG9_ID'								ELSE ' ' END 
								+ CASE	WHEN PROCESSEDSTATUS &  128 = 128	THEN 'Duplicate Client Codes to be excluded in updating the ORG9_ID' ELSE ' ' END 
								+ CASE	WHEN PROCESSEDSTATUS &  256 = 256	THEN 'Employee could not be matched - re-process' ELSE ' ' END AS ProcessStatus
						FROM dbo.EXM_EMPLOYEE_FEED_100313 T
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus	&	2	= 2	
								OR ProcessedStatus	&	4	= 4	
								OR ProcessedStatus	&	8	= 8	
								OR ProcessedStatus	&	16	= 16
								OR ProcessedStatus	&	32	= 32
								OR ProcessedStatus	&	128	= 128
								OR ProcessedStatus	&	256	= 256)
							AND LOG_ID = @PARM_LOGID
					) T	
					ORDER BY EMPLOYEE_ID
					FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX))

			+ N'</table>'
			+ N'<H4>Count of Records: ' + @ReportCount + '<br>'
			+ N'<H4>' + @@SERVERNAME + '</H4>'
			;

			SET @tableHTML = REPLACE(@tableHTML, '<td>', '<td align=center>')

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = @EmailSubject
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END
END

GO


