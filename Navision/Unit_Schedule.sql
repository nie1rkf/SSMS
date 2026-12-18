--modified 8-13-09 MSCHREINER to include closed WO's    #18407
-- modified 12-07-09 MSCHREINER To allow open WO's 232082
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_Unit		VARCHAR(20)
DECLARE @PARM_ResGroup	VARCHAR(20)

SET @PARM_START		= '9/5/2015'
SET @PARM_STOP		= '9/11/2015'
SET @PARM_Unit		= 'ALL'
SET @PARM_ResGroup	= 'ALL' 

SELECT DISTINCT Calendar.Dte
		, Calendar.Dte
		, Schedule.WO_No
		, Calendar.Unit_No
		, Calendar.Unit_Desc
		, Calendar.Res_Group
		, Schedule.Start_Time
		, Schedule.Stop_Time
		, Schedule.Break_Time
		, DATEDIFF(minute, Schedule.Start_Time, Schedule.Stop_Time) AS Plan_Time
		, Schedule.Start_Actual
		, Schedule.Stop_Actual
		, DATEDIFF(minute, Schedule.Start_Actual, Schedule.Stop_Actual) AS Actual_Time
		, Schedule.Purpose 
		, Schedule.AE
		, Schedule.OHSs
		, Schedule.Panels
		, Schedule.Req_Spanish
		, Schedule.Cust_No
		, Schedule.Cust_Name
		, Schedule.SetCode
		, Schedule.SvcAddr
		, Schedule.SvcCity
		, Schedule.SvcST
		, Schedule.SvcZip
		, CASE WHEN Schedule.WO_No IS NOT NULL THEN 1 ELSE 0 END AS ValidRow
		, WOS.Break_Notes
		, WOS.Mileage
		, WOS.[Screening_Start]
		, WOS.[Screening_Stop]
		, DATEDIFF(minute, WOS.[Screening_Start], WOS.[Screening_Stop]) AS Screen_Time 
		, Schedule.TimesTBD

