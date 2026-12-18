USE [DataPipe_PROD]
GO

	DECLARE @PARM_START DATETIME
	DECLARE @PARM_STOP DATETIME
	SET @PARM_START = ( SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2019 AND CurrentBaseStateID NOT IN (33, 34, 63, 81))
	SET @PARM_STOP  = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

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

	--SELECT	DISTINCT  Yr
	--		--, PeriodNo
	--		--, WeekOf
	--		--, Prod_Days
	--		--, Service_Type
			--, NULL AS DCP_Service
			--, Test_Category
			--, WO_No
			--, No_Scheduled
			--, COALESCE(CASE Test_Category
			--	WHEN 'BLOODRESULT'		THEN (@MSD_BLOOD	* @IMPORT_BLOOD)	+ (@MSD_BLOOD	* @BATCH_ENTITY)
			--	WHEN 'CVISIT'			THEN (1.0			* @IMPORT_CVISIT)	+ (@MSD_CVISIT 	* @BATCH_ENTITY)
			--	WHEN 'ECG'				THEN (1.0			* @IMPORT_ECG)		+ (@MSD_ECG		* @BATCH_ENTITY)
			--	WHEN 'HEARING'			THEN (@MSD_HEARING	* @IMPORT_AUDIO)	+ (@MSD_HEARING	* @BATCH_ENTITY)
			--	WHEN 'ILOX'				THEN (1.0			* @IMPORT_ILOX)		+ (@MSD_ILOX	* @BATCH_ENTITY)
			--	WHEN 'QUESTIONNAIRE'	THEN (@MSD_QUEST	* @IMPORT_QUEST)	+ (@MSD_QUEST	* @BATCH_ENTITY)
			--	WHEN 'RESPFIT'			THEN (@MSD_RESPFIT	* @IMPORT_RESPFIT)	+ (@MSD_RESPFIT	* @BATCH_ENTITY)
			--	WHEN 'SPIROMETRY'		THEN (1.0			* @IMPORT_SPIRO)	+ (@MSD_SPIRO	* @BATCH_ENTITY)
			--	WHEN 'URINERESULT'		THEN (1.0			* @IMPORT_URINE)	+ (@MSD_URINE	* @BATCH_ENTITY)
			--	WHEN 'VISION'			THEN (1.0			* @IMPORT_VISION)	+ (@MSD_VISION 	* @BATCH_ENTITY)
			--	WHEN 'XRAY'				THEN (1.0			* @IMPORT_XRAY)		+ (@MSD_XRAY	* @BATCH_ENTITY)
			--	END, 0) AS DCP_TIME
			--, CASE WHEN  Service_Type IN ('AUDIO', 'COTTON DUST') THEN (No_Scheduled * @ADMIN_ADP_RECORD) + @ADMIN_ADP_WO
			--		WHEN  Service_Type IN ('MMP', 'XRAY') THEN (No_Scheduled * @ADMIN_MMP_RECORD) + @ADMIN_MMP_WO + (No_Scheduled * @BATCH_MMP_PREP) END AS DCP_ADMIN
