DECLARE @PARM_STOP_INTERNAL DATETIME
DECLARE @DATE_INTERVAL		INT
DECLARE @PAID_BREAK			DEC(10,2)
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
SET @BATCH_ENTITY		= 2.00	-- Time for each Entity in a Batch
SET @ADMIN_MMP_RECORD	= (@ADMIN_RECORD * 2.00) -- 2.00 per Participant
SET @ADMIN_ADP_RECORD	= (@ADMIN_RECORD * 0.50) -- 1.00 per Participant
SET @ADMIN_MMP_WO		= 80.00	-- Run Rules (5.00) + Generate Reports (15.00) + Mailing (60.00) per MMP WO
SET @ADMIN_ADP_WO		= 15.00	-- Run Rules (5.00) + Generate Reports (10.00) per Audio WO

SET @BATCH_MMP_PREP		= 0.50	-- Time to alphabetize and sort per Test Record - MMP Only - Excluding Questionnaires (7/8/2016 - Per S. Few, takes 1.875 mins (30 mins / 16 tests))


SET @KEY_BLOOD			= 0.50 	-- Key Per Record
SET @KEY_CVISIT			= 0.50	-- Key Per Record	(7/8/2016 - Per S. Few, takes 0.8125 mins (13 mins / 16 tests))
SET @KEY_ECG			= 0.50	-- Key Per Record
SET @KEY_ILOX			= 0.50	-- Key Per Record
SET @KEY_RESPFIT		= 0.50	-- Key Per Record	(7/8/2016 - Per S. Few, takes 1.625 mins (26 mins / 16 tests))
SET @KEY_SPIRO			= 0.67	-- Key Per Record
SET @KEY_URINE			= 0.75	-- Key Per Record
SET @KEY_XRAY			= 0.50	-- Key Per Record
SET @KEY_VISION			= 1.00	-- Key Per Record

SET @KEY_QCS_CODES		= 0.50	-- Per Record
SET @KEY_PANELS			= 0.50	-- Per Record

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ALLOWANCES'))
DROP TABLE #TBL_ALLOWANCES;

CREATE TABLE #TBL_ALLOWANCES
(
	Service_Type	VARCHAR(20)
	, Test_Category	VARCHAR(20)
	, Parameter		VARCHAR(20)
	, Description	VARCHAR(50)
	, Allowance		DEC(10,2)
)

INSERT INTO #TBL_ALLOWANCES
	VALUES 	('AUDIO', 'CVISIT', '@IMPORT_CVISIT', 'Import Per Batch', 5.00 )
			, ('AUDIO', 'EXM_Clearance', '@RESPCLR', 'Per Record', 0.67 )
			, ('AUDIO', 'HEARING', '@IMPORT_AUDIO', 'Import Per Batch', 7.00 )
			, ('AUDIO', 'QUESTIONNAIRE', '@IMPORT_QUEST', 'Import Per Batch', 0.00 )
			, ('AUDIO', 'RESPFIT', '@IMPORT_RESPFIT', 'Import Per Batch', 7.00 )
			, ('AUDIO', 'SPIROMETRY', '@IMPORT_SPIRO', 'Import Per Batch', 5.00 )
			, ('AUDIO', 'VISION', '@IMPORT_VISION', 'Import Per Batch', 7.00 )
			, ('COTTON DUST', 'HEARING', '@IMPORT_AUDIO', 'Import Per Batch', 7.00 )
			, ('COTTON DUST', 'QUESTIONNAIRE', '@IMPORT_QUEST', 'Import Per Batch', 0.00 )
			, ('DATASVCS', 'HEARING', '@KEY_AUDIO', 'Key Per Record', 0.50 )
			, ('DATASVCS', 'QUESTIONNAIRE', '@KEY_QUEST', 'Key Per Record', 1.00 )
			, ('MMP', 'BLOODRESULT', '@IMPORT_BLOOD', 'Import Per Batch', 5.00 )
			, ('MMP', 'CVISIT', '@IMPORT_CVISIT', 'Import Per Batch', 5.00 )
			, ('MMP', 'ECG', '@IMPORT_ECG', 'Import Per Batch', 5.00 )
			, ('MMP', 'EXM_Clearance', '@RESPCLR', 'Per Record', 0.67 )
			, ('MMP', 'HEARING', '@IMPORT_AUDIO', 'Import Per Batch', 7.00 )
			, ('MMP', 'ILOX', '@IMPORT_ILOX', 'Import Per Batch', 5.00 )
			, ('MMP', 'QUESTIONNAIRE', '@IMPORT_QUEST', 'Import Per Batch', 10.00 )
			, ('MMP', 'RESPFIT', '@IMPORT_RESPFIT', 'Import Per Batch', 7.00 )
			, ('MMP', 'SPIROMETRY', '@IMPORT_SPIRO', 'Import Per Batch', 5.00 )
			, ('MMP', 'URINERESULT', '@IMPORT_URINE', 'Import Per Batch', 5.00 )
			, ('MMP', 'VISION', '@IMPORT_VISION', 'Import Per Batch', 7.00 )
			, ('MMP', 'XRAY', '@IMPORT_XRAY', 'Import Per Batch', 5.00 )
			, ('XRAY', 'BLOODRESULT', '@IMPORT_BLOOD', 'Import Per Batch', 5.00 )
			, ('XRAY', 'CVISIT', '@IMPORT_CVISIT', 'Import Per Batch', 5.00 )
			, ('XRAY', 'EXM_Clearance', '@RESPCLR', 'Per Record', 0.67 )
			, ('XRAY', 'HEARING', '@IMPORT_AUDIO', 'Import Per Batch', 7.00 )
			, ('XRAY', 'ILOX', '@IMPORT_ILOX', 'Import Per Batch', 5.00 )
			, ('XRAY', 'IMMUNIZATION', '@IMPORT_IMMUNIZATION', 'Import Per Batch', 0.00 )
			, ('XRAY', 'QUESTIONNAIRE', '@IMPORT_QUEST', 'Import Per Batch', 10.00 )
			, ('XRAY', 'RESPFIT', '@IMPORT_RESPFIT', 'Import Per Batch', 7.00 )
			, ('XRAY', 'SPIROMETRY', '@IMPORT_SPIRO', 'Import Per Batch', 5.00 )
			, ('XRAY', 'URINERESULT', '@IMPORT_URINE', 'Import Per Batch', 5.00 )
			, ('XRAY', 'VISION', '@IMPORT_VISION', 'Import Per Batch', 7.00 )
