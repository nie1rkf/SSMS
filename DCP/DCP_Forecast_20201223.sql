DECLARE @ADMIN_RECORD		DEC(10,2)
DECLARE @ADMIN_MMP_RECORD	DEC(10,2)
DECLARE @ADMIN_ADP_RECORD	DEC(10,2)
DECLARE @ADMIN_MMP_WO		DEC(10,2)
DECLARE @ADMIN_ADP_WO		DEC(10,2)
DECLARE @BATCH_MMP_PREP		DEC(10,2)
DECLARE @BATCH_ENTITY		DEC(10,2)
DECLARE @KEY_BLOOD			DEC(10,2)
DECLARE @IMPORT_BLOOD		DEC(10,2)
DECLARE @KEY_CVISIT 		DEC(10,2)
DECLARE @IMPORT_CVISIT		DEC(10,2)
DECLARE @KEY_ECG			DEC(10,2)
DECLARE @IMPORT_ECG			DEC(10,2)
DECLARE @KEY_AUDIO			DEC(10,2)
DECLARE @IMPORT_AUDIO		DEC(10,2)
DECLARE @KEY_ILOX			DEC(10,2)
DECLARE @IMPORT_ILOX		DEC(10,2)
DECLARE @KEY_QUEST			DEC(10,2)
DECLARE @IMPORT_QUEST		DEC(10,2)
DECLARE @KEY_RESPFIT		DEC(10,2)
DECLARE @IMPORT_RESPFIT		DEC(10,2)
DECLARE @KEY_SPIRO			DEC(10,2)
DECLARE @IMPORT_SPIRO		DEC(10,2)
DECLARE @KEY_URINE			DEC(10,2)
DECLARE @IMPORT_URINE		DEC(10,2)
DECLARE @KEY_XRAY			DEC(10,2)
DECLARE @IMPORT_XRAY		DEC(10,2)
DECLARE @KEY_VISION			DEC(10,2)
DECLARE @IMPORT_VISION		DEC(10,2)
DECLARE @RESPCLR			DEC(10,2)
DECLARE @KEY_QCS_CODES		DEC(10,2)
DECLARE @KEY_PANELS			DEC(10,2)

--  All times in Minutes
SET @ADMIN_RECORD		= 1.00	-- Set time to update personnel record for each KEYED BATCH -- 11/1/2013
SET @ADMIN_MMP_RECORD	= (@ADMIN_RECORD * 2.00) -- 2.00 per Participant
SET @ADMIN_ADP_RECORD	= (@ADMIN_RECORD * 1.00) -- 1.00 per Participant
SET @ADMIN_MMP_WO		= 80.00	-- Run Rules (5.00) + Generate Reports (15.00) + Mailing (60.00) per MMP WO
SET @ADMIN_ADP_WO		= 15.00	-- Run Rules (5.00) + Generate Reports (10.00) per Audio WO
SET @BATCH_MMP_PREP		= 0.50	-- Time to alphabetize and sort per Test Record - MMP Only - Excluding Questionnaires (7/8/2016 - Per S. Few, takes 1.875 mins (30 mins / 16 tests))
SET @BATCH_ENTITY		= 2.00	-- Time for each Entity in a Batch
SET @KEY_BLOOD			= 0.50 	-- Key Per Record
SET @IMPORT_BLOOD		= 5.00	-- Import Per Batch
SET @KEY_CVISIT			= 0.50	-- Key Per Record	(7/8/2016 - Per S. Few, takes 0.8125 mins (13 mins / 16 tests))
SET @IMPORT_CVISIT		= 5.00	-- Import
SET @KEY_ECG			= 0.50	-- Key Per Record
SET @IMPORT_ECG			= 5.00	-- Import
SET @KEY_AUDIO			= 0.50	-- Key Per Record
SET @IMPORT_AUDIO		= 7.00	-- Import Per Batch
SET @KEY_ILOX			= 0.50	-- Key Per Record
SET @IMPORT_ILOX		= 5.00	-- Import
SET @KEY_QUEST			= 1.00	-- Key Per Record
SET @IMPORT_QUEST		= 10.00	-- Import Per Batch (MMP Only)
SET @KEY_RESPFIT		= 0.50	-- Key Per Record	(7/8/2016 - Per S. Few, takes 1.625 mins (26 mins / 16 tests))
SET @IMPORT_RESPFIT		= 7.00	-- Import Per Batch
SET @KEY_SPIRO			= 0.67	-- Key Per Record
SET @IMPORT_SPIRO		= 5.00	-- Import
SET @KEY_URINE			= 0.75	-- Key Per Record
SET @IMPORT_URINE		= 5.00	-- Import
SET @KEY_XRAY			= 0.50	-- Key Per Record
SET @IMPORT_XRAY		= 5.00	-- Import
SET @KEY_VISION			= 1.00	-- Key Per Record
SET @IMPORT_VISION		= 7.00	-- Import
SET @RESPCLR			= 0.67	-- Per Record
SET @KEY_QCS_CODES		= 0.50	-- Per Record
SET @KEY_PANELS			= 0.50	-- Per Record

