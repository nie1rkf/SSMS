--USE SourceLinkDb
GO 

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

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#tmpApptData'))
DROP TABLE #tmpApptData;

CREATE TABLE #tmpApptData
(
	 OrderId		INT
	, ApptDate		DATETIME
	, ORG2_ID		VARCHAR(12)
	, ORG2_NAME		VARCHAR(50)
	, ORG9_ID		VARCHAR(12)
	, ORG9_NAME		VARCHAR(50)
	, EmployeeID	VARCHAR(25)
	, XID			VARCHAR(25)
	, EmployeeName	VARCHAR(60)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#tmpReportData'))
DROP TABLE #tmpReportData;

CREATE TABLE #tmpReportData
(
	OrderId		INT
	, SvcProcName	VARCHAR(250)
	, ApptDate		DATETIME
	, FacilityID	INT
	, FacilityName	VARCHAR(50)
	, FacilityXID	INT
	, EmployeeID	VARCHAR(25)
	, EmployeeName	VARCHAR(60)
	, EmployeeXID	VARCHAR(25)
	, Audio			VARCHAR(2)
	, ILOX			VARCHAR(2)
	, CLR			VARCHAR(2)
	, Vitals		VARCHAR(2)
	, Spiro			VARCHAR(2)
	, Resp			VARCHAR(2)
	, Urine			VARCHAR(2)
	, Blood			VARCHAR(2)
	, Vision		VARCHAR(2)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#tmpDocTypes'))
DROP TABLE #tmpDocTypes;

CREATE TABLE #tmpDocTypes
(
	OrderId			INT
	, DocTypeName	VARCHAR(250)
)
/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#tmpCoreData'))
DROP TABLE #tmpCoreData;

CREATE TABLE #tmpCoreData
(
	FacilityID		INT
	 , FacilityName	VARCHAR(50)
	 , FacilityXID	INT
	 , EmployeeID	VARCHAR(25)
	 , EmployeeName	VARCHAR(60)
	 , EmployeeXID	VARCHAR(25)
)
INSERT INTO #tmpCoreData
	SELECT	cl.Id AS FacilityID
			, cl.Alias AS FacilityName
			, cl.XM_ID AS FacilityXID
			, e.Id AS EmployeeID
			, p.LastName + ', ' + p.FirstName AS EmployeeName
			, e.XM_ID AS EmployeeXID
	FROM SourceLink.SourceLinkDb.dbo.CustomerLocations cl
		INNER JOIN SourceLink.SourceLinkDb.dbo.Items i ON i.Id = cl.Id
		INNER JOIN SourceLink.SourceLinkDb.dbo.Employees e ON e.PrimaryLocationId = cl.Id
		INNER JOIN SourceLink.SourceLinkDb.dbo.Items ei ON ei.Id = e.Id
		INNER JOIN SourceLink.SourceLinkDb.dbo.People p ON p.Id = e.Id
	WHERE cl.CompanyId = @CompanyId
		AND i.Active = 1
		AND ei.Active = 1
		AND cl.Alias <> 'CREATED IN ERROR (USE)'

--SELECT * FROM #tmpCoreData

CREATE NONCLUSTERED INDEX IDX_tmpCoreData
ON #tmpCoreData (EmployeeID)
INCLUDE (FacilityID,FacilityName,FacilityXID,EmployeeName,EmployeeXID);
*/

--INSERT INTO #tmpApptData
	SELECT	appt.ContextId AS OrderId
			, appt.Date AS ApptDate
			, cd.ORG2_ID
			, cd.ORG2_NAME
			, cd.ORG9_ID
			, cd.ORG9_NAME
			, cd.EmployeeID
			, cd.XID
			, cd.LNF_NAME
	FROM SourceLink.SourceLinkDb.dbo.Appointments appt
		INNER JOIN
			(
				SELECT	c.XM_ID			AS ORG2_ID
						, O2.ORG_NAME	AS ORG2_NAME
						, cl.XM_ID		AS ORG9_ID
						, O9.ORG_NAME	AS ORG9_NAME
						, e.Id			AS EmployeeID
						, e.XM_ID		AS XID
						, p.LastName + ', ' + p.FirstName AS LNF_NAME
				FROM SourceLink.SourceLinkDb.[dbo].[Customers] c
					INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = c.XM_ID
					INNER JOIN SourceLink.SourceLinkDb.dbo.CustomerLocations cl
							INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = cl.XM_ID
							INNER JOIN SourceLink.SourceLinkDb.dbo.Items i ON i.Id = cl.Id
						 ON cl.CompanyId = c.Id
					INNER JOIN SourceLink.SourceLinkDb.dbo.Employees e 
							INNER JOIN SourceLink.SourceLinkDb.dbo.Items ei ON ei.Id = e.Id
							INNER JOIN SourceLink.SourceLinkDb.dbo.People p ON p.Id = e.Id
						ON e.PrimaryLocationId = cl.Id
				WHERE c.Id = @CompanyId
					AND i.Active = 1
					AND ei.Active = 1
					AND cl.Alias <> 'CREATED IN ERROR (USE)'
			) cd ON cd.EmployeeID = appt.AttendeeId
	WHERE appt.Status = 5 -- Completed

--SELECT * FROM #tmpApptData

INSERT INTO #tmpReportData
	SELECT	od.OrderId
			, od.Sku AS SvcProcName
			, ad.ApptDate
			, ad.FacilityID
			, ad.FacilityName
			, ad.FacilityXID
			, ad.EmployeeID
			, ad.EmployeeName
			, ad.EmployeeXID
			, CASE WHEN od.Sku = 'Audiogram' THEN 'X' ELSE '' END AS Audio
			, CASE WHEN od.Sku = 'Chest X-Ray - 2 View (B Reading)' THEN 'X' ELSE '' END AS ILOX
			, CASE WHEN od.Sku = 'Clearance - Respirator Online Questionnaire' OR od.Sku = 'Clearance: Silica, Clinic' THEN 'X' ELSE '' END AS CLR
			, CASE WHEN od.Sku = 'Physical - Environmental (Medical History w. Head to Toe Skin Exam)' THEN 'X' ELSE '' END AS Vitals
			, CASE WHEN od.Sku = 'Pulmonary Function Test (Silica - NIOSH Certified Tech)' THEN 'X' ELSE '' END AS Spiro
			, CASE WHEN od.Sku = 'Respirator Clearance' THEN 'X' ELSE '' END AS Resp
			, CASE WHEN od.Sku = 'Urine Non-DOT 9 Panel Drug Screen (1Source Acct)' OR od.Sku = 'Urine Non-DOT Drug Screen (1Source Acct) - DOT Mirror (-THC) Panel'
				OR od.Sku = 'Urine Non-DOT Drug Screen (1Source Acct) - DOT Mirror Panel' THEN 'X' ELSE '' END AS Urine
			, CASE WHEN od.Sku = 'Venipuncture' THEN 'X' ELSE '' END AS Blood
			, CASE WHEN od.Sku = 'Vision Exam - Basic' THEN 'X' ELSE '' END AS Vision
	FROM SourceLink.SourceLinkDb.dbo.OrderDetails od
		INNER JOIN #tmpApptData ad ON ad.OrderId = od.OrderId
	ORDER BY ad.ApptDate, ad.OrderId, ad.FacilityName, ad.EmployeeName;

--select * from #tmpReportData

INSERT INTO #tmpDocTypes
	SELECT DISTINCT rd.OrderId
			, dt.Name AS DocTypeName
	FROM #tmpReportData rd
		INNER JOIN SourceLink.SourceLinkDb.dbo.Documents d ON d.ContextId = rd.OrderId
		INNER JOIN SourceLink.SourceLinkDb.dbo.DocumentTypes dt ON dt.Id = d.TypeId
	WHERE dt.Name IN ('Procedure Summary CCF2000 (Client)', '')
--SELECT * FROM #tmpDocTypes

SELECT DISTINCT rd.OrderId
		, rd.SvcProcName
		, rd.ApptDate
		, rd.FacilityID
		, rd.FacilityName
		, rd.FacilityXID
		, rd.EmployeeID
		, rd.EmployeeName
		, rd.EmployeeXID
		, rd.Audio
		, rd.ILOX
		, rd.CLR
		, rd.Vitals
		, rd.Spiro
		, rd.Resp
		, rd.Urine
		, rd.Blood
		, rd.Vision
		, CASE WHEN dt_employee.DocTypeName IS NOT NULL THEN 'X' ELSE '' END AS EmployeeSummary
		, CASE WHEN dt_employer.DocTypeName IS NOT NULL THEN 'X' ELSE '' END AS EmployerSummary
FROM #tmpReportData rd
	LEFT JOIN #tmpDocTypes dt_employer ON dt_employer.OrderId = rd.OrderId
									AND dt_employer.DocTypeName = 'Procedure Summary CCF2000 (Client)'
	LEFT JOIN #tmpDocTypes dt_employee ON dt_employee.OrderId = rd.OrderId
									AND dt_employee.DocTypeName = ''
WHERE rd.EmployeeXID = '18168639'
--WHERE dt_employer.OrderId IS NOT NULL;
