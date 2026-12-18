DECLARE @PARM_START			DATETIME										
DECLARE @PARM_STOP			DATETIME										
SET @PARM_START = '1/1/2017'													
SET @PARM_STOP = '12/31/2017'													

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No		VARCHAR(20)						
	, Company_Name	VARCHAR(50)							
	, Customer_No	VARCHAR(20)								
	, Customer_Name	VARCHAR(50)
	, Inactive		INT
	, Source		VARCHAR(20)
	, WO_No			VARCHAR(20)
	, Test			VARCHAR(50)
	, Revenue		INT			
	, Test_Emp_CT	INT									
	, Total_Tests	INT									
	, Unit_Tests	INT									
	, Online_Tests	INT									
	, Clinic_Tests	INT									
	, Client_Tests	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DAYS'))
DROP TABLE #TBL_DAYS;

CREATE TABLE #TBL_DAYS
(
	Customer_No			VARCHAR(20)
	--, WO_No			VARCHAR(20)
	, [Days_DAY- 4M]	DEC(10,1)
	, [Price_DAY- 4M]	INT
	, [Days_DAY- 6M]	DEC(10,1)
	, [Price_DAY- 6M]	INT
	, [Days_DAY- 8M]	DEC(10,1)
	, [Price_DAY- 8M]	INT
	, [Days_HDAY- 4M]	DEC(10,1)
	, [Price_HDAY- 4M]	INT
	, [Days_HDAY- 6M]	DEC(10,1)
	, [Price_HDAY- 6M]	INT
	, [Days_HDAY- 8M]	DEC(10,1)
	, [Price_HDAY- 8M]	INT
	, [Days_TECH FEE]	DEC(10,1)
	, [Price_TECH FEE]	INT				
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT C.[Company No_] AS Company_No								
			, C.[Company Name]		AS Company_Name								
			, WOH.[Customer No_]	AS Customer_No									
			, WOH.[Customer Name]	AS Customer_Name
			, C.Inactive			AS Inactive
			, WOH.Source			AS Source
			, WOH.No_				AS WO_No										
			, COALESCE(WOL1.Description, 'CLIENT') AS Test
			, CASE WHEN COALESCE(WOL1.Description, 'CLIENT') = 'CLIENT' THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END AS Revenue					
			, B.Test_Emp_CT										
			, B.Total_Tests										
			, B.Unit_Tests										
			, B.Online_Tests										
			, B.Clinic_Tests										
			, B.Client_Tests
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		LEFT OUTER JOIN
			(
				SELECT DISTINCT [Work Order No_] AS WO_No
						, WOL.Description
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
				WHERE WOL.Type = 'PANEL'
					AND WOL.No_ IN ('00001', '00002', '00003', '00004', '00005', '00006')
			) WOL1 ON WOL1.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]											
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_											
		INNER JOIN  											
			(										
				SELECT	B1.WO_No								
						, COUNT(DISTINCT H1.EMPLOYEE_ID) AS Test_Emp_CT							
						, COUNT(H1.EMPLOYEE_ID) AS Total_Tests							
						, SUM(CASE WHEN B1.Source_Type = 'UNIT' THEN 1 ELSE 0 END) AS Unit_Tests							
						, SUM(CASE WHEN B1.Source_Type = 'ONLINE' THEN 1 ELSE 0 END) AS Online_Tests							
						, SUM(CASE WHEN B1.Source_Type = 'CLINIC' THEN 1 ELSE 0 END) AS Clinic_Tests							
						, SUM(CASE WHEN B1.Source_Type = 'CLIENT' THEN 1 ELSE 0 END) AS Client_Tests							
				FROM dbo.BATCH B1									
					INNER JOIN dbo.HEARING H1 ON H1.BATCH_ID = B1.BATCH_ID								
				WHERE H1.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP	
					AND B1.Source_Type IN ('CLINIC', 'CLIENT', 'ONLINE', 'UNIT')								
					AND B1.Historical = 0								
					AND B1.MOD_USR_NAME <> 'FACILITY COPY'
				GROUP BY B1.WO_No									
			) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP												
		AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'DATASVCS', 'PROSVCS')--<> 'COVID' -- IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')											
		AND C.[Company No_] NOT IN ('100000', '100001', '102457', '110390', '100500', '110544', '103984')	

