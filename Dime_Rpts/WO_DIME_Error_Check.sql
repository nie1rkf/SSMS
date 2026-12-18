
DECLARE @PARM_Error			VARCHAR(20)
DECLARE @PARM_Service_Type	VARCHAR(20)
DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CSC			= 'dbatson'
SET @PARM_START			= DATEADD(DAY, -14, DATEADD(DAY, - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
SET @PARM_STOP			= DATEADD(DAY, 60, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_Service_Type	= 'AUDIO'
SET @PARM_Error			= 'RESETF9'

--=======================================================================================================================================
-- In Dime, Not Navision				= NOTINNAVISION
-- Work Orders F9 not pressed			= NOTINDIMEF9
-- Need to click on the PROCESS button	= PROCESS
-- Need to RESET and F9					= RESETF9
-- No F9								= NOF9
-- No Break Notes						= NOBREAKNOTES
-- Overlapping Start Times				= OVERLAPTIMES
-- WO's Over 7 Days						= OVER7DAYS
--=======================================================================================================================================

IF OBJECT_ID('tempdb..#TBL_WO_ERRS') IS NOT NULL
    DROP TABLE #TBL_WO_ERRS

CREATE TABLE #TBL_WO_ERRS
(
	WO_No					VARCHAR(20)
	, CSC					VARCHAR(65)
	, WO_ERROR				VARCHAR(20)
	, WO_Status				VARCHAR(100)
	, ResourceName			VARCHAR(100)
	, Description			VARCHAR(8000)
	, Service_Start_Date	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WO_No					VARCHAR(25)
	, WO_Status				VARCHAR(25)
	, Service_Start_Date	DATETIME
	, CSC					VARCHAR(65)
	, Comp_no				VARCHAR(20)
	, Company				VARCHAR(30)
	, RPR_revenue			DEC(10,2)
	, WO_ERROR				VARCHAR(25)
	, ResourceName			VARCHAR(100)
	, Description			VARCHAR(8000)
)
/*
--=======================================================================================================================================
-- In Dime, Not Navision
--=======================================================================================================================================
	IF (@PARM_error = 'NOTINNAVISION' OR @PARM_error IS NULL) 
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	WOH.No_				AS WO_No
					, COALESCE(NULLIF(D.CSC, 'SVCDIMESCHEDULER_PRD'), WOH.[Account Administrator])	AS CSC
					, 'NOTINNAVISION'	AS WO_ERROR
					, S.WO_Status		AS WO_Status
					, NULL				AS ResourceName
					, NULL				AS Description
					, WOH.[Service Start Date]	AS Service_Start_Date
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN
					(
						SELECT	DISTINCT R.WO_No
								, CSC
						FROM
						(
							SELECT	T.TaskNo AS WO_No
									, T.TaskNo + '|' + R.ResourceNo + '|' + CASE C.CategoryName WHEN 'BOOKED' THEN 'SHIFT' ELSE C.CategoryName END AS SHIFT_CODE
									, UPPER(REPLACE(A.CreatedUser, 'TPA\', '')) AS CSC
							FROM DIME_SCHEDULER.dbo.Appointment A
								INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
								INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
								INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
								INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
							WHERE C.CategoryName NOT IN ('MU','NOTE') 
								AND A.Start BETWEEN @PARM_START AND @PARM_STOP
								--AND UPPER(REPLACE(A.CreatedUser, 'TPA\', '')) IN (@PARM_CSC)
						) R
							LEFT OUTER JOIN
								(
									SELECT	DISTINCT [Work Order No_] AS WO_No
											, [Work Order No_] + '|' + No_ + '|' + Purpose AS SHIFT_CODE
									FROM dbo.[Examinetics$Resource Schedule Entry]
								) X ON X.WO_No = R.WO_No COLLATE Latin1_General_100_CI_AS
									AND X.SHIFT_CODE = R.SHIFT_CODE COLLATE Latin1_General_100_CI_AS
						WHERE X.SHIFT_CODE IS NULL
					) D ON D.WO_No = WOH.No_  COLLATE Latin1_General_100_CI_AS
			WHERE WOH.service_type IN (@PARM_Service_Type)
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				AND COALESCE(NULLIF(UPPER(REPLACE(D.CSC, 'TPA\', '')), 'SVCDIMESCHEDULER_PRD'), WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS) IN (@PARM_CSC)
	END
*/

--=======================================================================================================================================
-- In Navision, Not Dime
--=======================================================================================================================================
	IF (@PARM_error = 'NOTINDIMEF9' OR @PARM_error IS NULL) 
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	WOH.No_			AS WO_No
					, WOH.[Account Administrator] AS CSC
					, 'NOTINDIMEF9'	AS WO_ERROR
					, S.WO_Status	AS WO_Status
					, NULL			AS ResourceName
					, NULL			AS Description
					, WOH.[Service Start Date]	AS Service_Start_Date
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			WHERE WOH.[Account Administrator] IN (@PARM_CSC)
				AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
				AND WOH.service_type IN (@PARM_Service_Type) 
				AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED')
				AND WOH.No_ NOT IN (SELECT TaskNo COLLATE Latin1_General_100_CI_AS FROM DIME_SCHEDULER.dbo.Task)

			-- Need F9.  First query is regular shifts, second is shift that cross midnight F9
			UNION ALL
			SELECT	RSE.[Work Order No_]	AS WO_No
					, WOH.[Account Administrator]	AS CSC
					, 'NOTINDIMEF9'			AS WO_ERROR
					, S.WO_Status			AS WO_Status
					, NULL					AS ResourceName
					, NULL					AS Description
					, MIN(RSE.Date)			AS Service_Start_Date
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RSE.[Work Order No_]
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				LEFT OUTER JOIN
					(
						SELECT	R.ResourceNo
								, A.Start
								, A.[End]
						FROM DIME_SCHEDULER.dbo.Appointment A
							INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
							INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
							INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
							INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
							INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.TaskNo COLLATE Latin1_General_100_CI_AS
						WHERE C.CategoryName NOT IN ('MU','NOTE','PROPOSED','TRUCK_LOCATION','PLANNED','OPEN')
					) Z ON Z.ResourceNo = RSE.No_ COLLATE Latin1_General_100_CI_AS
							AND DATEPART(MONTH, RSE.Date) = DATEPART(MONTH, Z.Start)
							AND DATEPART(DAY, RSE.Date) = DATEPART(DAY, Z.Start)
							AND DATEPART(YEAR, RSE.Date) = DATEPART(YEAR, Z.Start)
							AND DATEPART(HOUR, RSE.[Start Time]) = DATEPART(HOUR, Z.Start)
							AND DATEPART(MINUTE, RSE.[Start Time]) = DATEPART(MINUTE, Z.Start)
							AND DATEPART(HOUR, RSE.[Stop Time]) = DATEPART(HOUR, Z.[End])
							AND DATEPART(MINUTE, RSE.[Stop Time]) = DATEPART(MINUTE, Z.[end])
							AND (DATEPART(MONTH, DATEADD(DAY,0,RSE.Date)) = DATEPART(MONTH, Z.[End])
								OR DATEPART(MONTH, DATEADD(DAY, 1, RSE.Date)) = DATEPART(MONTH, Z.[End]))
							AND (DATEPART(DAY, DATEADD(DAY,0,RSE.Date)) = DATEPART(DAY, Z.[End])
								OR DATEPART(DAY, DATEADD(DAY, 1, RSE.Date)) = DATEPART(DAY, Z.[End]))
							AND (DATEPART(YEAR, DATEADD(DAY,0,RSE.Date)) = DATEPART(YEAR, Z.[End])
								OR DATEPART(YEAR, DATEADD(DAY, 1, RSE.Date)) = DATEPART(YEAR, Z.[End]))
			WHERE WOH.[Account Administrator] IN (@PARM_CSC)
				AND RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.No_ <> '' 
				AND COALESCE(Z.ResourceNo,'') = ''
			GROUP BY RSE.[Work Order No_]
					, WOH.[Account Administrator]
					, S.WO_Status

		-- Work Orders not in DIME F9 not pressed
			UNION ALL
			SELECT	DISTINCT WO_No			AS WO_No
					, T.CSC					AS CSC
					, 'NOTINDIMEF9'			AS WO_ERROR
					, T.WO_Status			AS WO_Status
					, T.ResourceName		AS ResourceName
					, T.Description			AS Description
					, T.Service_Start_Date	AS Service_Start_Date
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, WOH.[Account Administrator]	AS CSC
						, WOH.No_ + '|' + RSE.No_ + '|' + CONVERT(VARCHAR(10), RSE.Date, 101) AS NAV_WO
						, S.WO_Status
						, RSE.Description	AS ResourceName
						, RSE.[Shift Code]	AS Description
						, WOH.[Service Start Date] AS Service_Start_Date
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
																					AND RSE.No_ <> ''
																					AND RSE.[Work Order No_] <> 'NON-WO TIME' 
				WHERE WOH.[Account Administrator] IN (@PARM_CSC)
					AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
					AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')
					AND WOH.service_type IN (@PARM_Service_Type)
					AND WOH.Modified_Date < CONVERT(DATE, GETDATE())
			) T
				LEFT OUTER JOIN
					(
						SELECT CONVERT(VARCHAR(20), T.TaskNo)+ '|' + R.ResourceNo + '|' + CONVERT(VARCHAR(10), A.Start, 101) AS DIME
						FROM DIME_SCHEDULER.dbo.Appointment A
							INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
							INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
							INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
					) D ON D.DIME = T.NAV_WO COLLATE Latin1_General_100_CI_AS
			WHERE D.DIME IS NULL

	END


--=======================================================================================================================================
-- These work orders were set to Dime but an error occurred during processing.  
-- These can be fixed by clicking on the Dime Status box on the Work Order, finding the error and click on the Process button.
--=======================================================================================================================================
	IF (@PARM_error = 'PROCESS' OR @PARM_error IS NULL) 
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	DISTINCT RSE.[Work Order No_] AS WO_No
					, WOH.[Account Administrator] AS CSC
					, 'PROCESS'		AS WO_ERROR
					, S.WO_Status			AS WO_Status
					, NULL	AS ResourceName
					, NULL	AS Description
					, WOH.[Service Start Date]	AS Service_Start_Date
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE 
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			WHERE WOH.[Account Administrator] IN (@PARM_CSC)
				AND RSE.appt_id = 0
				AND RSE.date >= '09/27/2015'
				AND RSE.No_ <> ''
				AND RSE.send_to_dime = 1
	END

--=======================================================================================================================================
--These had an error during processing and need to be reset and f9.
--=======================================================================================================================================
	IF (@PARM_error = 'RESETF9' OR @PARM_error IS NULL) 
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	T.TaskNo			AS WO_No
					, UPPER(REPLACE(A.CreatedUser, 'TPA\', '' COLLATE Latin1_General_100_CI_AS)) AS CSC
					, 'RESETF9'		AS WO_ERROR
					, C.CategoryName	AS WO_Status
					, R.ResourceName	AS ResourceName
					, A.Subject			AS Description
					, A.Start			AS Service_Start_Date
			FROM DIME_SCHEDULER.dbo.[Appointment] A
				INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
				INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
				INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
				INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
			WHERE C.CategoryName NOT IN ('MU','NOTE')
				AND UPPER(REPLACE(A.CreatedUser, 'TPA\', '' COLLATE Latin1_General_100_CI_AS)) IN (@PARM_CSC)
			GROUP BY T.TaskNo
					, UPPER(REPLACE(A.CreatedUser, 'TPA\', '' COLLATE Latin1_General_100_CI_AS))
					, C.CategoryName
					, R.ResourceName
					, A.Subject		
					, A.Start		
			HAVING COUNT(*) > 1

			-- In Dime Not Navision - BOTH Units & Techs.
			UNION ALL
			SELECT	T.TaskNo			AS WO_No
					, COALESCE(NULLIF(UPPER(REPLACE(A.CreatedUser, 'TPA\', '')), 'SVCDIMESCHEDULER_PRD'), WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS)	AS CSC
					, 'RESETF9'			AS WO_ERROR
					, C.CategoryName	AS WO_Status
					, R.ResourceName	AS ResourceName
					, A.Subject			AS Description
					, MIN(A.Start)		AS Service_Start_Date
			FROM DIME_SCHEDULER.dbo.Appointment A
				INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
				INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
				INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
				INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
				LEFT OUTER JOIN DIME_SCHEDULER.dbo.Job J ON J.id = T.id
				LEFT OUTER JOIN .dbo.[Examinetics$Resource Schedule Entry] RSE ON DATEPART(MONTH, RSE.Date) = DATEPART(MONTH, A.Start)
																						AND DATEPART(DAY, RSE.Date) = DATEPART(DAY, A.Start)
																						AND DATEPART(YEAR, RSE.Date) = DATEPART(YEAR, A.Start)
																						AND DATEPART(HOUR, RSE.[Start Time]) = DATEPART(HOUR, A.Start)
																						AND DATEPART(MINUTE, RSE.[Start Time]) = DATEPART(MINUTE, A.Start)
																						AND DATEPART(HOUR, RSE.[Stop Time]) = DATEPART(HOUR, A.[End])
																						AND DATEPART(MINUTE, RSE.[Stop Time]) = DATEPART(MINUTE, A.[End])
																						AND (DATEPART(MONTH, DATEADD(DAY,0,RSE.Date)) = DATEPART(MONTH, A.[End])
																							OR DATEPART(MONTH, DATEADD(DAY, 1, RSE.Date)) = DATEPART(MONTH, A.[End]))
																						AND (DATEPART(DAY, DATEADD(DAY,0,RSE.Date)) = DATEPART(DAY, A.[End])
																							OR DATEPART(DAY, DATEADD(DAY, 1, RSE.Date)) = DATEPART(DAY, A.[End]))
																						AND (DATEPART(YEAR, DATEADD(DAY,0,RSE.Date)) = DATEPART(YEAR, A.[End])
																							OR DATEPART(YEAR, DATEADD(DAY, 1, RSE.Date)) = DATEPART(YEAR, A.[End]))
																						AND RSE.No_ = R.ResourceNo COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN .dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.Taskno COLLATE Latin1_General_100_CI_AS
			WHERE ((DATEPART(DAY, A.Start) = DATEPART(DAY, A.[End]) AND J.Category IS NOT NULL)
					OR DATEPART(DAY, A.Start) <> DATEPART(DAY, A.[End]))
				AND COALESCE(RSE.No_, '') = ''
				AND C.CategoryName NOT IN ('MU','NOTE','PROPOSED','TRUCK_LOCATION','PLANNED','OPEN')
				AND COALESCE(NULLIF(UPPER(REPLACE(A.CreatedUser, 'TPA\', '')), 'SVCDIMESCHEDULER_PRD'), WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS) IN (@PARM_CSC)
				AND A.Start BETWEEN @PARM_START AND @PARM_STOP
			GROUP BY T.TaskNo
					, COALESCE(NULLIF(UPPER(REPLACE(A.CreatedUser, 'TPA\', '')), 'SVCDIMESCHEDULER_PRD'), WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS)
					, C.CategoryName
					, R.ResourceName
					, A.Subject	
END

--=======================================================================================================================================
-- Work Orders F9 not pressed
--=======================================================================================================================================
	IF (@PARM_error = 'NOF9' OR @PARM_error IS NULL)
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	DISTINCT WO_No			AS WO_No
					, T.CSC
					, 'NOF9'				AS WO_ERROR
					, T.WO_Status			AS WO_Status
					, T.ResourceName		AS ResourceName
					, T.Description			AS Description
					, T.Service_Start_Date	AS Service_Start_Date
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, WOH.[Account Administrator] AS CSC
						, WOH.No_ + '|' + RSE.No_ + '|' + CONVERT(VARCHAR(10), RSE.Date, 101) AS NAV_WO
						, S.WO_Status
						, RSE.Description	AS ResourceName
						, RSE.[Shift Code]	AS Description
						, WOH.[Service Start Date] AS Service_Start_Date
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
																					AND RSE.No_ <> ''
																					AND RSE.[Work Order No_] <> 'NON-WO TIME' 
				WHERE WOH.[Account Administrator] IN (@PARM_CSC)
					AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
					AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
					AND WOH.service_type IN (@PARM_Service_Type)
					AND WOH.Modified_Date < CONVERT(DATE, GETDATE())
			) T
				LEFT OUTER JOIN
					(
						SELECT CONVERT(VARCHAR(20), T.TaskNo)+ '|' + R.ResourceNo + '|' + CONVERT(VARCHAR(10), A.Start, 101) AS DIME
						FROM DIME_SCHEDULER.dbo.Appointment A
							INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
							INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
							INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
					) D ON D.DIME = T.NAV_WO COLLATE Latin1_General_100_CI_AS
			WHERE D.DIME IS NULL
	END
*/
/*
--=======================================================================================================================================
-- No Break Notes
--=======================================================================================================================================
	IF (@PARM_error = 'NOBREAKNOTES' OR @PARM_error IS NULL)
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	DISTINCT WO_No
					, 'NOBREAKNOTES'	AS WO_ERROR
					, T.WO_Status		AS WO_Status
					, NULL	AS ResourceName
					, NULL	AS Description
					, T.Service_Start_Date	AS Service_Start_Date
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, S.WO_Status		AS WO_Status
						, WOH.[Service Start Date]	AS Service_Start_Date
						, RSE.break_notes	AS RSE_Break_Notes
						, CONVERT(TIME, CASE WHEN NULLIF(RSE.break_time, '1/1/1753') IS NOT NULL	THEN DATEADD(day, DATEDIFF(day, RSE.break_time, 0), RSE.break_time) END) AS RSE_Break_Time
						, CASE WHEN CHARINDEX('Break Notes', A.Body) = 0 THEN '' ELSE SUBSTRING(A.Body, CHARINDEX('Break Notes', A.Body) + 13, LEN(A.Body) - (CHARINDEX('Break Notes', A.Body) + 12)) END AS DIME_Break_Notes
						, CONVERT(TIME, CASE WHEN CHARINDEX('Break Duration', A.Body) = 0 THEN '' ELSE SUBSTRING(A.Body, CHARINDEX('Break Duration', A.Body) + 16, 4) END) AS DIME_Break_Time
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
					LEFT OUTER JOIN DIME_SCHEDULER.dbo.Appointment A ON A.AppointmentID = RSE.appt_id
				WHERE WOH.[Account Administrator] IN (@PARM_CSC)
					AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
					AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
					AND WOH.service_type IN (@PARM_Service_Type)
			) T
			WHERE RSE_Break_Notes <> ''
				AND RSE_Break_Time > '00:00:00.0000000'
				AND DIME_Break_Notes IS NULL
	END
*/

--=======================================================================================================================================
-- WO's Over 24 Hrs
--=======================================================================================================================================
	IF (@PARM_error = 'OVER24HRS' OR @PARM_error IS NULL) AND'AUDIO' IN (@PARM_Service_Type)
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	T.TaskNo			AS WO_No
					, UPPER(REPLACE(A.CreatedUser, 'TPA\', '')) AS CSC
					, 'OVER24HRS'		AS WO_ERROR
					, C.CategoryName	AS WO_Status
					, R.ResourceName	AS ResourceName
					, A.Subject			AS Description
					, A.Start			AS Service_Start_Date
			FROM DIME_SCHEDULER.dbo.Appointment A
				INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
				INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
				INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
				INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
			WHERE UPPER(REPLACE(A.CreatedUser, 'TPA\', '')) IN (@PARM_CSC)
				AND A.DurationInSeconds > 86400
				AND A.CategoryId NOT IN (1, 2)
	END

--=======================================================================================================================================
-- XM_Dime_Conflicts - Over Lapping Times
--=======================================================================================================================================
	IF (@PARM_error = 'OVERLAPTIMES' OR @PARM_error IS NULL)
	BEGIN

		INSERT INTO #TBL_WO_ERRS
			SELECT	WO_No
					, CSC
					, 'OVERLAPTIMES'	AS WO_ERROR
					, WO_Status
					, ResourceName
					, Description
					, Service_Start_Date
			FROM
			(
				SELECT	T.TaskNo AS WO_No
						, UPPER(REPLACE(A.CreatedUser, 'TPA\', ''))	AS CSC
						, C.CategoryName AS WO_Status
						, R.ResourceName
						, A.Subject	AS Description
						, A.Start	AS Service_Start_Date
						, A.[End]
						, LEAD(A.Start) OVER (PARTITION BY R.ResourceName ORDER BY A.Start) AS Next_Start
				FROM DIME_SCHEDULER.dbo.Appointment A
					INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
					INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
					INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
					INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
					INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON CONVERT(VARCHAR(20), WOH.No_) = CONVERT(VARCHAR(20), T.TaskNo) COLLATE Latin1_General_100_CI_AS
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE UPPER(REPLACE(A.CreatedUser, 'TPA\', '')) IN (@PARM_CSC)
					AND A.Start BETWEEN @PARM_START AND @PARM_STOP
					AND WOH.service_type IN (@PARM_Service_Type)
					AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
					AND C.CategoryName NOT IN ('MU','NOTE') 
			) X
			WHERE DATEDIFF(MINUTE, [End], Next_Start) < 0

			UNION ALL
			SELECT	WO_No
					, CSC
					, 'OVERLAPTIMES'	AS WO_ERROR
					, WO_Status
					, ResourceName
					, Description
					, Service_Start_Date
			FROM
			(
				SELECT	T.TaskNo AS WO_No
						, UPPER(REPLACE(A.CreatedUser, 'TPA\', ''))	AS CSC
						, C.CategoryName AS WO_Status
						, R.ResourceName
						, A.Subject	AS Description
						, A.Start	AS Service_Start_Date
						, A.[End]
						, LEAD(A.Start) OVER (PARTITION BY R.ResourceName ORDER BY A.Start) AS Next_Start
				FROM DIME_SCHEDULER.dbo.Appointment A
					INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
					INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
					INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
					INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
				WHERE UPPER(REPLACE(A.CreatedUser, 'TPA\', '')) IN (@PARM_CSC)
					AND T.TaskNo = 'NON-WO TIME'
					AND C.CategoryName NOT IN ('MU','NOTE') 
			) X
			WHERE DATEDIFF(MINUTE, [End], Next_Start) < 0
	END

--=======================================================================================================================================
-- XM_Dime_Conflicts - WO's Over 7 Days
--=======================================================================================================================================
	IF (@PARM_error = 'OVER7DAYS' OR @PARM_error IS NULL)
	BEGIN
		INSERT INTO #TBL_WO_ERRS
			SELECT	DISTINCT WOH.No_
					, WOH.[Account Administrator] AS CSC
					, 'OVER7DAYS'		AS WO_ERROR
					, C.CategoryName	AS WO_Status
					, R.ResourceName	AS ResourceName
					, A.Subject			AS Description
					, MIN(A.Start)		AS Service_Start_Date
			FROM dbo.[Examinetics$Work Order Header] WOH
				LEFT OUTER JOIN DIME_SCHEDULER.dbo.Task T
					INNER JOIN DIME_SCHEDULER.dbo.Appointment A ON A.TaskId = T.id
					INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
					INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
					INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
						ON T.TaskNo = WOH.No_ COLLATE Latin1_General_100_CI_AS
			WHERE WOH.[Account Administrator] IN (@PARM_CSC)
				AND NULLIF(WOH.[Service Start Date], '1753-01-01 00:00:00.000') IS NOT NULL
				AND NULLIF(WOH.[Service End Date], '1753-01-01 00:00:00.000') IS NOT NULL
				AND WOH.[Service Start Date] > '01/01/2015'
				AND Datediff(day, WOH.[Service Start Date], WOH.[Service End Date]) > 7
				AND WOH.service_type = 'AUDIO'
				AND WOH.No_ <> 'NON-WO TIME'
			GROUP BY WOH.No_
					, WOH.[Account Administrator]		
					, C.CategoryName
					, R.ResourceName
					, A.Subject		
	END

 --SELECT * FROM #TBL_WO_ERRS --WHERE WO_ERROR = 'NOTINDIMEF9'

--=======================================================================================================================================
-- Report Result
--=======================================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	T.WO_No										AS WO_No
			, T.WO_Status								AS WO_Status
			, T.Service_Start_Date						AS Service_Start_Date
			, T.CSC										AS CSC
			, C.[Company No_]							AS Comp_no
			, C.[Company Name]							AS Company
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(T.WO_No, 1, 0)	AS RPR_revenue
			, T.WO_ERROR								AS WO_ERROR
			, T.ResourceName							AS ResourceName
			, T.Description								AS Description
	FROM #TBL_WO_ERRS T
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.WO_No COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	ORDER BY CSC
			, WO_ERROR DESC		

	SELECT	DISTINCT WO_No				
			, WO_Status			
			, CONVERT(DATETIME, CONVERT(DATE, Service_Start_Date)) AS Service_Start_Date
			, CSC				
			, Comp_no			
			, Company			
			, RPR_revenue		
			, WO_ERROR			
			, ResourceName		
			, STUFF((	SELECT CHAR(10) + Description
						FROM #TBL_TEMP 
						WHERE WO_No = T.WO_No
							AND WO_ERROR = T.WO_ERROR
							AND ResourceName = T.ResourceName
						ORDER BY Description
						FOR XML PATH('')),1,1,''
					) AS Description
		
	FROM #TBL_TEMP T
	ORDER BY CSC
			, WO_ERROR
			, WO_No
			, ResourceName
