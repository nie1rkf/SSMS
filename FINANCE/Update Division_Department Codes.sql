--SELECT setting AS  Service_Type
--		, default_division_code
--		, default_department_code
--FROM dbo.Examinetics$Option_Settings
--WHERE TYPE = 'SVCTYPE'

SELECT	WOH.[Account Administrator], [Service End Date]
		, WOH.service_type
		, M.Service_Type
		, WOL.division_code
		, M.default_division_code
		, WOH.department_code
		, WOL.department_code
		, M.default_department_code
--		, WOL.* 

UPDATE WOL
SET WOL.division_code = M.default_division_code
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	INNER JOIN
		(
			SELECT setting AS  Service_Type
					, default_division_code
					, default_department_code
			FROM dbo.Examinetics$Option_Settings
			WHERE TYPE = 'SVCTYPE'

		) M ON M.Service_Type = WOH.Service_Type
WHERE WOH.Invoiced = 0
	AND WOH.Closed = 0
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	--AND CASE WHEN WOH.Reported = 1 THEN 'REPORTED' ELSE S.WO_Status END = 'REPORTED'
	AND S.Service_Date > '1/1/2021'
	AND WOL.division_code <> M.default_division_code
		
	--AND WOL.[Billing Option] <>  'BILLABLE'
	--AND WOH.service_type = 'DATASVCS'
	--AND WOL.Price = 0
	--AND M.CT = 1

	--AND WOH.No_ NOT IN ('603277')
ORDER BY S.Service_Date



