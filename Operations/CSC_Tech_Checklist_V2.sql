
DECLARE @PARM_WeekOf DATETIME
DECLARE @PARM_SSER	INT

SET @PARM_WeekOf = '9/20/2026'
SET @PARM_SSER = 0

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = @PARM_WeekOf
SET @PARM_STOP	= DATEADD(DAY, 6, @PARM_WeekOf)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Service_Category	VARCHAR(50)
	, Service_Category_Sort	INT
	, Tech_ID				VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Tech_Name			VARCHAR(50)
	, Service_Start_Date	DATETIME
	, Service_Dates		VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, WO_No				VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, NUT_program		INT
	, Unit				VARCHAR(100)
	, DataBaseLink		VARCHAR(100)
	, WO_Link			VARCHAR(100)
	, Hide_DatabaseLink	INT
	, Comp_No			VARCHAR(20)
	, Company_Name		VARCHAR(50)
	, Customer_Name		VARCHAR(50)
	, Customer_Address	VARCHAR(50)
	, Customer_Address2	VARCHAR(50)
	, Customer_City		VARCHAR(30)
	, Customer_State	VARCHAR(10)
	, Customer_Zip		VARCHAR(20)
	, CSC				VARCHAR(65)
	, [CSC E-Mail]		VARCHAR(256)
	, Set_Code			VARCHAR(30)
	, Cust_No			VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WOL'))
DROP TABLE #TBL_WOL;

CREATE TABLE #TBL_WOL
(
	WO_No	VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Audio	VARCHAR(800)
	, SS	VARCHAR(800)
	, SafetyLines VARCHAR(800)
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT CASE WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 'On Site Medical Surveillance'
						ELSE 'OHS Services' END AS Service_Category
			, CASE WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 1
						ELSE 2 END AS Service_Category_Sort
			, RSE.No_ AS Tech_ID
			, RSE.Description AS Tech_Name
			, WOH.[Service Start Date] AS Service_Start_Date
			, CASE	WHEN WOH.[Service Start Date] = WOH.[Service End Date]
					THEN CONVERT(VARCHAR(2), MONTH(WOH.[Service Start Date])) + '/'
						+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(WOH.[Service Start Date])), 2)
					ELSE CONVERT(VARCHAR(2), MONTH(WOH.[Service Start Date])) + '/'
							+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(WOH.[Service Start Date])), 2) + '-'
							+ CONVERT(VARCHAR(2), MONTH( WOH.[Service End Date])) + '/'
							+ RIGHT('0' + CONVERT(VARCHAR(2), DAY( WOH.[Service End Date])), 2) END AS Service_Dates
			, WOH.service_type AS Service_Type
			, WOH.No_ AS WO_No
			, WOH.NUT_program
			, STUFF((SELECT DISTINCT CHAR(10) + No_ 
					FROM dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = WOH.No_
						AND Type = 2
						AND No_ <> ''
					FOR XML PATH('')),1,1,'') AS Unit
			, CO.CDT_ICode + '00'
				+ CASE	WHEN WOH.No_ IN ('640031', '609838', '324647', '778028')
						THEN RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(DAY, - DATEPART(WEEKDAY, @PARM_WeekOf) + 1, CONVERT(DATE, @PARM_WeekOf)))), 2)
								+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(DATEADD(DAY, - DATEPART(WEEKDAY, @PARM_WeekOf) + 1, CONVERT(DATE, @PARM_WeekOf)))), 2)
						ELSE RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(DAY, - DATEPART(WEEKDAY, WOH.[Service Start Date]) + 1, CONVERT(DATE, WOH.[Service Start Date])))), 2)
								+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(DATEADD(DAY, - DATEPART(WEEKDAY, WOH.[Service Start Date]) + 1, CONVERT(DATE, WOH.[Service Start Date])))), 2) END AS DataBaseLink
			, C.set_code + '_' + WOH.No_ + '_' 
				+ CASE	WHEN WOH.No_ IN ('640031', '609838', '324647', '778028')
						THEN RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(DAY, - DATEPART(WEEKDAY, @PARM_WeekOf) + 1, CONVERT(DATE, @PARM_WeekOf)))), 2)
								+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(DATEADD(DAY, - DATEPART(WEEKDAY, @PARM_WeekOf) + 1, CONVERT(DATE, @PARM_WeekOf)))), 2)
								+ RIGHT(CONVERT(VARCHAR(5), YEAR(DATEADD(DAY, - DATEPART(WEEKDAY, @PARM_WeekOf) + 1, @PARM_WeekOf))), 2)
						ELSE RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(DAY, - DATEPART(WEEKDAY, WOH.[Service Start Date]) + 1, WOH.[Service Start Date]))), 2)
								+ RIGHT('0' + CONVERT(VARCHAR(5), DAY(DATEADD(DAY, - DATEPART(WEEKDAY, WOH.[Service Start Date]) + 1, WOH.[Service Start Date]))), 2)
								+ RIGHT(CONVERT(VARCHAR(5), YEAR(DATEADD(DAY, - DATEPART(WEEKDAY, WOH.[Service Start Date]) + 1, WOH.[Service Start Date]))), 2) END AS WO_Link
			, CASE WHEN DATEDIFF(DAY, GETDATE(), @PARM_WeekOf) > 3 THEN 1 ELSE 0 END AS Hide_DatabaseLink

			, C.[Company No_]			AS Comp_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Service Address]		AS Customer_Address
			, WOH.[Service Address 2]	AS Customer_Address2
			, WOH.[Service City]		AS Customer_City
			, WOH.[Service State]		AS Customer_State
			, WOH.[Service Post Code]	AS Customer_Zip
			, WOH.[Account Administrator] AS CSC
			, UA.mail					AS [CSC E-Mail]
			, C.set_code				AS Set_Code
			, WOH.[Customer No_]		AS Cust_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
							AND RSE.Type = 1
		LEFT OUTER JOIN NET_INFO.dbo.EXM_AD_UserObject_Distinct UA ON UA.sAMAccountName = WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC 
				INNER JOIN dbo.[Examinetics$Contact] CO ON CO.[No_] = MIS_Reports.dbo.uf_NAV_ContactHierarchy(WOC.[Customer No_],6)
			ON WOC.[Customer No_] = C.No_
				AND WOC.[Work Order No_] = WOH.No_
	WHERE ((WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY', 'SAFETY')
		AND WOH.Booked = 1
		AND WOH.Lost = 0
		AND WOH.Cancelled = 0)
		OR WOH.No_ IN ('640031', '609838', '324647', '778028')) -- Training WOs
