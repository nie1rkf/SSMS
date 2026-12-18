/*
SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]	AS Company_Name
		, C.No_				AS Customer_No
		, C.Name			AS Customer_Name
		, C.NAISC_code		AS NAISC_Code
		, N.Description		AS NAISC_Description
		, CT.contract_no	AS Contract_No
		, CT.contract_type	AS Contract_Type
		, CT.start_date		AS Start_Date
		, CT.end_date		AS End_Date
		, ROUND(COALESCE(WOH.RPR_Revenue, 0), 2)	AS RPR_Revenue
FROM Examinetics$Contract CT
	INNER JOIN Examinetics$Contact C 
		LEFT OUTER JOIN dbo.Examinetics$NAICS_Codes N ON N.Code = C.NAISC_code
			ON C.No_ = CT.customer_no
				AND C.Inactive = 0
	INNER JOIN
		(
			SELECT	customer_no
					, MAX(end_date) AS MAX_end_date
			FROM Examinetics$Contract
			WHERE start_date <= GETDATE()
			GROUP BY customer_no
		) A ON A.customer_no = CT.customer_no
			AND A.MAX_end_date = CT.end_date

	LEFT OUTER JOIN
		(
			SELECT	Company_No
					, SUM(RPR_Revenue) AS RPR_Revenue
			FROM
			(
				SELECT	C.[Company No_] AS Company_No
						, R.[Customer No_]	AS Customer_No
						, R.No_			AS WO_No
						, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(R.No_, 1, 0) AS RPR_Revenue
				FROM dbo.[Examinetics$Work Order Header] R
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.No_
					INNER JOIN Examinetics$Contact C on C.No_ = R.[Customer No_]
				WHERE YEAR(S.Service_Date) = 2017
					AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
					AND C.[Company No_] = '102457'
			) X
			GROUP BY Company_No
		) WOH ON WOH.Company_No = C.[Company No_]
WHERE CT.end_date > GETDATE()
ORDER BY C.[Company Name]
		, C.Name
*/

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Company_No			varchar(20)
	, Company_Name		varchar(50)
	, Contract_Parent	varchar(50)
	, Customer_No		varchar(20)
	, Customer_Name		varchar(50)
	, NAISC_Code		varchar(40)
	, NAISC_Description	varchar(255)
	, Contract_No		varchar(20)
	, Contract_Type		varchar(20)
	, Start_Date		DATETIME
	, End_Date			DATETIME
	, RPR_Revenue		DEC(10,2)
)

--SELECT MIS_REPORTS.dbo.uf_NAV_ContactHierarchy('102362', 0)	AS ZERO
--SELECT MIS_REPORTS.dbo.uf_NAV_ContactHierarchy('102362', 1)	AS ONE
--SELECT MIS_REPORTS.dbo.uf_NAV_ContactHierarchy('100929', 2)	AS TWO
----SELECT MIS_REPORTS.dbo.uf_NAV_ContactHierarchy('102362', 3)	AS THREE
--SELECT MIS_REPORTS.dbo.uf_NAV_ContactHierarchy('100929', 4)	AS FOUR
--SELECT MIS_REPORTS.dbo.uf_NAV_ContactHierarchy('102362', 5)	AS FIVE
--SELECT MIS_REPORTS.dbo.uf_NAV_ContactHierarchy('102362', 6)	AS SIX
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]		AS Company_No
			, C.[Company Name]	AS Company_Name
			, MIS_REPORTS.dbo.uf_NAV_ContactHierarchy(C.No_, 2) AS Contract_Parent
			, C.No_				AS Customer_No
			, C.Name			AS Customer_Name
			, C.NAISC_code		AS NAISC_Code
			, N.Description		AS NAISC_Description
			, COALESCE(CT.contract_no, '000001')	AS Contract_No
			, COALESCE(CT.contract_type, ' No Contract')	AS Contract_Type
			, COALESCE(CT.start_date, '1/1/1900')		AS Start_Date
			, COALESCE(CT.end_date, '1/1/1900')		AS End_Date
			, ROUND(COALESCE(WOH.RPR_Revenue, 0), 2)	AS RPR_Revenue
	FROM Examinetics$Contact C 
		LEFT OUTER JOIN Examinetics$Contract CT 
			INNER JOIN
			(
				SELECT	customer_no
						, MAX(end_date) AS MAX_end_date
				FROM Examinetics$Contract
				WHERE start_date <= GETDATE()
					AND end_date >= GETDATE()
				GROUP BY customer_no
			) A ON A.customer_no = CT.customer_no
				AND A.MAX_end_date = CT.end_date
							ON CT.customer_no = C.No_ --[Company No_]
		LEFT OUTER JOIN dbo.Examinetics$NAICS_Codes N ON N.Code = C.NAISC_code
		LEFT OUTER JOIN
			(
				SELECT	Company_No
						, Customer_No
						, SUM(RPR_Revenue) AS RPR_Revenue
				FROM
				(
					SELECT	C.[Company No_] AS Company_No
							, R.[Customer No_]	AS Customer_No
							, R.No_			AS WO_No
							, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(R.No_, 1, 0) AS RPR_Revenue
					FROM dbo.[Examinetics$Work Order Header] R
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.No_
						INNER JOIN Examinetics$Contact C on C.No_ = R.[Customer No_]
					WHERE YEAR(S.Service_Date) = 2017
						AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
				) X
				GROUP BY Company_No
						, Customer_No
			) WOH ON WOH.Customer_No = C.No_
					-- WOH.Company_No = C.[Company No_]

	WHERE C.Type in (0, 2) --C.Type = 0
	--	AND C.Inactive = 0
		--AND C.[Company No_] = '102707'
		--AND ROUND(COALESCE(WOH.RPR_Revenue, 0), 2) > 0
	--AND C.[Company No_] = '110525'
	--AND C.[Company No_] = '110803'

					--SELECT	C.[Company No_] AS Company_No
					--		, R.[Customer No_]	AS Customer_No
					--		, R.No_			AS WO_No
					--		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(R.No_, 1, 0) AS RPR_Revenue
					--FROM dbo.[Examinetics$Work Order Header] R
					--	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.No_
					--	INNER JOIN Examinetics$Contact C on C.No_ = R.[Customer No_]
					--WHERE YEAR(S.Service_Date) = 2017
					--	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
					--AND C.[Company No_] = '102707'


	SELECT * FROM #TBL_TEMP WHERE Company_No = '110803' and contract_no <> '000001'
