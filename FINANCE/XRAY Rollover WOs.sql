
SELECT	WOH.No_ AS WO_No
		, WOH.[Service Start Date]
		, WOH.[Service End Date]
		, S.WO_Status
		, PWOH.[Prior Work Order No_]
		, PWOH.No_ AS PWO_No
		, PWOH.[Service Start Date]
		, PWOH.[Service End Date]
		, S1.WO_Status
		, PWOH.service_type
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] PWOH 
		INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = PWOH.No_
			ON PWOH.[Prior Work Order No_] = WOH.No_
				AND PWOH.service_type = 'XRAY'
														--and YEAR(PWOH.[Service End Date]) = 2018
where WOH.service_type = 'XRAY'
	AND YEAR(WOH.[Service End Date]) = 2018
	--AND WOH.LOST <> 1
	and woh.No_ = '451627'
ORDER BY WOH.[Service End Date]
