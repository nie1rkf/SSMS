DECLARE @PARM_ClientID			VARCHAR(12)
DECLARE @PARM_ContractParent	VARCHAR(12)
DECLARE @PARM_Yr				INT

SET @PARM_ClientID = '161735'
SET @PARM_ContractParent = '161735'
SET @PARM_Yr = 2022

/*
--========================================================================================================================
-- MIS_ContractParentList
--========================================================================================================================
SELECT	DISTINCT C.Contract_Parent
		, O.ORG_NAME + ' (' + C.Contract_Parent + ')' AS Customer_Name 
FROM MIS_Reports.dbo.Tableau_DimContracts C
	INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O ON O.ORG_ID = C.Contract_Parent
WHERE Company_No = @PARM_ClientID
*/
/*
--========================================================================================================================
-- MIS_Contract
--========================================================================================================================
DECLARE @PARM_ContractNum VARCHAR(20)
SET @PARM_ContractNum = (SELECT DISTINCT Contract_No FROM MIS_Reports.dbo.Tableau_DimContracts WHERE Contract_Parent = @PARM_ContractParent)
--SELECT @PARM_ContractNum

SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]	AS Company_Name
		, CTR.customer_no	AS Customer_No
		, C.Name			AS Customer_Name
		, NULLIF(C.Address, '')	AS Customer_Address
		, NULLIF(C.City + ', ' + C.County + ' ' + C.[Post Code], ', ') AS Customer_CSZ
		, CON.Name			AS Contact_Name
		, CASE WHEN CON.Name IS NOT NULL AND CHARINDEX(' ', CON.Name) - 1 > 1 THEN LEFT(CON.Name, CHARINDEX(' ', CON.Name) - 1) ELSE CON.Name END AS Contact_FirstName
		, CTR.contract_no	AS Contract_No
		, CTR.contract_type	AS Contract_Type
		, CTR.cancellation_clause	AS Cancellation_Clause
		, COALESCE(NULLIF(CTR.renewal, ''), 'N/A') 	AS Renewal
		, CTR.salesperson	AS SalesPerson
		, CTR.regular_hrs	AS Regular_Hrs
		, CTR.half_day		AS Other_Hrs
		, CTR.facility_po	AS Facility_PO
		, CTR.pricing_date	AS Pricing_Date
		, CTR.end_date		AS Expiration_Date
		, CUST.[Payment Terms Code]	AS Payment_Terms
		, CASE WHEN YEAR(CTR.start_date) <> YEAR(CTR.end_date) THEN 'Multi Year' ELSE CONVERT(VARCHAR(4), YEAR(CTR.end_date)) END AS Contract_Year
FROM dbo.Examinetics$Contract CTR
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
									AND C.Inactive = 0
	INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
	LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
WHERE CTR.contract_no = @PARM_ContractNum
*/
/*
--========================================================================================================================
-- MIS_Contract_Details
--========================================================================================================================
--DECLARE @PARM_ContractNum VARCHAR(20)
SET @PARM_ContractNum = (SELECT DISTINCT Contract_No FROM MIS_Reports.dbo.Tableau_DimContracts WHERE Contract_Parent = @PARM_ContractParent)
--SELECT @PARM_ContractNum

SELECT	PR.contract_no	AS Contract_No
		, PR.type		AS WOL_Type
		, PR.product_no	AS Product_No
		, LTRIM(RTRIM(CASE TYPE
			WHEN 'PANEL' THEN P.description
			WHEN 'TEST' THEN T.name 
			WHEN 'CHARGE' THEN 
				CASE WHEN CHARINDEX('DAY', PR.product_no) > 0 THEN PR.product_no + ' - ' + CC.Description ELSE CC.Description END
			END)) AS Description
		, CONVERT(DEC(10,2), PR.price)		AS Price
		, CASE	WHEN PR.type IN ('PANEL', 'TEST') THEN 'Per Test'
				WHEN CC.[G_L Account No_] = 4100 THEN 'Per Day'
				WHEN CC.[G_L Account No_] in (4102, 4104, 4110) THEN 'Per Event' END AS Quantity
		, CONVERT(DEC(10,2), PR.minimum)	AS Minium
FROM dbo.Examinetics$Pricing PR
	LEFT OUTER JOIN dbo.[Examinetics$Charge Code] CC ON CC.Code = PR.product_no
	LEFT OUTER JOIN dbo.Examinetics$panel P ON P.panel_no = PR.product_no
	LEFT OUTER JOIN dbo.Examinetics$test T ON T.test_no = PR.product_no
WHERE contract_no = @PARM_ContractNum
*/
/*
--========================================================================================================================
-- MIS_SALUX_Pricing
--========================================================================================================================
DECLARE @PARM_ContractNum VARCHAR(20)
SET @PARM_ContractNum = (SELECT DISTINCT Contract_No FROM MIS_Reports.dbo.Tableau_DimContracts WHERE Contract_Parent = @PARM_ContractParent)

DECLARE @PARM_Person		INT
DECLARE @PARM_TTCFlow		INT
DECLARE @PARM_PctIncrease	DEC(10,2)

SET @PARM_Person	= 4
SET @PARM_TTCFlow = 75
SET @PARM_PctIncrease = .03

;WITH CTE
AS
(
	SELECT	contract_no	AS Contract_No
			, @PARM_Person AS Person
			, CONVERT(VARCHAR(2), @PARM_Person) + ' Device' AS Device
			, @PARM_TTCFlow AS TTC_Flow
			, CONVERT(DEC(10,2), ROUND(price / @PARM_TTCFlow, 2)) AS CostPerPerson
			, CONVERT(DEC(10,2), price) AS DeviceCost
	FROM dbo.Examinetics$Pricing 
	WHERE contract_no = @PARM_ContractNum
		AND product_no = 'DAY- 4M / 1 OHS'

	UNION ALL
	SELECT	Contract_No
			, Person + 2 AS Person
			, CONVERT(VARCHAR(2), Person + 2 ) + ' Device' AS Device
			, TTC_Flow + 25 AS TTC_Flow
			, CONVERT(DEC(10,2), ROUND(CostPerPerson * (1 + @PARM_PctIncrease), 2)) AS CostPerPerson
			, CONVERT(DEC(10,2), ROUND(CostPerPerson * (1 + @PARM_PctIncrease), 2) * (TTC_Flow + 25)) AS DeviceCost
	FROM CTE
	WHERE Person + 2 <= 8
)

SELECT	Contract_No
		, Person
		, Device
		, TTC_Flow
		, CostPerPerson
		, (DeviceCost - (DeviceCost % 5)) + 5 AS DeviceCost
FROM CTE
*/

