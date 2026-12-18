/*
--======================================================================================================================================================
-- INSERT new DATES into dbo.DIM_DATES table
PRINT 'INSERT new DATES into dbo.DIM_DATES table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_DATES
	SELECT	CONVERT(INT, REPLACE(CONVERT(DATE, D.DTE), '-', '')) AS DateKey
			, CONVERT(DATETIME, D.DTE) AS FullDate
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(D.DTE) + ' ' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(D.DTE)) AS AccountingPeriodName
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(D.DTE) AS AccountingPeriodYear
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(D.DTE) AS AccountingPeriodYearStartDate
			, CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStop(D.DTE))) AS AccountingPeriodYearStopDate
			, CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (1, 2, 3) THEN 1
					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (4, 5, 6) THEN 2
					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (7, 8, 9) THEN 3
					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (10, 11, 12) THEN 4 END AS AccountingPeriodQuarter
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) AS AccountingPeriodNumber
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodMonth(D.DTE) AS AccountingPeriodMonth
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodStart(D.DTE) AS AccountingPeriodStartDate
			, CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(D.DTE))) AS AccountingPeriodStopDate
			, DATEADD(DAY, - DATEPART(WEEKDAY, D.DTE) + 1, D.DTE) AS WeekOf
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodWeek(D.DTE) AS AccountingPeriodWeek
			, DATEPART(WEEKDAY, D.DTE) AS DayNumberOfWeek
			, DATENAME(WEEKDAY, D.DTE) AS EnglishDayNameOfWeek
			, (SELECT translation FROM DataPipe_PROD.dbo.uf_EXM_LanguageTranslation('DATES', 'WEEKDAYNAME', DATENAME(WEEKDAY, D.DTE), 'spa')) AS SpanishDayNameOfWeek
			, DAY(D.DTE) AS DayNumberOfMonth
			, DATEPART(DAYOFYEAR, D.DTE) AS DayNumberOfYear
			, DATENAME(MONTH, D.DTE) AS EnglishMonthName
			, (SELECT translation FROM DataPipe_PROD.dbo.uf_EXM_LanguageTranslation('DATES', 'MONTHNAME', DATENAME(MONTH, D.DTE), 'spa')) AS SpanishMonthName
			, YEAR(D.DTE) AS CalendarYear
			, MONTH(D.DTE) AS MonthNumberOfYear
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_DateDays(D.DTE,D.DTE, 'FULL')) AS ProductionDays
	FROM
	(
		-- Change DATEADD(YEAR, -4, DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0)) to the year to change the start date of the VIEW
		SELECT	DATEADD(DAY, S.date_index, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()) + 1, 0))) AS DTE
		FROM MIS_Reports.dbo.Date_Index S
		WHERE DATEADD(DAY, S.date_index, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0))) < MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()) + 2, 0)) 
	) D
		LEFT OUTER JOIN dbo.DIM_DATES DIM ON DIM.DateKey = CONVERT(INT, REPLACE(CONVERT(DATE, D.DTE), '-', ''))
	WHERE DIM.DateKey IS NULL
*/

--======================================================================================================================================================
-- INSERT new ACCT_ADMIN into dbo.DIM_ACCTADMIN table
--INSERT INTO dbo.DIM_ACCTADMIN (Employee_No, UserID, Primary_Role, Role_String, DateAdded, DateModified)
--	values ('999999', 'UNKNOWN', 'ACCT_ADMIN', 'ACCT_ADMIN', GETDATE(), GETDATE())
PRINT 'INSERT new ACCT_ADMIN into dbo.DIM_ACCTADMIN table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_ACCTADMIN (Employee_No, UserID, Primary_Role, Role_String, Default_Service_Type, LastName, FirstName, Job_Title, Company_Email, Inactive, DateAdded, DateModified)
	SELECT	X.Employee_No
			, X.UserID
			, X.[Primary_Role]
			, X.Role_String
			, X.Default_Service_Type
			, X.LastName
			, X.FirstName
			, X.Job_Title
			, X.Company_Email
			, X.Inactive
			, GETDATE() AS DateAdded
			, GETDATE() AS DateModified
	FROM
	(
		SELECT	U.employee_no COLLATE Latin1_General_100_CI_AS AS Employee_No
				, U.[User ID] COLLATE Latin1_General_100_CI_AS AS UserID 
				, U.role_primary		AS [Primary_Role]
				, U.role_string			AS Role_String
				, U.default_service_type AS Default_Service_Type
				, E.[Last Name]			AS LastName
				, E.[First Name]		AS FirstName
				, E.[Job Title]			AS Job_Title
				, E.[Company E-Mail]	AS Company_Email
				, E.blocked				As Inactive
		FROM EXM_NAVISION.dbo.[Examinetics$User Setup] U
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
		WHERE (U.role_primary = 'ACCT_ADMIN' OR U.role_string = 'ACCT_ADMIN')
	) X
		LEFT OUTER JOIN dbo.DIM_ACCTADMIN DIM ON DIM.Employee_No = X.Employee_No
	WHERE DIM.ID IS NULL

