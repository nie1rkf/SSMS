DECLARE @Path				VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @PathAndFilename	VARCHAR(355)

IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
	DROP TABLE #TMP_CDF_CURRENT

select	P.EMPLOYEE_ID AS EXM_EMPLOYEE_ID
		, P.SECOND_ID AS CO_EMPLOYEE_ID
		, P.SOCIAL_ID
		, P.LAST_NAME
		, P.FIRST_NAME
		, P.MIDDLE_NAME
		, P.NICKNAME AS SUFFIX
		, P.BIRTH_DATE
		, P.SENIORITY_DATE
		, P.FIRST_START_DATE
		, P.CURRENT_START_DATE AS REHIRE_START_DATE
		, P.LAST_WORKED_DATE
		, P.WORK_ADDRESS
		, P.WORK_PHONE
		, P.WORK_FAX
		, P.WORK_MOBILE
		, P.WORK_PAGER
		, P.WORK_EMAIL
		, P.SUPERVISOR_ID
		, P.EMPLOYMENT_STATUS
		, P.SHIFT_ID
		, P.GENDER
		, P.MARITAL_STATUS AS HCP
		, P.RACE
		, P.HOME_ADDRESS
		, P.HOME_CITY
		, P.HOME_COUNTY_PARISH
		, P.HOME_STATE_PROV
		, P.HOME_ZIP_PC
		, P.HOME_COUNTRY
		, P.HOME_PHONE
		, P.HOME_MOBILE
		, P.HOME_EMAIL
		, O.ORG_NAME AS FACILITY_LOCATION
		, PD.DESCRIPTION AS DEPARTMENT
		, TD.DESCRIPTION AS JOB
		, COALESCE(P.EMPLOYEE_ID, '') + ','
			+ COALESCE(P.SECOND_ID, '') + ','
			+ COALESCE(P.SOCIAL_ID, '') + ','
			+ COALESCE(P.LAST_NAME, '') + ','
			+ COALESCE(P.FIRST_NAME, '') + ','
			+ COALESCE(P.MIDDLE_NAME, '') + ','
			+ COALESCE(P.NICKNAME, '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, P.BIRTH_DATE), 101), '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, P.SENIORITY_DATE), 101), '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, P.FIRST_START_DATE), 101), '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, P.CURRENT_START_DATE), 101), '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, P.LAST_WORKED_DATE), 101), '') + ','
			+ COALESCE(P.WORK_ADDRESS, '') + ','
			+ COALESCE(P.WORK_PHONE, '') + ','
			+ COALESCE(P.WORK_FAX, '') + ','
			+ COALESCE(P.WORK_MOBILE, '') + ','
			+ COALESCE(P.WORK_PAGER, '') + ','
			+ COALESCE(P.WORK_EMAIL, '') + ','
			+ COALESCE(P.SUPERVISOR_ID, '') + ','
			+ COALESCE(P.EMPLOYMENT_STATUS, '') + ','
			+ COALESCE(P.SHIFT_ID, '') + ','
			+ COALESCE(P.GENDER, '') + ','
			+ COALESCE(P.MARITAL_STATUS, '') + ','
			+ COALESCE(P.RACE, '') + ','
			+ COALESCE(P.HOME_ADDRESS, '') + ','
			+ COALESCE(P.HOME_CITY, '') + ','
			+ COALESCE(P.HOME_COUNTY_PARISH, '') + ','
			+ COALESCE(P.HOME_STATE_PROV, '') + ','
			+ COALESCE(P.HOME_ZIP_PC, '') + ','
			+ COALESCE(P.HOME_COUNTRY, '') + ','
			+ COALESCE(P.HOME_PHONE, '') + ','
			+ COALESCE(P.HOME_MOBILE, '') + ','
			+ COALESCE(P.HOME_EMAIL, '') + ','
			+ COALESCE(O.ORG_NAME, '') + ','
			+ COALESCE(PD.DESCRIPTION, '') + ','
			+ COALESCE(TD.DESCRIPTION, '') AS LINE
INTO #TMP_CDF_CURRENT
FROM dbo.PERSONNEL P
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = ORG9_ID
	LEFT JOIN dbo.PERSPOSITION PP 
			INNER JOIN dbo.POSITIONDEF PD ON PD.POSITION_ID = PP.POSITION_ID
									AND (GETDATE() BETWEEN PP.FROM_DATE AND PP.TO_DATE
										OR GETDATE() >= PP.FROM_DATE AND PP.TO_DATE IS NULL)	
		ON PP.EMPLOYEE_ID = P.EMPLOYEE_ID
	LEFT JOIN dbo.PERSTASK PT 
			LEFT JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
		ON PT.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND (GETDATE() BETWEEN PT.FROM_DATE AND PT.TO_DATE
										OR GETDATE() >= PT.FROM_DATE AND PT.TO_DATE IS NULL)	
WHERE P.ORG2_ID = '161735'


IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
	DROP TABLE #DataToExport

CREATE TABLE #DataToExport
(
	Sort	INT IDENTITY
	, Line	VARCHAR(MAX)
)

INSERT INTO #DataToExport (Line)
	SELECT 'EXM_EMPLOYEE_ID,CO_EMPLOYEE_ID,SOCIAL_ID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,SUFFIX,BIRTH_DATE,SENIORITY_DATE,FIRST_START_DATE,REHIRE_START_DATE,LAST_WORKED_DATE'
			+ ',WORK_ADDRESS,WORK_PHONE,WORK_FAX,WORK_MOBILE,WORK_PAGER,WORK_EMAIL,SUPERVISOR_ID,EMPLOYMENT_STATUS,SHIFT_ID,GENDER,HCP,RACE'
			+ ',HOME_ADDRESS,HOME_CITY,HOME_COUNTY_PARISH,HOME_STATE_PROV,HOME_ZIP_PC,HOME_COUNTRY,HOME_PHONE,HOME_MOBILE,HOME_EMAIL,FACILITY_LOCATION,DEPARTMENT,JOB'
	UNION ALL
	SELECT	LINE
	FROM #TMP_CDF_CURRENT

--SELECT * FROM #DataToExport
SET @Path = '\\Mercator\cdf\OutGoing\PerdueFarms'

SET @FileName = (	SELECT	DISTINCT 'PerdueFarms_Demographics_' 
							+ CONVERT(VARCHAR(4), DATEPART(YEAR, GETDATE()))
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
							+ '_'
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
							+ '.txt')

SET @PathAndFilename = @Path + '\' + @Filename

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
