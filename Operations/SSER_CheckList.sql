DECLARE @PARM_ChangeLogEntry DATETIME
SET @PARM_ChangeLogEntry = '9/1/2026'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Customer_Address		VARCHAR(250)
	, Customer_City			VARCHAR(30)
	, Customer_State		VARCHAR(10)
	, Customer_Postal_Code	VARCHAR(20)
	, Dates			VARCHAR(20)
	, CSC			VARCHAR(65)
	, WO_No			VARCHAR(20)
	, WeekOf			DATETIME
	, Service_Start_Date		DATETIME
	, Service_End_Date		DATETIME
	, Tech_ID			VARCHAR(20)
	, Tech_Name		VARCHAR(30)
	, Tech_Email		VARCHAR(80)
	, Unit_No			VARCHAR(20)
	, Short_Unit_No		VARCHAR(30)
	, WOComment		VARCHAR(200)
	, WOCommentCreator	VARCHAR(65)
	, WOCommentDate		VARCHAR(10)
	, AssignedEquipment	VARCHAR(250)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
		WHERE O.xtype IN ('U')  
			AND O.id = object_id(N'tempdb..#TBL_PTECH'))
DROP TABLE #TBL_PTECH;

CREATE TABLE #TBL_PTECH
(
	Tech_ID			VARCHAR(20)
	, WeekOf		DATETIME
	, PREV_Unit_No	VARCHAR(50)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
		WHERE O.xtype IN ('U')  
			AND O.id = object_id(N'tempdb..#TBL_PUNIT'))
DROP TABLE #TBL_PUNIT;

CREATE TABLE #TBL_PUNIT
(
	Unit_No		VARCHAR(20)
	, WeekOf	DATETIME
	, PREV_Tech	VARCHAR(800)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_RPR'))
DROP TABLE #TBL_RPR;

CREATE TABLE #TBL_RPR
(
	 WO_No							VARCHAR(20)
	, RPR_Service_Start_Date		DATETIME
	, RPR_TechList					VARCHAR(8000)
	, RPR_UnitList					VARCHAR(8000)
	, RPR_WOComment					VARCHAR(8000)
	, RPR_WOCommentCreator			VARCHAR(8000)
	, RPR_WOCommentDate				VARCHAR(8000)
	, T_Service_Start_Date			DATETIME
	, T_Service_End_Date			DATETIME
	, T_Tech_Name					VARCHAR(8000)
	, T_Unit_No						VARCHAR(8000)
	, T_WOComment					VARCHAR(8000)
	, T_WOCommentCreator			VARCHAR(8000)
	, T_WOCommentDate				VARCHAR(8000)
	, Service_Start_Date_Changed	VARCHAR(100)
	, Techs_Added					VARCHAR(100)
	, Techs_Changed					VARCHAR(100)
	, Unit_Added					VARCHAR(100)
	, Unit_Changed					VARCHAR(100)
	, WOComment_Added				VARCHAR(100)
	, WOComment_Changed				VARCHAR(100)
	, WOCommentCreator_Added		VARCHAR(100)
	, WOCommentCreator_Changed		VARCHAR(100)
	, WOCommentDate_Added			VARCHAR(100)
	, WOCommentDate_Changed			VARCHAR(100)
)

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]				AS Company_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer No_]		AS Customer_No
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
			, OHS.Tech_ID
			, OHS.Tech_Name
			, OHS.Tech_Email
			, UNIT.Unit_No
			, UNIT.Short_Unit_No
			, WOC.comment AS WOComment
			, REPLACE(WOC.Creator, 'TPA\', '') AS WOCommentCreator
			, CONVERT(VARCHAR(10), WOC.Date, 101) AS WOCommentDate
			, A.[Category] + ' ' + A.[Manufacturer] + ' ' + A.[Model] + ' (' + A.[Serial] + ')' AS AssignedEquipment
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
		LEFT OUTER JOIN [FECF_AssetTracking].[dbo].[AssignmentEvent] A ON CONVERT(VARCHAR(50), A.[AssigneeID]) = UNIT.Short_Unit_No
																AND A.[AssigneeCategory] = 'UNIT'
																AND LEFT(A.EquipID, 3) IN ('PCT', 'SSI', 'SSY', 'VIS') 
																AND A.Inactive = 0
																AND A.isLatest = 1

	WHERE S.Service_Start_Date > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY', 'COTTON DUST')
		AND WOH.Booked = 1
		AND WOH.Lost = 0
		AND WOH.Cancelled = 0
		AND (WOH.sser = 1 OR (SELECT DISTINCT 1 FROM dbo.[Examinetics$Work Order Comment] WHERE [Document No_] = WOH.No_ AND inactive = 0 AND code IN ('SSER')) = 1)
	
	UNION ALL
	SELECT	C.[Company No_]				AS Company_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer No_]		AS Customer_No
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
			, OHS.Tech_ID
			, OHS.Tech_Name
			, OHS.Tech_Email
			, UNIT.Unit_No
			, UNIT.Short_Unit_No
			, WOC.comment AS WOComment
			, REPLACE(WOC.Creator, 'TPA\', '') AS WOCommentCreator
			, CONVERT(VARCHAR(10), WOC.Date, 101) AS WOCommentDate
			, A.[Category] + ' ' + A.[Manufacturer] + ' ' + A.[Model] + ' (' + A.[Serial] + ')' AS AssignedEquipment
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
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Comment Line] WOC ON WOC.[No_] = c.[Company No_]
																AND WOC.inactive = 0 
																AND WOC.[Role] IN ('SSER')
		LEFT OUTER JOIN [FECF_AssetTracking].[dbo].[AssignmentEvent] A ON CONVERT(VARCHAR(50), A.[AssigneeID]) = UNIT.Short_Unit_No
																AND A.[AssigneeCategory] = 'UNIT'
																AND LEFT(A.EquipID, 3) IN ('PCT', 'SSI', 'SSY', 'VIS') 
																AND A.Inactive = 0
																AND A.isLatest = 1

	WHERE S.Service_Start_Date > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY', 'COTTON DUST')
		AND WOH.Booked = 1
		AND WOH.Lost = 0
		AND WOH.Cancelled = 0
			
