DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '12/27/2020'
SET @PARM_STOP	= '1/30/2021'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	  Company_No	VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(20)
	, Customer_Name	VARCHAR(50)
	, WO_No			VARCHAR(20)
	, SalesPerson	VARCHAR(10)
	, New_Customer	VARCHAR(20)
	, Yr			INT
	, Service_Date	DATETIME
	, WOL_No		VARCHAR(20)
	, Data_Values	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	  Company_No	VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(20)
	, Customer_Name	VARCHAR(50)
	, SalesPerson	VARCHAR(10)
	, New_Customer	VARCHAR(20)
	, Yr			INT
	, Service_Date	DATETIME
	, WOL_No		VARCHAR(20)
	, Data_Values	VARCHAR(20)
)
--===========================================================================================================
-- Current Year's WO's
--===========================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_				AS WO_No
			, C.[Salesperson Code]	AS SalesPerson
			, WOH.[New Customer]	AS New_Customer
			, YEAR(S.Service_Date)	AS Yr
			, S.Service_Date		AS Service_Date
			, WOL.No_				AS WOL_No
			, '$' + CONVERT(VARCHAR(20), CONVERT(INT, WOL.Price))	AS Current_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'CHARGE'
													AND WOL.Price > 0
													AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL')
		INNER JOIN
			(
				SELECT	WOH1.[Customer No_] AS Customer_No
						, MAX(S1.Service_Date) AS MAX_Service_Date
				FROM dbo.[Examinetics$Work Order Header] WOH1
					INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
				WHERE S1.Service_Date BETWEEN @PARM_START AND @PARM_STOP
					AND WOH1.service_type IN ('AUDIO')
					AND S1.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL')
				GROUP BY WOH1.[Customer No_] 
			) M ON M.Customer_No = WOH.[Customer No_]
				AND M.MAX_Service_Date = S.Service_Date

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_				AS WO_No
			, C.[Salesperson Code]	AS SalesPerson
			, WOH.[New Customer]	AS New_Customer
			, YEAR(S.Service_Date)	AS Yr
			, S.Service_Date		AS Service_Date
			, WOL.No_				AS WOL_No
			, '$' + CONVERT(VARCHAR(20), CONVERT(INT, WOL.Price))	AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'CHARGE'
													AND WOL.Price > 0
													AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL')
		INNER JOIN
			(
				SELECT	WOH1.[Customer No_] AS Customer_No
						, YEAR(S1.Service_Date) AS Yr
						, MAX(S1.Service_Date) AS MAX_Service_Date
				FROM dbo.[Examinetics$Work Order Header] WOH1
					INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
					INNER JOIN
						(
							SELECT DISTINCT Customer_No
							FROM #TBL_TEMP
						) T ON T.Customer_No = WOH1.[Customer No_] COLLATE Latin1_General_100_CI_AS
				WHERE YEAR(S1.Service_Date) IN (YEAR(@PARM_STOP) - 1, YEAR(@PARM_STOP) - 2)
					AND WOH1.service_type IN ('AUDIO')
					AND S1.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL')
				GROUP BY WOH1.[Customer No_]
						, YEAR(S1.Service_Date)
		) M ON M.Customer_No = WOH.[Customer No_]
			AND M.MAX_Service_Date = S.Service_Date

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, SalesPerson
			, New_Customer
			, Yr
			, Service_Date
			, WOL_No					
			, Data_Values
	FROM #TBL_TEMP

	UNION ALL
	SELECT	DISTINCT Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, SalesPerson
			, New_Customer
			, Yr
			, Service_Date
			, 'WO' AS WOL_No					
			, WO_No AS Data_Values
	FROM #TBL_TEMP

	UNION ALL
	SELECT	DISTINCT Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, SalesPerson
			, New_Customer
			, Yr
			, Service_Date
			, 'Rev'		AS WOL_No					
			, '$' + CONVERT(VARCHAR(20), CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WO_No, 'OPEN', NULL, 'NON'))) 	AS Data_Values
	FROM #TBL_TEMP

	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.SalesPerson
			, T.New_Customer
			, T.Yr
			, T.Service_Date
			, 'Contract' AS WOL_No					
			, D.Contract_No AS Data_Values
	FROM #TBL_TEMP T
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts D ON D.Customer_No = T.Customer_No
	WHERE T.Yr = YEAR(@PARM_STOP)
	
	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.SalesPerson
			, T.New_Customer
			, T.Yr
			, T.Service_Date
			, 'Ctr Type' AS WOL_No					
			, C.contract_type AS Data_Values
	FROM #TBL_TEMP T
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts D
				INNER JOIN dbo.Examinetics$Contract C ON C.contract_no = D.Contract_No COLLATE Latin1_General_100_CI_AS
			ON D.Customer_No = T.Customer_No
	WHERE T.Yr = YEAR(@PARM_STOP)

	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.SalesPerson
			, T.New_Customer
			, T.Yr
			, T.Service_Date
			, 'Expire Date' AS WOL_No					
			, CONVERT(VARCHAR(10), C.end_date, 101) AS Data_Values
	FROM #TBL_TEMP T
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts D
				INNER JOIN dbo.Examinetics$Contract C ON C.contract_no = D.Contract_No COLLATE Latin1_General_100_CI_AS
			ON D.Customer_No = T.Customer_No
	WHERE T.Yr = YEAR(@PARM_STOP)

	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.SalesPerson
			, T.New_Customer
			, T.Yr
			, T.Service_Date
			, 'Days'		AS WOL_No					
			, WOL.OHS_Days	AS Data_Values
	FROM #TBL_TEMP T
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) WOL ON WOL.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
	
SELECT	Company_No				
		, Company_Name				
		, Customer_No				
		, Customer_Name
		, SalesPerson
		, New_Customer
		, Yr
		, Service_Date
		, CASE	WHEN WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
				WHEN WOL_No = 'WO' THEN 2
				WHEN WOL_No LIKE 'DAY-%' OR WOL_No LIKE 'HDAY-%' THEN 3
				WHEN WOL_No IN ('Days', 'Rev') THEN 9
				ELSE 4 END AS WOL_Sort
		, CASE WOL_No
			WHEN 'WEEKEND UPCHARGE' THEN 'WK UPCHARGE'
			WHEN 'EQUIPMENT'		THEN 'EQUIP'
			WHEN 'PORTACOUNT'		THEN 'PORTA COUNT'
			WHEN 'MINIMUM'			THEN 'MIN'
			WHEN 'RESPIRATOR LOAN FEE' THEN 'RESP FEE'
			ELSE WOL_No END AS WOL_No
		, Data_Values
		--, CASE	WHEN WOL_No = 'Days' THEN '0.0;(0.0)' 
		--		WHEN WOL_No = 'WO' THEN '0;(0)' 
		--		ELSE '''$''0;(''$''0)''' END AS Format_Data
FROM #TBL_FINAL
WHERE Customer_No = '150524'
ORDER BY Company_Name
		, Customer_Name
		, Yr DESC
		, WOL_Sort
		, WOL_No