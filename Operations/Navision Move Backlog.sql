SELECT *
--UPDATE WOH
--SET WOH.[Service Start Date] = '12/12/2026'
--	, WOH.[Service End Date] = '12/12/2026'
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE WOH.[Service Start Date] BETWEEN '12/28/2025' AND '11/28/2026'
	AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO')
	AND S.WO_Status = 'OPEN'