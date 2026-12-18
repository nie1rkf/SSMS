
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_Name			VARCHAR(50)
	, Customer_Name			VARCHAR(50)
	, Customer_Address		VARCHAR(250)
	, Customer_City			VARCHAR(30)
	, Customer_State		VARCHAR(10)
	, Customer_Postal_Code	VARCHAR(20)
	, Dates					VARCHAR(20)
	, CSC					VARCHAR(65)
	, WO_No					VARCHAR(20)
	, WeekOf				DATETIME
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Date_Booked			DATETIME
	, Tech_Name				VARCHAR(30)
	, Unit_No				VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_RPR'))
DROP TABLE #TBL_RPR;

CREATE TABLE #TBL_RPR
(
	 WO_No					VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Tech_Name				VARCHAR(8000)
	, Unit_No				VARCHAR(8000)
)

INSERT INTO #TBL_TEMP
	SELECT C.[Company Name]				AS Company_Name
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Service Address] + ' ' + WOH.[Service Address 2] 	AS Customer_Address
			, WOH.[Service City]		AS Customer_City
			, WOH.[Service State]		AS Customer_State
			, WOH.[Service Post Code]	AS Customer_Postal_Code
			, CASE	WHEN S.Service_Start_Date = S.Service_End_Date 
					THEN CONVERT(VARCHAR(2), MONTH(S.Service_Start_Date)) + '/'
						+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(S.Service_Start_Date)), 2)
					ELSE CONVERT(VARCHAR(2), MONTH(S.Service_Start_Date)) + '/'
							+ RIGHT('0' + CONVERT(VARCHAR(2), DAY( S.Service_Start_Date)), 2) + '-'
							+ CONVERT(VARCHAR(2), MONTH(S.Service_End_Date)) + '/'
							+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(S.Service_End_Date)), 2) END AS Dates
			, WOH.[Account Administrator] AS CSC
			, WOH.No_ AS WO_No
			, DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, S.Service_Start_Date) AS WeekOf
			, WOH.[Service Start Date] AS Service_Start_Date
			, WOH.[Service End Date] AS Service_End_Date
			, WOH.date_booked AS Date_Booked
			, OHS.Tech_Name
			, UNIT.Unit_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_ 
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN 
			(
				SELECT	DISTINCT RSE.[Work Order No_] AS WO_No
						, RSE.No_			AS Tech_ID
						, RSE.Description	AS Tech_Name
						, E.[Company E-Mail] AS Tech_Email
				FROM dbo.[Examinetics$Resource Schedule Entry] RSE
					LEFT OUTER JOIN dbo.[Examinetics$Employee] E ON E.no_ = RSE.No_
				WHERE RSE.Type = 1
					AND RSE.No_ <> ''
					--AND RSE.Description NOT LIKE '%TECH%'
					--AND RSE.Description NOT LIKE '%XRAY%'
			) OHS ON OHS.WO_No = WOH.No_
		LEFT OUTER JOIN 
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
						, No_			AS Unit_No
						, Description	AS Short_Unit_No
				FROM dbo.[Examinetics$Resource Schedule Entry] O
				WHERE O.Type = 2
					AND O.No_ <> ''
					AND O.Description <> 'Cotton Dust'
			) UNIT ON UNIT.WO_No = WOH.No_
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = WOH.No_
																AND WOC.inactive = 0 
																AND WOC.code IN ('IT','IT_TECH', 'SSER')
	WHERE S.Service_Start_Date > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY')
		AND WOH.Booked = 1
		AND WOH.Lost = 0
		AND WOH.Cancelled = 0

--SELECT * FROM #TBL_TEMP WHERE WO_No = '741576'

INSERT INTO #TBL_RPR
	SELECT DISTINCT RPR.WO_no		AS WO_No
			, RPR.service_start		AS Service_Start_Date
			, RPR.TechList			AS Tech_Name
			, RPR.UnitList			AS Unit_No
	FROM MIS_Reports.[dbo].[RPR_WO_DailyLog] RPR
		INNER JOIN #TBL_TEMP T ON T.WO_No = RPR.WO_no
	WHERE CONVERT(DATETIME, CONVERT(DATE, RPR.LOG_ENTRY)) + CONVERT(DATETIME, CONVERT(VARCHAR(5), CONVERT(TIME, RPR.LOG_ENTRY))) BETWEEN  T.Date_Booked	AND T.Service_Start_Date

