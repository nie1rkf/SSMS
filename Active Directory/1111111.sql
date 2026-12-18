DECLARE @PARM_LOGID	INT
SET @PARM_LOGID = 1
/*
UPDATE dbo.EXM_AD_ImportFile
SET BusinessPhone			= REPLACE(BusinessPhone, ',','')
	, Middle_Name			= REPLACE(Middle_Name, '.','')
	, Supervisor_Primary	= REPLACE(Supervisor_Primary, '.','')

WHERE LOG_ID = @PARM_LOGID

UPDATE dbo.EXM_AD_ImportFile
SET Employee_Code			= RTRIM(LTRIM(Employee_Code))
	, Firstname				= RTRIM(LTRIM(Firstname))
	, Lastname				= RTRIM(LTRIM(Lastname))
	, Middle_Name			= RTRIM(LTRIM(Middle_Name))
	, Supervisor_Primary	= RTRIM(LTRIM(Supervisor_Primary))
	, Department_Desc		= RTRIM(LTRIM(Department_Desc))
	, Department			= RTRIM(LTRIM(Department))
	, Employee_Status		= RTRIM(LTRIM(Employee_Status))
	, Position				= RTRIM(LTRIM(Position))
	, Street				= RTRIM(LTRIM(Street))
	, City					= RTRIM(LTRIM(City))
	, State					= RTRIM(LTRIM(State))
	, Zipcode				= RTRIM(LTRIM(Zipcode))
	, CompanyCellPhone		= RTRIM(LTRIM(CompanyCellPhone))
	, BusinessPhone			= RTRIM(LTRIM(BusinessPhone))
WHERE LOG_ID = @PARM_LOGID
*/
SELECT	I.Employee_Code
		, I.Employee_Status
		, I.Firstname
		, I.Middle_Name
		, I.Lastname
		--, CASE WHEN OU.OU IS NULL AND I.Department_Desc = 'Field Services - Audio' THEN 'LEAVITT, RICHARD J' ELSE I.Supervisor_Primary	END AS Supervisor_Primary	
		--, CASE WHEN OU.OU IS NULL AND I.Department_Desc = 'Field Services - Audio' THEN 'LEAVITT' ELSE I.Supervisor_Last				END AS Supervisor_Last		
		--, CASE WHEN OU.OU IS NULL AND I.Department_Desc = 'Field Services - Audio' THEN 'RICHARD' ELSE I.Supervisor_First				END AS Supervisor_First		
		--, CASE WHEN OU.OU IS NULL AND I.Department_Desc = 'Field Services - Audio' THEN 'J' ELSE I.Supervisor_Middle					END AS Supervisor_Middle	
		--, CASE WHEN OU.OU IS NULL AND I.Department_Desc = 'Field Services - Audio' THEN 'ou=Operations' ELSE OU.OU						END AS Manager_OU
		--, CASE WHEN OU.OU IS NULL AND I.Department_Desc = 'Field Services - Audio' THEN 'CU=RICHARD LEAVITT,ou=Operations,DC=TPA,DC=HEALTHEVAL,DC=COM' ELSE'CU=' + OU.Firstname + ' ' + OU.Lastname + ',' + OU.OU + ',DC=TPA,DC=HEALTHEVAL,DC=COM' END AS Import
		, I.Street
		, I.City
		, I.State
		, I.Zipcode
		, I.Position
		, I.Department_Desc
		, I.BusinessPhone
		, I.CompanyCellPhone
FROM 
(
SELECT	Employee_Code
		, Employee_Status
		, Firstname
		, Middle_Name
		, Lastname
		, Supervisor_Primary
		, LEFT(Supervisor_Primary, CHARINDEX(',', Supervisor_Primary) - 1)	AS Supervisor_Last
		, SUBSTRING(Supervisor_Primary
					, CHARINDEX(',', Supervisor_Primary) + 2
					, CASE	WHEN CHARINDEX(' ', Supervisor_Primary, CHARINDEX(',', Supervisor_Primary) + 2) = 0 
							THEN LEN(Supervisor_Primary) - CHARINDEX(',', Supervisor_Primary)
							ELSE (CHARINDEX(' ', Supervisor_Primary, CHARINDEX(',', Supervisor_Primary) + 2)) - (CHARINDEX(',', Supervisor_Primary) + 2) END) AS Supervisor_First
		, RIGHT(Supervisor_Primary, CASE WHEN CHARINDEX(' ', Supervisor_Primary, CHARINDEX(',', Supervisor_Primary) + 2) = 0 
				THEN ''
				ELSE LEN(Supervisor_Primary) - (CHARINDEX(' ', Supervisor_Primary, CHARINDEX(',', Supervisor_Primary) + 2)) END) AS Supervisor_Middle
		, Street
		, City
		, State
		, Zipcode
		, Position
		, Department_Desc
		, BusinessPhone
		, CompanyCellPhone
FROM dbo.EXM_AD_ImportFile 
) I
	LEFT OUTER JOIN dbo.EXM_AD_ImportFile_ManagerOU OU ON OU.Lastname = I.Supervisor_Last
													AND OU.Firstname = I.Supervisor_First
													AND OU.Middle_Name = I.Supervisor_Middle
WHERE State = 'KS'
ORDER BY I.Lastname
		, I.Firstname
