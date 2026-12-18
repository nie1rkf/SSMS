DECLARE @PARM_Error			VARCHAR(20)
DECLARE @PARM_checked		BIT
DECLARE @PARM_Service_Type	VARCHAR(20)
DECLARE @PARM_AA			VARCHAR(65)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

--SET @PARM_AA			= 'LAURA.MCCAULEY'
SET @PARM_START			= '11/30/2015'
SET @PARM_STOP			= '12/31/2015'
SET @PARM_Service_Type	= 'AUDIO'
SET @PARM_checked		= 1
--SET @PARM_Error			= 'MULTICOMP'

--=======================================================================================================================================
-- In Dime, Not Navision
--=======================================================================================================================================
DECLARE @TBL_TEMP TABLE
(
	WO_No			VARCHAR(20)
)

INSERT INTO @TBL_TEMP
	SELECT	DISTINCT T.TaskNo AS WO_No
			--, R.ResourceNo
			--, CASE C.CategoryName WHEN 'BOOKED' THEN 'SHIFT' END AS Purpose
	FROM DIME_SCHEDULER.dbo.Appointment A
		INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
		INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
		INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
		INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
	WHERE C.CategoryName NOT IN ('MU','NOTE') 
		AND T.TaskNo + '|' + R.ResourceNo + '|' + CASE C.CategoryName WHEN 'BOOKED' THEN 'SHIFT' END NOT IN (SELECT [Work Order No_] + '|' + No_ + '|' + Purpose
																											FROM dbo.[Examinetics$Resource Schedule Entry]
																											WHERE Date >= '09/27/2015') 
		AND A.Start >= '09/27/2015'

SELECT	WOH.[Account Administrator]	AS AE
		, WOH.Status				AS WO_Status
		, WOH.No_					AS WO_No
		--, T.ResourceNo
		--, T.Purpose
FROM @TBL_TEMP T
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON T.WO_No = WOH.No_
ORDER BY WOH.[Account Administrator]
		, WOH.No_
/*
--=======================================================================================================================================
-- Work Orders F9 not hit
--=======================================================================================================================================
	USE EXAM_PROD
SELECT	DISTINCT WOH.No_ AS WO_No
		, WOH.[Account Administrator]
		, WOH.Modified_By
		, WOH.Modified_Date
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
															AND RSE.No_ <> ''
															AND RSE.[Work Order No_] <> 'NON-WO TIME' 
WHERE WOH.[Service Start Date] >= '09/27/2015' 
	AND WOH.Status NOT IN ('LOST', 'CANCELLED') 
	AND WOH.service_type IN ('AUDIO', 'MMP', 'NESS')
	AND WOH.No_ + '|' + RSE.No_ + '|' + CONVERT(VARCHAR(10), RSE.Date, 101) NOT IN (SELECT CONVERT(VARCHAR(20), T.TaskNo)+ '|' + R.ResourceNo + '|' + CONVERT(VARCHAR(10), A.Start, 101)
																					FROM DIME_SCHEDULER.dbo.Appointment A
																						INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
																						INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
																						INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId) 
	AND WOH.Modified_Date < CONVERT(DATE, GETDATE())
ORDER BY WOH.[Account Administrator]
		, WOH.No_
*/