--========================================================================================================================
-- MIS_WO_Summary
--========================================================================================================================
--DECLARE @PARM_Yr	INT

SET @PARM_Yr = 2022
--SET @PARM_Yr = 2019

DECLARE @PARM_ContractNum VARCHAR(20)
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_ContractNum = (SELECT DISTINCT Contract_No FROM MIS_Reports.dbo.Tableau_DimContracts WHERE Contract_Parent = @PARM_ContractParent)
SET @PARM_START	= (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_NAVISION'))
DROP TABLE #TBL_NAVISION;

CREATE TABLE #TBL_NAVISION
(
	Customer_No			VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, WO_No				VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, Service_Date		DATETIME
	, Test_Category		VARCHAR(20)
	, WOL_Description	VARCHAR(800)
	, Revenue	DEC(10,2)
)

INSERT INTO #TBL_NAVISION
	SELECT	COMP.No_				AS Customer_No
			, COMP.Name				AS Customer_Name
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, WOH.[Service Start Date] AS Service_Date
			, WOL.Test_Category
			, CASE	WHEN CHARINDEX('WRE', WOL.WOL_Description) > 0 THEN 'WRE'
					WHEN WOH.service_type IN ('DATASVCS', 'PROSVCS') AND WOL.Test_Category = 'HEARING' THEN 'Audio Client'
					ELSE WOL.WOL_Description END AS WOL_Description
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Revenue
	FROM MIS_Reports.dbo.Tableau_DimContracts T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
					ON CUS.No_ = WOH.[Customer No_]
				ON WOH.[Customer No_] = T.Customer_No COLLATE Latin1_General_100_CI_AS
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Category
						, WOL_Description
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, CASE WHEN CHARINDEX(',', W.Description) > 1 THEN LEFT(W.Description, CHARINDEX(',', W.Description) - 1) ELSE W.Description END AS WOL_Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
						AND W.Type = 'PANEL'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
						AND CHARINDEX('cancel', W.Description) = 0
						AND W.No_ NOT IN ('10259') --CN (Councel Notify)

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
							, W.Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
						AND W.Type = 'TEST'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
						AND CHARINDEX('cancel', W.Description) = 0
						AND W.No_ NOT IN ('1131', '1100') -- Aduimetry:With Cotton Dust;Audiometry: Test
				) A
			) WOL ON WOL.WO_No = WOH.No_
	WHERE T.Contract_No = @PARM_ContractNum
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED') --, 'OPEN', 'VERBAL', 'REQUESTED')
		AND MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) > 0
		AND (WOH.service_type = 'AUDIO' 
			OR (WOH.service_type in ('PROSVCS', 'DATASVCS') AND WOL.Test_Category = 'HEARING'))
		and T.Customer_No = '265297'
	
	--SELECT * FROM #TBL_NAVISION WHERE WO_No = '542310'