DECLARE @MSD_BLOOD		DEC(10,1)
DECLARE @MSD_CVISIT		DEC(10,1)
DECLARE @MSD_ECG		DEC(10,1)
DECLARE @MSD_HEARING	DEC(10,1)
DECLARE @MSD_ILOX		DEC(10,1)
DECLARE @MSD_QUEST		DEC(10,1)
DECLARE @MSD_RESPFIT	DEC(10,1)
DECLARE @MSD_SPIRO		DEC(10,1)
DECLARE @MSD_URINE		DEC(10,1)
DECLARE @MSD_VISION		DEC(10,1)
DECLARE @MSD_XRAY		DEC(10,1)
DECLARE @MSD_RESPCLR	DEC(10,1)

SET @MSD_BLOOD	 	= 2.7
SET @MSD_CVISIT 	= 2.0
SET @MSD_ECG	 	= 1.3
SET @MSD_HEARING	= 1.6
SET @MSD_ILOX	 	= 2.2
SET @MSD_QUEST	 	= 1.6
SET @MSD_RESPFIT	= 2.3
SET @MSD_SPIRO	 	= 2.0
SET @MSD_URINE	 	= 2.8
SET @MSD_VISION 	= 1.9
SET @MSD_XRAY	 	= 1.3
--SET @MSD_RESPCLR	= 

DECLARE @PARM_START_DCP DATETIME
DECLARE @PARM_STOP_DCP DATETIME
DECLARE @PARM_START_FORECAST DATETIME
DECLARE @PARM_STOP_FORECAST DATETIME
DECLARE @PARM_START_DATA	DATETIME
DECLARE @PARM_STOP_DATA		DATETIME

SET @PARM_START_DCP = ( SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2019 AND CurrentBaseStateID NOT IN (33, 34, 63))
SET @PARM_STOP_DCP  = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