/*
--=======================================================================================================================================
-- WO's Booked
--=======================================================================================================================================
SELECT	WOH.[Account Administrator] AS AE
		, CONVERT(VARCHAR(2), MONTH(C.changeDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(C.changeDateTime)) AS DISPLAY_DTE
		, CONVERT(DATETIME, CONVERT(DATE, C.changeDateTime)) AS ChangeDateTime
		, COUNT(No_) AS WO_Ct
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$EXM_ChangeLog C ON C.keyValue = WOH.No_
WHERE C.tableName = 'Work Order Header' 
	AND C.fieldName = 'BOOKED' 
	AND C.newValue = '1'
	AND CONVERT(DATE, changeDateTime) BETWEEN DATEADD(d, - DATEPART(dw, CONVERT(DATE, GETDATE())) + 1, CONVERT(DATE, GETDATE())) AND DATEADD(d, 7 - DATEPART(dw, CONVERT(DATE, GETDATE())) , CONVERT(DATE, GETDATE()))
	AND WOH.[Account Administrator] IN (SELECT	DISTINCT owner
										FROM dbo.[Examinetics$region_mgmt] 
										WHERE NULLIF(DATE_STOP, '1/1/1753') IS NULL
										AND owner <> '')
GROUP BY WOH.[Account Administrator]
		, CONVERT(VARCHAR(2), MONTH(C.changeDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(C.changeDateTime))
		, CONVERT(DATETIME, CONVERT(DATE, changeDateTime))
*/

/*
--=======================================================================================================================================
-- Shifts over 24 hours in Dime
--=======================================================================================================================================
SELECT	A.CreatedUser	AS CreatedUser
		, T.TaskNo		AS WO_No
		, A.CategoryId	AS CategoryId
		, C.CategoryName	AS CategoryName
		, A.Subject		AS Purpose
		, R.ResourceNo	AS OHS_ID
		, R.DisplayName	AS OHS_NAME
		, A.Start		AS START_DATE
		, A.[End]		AS STOP_DATE
FROM DIME_SCHEDULER.dbo.Appointment A
	INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
	INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
	INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
	INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
WHERE A.DurationInSeconds > 86400
	AND A.CategoryId NOT IN (1, 2)
ORDER BY R.DisplayName
*/
/*
--=======================================================================================================================================
-- Appointments Created or Modified in Dime
--=======================================================================================================================================
SELECT	DIME_User
		, CATEGORY
		, CT
		, DTE
FROM
(
	SELECT	CreatedUser			AS DIME_User
			, 'Created'			AS CATEGORY
			, COUNT(CreatedUser) AS CT
			, CONVERT(DATETIME, CONVERT(DATE, CreatedDate))	AS DTE
	FROM DIME_SCHEDULER.dbo.Appointment
	WHERE SentFromBackoffice = 0
		AND CreatedUser NOT IN ('TPA\svcDimeScheduler_PRD', 'tpa\jyork')
	GROUP BY CreatedUser
			, CONVERT(DATETIME, CONVERT(DATE, CreatedDate))	

	UNION ALL
	SELECT	LastModifiedUser	AS DIME_User
			, 'Modified'		AS CATEGORY
			, COUNT(LastModifiedDate) AS CT
			, CONVERT(DATETIME, CONVERT(DATE, LastModifiedDate))	AS DTE
	FROM DIME_SCHEDULER.dbo.Appointment
	WHERE SentFromBackoffice = 0
		AND LastModifiedUser NOT IN ('TPA\svcDimeScheduler_PRD', 'tpa\jyork')
	GROUP BY LastModifiedUser
			, CONVERT(DATETIME, CONVERT(DATE, LastModifiedDate))
) T
WHERE DTE BETWEEN CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, GETDATE()))) AND CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, 7 - DATEPART(dw, GETDATE()), GETDATE())))
ORDER BY CATEGORY
		, DIME_User
		, DTE
*/