FROM
(
	SELECT DATEADD(d, NAV.date_index - 1, @PARM_START) AS Dte
			, FA.No_					AS Unit_No
			, FA.Description			AS Unit_Desc
			, FA.[Resource Group No_]	AS Res_Group
	FROM  dbo.[Examinetics$Fixed Asset] FA 
		CROSS JOIN Nav_Reports.dbo.NAV_dateindex NAV
	WHERE DATEADD(d, NAV.date_index - 1, Nav_Reports.dbo.NAV_JustDate(@PARM_START)) <= @PARM_STOP
		AND FA.Blocked = 0
		AND FA.Inactive = 0 
		AND FA.[Resource Type] = 2 
		AND (@PARM_Unit = FA.No_ OR	@PARM_Unit = 'ALL')
	
	UNION ALL
	SELECT	DATEADD(d, NAV.date_index - 1, Nav_Reports.dbo.NAV_JustDate(@PARM_START)) AS Dte
			, NUT.Unit_No
			, NUT.Unit_Desc
			, NUT.Res_Group
	FROM
	(
		SELECT	'NUT'			AS Unit_No
				, 'Non-Unit'	AS Unit_Desc
				, 'NUT'			AS Res_Group
	) NUT
		CROSS JOIN	Nav_Reports.dbo.NAV_dateindex NAV
	WHERE DATEADD(d, NAV.date_index - 1, @PARM_START) <= @PARM_STOP
) AS Calendar 
	LEFT OUTER JOIN
		(
			SELECT DISTINCT RSE.No_									AS Unit_No
							, RSE.[Work Order No_]					AS WO_No
							, RSE.Date								AS Dte
							, NULLIF(RSE.[Start Time], '1/1/1753')	AS Start_Time
							, NULLIF(RSE.[Stop Time], '1/1/1753')	AS Stop_Time
							, NULLIF(RSE.break_time, '1/1/1753')	AS Break_Time
							, NULLIF(RSE.start_actual, '1/1/1753')	AS Start_Actual
							, NULLIF(RSE.stop_actual, '1/1/1753')	AS Stop_Actual
							, RSE.Purpose							AS Purpose
							, WOH.[Account Administrator]			AS AE
							, Nav_Reports.dbo.NAV_WO_OHS(RSE.[Work Order No_], RSE.[Shift Code], 1) AS OHSs 
							, WOH.[Customer No_]					AS Cust_No
							, WOH.[Customer Name]					AS Cust_Name
							, C.set_code							AS SetCode
							, WOH.[Service Address]					AS SvcAddr
							, WOH.[Service City]					AS SvcCity
							, WOH.[Service State]					AS SvcST
							, WOH.[Service Post Code]				AS SvcZip
							, LTRIM(RTRIM(Nav_Reports.dbo.NAV_WO_Panels(WOH.No_))) AS Panels
							, WOH.Req_Spanish						AS Req_Spanish
							, WOH.[Final Screening Times TBD]		AS TimesTBD
            FROM dbo.[Examinetics$Resource Schedule Entry] RSE 
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RSE.[Work Order No_]
				INNER JOIN dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_]
            WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED') 
				AND WOH.NUT_Program = 0 
				AND RSE.Type = 2
				AND (RSE.No_ <> '' OR RSE.No_ = @PARM_Unit OR @PARM_Unit = 'ALL')
		
			UNION
			SELECT  DISTINCT 'NUT'								AS Unit_No
					, RSE.[Work Order No_]						AS WO_No
					, RSE.Date									AS Dte
					, NULLIF(RSE.[Start Time], '1/1/1753')		AS Start_Time
					, NULLIF(RSE.[Stop Time], '1/1/1753')		AS Stop_Time
					, NULLIF(RSE.break_time, '1/1/1753')		AS Break_Time
					, NULLIF(RSE.start_actual, '1/1/1753')		AS Start_Actual
					, NULLIF(RSE.stop_actual, '1/1/1753')		AS Stop_Actual
					, RSE.Purpose								AS Purpose
					, WOH.[Account Administrator]				AS AE
					, Nav_Reports.dbo.NAV_WO_OHS(RSE.[Work Order No_], RSE.[Shift Code], 1) AS OHSs 
					, WOH.[Customer No_]						AS Cust_No
					, WOH.[Customer Name]						AS Cust_Name
					, Customer.set_code							AS SetCode
					, WOH.[Service Address]						AS SvcAddr
					, WOH.[Service City]						AS SvcCity
					, WOH.[Service State] 						AS SvcST
					, WOH.[Service Post Code]					AS SvcZip
					, LTRIM(RTRIM(Nav_Reports.dbo.NAV_WO_Panels(WOH.No_)))	AS Panels
					, WOH.Req_Spanish							AS Req_Spanish
					, WOH.[Final Screening Times TBD]			AS TimesTBDD
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE 
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RSE.[Work Order No_]
				INNER JOIN dbo.Examinetics$Customer Customer ON Customer.No_ = WOH.[Customer No_]
			WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED') 
				AND WOH.NUT_Program = 1 
				AND RSE.Type = 1  
				AND (RSE.No_ = @PARM_Unit OR @PARM_Unit = 'ALL' )
		) AS Schedule ON Schedule.Unit_No  = Calendar.Unit_No
						AND Schedule.Dte = Calendar.Dte
			INNER JOIN dbo.[Examinetics$Resource Schedule Entry] WOS ON WOS.[Work Order No_]  = Schedule.WO_No
																AND WOS.Date = Schedule.Dte
																AND WOS.[Start Time] = Schedule.Start_Time
																AND WOS.Type = 1
WHERE (@PARM_ResGroup = Calendar.Res_Group OR @PARM_ResGroup = 'ALL' )
ORDER BY Unit_No
		, Calendar.Dte
		, Schedule.start_time