-- UPDATE ACCT_ADMIN information in the dbo.DIM_ACCTADMIN table
PRINT 'UPDATE ACCT_ADMIN information in the dbo.DIM_ACCTADMIN table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET	  DIM.UserID				= N.UserID
	, DIM.[Primary_Role]		= N.[Primary_Role]
	, DIM.Role_String			= N.Role_String
	, DIM.Default_Service_Type	= N.Default_Service_Type
	, DIM.LastName				= N.LastName
	, DIM.FirstName				= N.FirstName
	, DIM.Job_Title				= N.Job_Title
	, DIM.Company_Email			= N.Company_Email
	, DIM.Inactive				= N.Inactive
	, DateModified				= GETDATE()
FROM dbo.DIM_ACCTADMIN DIM
	INNER JOIN
		(
			SELECT	Employee_No
					, COALESCE(UPPER(LTRIM(RTRIM(UserID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM([Primary_Role]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Role_String))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Default_Service_Type))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(LastName))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(FirstName))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Job_Title))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Company_Email))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Inactive))),'') AS Current_CompSTR
			FROM dbo.DIM_ACCTADMIN
		) C ON C.Employee_No = DIM.Employee_No
	INNER JOIN
		(
			SELECT	U.employee_no				COLLATE Latin1_General_100_CI_AS	AS Employee_No
					, U.[User ID]				COLLATE Latin1_General_100_CI_AS	AS UserID
					, U.role_primary			COLLATE Latin1_General_100_CI_AS	AS [Primary_Role]
					, U.role_string				COLLATE Latin1_General_100_CI_AS	AS Role_String
					, U.default_service_type	COLLATE Latin1_General_100_CI_AS	AS Default_Service_Type
					, E.[Last Name]				COLLATE Latin1_General_100_CI_AS	AS LastName
					, E.[First Name]			COLLATE Latin1_General_100_CI_AS	AS FirstName
					, E.[Job Title]				COLLATE Latin1_General_100_CI_AS	AS Job_Title
					, E.[Company E-Mail]		COLLATE Latin1_General_100_CI_AS	AS Company_Email
					, E.blocked														AS Inactive
					, COALESCE(UPPER(LTRIM(RTRIM(U.[User ID]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(U.role_primary))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(U.role_string))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(U.default_service_type))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(E.[Last Name]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(E.[First Name]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(E.[Job Title]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(E.[Company E-Mail]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(E.blocked))),'')  COLLATE Latin1_General_100_CI_AS AS New_CompSTR
			FROM EXM_NAVISION.dbo.[Examinetics$User Setup] U
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
		) N ON N.Employee_No = DIM.Employee_No
WHERE C.Current_CompSTR <> N.New_CompSTR

--======================================================================================================================================================
-- INSERT new WO Status Types into dbo.DIM_STATUS table
-- INSERT INTO dbo.DIM_WOSTATUS (WO_Status, Description, DateAdded, DateModified)
--	VALUES ('SCHEDULED', 'Considered Scheduled After Communicated', GETDATE(), GETDATE())
PRINT 'INSERT new WO Status Types into dbo.DIM_STATUS table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_WOSTATUS (WO_Status, Description, DateAdded, DateModified)
	SELECT	OS.setting						AS Service_Type
			, OS.description				AS Description
			, GETDATE()						AS DateAdded
			, GETDATE()						AS DateModified
	FROM EXM_NAVISION.dbo.Examinetics$Option_Settings OS
		LEFT OUTER JOIN dbo.DIM_WOSTATUS DIM ON DIM.WO_Status = OS.setting COLLATE Latin1_General_100_CI_AS
	WHERE OS.type = 'STATUS'
		AND OS.option_index < 200
		AND DIM.ID IS NULL
	ORDER BY option_index


--======================================================================================================================================================
-- INSERT new Service Types into dbo.DIM_SERVICETYPE table
-- INSERT INTO dbo.DIM_SERVICETYPE (Service_Type, Description, DateAdded, DateModified)
--	VALUES ('UNKNOWN', 'Unknown Service Type', GETDATE(), GETDATE())
PRINT 'INSERT new Service Types into dbo.DIM_SERVICETYPE table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_SERVICETYPE (Service_Type, Description, Division_Code, Department_Code, GL_Account, DateAdded, DateModified)
	SELECT	OS.setting						AS Service_Type
			, OS.description				AS Description
			, OS.default_division_code		AS Division_Code
			, OS.default_department_code	AS Department_Code
			, OS.default_gl_account_no		AS GL_Account
			, GETDATE()						AS DateAdded
			, GETDATE()						AS DateModified
	FROM EXM_NAVISION.dbo.Examinetics$Option_Settings OS
		LEFT OUTER JOIN dbo.DIM_SERVICETYPE DIM ON DIM.Service_Type = OS.setting COLLATE Latin1_General_100_CI_AS
	WHERE OS.type = 'SVCTYPE'
		AND DIM.ID IS NULL

-- UPDATE Service Types information in the dbo.DIM_SERVICETYPE table
PRINT 'UPDATE Service Types information in the dbo.DIM_SERVICETYPE table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET	  DIM.Description		= N.Description
	, DIM.Division_Code		= N.Division_Code
	, DIM.Department_Code	= N.Department_Code
	, DIM.GL_Account		= N.GL_Account
	, DateModified			= GETDATE()
FROM dbo.DIM_SERVICETYPE DIM
	INNER JOIN
		(
			SELECT	Service_Type
					, COALESCE(UPPER(LTRIM(RTRIM(Description))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Division_Code))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Department_Code))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(GL_Account))),'') AS Current_CompSTR
			FROM dbo.DIM_SERVICETYPE
		) C ON C.Service_Type = DIM.Service_Type
	INNER JOIN
		(
			SELECT	setting						COLLATE Latin1_General_100_CI_AS	AS Service_Type
					, description				COLLATE Latin1_General_100_CI_AS	AS Description
					, default_division_code		COLLATE Latin1_General_100_CI_AS	AS Division_Code
					, default_department_code	COLLATE Latin1_General_100_CI_AS	AS Department_Code
					, default_gl_account_no		COLLATE Latin1_General_100_CI_AS	AS GL_Account
					, COALESCE(UPPER(LTRIM(RTRIM(description))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(default_division_code))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(default_department_code))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(default_gl_account_no))),'')  COLLATE Latin1_General_100_CI_AS AS New_CompSTR
			FROM EXM_NAVISION.dbo.Examinetics$Option_Settings
			WHERE type = 'SVCTYPE'
		) N ON N.Service_Type = DIM.Service_Type
