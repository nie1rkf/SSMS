SELECT	Region_No
		, Region_Name
		, Region_Type
		, DTE
		, SUM(CASE WHEN Prod_Days < 1.0 THEN Prod_Days ELSE 0 END) AS Half_Days
		, SUM(CASE WHEN Prod_Days >= 1.0 THEN Prod_Days ELSE 0 END) AS Full_Days
FROM
(
	SELECT	Region_No
			, Region_Name
			, Region_Type
			, DTE
			, COALESCE(CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= HalfDay_Contract THEN 0.5 ELSE 1.0 END, 0) AS PROD_Days 
	FROM
	(
		SELECT	WOH.region_no AS Region_No
				, RM.name AS Region_Name
				, RM.type AS Region_Type
				, RSE.[Date] AS DTE
				, MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[Start Time], RSE.[Stop Time]) AS Duration_Hrs
				, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0) AS Screening_Hrs
				, CASE WHEN COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0) > 0 THEN CC.HDAY_Hrs ELSE 0 END AS HalfDay_Contract
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
			INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		WHERE YEAR(RSE.Date) = 2019
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND RSE.Purpose IN ('SHIFT')
			AND RSE.Type = 1
			AND RSE.No_ <> ''
	) A
	GROUP BY Region_No
			, Region_Name
			, Region_Type
			, DTE
			, HalfDay_Contract
) X
GROUP BY Region_No
		, Region_Name
		, Region_Type
		, DTE
ORDER BY Region_Type
		, DTE