UPDATE T
SET T.Unit_No = OHS.Unit_No
	, T.Short_Unit_No = OHS.Short_Unit_No
FROM #TBL_TEMP T
	INNER JOIN 
		(
			SELECT	DISTINCT RSE.[Work Order No_] AS WO_No
					, RSE.No_			AS Tech_ID
					, RSE.Description	AS Tech_Name
					, DATEADD(DAY, - DATEPART(WEEKDAY, COALESCE(NULLIF(RSE.Date, '17530101'), '19000101')) + 1, COALESCE(NULLIF(RSE.Date, '17530101'), '19000101')) AS WeekOf
					, UNIT.Unit_No
					, UNIT.Short_Unit_No
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				LEFT OUTER JOIN 
					(
						SELECT	DISTINCT [Work Order No_] AS WO_No
								, No_			AS Unit_No
								, Description	AS Short_Unit_No
						FROM dbo.[Examinetics$Resource Schedule Entry] O
						WHERE O.Type = 2
							AND O.No_ <> ''
					) UNIT ON UNIT.WO_No = RSE.[Work Order No_]
			WHERE Type = 1
				AND No_ <> ''
				AND Description NOT LIKE '%TECH%'
				AND Description NOT LIKE '%XRAY%'
				AND [Work Order No_] <> 'NON-WO TIME'
		) OHS ON OHS.WeekOf = T.WeekOf
			AND OHS.Tech_ID = T.Tech_ID COLLATE Latin1_General_100_CI_AS
WHERE T.Unit_No IS NULL
	AND OHS.Unit_No IS NOT NULL

INSERT INTO #TBL_PUNIT
	SELECT	X.Unit_No
			, X.WeekOf
			, X.PREV_Tech
	FROM
	(
		SELECT	RSE.No_ AS Unit_No
				, T.WeekOf
				--, U.No_ AS PREV_Tech_ID
				, ROW_NUMBER() OVER (PARTITION BY RSE.No_, DATEADD(DAY, - DATEPART(WEEKDAY, RSE.[Date]) + 1, RSE.[Date]) ORDER BY RSE.[Date] DESC) AS ROW_NO
				, RSE.[Work Order No_]
				, STUFF((SELECT	DISTINCT CHAR(10) + Description
						FROM dbo.[Examinetics$Resource Schedule Entry]
						WHERE [Work Order No_] = RSE.[Work Order No_]
							AND [Date] = RSE.[Date]
							AND Type = 1
							AND Purpose = 'SHIFT'
							AND No_ <> ''
							AND Description NOT LIKE '%TECH%'
							AND Description NOT LIKE '%XRAY%'
						FOR XML PATH('')),1,1,'') AS PREV_Tech
		FROM dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN 
				(
					SELECT	DISTINCT Unit_No
							, WeekOf
							, DATEADD(WEEK, -1, WeekOf) AS PREV_WeekOf
					FROM #TBL_TEMP 
				) T ON T.Unit_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
					AND PREV_WeekOf = DATEADD(DAY, - DATEPART(WEEKDAY, COALESCE(NULLIF(RSE.[Date], '17530101'), '19000101')) + 1, COALESCE(NULLIF(RSE.[Date], '17530101'), '19000101')) 
			INNER JOIN dbo.[Examinetics$Resource Schedule Entry] U ON U.[Work Order No_] = RSE.[Work Order No_]
																AND U.Date = RSE.Date
																AND U.Type = 1
																AND U.Purpose = 'SHIFT'
																AND U.No_ <> ''
																AND U.Description NOT LIKE '%TECH%'
																AND U.Description NOT LIKE '%XRAY%'
		WHERE RSE.Type = 2
			AND RSE.Purpose = 'SHIFT'
	) X
	WHERE ROW_NO = 1

