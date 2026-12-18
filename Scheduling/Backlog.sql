
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_SCHED		VARCHAR(20)
DECLARE @PARM_SERVICE	VARCHAR(20)
DECLARE @PARM_TYPE		VARCHAR(20)
DECLARE @PARM_CINTAS	INT

SET @PARM_START	= '6/2/2024'
SET	@PARM_STOP	= '6/29/2024'
--SET @PARM_CSC	= 'JILL.WINKLER'
--SET @PARM_SCHED = 'OPEN'
SET @PARM_SCHED = 'NOTBOOKED'
--SET @PARM_SCHED = 'BOOKED'
--SET @PARM_TYPE = 'EXISTING'
SET @PARM_SERVICE = 'MMP'
SET @PARM_CINTAS = 0


IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Service_Type			VARCHAR(20)			
	, Service_Year			INT
	, Service_Period		INT
	, CSC					VARCHAR(65)
	, Region_Name			VARCHAR(30)
	, Service_Date			DATETIME
	, Comp_No				VARCHAR(20)
	, Comp_Name				VARCHAR(50)
	, WO_No					VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, Months_To_Reschedule	INT
	, Site_Contact_Name		VARCHAR(50)
	, Site_Contact_Email	VARCHAR(256)
	, Unit_Days				DEC(10,1)
	, OHS_Days				DEC(10,1)
	, RPR_Revenue			INT
	, RPR_NON_Clearance_Revenue			INT
	, RPR_Clearance_Revenue	INT
	, New_Customer			VARCHAR(20)
	, Customer_No			VARCHAR(20)
	, Facility				VARCHAR(100)
	, Service_City			VARCHAR(50)
	, Service_State			VARCHAR(20)
	, Warning_Flag			INT
	, Warning_Reason		VARCHAR(20)
	, IsAudioPanel			INT
	, TEST_Category			VARCHAR(20)
	, Previous_Service_Date	DATETIME
	, PREV_Service_Period	INT
	, Source				VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.service_type				AS Service_Type
			, D.AccountingPeriodYear		AS Service_Year
			, D.AccountingPeriodNumber		AS Service_Period
			, WOH.[Account Administrator]	AS CSC
			, REG.name						AS Region_Name
			, S.Service_Date				AS Service_Date
			, CON.[Company No_]				AS Comp_No
			, CON.[Company Name]			AS Comp_Name
			, WOH.No_						AS WO_No
			, S.WO_Status					AS WO_Status
			, CUS.[Months to Reschedule]	AS Months_To_Reschedule
			, C.Name						AS Site_Contact_Name
			, C.[E-Mail]					AS Site_Contact_Email
			, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_))			AS Unit_Days
			, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_))	AS OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) RPR_Revenue
			, CASE	WHEN WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
					THEN CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'))
					ELSE CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) END AS RPR_NON_Clearance_Revenue
			, CASE	WHEN WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
					THEN CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'))
					ELSE CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) END AS RPR_Clearance_Revenue
			, WOH.[New Customer]	AS New_Customer
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name] + ' (' + WOH.[Customer No_] + ')' AS Facility
			, WOH.[Service City]	AS Service_City
			, WOH.[Service State]	AS Service_State
			, WOH.Warning_Flag		AS Warning_Flag
			, WOH.warning_reason	AS Warning_Reason
			, WOL.isAudioPanel		AS IsAudioPanel
			, WOL1.TEST_Category	AS TEST_Category
			, WOH_Prev.PREV_Service_Date	AS Previous_Service_Date
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH_Prev.PREV_Service_Date) AS PREV_Service_Period
			, WOH.Source			AS Source
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact CON 
				INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = CON.No_
						LEFT OUTER JOIN dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
			ON CON.No_  = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		LEFT OUTER JOIN	dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		
		-- isAudioPanel
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, SUM(CASE	WHEN ISNUMERIC([No_]) = 1 AND [No_] > 0 AND [No_] < 8 THEN 0 
									WHEN ISNUMERIC([No_]) = 1 AND [No_] > 7 THEN 1
									WHEN ISNULL([No_],'NO TEST') <> 'NO TEST' THEN 1 ELSE 1 END) AS isAudioPanel
				FROM dbo.[Examinetics$Work Order Line]
				WHERE Type IN ('PANEL', 'TEST')
					AND [Billing Option] <> 'CANCELLED'
				GROUP BY [Work Order No_]
			) WOL ON WOL.WO_No = WOH.No_
		
		-- Determine all Services requested
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT W.[Work Order No_]	AS WO_No
						, CASE T.dp_table
							WHEN 'HEARING'		THEN 'Audio'
							WHEN 'SPIROMETRY'	THEN 'PFT'
							WHEN 'CVISIT'		THEN 'Vitals'
							WHEN 'VISION'		THEN 'Vision'
							WHEN 'RESPFIT'		THEN CASE	WHEN CHARINDEX('QLFT', T.name) > 0 THEN 'QLFT'
															WHEN CHARINDEX('QNFT', T.name) > 0 THEN 'QNFT' ELSE 'RESPFIT' END
							WHEN 'EXM_Clearance' THEN CASE	WHEN CHARINDEX('Clearance', T.name) > 0 THEN 'CLR' END
							ELSE T.dp_table END AS TEST_Category
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE TYPE = 'PANEL'
					AND W.[Billing Option] <> 'CANCELLED'
					AND T.dp_table NOT IN ('QUESTIONNAIRE', '')

				UNION ALL
				SELECT	DISTINCT W.[Work Order No_]	AS WO_No
						, CASE T.dp_table
							WHEN 'HEARING'		THEN 'Audio'
							WHEN 'SPIROMETRY'	THEN 'PFT'
							WHEN 'CVISIT'		THEN 'Vitals'
							WHEN 'VISION'		THEN 'Vision'
							WHEN 'RESPFIT'		THEN CASE	WHEN CHARINDEX('QLFT', T.name) > 0 THEN 'QLFT'
															WHEN CHARINDEX('QNFT', T.name) > 0 THEN 'QNFT' ELSE 'RESPFIT' END
							WHEN 'EXM_Clearance' THEN CASE	WHEN CHARINDEX('Clearance', T.name) > 0 THEN 'CLR' END
							ELSE T.dp_table END AS TEST_Category
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE TYPE = 'TEST'
					AND W.[Billing Option] <> 'CANCELLED'
					AND T.dp_table NOT IN ('QUESTIONNAIRE', '')
			) WOL1 ON WOL1.WO_No = WOH.No_
		-- Add Previous WO_No
		LEFT OUTER JOIN 							
			(						
				SELECT	WOH.[Customer No_]	AS Customer_No			
						, WOH.No_ AS PREV_WO_No			
						, S.Service_Date	AS PREV_Service_Date		
						, woh.service_type  AS PREV_Service_Type			
				FROM dbo.[Examinetics$Work Order Header] WOH					
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_				
					INNER JOIN				
						(			
							SELECT	WOH1.[Customer No_] AS Customer_No	
									, MAX(S1.Service_Date) AS MAX_Service_Date
							FROM dbo.[Examinetics$Work Order Header] WOH1		
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_	
							WHERE S1.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')		
								AND WOH1.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')	
								AND WOH1.variance <> 'MAKEUP'
								AND S1.Service_Date < @PARM_START
							GROUP BY WOH1.[Customer No_] 		
						) M ON M.Customer_No = WOH.[Customer No_]			
							AND M.MAX_Service_Date = S.Service_Date		
				WHERE S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')					
					AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')				
			) WOH_Prev ON WOH_Prev.Customer_No =  WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS						
	WHERE ((S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND ((S.WO_Status IN ('OPEN') AND @PARM_SCHED = 'OPEN')
			OR (S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_SCHED = 'NOTBOOKED')))
		OR (S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND (S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED') AND @PARM_SCHED = 'BOOKED')))
		--AND WOH.[Account Administrator] IN (@PARM_CSC)
		AND CUS.[Credit Limit (LCY)] = 0 -- Not on Credit Hold
		AND WOH.service_type IN (@PARM_SERVICE)
		AND (WOH.[New Customer] = @PARM_TYPE OR @PARM_TYPE IS NULL)
		AND ((WOH.[Source] = 'CINTAS'  AND @PARM_CINTAS = 1) OR @PARM_CINTAS = 0)
		AND CUS.company_no NOT IN ('100010')

--SELECT * FROM #TBL_TEMP WHERE WO_No = '458058'


SELECT	DISTINCT Service_Type
		, Service_Year
		, Service_Period
		, CSC
		, Region_Name
		, Service_Date
		, Comp_No
		, Comp_Name
		, WO_No
		, WO_Status
		, Months_To_Reschedule
		, Site_Contact_Name	
		, Site_Contact_Email
		, Unit_Days
		, OHS_Days
		, RPR_Revenue
		, RPR_NON_Clearance_Revenue
		, RPR_Clearance_Revenue
		, CASE WHEN Warning_Flag = 1 THEN Unit_Days	ELSE 0 END AS Warning_Unit_Days
		, CASE WHEN Warning_Flag = 1 THEN OHS_Days	ELSE 0 END AS Warning_OHS_Days
		, CASE WHEN Warning_Flag = 1 THEN RPR_revenue	ELSE 0 END AS Warning_RPR_revenue
		, New_Customer
		, Customer_No
		, Facility
		, Service_City
		, Service_State
		, CASE WHEN Warning_Flag = 1 THEN 'Potential For LOST' END AS Warning_Flag
		, Warning_Reason
		, isAudioPanel
		, STUFF((	SELECT DISTINCT '|' + TEST_Category
					FROM #TBL_TEMP
					WHERE WO_No = T.WO_No
					FOR XML PATH('')),1,1,'') AS TEST_Category
		, Previous_Service_Date
		, PREV_Service_Period
		, Source
FROM #TBL_TEMP  T
ORDER BY Service_Type
		, Service_Year
		, Service_Period