SELECT *
			, CASE	WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN 'Operations'
					ELSE DCP_Processor END AS DCP_Processor

	FROM
	(

		SELECT	DISTINCT T.Yr
				, T.PeriodNo
				, T.WeekOf
				, T.Prod_Days
				, T.Test_Category
				, T.No_Scheduled
				, CASE	WHEN (CHARINDEX('Partial', T.DATAPACK_STATUS) > 0 OR T.DATAPACK_STATUS = 'Not Received') AND T.BATCH_CT > 0 AND COALESCE(T.BaseStateID, 0) <> 33 
							AND T.DCP_Processor = 'DCP Management Team' THEN 'Missing DataPack from Field'
						WHEN (T.WRE_AND_SUCH = 0 AND COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type NOT IN ('DATASVCS', 'PROSVCS'))
							OR (COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type = 'COTTON DUST') THEN 'No UPLOAD from Field'
						WHEN COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type IN ('DATASVCS', 'PROSVCS')  THEN 'No BATCH created for DATASVCS WO'
						ELSE T.BaseStateName END AS StateName
				, T.BaseStateID
				, T.DCP_Processor
				, T.WO_No
				, T.CSC
				, T.Service_type							
				, T.Reported							
				, T.Service_Date AS Service_End_Date		
				, T.DATAPACK_STATUS
				, T.BATCH_CT
		FROM 
		(
			SELECT	DISTINCT WOH.No_ COLLATE Latin1_General_100_CI_AS AS WO_No
					, WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS AS CSC
					, WOH.Reported
					, D.AccountingPeriodYear AS Yr
					, D.AccountingPeriodNumber AS PeriodNo
					, D.WeekOf
					, S.Service_Date
					, WOH.service_type AS Service_Type
					, P.Prod_Days
					, WOL.Test_Category
					, WOL.No_Scheduled
					, COALESCE(DCP.BATCH_CT, 0) AS BATCH_CT
					, COALESCE(WRE.Test_No, 0) AS WRE_AND_SUCH
					, CASE	WHEN DCP.BATCH_CT = 0 OR DCP.RECEIVED_CT = 0 THEN 'Not Received'
							WHEN DCP.BATCH_CT <> DCP.RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), DCP.RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), DCP.BATCH_CT) + ')'
							ELSE '' END AS DATAPACK_STATUS
					, BS.BaseStateID
					, BS.BaseStateName
					, COALESCE(BS.DCP_Processor, 'Not Assigned') AS DCP_Processor
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
				INNER JOIN
					(
						SELECT	WeekOf
								, 5 - SUM(MIS_Reports.dbo.uf_NAV_DateHoliday(FullDate, 0)) AS Prod_Days
						FROM MIS_Reports.dbo.Tableau_DimDate
						GROUP BY WeekOf
					) P ON P.WeekOf = D.WeekOf
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] OCC ON OCC.[Work Order No_] = WOH.No_
				INNER JOIN
					(
						SELECT	DISTINCT WO_No
								, Test_Category
								, CONVERT(INT, No_Scheduled) AS No_Scheduled
						FROM
						(
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS Test_Category
									, W.[No_ Scheduled] AS No_Scheduled
									, T.NAME
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE  W.[No_ Scheduled] > 0
								AND W.TYPE = 'PANEL'
								AND T.dp_table <> ''-- IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'QUESTIONNAIRE')

							UNION ALL
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS Test_Category
									, W.[No_ Scheduled] AS No_Scheduled
									, T.NAME
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
							WHERE W.[No_ Scheduled] > 0
								AND W.TYPE = 'TEST'
								AND T.dp_table <> ''-- IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'QUESTIONNAIRE')
						) A
					) WOL ON WOL.WO_No = WOH.No_
				LEFT OUTER JOIN 
					(	
						SELECT	[Work Order No_] AS WO_No
								, COUNT(No_) AS Test_No
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
						WHERE No_ IN ('5031', '5033', '5070', '5071', '5072', '5073', '5074', '5075', '5076') 
						GROUP BY [Work Order No_] 
					) WRE ON WRE.WO_No = WOH.No_
				INNER JOIN dbo.BATCH B 
					INNER JOIN
						(
							SELECT	WO_No
									, BATCH_ID
									, COUNT(BATCH_ID) AS BATCH_CT
									, SUM(CASE WHEN Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END) AS RECEIVED_CT
							FROM dbo.BATCH 
							GROUP BY WO_No
									, BATCH_ID
						) DCP ON DCP.WO_No = B.WO_No
							AND DCP.BATCH_ID = B.BATCH_ID
					INNER JOIN 
						(	
							SELECT	WO_No
									, BATCH_ID
									, CurrentBaseStateID AS BaseStateID
									, BaseStateName
									, DCP_Processor
							FROM
							(	
								SELECT DISTINCT B.WO_No
										, B.BATCH_ID
										, E.CurrentBaseStateID
										, BS.Name AS BaseStateName
										, UA.DisplayName AS DCP_Processor
										, ROW_NUMBER() OVER (PARTITION BY B.WO_No, B.BATCH_ID ORDER BY BS.State_Comparison_Weight) AS ROWNO
								FROM DataPipe_PROD.dbo.BATCH B
									INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
																				AND E.Table_Ref = 'BATCH'
									INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
									INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
							) X
							WHERE ROWNO = 1
						) BS ON BS.WO_No = B.WO_No COLLATE Latin1_General_100_CI_AS
							AND BS.BATCH_ID = B.BATCH_ID
					ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'REQUESTED')
				AND NOT (S.WO_Status = 'CLOSED' AND BS.BaseStateID = 33)
				AND NOT (S.WO_Status = 'CLOSED' AND COALESCE(WOL.No_Scheduled, 0) = 0)
				AND OCC.No_ <> 'OCCUSCAN'
				AND WOH.No_ IN ('552856')
		) T
	) X
	--WHERE CASE	WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN 'Operations'
	--				ELSE DCP_Processor END IN ('DCP Management Team') --, 'Operations')
	--	AND BaseStateID = 2
	--	AND NOT (StateName = 'No BATCH created for DATASVCS WO' AND X.Reported = 1)
	--		AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') AND StateName = 'Missing DataPack from Field' 
	--					AND Service_End_Date > DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))))
	--		AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') AND StateName = 'No UPLOAD from Field' AND Service_End_Date >= CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	ORDER BY WO_No

	--SELECT * FROM EXM_NAVISION.dbo.Examinetics$test WHERE test_no = '5036'
	
	--UPDATE EXM_NAVISION.dbo.Examinetics$test SET dp_table = 'HEARING' WHERE test_no = '5036'

--	SELECT * FROM DBO.BATCH WHERE WO_No = '552751'
--	SELECT * FROM dbo.EXMFLW_Entities WHERE Batch_ID IN (SELECT Batch_ID FROM DBO.BATCH WHERE WO_No = '552856')

--		INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID)
--		VALUES(841049, 1285)

--SELECT * FROM DBO.EXMFLW_FlowStates WHERE BaseStateID = 33 AND BaseWorkflowID = 20