--			SELECT	Company_No
--					, MAX(Contract_No) AS MAX_Contract_No
--			FROM #TBL_TEMP
--			WHERE Company_No = '102360'
--			GROUP BY Company_No

SELECT DISTINCT A.Company_No			
		, A.Company_Name		
		, (SELECT TOP 1 NAISC_Code FROM #TBL_TEMP WHERE Company_No = A.Company_No) AS NAISC_Code		
		, (SELECT TOP 1 NAISC_Description FROM #TBL_TEMP WHERE Company_No = A.Company_No) AS NAISC_Description	
		, B.MAX_Contract_No AS Contract_No		
		, A.Contract_Type		
		, A.Start_Date		
		, A.End_Date			
		, C.RPR_Revenue		
FROM #TBL_TEMP A
	INNER JOIN
		(
			SELECT	Company_No
					, MAX(Contract_No) AS MAX_Contract_No
			FROM #TBL_TEMP
			GROUP BY Company_No
		) B ON B.Company_No = A.Company_No
			AND B.MAX_Contract_No = A.Contract_No
	INNER JOIN
		(
			SELECT Company_No
				, SUM(RPR_Revenue) RPR_Revenue
			FROM #TBL_TEMP
			GROUP BY Company_No
		) C ON C.Company_No = A.Company_No
WHERE C.RPR_Revenue > 0			
	--A.Company_No = '102707'
ORDER BY A.Company_Name 
--ORDER BY C.RPR_Revenue DESC
--		, A.Company_Name
/*
-- Double check
--SELECT  N.WO_No
		--, dbo.uf_NAV_AccountingPeriodYear(N.Service_Date) AS Yr
		--, dbo.uf_NAV_AccountingPeriodNo(N.service_date) As Period
		--, N.service_date 
		--, N.service_type
		--, S.WO_Status
		--, AA
		--, Region_name
		--, region_no
		--, region_type
SELECT	Comp_no
		, Company
		--,  N.WO_No
		--, Cust_no
		--, Customer
		--, City
		--, State
		--, Zip
		, SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(N.WO_no, 'OPEN', NULL, 'ALL')) AS RPR_revenue
		, SUM(dbo.uf_NAV_WO_RPRRevenue(N.WO_no, 1, 0)) AS RPR_Revenue_NEW
		--, SUM(dbo.uf_NAV_WOL_TotalDayRates(N.WO_no)) AS Unit_Days
		--, SUM(dbo.uf_NAV_WOL_TotalOHSReq_Actual(N.WO_no)) AS OHS_Days
FROM dbo.uf_NAV_RPR_WOs('01/01/2017','12/31/2017') N          
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = N.WO_no
WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED')
AND Comp_no = '102360'
--GROUP BY  N.WO_No, dbo.uf_NAV_AccountingPeriodYear(N.Service_Date)
--		, dbo.uf_NAV_AccountingPeriodNo(N.service_date)
--		, N.service_date
--		, N.service_type 
--		, S.WO_Status
--		, AA
--		, Region_name
--		, region_no
--		, region_type
GROUP BY  Comp_no
		, Company
		--,  N.WO_No	
		--, Cust_no
		--, Customer
		--, City
		--, State
		--, Zip
order by Company
*/