WHERE C.Current_CompSTR <> N.New_CompSTR

--======================================================================================================================================================
-- INSERT new Reason Codes into dbo.DIM_REASONCODES table
--INSERT INTO dbo.DIM_REASONCODES (Reason_Code, Description, Include, DateAdded, DateModified)
--	values ('', 'No Reason Code Entry', 1, GETDATE(), GETDATE())
PRINT 'INSERT new Reason Codes into dbo.DIM_REASONCODES table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_REASONCODES (Reason_Code, Description, Include, DateAdded, DateModified)
	SELECT	RC.Code AS Reason_Code
			, RC.Description 
			, CASE WHEN V.CODE IS NULL THEN 1 ELSE 0 END AS Include
			, GETDATE()	AS DateAdded
			, GETDATE()	AS DateModified
	FROM EXM_NAVISION.dbo.[Examinetics$Reason Code] RC
		LEFT OUTER JOIN MIS_Reports.dbo.uv_NAV_CON_Variance V ON V.CODE = RC.Code	
		LEFT OUTER JOIN dbo.DIM_REASONCODES DIM ON DIM.Reason_Code = RC.Code COLLATE Latin1_General_100_CI_AS 
	WHERE DIM.ID IS NULL
	ORDER BY RC.Code

PRINT 'UPDATE Reason Codes information in the dbo.DIM_REASONCODES table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET	  DIM.Description	= N.Description
	, DIM.[Include] = N.[Include]
	, DIM.DateModified	= GETDATE()
FROM dbo.DIM_REASONCODES DIM
	INNER JOIN
		(
			SELECT	ID
					, COALESCE(UPPER(LTRIM(RTRIM(Description))),'') AS Current_CompSTR
			FROM dbo.DIM_REASONCODES
		) C ON C.ID = DIM.ID
	INNER JOIN
		(
			SELECT	RC.Code				COLLATE Latin1_General_100_CI_AS	AS Reason_Code
					, RC.Description	COLLATE Latin1_General_100_CI_AS	AS Description
					, CASE WHEN V.CODE IS NULL THEN 1 ELSE 0 END AS Include
					, COALESCE(UPPER(LTRIM(RTRIM(RC.description))),'') COLLATE Latin1_General_100_CI_AS AS New_CompSTR
			FROM EXM_NAVISION.dbo.[Examinetics$Reason Code] RC
				LEFT OUTER JOIN MIS_Reports.dbo.uv_NAV_CON_Variance V ON V.CODE = RC.Code	
		) N ON N.Reason_Code = DIM.Reason_Code
WHERE C.Current_CompSTR <> N.New_CompSTR

--======================================================================================================================================================
-- INSERT new Source Types into dbo.DIM_SOURCETYPE table
PRINT 'INSERT new Source Types into dbo.DIM_SOURCETYPE table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_SOURCETYPE (Source_Type, Description, DateAdded, DateModified)
	SELECT	COALESCE(NULLIF(OS.setting, ''), 'UNKNOWN')	AS Source_Type
			, OS.description				AS Description
			, GETDATE()						AS DateAdded
			, GETDATE()						AS DateModified
	FROM EXM_NAVISION.dbo.Examinetics$Option_Settings OS
		LEFT OUTER JOIN dbo.DIM_SOURCETYPE DIM ON DIM.Source_Type = COALESCE(NULLIF(OS.setting, ''), 'UNKNOWN') COLLATE Latin1_General_100_CI_AS
	WHERE OS.type = 'SOURCE'
		AND DIM.ID IS NULL

-- UPDATE Service Types information in the dbo.DIM_SERVICETYPE table
PRINT 'UPDATE Service Types information in the dbo.DIM_SERVICETYPE table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET	  DIM.Description		= N.Description
	, DateModified			= GETDATE()
FROM dbo.DIM_SOURCETYPE DIM
	INNER JOIN
		(
			SELECT	setting						COLLATE Latin1_General_100_CI_AS	AS Source_Type
					, description				COLLATE Latin1_General_100_CI_AS	AS Description
			FROM EXM_NAVISION.dbo.Examinetics$Option_Settings
			WHERE type = 'SVCTYPE'
		) N ON N.Source_Type = DIM.Source_Type
WHERE DIM.Description <> N.Description

