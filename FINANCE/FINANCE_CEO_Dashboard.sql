DECLARE @PARM_YR	INT
SET @PARM_YR = 2019

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No		VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, YR			INT
	, RPR_revenue	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Company_No		VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Contract_No	VARCHAR(20)
	, YR			INT
	, RPR_revenue	INT
)


INSERT INTO #TBL_TEMP
	SELECT	TOP 100 Company_No
			, Company_Name
			, YR
			, RPR_revenue
	FROM
	(
		SELECT	C.[Company No_]			AS Company_No
				, C.[Company Name]		AS Company_Name
				, YEAR(S.Service_Date)	AS YR
				, CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) AS RPR_revenue
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		WHERE YEAR(S.Service_Date) = @PARM_YR
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		GROUP BY C.[Company No_]
				, C.[Company Name]
				, YEAR(S.Service_Date)
	) X
	ORDER BY RPR_revenue DESC

INSERT INTO #TBL_FINAL
	SELECT	Company_No
				, Company_Name
				, MIS_Reports.dbo.uf_NAV_Contract_ForDate(Company_No, GETDATE()) AS Contract_No
				, YR
				, RPR_revenue
	FROM
	(
		SELECT	T.Company_No
				, T.Company_Name
				, YEAR(S.Service_Date)	AS YR
				, CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) AS RPR_revenue
		FROM #TBL_TEMP T
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.[Company No_] = T.Company_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.[Customer No_] = C.No_
		WHERE YEAR(S.Service_Date) BETWEEN @PARM_YR - 4 AND @PARM_YR - 1
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		GROUP BY T.Company_No
				, T.Company_Name
				, YEAR(S.Service_Date)

		UNION ALL
		SELECT	T.Company_No
				, T.Company_Name
				, YEAR(S.Service_Date)	AS YR
				, CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) AS RPR_revenue
		FROM #TBL_TEMP T
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.[Company No_] = T.Company_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.[Customer No_] = C.No_
		WHERE YEAR(S.Service_Date) = @PARM_YR + 1
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		GROUP BY T.Company_No
				, T.Company_Name
				, YEAR(S.Service_Date)
		UNION ALL
			SELECT	TOP 100 Company_No
					, Company_Name
					, YR
					, RPR_revenue
			FROM #TBL_TEMP
	) X

SELECT	T.Company_No
		, T.Company_Name
		, T.Contract_No
		, CTR.contract_type AS Contract_Type
		, CTR.end_date AS Contract_EndDate
		, CTR.renewal	AS Contract_Renewal
		, CTR.price_increase AS Price_Increase
		, T.YR
		, T.RPR_revenue
FROM #TBL_FINAL T
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR ON CTR.contract_no = T.Contract_No COLLATE Latin1_General_100_CI_AS


/*
SELECT *
FROM EXM_NAVISION.dbo.Examinetics$Contract
WHERE contract_no = '126635' --'127587'


SELECT *
FROM EXM_NAVISION.dbo.Examinetics$Contract
WHERE contract_no = (SELECT prior_contract_no FROM EXM_NAVISION.dbo.Examinetics$Contract WHERE contract_no = '126635')


SELECT MIS_Reports.dbo.uf_NAV_Contract_ForDate('100813', '2019-12-31 00:00:00.000') AS Contract_No

			SELECT	TOP (1) C.contract_no
			FROM EXM_NAVISION.dbo.Examinetics$Contract C
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contract Customers] CC ON CC.contract_no = C.contract_no
			WHERE CC.customer_no = '100813'
				AND C.start_date <= '2019-12-31 00:00:00.000'
				AND '2019-12-31 00:00:00.000' <= COALESCE(ISNULL(C.end_date, '1/1/1753'), '12/31/2050')
*/