and woh.no_ = '767888'


select * from #TBL_TEMP

INSERT INTO #TBL_WOL
	SELECT T.WO_No
			, AUD.Audio
			, SS.SS
			, SFTY.SafetyLines
	FROM #TBL_TEMP T
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT W.[Work Order No_] AS WO_No
						, REPLACE(W.Description, 'Audio ', '') + CHAR(10) + flowrate AS Audio
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.[No_ Scheduled] > 0 
						AND W.TYPE = 'PANEL'
						AND T.dp_table = 'HEARING'
			) AUD ON AUD.WO_No = T.Wo_No
		LEFT OUTER JOIN
			(
					SELECT	DISTINCT WO_No
							, SS
					FROM
					(
						SELECT	W.[Work Order No_] AS WO_No
								, LTRIM(RTRIM(W.Description)) + CHAR(10) + flowrate AS SS
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE W.[No_ Scheduled] > 0 
								AND W.TYPE = 'PANEL'
								AND T.dp_table IN ('CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
								, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
							WHERE W.[No_ Scheduled] > 0 
								AND W.TYPE = 'TEST'
								AND T.dp_table IN ('CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')
					) A
			) SS ON SS.WO_No = T.Wo_No
		LEFT OUTER JOIN
			(
				SELECT DISTINCT T1.WO_No
						, Type + ' ' + No_ + ' ' + Description AS SafetyLines
				FROM #TBL_TEMP T1
					LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = T1.WO_No
				WHERE T1.Service_Type IN ('SAFETY')
			) SFTY ON SFTY.WO_No = T.WO_No
	WHERE T.Service_Type IN ('AUDIO', 'AUDIO NT', 'SSO', 'SAFETY')

SELECT	T.Service_Category
		, T.Service_Category_Sort
		, T.Tech_ID
		, CASE WHEN T.Service_Category_Sort = 1 THEN DENSE_RANK() OVER (ORDER BY T.Service_Category_Sort, T.Unit) % 2
				ELSE DENSE_RANK() OVER (ORDER BY T.Service_Category_Sort, T.Tech_Name) % 2 END AS Tech_Alt
		, T.Tech_Name			
		, T.Service_Dates
		, T.Service_Type
		, T.WO_No				
		, CASE	WHEN T.NUT_program = 1 THEN 'NUT' 
				WHEN T.Unit IS NULL AND T.NUT_program = 0 THEN 'N/A' 
				ELSE T.Unit END AS Unit
		, T.DataBaseLink		
		, T.WO_Link		
		, T.Hide_DatabaseLink	
		, T.Customer_Name		
			+ CHAR(10)	+ CASE WHEN NULLIF(T.Customer_Address, '') IS NOT NULL	THEN T.Customer_Address ELSE '' END
						+ CASE WHEN NULLIF(T.Customer_Address2, '') IS NOT NULL THEN ' ' + T.Customer_Address2 ELSE '' END 
			+ CHAR(10)	+ CASE WHEN NULLIF(T.Customer_City, '') IS NOT NULL		THEN T.Customer_City ELSE '' END 
						+ CASE WHEN NULLIF(T.Customer_State, '') IS NOT NULL	THEN ', ' + T.Customer_State ELSE '' END
						+ CASE WHEN NULLIF(T.Customer_Zip, '') IS NOT NULL		THEN ' ' + T.Customer_Zip ELSE '' END AS Customer_Information
		, T.Comp_No
		, T.Company_Name 
		, T.Customer_Name		
		, T.Customer_Address
		, T.Customer_Address2
		, T.Customer_City		
		, T.Customer_State	
		, T.Customer_Zip		
		, T.CSC				
		, T.[CSC E-Mail]
		, STUFF((SELECT	DISTINCT ';' + Description
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = T.WO_No
					AND No_ <> T.Tech_ID		
					AND Type = 1
				FOR XML PATH('')),1,1,''
			) AS Multi_Tech

		, T.Set_Code			
		, T.Cust_No	
		, STUFF((SELECT DISTINCT CHAR(10) + Audio
				FROM #TBL_WOL
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,'') AS Audio
		, STUFF((SELECT DISTINCT CHAR(10) + SS
				FROM #TBL_WOL
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,'') AS SS
		, REPLACE(STUFF((SELECT DISTINCT CHAR(10) + SafetyLines
				FROM #TBL_WOL
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,''), '&amp;', '&') AS SafetyLines
		, NULLIF(STUFF((SELECT CHAR(10) + comment
						FROM dbo.[Examinetics$Work Order Comment]
						WHERE [Document No_] = T.WO_No
							AND inactive = 0 
							AND code IN ('IT','IT_TECH', 'SSER')
						FOR XML PATH('')),1,1,''
						), '') AS Comment
FROM #TBL_TEMP T
ORDER BY T.Service_Category_Sort
		, CASE WHEN T.Service_Category_Sort = 1 THEN T.Unit ELSE T.Tech_Name END
		, T.Service_Start_Date