--======================================================================================================================================================
-- INSERT new Customers into dbo.DIM_CUSTOMERS table
PRINT 'INSERT new Customers into dbo.DIM_CUSTOMERS table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_CUSTOMERS (Company_No, Company_Name, Customer_No, Customer_Name, Customer_Address, Customer_Address2, Customer_City, Customer_State
								, Customer_Zip, Customer_Country, Customer_PhoneNo, SourceType, SetCode, NAISC_Code, SpiroRef, Participant_ID_Used
								, Site_Contact_No, Billing_Contact_No, Report_Contact_No, Credit_Hold, DateAdded, DateModified)
	SELECT	CUS.company_no AS Company_No
			, C.[Company Name] AS Company_Name
			, CUS.No_ AS Customer_No
			, CUS.Name AS Customer_Name
			, CUS.Address AS Customer_Address
			, CUS.[Address 2] AS Customer_Address2
			, CUS.City AS Customer_City
			, CUS.County AS Customer_State
			, CUS.[Post Code] AS Customer_Zip
			, CUS.[Country_Region Code] AS Customer_Country
			, C.[Phone No_]	AS Customer_PhoneNo
			, COALESCE(NULLIF(CUS.Source, ''), C.Source) AS SourceType
			, CUS.set_code
			, C.NAISC_code
			, C.spiro_ref
			, CUS.participant_id_used
			, CUS.[Site Contact No_]
			, CUS.[Billing Contact No_]
			, CUS.[Report-To Contact No_]
			, CUS.[Credit Limit (LCY)]
			, GETDATE()	AS DateAdded
			, GETDATE()	AS DateModified
	FROM EXM_NAVISION.dbo.Examinetics$Customer CUS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C on C.No_ = CUS.company_no
		LEFT OUTER JOIN dbo.DIM_CUSTOMERS DIM ON DIM.Customer_No = CUS.No_ COLLATE Latin1_General_100_CI_AS
	WHERE C.[Company No_] NOT IN ('100000', '100001', '100010', '100007', '100008')
		--AND CUS.Inactive = 0
		AND DIM.ID IS NULL

-- UPDATE Customer information in the dbo.DIM_CUSTOMERS table
PRINT 'UPDATE Customer information in the dbo.DIM_CUSTOMERS table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET	DIM.Company_No				= N.Company_No
	, DIM.Company_Name			= N.Company_Name			
	, DIM.Customer_Name			= N.Customer_Name			
	, DIM.Customer_Address		= N.Customer_Address		
	, DIM.Customer_Address2		= N.Customer_Address2		
	, DIM.Customer_City			= N.Customer_City			
	, DIM.Customer_State		= N.Customer_State		
	, DIM.Customer_Zip			= N.Customer_Zip			
	, DIM.Customer_Country		= N.Customer_Country		
	, DIM.Customer_PhoneNo		= N.Customer_PhoneNo		
	, DIM.SourceType			= N.SourceType			
	, DIM.SetCode				= N.SetCode				
	, DIM.NAISC_Code			= N.NAISC_Code			
	, DIM.SpiroRef				= N.SpiroRef				
	, DIM.Participant_ID_Used	= N.Participant_ID_Used	
	, DIM.Site_Contact_No		= N.Site_Contact_No		
	, DIM.Billing_Contact_No	= N.Billing_Contact_No	
	, DIM.Report_Contact_No		= N.Report_Contact_No
	, DIM.Credit_Hold			= N.Credit_Hold	
	, DIM.DateModified			= GETDATE()
FROM dbo.DIM_CUSTOMERS DIM
	INNER JOIN
		(
			SELECT	Customer_No
					, COALESCE(UPPER(LTRIM(RTRIM(Company_No))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Company_Name))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_Name))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_Address))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_Address2))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_City))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_State))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_Zip))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_Country))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Customer_PhoneNo))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SourceType))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SetCode))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(NAISC_Code))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SpiroRef))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Participant_ID_Used))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Site_Contact_No))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Billing_Contact_No))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Report_Contact_No))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Credit_Hold))),'') AS Current_CompSTR
			FROM dbo.DIM_CUSTOMERS
		) C ON C.Customer_No = DIM.Customer_No
	INNER JOIN
		(
			SELECT	CUS.No_							COLLATE Latin1_General_100_CI_AS AS Customer_No
					, CUS.company_no				COLLATE Latin1_General_100_CI_AS AS Company_No
					, C.[Company Name]				COLLATE Latin1_General_100_CI_AS AS Company_Name
					, CUS.Name						COLLATE Latin1_General_100_CI_AS AS Customer_Name
					, CUS.Address					COLLATE Latin1_General_100_CI_AS AS Customer_Address
					, CUS.[Address 2]				COLLATE Latin1_General_100_CI_AS AS Customer_Address2
					, CUS.City						COLLATE Latin1_General_100_CI_AS AS Customer_City
					, CUS.County					COLLATE Latin1_General_100_CI_AS AS Customer_State
					, CUS.[Post Code]				COLLATE Latin1_General_100_CI_AS AS Customer_Zip
					, CUS.[Country_Region Code]		COLLATE Latin1_General_100_CI_AS AS Customer_Country
					, C.[Phone No_]					COLLATE Latin1_General_100_CI_AS AS Customer_PhoneNo
					, COALESCE(NULLIF(CUS.Source, ''), C.Source) COLLATE Latin1_General_100_CI_AS AS SourceType
					, CUS.set_code					COLLATE Latin1_General_100_CI_AS AS SetCode
					, C.NAISC_code					COLLATE Latin1_General_100_CI_AS AS NAISC_Code
					, C.spiro_ref					COLLATE Latin1_General_100_CI_AS AS SpiroRef
					, CUS.participant_id_used		COLLATE Latin1_General_100_CI_AS AS Participant_ID_Used
					, CUS.[Site Contact No_]		COLLATE Latin1_General_100_CI_AS AS Site_Contact_No
					, CUS.[Billing Contact No_]		COLLATE Latin1_General_100_CI_AS AS Billing_Contact_No
					, CUS.[Report-To Contact No_]	COLLATE Latin1_General_100_CI_AS AS Report_Contact_No
					, CUS.[Credit Limit (LCY)]		AS Credit_Hold
					, COALESCE(UPPER(LTRIM(RTRIM(CUS.company_no))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(C.[Company Name]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.Name))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.Address))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.[Address 2]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.City))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.County))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.[Post Code]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.[Country_Region Code]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(C.[Phone No_]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(COALESCE(NULLIF(CUS.Source, ''), C.Source)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.set_code))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(C.NAISC_code))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(C.spiro_ref))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.participant_id_used))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.[Site Contact No_]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.[Billing Contact No_]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.[Report-To Contact No_]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CUS.[Credit Limit (LCY)]))),'') COLLATE Latin1_General_100_CI_AS AS New_CompSTR
			FROM EXM_NAVISION.dbo.Examinetics$Customer CUS
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C on C.No_ = CUS.company_no
			WHERE C.[Company No_] NOT IN ('100000', '100001', '100010')
				--AND CUS.Inactive = 0
		) N ON N.Customer_No = DIM.Customer_No
