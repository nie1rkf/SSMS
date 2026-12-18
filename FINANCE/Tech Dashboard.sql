SELECT	T.ID
		, T.RSE_No
		, T.RSE_NAME
		, T.Resource_Group
		, T.Employment_Date
		, T.Address
		, T.City
		, T.State
		, T.PostCode
		, CASE WHEN T.Inactive = 0 THEN 'Yes' ELSE 'No' END AS Active
		, R.NAME	AS Region_Name
		, R.TYPE	AS Region_Type
		, F.AccountingPeriodName
		, F.ProductionDays
		, F.NUM_WOs
		--, F.RSE_OHS_Days
		--, F.RSE_OHS_Revenue

FROM dbo.DIM_TECHS T
	INNER JOIN dbo.DIM_REGION_RULES RR 
		INNER JOIN
			(
				SELECT	RSE_ID
						, MAX(ID) AS MAX_REGION_ID
				FROM dbo.DIM_REGION_RULES
				GROUP BY RSE_ID
			) M ON M.RSE_ID = RR.RSE_ID
				AND M.MAX_REGION_ID = RR.ID
		INNER JOIN DIM_REGION R ON R.ID = RR.REGION_ID
		ON RR.RSE_ID = T.ID
	INNER JOIN 
		(
			SELECT	A.OHS_ID
					, D.AccountingPeriodYear
					, D.AccountingPeriodName
					, D.AccountingPeriodNumber
					, COUNT(A.WO_ID) AS NUM_WOs
					, SUM(D.ProductionDays) AS ProductionDays
					--, SUM(A.RSE_OHS_Days) AS RSE_OHS_Days
					--, SUM(A.RSE_OHS_Revenue) AS RSE_OHS_Revenue
			FROM dbo.FACT_RSE_OHS_DATA A
				INNER JOIN dbo.DIM_DATES D ON D.DateKey = A.DateKey
			WHERE D.AccountingPeriodYear BETWEEN YEAR(DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()) - 1, 0)) AND YEAR(DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0))
			GROUP BY A.OHS_ID
					, D.AccountingPeriodYear
					, D.AccountingPeriodName
					, D.AccountingPeriodNumber
		) F  ON F.OHS_ID = T.ID

WHERE T.RSE_No = '100555'
ORDER BY F.AccountingPeriodYear
		, F.AccountingPeriodNumber

