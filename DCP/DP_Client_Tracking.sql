
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(8000)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SERVICE		VARCHAR(20)

SET @PARM_CLIENTID		= '111225'
--SET @PARM_FACILITYID	= '102179'
SET @PARM_START			= '1/1/2018'
SET @PARM_STOP			= '12/31/2018'
--SET @PARM_SERVICE		= 'AUDIO'


IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	MON						VARCHAR(20)
	, Set_Code				VARCHAR(30)
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, Cust_No				VARCHAR(20)
	, Customer				VARCHAR(30)
	, WO_No					VARCHAR(20)
	, Service_Start			DATETIME
	, Service_End			DATETIME
	, WO_Status				VARCHAR(20)
	, NEW_WO_Status			VARCHAR(100)
	, WO_Service_Type		VARCHAR(20)
	, Service_Type			VARCHAR(100)
	, Description			VARCHAR(200)
	, DAYS					DEC(10,1)
	, RPR_Revenue			DEC(10,2)
	, No_Scheduled			INT
	, TEST_CATEGORY			VARCHAR(40)
)

IF OBJECT_ID('tempdb..#TBL_SERVICED') IS NOT NULL
    DROP TABLE #TBL_SERVICED

CREATE TABLE #TBL_SERVICED
(
	WO_No			VARCHAR(20)
	, HEARING_CT	INT
	, QUEST_CT		INT
	, CVISIT_CT		INT
	, CLEARANCE_CT	INT
	, RESPFIT_CT	INT
	, PFT_CT		INT
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT DATENAME(MONTH, S.Service_Date) AS MON
			, CUS.[Set_Code]	AS Set_Code
			, C.[Company No_]		AS ORG2_ID
			, C.[Company Name]		AS ORG2_NAME
			, WOH.[Customer No_]	AS ORG9_ID
			, WOH.[Customer No_]	AS Cust_No
			, WOH.[Customer Name]	AS Customer
			, WOH.No_				AS WO_No
			, S.Service_Start_Date	AS Service_Start
			, S.Service_End_Date	AS Service_End
			, S.WO_Status
			, CASE	WHEN S.WO_Status IN ('LOST')				THEN COALESCE(NULLIF(WOH.[Reason Code], 0), 'LOST')
					WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
					WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
					WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
																ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS NEW_WO_Status
			, WOH.service_type	AS WO_Service_Type
			, CASE	WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY = 'HEARING' THEN 'AUDIO' -- AUDIO Only
					WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY  = 'RESPFIT' THEN 'RESP' -- RESPFIT Only
					ELSE WOH.service_type END AS Service_Type
			, WOL.Description
			, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0) AS DAYS
			, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 0) AS RPR_Revenue
			, WOL.[No_ Scheduled]
			, T1.TEST_CATEGORY
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Customer] CUS ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							AND WOL.Type IN ('PANEL', 'TEST')
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, WOL_No
						, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, W.No_ AS WOL_No
							, T.dp_table AS TEST_CATEGORY
					FROM dbo.[Examinetics$Work Order Line] W
						INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE TYPE IN ('PANEL')
						AND T.dp_table <> ''
						--AND (T.dp_table = 'HEARING' OR T.dp_table = 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, W.No_ AS WOL_No
							, T.dp_table AS TEST_CATEGORY
					FROM dbo.[Examinetics$Work Order Line] W
						INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE TYPE IN ('TEST')
						AND T.dp_table <> ''
						--AND (T.dp_table = 'HEARING' OR T.dp_table = 'RESPFIT')
				) A
			) T1 ON T1.WO_No = WOL.[Work Order No_]
				AND T1.WOL_No = WOL.No_
	WHERE C.[Company No_] = @PARM_CLIENTID 
		--AND WOH.[Customer No_]  IN (@PARM_FACILITYID)
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status <> 'LOST'
		AND WOL.[No_ Scheduled] > 0
		AND DATENAME(MONTH, S.Service_Date) = 'January'

