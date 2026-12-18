
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_OHS	VARCHAR(50)
DECLARE @PARM_GROUP	VARCHAR(50)

SET @PARM_START = '1/1/2020'
SET @PARM_STOP = DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
--SET @PARM_OHS	= ''
SET @PARM_GROUP = 'AE'

IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
    DROP TABLE #TBL_WOs

CREATE TABLE #TBL_WOs
(
	WO_No				VARCHAR(20)
	, Date_Received_DCP	DATETIME
	, Missing_Upload	VARCHAR(20)	
	, SERVICE_TYPE		VARCHAR(20)	
	, UNIT_NO			VARCHAR(20)
	, WE				DATETIME
	, DTE				DATETIME
	, WO_Status			VARCHAR(20)
	, ORG_ID			VARCHAR(20)
	, SETCODE			VARCHAR(30)
	, CDT_ICODE			VARCHAR(30)
	, CUSTOMER			VARCHAR(30)
	, CITY				VARCHAR(30)
	, ST				VARCHAR(10)
	, AA				VARCHAR(65)
	, OHS_ID			VARCHAR(25)
	, OHS_NAME			VARCHAR(30)
	, DCP_OWNER			VARCHAR(20)
	, DCP_Override		INT
)	

INSERT INTO #TBL_WOs
	SELECT	WO_No
			, Date_Received_DCP
			, Missing_Upload
			, CASE WHEN Blood_Samples > 0 OR ECG > 0 OR ILOX > 0 OR Spirometry > 0 OR Urine_Sample > 0 OR Vision > 0 THEN 'MMP'
				WHEN XRay > 0			THEN 'XRAY' 
				WHEN Hearing > 0		THEN 'AUDIO'
				WHEN RespFit > 0		THEN 'RESPFIT'
				WHEN Resp_Clearance > 0 OR Other_Clearance > 0 THEN 'CLEAR' 
				WHEN Questionnaire > 0	THEN 'QUEST'
				ELSE Service_Type END AS SERVICE_TYPE
			, UNIT_NO
			, WE
			, DTE
			, WO_Status
			, ORG_ID
			, SETCODE
			, CDT_ICODE
			, CUSTOMER
			, CITY
			, ST
			, AA
			, OHS_ID
			, OHS_NAME
			, DCP_OWNER
			, DCP_Override
	FROM
	(
		SELECT	DISTINCT WOH.No_ AS WO_No
				, B.Date_Received_DCP
				, CASE WHEN B.BATCH_ID IS NULL THEN 'X' END AS Missing_Upload
				, WOH.[Primary Unit No_] AS UNIT_NO
				, DATEADD (D, -1 * DatePart (DW, S.Service_Date) + 1, S.Service_Date) AS WE
				, COALESCE(CONVERT(DATETIME, CONVERT(DATE, B.Start)), S.Service_Date) AS DTE
				, WOH.[Customer No_] AS ORG_ID
				, C.set_code AS SETCODE
				, CON.cdt_icode AS CDT_ICODE
				, WOH.[Customer Name] AS CUSTOMER
				, WOH.[Service City] AS CITY
				, WOH.[Service State] AS ST
				, WOH.[Account Administrator] AS AA
				, RSE.OHS_ID
				, RSE.OHS_NAME
				, Name_Owner AS DCP_OWNER
				, S.WO_Status
				, WOH.service_type AS Service_Type
				, COALESCE(Blood_Sample_Tests_Expected, 0)		+ COALESCE(Blood_Sample_Tests_Keyed, 0)		+ COALESCE(Blood_Sample_Tests_Imported, 0)		AS Blood_Samples
				, COALESCE(Clinic_Visit_Tests_Expected, 0)		+ COALESCE(Clinic_Visit_Tests_Keyed, 0)		+ COALESCE(Clinic_Visit_Tests_Imported, 0)		AS Clinic_Visit
				, COALESCE(ECG_Tests_Expected, 0)				+ COALESCE(ECG_Tests_Keyed, 0)				+ COALESCE(ECG_Tests_Imported, 0)				AS ECG
				, COALESCE(Hearing_Tests_Expected, 0)			+ COALESCE(Hearing_Tests_Keyed, 0)			+ COALESCE(Hearing_Tests_Imported, 0)			AS Hearing
				, COALESCE(ILOX_Tests_Expected, 0)				+ COALESCE(ILOX_Tests_Keyed, 0)				+ COALESCE(ILOX_Tests_Imported, 0)				AS ILOX
				, COALESCE(Questionnaire_Tests_Expected, 0)		+ COALESCE(Questionnaire_Tests_Keyed, 0)	+ COALESCE(Questionnaire_Tests_Imported, 0)		AS Questionnaire
				, COALESCE(RespFit_Tests_Expected, 0)			+ COALESCE(RespFit_Tests_Keyed, 0)			+ COALESCE(RespFit_Tests_Imported, 0)			AS RespFit
				, COALESCE(Spirometry_Tests_Expected, 0)		+ COALESCE(Spirometry_Tests_Keyed, 0)		+ COALESCE(Spirometry_Tests_Imported, 0)		AS Spirometry
				, COALESCE(Urine_Sample_Tests_Expected, 0)		+ COALESCE(Urine_Sample_Tests_Keyed, 0)		+ COALESCE(Urine_Sample_Tests_Imported, 0)		AS Urine_Sample
				, COALESCE(Vision_Tests_Expected, 0)			+ COALESCE(Vision_Tests_Keyed, 0)			+ COALESCE(Vision_Tests_Imported, 0)			AS Vision
				, COALESCE(XRay_Tests_Expected, 0)				+ COALESCE(XRay_Tests_Keyed, 0)				+ COALESCE(XRay_Tests_Imported, 0)				AS XRay
				, COALESCE(Resp_Clearance_Tests_Expected, 0)	+ COALESCE(Resp_Clearance_Tests_Keyed, 0)	+ COALESCE(Resp_Clearance_Tests_Imported, 0)	AS Resp_Clearance
				, COALESCE(Other_Clearance_Tests_Expected, 0)	+ COALESCE(Other_Clearance_Tests_Keyed, 0)	+ COALESCE(Other_Clearance_Tests_Imported, 0)	AS Other_Clearance
				, WOL.DCP_Override
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.[Examinetics$Customer] C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.[Examinetics$Customer] CON ON CON.No_ = C.[Company No_]
			INNER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, SUM(dcp_override) AS DCP_Override
					FROM dbo.[Examinetics$Work Order Line]
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			LEFT OUTER JOIN 
					(
						SELECT DISTINCT [Work Order No_] AS WO_No
								, No_ AS OHS_ID
								, Description AS OHS_NAME
						FROM dbo.[Examinetics$Resource Schedule Entry] 
						WHERE TYPE = 1
					) RSE ON RSE.WO_No = WOH.No_
			LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
			AND WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')
			AND (B.BATCH_ID IS NULL OR B.Date_Received_DCP IS NULL)
			AND WOL.DCP_Override = 0
			AND (RSE.OHS_ID = @PARM_OHS OR @PARM_OHS IS NULL)
	) T