--SELECT * FROM #TBL_TEMP  WHERE Company_No = '102293'

INSERT INTO #TBL_RPR
	SELECT	R_WO_No
			, R_Service_Start_Date
			, R_TechList
			, R_UnitList
			, R_WOComment
			, R_WOCommentCreator
			, R_WOCommentDate
			, T_Service_Start_Date
			, T_Service_End_Date
			, T_Tech_Name
			, T_Unit_No
			, T_WOComment
			, T_WOCommentCreator
			, T_WOCommentDate
			, CASE WHEN R_Service_Start_Date <> T_Service_Start_Date							THEN 'Service_Start_Date Changed'	END AS Service_Start_Date_Changed
			, CASE WHEN R_TechList IS NULL AND T_Tech_Name IS NOT NULL							THEN 'Tech(s) Added'				END AS Techs_Added
			, CASE WHEN R_TechList NOT LIKE '%' + T_Tech_Name + '%'								THEN 'Tech(s) Changed'				END AS Techs_Changed
			, CASE WHEN R_UnitList IS NULL AND T_Unit_No IS NOT NULL							THEN 'Unit(s) Added'				END AS Unit_Added
			, CASE WHEN R_UnitList NOT LIKE '%' + T_Unit_No + '%'								THEN 'Unit Changed' 				END AS Unit_Changed
			, CASE WHEN REPLACE(R_WOComment, '&amp;', '&') IS NULL AND T_WOComment IS NOT NULL	THEN 'WOComment Added'				END AS WOComment_Added
			, CASE WHEN REPLACE(R_WOComment, '&amp;', '&') NOT LIKE '%' + T_WOComment + '%'		THEN 'WOComment Changed' 			END AS WOComment_Changed
			, CASE WHEN R_WOCommentCreator IS NULL AND T_WOCommentCreator IS NOT NULL			THEN 'WOCommentCreator Added'		END AS WOCommentCreator_Added
			, CASE WHEN R_WOCommentCreator NOT LIKE '%' + T_WOCommentCreator + '%'				THEN 'WOCommentCreator Changed' 	END AS WOCommentCreator_Changed
			, CASE WHEN R_WOCommentDate IS NULL AND T_WOCommentDate IS NOT NULL					THEN 'WOCommentDate Added'			END AS WOCommentDate_Added
			, CASE WHEN R_WOCommentDate NOT LIKE '%' + T_WOCommentDate + '%'					THEN 'WOCommentDate Changed' 		END AS WOCommentDate_Changed
FROM
	(
		SELECT DISTINCT  RPR.WO_no		AS R_WO_No
				, RPR.service_start		AS R_Service_Start_Date
				, RPR.TechList			AS R_TechList	
				, RPR.UnitList			AS R_UnitList	
				, RPR.WOComment			AS R_WOComment	
				, RPR.WOCommentCreator	AS R_WOCommentCreator
				, RPR.WOCommentDate		AS R_WOCommentDate
				, T.Service_Start_Date	AS T_Service_Start_Date
				, T.Service_End_Date	AS T_Service_End_Date
				--, T.Tech_Name	
				, STUFF((SELECT DISTINCT '|' + Tech_Name
					FROM #TBL_TEMP
					WHERE WO_No = T.WO_No
					FOR XML PATH('')),1,1,'') AS T_Tech_Name
				, T.Unit_No				AS T_Unit_No
				, T.WOComment			AS T_WOComment
				, T.WOCommentCreator	AS T_WOCommentCreator
				, T.WOCommentDate		AS T_WOCommentDate
		FROM MIS_Reports.[dbo].[RPR_WO_DailyLog] RPR
			INNER JOIN #TBL_TEMP T ON T.WO_No = RPR.WO_no
		WHERE CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) + CONVERT(DATETIME, CONVERT(VARCHAR(5), CONVERT(TIME, LOG_ENTRY))) = @PARM_ChangeLogEntry
	) X
