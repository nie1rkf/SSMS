
DECLARE @PARM_WEEKOF	DATETIME
SET @PARM_WEEKOF = '6/24/2018'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_OHS	VARCHAR(50)

SET @PARM_START = DATEADD(DAY, -120, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_STOP	= DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
--SET @PARM_OHS = '101497'

IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
    DROP TABLE #TBL_WOs

CREATE TABLE #TBL_WOs
(
	OHS_ID			VARCHAR(25)
	, OHS_NAME		VARCHAR(30)
	, WO_No			VARCHAR(20)
	, SERVICE_TYPE	VARCHAR(20)	
	, UNIT_NO		VARCHAR(20)
	, DTE			DATETIME
	, WO_Status		VARCHAR(20)
	, SETCODE		VARCHAR(30)
	, DATAPATH		VARCHAR(30)
	, CUSTOMER		VARCHAR(30)
	, CITY			VARCHAR(30)
	, ST			VARCHAR(10)
)	

INSERT INTO #TBL_WOs
	SELECT	OHS_ID
			, OHS_NAME
			, WO_No
			, CASE WHEN Blood_Samples > 0 OR ECG > 0 OR ILOX > 0 OR Spirometry > 0 OR Urine_Sample > 0 OR Vision > 0 OR XRay > 0 THEN 'MMP' 
				WHEN Hearing > 0		THEN 'AUDIO'
				WHEN RespFit > 0		THEN 'RESPFIT'
				WHEN Resp_Clearance > 0 OR Other_Clearance > 0 THEN 'CLEAR' 
				WHEN Questionnaire > 0	THEN 'QUEST'
				ELSE Service_Type END AS SERVICE_TYPE
			, UNIT_NO
			, DTE
			, WO_Status
			, SETCODE
			, DATAPATH
			, CUSTOMER
			, CITY
			, ST
	FROM
	(
		SELECT	RSE.OHS_ID
				, COALESCE(RSE.OHS_NAME, 'No OHS Assigned') AS OHS_NAME
				, WOH.No_ AS WO_No
				, WOH.service_type AS Service_Type
				, WOH.[Primary Unit No_] AS UNIT_NO
				, COALESCE(CONVERT(DATETIME, CONVERT(DATE, B.Start)), S.Service_Date) AS DTE
				, S.WO_Status
				, C.set_code AS SETCODE
				, CON.cdt_icode + '00' 
					+ SUBSTRING(CONVERT(VARCHAR(10), DATEADD(DAY, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date), 102), 6, 2) 
					+ SUBSTRING(CONVERT(VARCHAR(10), DATEADD(DAY, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date), 102), 9, 2) AS DATAPATH
				, WOH.[Customer Name] AS CUSTOMER
				, WOH.[Service City] AS CITY
				, WOH.[Service State] AS ST
				, SUM(COALESCE(Blood_Sample_Tests_Expected, 0)		+ COALESCE(Blood_Sample_Tests_Keyed, 0)		+ COALESCE(Blood_Sample_Tests_Imported, 0)		) AS Blood_Samples
				, SUM(COALESCE(Clinic_Visit_Tests_Expected, 0)		+ COALESCE(Clinic_Visit_Tests_Keyed, 0)		+ COALESCE(Clinic_Visit_Tests_Imported, 0)		) AS Clinic_Visit
				, SUM(COALESCE(ECG_Tests_Expected, 0)				+ COALESCE(ECG_Tests_Keyed, 0)				+ COALESCE(ECG_Tests_Imported, 0)				) AS ECG
				, SUM(COALESCE(Hearing_Tests_Expected, 0)			+ COALESCE(Hearing_Tests_Keyed, 0)			+ COALESCE(Hearing_Tests_Imported, 0)			) AS Hearing
				, SUM(COALESCE(ILOX_Tests_Expected, 0)				+ COALESCE(ILOX_Tests_Keyed, 0)				+ COALESCE(ILOX_Tests_Imported, 0)				) AS ILOX
				, SUM(COALESCE(Questionnaire_Tests_Expected, 0)		+ COALESCE(Questionnaire_Tests_Keyed, 0)	+ COALESCE(Questionnaire_Tests_Imported, 0)		) AS Questionnaire
				, SUM(COALESCE(RespFit_Tests_Expected, 0)			+ COALESCE(RespFit_Tests_Keyed, 0)			+ COALESCE(RespFit_Tests_Imported, 0)			) AS RespFit
				, SUM(COALESCE(Spirometry_Tests_Expected, 0)		+ COALESCE(Spirometry_Tests_Keyed, 0)		+ COALESCE(Spirometry_Tests_Imported, 0)		) AS Spirometry
				, SUM(COALESCE(Urine_Sample_Tests_Expected, 0)		+ COALESCE(Urine_Sample_Tests_Keyed, 0)		+ COALESCE(Urine_Sample_Tests_Imported, 0)		) AS Urine_Sample
				, SUM(COALESCE(Vision_Tests_Expected, 0)			+ COALESCE(Vision_Tests_Keyed, 0)			+ COALESCE(Vision_Tests_Imported, 0)			) AS Vision
				, SUM(COALESCE(XRay_Tests_Expected, 0)				+ COALESCE(XRay_Tests_Keyed, 0)				+ COALESCE(XRay_Tests_Imported, 0)				) AS XRay
				, SUM(COALESCE(Resp_Clearance_Tests_Expected, 0)	+ COALESCE(Resp_Clearance_Tests_Keyed, 0)	+ COALESCE(Resp_Clearance_Tests_Imported, 0)	) AS Resp_Clearance
				, SUM(COALESCE(Other_Clearance_Tests_Expected, 0)	+ COALESCE(Other_Clearance_Tests_Keyed, 0)	+ COALESCE(Other_Clearance_Tests_Imported, 0)	) AS Other_Clearance
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.[Examinetics$Contact] CON ON CON.No_ = C.[Company No_]
			INNER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, SUM(dcp_override) AS DCP_Override
					FROM dbo.[Examinetics$Work Order Line]
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN 
				(
					SELECT DISTINCT [Work Order No_] AS WO_No
							, No_ AS OHS_ID
							, Description AS OHS_NAME
					FROM dbo.[Examinetics$Resource Schedule Entry] 
					WHERE TYPE = 1
						AND No_ <> ''
				) RSE ON RSE.WO_No = WOH.No_
			LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
			AND WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')
			AND (B.BATCH_ID IS NULL OR B.Date_Received_DCP IS NULL)
			AND WOL.DCP_Override = 0
			AND (RSE.OHS_ID = @PARM_OHS OR @PARM_OHS IS NULL)
		GROUP BY RSE.OHS_ID
				, COALESCE(RSE.OHS_NAME, 'No OHS Assigned')
				, WOH.No_
				, WOH.service_type
				, WOH.[Primary Unit No_]
				, COALESCE(CONVERT(DATETIME, CONVERT(DATE, B.Start)), S.Service_Date)
				, S.WO_Status
				, C.set_code
				, CON.cdt_icode + '00' 
					+ SUBSTRING(CONVERT(VARCHAR(10), DATEADD(DAY, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date), 102), 6, 2) 
					+ SUBSTRING(CONVERT(VARCHAR(10), DATEADD(DAY, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date), 102), 9, 2)
				, WOH.[Customer Name]
				, WOH.[Service City]
				, WOH.[Service State]
	) T

--	SELECT * FROM #TBL_WOs WHERE WO_No = '454936'

SELECT	DISTINCT OHS_NAME
		, WO_No
		, STUFF((SELECT DISTINCT ',' + SERVICE_TYPE
				FROM #TBL_WOs 
				WHERE WO_No = W.WO_No 
					AND DTE = W.DTE
				ORDER BY ',' + SERVICE_TYPE
				FOR XML PATH('')),1,1,''
			) AS SERVICE_TYPE
		, UNIT_NO	
		, DTE		
		, WO_Status	
		, SETCODE	
		, DATAPATH
		, CUSTOMER	
		, CITY		
		, ST		
FROM #TBL_WOs W
ORDER BY OHS_NAME
		, DTE
		, WO_No

