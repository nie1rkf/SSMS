
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ENTITIES'))
DROP TABLE #TBL_ENTITIES;

CREATE TABLE #TBL_ENTITIES
(
	WO_No		VARCHAR(20)
	, Batch_ID	VARCHAR(20)
	, Table_Ref	VARCHAR(128)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID		VARCHAR(25)
	, LAST_NAME		VARCHAR(30)
	, S_LAST_NAME	VARCHAR(10)
	, FIRST_NAME	VARCHAR(30)
	, S_FIRST_NAME	VARCHAR(10)
	, BIRTH_DATE	DATETIME
	, ORG2_ID		VARCHAR(12)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TO_BE_MERGE'))
DROP TABLE #TBL_TO_BE_MERGE;

CREATE TABLE #TBL_TO_BE_MERGE
(
	EMPLOYEE_ID		VARCHAR(25)
	, LAST_NAME		VARCHAR(30)
	, FIRST_NAME	VARCHAR(30)
	, BIRTH_DATE	DATETIME
	, ORG2_ID		VARCHAR(12)
	, MERGED		INT
	, ERRORCODE		INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_MERGE'))
DROP TABLE #TBL_MERGE;

CREATE TABLE #TBL_MERGE
(
	ROW_No			INT
	, EMPLOYEE_ID	VARCHAR(25)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_EMAIL'))
DROP TABLE #TBL_EMAIL;

CREATE TABLE #TBL_EMAIL
(
	ROW_No			INT
	, EMPLOYEE_ID	VARCHAR(25)
	, LAST_NAME		VARCHAR(30)
	, S_LAST_NAME	VARCHAR(10)
	, FIRST_NAME	VARCHAR(30)
	, S_FIRST_NAME	VARCHAR(10)
	, BIRTH_DATE	DATETIME
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, ERRORCODE		INT
)

DECLARE @VAR_LAST_NAME		VARCHAR(30)
DECLARE @VAR_S_LAST_NAME	VARCHAR(10)
DECLARE @VAR_FIRST_NAME		VARCHAR(30)
DECLARE @VAR_S_FIRST_NAME	VARCHAR(10)
DECLARE @VAR_BIRTH_DATE		DATETIME
DECLARE @VAR_ORG2_ID		VARCHAR(12)
DECLARE @VAR_ORG9_ID		VARCHAR(12)
DECLARE @VAR_CT				INT
DECLARE @SOURCE_EMPLOYEE_ID	VARCHAR(25)
DECLARE @DESTIN_EMPLOYEE_ID	VARCHAR(25)

INSERT INTO #TBL_ENTITIES
	SELECT	B.WO_No
			, E.Batch_ID
			, E.Table_Ref
	FROM dbo.EXMFLW_Entities E 
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
	WHERE E.CurrentBaseStateID <> 33-- = 2
		--AND E.CurrentOwnerID = 18
		AND E.EntityTypeID <> 1
		AND CONVERT(DATETIME, CONVERT(DATE, E.CreatedDateTime)) >= DATEADD(MONTH, -2, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

--	SELECT *  FROM #TBL_ENTITIES where wo_no = '593503' batch_id = '4764268'

INSERT INTO #TBL_TEMP (LAST_NAME, S_LAST_NAME, FIRST_NAME, S_FIRST_NAME, BIRTH_DATE, ORG2_ID)
	SELECT P.LAST_NAME, SOUNDEX(P.LAST_NAME) AS S_LAST_NAME, P.FIRST_NAME, SOUNDEX(P.FIRST_NAME) AS S_FIRST_NAME, P.BIRTH_DATE, P.ORG2_ID
	FROM dbo.PERSONNEL P
		INNER JOIN 
			(
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.BLOODSAMPLE X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'BLOOD'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.CVISIT X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'CVISIT'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.ECG X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'ECG'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.EXM_CLEARANCE X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'EXM_CLEARANCE'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.HEARING X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'HEARING'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.ILOX X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'ILOX'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.QUESTIONNAIRE X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'QUESTIONNAIRE'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.RESPFIT X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'RESPFIT'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.SPIROMETRY X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'SPIROMETRY'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.URINESAMPLE X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'URINESAMPLE'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.VISION X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'VISION'
				UNION
				SELECT DISTINCT EMPLOYEE_ID
				FROM dbo.XRAY X
					INNER JOIN #TBL_ENTITIES E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'XRAY'
		) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
	-- select * from #TBL_TEMP where LAST_NAME = 'C RAMIREZ' order by FIRST_NAME

	INSERT INTO #TBL_TO_BE_MERGE (LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID)
		SELECT X.LAST_NAME, X.FIRST_NAME, X.BIRTH_DATE, X.ORG2_ID
		FROM
		(
			SELECT T.LAST_NAME, T.S_LAST_NAME, T.FIRST_NAME, T.S_FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID
			FROM #TBL_TEMP T
				INNER JOIN dbo.PERSONNEL P ON   P.LAST_NAME		= T.LAST_NAME
											AND P.FIRST_NAME	= T.FIRST_NAME
											AND P.BIRTH_DATE	= T.BIRTH_DATE
											AND P.ORG2_ID		= T.ORG2_ID
		) X
		GROUP BY X.LAST_NAME, X.FIRST_NAME, X.BIRTH_DATE, X.ORG2_ID
		HAVING COUNT(*) > 1

	--	select * from #TBL_TEMP where org2_id = '163714' order by last_name, first_name
	--select COUNT(*) AS CT from #TBL_TO_BE_MERGE
	--	select * from #TBL_TO_BE_MERGE-- where errorcode = 1024

	--SELECT P.EMPLOYEE_ID, P.SECOND_ID, T.LAST_NAME, T.S_LAST_NAME, T.FIRST_NAME, T.S_FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID
	--		, p.FIRST_NAME, p.BIRTH_DATE, p.ORG2_ID
	--FROM #TBL_TEMP T
	--	INNER JOIN dbo.PERSONNEL P ON   P.LAST_NAME		= T.LAST_NAME
	--								AND P.FIRST_NAME	= T.FIRST_NAME
	--								AND P.BIRTH_DATE	= T.BIRTH_DATE
	--								AND P.ORG2_ID		= T.ORG2_ID
	--where t.LAST_NAME = 'TAYLOR' AND T.FIRST_NAME = 'ANTHONY'
	--where t.ORG2_ID = '103207'
	--order by t.LAST_NAME, t.FIRST_NAME

/*
		-- Candidates for Automatic Merging
		SELECT LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID--, ORG9_ID
		FROM #TBL_TEMP
		GROUP BY LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID--, ORG9_ID 
		HAVING COUNT(*) > 1
		ORDER BY LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID--, ORG9_ID
		
		SELECT P.EMPLOYEE_ID, T.LAST_NAME, T.S_LAST_NAME, T.FIRST_NAME, T.S_FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID--, T.ORG9_ID, T.MERGED, T.ERRORCODE
		FROM #TBL_TEMP T
			INNER JOIN dbo.PERSONNEL P ON   P.LAST_NAME		= T.LAST_NAME
										AND P.FIRST_NAME	= T.FIRST_NAME
										AND P.BIRTH_DATE	= T.BIRTH_DATE
										AND P.ORG2_ID		= T.ORG2_ID
										--AND P.ORG9_ID		= T.ORG9_ID
		GROUP BY P.EMPLOYEE_ID, T.LAST_NAME, T.S_LAST_NAME, T.FIRST_NAME, T.S_FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID--, T.ORG9_ID, T.MERGED, T.ERRORCODE
		HAVING COUNT(*) > 1
		ORDER BY T.LAST_NAME, T.FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID--, T.ORG9_ID

		SELECT	P.EMPLOYEE_ID, P.LAST_NAME, T.S_LAST_NAME, T.FIRST_NAME, T.S_FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID, T.ORG9_ID
		FROM
		(
			SELECT	S_LAST_NAME, FIRST_NAME, S_FIRST_NAME, BIRTH_DATE, ORG2_ID, ORG9_ID, ERRORCODE
			FROM #TBL_TEMP
			WHERE MERGED IS NULL
			GROUP BY S_LAST_NAME, FIRST_NAME, S_FIRST_NAME, BIRTH_DATE, ORG2_ID, ORG9_ID, ERRORCODE
			HAVING COUNT(*) > 1
		) T
			INNER JOIN dbo.PERSONNEL P ON SOUNDEX(P.LAST_NAME) = T.S_LAST_NAME
										AND P.FIRST_NAME	= T.FIRST_NAME
										AND P.BIRTH_DATE	= T.BIRTH_DATE
										AND P.ORG2_ID		= T.ORG2_ID
										AND P.ORG9_ID		= T.ORG9_ID
		ORDER BY P.LAST_NAME, T.FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID, T.ORG9_ID

		SELECT	P.EMPLOYEE_ID, P.LAST_NAME, T.S_LAST_NAME, P.FIRST_NAME, T.S_FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID, T.ORG9_ID
		FROM
		(
			SELECT	LAST_NAME, S_LAST_NAME, S_FIRST_NAME, BIRTH_DATE, ORG2_ID, ORG9_ID, ERRORCODE
			FROM #TBL_TEMP
			WHERE MERGED IS NULL
			GROUP BY LAST_NAME, S_LAST_NAME, S_FIRST_NAME, BIRTH_DATE, ORG2_ID, ORG9_ID, ERRORCODE
			HAVING COUNT(*) > 1
		) T
			INNER JOIN dbo.PERSONNEL P ON P.LAST_NAME = T.LAST_NAME
										AND SOUNDEX(P.FIRST_NAME)	= T.S_FIRST_NAME
										AND P.BIRTH_DATE	= T.BIRTH_DATE
										AND P.ORG2_ID		= T.ORG2_ID
										AND P.ORG9_ID		= T.ORG9_ID
		ORDER BY P.LAST_NAME, P.FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID, T.ORG9_ID
*/

--====================================================================================================================================
-- Candidates for Automatic Merging
--====================================================================================================================================
IF EXISTS (	SELECT DISTINCT 1 FROM #TBL_TO_BE_MERGE)
BEGIN
	DECLARE Cursor_EMP cursor FOR
		SELECT TOP 25 LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID
		FROM #TBL_TO_BE_MERGE
		ORDER BY LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID

		/*
		SELECT LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID--, ORG9_ID
		FROM #TBL_TEMP
		GROUP BY LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID--, ORG9_ID 
		HAVING COUNT(*) > 1
		ORDER BY LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG2_ID--, ORG9_ID
		*/
		OPEN Cursor_EMP
		FETCH NEXT
		FROM Cursor_EMP
		INTO @VAR_LAST_NAME, @VAR_FIRST_NAME, @VAR_BIRTH_DATE, @VAR_ORG2_ID

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN

			INSERT INTO #TBL_MERGE
				SELECT	ROW_NUMBER() OVER (ORDER BY CONVERT(INT, EMPLOYEE_ID)) AS ROW_No
						, EMPLOYEE_ID
				FROM dbo.PERSONNEL
				WHERE LAST_NAME		= @VAR_LAST_NAME
					AND FIRST_NAME	= @VAR_FIRST_NAME
					AND BIRTH_DATE	= @VAR_BIRTH_DATE
					AND ORG2_ID		= @VAR_ORG2_ID

			SET @VAR_CT = (SELECT MAX(ROW_No) FROM #TBL_MERGE)
			SET @DESTIN_EMPLOYEE_ID = (SELECT '' + EMPLOYEE_ID + '' FROM #TBL_MERGE WHERE ROW_No = 1)
		
			WHILE @VAR_CT > 1
			BEGIN
				SET @SOURCE_EMPLOYEE_ID = (SELECT '' + EMPLOYEE_ID + '' FROM #TBL_MERGE WHERE ROW_No = @VAR_CT)
			
				-- Participant has different EMPLOYEE_IDs (SECOND_IDs) and a CDF data feed.
				IF ((	(SELECT ORG2_ID FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @DESTIN_EMPLOYEE_ID) IN (SELECT Client_Org2 FROM dbo.EXMCDF_Control WHERE GETDATE() BETWEEN COALESCE(Start_Date, '19000101') AND COALESCE(End_Date, '99991231')))
					AND ((SELECT COALESCE(SECOND_ID, '') AS SECOND_ID FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID ) <> (SELECT COALESCE(SECOND_ID, '') AS SECOND_ID FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @DESTIN_EMPLOYEE_ID )))
				BEGIN
					UPDATE #TBL_TO_BE_MERGE
					SET ERRORCODE = 1024
					WHERE LAST_NAME		= @VAR_LAST_NAME
						AND FIRST_NAME	= @VAR_FIRST_NAME
						AND BIRTH_DATE	= @VAR_BIRTH_DATE
						AND ORG2_ID		= @VAR_ORG2_ID
				END
				ELSE
				BEGIN
					PRINT @SOURCE_EMPLOYEE_ID + ' ' +  @DESTIN_EMPLOYEE_ID
					EXEC dbo.EXM_EMPLOYEE_MERGE @SOURCE_EMPLOYEE_ID, @DESTIN_EMPLOYEE_ID

					UPDATE #TBL_TO_BE_MERGE
					SET	EMPLOYEE_ID = @DESTIN_EMPLOYEE_ID
						, MERGED = 1
					WHERE LAST_NAME		= @VAR_LAST_NAME
						AND FIRST_NAME	= @VAR_FIRST_NAME
						AND BIRTH_DATE	= @VAR_BIRTH_DATE
						AND ORG2_ID		= @VAR_ORG2_ID
				END
	
				SET @VAR_CT = @VAR_CT - 1
			END
		
			DELETE FROM #TBL_MERGE
			
			WAITFOR DELAY '00:00:00:50'

			-- fetch next record
			FETCH NEXT
			FROM Cursor_EMP
			INTO @VAR_LAST_NAME, @VAR_FIRST_NAME, @VAR_BIRTH_DATE, @VAR_ORG2_ID
		END

	-- Release cursor
	CLOSE Cursor_EMP
	DEALLOCATE Cursor_EMP
END

select * from #TBL_TO_BE_MERGE

/*
--====================================================================================================================================
-- Candidates for Possible Merging
--====================================================================================================================================
INSERT INTO #TBL_EMAIL
	SELECT	ROW_NUMBER() OVER (PARTITION BY T.S_LAST_NAME, T.S_FIRST_NAME, T.BIRTH_DATE, T.ORG2_ID, T.ORG9_ID ORDER BY CONVERT(INT, P.EMPLOYEE_ID) DESC) AS ROW_No
			, P.EMPLOYEE_ID
			, P.LAST_NAME
			, T.S_LAST_NAME
			, P.FIRST_NAME
			, T.S_FIRST_NAME
			, P.BIRTH_DATE
			, P.ORG2_ID
			, P.ORG9_ID
			, T.ERRORCODE
	FROM dbo.PERSONNEL P
		INNER JOIN 
			(
				SELECT	S_LAST_NAME, FIRST_NAME, S_FIRST_NAME, BIRTH_DATE, ORG2_ID, ORG9_ID, ERRORCODE
				FROM #TBL_TEMP
				WHERE MERGED IS NULL
				GROUP BY S_LAST_NAME, FIRST_NAME, S_FIRST_NAME, BIRTH_DATE, ORG2_ID, ORG9_ID, ERRORCODE
				HAVING COUNT(*) > 1
			) T ON T.S_LAST_NAME = SOUNDEX(P.LAST_NAME)
				AND T.FIRST_NAME	= P.FIRST_NAME
				AND T.BIRTH_DATE	= P.BIRTH_DATE
				AND T.ORG2_ID		= P.ORG2_ID
				AND T.ORG9_ID		= P.ORG9_ID

	--===================================================================================================================
	--  DECLARE and set variables for email parameters
	--===================================================================================================================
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

	SET @Output_Name = 'DMSCleanup'

	SET @ReportCount = (SELECT COUNT(*) AS CT FROM #TBL_EMAIL WHERE ROW_No = 1)

	IF @ReportCount > 0
		AND EXISTS	(SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0)
	BEGIN
		SELECT	@EmailSubject = EmailSubject + ' (Possible Merges From WO''s Uploaded)'
				, @EmailTO = 'randy.frain@examinetics.com'
				--, @EmailTO = EmailTo
				--, @EmailCC = EmailCC
				--, @EmailBC = EmailBC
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
		N'<H1><u>Possible Merges From WOs'' Uploaded</u></H1>'
		+ N'<H4>The following records are possible merges from WO''s uploaded from the field. 
			<br>Please verify before merging.</H4>'
		+ N'<table border="1">'
		+ N'<tr>'
		+ N'<td><b>EMPLOYEE_ID</b></td>'
		+ N'<td><b>LAST_NAME</b></td>'
		+ N'<td><b>S_LAST_NAME</b></td>'
		+ N'<td><b>FIRST_NAME</b></td>'
		+ N'<td><b>S_FIRST_NAME</b></th>'
		+ N'<td><b>BIRTH_DATE</b></th>'
		+ N'<td><b>ORG2_ID</b></th>'
		+ N'<td><b>ORG9_ID</b></th>'
		+ N'<td><b>Merge or Error Code</b></th>'
		+ N'</tr>'
		+ CAST ((SELECT	'vertical-align:top'	AS "@style",
							EMPLOYEE_ID			AS "td"	, '',
							LAST_NAME			AS "td"	, '',
							S_LAST_NAME			AS "td"	, '',
							FIRST_NAME			AS "td"	, '',
							S_FIRST_NAME		AS "td"	, '',
							BIRTH_DATE			AS "td"	, '',
							ORG2_ID				AS "td"	, '',
							ORG9_ID				AS "td"	, '',
							Merge_Code			AS "td"	, ''
				FROM 
				(
					SELECT	A.ROW_No
							, A.EMPLOYEE_ID
							, A.LAST_NAME
							, A.S_LAST_NAME
							, A.FIRST_NAME
							, A.S_FIRST_NAME
							, CONVERT(VARCHAR(10), A.BIRTH_DATE, 101) AS BIRTH_DATE
							, A.ORG2_ID
							, A.ORG9_ID
							, CASE	WHEN A.ERRORCODE = 1024 THEN 'Participant has different EMPLOYEE_IDs (SECOND_IDs) and a CDF data feed.'
									WHEN A.ROW_No <> 1 THEN 'EXEC dbo.EXM_EMPLOYEE_MERGE_V2 ''' + A.EMPLOYEE_ID + ''', ''' 
									 + (SELECT EMPLOYEE_ID 
										FROM #TBL_EMAIL
										WHERE S_LAST_NAME	= A.S_LAST_NAME
											AND FIRST_NAME	= A.FIRST_NAME
											AND BIRTH_DATE	= A.BIRTH_DATE
											AND ORG2_ID		= A.ORG2_ID
											AND ORG9_ID		= A.ORG9_ID
											AND ROW_No = 1) + '''' ELSE '' END AS Merge_Code
					FROM #TBL_EMAIL A
				)T	
				ORDER BY S_LAST_NAME, S_FIRST_NAME, ROW_No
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
*/