/*
--SELECT	Service_Type
--		, COUNT(DISTINCT WO_No) AS WO_CT
--		, CONVERT(DEC(10,1), ROUND(SUM(TotalTime) / 60, 1)) AS TotalTime
SELECT	WO_No
		, WO_Status
		, Service_Date
		, Service_Type

, SUM(COALESCE([BLOODRESULT], 0))	AS [BLOODRESULT]
, SUM(COALESCE([BLOODRESULT_T], 0))		AS [BLOODRESULT_T]
, SUM(COALESCE([CVISIT], 0))		AS [CVISIT]
, SUM(COALESCE([CVISIT_T], 0))			AS [CVISITv]
, SUM(COALESCE([ECG], 0))			AS [ECG]
, SUM(COALESCE([ECG_T], 0))				AS [ECG_T]
, SUM(COALESCE([EXM_Clearance], 0))	AS [EXM_Clearance]
, SUM(COALESCE([EXM_Clearance_T], 0))	AS [EXM_Clearance_T]
, SUM(COALESCE([HEARING], 0))		AS [HEARING]
, SUM(COALESCE([HEARING_T], 0))			AS [HEARING_T]
, SUM(COALESCE([ILOX], 0))			AS [ILOX]
, SUM(COALESCE([ILOX_T], 0))			AS [ILOX_T]
, SUM(COALESCE([QUESTIONNAIRE], 0))	AS [QUESTIONNAIRE]
, SUM(COALESCE([QUESTIONNAIRE_T], 0))	AS [QUESTIONNAIRE_T]
, SUM(COALESCE([RESPFIT], 0))		AS [RESPFIT]
, SUM(COALESCE([RESPFIT_T], 0))			AS [RESPFIT_T]
, SUM(COALESCE([SPIROMETRY], 0))	AS [SPIROMETRY]
, SUM(COALESCE([SPIROMETRY_T], 0))		AS [SPIROMETRY_T]
, SUM(COALESCE([URINERESULT], 0))	AS [URINERESULT]
, SUM(COALESCE([URINERESULT_T], 0))		AS [URINERESULT_T]
, SUM(COALESCE([VISION], 0))		AS [VISION]
, SUM(COALESCE([VISION_T], 0))			AS [VISION_T]

FROM
(
*/

