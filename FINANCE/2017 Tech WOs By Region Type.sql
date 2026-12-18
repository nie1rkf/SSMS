SELECT	RSE.TECH_No
		, RSE.TECH_Name
		, RSE.Res_Group
		, STUFF((SELECT DISTINCT ',' + REPLACE(REPLACE(RM.name, '.HA', ''), '.HH', '')
				FROM dbo.Examinetics$region_rule RR
					INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
					INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RR.target
					INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.region_no = RR.region_no
				WHERE RM.date_start <= WOH.[Service Start Date]
					AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > WOH.[Service Start Date])
					AND RR.type = 'PERSON'
					AND R.No_ = RSE.TECH_No
				FOR XML PATH('')),1,1,''
				) AS Assigned_Region_Name
		, RM.name AS Region_Name
		, RM.type AS Region_Type
		, WOH.No_ AS WO_No
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
		, S.WO_Status
		, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'OHS') AS OHS_Days
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
	INNER JOIN
		(
			SELECT	DISTINCT A.[Work Order No_] AS WO_No
					, A.No_		AS TECH_No
					, R.Name	AS TECH_Name
					, R.[Resource Group No_] AS Res_Group
			FROM dbo.[Examinetics$Resource Schedule Entry] A
				INNER JOIN dbo.Examinetics$Resource R ON R.No_ = A.No_
			WHERE A.Type = 1
		) RSE ON RSE.WO_No = WOH.No_
WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR
	AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
	AND WOH.service_type IN ('AUDIO', 'MMP')
	--AND RSE.TECH_No = '100948'
ORDER BY RSE.TECH_Name
		, WOH.[Service Start Date]

--SELECT * FROM dbo.Examinetics$region_mgmt


--SELECT	R.No_ AS TECH_No
--		, R.Name	AS TECH_Name
--		, RM.region_no AS Region_No
--		, RM.name AS Region_Name
--		, RM.type AS Region_Type
--		, RM.*
--FROM dbo.Examinetics$region_rule RR
--	INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
--	INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RR.target
--WHERE RM.date_start <= GETDATE()
--	AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > GETDATE())
--	AND RR.type = 'PERSON'	
--	AND R.No_ = '100948'