WHERE C.Current_CompSTR <> N.New_CompSTR

--======================================================================================================================================================
-- UPDATE Tech information in the dbo.DIM_TECHS table
PRINT 'UPDATE Tech information in the dbo.DIM_TECHS table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET DIM.RSE_NAME				= N.RSE_NAME
	, DIM.Default_Service_Type	= N.Default_Service_Type
	, DIM.Resource_Group		= N.Resource_Group
	, DIM.Employment_Date		= N.Employment_Date
	, DIM.Termination_Date		= N.Termination_Date
	, DIM.Address				= N.Address
	, DIM.City					= N.City
	, DIM.State					= N.State
	, DIM.PostCode				= N.PostCode
	, DIM.Inactive				= N.Inactive
	, DIM.DateModified			= GETDATE()
FROM dbo.DIM_TECHS DIM
	INNER JOIN
		(
			SELECT	DISTINCT RSE_No
					, COALESCE(UPPER(LTRIM(RTRIM(RSE_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Default_Service_Type))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Resource_Group))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Employment_Date)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Termination_Date)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Address))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(City))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM([State]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(PostCode))),'') + '~' 
						+ COALESCE(CONVERT(VARCHAR(1), Inactive),'') AS Current_CompSTR
			FROM dbo.DIM_TECHS
		) C ON C.RSE_No = DIM.RSE_No
	INNER JOIN
		(
			SELECT	RSE_No
					, RSE_NAME
					, Default_Service_Type
					, Resource_Group
					, Employment_Date
					, Termination_Date
					, Address
					, City
					, State
					, PostCode
					, Inactive
					, COALESCE(UPPER(LTRIM(RTRIM(RSE_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Default_Service_Type))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Resource_Group))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Employment_Date)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Termination_Date)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Address))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(City))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM([State]))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(PostCode))),'') + '~' 
						+ COALESCE(CONVERT(VARCHAR(1), Inactive),'') AS NEW_CompSTR
			FROM 
			(
				SELECT	DISTINCT R.No_	COLLATE SQL_Latin1_General_CP1_CI_AS AS RSE_No 
						, R.Name + CASE WHEN CONVERT(VARCHAR(2), R.Blocked) = '1' THEN '(TERM)' ELSE '' END COLLATE SQL_Latin1_General_CP1_CI_AS AS RSE_NAME
						, CASE WHEN CHARINDEX('MMP', R.[Resource Group No_]) > 0 THEN 'MMP' ELSE 'Audio' END COLLATE SQL_Latin1_General_CP1_CI_AS AS Default_Service_Type
						, R.[Resource Group No_] COLLATE SQL_Latin1_General_CP1_CI_AS AS Resource_Group
						, R.[Employment Date]	AS Employment_Date
						, NULLIF(E.[Termination Date], '17530101') AS Termination_Date
						, R.Address		COLLATE SQL_Latin1_General_CP1_CI_AS AS Address
						, R.City		COLLATE SQL_Latin1_General_CP1_CI_AS AS City
						, R.County		COLLATE SQL_Latin1_General_CP1_CI_AS AS [State]
						, R.[Post Code] COLLATE SQL_Latin1_General_CP1_CI_AS AS PostCode
						, COALESCE(R.Blocked, E.Blocked) AS Inactive
				FROM EXM_NAVISION.dbo.[Examinetics$Resource] R
					LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Employee] E ON E.No_ = R.No_ 
			) R
		) N ON N.RSE_No = DIM.RSE_No
WHERE C.Current_CompSTR <> N.NEW_CompSTR

