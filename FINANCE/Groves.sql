

SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.No_				AS WO_No
		, WOH.service_type		AS Service_Type
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
		, S.WO_Status
		, RSE.Tech_ID
		, RSE.Tech_Name
		, RSE.Tech_Date
		, RSE.Tech_Purpose
		, RSE_DAYS.RSE_OHS_Days		AS Tech_Days
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN 
		(
			SELECT	DISTINCT [Work Order No_]	AS WO_No
					, No_				AS Tech_ID
					, Description		AS Tech_Name
					, Date				AS Tech_Date
					, Purpose			AS Tech_Purpose
			FROM dbo.[Examinetics$Resource Schedule Entry] 
			WHERE Type = 1
		) RSE ON RSE.WO_No = WOH.No_
			-- RSE_OHS_Days & RSE_UNIT_Days
		INNER JOIN
			(
				SELECT 	WO_No
						, CONVERT(DEC(10,1), SUM(RSE_OHS_Days))		AS RSE_OHS_Days
						, CONVERT(DEC(10,1), SUM(RSE_UNIT_Days))	AS RSE_UNIT_Days
				FROM
				(
					SELECT	WO_No
							, CASE WHEN RSE_Type = 1 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_OHS_Days
							, CASE WHEN RSE_Type = 2 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_UNIT_Days
					FROM
					(
						SELECT	RSE.[Work Order No_] AS WO_No
								, RSE.Type AS RSE_Type
								, RSE.No_ AS RSE_No
								, NULLIF(RSE.Date, '1/1/1753') AS Shift_Day
								, CC.half_day AS Contract_Day
								, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Shift_Duration
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	ON WOH.No_ = RSE.[Work Order No_]
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contract] CC ON CC.contract_no = WOH.contract_no
							AND RSE.Purpose = 'SHIFT'
							AND RSE.No_ <> ''
						GROUP BY RSE.[Work Order No_]
							, RSE.Type
							, RSE.No_
							, RSE.Date
							, CC.half_day
					) A
					GROUP BY WO_No
							, RSE_Type
				) B
				GROUP BY B.WO_No
			) RSE_DAYS ON RSE_DAYS.WO_No = WOH.No_
														
WHERE WOH.[Service Start Date] BETWEEN '6/1/2025' AND '6/30/2025'
	AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY')
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'REQUESTED', 'VERBAL')
	AND C.[Company No_] = '113020'