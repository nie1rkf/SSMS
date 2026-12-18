SELECT  DISTINCT WO.WO_No
        , STUFF((SELECT DISTINCT '|' + No_ FROM EXM_NAVISION.dbo.[Examinetics$Sales Invoice Header]
				WHERE [Work Order No_] = WO.WO_No COLLATE Latin1_General_100_CI_AS
				FOR XML PATH('')),1,1,'') AS Invoice_No
        , WO.Yr
		, WO.Period
		, WO.Created_Date
		, WO.Service_Date
		, WO.Service_Type
		, WO.WO_Status
		, WO.CSC
		, WO.Source
        , WO.Region_Name
		, WO.Region_No
		, WO.Region_Type
		, WO.Comp_No
		, WO.Company
		, WO.Cust_No
		, WO.Customer
		, WO.City
        , WO.State
		, WO.Zip
		, WO.RPR_revenue
		, WO.WOL_Unit_Days as Unit_Days
		, WO.WOL_OHS_Days AS OHS_Days
		, STUFF((SELECT	DISTINCT ';' + A.Description + ' (' + COALESCE(RM.name, 'No Region Assigned') + ')'
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] A
					LEFT OUTER JOIN dbo.Examinetics$region_rule RR 
						INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
																AND RM.date_start <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
																AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
							ON RR.target = A.No_
				WHERE a.[Work Order No_] = WO.WO_No COLLATE Latin1_General_100_CI_AS
					AND A.Type = 1
					AND A.Purpose = 'SHIFT'
					AND A.No_ <> ''
				FOR XML PATH('')),1,1,'') AS Tech_Region
FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs WO
WHERE Yr = 2022
ORDER BY Service_Date


			--SELECT	DISTINCT [Work Order No_] AS WO_No
			--		, A.No_ AS OHS_ID
			--		, A.Description + ' (' + RM.name + ')' AS OHS_Name
			--FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] A
			--	--LEFT OUTER JOIN dbo.Examinetics$region_rule RR 
			--	--	INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
			--	--		ON RR.target = A.No_
			--WHERE A.Type = 1
			--	AND A.Purpose = 'SHIFT'
			--	AND A.No_ <> ''
			--	AND A.[Work Order No_] = '426729'
			--	AND A.Description = 'LEE, Billy'

			--	SELECT * FROM dbo.Examinetics$region_rule RR
			--		INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no	
			--	WHERE target = '100271'
			--	AND RM.date_start <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
			--		AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

