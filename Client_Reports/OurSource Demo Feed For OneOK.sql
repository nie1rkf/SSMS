CREATE PROCEDURE dbo.up_EXM_DemographicFeed_Upload_OneSourceToOneOK
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(250)

	--=========================================================================================================================================================================
	-- Create #TMP_CDF_CURRENT table of all records to be exported
	--=========================================================================================================================================================================
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
	DROP TABLE #TMP_CDF_CURRENT;

	SELECT P.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, P.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, P.EMPLOYEE_ID AS XID
			, P.SECOND_ID AS EMPLOYEE_ID
			, P.LAST_NAME
			, P.FIRST_NAME
			, P.BIRTH_DATE
			, P.GENDER
			, COALESCE(P.RACE, 'White') AS RACE
			, P.FIRST_START_DATE AS HIRE_DATE
			, P.MARITAL_STATUS AS HCP
			, P.HOME_ZIP_PC
			, P.HOME_PHONE
			, P.HOME_EMAIL
			, P.WORK_ADDRESS
			, P.WORK_PHONE
			, P.WORK_EMAIL
			, P.EMPLOYMENT_STATUS
			, P.SUPERVISOR_ID AS SUPERVISOR_XID
			, PD.DESCRIPTION AS JOB
			, CASE WHEN T.EMPLOYEE_ID IS NOT NULL THEN 'X' END AS NEW_HIRE
			, COALESCE(P.ORG2_ID, '') + ','
				+ COALESCE(O2.ORG_NAME, '') + ','
				+ COALESCE(P.ORG9_ID, '') + ','
				+ COALESCE(O9.ORG_NAME, '') + ','
				+ COALESCE(P.EMPLOYEE_ID, '') + ','
				+ COALESCE(P.SECOND_ID, '') + ','
				+ COALESCE(P.LAST_NAME, '') + ','
				+ COALESCE(P.FIRST_NAME, '') + ','
				+ COALESCE(CONVERT(VARCHAR(10), P.BIRTH_DATE, 101), '') + ','
				+ COALESCE(P.GENDER, '') + ','
				+ COALESCE(COALESCE(P.RACE, 'White'), '') + ','
				+ COALESCE(CONVERT(VARCHAR(10), P.FIRST_START_DATE, 101), '') + ','
				+ COALESCE(P.MARITAL_STATUS, '') + ','
				+ COALESCE(P.HOME_PHONE, '') + ','
				+ COALESCE(P.HOME_EMAIL, '') + ','
				+ COALESCE(P.WORK_PHONE, '') + ','
				+ COALESCE(P.WORK_EMAIL, '') + ','
				+ COALESCE(P.EMPLOYMENT_STATUS, '') + ','
				+ COALESCE(P.SUPERVISOR_ID, '') + ','
				+ COALESCE(PD.DESCRIPTION, '') + ','
				+ COALESCE(CASE WHEN T.EMPLOYEE_ID IS NOT NULL THEN 'X' END, '') AS LINE
	INTO #TMP_CDF_CURRENT
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
		LEFT JOIN dbo.PERSPOSITION AS PP ON PP.EMPLOYEE_ID = P.EMPLOYEE_ID
										AND (GETDATE() BETWEEN PP.FROM_DATE AND PP.TO_DATE
											OR GETDATE() >= PP.FROM_DATE AND PP.TO_DATE IS NULL)	
		LEFT JOIN dbo.POSITIONDEF AS PD ON PD.POSITION_ID = PP.POSITION_ID
		LEFT JOIN dbo.EXM_EMPLOYEE_FEED_110865_V2 T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
										AND T.LOG_ID = (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_110865_V2)
										AND COALESCE(T.Processed_Status, 0) & 64 = 64
	WHERE P.ORG2_ID = '110865'
		AND P.EMPLOYMENT_STATUS = 'Active'

		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
			SET @Path = '\\Mercator\cdf\OutGoing\Onesource'

			SET @FileName = (SELECT	DISTINCT 'Examinetics_OneOK_' + REPLACE(CONVERT(DATE, GETDATE()), '-', '') + '.csv')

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
					SELECT	'ORG2_ID,ORG2_NAME,ORG9_ID,ORG9_NAME,XID,EMPLOYEE_ID,LAST_NAME,FIRST_NAME,BIRTH_DATE,GENDER'
							+ ',RACE,HIRE_DATE,HCP,HOME_PHONE,HOME_EMAIL,WORK_PHONE,WORK_EMAIL,EMPLOYMENT_STATUS,SUPERVISOR_XID,JOB,NEW_HIRE'

					UNION ALL
					SELECT	LINE
					FROM #TMP_CDF_CURRENT

				--SELECT * FROM #DataToExport

			--=========================================================================================================================================================================
			-- Export file
			--=========================================================================================================================================================================
			-- Greg, for some reason, does not like my BCP method below

			-- DECLARE @sql VARCHAR(8000)
			-- SELECT @sql = 'bcp "SELECT Line FROM #DataToExport" queryout ' + @PathAndFilename + ' -c -t -T -S' + @@servername
			-- EXEC MASTER..xp_cmdshell @sql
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
				--Parameters are object.OpenTextFile(filename , iomode , create ,format   )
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
END
GO
