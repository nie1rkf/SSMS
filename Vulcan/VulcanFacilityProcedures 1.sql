--USE SourceLinkDb
--GO 

/*
completed appointments VULCAN MATERIALS COMPANY Id:3330213	XM_ID:112936
add employee summary

CREATE NONCLUSTERED INDEX IDX_Employees_PrimaryLocationId_XM_ID
ON dbo.Employees (PrimaryLocationId)
INCLUDE (XM_ID)

*/

DECLARE @StartDate DATE = '2025-01-01';
DECLARE @EndDate DATE = '2025-12-31';
DECLARE @CompanyId INT = 3330213;

SELECT
    cl.Id AS FacilityID,
    cl.Alias AS FacilityName,
    cl.XM_ID AS FacilityXID,
	e.Id AS EmployeeID,
	p.LastName + ', ' + p.FirstName AS EmployeeName,
	e.XM_ID AS EmployeeXID
INTO #tmpCoreData
FROM SourceLink.SourceLinkDb.dbo.CustomerLocations cl
INNER JOIN SourceLink.SourceLinkDb.dbo.Items i ON i.Id = cl.Id
INNER JOIN SourceLink.SourceLinkDb.dbo.Employees e ON e.PrimaryLocationId = cl.Id
INNER JOIN SourceLink.SourceLinkDb.dbo.Items ei ON ei.Id = e.Id
INNER JOIN SourceLink.SourceLinkDb.dbo.People p ON p.Id = e.Id
WHERE
    cl.CompanyId = @CompanyId
    AND i.Active = 1
	AND ei.Active = 1
	AND cl.Alias <> 'CREATED IN ERROR (USE)'
ORDER BY cl.Alias, p.LastName, p.FirstName;

CREATE NONCLUSTERED INDEX IDX_tmpCoreData
ON dbo.#tmpCoreData (EmployeeID)
INCLUDE (FacilityID,FacilityName,FacilityXID,EmployeeName,EmployeeXID);

SELECT 
	appt.Id AS ApptID,
    appt.Date AS ApptDate,
    appt.ContextId AS OrderId,
    cd.FacilityID,
    cd.FacilityName,
    cd.FacilityXID,
    cd.EmployeeID,
    cd.EmployeeName,
    cd.EmployeeXID
INTO #tmpApptData
FROM SourceLink.SourceLinkDb.dbo.Appointments appt
INNER JOIN #tmpCoreData cd ON cd.EmployeeID = appt.AttendeeId
WHERE appt.Status = 5 -- Completed
	AND CONVERT(DATE, appt.Date) BETWEEN @StartDate AND @EndDate;

SELECT 
    od.OrderId,
    od.Sku AS SvcProcName,
    ad.ApptDate,
    ad.FacilityID,
    ad.FacilityName,
    ad.FacilityXID,
    ad.EmployeeID,
    ad.EmployeeName,
    ad.EmployeeXID,
	CASE WHEN od.Sku = 'Audiogram' THEN 'X' ELSE '' END AS Audio,
	CASE WHEN od.Sku = 'Chest X-Ray - 2 View (B Reading)' THEN 'X' ELSE '' END AS ILOX,
	CASE WHEN od.Sku = 'Clearance - Respirator Online Questionnaire' OR od.Sku = 'Clearance: Silica, Clinic' THEN 'X' ELSE '' END AS [Clear],
	CASE WHEN od.Sku = 'Physical - Environmental (Medical History w. Head to Toe Skin Exam)' THEN 'X' ELSE '' END AS Vitals,
	CASE WHEN od.Sku = 'Pulmonary Function Test (Silica - NIOSH Certified Tech)' THEN 'X' ELSE '' END AS Spiro,
	CASE WHEN od.Sku = 'Respirator Clearance' THEN 'X' ELSE '' END AS Resp,
	CASE WHEN od.Sku = 'Urine Non-DOT 9 Panel Drug Screen (1Source Acct)' OR od.Sku = 'Urine Non-DOT Drug Screen (1Source Acct) - DOT Mirror (-THC) Panel'
		OR od.Sku = 'Urine Non-DOT Drug Screen (1Source Acct) - DOT Mirror Panel' THEN 'X' ELSE '' END AS Urine,
	CASE WHEN od.Sku = 'Venipuncture' THEN 'X' ELSE '' END AS Blood,
	CASE WHEN od.Sku = 'Vision Exam - Basic' THEN 'X' ELSE '' END AS Vision
INTO #tmpReportData
FROM SourceLink.SourceLinkDb.dbo.OrderDetails od
INNER JOIN #tmpApptData ad ON ad.OrderId = od.OrderId
ORDER BY ad.ApptDate, ad.OrderId, ad.FacilityName, ad.EmployeeName;

SELECT DISTINCT
	rd.OrderId,
	dt.Name AS DocTypeName
INTO #tmpDocTypes
FROM #tmpReportData rd
INNER JOIN SourceLink.SourceLinkDb.dbo.Documents d ON d.ContextId = rd.OrderId
INNER JOIN SourceLink.SourceLinkDb.dbo.DocumentTypes dt ON dt.Id = d.TypeId

SELECT DISTINCT
	n.ContextId AS OrderId,
	n.Subject AS EmployeeSummary
INTO #tmpNotes
FROM SourceLink.SourceLinkDb.dbo.Notes n 
INNER JOIN #tmpReportData rd ON rd.OrderId = n.ContextId
WHERE n.Subject LIKE '%Order Complete%'

SELECT DISTINCT
	rd.OrderId,
    rd.SvcProcName,
    rd.ApptDate,
    rd.FacilityID,
    rd.FacilityName,
    rd.FacilityXID,
    rd.EmployeeID,
    rd.EmployeeName,
    rd.EmployeeXID,
    rd.Audio,
    rd.ILOX,
    rd.Clear,
    rd.Vitals,
    rd.Spiro,
    rd.Resp,
    rd.Urine,
    rd.Blood,
    rd.Vision,
	CASE WHEN note_employee.EmployeeSummary IS NOT NULL THEN 'X' ELSE '' END AS EmployeeSummary,
	CASE WHEN dt_employer.DocTypeName IS NOT NULL THEN 'X' ELSE '' END AS EmployerSummary
FROM #tmpReportData rd
LEFT JOIN #tmpDocTypes dt_employer ON dt_employer.OrderId = rd.OrderId
	AND dt_employer.DocTypeName = 'Procedure Summary CCF2000 (Client)'
--LEFT JOIN #tmpDocTypes dt_employee ON dt_employee.OrderId = rd.OrderId
--	AND dt_employee.DocTypeName = ''
LEFT JOIN #tmpNotes note_employee ON note_employee.OrderId = rd.OrderId
WHERE dt_employer.OrderId IS NOT NULL;

--DROP TABLE #tmpCoreData;
--DROP TABLE #tmpApptData;
--DROP TABLE #tmpReportData;
--DROP TABLE #tmpDocTypes;
--DROP TABLE #tmpNotes;