/*
--=======================================================================================================================================
-- Planned/Proposed
--=======================================================================================================================================
--=======================================================================================================================================
SELECT	A.[Last Modified user] AS DIME_User
		, A.[Task No_] AS WO_No
		, CASE WHEN A.Category = 'OPEN' THEN 'PLANNED' ELSE A.Category END AS DIME_Status
		, CASE A.[Database Action]
			WHEN 'I' THEN 'Insert'
			WHEN 'U' THEN 'Update'
			WHEn 'D' THEN 'Deleted' END AS ACTION
		, A.[Last Modified Date] AS DTE
FROM dbo.[Examinetics$DS Appointment] A
	INNER JOIN
		(
			SELECT	[Task No_] AS WO_No
					, MAX([Last Modified Date]) AS MAX_Last_Modified_Date
			FROM dbo.[Examinetics$DS Appointment]
			WHERE [Last Modified User] <> 'TPA\svcDimeScheduler_PRD' 
				AND Category IN ('PROPOSED','OPEN') 
				AND [Task No_] <> 'NON-WO TIME'
			GROUP BY [Task No_]
		) B ON B.WO_No = A.[Task No_]
			AND B.MAX_Last_Modified_Date = A.[Last Modified Date]
WHERE [Last Modified User] <> 'TPA\svcDimeScheduler_PRD' 
	AND Category IN ('PROPOSED','OPEN') 
	AND [Task No_] <> 'NON-WO TIME'
	--AND CONVERT(DATETIME, CONVERT(DATE, [Last Modified Date])) BETWEEN CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, GETDATE()))) 
	--																AND CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, 7 - DATEPART(dw, GETDATE()), GETDATE())))
ORDER BY A.[Last Modified user]
		, A.[Last Modified Date]
*/
/*
--=======================================================================================================================================
-- XM_Dime_Conflicts
--=======================================================================================================================================
SELECT	ROWNO
		, LAST_MODIFIED_USER
		, RESOURCE_ID
		, DISPLAY_NAME
		, START_DATE
FROM
(
	SELECT	ROW_NUMBER () OVER (ORDER BY A.[Last Modified User], AR.[Display Name], A.start) AS ROWNO
			, A.[Last Modified User]	AS LAST_MODIFIED_USER
			, A.[Entry No_]				AS RESOURCE_ID
			, AR.[Display Name]			AS DISPLAY_NAME
			, A.start					AS START_DATE
	FROM dbo.[Examinetics$DS Appointment] A
		INNER JOIN dbo.[Examinetics$DS Appointment Resource] AR ON AR.[Entry No_] = A.[Entry No_]
	WHERE A.Status = 2 
		AND [Error Message] LIKE '%conflict%' 
		AND A.Start >= '10/24/2015' 
		AND A.[Created User] <> 'TPA\svcDimeScheduler_PRD' 
		AND A.[Entry No_]  IN (	SELECT MAX([Entry No_])
								FROM dbo.[Examinetics$DS Appointment] 
								GROUP BY [Appointment Id])
		--AND A.[Entry No_] = '101072'
) X
ORDER BY ROWNO
*/
/*
--=======================================================================================================================================
-- No Breaks in DIME
--=======================================================================================================================================
SELECT DISTINCT WO_No
FROM
(
	SELECT	RSE.[Work Order No_] AS WO_No
			, WOH.service_type
			, RSE.Date AS DTE
			, RSE.break_notes AS RSE_Break_Notes
			, CONVERT(TIME, CASE WHEN NULLIF(RSE.break_time, '1/1/1753') IS NOT NULL	THEN DATEADD(day, DATEDIFF(day, RSE.break_time, 0), RSE.break_time) END) AS RSE_Break_Time
			, CASE WHEN CHARINDEX('Break Notes', A.Body) = 0 THEN '' ELSE SUBSTRING(A.Body, CHARINDEX('Break Notes', A.Body) + 13, LEN(A.Body) - (CHARINDEX('Break Notes', A.Body) + 12)) END AS DIME_Break_Notes
			, CONVERT(TIME, CASE WHEN CHARINDEX('Break Duration', A.Body) = 0 THEN '' ELSE SUBSTRING(A.Body, CHARINDEX('Break Duration', A.Body) + 16, 4) END) AS DIME_Break_Time
	FROM dbo.[Examinetics$Resource Schedule Entry] RSE
		LEFT OUTER JOIN DIME_SCHEDULER.dbo.Appointment A ON A.AppointmentID = RSE.appt_id
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE WOH.service_type IN (@PARM_Service_Type)
		AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
) T
WHERE DTE BETWEEN @PARM_START AND @PARM_STOP
	AND RSE_Break_Notes <> ''
	AND RSE_Break_Time > '00:00:00.0000000'
	AND DIME_Break_Notes IS NULL
*/