--SELECT * FROM #TBL_WOs 

SELECT	DISTINCT W.WO_No
		, CASE WHEN W.Missing_Upload = 'X' THEN 'Missing Upload'
				WHEN W.Date_Received_DCP IS NULL THEN 'No DataPack' END as Date_Received_DCP
		, STUFF((SELECT DISTINCT ',' + SERVICE_TYPE
				FROM #TBL_WOs 
				WHERE WO_No = W.WO_No 
					AND DTE = W.DTE
				ORDER BY ',' + SERVICE_TYPE
				FOR XML PATH('')),1,1,''
			) AS SERVICE_TYPE
		, W.UNIT_NO	
		, W.WE
		, W.DTE		
		, W.WO_Status	
		, W.ORG_ID	
		, W.SETCODE	
		, W.CDT_ICODE + '00' + SUBSTRING(CONVERT(VARCHAR(10), W.WE, 102), 6, 2) + SUBSTRING(CONVERT(VARCHAR(10), W.WE, 102), 9, 2) AS DATAPATH
		, W.CUSTOMER	
		, W.CITY		
		, W.ST		
		, W.AA
		, CASE WHEN @PARM_GROUP = 'AE' THEN W.AA
			WHEN @PARM_GROUP = 'TECH' THEN OHS_NAME END AS GROUP_OPTION
		, CASE WHEN @PARM_GROUP = 'AE' THEN S.TECH_LIST
			WHEN @PARM_GROUP = 'TECH' THEN OHS_NAME END AS TECH_LIST
		, DCP_OWNER
		, DCP_Override
FROM #TBL_WOs W
	LEFT JOIN
		(
			SELECT	WO_No
					, CASE WHEN TECH_LIST = '' THEN 'No OHS Assigned' ELSE LEFT(TECH_LIST, LEN(TECH_LIST) - 1) END AS TECH_LIST
			FROM
			(
				SELECT	DISTINCT WO_No,
						(
							SELECT DISTINCT OHS_NAME + '; ' 
							FROM #TBL_WOs T2
							WHERE T2.WO_No = T1.WO_No
							FOR XML PATH('')
						) TECH_LIST
				FROM #TBL_WOs T1
			) T 
		) S ON S.WO_No = W.WO_No
ORDER BY DTE
		, WO_No