
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_OHS			VARCHAR(20)
DECLARE @PARM_Supervisor 	VARCHAR(20)
DECLARE @PARM_ResGroup		VARCHAR(20)
DECLARE	@PARM_STATE			VARCHAR(20)
DECLARE @PARM_GROUP			VARCHAR(20)

SET @PARM_START			= '12/17/2023'
SET @PARM_STOP			= '12/23/2023'
SET @PARM_OHS			= 'ALL'
SET @PARM_Supervisor	= 'ALL'
SET @PARM_STATE			= 'ALL'
SET @PARM_ResGroup		= 'ALL'
SET @PARM_GROUP			= 'ST'

SELECT	DISTINCT C.[Date]
		, SCH.WO_No
		, C.Supervisor_No
		, C.Supervisor
		, C.Res_No
		, C.Res_Name
		, C.Res_Group
		, SCH.Start_Time
		, SCH.Stop_Time
		, SCH.Break_Time
		, MIS_Reports.dbo.uf_NAV_TimeDuration(SCH.Start_Time, SCH.Stop_Time) AS Plan_Time
		, SCH.Start_Actual
		, SCH.Stop_Actual
		, MIS_Reports.dbo.uf_NAV_TimeDuration(SCH.Start_Actual, SCH.Stop_Actual) AS Plan_Time
		, SCH.Purpose
		, SCH.AA
		--, SCH.Units
		, U.Unit
		, U.Unit_Class
		, U.Unit_Description
		, SCH.Shift_Code
		, SCH.Panels
		, SCH.CUST_No
		, SCH.CUST_Name
		, SCH.Set_Code 
		, SCH.SvcAddr
		, SCH.SvcCity
		, SCH.SvcST
		, ST_DESCRIPTION
		, SCH.SvcZip
		, SCH.Break_Notes
		, SCH.Mileage
		, SCH.Screening_Start
		, SCH.Screening_Stop
		, MIS_Reports.dbo.uf_NAV_TimeDuration(SCH.Screening_Start, SCH.Screening_Stop) AS Screen_Time
		, SCH.TimesTBD
		, Req_Spanish
		, CASE WHEN @PARM_GROUP = 'OHS' THEN C.Res_Name
			WHEN @PARM_GROUP = 'UNIT' THEN U.Unit
			WHEN @PARM_GROUP = 'ST' THEN SCH.SvcST END AS GROUP_OPTION
FROM
(
	SELECT	DATEADD(d, D.date_index - 1, @PARM_START) AS [Date]
			, RES.Supervisor_No
			, RES.Supervisor
			, RES.Res_No
			, RES.Res_Name
			, RES.Res_Group
    FROM Nav_Reports.dbo.NAV_dateindex D	
		CROSS JOIN 
			(
				SELECT	SUP.No_ AS Supervisor_No
						, SUP.[Last Name] + ', ' + SUP.[First Name] AS Supervisor
						, R.No_ AS Res_No
						, R.Name AS Res_Name
						, R.[Resource Group No_] AS Res_Group
				FROM dbo.Examinetics$Resource R
					INNER JOIN dbo.Examinetics$Employee E 
							LEFT OUTER JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
						ON E.No_ = R.No_
				--where R.No_ = '102309'
			) RES

    WHERE DATEADD(d, D.date_index - 1, @PARM_START) <= @PARM_STOP
		--AND RES.Res_No IN (@PARM_OHS)
		--AND RES.Supervisor_No IN (@PARM_Supervisor)
		--AND (RES.Res_Group = @PARM_ResGroup OR @PARM_ResGroup = 'ALL')
) C
	LEFT OUTER JOIN
		(
			SELECT	RSE.No_																	AS Res_No
					, RSE.[Work Order No_]													AS WO_No
					, RSE.[Date]															AS RSE_Date
					, RSE.[Start Time]														AS Start_Time
					, RSE.[Stop Time]														AS Stop_Time
					, RSE.break_time														AS Break_Time
					, RSE.start_actual														AS Start_Actual
					, RSE.stop_actual														AS Stop_Actual
					, RSE.Purpose															AS Purpose
					, WOH.[Account Administrator]											AS AA
					--, Nav_Reports.dbo.NAV_WO_Units(RSE.[Work Order No_], RSE.[Shift Code])	AS Units
					, RSE.[Shift Code]														AS Shift_Code
					, WOH.[Customer No_]													AS CUST_No
					, WOH.[Customer Name]													AS CUST_Name
					, CUST.set_code															AS Set_Code
					, WOH.[Service Address]													AS SvcAddr
					, WOH.[Service City]													AS SvcCity
					, WOH.[Service State]													AS SvcST
					, ST.[State_Description]												AS ST_DESCRIPTION
					, WOH.[Service Post Code]												AS SvcZip
					, Nav_Reports.dbo.NAV_WO_Panels(WOH.No_)								AS Panels
					, WOH.[Final Screening Times TBD]										AS TimesTBD
					, RSE.break_notes														AS Break_Notes
					, RSE.mileage															AS Mileage
					, RSE.Screening_Start													AS Screening_Start
					, RSE.Screening_Stop													AS Screening_Stop
					, DATEDIFF(minute, RSE.[Screening_Start], RSE.[Screening_Stop])			AS Screen_Time
					, WOH.Req_Spanish														AS Req_Spanish
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RSE.[Work Order No_]
				INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = WOH.[Customer No_]
				INNER JOIN dbo.[Examinetics$State_PerDiem] ST ON ST.[State] = WOH.[Service State]
			WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
				AND RSE.Type = 1
				AND (WOH.[Service State] = @PARM_STATE OR @PARM_STATE = 'ALL')
	) SCH ON SCH.RSE_Date = C.[Date]
		AND SCH.Res_No = C.Res_No

	LEFT OUTER JOIN
		(
			SELECT	DISTINCT O.WO_No
					, O.OHS_ID
					, U.Unit
					, U.Unit_Class
					, U.Unit_Description
			FROM
			( 
				SELECT	[Work Order No_] AS WO_No
						, No_ AS OHS_ID
						, [Shift Code] AS SHIFT_CODE
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 1
					AND No_ <> ''
			) O
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, No_ AS Unit
								, Class AS Unit_Class
								, Description AS Unit_Description
								, [Shift Code] AS SHIFT_CODE
						FROM dbo.[Examinetics$Resource Schedule Entry]
						WHERE Type = 2
							AND No_ <> ''
					) U ON U.WO_No = O.WO_No
						AND U.SHIFT_CODE = O.SHIFT_CODE
		) U ON U.WO_No = SCH.WO_No
			AND U.OHS_ID = SCH.Res_No
--WHERE SCH.WO_No IS NOT NULL
ORDER BY CASE WHEN @PARM_GROUP = 'OHS' THEN C.Res_Name
			WHEN @PARM_GROUP = 'UNIT' THEN U.Unit
			WHEN @PARM_GROUP = 'ST' THEN SCH.SvcST END
		, C.Supervisor
		, C.Res_Name
		, C.[Date]
		, SCH.Start_Time