SET @PARM_START_FORECAST = (SELECT DATEADD(DAY, - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
IF (SELECT AccountingPeriodNumber FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) = 12
BEGIN
	SET @PARM_STOP_FORECAST = (SELECT TOP 1 AccountingPeriodStopDate
								FROM  MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = YEAR(CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1
									AND AccountingPeriodNumber = 1)
END
ELSE
BEGIN
	SET @PARM_STOP_FORECAST = DATEADD(WEEK, 6, DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_START_FORECAST), @PARM_START_FORECAST))
END

SET @PARM_START_DATA	= DATEADD(WEEK, -1, DATEADD(DAY, -DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
SET @PARM_STOP_DATA		= DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))

SELECT @PARM_START_FORECAST, @PARM_STOP_FORECAST

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Forecast_Type		VARCHAR(20)
	, Yr				INT
	, PeriodNo			INT
	, WeekOf			DATETIME
	, Prod_Days			INT
	, DCP_Processor		VARCHAR(50)
	, Service_Type		VARCHAR(20)
	, DCP_Service		VARCHAR(20)
	, Test_Category		VARCHAR(20)
	, WO_No				VARCHAR(20)
	, No_Scheduled		DEC(10,2)
	, DCP_TIME			DEC(10,2)
	, DCP_ADMIN			DEC(10,2)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DATASVCS'))
DROP TABLE #TBL_DATASVCS;

CREATE TABLE #TBL_DATASVCS
(
	Forecast_Type				VARCHAR(20)
	, Yr						INT
	, PeriodNo					INT
	, WeekOf					DATETIME
	, Prod_Days					INT
	, DCP_Service				VARCHAR(20)
	, DCP_Processor				VARCHAR(50)
	, WO_CT						INT
	, No_Scheduled				INT
	, DCP_TIME					DEC(10,1)
	, DCP_ADMIN					DEC(10,1)
	, DCP_TOTAL_HRS				DEC(10,1)
	, DCP_TOTAL_STAFFING_NEEDS	DEC(10,1)
)

INSERT INTO #TBL_FINAL
	SELECT	'Current'	AS Forecast_Type
			, D.Yr
			, D.PeriodNo
			, D.WeekOf
			, P.Prod_Days
			, DCP.DCP_Processor
			, DCP.Service_Type
			, NULL AS DCP_Service
			, WOL.Test_Category
			, DCP.WO_No
			, WOL.No_Scheduled
			, COALESCE(CASE 
				WHEN WOL.Test_Category = 'BLOODRESULT'		THEN (@MSD_BLOOD	* @IMPORT_BLOOD)	+ (@MSD_BLOOD	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'CLEARANCE'		THEN (WOL.No_Scheduled * @RESPCLR)		+ @BATCH_ENTITY
				WHEN WOL.Test_Category = 'CVISIT'			THEN (1.0			* @IMPORT_CVISIT)	+ (@MSD_CVISIT 	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'ECG'				THEN (1.0			* @IMPORT_ECG)		+ (@MSD_ECG		* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'HEARING'			THEN (@MSD_HEARING	* @IMPORT_AUDIO)	+ (@MSD_HEARING	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'ILOX'				THEN (1.0			* @IMPORT_ILOX)		+ (@MSD_ILOX	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'QUESTIONNAIRE' AND DCP.Service_Type IN ('MMP', 'XRAY') THEN (@MSD_QUEST	* @IMPORT_QUEST)	+ (@MSD_QUEST	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'RESPFIT'			THEN (@MSD_RESPFIT	* @IMPORT_RESPFIT)	+ (@MSD_RESPFIT	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'SPIROMETRY'		THEN (1.0			* @IMPORT_SPIRO)	+ (@MSD_SPIRO	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'URINERESULT'		THEN (1.0			* @IMPORT_URINE)	+ (@MSD_URINE	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'VISION'			THEN (1.0			* @IMPORT_VISION)	+ (@MSD_VISION 	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'XRAY'				THEN (1.0			* @IMPORT_XRAY)		+ (@MSD_XRAY	* @BATCH_ENTITY)
				END, 0) AS DCP_TIME
			, COALESCE(CASE WHEN  DCP.Service_Type IN ('AUDIO', 'COTTON DUST', 'DATASVCS', 'PROSVCS') THEN (WOL.No_Scheduled * @ADMIN_ADP_RECORD) + @ADMIN_ADP_WO
							WHEN  DCP.Service_Type IN ('MMP', 'XRAY') AND WOL.Test_Category <> 'CLEARANCE' THEN (WOL.No_Scheduled * @ADMIN_MMP_RECORD) + @ADMIN_MMP_WO + (WOL.No_Scheduled * @BATCH_MMP_PREP) END, 0) AS DCP_ADMIN
	FROM dbo.uf_EXM_DCP_WO_Analysis (@PARM_START_DCP, @PARM_STOP_DCP) DCP
		CROSS JOIN 
			(
				SELECT	DISTINCT AccountingPeriodYear AS Yr
						, AccountingPeriodNumber AS PeriodNo
						, WeekOf
				FROM MIS_Reports.dbo.Tableau_DimDate 
				WHERE WeekOf = DATEADD(DAY, -DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
			) D
		INNER JOIN
			(
				SELECT	WeekOf
						, 5 - SUM(Holiday) AS Prod_Days
				FROM MIS_Reports.dbo.Tableau_DimDate
				GROUP BY WeekOf
			) P ON P.WeekOf = D.WeekOf
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Category
						, CONVERT(INT, No_Scheduled) AS No_Scheduled
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, CASE WHEN T.dp_table = 'EXM_Clearance' THEN 'CLEARANCE' ELSE T.dp_table END AS Test_Category
							, W.[No_ Scheduled] AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  W.[No_ Scheduled] > 0
						AND W.TYPE = 'PANEL'

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, CASE WHEN T.dp_table = 'EXM_Clearance' THEN 'CLEARANCE' ELSE T.dp_table END AS Test_Category
							, W.[No_ Scheduled] AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'TEST'
				) A
				WHERE A.Test_Category NOT IN ('', 'QUESTIONNAIRE') --IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'ILOX', 'EXM_Clearance')

			) WOL ON WOL.WO_No = DCP.WO_No
	WHERE DCP.DCP_Processor IN ('DCP Management Team', 'Operations')
		AND COALESCE(DCP.BaseStateID, 0) IN (0, 2, 3)
		AND DCP.Service_End_Date <  DATEADD(DAY, -DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

--INSERT INTO #TBL_FINAL
	SELECT	'Forecast'		AS Forecast_Type
			, D.AccountingPeriodYear AS Yr
			, D.AccountingPeriodNumber AS PeriodNo
			, D.WeekOf
			, P.Prod_Days
			, NULL AS DCP_Processor
			, WOH.service_type AS Service_Type
			, NULL AS DCP_Service
			, WOL.Test_Category
			, WOH.No_ AS WO_No
			, WOL.No_Scheduled
			, COALESCE(CASE 
				WHEN WOL.Test_Category = 'BLOODRESULT'		THEN (@MSD_BLOOD	* @IMPORT_BLOOD)	+ (@MSD_BLOOD	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'CLEARANCE'		THEN (WOL.No_Scheduled * @RESPCLR)		+ @BATCH_ENTITY
				WHEN WOL.Test_Category = 'CVISIT'			THEN (1.0			* @IMPORT_CVISIT)	+ (@MSD_CVISIT 	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'ECG'				THEN (1.0			* @IMPORT_ECG)		+ (@MSD_ECG		* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'HEARING'			THEN (@MSD_HEARING	* @IMPORT_AUDIO)	+ (@MSD_HEARING	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'ILOX'				THEN (1.0			* @IMPORT_ILOX)		+ (@MSD_ILOX	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'QUESTIONNAIRE' AND WOH.Service_Type IN ('MMP', 'XRAY') THEN (@MSD_QUEST	* @IMPORT_QUEST)	+ (@MSD_QUEST	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'RESPFIT'			THEN (@MSD_RESPFIT	* @IMPORT_RESPFIT)	+ (@MSD_RESPFIT	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'SPIROMETRY'		THEN (1.0			* @IMPORT_SPIRO)	+ (@MSD_SPIRO	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'URINERESULT'		THEN (1.0			* @IMPORT_URINE)	+ (@MSD_URINE	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'VISION'			THEN (1.0			* @IMPORT_VISION)	+ (@MSD_VISION 	* @BATCH_ENTITY)
				WHEN WOL.Test_Category = 'XRAY'				THEN (1.0			* @IMPORT_XRAY)		+ (@MSD_XRAY	* @BATCH_ENTITY)
				END, 0) AS DCP_TIME
			, COALESCE(CASE WHEN  WOH.Service_Type IN ('AUDIO', 'COTTON DUST', 'DATASVCS', 'PROSVCS') THEN (WOL.No_Scheduled * @ADMIN_ADP_RECORD) + @ADMIN_ADP_WO
							WHEN  WOH.Service_Type IN ('MMP', 'XRAY') AND WOL.Test_Category <> 'CLEARANCE' THEN (WOL.No_Scheduled * @ADMIN_MMP_RECORD) + @ADMIN_MMP_WO + (WOL.No_Scheduled * @BATCH_MMP_PREP) END, 0) AS DCP_ADMIN
	, WOH.[Service Start Date], WOH.[Service End Date], WOH.[Account Administrator]
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN
			(
				SELECT	WeekOf
						, 5 - SUM(Holiday) AS Prod_Days
				FROM MIS_Reports.dbo.Tableau_DimDate
				GROUP BY WeekOf
			) P ON P.WeekOf = D.WeekOf
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Category
						, CONVERT(INT, No_Scheduled) AS No_Scheduled
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, CASE WHEN T.dp_table = 'EXM_Clearance' THEN 'CLEARANCE' ELSE T.dp_table END AS Test_Category
							, W.[No_ Scheduled] AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  W.[No_ Scheduled] > 0
						AND W.TYPE = 'PANEL'

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, CASE WHEN T.dp_table = 'EXM_Clearance' THEN 'CLEARANCE' ELSE T.dp_table END AS Test_Category
							, W.[No_ Scheduled] AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'TEST'
				) A
				WHERE A.Test_Category NOT IN ('', 'QUESTIONNAIRE') --IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'ILOX', 'EXM_Clearance')
			) WOL ON WOL.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START_FORECAST AND @PARM_STOP_FORECAST
		AND WOH.service_type NOT IN ('DATASVCS', 'NESS', 'OTHER')
		AND NOT (WOH.service_type = 'PROSVCS' AND WOL.Test_Category = 'CLEARANCE')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'OPEN', 'VERBAL', 'REQUESTED')
/*
	--UNION ALL
INSERT INTO #TBL_DATASVCS
	SELECT	X.Forecast_Type
			, C.Yr
			, C.PeriodNo
			, C.WeekOf
			, C.Prod_Days
			, X.DCP_Service
			, X.DCP_Processor
			, COUNT(DISTINCT X.WO_No) AS WO_CT
			, CONVERT(DEC(10,1), SUM(X.No_Scheduled))	AS No_Scheduled	
			, CONVERT(DEC(10,1), SUM(X.DCP_TIME))		AS DCP_TIME		
			, CONVERT(DEC(10,1), SUM(X.DCP_ADMIN))		AS DCP_ADMIN
			, CONVERT(DEC(10,1), ROUND((SUM(X.DCP_TIME) + SUM(X.DCP_ADMIN)) / 60, 1)) AS DCP_TOTAL_HRS
			, CONVERT(DEC(10,1), ROUND(((SUM(X.DCP_TIME) + SUM(X.DCP_ADMIN)) / 60) / (7.5 * C.Prod_Days), 1)) AS DCP_TOTAL_STAFFING_NEEDS
	FROM
	(
		SELECT	'Forecast'		AS Forecast_Type
				, NULL AS DCP_Processor
				, DCP.Service_type
				, 'DATASVCS' AS DCP_Service
				, 'AUDIO' AS Test_Category
				, DCP.WO_No
				, DCP.Tests_Scheduled AS No_Scheduled
				, COALESCE((DCP.Tests_Scheduled * @KEY_AUDIO) + (@MSD_HEARING	* @BATCH_ENTITY), 0) AS DCP_TIME
				, (DCP.Tests_Scheduled * @ADMIN_ADP_RECORD) + @ADMIN_ADP_WO AS DCP_ADMIN
		FROM dbo.uf_EXM_DCP_WO_Analysis (@PARM_START_DATA, @PARM_STOP_DATA) DCP
			INNER JOIN dbo.BATCH B ON B.WO_No = DCP.WO_No COLLATE Latin1_General_100_CI_AS
								AND B.Source_Type = 'CLIENT'
		WHERE DCP.Service_type = 'DATASVCS'
	) X
		CROSS JOIN (SELECT DISTINCT Yr, PeriodNo, WeekOf, Prod_Days FROM #TBL_FINAL WHERE Forecast_Type = 'Forecast') C
	GROUP BY X.Forecast_Type
			, C.Yr
			, C.PeriodNo
			, C.WeekOf
			, C.Prod_Days
			, X.DCP_Service
			, X.DCP_Processor


UPDATE T
SET T.DCP_Service = CASE WHEN T.Service_Type IN ('AUDIO', 'COTTON DUST') AND C.WO_CT = 1 THEN 'AUDIO'
						WHEN T.Service_Type IN ('AUDIO', 'COTTON DUST') AND C.WO_CT > 1 THEN 'OHS'
						WHEN T.Service_Type IN ('MMP', 'XRAY') THEN T.Service_Type
						ELSE COALESCE(NULLIF(T.Service_Type, 0), 'AUDIO') END
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	WO_No
					, Service_Type
					, COUNT(*) AS WO_CT
			FROM #TBL_FINAL
			WHERE Test_Category <> 'QUESTIONNAIRE'
			GROUP BY WO_No
					, Service_Type
		) C ON C.WO_No = T.WO_No

SELECT	Forecast_Type				
		, Yr						
		, PeriodNo					
		, WeekOf					
		, Prod_Days					
		, DCP_Service				
		, DCP_Processor				
		, WO_CT						
		, No_Scheduled				
		, DCP_TIME					
		, DCP_ADMIN					
		, DCP_TOTAL_HRS				
		, DCP_TOTAL_STAFFING_NEEDS
FROM
(
	SELECT	Forecast_Type
			, Yr
			, PeriodNo
			, WeekOf
			, Prod_Days
			, DCP_Service
			, DCP_Processor
			, COUNT(DISTINCT WO_No) AS WO_CT
			, SUM(No_Scheduled)		AS No_Scheduled	
			, SUM(DCP_TIME)			AS DCP_TIME		
			, SUM(DCP_ADMIN)		AS DCP_ADMIN
			, CONVERT(DEC(10,1), ROUND((SUM(DCP_TIME) + SUM(DCP_ADMIN)) / 60, 1)) AS DCP_TOTAL_HRS
			, CONVERT(DEC(10,1), ROUND(((SUM(DCP_TIME) + SUM(DCP_ADMIN)) / 60) / (7.5 * Prod_Days), 1)) AS DCP_TOTAL_STAFFING_NEEDS
	FROM #TBL_FINAL T
	GROUP BY Forecast_Type
			, Yr
			, PeriodNo
			, WeekOf
			, Prod_Days
			, DCP_Service
			, DCP_Processor

	UNION ALL
	SELECT	Forecast_Type				
			, Yr						
			, PeriodNo					
			, WeekOf					
			, Prod_Days					
			, DCP_Service				
			, DCP_Processor				
			, WO_CT						
			, No_Scheduled				
			, DCP_TIME					
			, DCP_ADMIN					
			, DCP_TOTAL_HRS				
			, DCP_TOTAL_STAFFING_NEEDS
	FROM #TBL_DATASVCS
) A
--where Forecast_Type = 'Current'
--	and DCP_Processor = 'DCP Management Team'
ORDER BY Forecast_Type				
		, Yr						
		, PeriodNo					
		, WeekOf	
*/
/*
DECLARE @PARM_STAFFING INT
SET @PARM_STAFFING = 9

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CHART'))
DROP TABLE #TBL_CHART;

CREATE TABLE #TBL_CHART
(
	WeekOf				DATETIME
	, DCP_TOTAL_HRS		DEC(10,2)
	, ACT_STAFFING_HRS	DEC(10,2)
)

INSERT INTO #TBL_CHART
	SELECT	DISTINCT WeekOf
			, SUM(DCP_TOTAL_HRS) OVER (ORDER BY WeekOf) AS DCP_TOTAL_HRS
			, SUM(ACT_STAFFING_HRS) OVER (ORDER BY WeekOf) AS ACT_STAFFING_HRS
	FROM
	(
		SELECT	WeekOf
				, SUM(DCP_TOTAL_HRS)  AS DCP_TOTAL_HRS
				, @PARM_STAFFING * (7.5 * Prod_Days) AS ACT_STAFFING_HRS
		FROM
		(
			SELECT	WeekOf
					, Prod_Days
					, CONVERT(DEC(10,1), ROUND((SUM(DCP_TIME) + SUM(DCP_ADMIN)) / 60, 1)) AS DCP_TOTAL_HRS
					, CONVERT(DEC(10,1), ROUND(SUM(@PARM_STAFFING * (7.5 * Prod_Days)), 1)) AS ACT_STAFFING_HRS
			FROM #TBL_FINAL T
			GROUP BY WeekOf
					, Prod_Days

			UNION ALL
			SELECT	WeekOf					
					, Prod_Days
					, DCP_TOTAL_HRS				
					, CONVERT(DEC(10,1), ROUND(@PARM_STAFFING * (7.5 * Prod_Days), 1)) AS ACT_STAFFING_HRS
			FROM #TBL_DATASVCS
		) A
		GROUP BY WeekOf
				, Prod_Days
	) X

SELECT T.* 
		, ((C.SLOPE * ROW_NUMBER() OVER (ORDER BY WeekOf)) + C.INTERCEPT) * .5 AS TEST_CT1			
FROM #TBL_CHART T
	CROSS JOIN
		(
			SELECT	SLOPE
					, (SumY - (SLOPE * SumX)) / SampleSize	AS INTERCEPT
			FROM
			(
				SELECT (SampleSize * SumXY - SumX * SumY) / (SampleSize * SumXX - POWER(SumX,2)) AS SLOPE
						, SampleSize
						, SumX
						, SumY
				FROM
				(
					SELECT	COUNT(*)				AS SampleSize
							, SUM(ROWNO)			AS SumX
							, SUM(TREND_HRS)			AS SumY
							, SUM(ROWNO * ROWNO)	AS SumXX
							, SUM(TREND_HRS * TREND_HRS)	AS SumYY
							, SUM(ROWNO * TREND_HRS)		AS SumXY
					FROM
					(
						SELECT	ROW_NUMBER() OVER (ORDER BY WeekOf) AS ROWNO
								, WeekOf
								, DCP_TOTAL_HRS - ACT_STAFFING_HRS AS TREND_HRS
						FROM #TBL_CHART
					) X
				) S
			) I
		) C
ORDER BY T.WeekOf	
*/