--select * from #TBL_RPR where WO_No = '714993'

SELECT	DISTINCT T.Company_Name			
		, T.Customer_Name			
		, T.Customer_Address		
		, T.Customer_City			
		, T.Customer_State		
		, T.Customer_Postal_Code	
		, T.Dates					
		, T.CSC					
		, T.WO_No					
		, T.WeekOf				
		, T.Service_Start_Date
		, T.Service_End_Date

		, STUFF((SELECT DISTINCT CHAR(10) + Tech_Name
				FROM #TBL_TEMP
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,'') AS Tech_Name
		, STUFF((SELECT DISTINCT CHAR(10) + Tech_Email
				FROM #TBL_TEMP
				WHERE WO_No = T.WO_No
					AND Tech_Email <> ''
				FOR XML PATH('')),1,1,'') AS Tech_Email
		, STUFF((SELECT DISTINCT CHAR(10) + Unit_No
				FROM #TBL_TEMP
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,'') AS Unit_No
		, T.Unit_No AS Unit_No_Sort
		, STUFF((SELECT DISTINCT CHAR(10) + WOCommentCreator + ' (' + CONVERT(VARCHAR(10), WOCommentDate, 101) + ') - ' + WOComment
				FROM #TBL_TEMP
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,'') AS WOComment
		--, STUFF((SELECT DISTINCT CHAR(10) + WOCommentCreator
		--		FROM #TBL_TEMP
		--		WHERE WO_No = T.WO_No
		--		FOR XML PATH('')),1,1,'') AS WOCommentCreator
		--, STUFF((SELECT DISTINCT CHAR(10) + WOCommentDate
		--		FROM #TBL_TEMP
		--		WHERE WO_No = t.WO_No
		--		FOR XML PATH('')),1,1,'') AS WOCommentDate

		, PU.PREV_Tech
		, STUFF((SELECT DISTINCT CHAR(10) + AssignedEquipment
				FROM #TBL_TEMP
				WHERE WO_No = t.WO_No
				FOR XML PATH('')),1,1,'') AS AssignedEquipment
		, CASE WHEN Service_Start_Date_Changed IS NOT NULL		THEN Service_Start_Date_Changed + CHAR(10) ELSE '' END
			+ CASE WHEN Techs_Added  IS NOT NULL				THEN Techs_Added + CHAR(10) ELSE '' END
			 + CASE WHEN Techs_Changed IS NOT NULL				THEN Techs_Changed + CHAR(10) ELSE '' END
			 + CASE WHEN Unit_Added IS NOT NULL					THEN Unit_Added + CHAR(10) ELSE '' END
			 + CASE WHEN Unit_Changed IS NOT NULL				THEN Unit_Changed + CHAR(10) ELSE '' END
			 + CASE WHEN WOComment_Added IS NOT NULL			THEN WOComment_Added + CHAR(10) ELSE '' END
			 + CASE WHEN WOComment_Changed IS NOT NULL			THEN WOComment_Changed + CHAR(10) ELSE '' END
			 + CASE WHEN WOCommentCreator_Added	 IS NOT NULL	THEN WOCommentCreator_Added + CHAR(10) ELSE '' END
			 + CASE WHEN WOCommentCreator_Changed IS NOT NULL	THEN WOCommentCreator_Changed + CHAR(10) ELSE '' END
			 + CASE WHEN WOCommentDate_Added IS NOT NULL		THEN WOCommentDate_Added + CHAR(10) ELSE '' END
			 + CASE WHEN WOCommentDate_Changed IS NOT NULL		THEN WOCommentDate_Changed + CHAR(10) ELSE '' END AS ChangeLog

FROM #TBL_TEMP T
	INNER JOIN #TBL_RPR RPR ON RPR.WO_No = T.WO_No
	LEFT OUTER JOIN #TBL_PUNIT PU ON PU.Unit_No = T.Unit_No
						AND PU.WeekOf = T.WeekOf
--where t.WO_No = '714993'
ORDER BY T.Service_Start_Date, T.Unit_No