SELECT	X.Customer_No
		, X.Customer_Name
		, X.WO_No
		, X.Service_Type
		, X.Service_Date
		, X.WOL_Description
		, CASE WHEN CHARINDEX('|', X.Test_Category) > 1 THEN 'X' ELSE ''END AS Special_Services
		, X.Unit_Tests + X.Client_Tests AS Employee_Ct
		, X.Unit_Tests
		, X.Client_Tests
		, COALESCE(R.[DAY- 4M], 0)	AS [DAY- 4M]
		, COALESCE(R.[HDAY- 4M], 0)	AS [HDAY- 4M]
		, COALESCE(R.[DAY- 8M], 0)	AS [DAY- 8M]
		, COALESCE(R.[TECH], 0)		AS [TECH]
		, X.Revenue
FROM
(
	SELECT	N.Customer_No
			, N.Customer_Name
			, N.WO_No
			, N.Service_Type
			, N.Service_Date
			, T.WOL_Description
			, STUFF((SELECT DISTINCT '|' + Test_Category
						FROM #TBL_NAVISION 
						WHERE WO_No = N.WO_No 
						FOR XML PATH('')),1,1,''
					) AS Test_Category
			, SUM(CASE WHEN X.Source_Type = 'UNIT' THEN Audio_Ct ELSE 0 END) AS Unit_Tests
			, SUM(CASE WHEN X.Source_Type <> 'UNIT' THEN Audio_Ct ELSE 0 END) AS Client_Tests
			, SUM(N.Revenue) AS Revenue
	FROM #TBL_NAVISION N
		INNER JOIN
			(
				SELECT	WO_No
						, Test_Category
						, WOL_Description
				FROM #TBL_NAVISION
				WHERE Test_Category = 'HEARING'
			) T ON T.WO_No = N.WO_No
				AND T.Test_Category = N.Test_Category
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, 'HEARING' AS Test_Category
						, CASE WHEN B.Source_Type = 'UNIT' THEN B.Source_Type ELSE 'CLIENT' END AS Source_Type
						, COUNT(*) AS Audio_Ct
				FROM DataPipe_PROD.dbo.BATCH B
					INNER JOIN DataPipe_PROD.dbo.HEARING H ON H.BATCH_ID = B.BATCH_ID
				WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_NAVISION)
				GROUP BY B.WO_No
						, CASE WHEN B.Source_Type = 'UNIT' THEN B.Source_Type ELSE 'CLIENT' END 
			) X ON X.WO_No = N.WO_No
				AND X.Test_Category = N.Test_Category
	WHERE T.WOL_Description <> 'WRE'
	GROUP BY N.Customer_No
			, N.Customer_Name
			, N.WO_No
			, N.Service_Type
			, N.Service_Date
			, T.WOL_Description
) X
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, COALESCE([DAY- 4M], 0)	AS [DAY- 4M]
					, COALESCE([HDAY- 4M], 0)	AS [HDAY- 4M]
					, COALESCE([DAY- 8M], 0)	AS [DAY- 8M]
					, COALESCE([TECH], 0)		AS [TECH]
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, CASE	WHEN CHARINDEX('DAY', WOL.No_) > 0 THEN LEFT(WOL.No_, CHARINDEX('/', WOL.No_) - 1) 
								WHEN CHARINDEX('TECH', WOL.No_) > 0 THEN 'TECH'	ELSE WOL.No_ END AS WOL_No
						, CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
								CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
										ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
												CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
													ELSE WOL.[No_ Completed] END END END
								, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
										WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
										WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
										WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
										WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS OHS_Days
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				WHERE WOL.[Work Order No_] IN (SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_NAVISION)
					AND WOL.Type = 'CHARGE'
					AND (CHARINDEX('DAY', WOL.No_) > 0
						OR CHARINDEX('TECH', WOL.No_) > 0)
			) X
			PIVOT (SUM(OHS_Days) FOR WOL_No IN ([DAY- 4M], [HDAY- 4M], [DAY- 8M], [TECH])) P
		) R ON R.WO_No = X.WO_No COLLATE Latin1_General_100_CI_AS


