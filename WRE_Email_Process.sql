DECLARE @PARM_DATE	DATETIME

SET @PARM_DATE		= '5/27/2019' --CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

--=====================================================================================================================
-- Create temp table for the Report-To and Site Contact information
--=====================================================================================================================
IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	ORG2_ID					VARCHAR(20)
	, ORG9_ID				VARCHAR(20)
	, Report_To_Send		INT
	, Contact_No			VARCHAR(20)
	, Site_EMail			VARCHAR(256)
	, ReportTo_EMail		VARCHAR(256)
	, Pending_STS_Retest	INT
	, Pending_REC_Retest	INT
	, Pending_Quest			INT
	, Pending_Addition_Info	INT
)

INSERT INTO #TBL_TEMP
	SELECT	R.ORG2_ID					
			, R.ORG9_ID
			, R.Report_To_Send
			, R.Contact_No			
			, S.Site_EMail
			, R.ReportTo_EMail			
			, R.Pending_STS_Retest	
			, R.Pending_REC_Retest	
			, R.Pending_Quest			
			, R.Pending_Addition_Info
	FROM
	(
		SELECT	WRE.ORG2_ID
				, WRE.ORG9_ID
				, WRE.Report_To_Send
				, COALESCE(NULLIF(CON.No_, ''), '') AS Contact_No
				, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS ReportTo_EMail
				, SUM(WRE.Pending_STS_Retest)		AS Pending_STS_Retest
				, SUM(WRE.Pending_REC_Retest)		AS Pending_REC_Retest
				, SUM(WRE.Pending_Quest)			AS Pending_Quest
				, SUM(WRE.Pending_Addition_Info)	AS Pending_Addition_Info
		FROM dbo.EXM_WRE_Scheduling WRE
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Report-To Contact No_]
																	AND CON.Inactive = 0
					ON CUS.No_ = WRE.ORG9_ID COLLATE Latin1_General_100_CI_AS
					AND CUS.Inactive = 0
					AND CUS.[Report-To Contact No_] < > ''
		WHERE WRE.Execution_Date = @PARM_DATE
			AND WRE.Report_To_Send <> 0
		GROUP BY WRE.ORG2_ID
				, WRE.ORG9_ID
				, WRE.Report_To_Send
				, COALESCE(NULLIF(CON.No_, ''), '')
				, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))
	) R
	FULL OUTER JOIN
		(
			SELECT	DISTINCT WRE.ORG2_ID
					, WRE.ORG9_ID
					, COALESCE(NULLIF(CON.No_, ''), '') AS Contact_No
					, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS Site_EMail
			FROM dbo.EXM_WRE_Scheduling WRE
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
																		AND CON.Inactive = 0
						ON CUS.No_ = WRE.ORG9_ID COLLATE Latin1_General_100_CI_AS
						AND CUS.Inactive = 0
						AND CUS.[Site Contact No_] < > ''
			WHERE WRE.Execution_Date = @PARM_DATE
				AND WRE.Report_To_Send <> 0
		) S ON S.ORG2_ID = R.ORG2_ID
			AND S.ORG9_ID = R.ORG9_ID

	SELECT * FROM #TBL_TEMP
--=====================================================================================================================

--=====================================================================================================================
-- Create query to insert the records into XMReportPortal_PROD.dbo.EXM_ScheduledReport table
-- Include Parameters for the report on XM Portal so ReportParams can be created
--=====================================================================================================================
--INSERT INTO [XMReportPortal_PROD].[dbo].[EXM_ScheduledReport]
--			(ReportParams, ReportID, ScheduledByUserID, ScheduledDate, GeneratedFileName, Email1, Email2, Email3, Email4, SendEmail)
	SELECT	'ReportParams' AS ReportParams		-- Jason to generate??
			, 807 AS Report_ID					-- AU0020_Shift_FollowupReport_Portal - Shift Followup Report (Basic)
			, 'ScheduledByUserID' AS ScheduledByUserID -- Who's ID to use??
			, GETDATE() AS ScheduledDate
			, 'GeneratedFileName' AS GeneratedFileName	-- What generates the filename string???
			, Site_EMail AS Email1
			, CASE WHEN Site_EMail = ReportTo_EMail THEN '' ELSE ReportTo_EMail END AS Email2
			, ''	AS Email3
			, ''	AS Email4
			, 1		AS SendEmail

			-- Parameters below for the ReportParams file to generate the string
			, ORG2_ID	AS PARM_CLIENTID
			, ORG9_ID	AS PARM_FACILITYID
			, DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0) AS PARM_START
			, DATEADD(WEEK, -2, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE))) AS PARM_STOP
			, 'PENDING' AS PARM_STATUS
			, 2			AS PARM_SHIFTS
			
			-- Report_To_Send - This will determent the type of letter of communication to send to the client 
			-- 1 = First time PENDING, 2 = Repeat every 30 days PENDING, 3 = All PENDING has been completed
			, Report_To_Send	
	FROM #TBL_TEMP
	WHERE NULLIF(Site_EMail, '') IS NOT NULL
		AND NULLIF(ReportTo_EMail, '') IS NOT NULL
/*
--=====================================================================================================================
-- Create query for report to show the locatons with either a missing Site_EMail or ReportTo_EMail
-- This list can be followed upon by the Navision support group
--=====================================================================================================================
SELECT	S.ORG2_ID					
		, O2.ORG_NAME AS ORG2_NAME
		, S.ORG9_ID				
		, O9.ORG_NAME AS ORG9_NAME
		, S.Site_EMail 
		, S.ReportTo_EMail
		, S.Pending_STS_Retest	
		, S.Pending_REC_Retest	
		, S.Pending_Quest			
		, S.Pending_Addition_Info	
FROM #TBL_TEMP S
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = S.ORG2_ID
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = S.ORG9_ID
WHERE NULLIF(S.Site_EMail, '') IS NULL
	OR NULLIF(S.ReportTo_EMail, '') IS NULL
ORDER BY O2.ORG_NAME
		, O9.ORG_NAME

*/


--select distinct org2_id, O2.ORG_NAME
--FROM dbo.EXM_WRE_Scheduling s
--	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = S.ORG2_ID
--where Report_To_Send <> 0
--order by O2.ORG_NAME
