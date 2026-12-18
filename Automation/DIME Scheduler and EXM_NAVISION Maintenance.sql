USE [EXM_NAVISION]

PRINT '1 UPDATE Actual Times'
UPDATE dbo.[Examinetics$Resource Schedule Entry]
SET start_actual = [start time]
WHERE start_actual = '1753-01-01 00:00:00.000' 
	AND [Start Time] <> '1753-01-01 00:00:00.000'
UPDATE dbo.[Examinetics$Resource Schedule Entry]
SET stop_actual = [stop time]
WHERE stop_actual = '1753-01-01 00:00:00.000' 
	AND [Stop Time] <> '1753-01-01 00:00:00.000'

-- DELETE tasks that are no longer in Navision--No Action Needed
PRINT '2 DELETE tasks that are no longer in Navision'
DELETE
FROM DIME_SCHEDULER.dbo.Task
WHERE TaskNo IN 
	(SELECT T.TaskNo
	FROM DIME_SCHEDULER.dbo.Task T
		LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.TaskNo COLLATE Latin1_General_100_CI_AS
	WHERE COALESCE(WOH.No_, '') = '' 
		AND ISNUMERIC(T.TaskNo) = 1)

-- DELETE Duplicate MUs--No Action Needed..run until no records are SELECTed
PRINT '3 DELETE Duplicate MUs'
DELETE 
FROM DIME_SCHEDULER.dbo.Appointment
WHERE AppointmentID IN 
	(SELECT TOP 50 MIN(A.AppointmentID)
	FROM DIME_SCHEDULER.dbo.[Appointment] A
		INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
		INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
		INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
	WHERE C.CategoryName = 'MU'
	GROUP BY A.Start
			, R.DisplayName
			, A.Subject
	HAVING COUNT(*) > 1)

-- DELETE duplicate Half days--No Action Needed..run until no records are SELECTed
PRINT '4 DELETE duplicate Half days'
DELETE 
FROM DIME_SCHEDULER.dbo.Appointment
WHERE AppointmentID IN 
	(SELECT TOP 50 MIN(a.AppointmentID)
	FROM DIME_SCHEDULER.dbo.[Appointment] A
		INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
		INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
		INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
	WHERE C.CategoryName = 'NOTE' 
		AND A.Subject = 'HALF DAY OPEN'
	GROUP BY A.Start
			, R.DisplayName
			, A.Subject
	HAVING COUNT(*) > 1)

-- Duplicate Truck Locations--No Action Needed..run until no records are SELECTed
PRINT '5 Duplicate Truck Locations'
DELETE 
FROM DIME_SCHEDULER.dbo.Appointment
WHERE AppointmentID IN 
	(SELECT TOP 50 MIN(A.AppointmentID)
	FROM DIME_SCHEDULER.dbo.[Appointment] A
		INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
	INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
	INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
	WHERE C.CategoryName = 'TRUCK_LOCATION'
	GROUP BY A.Start
			, R.DisplayName
			, A.Subject
	HAVING COUNT(*) > 1)

-- DELETE MU# that don't belong--No Action Needed..run until no records are SELECTed
PRINT '6 DELETE MU# that do not belong'
DELETE 
FROM DIME_SCHEDULER.dbo.Appointment
WHERE AppointmentID IN 
	(SELECT TOP 50 A.AppointmentID
	FROM DIME_SCHEDULER.dbo.Appointment A
		INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
		INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID 
		INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId 
												AND R.ResourceTypeId = 1
		WHERE C.CategoryName = 'MU' 
			AND r.ResourceNo + '|' + a.subject + '|' + CONVERT(VARCHAR(20), A.Start) NOT IN
				(SELECT DISTINCT RES.No_   + '|' + FA.Description + '|' + CONVERT(VARCHAR(20), DATEADD(WEEK, DATEDIFF(WEEK, 0, RES.Date), -1)) COLLATE Latin1_General_100_CI_AS
				FROM dbo.[Examinetics$Resource Schedule Entry] RES
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] U ON U.[Work Order No_] = RES.[Work Order No_] 
																		AND U.type = 2
					INNER JOIN dbo.[Examinetics$Fixed AsSET] FA ON FA.No_ = U.No_ 
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R ON R.No_ = RES.No_
				WHERE RES.type = 1 
					AND RES.Date >= '09/27/2015' 
					AND RES.[Work Order No_] <> 'NON-WO TIME'))

-- DELETE MU# that don't belong--No Action Needed..run until no records are SELECTed
PRINT '7 DELETE MU# that do not belong'
DELETE 
FROM DIME_SCHEDULER.dbo.Appointment
WHERE AppointmentID IN 
	(SELECT TOP 50 A.AppointmentID
	FROM DIME_SCHEDULER.dbo.Appointment A
		INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
		INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
		INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId 
												AND R.ResourceTypeId = 2
		WHERE C.CategoryName = 'MU' 
			AND R.ResourceNo + '|' + A.Subject + '|' + CONVERT(VARCHAR(20),a.Start) NOT IN
				(SELECT DISTINCT fa.No_ + '|' + r.Name + '|' + CONVERT(VARCHAR(20), DATEADD(WEEK, DATEDIFF(WEEK, 0,  RES.Date), -1)) COLLATE Latin1_General_100_CI_AS
				FROM dbo.[Examinetics$Resource Schedule Entry] RES
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] U ON U.[Work Order No_] = RES.[Work Order No_] 
																					AND U.type = 2
					INNER JOIN dbo.[Examinetics$Fixed AsSET] FA ON FA.No_ = U.No_
					INNER JOIN dbo.[Examinetics$Resource] R ON R.No_ = RES.No_
				WHERE RES.type = 1 
					AND RES.Date >= '09/27/2015' 
					AND RES.[Work Order No_] <> 'NON-WO TIME'))

-- DELETEs half days not needed--No Action Needed..run until no records are SELECTed
PRINT '8 DELETEs half days not needed'
DELETE 
FROM DIME_SCHEDULER.dbo.Appointment
WHERE appointmentid IN
	(SELECT TOP 50 A.AppointmentID
	FROM DIME_SCHEDULER.dbo.[Appointment] A
		INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
		INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
		INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
	WHERE C.CategoryName = 'NOTE' 
		AND subject = 'HALF DAY OPEN' 
		AND R.ResourceNo + '|' + CONVERT(VARCHAR(20),start) NOT IN
			(SELECT No_ + '|' + CONVERT(VARCHAR(20), date) COLLATE Latin1_General_100_CI_AS
			FROM dbo.[Examinetics$Resource Schedule Entry]
			WHERE Date >= '09/27/2015'
				AND purpose = 'SHIFT' 
				AND No_ <> '' --AND type = 1
			GROUP BY No_
					, Description
					, Date
			HAVING SUM([Duration]-1.75) <= 4))
