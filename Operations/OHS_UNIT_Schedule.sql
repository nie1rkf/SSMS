
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_OHS		VARCHAR(25)
DECLARE @PARM_GROUP		VARCHAR(25)
DECLARE @PARM_ResGroup	VARCHAR(25)
DECLARE @PARM_STATE		VARCHAR(5)

SET @PARM_START = '6/24/2018'
SET @PARM_STOP = '6/30/2018'
SET @PARM_OHS = '101390'
SET @PARM_ResGroup = 'ALL'
SET @PARM_GROUP = 'OHS'


SELECT	DISTINCT C.[Date]
		, SCH.WO_No
		, C.Res_No
		, C.Res_Name
		, C.Res_Group
		, SCH.Start_Time
		, SCH.Stop_Time
		, SCH.Break_Time
		, Plan_Time
		, SCH.Start_Actual
		, SCH.Stop_Actual
		, Actual_Time
		, SCH.Purpose
		, SCH.AA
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
		, SCH.Screen_Time
		, SCH.TimesTBD
		, Req_Spanish
		, CASE WHEN @PARM_GROUP = 'OHS' THEN C.Res_Name
			WHEN @PARM_GROUP = 'UNIT' THEN U.Unit
			WHEN @PARM_GROUP = 'ST' THEN SCH.SvcST END AS GROUP_OPTION
FROM
(

	SELECT	DATEADD(d, D.date_index - 1, @PARM_START) AS [Date]
			, RES.No_ AS Res_No
			, RES.Name AS Res_Name
			, RES.[Resource Group No_] AS Res_Group
    FROM Nav_Reports.dbo.NAV_dateindex D
		CROSS JOIN dbo.Examinetics$Resource RES
    WHERE DATEADD(d, D.date_index - 1, @PARM_START) <= @PARM_STOP
		AND RES.Blocked = 0
		AND (RES.No_ = @PARM_OHS OR @PARM_OHS = '')
) C
	LEFT OUTER JOIN
		(
			SELECT	RSE.No_																	AS Res_No
					, RSE.[Work Order No_]													AS WO_No
					, RSE.[Date]															AS RSE_Date
					, RSE.[Start Time]														AS Start_Time
					, RSE.[Stop Time]														AS Stop_Time
					, CASE WHEN RSE.[Stop Time] < RSE.[Start Time]
						THEN DATEDIFF(MINUTE, RSE.[Start Time], '1754-01-02 00:00:00.000')
							+ DATEDIFF(MINUTE, '1754-01-01 00:00:00.000', RSE.[Stop Time])
						ELSE DATEDIFF(MINUTE, RSE.[Start Time], RSE.[Stop Time]) END		AS Plan_Time
					, RSE.break_time														AS Break_Time
					, RSE.start_actual														AS Start_Actual
					, RSE.stop_actual														AS Stop_Actual
					--, DATEDIFF(MINUTE, RSE.start_actual, RSE.stop_actual)					AS Actual_Time
					, CASE WHEN RSE.stop_actual < RSE.start_actual
						THEN DATEDIFF(MINUTE, RSE.start_actual, '1754-01-02 00:00:00.000')
							+ DATEDIFF(MINUTE, '1754-01-01 00:00:00.000', RSE.stop_actual)
						ELSE DATEDIFF(MINUTE, RSE.start_actual, RSE.stop_actual) END		AS Actual_Time
					, RSE.Purpose															AS Purpose
					, WOH.[Account Administrator]											AS AA
					, RSE.[Shift Code]														AS Shift_Code
					, WOH.[Customer No_]													AS CUST_No
					, WOH.[Customer Name]													AS CUST_Name
					, CUST.set_code															AS Set_Code
					, WOH.[Service Address]													AS SvcAddr
					, WOH.[Service City]													AS SvcCity
					, WOH.[Service State]													AS SvcST
					, S.[State_Description]													AS ST_DESCRIPTION
					, WOH.[Service Post Code]												AS SvcZip
					, Nav_Reports.dbo.NAV_WO_Panels(WOH.No_)								AS Panels
					, WOH.[Final Screening Times TBD]										AS TimesTBD
					, RSE.break_notes														AS Break_Notes
					, RSE.mileage															AS Mileage
					, RSE.Screening_Start													AS Screening_Start
					, RSE.Screening_Stop													AS Screening_Stop
					, CASE WHEN RSE.[Screening_Stop] < RSE.[Screening_Start]
						THEN DATEDIFF(MINUTE, RSE.[Screening_Start], '1754-01-02 00:00:00.000')
							+ DATEDIFF(MINUTE, '1754-01-01 00:00:00.000', RSE.[Screening_Stop])
						ELSE DATEDIFF(MINUTE, RSE.[Screening_Start], RSE.[Screening_Stop]) END	AS Screen_Time
					, WOH.Req_Spanish														AS Req_Spanish
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = WOH.[Customer No_]
				INNER JOIN dbo.[Examinetics$State_PerDiem] S ON S.[State] = WOH.[Service State]

			WHERE WOH.[Status] NOT IN ('LOST', 'CANCELLED', 'OPEN')
				AND WOH.Lost = 0
				AND WOH.Cancelled = 0
				AND RSE.Type = 1
				--AND RSE.No_ <> ''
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
				WHERE Type IN (1)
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
						WHERE Type IN (2)
							AND No_ <> ''
					) U ON U.WO_No = O.WO_No
						AND U.SHIFT_CODE = O.SHIFT_CODE
		) U ON U.WO_No = SCH.WO_No
			AND U.OHS_ID = SCH.Res_No
WHERE (@PARM_ResGroup = C.Res_Group OR @PARM_ResGroup = 'ALL')
	AND SCH.WO_No IS NOT NULL
	AND (SCH.SvcST = @PARM_STATE OR @PARM_STATE IS NULL)
ORDER BY CASE WHEN @PARM_GROUP = 'OHS' THEN C.Res_Name
			WHEN @PARM_GROUP = 'UNIT' THEN U.Unit
			WHEN @PARM_GROUP = 'ST' THEN SCH.SvcST END
		, C.Res_Name
		, C.[Date]
		, SCH.Start_Time