--======================================================================================================================================================
-- INSERT new Techs into dbo.DIM_TECHS table
PRINT 'INSERT new Techs into dbo.DIM_TECHS table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_TECHS (RSE_No, RSE_NAME, Default_Service_Type, Resource_Group, RSE_TypeNo, RSE_Type
							, Employment_Date, Termination_Date, Address, City, State, PostCode, Inactive, DateAdded, DateModified)
	SELECT	X.RSE_No				
			, X.RSE_NAME				
			, X.Default_Service_Type	
			, X.Resource_Group
			, X.RSE_TypeNo			
			, X.RSE_Type				
			, X.Employment_Date
			, X.Termination_Date		
			, X.Address				
			, X.City					
			, X.State					
			, X.PostCode
			, X.Inactive			
			, GETDATE()	AS DateAdded
			, GETDATE()	AS DateModified
	FROM
	(
		SELECT	DISTINCT R.No_	COLLATE SQL_Latin1_General_CP1_CI_AS AS RSE_No 
				, R.Name + CASE WHEN R.Blocked = 1 THEN '(TERM)' ELSE '' END AS RSE_NAME
				, CASE WHEN CHARINDEX('MM', R.[Resource Group No_]) > 0 OR R.[Resource Group No_] = 'DRIVER TECH' THEN 'MMP' ELSE 'Audio' END AS Default_Service_Type
				, R.[Resource Group No_] AS Resource_Group
				, 1 AS RSE_TypeNo
				, 'OHS' AS RSE_Type
				, R.[Employment Date] AS Employment_Date
				, NULLIF(E.[Termination Date], '17530101') AS Termination_Date
				, R.Address
				, R.City
				, R.County AS [State]
				, R.[Post Code] AS PostCode
				, COALESCE(R.Blocked, E.Blocked) AS Inactive
		FROM EXM_NAVISION.dbo.[Examinetics$Resource] R
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Employee] E ON E.No_ = R.No_ 
		WHERE R.Type = 0 
			AND R.[Resource Group No_] NOT IN ('OHS_EXTRA')
			AND (DATEADD(DAY, - DATEPART(WEEKDAY, R.[Employment Date]) + 1, CONVERT(DATE, R.[Employment Date]))
							<= CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, 7 - DATEPART(WEEKDAY, GETDATE()), GETDATE())))
				OR NULLIF(R.[EMPLOYMENT DATE], '1/1/1753') IS NULL)
		) X
			LEFT OUTER JOIN dbo.DIM_TECHS DIM ON DIM.RSE_No = X.RSE_No 
	WHERE DIM.ID IS NULL
	ORDER BY RSE_NAME

--======================================================================================================================================================
-- INSERT new Mobile Units into dbo.DIM_UNITS table
PRINT 'INSERT new Mobile Units into dbo.DIM_UNITS table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_MOBILEUNITS (RSE_No, RSE_NAME, Default_Service_Type, Resource_Group, CSC_Owner, RSE_TypeNo, RSE_Type, DateAdded, DateModified)
	SELECT	FA.No_ AS RSE_No
			, FA.Description AS RSE_NAME
			, CASE WHEN CHARINDEX('MMP', FA.[Resource Group No_]) > 0 THEN 'MMP' ELSE 'Audio' END AS Default_Service_Type
			, FA.[Resource Group No_] AS Resource_Group
			, RR.CSC_Owner
			, 2 AS RSE_TypeNo
			, 'Unit' AS RSE_Type
			, GETDATE()	AS DateAdded
			, GETDATE()	AS DateModified
	FROM EXM_NAVISION.dbo.[Examinetics$Fixed Asset] FA
		LEFT OUTER JOIN
			(
				SELECT B.Unit_No
						, A.name AS Region_Name
						, A.[owner] AS CSC_Owner
				FROM EXM_NAVISION.dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(
							SELECT	RR.target	AS Unit_No
									, MIN(RM.region_no) AS Region_No
							FROM EXM_NAVISION.dbo.Examinetics$region_mgmt RM
								INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= GETDATE()
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > GETDATE())
								AND RR.type = 'UNIT'
							GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) RR ON RR.Unit_No = FA.No_
		LEFT OUTER JOIN dbo.DIM_MOBILEUNITS DIM ON DIM.RSE_No = FA.No_ COLLATE Latin1_General_100_CI_AS
	WHERE FA.Blocked = 0
		AND FA.Inactive = 0
		AND FA.[Resource Type] = 2
		AND DIM.ID IS NULL

-- UPDATE Unit information in the dbo.DIM_UNITS table
PRINT 'UPDATE Unit information in the dbo.DIM_UNITS table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET DIM.RSE_NAME				= N.RSE_NAME
	, DIM.Default_Service_Type	= N.Default_Service_Type
	, DIM.Resource_Group		= N.Resource_Group
	, DIM.CSC_Owner				= N.CSC_Owner
	, DIM.RSE_TypeNo			= N.RSE_TypeNo
	, DIM.RSE_Type				= N.RSE_Type
	, DIM.DateModified			= GETDATE()