INSERT INTO #TBL_SERVICED
	SELECT	T.WO_No
			, SUM(COALESCE(H.Service_No, 0))	AS HEARING_CT
			, SUM(COALESCE(Q.Service_No, 0))	AS QUEST_CT
			, SUM(COALESCE(CV.Service_No, 0))	AS CVISIT_CT
			, SUM(COALESCE(CL.Service_No, 0))	AS CLEARANCE_CT
			, SUM(COALESCE(R.Service_No, 0))	AS RESPFIT_CT
			, SUM(COALESCE(S.Service_No, 0))	AS PFT_CT
	FROM 
	(
		SELECT	DISTINCT WO_No
		FROM #TBL_FINAL
	) T
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, COUNT(*) AS Service_No
				FROM DataPipe_PROD.dbo.HEARING A
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_FINAL)
				GROUP BY B.WO_No
			) H ON H.WO_No = T.WO_No
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, COUNT(*) AS Service_No
				FROM DataPipe_PROD.dbo.QUESTIONNAIRE A
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_FINAL)
				GROUP BY B.WO_No
			) Q ON Q.WO_No = T.WO_No
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, COUNT(*) AS Service_No
				FROM DataPipe_PROD.dbo.CVISIT A
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_FINAL)
				GROUP BY B.WO_No
			) CV ON CV.WO_No = T.WO_No
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, COUNT(*) AS Service_No
				FROM DataPipe_PROD.dbo.EXM_Clearance A
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_FINAL)
				GROUP BY B.WO_No
			) CL ON CV.WO_No = T.WO_No
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, COUNT(*) AS Service_No
				FROM DataPipe_PROD.dbo.RESPFIT A
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_FINAL)
				GROUP BY B.WO_No
			) R ON CV.WO_No = T.WO_No
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, COUNT(*) AS Service_No
				FROM DataPipe_PROD.dbo.SPIROMETRY A
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_FINAL)
				GROUP BY B.WO_No
			) S ON CV.WO_No = T.WO_No
	GROUP BY T.WO_No
				
--SELECT * FROM #TBL_SERVICED

SELECT	DISTINCT 
		-- 103145 = ConAgra; 111225 = SWA
		CASE WHEN ORG2_ID = '103145' THEN ORG2_NAME ELSE CONVERT(VARCHAR(10), Service_End, 101) END AS SORT1 
		, CASE WHEN ORG2_ID IN ('103145', '111225') THEN Customer ELSE CONVERT(VARCHAR(10), Service_End, 101) END AS SORT2
		, CASE WHEN ORG2_ID = '103145' THEN ORG2_ID ELSE MON END AS GROUPBY
		, MON				
		, Set_Code		
		, ORG2_ID		
		, ORG2_NAME		
		, ORG9_ID		
		, Cust_No		
		, Customer		
		, WO_No			
		, Service_Start
		, Service_End	
		, WO_Status		
		, NEW_WO_Status
		, WO_Service_Type
		, LTRIM(RTRIM(Service_Type)) AS Service_Type
		, LTRIM(RTRIM(Description)) AS Description
		, DAYS
		, RPR_Revenue
		, [HEARING]			AS SCH_HEARING
		, [QUESTIONNAIRE]	AS SCH_QUEST
		, [EXM_Clearance]	AS SCH_CLEAR
		, [CVISIT]			AS SCH_VITALS
		, [SPIROMETRY]		AS SCH_PFT
		, [RESPFIT]			AS SCH_RESPFIT
		, HEARING_CT		AS ACT_HEARING
		, QUEST_CT			AS ACT_QUEST
		, CVISIT_CT			AS ACT_CLEAR
		, CLEARANCE_CT		AS ACT_VITALS
		, RESPFIT_CT		AS ACT_PFT
		, PFT_CT			AS ACT_RESPFIT
FROM
(
	SELECT	DISTINCT T.MON				
			, T.Set_Code		
			, T.ORG2_ID		
			, T.ORG2_NAME		
			, T.ORG9_ID		
			, T.Cust_No		
			, T.Customer		
			, T.WO_No			
			, T.Service_Start
			, CASE WHEN T.NEW_WO_Status = 'MAKEUP NOT SCHEDULED' THEN NULL ELSE T.Service_End END AS Service_End
			, T.WO_Status
			, T.WO_Service_Type		
			, STUFF(
				(	SELECT DISTINCT ', ' + Service_Type
					FROM #TBL_FINAL 
					WHERE WO_no = T.WO_no 
					FOR XML PATH('')),1,1,''
				) AS Service_Type
			, T.NEW_WO_Status
			, STUFF(
				(	SELECT DISTINCT ', ' + Description
					FROM #TBL_FINAL 
					WHERE WO_no = T.WO_no 
					FOR XML PATH('')),1,1,''
				) AS Description
			, T.DAYS
			, T.RPR_Revenue			
			, T.No_Scheduled	
			, T.TEST_CATEGORY
			, S.HEARING_CT
			, S.QUEST_CT
			, S.CVISIT_CT
			, S.CLEARANCE_CT
			, S.RESPFIT_CT
			, S.PFT_CT
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_SERVICED S ON S.WO_No = T.WO_no
	--where WO_No = '420735'
) A
PIVOT
	(
		SUM(No_Scheduled) FOR TEST_CATEGORY IN ([EXM_Clearance], [CVISIT], [SPIROMETRY], [HEARING], [QUESTIONNAIRE], [RESPFIT])
	) P
ORDER BY Service_Start