--WOL_OHS_Days & WOL_Unit_Days
INSERT INTO #TBL_DAYS
	SELECT	Customer_No
			--, WO_No
			, SUM(COALESCE([D_DAY- 4M] , 0)) AS [Days_DAY- 4M]	
			, SUM(COALESCE([P_DAY- 4M] , 0)) AS [Price_DAY- 4M]	
			, SUM(COALESCE([D_DAY- 6M] , 0)) AS [Days_DAY- 6M]	
			, SUM(COALESCE([P_DAY- 6M] , 0)) AS [Price_DAY- 6M]	
			, SUM(COALESCE([D_DAY- 8M] , 0)) AS [Days_DAY- 8M]	
			, SUM(COALESCE([P_DAY- 8M] , 0)) AS [Price_DAY- 8M]	
			, SUM(COALESCE([D_HDAY- 4M], 0)) AS [Days_HDAY- 4M]	
			, SUM(COALESCE([P_HDAY- 4M], 0)) AS [Price_HDAY- 4M]	
			, SUM(COALESCE([D_HDAY- 6M], 0)) AS [Days_HDAY- 6M]	
			, SUM(COALESCE([P_HDAY- 6M], 0)) AS [Price_HDAY- 6M]	
			, SUM(COALESCE([D_HDAY- 8M], 0)) AS [Days_HDAY- 8M]	
			, SUM(COALESCE([P_HDAY- 8M], 0)) AS [Price_HDAY- 8M]	
			, SUM(COALESCE([D_TECH FEE], 0)) AS [Days_TECH FEE]				
			, SUM(COALESCE([P_TECH FEE], 0)) AS [Price_TECH FEE]				
	FROM
	(
		SELECT	Customer_No
				--, WO_No
				, 'D_' + WOL_Item AS OHS_Days_WOL_Item
				, 'P_' + WOL_Item AS Price_WOL_Item
				, CONVERT(INT, AVG(Price)) AS Price
				, CONVERT(DEC(10,1), SUM(OHS_Days))	AS OHS_Days
		FROM
		(
			SELECT	Customer_No
					, WO_No
					, WOL_Item
					, Price
					, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END AS OHS_Days
			FROM
			(
				SELECT	WOH.[Customer No_] AS Customer_No
						, WOH.No_ AS WO_No
						, CASE WHEN CHARINDEX('/', WOL.No_) > 0 THEN LEFT(WOL.No_, CHARINDEX('/', WOL.No_) - 2) ELSE WOL.No_ END AS WOL_Item
						--, WOL.Price
						, CONVERT(INT, P.price) AS Price
						, CONVERT(DEC(10,1), COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
											CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
														CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
															ELSE WOL.[No_ Completed] END END END
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS WOL_BestLineItemTotal
						, CHARGE.OHS_day AS Charge_OHS_day
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN #TBL_TEMP T ON T.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
					LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS	
							INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
																			AND P.product_no = WOL.No_
						
				WHERE WOL.Type = 'CHARGE'
					AND (CHARINDEX('DAY', WOL.No_) > 0
						OR WOL.No_ = 'TECH FEE')
					AND CHARINDEX('QDAY', WOL.No_) = 0
					AND CHARINDEX('NUT', WOL.No_) = 0
			) T
		) B	
		GROUP BY B.Customer_No
				, B.WO_No
				, B.WOL_Item
	) X
	PIVOT(SUM(OHS_Days) FOR OHS_Days_WOL_Item IN ([D_DAY- 4M], [D_HDAY- 6M], [D_DAY- 8M], [D_HDAY- 4M], [D_DAY- 6M], [D_HDAY- 8M], [D_TECH FEE])) P
	PIVOT(AVG(Price) FOR Price_WOL_Item IN ([P_DAY- 4M], [P_HDAY- 6M], [P_DAY- 8M], [P_HDAY- 4M], [P_DAY- 6M], [P_HDAY- 8M], [P_TECH FEE])) PR
	GROUP BY Customer_No
			--, WO_No

	--SELECT * FROM #TBL_TEMP WHERE Customer_No = '221311'
	--SELECT * FROM #TBL_DAYS WHERE Customer_No = '221311'

SELECT *
		, CONVERT(INT, (([Days_DAY- 4M] * [Price_DAY- 4M]) + ([Days_DAY- 6M] *[Price_DAY- 6M]) + ([Days_DAY- 8M] *[Price_DAY- 8M]) + ([Days_HDAY- 4M] *[Price_HDAY- 4M])
			+ ([Days_HDAY- 6M] *[Price_HDAY- 6M]) + ([Days_HDAY- 8M] *[Price_HDAY- 8M]) + ([Days_TECH FEE] *[Price_TECH FEE])) + Revenue) AS Total_Revenue
FROM
(
	SELECT	T.Company_No												
			, T.Company_Name											
			, T.Customer_No											
			, T.Customer_Name
			, T.Inactive
			, T.Source
			, COALESCE((SELECT TOP 1 Test FROM #TBL_TEMP WHERE Customer_No = T.Customer_No AND Test <> 'CLIENT'), 'CLIENT') AS Test
			, P.FACILITY_EMP_CT											
			, SUM(T.Revenue)	AS Revenue									
			, SUM(T.Test_Emp_CT) AS Test_Emp_CT										
			, SUM(T.Total_Tests) AS Total_Tests										
			, SUM(T.Unit_Tests)	AS Unit_Tests
			--, SUM(COALESCE([D_DAY- 4M], 0))		AS [Days_DAY- 4M]
			--, AVG(COALESCE([P_DAY- 4M], 0))		AS [Price_DAY- 4M]
			--, SUM(COALESCE([D_DAY- 6M], 0))		AS [Days_DAY- 6M]
			--, AVG(COALESCE([P_DAY- 6M], 0))		AS [Price_DAY- 6M]
			--, SUM(COALESCE([D_DAY- 8M], 0))		AS [Days_DAY- 8M]
			--, AVG(COALESCE([P_DAY- 8M], 0))		AS [Price_DAY- 8M]
			--, SUM(COALESCE([D_HDAY- 4M], 0))	AS [Days_HDAY- 4M]
			--, AVG(COALESCE([P_HDAY- 4M], 0))	AS [Price_HDAY- 4M]
			--, SUM(COALESCE([D_HDAY- 6M], 0))	AS [Days_HDAY- 6M]
			--, AVG(COALESCE([P_HDAY- 6M], 0))	AS [Price_HDAY- 6M]
			--, SUM(COALESCE([D_HDAY- 8M], 0))	AS [Days_HDAY- 8M]
			--, AVG(COALESCE([P_HDAY- 8M], 0))	AS [Price_HDAY- 8M]
			--, SUM(COALESCE([D_TECH FEE], 0))	AS [Days_TECH FEE]			
			--, AVG(COALESCE([P_TECH FEE], 0))	AS [Price_TECH FEE]	
			
			, [Days_DAY- 4M]
			, [Price_DAY- 4M]
			, [Days_DAY- 6M]
			, [Price_DAY- 6M]
			, [Days_DAY- 8M]
			, [Price_DAY- 8M]
			, [Days_HDAY- 4M]
			, [Price_HDAY- 4M]
			, [Days_HDAY- 6M]
			, [Price_HDAY- 6M]
			, [Days_HDAY- 8M]
			, [Price_HDAY- 8M]
			, [Days_TECH FEE]	
			, [Price_TECH FEE]	

			, SUM(T.Online_Tests) AS Online_Tests											
			, SUM(T.Clinic_Tests) AS Clinic_Tests											
			, SUM(T.Client_Tests) AS Client_Tests											
	FROM #TBL_TEMP T
		LEFT OUTER JOIN #TBL_DAYS D ON D.Customer_No = T.Customer_No
		INNER JOIN 												
			(											
				SELECT ORG9_ID										
						, COUNT(EMPLOYEE_ID) AS FACILITY_EMP_CT								
				FROM dbo.PERSONNEL 										
				WHERE EMPLOYMENT_STATUS = 'Active'										
				GROUP BY ORG9_ID										
			) P ON P.ORG9_ID = T.Customer_No
	--WHERE t.Customer_No = '221311'
	--WHERE T.Company_No = '110006'
	GROUP BY T.Company_No													
			, T.Company_Name											
			, T.Customer_No											
			, T.Customer_Name											
			, T.Inactive
			, T.Source
			, P.FACILITY_EMP_CT
			, [Days_DAY- 4M]
			, [Price_DAY- 4M]
			, [Days_DAY- 6M]
			, [Price_DAY- 6M]
			, [Days_DAY- 8M]
			, [Price_DAY- 8M]
			, [Days_HDAY- 4M]
			, [Price_HDAY- 4M]
			, [Days_HDAY- 6M]
			, [Price_HDAY- 6M]
			, [Days_HDAY- 8M]
			, [Price_HDAY- 8M]
			, [Days_TECH FEE]	
			, [Price_TECH FEE]	
) X
ORDER BY Company_Name													
		, Customer_Name		

--SELECT Customer_No, count(distinct Test) ct
--FROM #TBL_TEMP 
--WHERE Test <> 'CLIENT'
--group by Customer_No
--having count(distinct Test) > 1