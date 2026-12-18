
DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_WO_Status		VARCHAR(20)
DECLARE	@PARM_START			DATETIME
DECLARE @PARM_DAYS			INT
DECLARE @PARM_NEW_CUSTOMER	VARCHAR(20)
DECLARE @PARM_SOURCE		VARCHAR(20)
DECLARE @PARM_CLIENT_ENGAGE	BIT
DECLARE @PARM_REGION		VARCHAR(20)


SET @PARM_CSC			= 'DIANE.BATSON'
SET @PARM_WO_Status		= 'OPEN'
SET @PARM_START			= '9/1/2024'
SET @PARM_DAYS			= 120
SET @PARM_NEW_CUSTOMER	= 'ALL'
SET @PARM_SOURCE		= /*'EXAMINETICS', '3RD_PARTY'*/ 'EXAMINETICS'
SET @PARM_REGION		= '100880'
SET @PARM_CLIENT_ENGAGE	= 0

--=======================================================================================================================================
-- Code for Report
--=======================================================================================================================================
--IF @PARM_CLIENT_ENGAGE = 0
--BEGIN
	SELECT	CSC.[User ID]						AS UserID
			, CSC.CSC_Name						AS CSC_Name
			, CSC.[Company E-Mail]				AS CSC_EMail
			, WOH.[Account Administrator]		AS CSC
			, C.[Company No_]					AS Company_No
			, C.[Company Name]					AS Company_Name
			, WOH.[Customer No_]				AS Customer_No
			, WOH.[Customer Name]				AS Customer_Name
			, WOH.[Service Address]				AS Customer_Address
			, WOH.[Service City]				AS Customer_City
			, WOH.[Service State]				AS Customer_State
			, WOH.[Service Post Code]			AS Customer_ZipCode
			, C.regulatory_agency				AS Regulatory_Agency
			, WOH.No_							AS WO_No
			, CASE WHEN OD.Customer_No IS NOT NULL THEN 'Yes' END AS ON_DEMAND_Integrated
			, OD.*
			, WOH.service_type					AS Service_Type
			, STUFF((	SELECT CHAR(10) + CONVERT(VARCHAR, CONVERT(INT, [No_ Scheduled]))
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = WOH.No_
							AND Type IN ('PANEL', 'TEST', 'CHARGE')
							AND [No_ Scheduled] > 0
						ORDER BY [Line No_]
						FOR XML PATH('')),1,1,''
					)							AS WOL_No_Scheduled
			, STUFF((	SELECT CHAR(10) + LTRIM(RTRIM(Description))
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = WOH.No_
							AND Type IN ('PANEL', 'TEST', 'CHARGE')
							AND [No_ Scheduled] > 0
						ORDER BY [Line No_]
						FOR XML PATH('')),1,1,''
					)							AS WOL_Description
			, WOH.region_no						AS Region_No
			, RM.name							AS Region_Name
			, S.WO_Status						AS WO_status
			, P_WOH.[Service Start Date]		AS Prev_Service_Start_Date
			, WOH.[Service Start Date]			AS Service_Start_Date
			, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)	AS WO_days
			, CUST.[Site Contact No_]			AS Site_Contact_No
			, CON.SiteCoord_Name				AS SiteCoord_Name
			, CON.SiteCoord_Address				AS SiteCoord_Address
			, CON.SiteCoord_CSZ					AS SiteCoord_CSZ
			, CON.SiteCoord_phone				AS SiteCoord_phone
			, CON.SiteCoord_email				AS SiteCoord_email
			, CASE WHEN WOH.Source = '' THEN 'EXAMINETICS' ELSE WOH.Source END AS WO_Source
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] P_WOH ON P_WOH.No_ = WOH.[Prior Work Order No_]
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = WOH.region_no
		LEFT OUTER JOIN
			(
				SELECT	C1.No_					AS Contact_No 
						, CASE	WHEN S.Description <> '' 
							THEN S.Description + ' ' + C1.[Name] 
							ELSE C1.[Name] END	AS SiteCoord_Name
						, C1.Address			AS SiteCoord_Address
						, COALESCE(C1.[City], '') + ', ' + COALESCE(C1.[County], '') + ' ' + COALESCE([Post Code], '') AS SiteCoord_CSZ 
						, C1.[Phone No_]		AS SiteCoord_phone
						, C1.[E-Mail]			AS SiteCoord_email
				FROM dbo.Examinetics$Contact C1
					LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C1.[Salutation Code]
			) CON ON CON.Contact_No = CUST.[Site Contact No_]
		LEFT OUTER JOIN
			(
				SELECT	U.[User ID]
						, UA.cn AS CSC_Name
						, UA.mail AS [Company E-Mail]
				FROM dbo.[Examinetics$User Setup] U
					LEFT OUTER JOIN NET_INFO.dbo.EXM_AD_UserObject_Distinct UA ON UA.sAMAccountName = U.[User ID]	 COLLATE Latin1_General_100_CI_AS
			) CSC ON CSC.[User ID] = WOH.[Account Administrator]

		-- All WOs with region type is ON-DEMAND INTEGRATED
		LEFT OUTER JOIN
			(
				SELECT WOH.[Customer No_]	AS Customer_No
						, MAX([Service Start Date]) AS [Service Start Date]
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_SaluxCustomerProgram SCP ON SCP.[Work Order No_] = WOH.no_
				WHERE SCP.[Start Date] <= DATEADD(DAY, CONVERT(INT, @PARM_DAYS), @PARM_START)
					AND S.WO_Status NOT IN ('LOST', 'CANCELLED') --, 'CLOSED')
					AND WOH.region_no IN ('101017', '101019')	-- 101017-RENTAL INTEGRATED; 101019-SUBSCRIPTION - ISOLATED
				GROUP BY WOH.[Customer No_]
			) OD ON OD.Customer_No = WOH.[Customer No_]
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND DATEADD(DAY, CONVERT(INT, @PARM_DAYS), @PARM_START)
		AND (S.WO_Status IN (@PARM_WO_Status) OR WOH.service_type = 'ON DEMAND')
		--AND WOH.[Account Administrator] IN (@PARM_CSC)
		AND COALESCE(NULLIF(WOH.Source, ''), 'EXAMINETICS')  IN (@PARM_SOURCE)
		AND (WOH.[New Customer] = @PARM_NEW_CUSTOMER OR @PARM_NEW_CUSTOMER = 'ALL')
		--AND WOH.region_no IN (@PARM_REGION)
	ORDER BY WOH.[Service Start Date] 
			, CSC.CSC_Name