SELECT	Yr
		, Period
		, WeekOf
		, Service_Type
		, CASE WHEN Service_Type IN ('AUDIO', 'COTTON DUST') THEN
				CASE WHEN Test_Category IN ('QUESTIONNAIRE', 'HEARING', 'EXM_Clearance', 'VISION', 'CVISIT') THEN 'AUDIO'  ELSE Test_Category END ELSE Service_Type END AS Test_Category
		, COUNT(DISTINCT WO_No) AS WO_CT
		, SUM(No_Scheduled) AS No_Scheduled
		, CONVERT(DEC(10,1), ROUND(SUM(TotalTime) / 60, 1)) AS Total_Hrs
FROM
(
	SELECT	WOH.No_ AS WO_No
			, S.WO_Status
			, D.AccountingPeriodYear AS Yr
			, D.AccountingPeriodNumber AS Period
			, D.WeekOf
			, S.Service_Date
			, WOH.service_type AS Service_Type
			, WOL.Test_Category
			, WOL.No_Scheduled
			, CASE	WHEN A.Description = 'Import Per Batch' 
					THEN A.Allowance + @BATCH_ENTITY + (WOL.No_Scheduled * @ADMIN_ADP_RECORD)
						+ CASE WHEN WOH.service_type IN ('MMP', 'XRAY') THEN (WOL.No_Scheduled * (@ADMIN_MMP_RECORD + @BATCH_MMP_PREP)) ELSE 0 /*(WOL.No_Scheduled * @ADMIN_ADP_RECORD)*/ END 
					ELSE (WOL.No_Scheduled * A.Allowance) + @BATCH_ENTITY + (WOL.No_Scheduled * @ADMIN_RECORD)
						+ CASE WHEN WOH.service_type IN ('DATASVCS') THEN 2.50 ELSE 0 END END AS TotalTime
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S 
				INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			ON S.WO_No = WOH.No_
		INNER JOIN
			(
				SELECT	WO_No
						, Test_Category
						, CONVERT(INT, SUM(No_Scheduled)) AS No_Scheduled
				FROM
				(
					SELECT	DISTINCT W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, W.[No_ Scheduled]	AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.[No_ Scheduled] > 0 
						AND W.[No_ Serviced] = 0 
						AND W.TYPE = 'PANEL'
						AND T.dp_table <> ''
						--AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

					UNION ALL
					SELECT	DISTINCT W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, W.[No_ Scheduled]	AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0 
						AND W.[No_ Serviced] = 0
						AND W.TYPE = 'TEST'
						AND T.dp_table <> ''
						--AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')
				) A
				GROUP BY WO_No
						, Test_Category
			) WOL ON WOL.WO_No = WOH.No_
		LEFT OUTER JOIN #TBL_ALLOWANCES A ON A.Service_Type = WOH.service_type COLLATE Latin1_General_100_CI_AS
									AND A.Test_Category = WOL.Test_Category COLLATE Latin1_General_100_CI_AS

	WHERE S.Service_Date BETWEEN '10/18/2020' AND '10/24/2020'
		AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED')
		AND WOH.service_type NOT IN ('PROSVCS', 'COVID')
) X
GROUP BY Yr
		, Period
		, WeekOf
		, Service_Type
		, CASE WHEN Service_Type IN ('AUDIO', 'COTTON DUST') THEN
				CASE WHEN Test_Category IN ('QUESTIONNAIRE', 'HEARING', 'EXM_Clearance', 'VISION', 'CVISIT') THEN 'AUDIO'  ELSE Test_Category END ELSE Service_Type END

	--AND WOH.service_type = 'AUDIO'
	--ORDER BY WOH.No_

SELECT DATEPART(WEEKDAY, CONVERT(DATE, GETDATE()))
/*
) X
PIVOT (SUM(No_Scheduled) FOR Test_Category IN (
 [BLOODRESULT]
, [CVISIT]
, [ECG]
, [EXM_Clearance]
, [HEARING]
, [ILOX]
, [QUESTIONNAIRE]
, [RESPFIT]
, [SPIROMETRY]
, [URINERESULT]
, [VISION]
)) P
PIVOT (SUM(TotalTime) FOR Time_Test_Category IN (
 [BLOODRESULT_T]
, [CVISIT_T]
, [ECG_T]
, [EXM_Clearance_T]
, [HEARING_T]
, [ILOX_T]
, [QUESTIONNAIRE_T]
, [RESPFIT_T]
, [SPIROMETRY_T]
, [URINERESULT_T]
, [VISION_T]
)) P1
GROUP BY WO_No
		, WO_Status
		, Service_Date
		, Service_Type
----ORDER BY WO_No
--group by Service_Type
--ORDER BY Service_Type

*/