--SELECT * FROM #TBL_RPR WHERE WO_No = '741576'


SELECT	R.Company_Name			
		, R.Customer_Name			
		, R.Customer_Address		
		, R.Customer_City			
		, R.Customer_State		
		, R.Customer_Postal_Code	
		, R.Dates					
		, R.CSC					
		, R.WO_No					
		, R.WeekOf				
		, R.Service_Start_Date
		, R.Service_End_Date
		, R.Date_Booked
		, CASE WHEN Service_Start_Date_Changed IS NOT NULL		THEN Service_Start_Date_Changed + CHAR(10) ELSE '' END
			+ CASE WHEN Techs_Added  IS NOT NULL				THEN Techs_Added + CHAR(10) ELSE '' END
			 + CASE WHEN Techs_Changed IS NOT NULL				THEN Techs_Changed + CHAR(10) ELSE '' END
			 + CASE WHEN Unit_Added IS NOT NULL					THEN Unit_Added + CHAR(10) ELSE '' END
			 + CASE WHEN Unit_Changed IS NOT NULL				THEN Unit_Changed + CHAR(10) ELSE '' END AS ChangeLog
FROM
(
	SELECT	X.Company_Name			
			, X.Customer_Name			
			, X.Customer_Address		
			, X.Customer_City			
			, X.Customer_State		
			, X.Customer_Postal_Code	
			, X.Dates					
			, X.CSC					
			, X.WO_No					
			, X.WeekOf				
			, X.T_Service_Start_Date AS Service_Start_Date
			, X.Service_End_Date
			, X.Date_Booked
			, CASE WHEN T_Service_Start_Date <> RPR_Service_Start_Date 				THEN 'Service_Start_Date Changed'	END AS Service_Start_Date_Changed
			, CASE WHEN Current_Tech_Name IS NOT NULL AND Previous_TechList IS NULL	THEN 'Tech(s) Added'				END AS Techs_Added
			, CASE WHEN Previous_TechList NOT LIKE '%' + Current_Tech_Name + '%' 
						OR '%' + Previous_TechList + '%' NOT LIKE Current_Tech_Name	THEN 'Tech(s) Changed'				END AS Techs_Changed
			, CASE WHEN Current_Unit_No IS NOT NULL AND Previous_UnitList IS NULL	THEN 'Unit(s) Added'				END AS Unit_Added
			, CASE WHEN Previous_UnitList NOT LIKE '%' + Current_Unit_No + '%'			
						OR '%' + Previous_UnitList + '%' NOT LIKE Current_Unit_No	THEN 'Unit Changed' 				END AS Unit_Changed
FROM
	(
		SELECT DISTINCT T.Company_Name			
				, T.Customer_Name			
				, T.Customer_Address		
				, T.Customer_City			
				, T.Customer_State		
				, T.Customer_Postal_Code	
				, T.Dates					
				, T.CSC					
				, T.WO_No					
				, T.WeekOf				
				, T.Service_Start_Date AS T_Service_Start_Date
				, T.Service_End_Date
				, T.Date_Booked
				, RPR.Service_Start_Date AS RPR_Service_Start_Date

				, STUFF((SELECT DISTINCT '|' + Tech_Name
					FROM #TBL_RPR
					WHERE WO_No = T.WO_No
					FOR XML PATH('')),1,1,'') AS Previous_TechList

				, STUFF((SELECT DISTINCT '|' + Unit_No
					FROM #TBL_RPR
					WHERE WO_No = T.WO_No
					FOR XML PATH('')),1,1,'') AS  Previous_UnitList

				, STUFF((SELECT DISTINCT '|' + Tech_Name
					FROM #TBL_TEMP
					WHERE WO_No = T.WO_No
					FOR XML PATH('')),1,1,'') AS Current_Tech_Name

				, STUFF((SELECT DISTINCT '|' + Unit_No
					FROM #TBL_TEMP
					WHERE WO_No = T.WO_No
					FOR XML PATH('')),1,1,'') AS Current_Unit_No
		FROM #TBL_RPR RPR 
			INNER JOIN #TBL_TEMP T ON T.WO_No = RPR.WO_no
		--where RPR.WO_No = '741576'
	) X
) R