--select * from EXM_NAVISION.dbo.Examinetics$EXM_SaluxCustomerProgram WHERE Customer_No = '210749'
/*
END
ELSE
BEGIN
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
	DROP TABLE #TBL_TEMP;

	CREATE TABLE #TBL_TEMP
	(
		CLIENT_ENGAGE	VARCHAR(50)
		, ORG_ID		VARCHAR(12)
		, ORG_NAME		VARCHAR(50)
	)

	INSERT INTO #TBL_TEMP
		VALUES  ('MACI DAVEY', '110697', 'ADM')
				, ('KIM LAPSLEY', '111890', 'Allnex')
				, ('KIM LAPSLEY', '112660', 'Altec Industries')
				, ('JASON PRICHARD', '100692', 'Ameren')
				, ('JASON PRICHARD', '113274', 'Arconic')
				, ('JASON PRICHARD', '111248', 'Ardagh Group')
				, ('KIM LAPSLEY', '112304', 'Ardent Mills')
				, ('KIM LAPSLEY', '113217', 'Barnes Jewish Hospital')
				, ('JASON PRICHARD', '102050', 'Bimbo Bakeries')
				, ('JASON PRICHARD', '102457', 'BNSF')
				, ('JASON PRICHARD', '110098', 'Bridgestone/Firestone')
				, ('JASON PRICHARD', '102354', 'Cemex')
				, ('KIM LAPSLEY', '103141', 'Cenveo')
				, ('JASON PRICHARD', '102096', 'CMC ')
				, ('KIM LAPSLEY', '161347', 'COCA COLA BEVERAGES NORTHEAST')
				, ('KIM LAPSLEY', '113733', 'COCA COLA BOTTLING CO CONSOLID')
				, ('KIM LAPSLEY', '113125', 'COCA COLA BOTTLING COMPANY UNI')
				, ('KIM LAPSLEY', '113669', 'COCA COLA BOTTLING-FLORIDA')
				, ('KIM LAPSLEY', '111246', 'COCA COLA BOTTLING-TULLAHOMA')
				, ('KIM LAPSLEY', '161411', 'COCA COLA LIBERTY')
				, ('KIM LAPSLEY', '113734', 'COCA COLA SOUTHWEST BEVERAGES')
				, ('MACI DAVEY', '103145', 'Conagra')
				, ('JASON PRICHARD', '104465', 'Conti Group')
				, ('KIM LAPSLEY', '102113', 'Covanta')
				, ('MACI DAVEY', '103192', 'Crown Cork and Seal')
				, ('JASON PRICHARD', '110390', 'CSX Transportation')
				, ('KIM LAPSLEY', '113741', 'CVR Energy')
				, ('MACI DAVEY', '102120', 'Dart Container')
				, ('JASON PRICHARD', '112038', 'DCP Operating Company')
				, ('KIM LAPSLEY', '113044', 'Dominion Energy')
				, ('MACI DAVEY', '110016', 'Domtar')
				, ('KIM LAPSLEY', '161445', 'Dow Chemical')
				, ('MACI DAVEY', '111016', 'Duke Energy ')
				, ('MACI DAVEY', '102140', 'Eaton')
				, ('KIM LAPSLEY', '100919', 'Emerson Electric Company')
				, ('JASON PRICHARD', '104320', 'Enbridge')
				, ('JASON PRICHARD', '102154', 'Exxon Mobil')
				, ('KIM LAPSLEY', '100845', 'Florida Power & Light')
				, ('MACI DAVEY', '111378', 'Flowers Foods')
				, ('JASON PRICHARD', '111166', 'Fresenius Kabi ')
				, ('KIM LAPSLEY', '161466', 'Frontier Spinning Mills')
				, ('JASON PRICHARD', '100953', 'Genon')
				, ('KIM LAPSLEY', '161471', 'Gildan Yarns')
				, ('MACI DAVEY', '103146', 'Graham Packaging')
				, ('KIM LAPSLEY', '102186', 'Graphic Packaging International')
				, ('MACI DAVEY', '100684', 'IMTT')
				, ('KIM LAPSLEY', '113005', 'International Flavors & Fragrances')
				, ('MACI DAVEY', '110543', 'International Paper')
				, ('KIM LAPSLEY', '102214', 'ITS Technologies & Logistics')
				, ('JASON PRICHARD', '102232', 'Jeld-Wen')
				, ('JASON PRICHARD', '110544', 'Kansas City Southern')
				, ('JASON PRICHARD', '111426', 'Kinder Morgan')
				, ('KIM LAPSLEY', '110525', 'Koch Industries')
				, ('JASON PRICHARD', '100952', 'Kraft Heinz')
				, ('JASON PRICHARD', '100888', 'LafargeHolcim')
				, ('MACI DAVEY', '110582', 'Lehigh Hanson')
				, ('MACI DAVEY', '111244', 'Lhoist')
				, ('JASON PRICHARD', '110619', 'Loews Corporation')
				, ('MACI DAVEY', '111740', 'Magellan Midstream')
				, ('MACI DAVEY', '100956', 'Mars')
				, ('MACI DAVEY', '100813', 'Martin Marietta')
				, ('JASON PRICHARD', '163206', 'Messer')
				, ('JASON PRICHARD', '100907', 'National Gypsum')
				, ('MACI DAVEY', '111159', 'Niagara Bottling')
				, ('KIM LAPSLEY', '112690', 'NiSource')
				, ('KIM LAPSLEY', '100968', 'NRG Energy')
				, ('MACI DAVEY', '110342', 'Oldcastle')
				, ('KIM LAPSLEY', '112122', 'One Gas')
				, ('KIM LAPSLEY', '110865', 'ONEOK')
				, ('JASON PRICHARD', '100313', 'Owens Corning World')
				, ('MACI DAVEY', '161071', 'Owens Illinois')
				, ('KIM LAPSLEY', '161596', 'Parkdale Mills')
				, ('MACI DAVEY', '110654', 'PepsiCo')
				, ('JASON PRICHARD', '161735', 'Perdue Farms')
				, ('JASON PRICHARD', '100656', 'PG&E')
				, ('MACI DAVEY', '111659', 'PSSI')
				, ('MACI DAVEY', '110630', 'Quad/Graphics')
				, ('MACI DAVEY', '100948', 'Quikrete')
				, ('MACI DAVEY', '102347', 'Reliance Steel & Aluminum')
				, ('MACI DAVEY', '110731', 'Rich Products')
				, ('JASON PRICHARD', '110803', 'Saint-Gobain')
				, ('MACI DAVEY', '102365', 'Saputo')
				, ('MACI DAVEY', '103202', 'Silgan Holdings')
				, ('JASON PRICHARD', '111442', 'Solvay')
				, ('JASON PRICHARD', '111225', 'Southwest Airlines')
				, ('JASON PRICHARD', '110522', 'Spirit Aerosystems')
				, ('KIM LAPSLEY', '110925', 'Stella-Jones ')
				, ('MACI DAVEY', '110758', 'Stericycle')
				, ('MACI DAVEY', '100417', 'Tessenderlo-Kerley')
				, ('KIM LAPSLEY', '110338', 'Transcanada Pipeline')
				, ('MACI DAVEY', '113056', 'Tree House Foods')
				, ('KIM LAPSLEY', '163196', 'Tri-State Generation & Transmission')
				, ('JASON PRICHARD', '111910', 'TTX')
				, ('JASON PRICHARD', '100500', 'Union Pacific')
				, ('JASON PRICHARD', '112984', 'Union Tank Car')
				, ('JASON PRICHARD', '102427', 'United Airlines')
				, ('KIM LAPSLEY', '100696', 'Vistra Energy')
				, ('MACI DAVEY', '112936', 'Vulcan')
				, ('MACI DAVEY', '163095', 'WEC Energy')
				, ('JASON PRICHARD', '104038', 'Westrock')
				, ('JASON PRICHARD', '100392', 'Weyerhaeuser')
				, ('KIM LAPSLEY', '102489', 'Williams')
				, ('MACI DAVEY', '102344', 'Waste Management')

--	SELECT * FROM #TBL_TEMP

	SELECT	T.CLIENT_ENGAGE						AS Client_Engage
			, CSC.employee_no					AS CSC_No
			, CSC.[User ID]						AS UserID
			, CSC.[First Name] + ' ' + CSC.[Last Name] AS CSC_LNF_Name
			, CSC.[Company E-Mail]				AS CSC_EMail
			, C.[Company No_]					AS Company_No
			, C.[Company Name]					AS Company_Name
			, WOH.[Customer No_]				AS Customer_No
			, WOH.[Customer Name]				AS Customer_Name
			, C.Address							AS Customer_Address
			, C.City							AS Customer_City
			, C.County							AS Customer_State
			, C.[Post Code]						AS Customer_ZipCode
			, C.regulatory_agency				AS Regulatory_Agency
			, WOH.No_							AS WO_No
			, STUFF((	SELECT CHAR(10) + CONVERT(VARCHAR, CONVERT(INT, [No_ Scheduled]))
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = WOH.No_
							AND Type IN ('PANEL', 'TEST', 'CHARGE')
							AND [No_ Scheduled] > 0
						ORDER BY [Line No_]
						FOR XML PATH('')),1,1,''
					)							AS WOL_No_Scheduled
			, STUFF((	SELECT CHAR(10) + LTRIM(RTRIM(Description))
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = WOH.No_
							AND Type IN ('PANEL', 'TEST', 'CHARGE')
							AND [No_ Scheduled] > 0
						ORDER BY [Line No_]
						FOR XML PATH('')),1,1,''
					)							AS WOL_Description
			, RM.name							AS Region_Name
			, S.WO_Status						AS WO_status
			, P_WOH.[Service Start Date]		AS Prev_Service_Start_Date
			, WOH.[Service Start Date]			AS Service_Start_Date
			, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)	AS WO_days
			, CUST.[Site Contact No_]			AS Site_Contact_No
			, CON.SiteCoord_Name				AS SiteCoord_Name
			, CON.SiteCoord_Address				AS SiteCoord_Address
			, CON.SiteCoord_CSZ					AS SiteCoord_CSZ
			, CON.SiteCoord_phone				AS SiteCoord_phone
			, CON.SiteCoord_email				AS SiteCoord_email
			, CASE WHEN WOH.Source = '' THEN 'EXAMINETICS' ELSE WOH.Source END AS WO_Source
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] P_WOH ON P_WOH.No_ = WOH.[Prior Work Order No_]
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN #TBL_TEMP T ON T.ORG_ID = C.[Company No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = WOH.region_no
		LEFT OUTER JOIN
			(
				SELECT	C1.No_					AS Contact_No 
						, CASE	WHEN S.Description <> '' 
							THEN S.Description + ' ' + C1.[Name] 
							ELSE C1.[Name] END	AS SiteCoord_Name
						, C1.Address			AS SiteCoord_Address
						, COALESCE(C1.[City], 0) + ', ' + COALESCE(C1.[County], 0) + ' ' + COALESCE([Post Code], 0) AS SiteCoord_CSZ 
						, C1.[Phone No_]		AS SiteCoord_phone
						, C1.[E-Mail]			AS SiteCoord_email
				FROM dbo.Examinetics$Contact C1
					LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C1.[Salutation Code]
			) CON ON CON.Contact_No = CUST.[Site Contact No_]
		LEFT OUTER JOIN
			(
				SELECT	U.employee_no
						, U.[User ID]
						, E.[Last Name]
						, E.[First Name]
						, E.[Company E-Mail]
				FROM dbo.[Examinetics$User Setup] U
					INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
			) CSC ON CSC.[User ID] = WOH.[Account Administrator]
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND DATEADD(DAY, CONVERT(INT, @PARM_DAYS), @PARM_START)
		--AND S.WO_Status IN (@PARM_WO_Status)
		--AND WOH.[Account Administrator] IN (@PARM_CSC)
		AND COALESCE(NULLIF(WOH.Source, 0), 'EXAMINETICS')  IN (@PARM_SOURCE)
		AND (WOH.[New Customer] = @PARM_NEW_CUSTOMER OR @PARM_NEW_CUSTOMER = 'ALL')
	ORDER BY T.CLIENT_ENGAGE
			, WOH.[Service Start Date] 
			, CSC.[First Name] + ' ' + CSC.[Last Name]
END
*/
/*
--=======================================================================================================================================
-- Subscriptions
--=======================================================================================================================================
DECLARE	@PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_DAYS		INT
DECLARE @PARM_FACILITYID	VARCHAR(12)


SET @PARM_PERIOD	= 'Period 1 2019'
SET @PARM_DAYS		= 60
SET @PARM_CSC		= 'ALYSIA.MOORE'
SET @PARM_FACILITYID = '150103'

DECLARE	@PARM_DATE	DATETIME
SET @PARM_DATE		= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

SELECT	DISTINCT CSC.[First Name] + ' ' + CSC.[Last Name] AS CSC_LNF_Name
		, CSC.[User ID]					AS CSC_ID
		, CSC.[Company E-Mail]			AS CSC_EMail
		, CSC.[Phone No_]				AS CSC_Phone_No
		, C.[Company No_]				AS Company_No
		, C.[Company Name]				AS Company_Name
		, C.No_							AS Customer_No
		, C.Name						AS Customer_Name
		, C.City						AS Customer_City
		, C.County						AS Customer_State
		, C.[Post Code]					AS Customer_ZipCode
		, WOH.No_						AS WO_No
		, S.WO_Status					AS WO_status
		, WOH.[Service Start Date]		AS Service_Start_Date
		, DATENAME(MONTH, WOH.[Service Start Date]) + ' ' + CONVERT(VARCHAR(4), YEAR( WOH.[Service Start Date])) AS MONTH_YR
		, P_WOH.No_						AS Prev_WO
		, P_WOH.[Service Start Date]	AS Prev_Service_Start_Date
		, CON.SiteCoord_Name			AS SiteCoord_Name
		, CON.SiteCoord_email			AS SiteCoord_email
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Contact] C 
			INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = C.No_
		ON C.No_ = WOH.[Customer No_]
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] P_WOH ON P_WOH.No_ = WOH.[Prior Work Order No_]
	LEFT OUTER JOIN
		(
			SELECT	C1.No_					AS Contact_No 
					, CASE	WHEN S.Description <> '' 
							THEN S.Description + ' ' + C1.[Name] 
							ELSE C1.[Name] END	AS SiteCoord_Name
					, C1.[E-Mail]			AS SiteCoord_email
			FROM dbo.Examinetics$Contact C1
				LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C1.[Salutation Code]
		) CON ON CON.Contact_No = CUST.[Site Contact No_]
	INNER JOIN
		(
			SELECT	U.[User ID]
					, E.No_
					, E.[Last Name]
					, E.[First Name]
					, E.[Company E-Mail]
					, E.[Phone No_]
			FROM dbo.[Examinetics$User Setup] U
				INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
			WHERE U.role_primary IN ('ACCT_ADMIN')
				AND E.Blocked = 0
		) CSC ON CSC.[User ID] = WOH.[Account Administrator]
WHERE WOH.[Service Start Date] BETWEEN @PARM_DATE AND DATEADD(DAY, CONVERT(INT, @PARM_DAYS), @PARM_DATE)
	AND S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED')
	AND WOH.service_type = 'AUDIO'
	--and woh.[Account Administrator] in (@PARM_CSC)
	AND WOH.[Customer No_] IN (@PARM_FACILITYID)
	AND CON.SiteCoord_email <> ''
	AND (YEAR(P_WOH.[Service Start Date]) >= YEAR(@PARM_DATE) OR P_WOH.[Service Start Date] IS NULL)
ORDER BY CSC.[First Name] + ' ' + CSC.[Last Name]
		, CON.SiteCoord_Name


--=======================================================================================================================================
-- Test Subscription
--=======================================================================================================================================
DECLARE	@PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_DAYS		INT
DECLARE @PARM_FACILITYID	VARCHAR(12)

SET @PARM_PERIOD	= 'Period 1 2019'
SET @PARM_DAYS		= 60
SET @PARM_CSC		= 'ALYSIA.MOORE'

DECLARE	@PARM_DATE	DATETIME
SET @PARM_DATE		= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

SELECT DISTINCT CSC.[User ID]			AS CSC_ID
		, CSC.[Company E-Mail]			AS CSC_EMail
		, WOH.[Customer No_]			AS Customer_No
		, WOH.[Customer Name]			AS Customer_Name
		, CON.SiteCoord_Name			AS SiteCoord_Name
		, CON.SiteCoord_email			AS SiteCoord_email
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Contact] C 
			INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = C.No_
		ON C.No_ = WOH.[Customer No_]
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] P_WOH ON P_WOH.No_ = WOH.[Prior Work Order No_]
	LEFT OUTER JOIN
		(
			SELECT	C1.No_					AS Contact_No 
					, CASE	WHEN S.Description <> '' 
							THEN S.Description + ' ' + C1.[Name] 
							ELSE C1.[Name] END	AS SiteCoord_Name
					, C1.[E-Mail]			AS SiteCoord_email
			FROM dbo.Examinetics$Contact C1
				LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C1.[Salutation Code]
		) CON ON CON.Contact_No = CUST.[Site Contact No_]
	INNER JOIN
		(
			SELECT	U.[User ID]
					, E.No_
					, E.[Last Name]
					, E.[First Name]
					, E.[Company E-Mail]
					, E.[Phone No_]
			FROM dbo.[Examinetics$User Setup] U
				INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
			WHERE U.role_primary IN ('ACCT_ADMIN')
				AND E.Blocked = 0
		) CSC ON CSC.[User ID] = WOH.[Account Administrator]
WHERE WOH.[Service Start Date] BETWEEN @PARM_DATE AND DATEADD(DAY, CONVERT(INT, @PARM_DAYS), @PARM_DATE)
	AND S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED')
	AND WOH.service_type = 'AUDIO'
	AND CON.SiteCoord_email <> ''
	--AND WOH.[Account Administrator] in ('ALYSIA.MOORE')
	AND (YEAR(P_WOH.[Service Start Date]) >= YEAR(@PARM_DATE) OR P_WOH.[Service Start Date] IS NULL)
ORDER BY CSC.[User ID]
		, WOH.[Customer Name]

*/