--========================================================================================================================
-- MIS_Contact_Information
--========================================================================================================================
--DECLARE @PARM_Yr	INT

SET @PARM_Yr = 2022

--DECLARE @PARM_START	DATETIME
--DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)

SELECT	COMP.[Company No_]		AS Company_No
		, COMP.[Company Name]	AS Company_Name
		, COMP.No_				AS Customer_No
		, COMP.Name				AS Customer_Name
		, COMP.Address			AS Customer_Address
		, COMP.City				AS Customer_City
		, COMP.County			AS Customer_State
		, COMP.[Post Code]		AS Customer_Zip
		, C.No_					AS SiteToContactNo
		, C.Name				AS SiteToContact
		, C.[E-Mail]			AS SiteToEmail
		, C.[Phone No_]			AS SiteToPhone
		, C.[Mobile Phone No_]	AS SiteToMobile
		, COALESCE(SUM(X.Audio_Ct),0)	AS Employee_Ct
FROM MIS_Reports.dbo.Tableau_DimContracts T
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
				ON CUS.No_ = WOH.[Customer No_]
			ON WOH.[Customer No_] = T.Customer_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN
		(
			SELECT	DISTINCT WO_No
					, Test_Category
					, WOL_Description
			FROM
			(
				SELECT	W.[Work Order No_] AS WO_No
						, T.dp_table AS Test_Category
						, CASE WHEN CHARINDEX(',', W.Description) > 1 THEN LEFT(W.Description, CHARINDEX(',', W.Description) - 1) ELSE W.Description END AS WOL_Description
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
					AND W.Type = 'PANEL'
					AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
					AND CHARINDEX('cancel', W.Description) = 0
					AND W.No_ NOT IN ('10259') --CN (Councel Notify)

				UNION ALL
				SELECT	W.[Work Order No_] AS WO_No
						, T.dp_table AS Test_Category
						, W.Description
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
					AND W.Type = 'TEST'
					AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT', 'EXM_Clearance')
					AND CHARINDEX('cancel', W.Description) = 0
					AND W.No_ NOT IN ('1131', '1100') -- Aduimetry:With Cotton Dust;Audiometry: Test
			) A
		) WOL ON WOL.WO_No = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT	B.WO_No
					, 'HEARING' AS Test_Category
					, CASE WHEN B.Source_Type = 'UNIT' THEN B.Source_Type ELSE 'CLIENT' END AS Source_Type
					, COUNT(*) AS Audio_Ct
			FROM DataPipe_PROD.dbo.BATCH B
				INNER JOIN DataPipe_PROD.dbo.HEARING H ON H.BATCH_ID = B.BATCH_ID
			WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			GROUP BY B.WO_No
					, CASE WHEN B.Source_Type = 'UNIT' THEN B.Source_Type ELSE 'CLIENT' END 
		) X ON X.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