FROM dbo.DIM_MOBILEUNITS DIM
	INNER JOIN
		(
			SELECT	RSE_No
					, COALESCE(UPPER(LTRIM(RTRIM(RSE_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Default_Service_Type))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Resource_Group))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CSC_Owner))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(1), RSE_TypeNo)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(RSE_Type))),'') AS Current_CompSTR
			FROM dbo.DIM_MOBILEUNITS
		) C ON C.RSE_No = DIM.RSE_No
	INNER JOIN
		(
			SELECT	RSE_No
					, RSE_NAME
					, Default_Service_Type
					, Resource_Group
					, CSC_Owner
					, RSE_TypeNo
					, RSE_Type
					, COALESCE(UPPER(LTRIM(RTRIM(RSE_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Default_Service_Type))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(Resource_Group))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CSC_Owner))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(1), RSE_TypeNo)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(RSE_Type))),'') AS NEW_CompSTR
			FROM 
			(
				SELECT	FA.No_ COLLATE Latin1_General_100_CI_AS AS RSE_No
						, FA.Description COLLATE Latin1_General_100_CI_AS AS RSE_NAME
						, CASE WHEN CHARINDEX('MMP', FA.[Resource Group No_]) > 0 THEN 'MMP' ELSE 'Audio' END COLLATE Latin1_General_100_CI_AS AS Default_Service_Type
						, FA.[Resource Group No_] COLLATE Latin1_General_100_CI_AS AS Resource_Group
						, RR.CSC_Owner COLLATE Latin1_General_100_CI_AS AS CSC_Owner
						, 2 AS RSE_TypeNo
						, 'Unit' AS RSE_Type
				FROM EXM_NAVISION.dbo.[Examinetics$Fixed Asset] FA
					LEFT OUTER JOIN
						(
							SELECT B.Unit_No
									, A.name AS Region_Name
									, A.[owner] AS CSC_Owner
							FROM EXM_NAVISION.dbo.[Examinetics$region_mgmt] A
								INNER JOIN
									(
										SELECT	RR.target	AS Unit_No
												, MIN(RM.region_no) AS Region_No
										FROM EXM_NAVISION.dbo.Examinetics$region_mgmt RM
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
										WHERE RM.date_start <= GETDATE()
											AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > GETDATE())
											AND RR.type = 'UNIT'
										GROUP BY RR.target
									) B ON B.Region_No = A.region_no
						) RR ON RR.Unit_No = FA.No_
				WHERE FA.Blocked = 0
					AND FA.Inactive = 0
					AND FA.[Resource Type] = 2
			) R
		) N ON N.RSE_No = DIM.RSE_No
WHERE C.Current_CompSTR <> N.NEW_CompSTR

--======================================================================================================================================================
-- INSERT new PERSON and UNIT region rules into dbo.DIM_REGION_RULES table
PRINT 'INSERT new PERSON and UNIT region rules into dbo.DIM_REGION_RULES table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_REGION_RULES (REGION_ID, RSE_ID, CSC_ID, RR_Type, Date_Start, Date_Stop, Period_No, Period_Yr, DateAdded, DateModified)
	SELECT	T1.REGION_ID
			, T1.RSE_ID
			, T1.CSC_ID
			, T1.RR_Type
			, T1.Date_Start
			, T1.Date_Stop
			, T1.Period_No
			, T1.Period_Yr
			, GETDATE() AS DateAdded
			, GETDATE() AS DateModified
	FROM
	(
		SELECT	COALESCE(X.REGION_ID, 0) AS REGION_ID
				, T.ID AS RSE_ID
				, COALESCE(X.CSC_ID, 0) AS CSC_ID
				, COALESCE(X.RR_Type, 'PERSON') AS RR_Type
				, X.date_start AS Date_Start
				, X.date_stop	AS Date_Stop
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CASE WHEN X.date_stop IS NULL THEN GETDATE() ELSE X.date_stop END) AS Period_No
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CASE WHEN X.date_stop IS NULL THEN GETDATE() ELSE X.date_stop END) AS Period_Yr
		FROM dbo.DIM_TECHS T
			LEFT OUTER JOIN
				(
					SELECT	R.ID AS REGION_ID
							, RR.target COLLATE Latin1_General_100_CI_AS AS RSE_No
							, CSC.ID AS CSC_ID
							, RR.type AS RR_Type
							, RM.date_start
							, NULLIF(RM.date_stop, '17530101') AS date_stop
					FROM dbo.DIM_REGION R
						INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = R.REGION_NO
						INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
						INNER JOIN dbo.DIM_ACCTADMIN CSC ON CSC.UserID = RM.owner COLLATE Latin1_General_100_CI_AS
					WHERE RM.date_start <= CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, 15, GETDATE())))
						AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
						AND RR.type IN ('PERSON') --, 'UNIT')
				) X ON X.RSE_No = T.RSE_No 
	) T1
			LEFT OUTER JOIN dbo.DIM_REGION_RULES DIM ON DIM.RSE_ID = T1.RSE_ID
												AND DIM.REGION_ID = T1.REGION_ID
												AND DIM.CSC_ID = T1.CSC_ID
												AND DIM.Period_No = T1.Period_No
												AND DIM.Period_Yr = T1.Period_Yr
	WHERE DIM.ID IS NULL

-- Period 1 - 365
-- Period 2 - 438
-- UPDATE PERSON and UNIT region rules in the dbo.DIM_REGION_RULES table
PRINT 'UPDATE PERSON and UNIT region rules in the dbo.DIM_REGION_RULES table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET DIM.CSC_ID = N.CSC_ID
	, DIM.Date_Start = N.Date_Start
	, DIM.Date_Stop = N.Date_Stop
	, DateModified = GETDATE()
FROM dbo.DIM_REGION_RULES DIM
	INNER JOIN
		(
			SELECT	ID
					, COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, CSC_ID)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Date_Start)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Date_Stop)))),'') AS Current_CompSTR
			FROM dbo.DIM_REGION_RULES
		) C ON C.ID = DIM.ID
	LEFT OUTER JOIN
		(
			SELECT	REGION_ID
					, RSE_ID
					, CSC_ID
					, Date_Start
					, Date_Stop
					, Period_No
					, Period_Yr
					, COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, CSC_ID)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Date_Start)))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Date_Stop)))),'') AS NEW_CompSTR
			FROM
			(
				SELECT	COALESCE(X.REGION_ID, 0) AS REGION_ID
						, T.ID AS RSE_ID
						, COALESCE(X.CSC_ID, 0) AS CSC_ID
						, COALESCE(X.RR_Type, 'PERSON') AS RR_Type
						, X.date_start AS Date_Start
						, X.date_stop	AS Date_Stop
						, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CASE WHEN NULLIF(X.date_stop, '17530101') IS NULL THEN GETDATE() ELSE X.date_stop END) AS Period_No
						, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CASE WHEN NULLIF(X.date_stop, '17530101') IS NULL THEN GETDATE() ELSE X.date_stop END) AS Period_Yr
				FROM dbo.DIM_TECHS T
					LEFT OUTER JOIN
						(
							SELECT	R.ID AS REGION_ID
									, RR.target COLLATE Latin1_General_100_CI_AS AS RSE_No
									, CSC.ID AS CSC_ID
									, RR.type AS RR_Type
									, RM.date_start
									, NULLIF(RM.date_stop, '17530101') AS date_stop
							FROM dbo.DIM_REGION R
								INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = R.REGION_NO
								INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
								INNER JOIN dbo.DIM_ACCTADMIN CSC ON CSC.UserID = RM.owner COLLATE Latin1_General_100_CI_AS
							WHERE RM.date_start <= CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, 15, GETDATE())))
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
								AND RR.type IN ('PERSON') --, 'UNIT')
						) X ON X.RSE_No = T.RSE_No 
			) T1
		) N ON N.RSE_ID = DIM.RSE_ID
			AND N.REGION_ID = DIM.REGION_ID
			AND N.Period_No = DIM.Period_No
			AND N.Period_Yr = DIM.Period_Yr
WHERE C.Current_CompSTR <> N.NEW_CompSTR COLLATE Latin1_General_100_CI_AS

--======================================================================================================================================================
-- INSERT new Contracts into dbo.DIM_CONTRACTS table
PRINT 'INSERT new Contracts into dbo.DIM_CONTRACTS table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_CONTRACTS (Customer_ID, Contract_No, REG_Hrs, HDAY_Hrs, DateAdded, DateModified)
	SELECT	CUS.ID	AS Customer_ID
			, CC.Contract_No
			, CONVERT(DEC(10,1), CON.regular_hrs)	AS REG_Hrs
			, CONVERT(DEC(10,1), CON.half_day)		AS HDAY_Hrs
			, GETDATE()	AS DateAdded
			, GETDATE()	AS DateModified
	FROM DataPipe_PROD.dbo.vw_EXM_Contact_Contract_to_Use CC
		INNER JOIN dbo.DIM_CUSTOMERS CUS ON CUS.Customer_No = CC.FirstContactNo COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CON ON CON.contract_no = CC.Contract_No
		LEFT OUTER JOIN  dbo.DIM_CONTRACTS DIM ON DIM.Customer_ID = CUS.ID
	WHERE DIM.ID IS NULL

-- UPDATE Contract information in the dbo.DIM_CONTRACTS table
PRINT 'UPDATE Contract information in the dbo.DIM_CONTRACTS table: ' + CONVERT(VARCHAR(27), GETDATE())
UPDATE DIM
SET	  DIM.Contract_No	= N.Contract_No
	, DateModified		= GETDATE()
FROM dbo.DIM_CONTRACTS DIM
	INNER JOIN
		(
			SELECT	Customer_ID
					, CONVERT(DEC(10,1), REG_Hrs)	AS REG_Hrs
					, CONVERT(DEC(10,1), HDAY_Hrs)		AS HDAY_Hrs
					, COALESCE(LTRIM(RTRIM(Contract_No)),'') + '~'
						+ COALESCE(LTRIM(RTRIM(CONVERT(VARCHAR(5), REG_Hrs))),'') + '~'
						+ COALESCE(LTRIM(RTRIM(CONVERT(VARCHAR(5), HDAY_Hrs))),'') 
					AS Current_CompSTR
			FROM dbo.DIM_CONTRACTS
		) C ON C.Customer_ID = DIM.Customer_ID
	INNER JOIN
		(
			SELECT	CUS.ID	AS Customer_ID
					, CC.Contract_No
					, CONVERT(DEC(10,1), CON.regular_hrs)	AS REG_Hrs
					, CONVERT(DEC(10,1), CON.half_day)		AS HDAY_Hrs
					, COALESCE(LTRIM(RTRIM(CC.Contract_No)),'') 
						+ COALESCE(LTRIM(RTRIM(CONVERT(VARCHAR, regular_hrs))),'') + '~'
						+ COALESCE(LTRIM(RTRIM(CONVERT(VARCHAR, half_day))),'') AS New_CompSTR
			FROM DataPipe_PROD.dbo.vw_EXM_Contact_Contract_to_Use CC 
				INNER JOIN dbo.DIM_CUSTOMERS CUS ON CUS.Customer_No = CC.FirstContactNo COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CON ON CON.contract_no = CC.Contract_No
		) N ON N.Customer_ID = DIM.Customer_ID 
WHERE C.Current_CompSTR <> N.New_CompSTR COLLATE Latin1_General_100_CI_AS