--				AND X.Test_Category = N.Test_Category
WHERE T.Contract_No = @PARM_ContractNum
	AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED') --, 'OPEN', 'VERBAL', 'REQUESTED')
	AND MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) > 0
	AND (WOH.service_type = 'AUDIO' 
		OR (WOH.service_type in ('PROSVCS', 'DATASVCS') AND WOL.Test_Category = 'HEARING'))
GROUP BY COMP.[Company No_]		
		, COMP.[Company Name]	
		, COMP.No_				
		, COMP.Name				
		, COMP.Address			
		, COMP.City				
		, COMP.County			
		, COMP.[Post Code]		
		, C.No_	
		, C.Name				
		, C.[E-Mail]			
		, C.[Phone No_]			
		, C.[Mobile Phone No_]	









SELECT	COMP.[Company No_]		AS Company_No
		, COMP.[Company Name]	AS Company_Name
		, COMP.No_				AS Customer_No
		, COMP.Name				AS Customer_Name
		, C.Name				AS SiteToContact
		, C.[E-Mail]			AS SiteToEmail
		, C.[Phone No_]			AS SiteToPhone
		, C.[Mobile Phone No_]	AS SiteToMobile
		, SUM(COALESCE(X.Employee_Ct, 0))	AS Employee_Ct
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN
			(
				SELECT	B.WO_No
						, COUNT(DISTINCT EMPLOYEE_ID) AS Employee_Ct
				FROM DataPipe_PROD.dbo.HEARING H
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
					AND B.Source_Type = 'UNIT'
				GROUP BY B.WO_No
			) X ON X.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			
	WHERE COMP.[Company No_] = @PARM_ClientID
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED') --, 'OPEN', 'VERBAL', 'REQUESTED')
		--AND WOH.service_type = 'AUDIO'
		and WOH.[Customer No_] = '289868'
		and WOH.No_ = '606316'
	GROUP BY COMP.[Company No_]				
			 , COMP.[Company Name]
			 , COMP.No_	
			 , COMP.Name
			 , C.Name				
			 , C.[E-Mail]			
			 , C.[Phone No_]			
			 , C.[Mobile Phone No_]
	ORDER BY COMP.Name

--========================================================================================================================
-- MIS_Client_Facility_Address_Info
--========================================================================================================================
--DECLARE @PARM_START	DATETIME
--DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)

SELECT	DISTINCT COMP.[Company No_]		AS Company_No
		, COMP.[Company Name]	AS Company_Name
		, COMP.No_				AS Customer_No
		, COMP.Name				AS Customer_Name
		, COMP.Address			AS Customer_Address
		, COMP.City				AS Customer_City
		, COMP.County			AS Customer_State
		, COMP.[Post Code]		AS Customer_Zip
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
	WHERE COMP.[Company No_] = @PARM_ClientID
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED') --, 'OPEN', 'VERBAL', 'REQUESTED')
		--AND WOH.service_type = 'AUDIO' 
		and WOH.[Customer No_] = '289868'
		and WOH.No_ = '606316'
ORDER BY COMP.Name