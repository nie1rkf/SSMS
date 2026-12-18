
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START	= '1/2/2022'
SET @PARM_STOP	= '12/31/2022'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	  Company_No	VARCHAR(30)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(30)
	, Customer_Name	VARCHAR(50)
	, Customer_State	VARCHAR(20)
	, Region_Name	VARCHAR(20)	
	, Customer_CreateDate	DATETIME
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Type	VARCHAR(20)
	, SalesPerson	VARCHAR(10)
	, SalesNote		NVARCHAR(800)
	, FinanceNote	NVARCHAR(800)
	, YOY_Note		NVARCHAR(800)
	, CSC			VARCHAR(65)
	, New_Customer	VARCHAR(20)
	, Prior_WO_No	VARCHAR(20)
	, Prior_WO_Date	DATETIME
	, PREV_PREV_Contract_No	VARCHAR(20)
	, PREV_Contract_No	VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, Contract_Type	VARCHAR(20)
	, Contract_Link	VARCHAR(5)
	, Contract_Contact VARCHAR(50)
	, HDAY			INT
	, Expire_Date	DATETIME
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, Period_No		INT
	, Period_Name	VARCHAR(20)
	, Service_Date	DATETIME
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Tech_Service_Days	INT
	, Unit_Days	DEC(10,1)
	, Revenue		INT
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PREV'))
DROP TABLE #TBL_PREV;

CREATE TABLE #TBL_PREV
(
	Customer_No		VARCHAR(30)
	, WO_No			VARCHAR(20)
	, PREV_WO_No	VARCHAR(20)
	, PREV_WOL_Item	VARCHAR(50)
	, PREV_Price	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	  Company_No	VARCHAR(30)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(30)
	, Customer_Name	VARCHAR(50)
	, Customer_State	VARCHAR(20)	
	, Region_Name	VARCHAR(20)	
	, Customer_CreateDate	DATETIME
	, SalesPerson	VARCHAR(10)
	, SalesNote		NVARCHAR(800)
	, FinanceNote	NVARCHAR(800)
	, YOY_Note		NVARCHAR(800)
	, CSC			VARCHAR(65)
	, New_Customer	VARCHAR(20)
	, PREV_PREV_Contract_No	VARCHAR(20)
	, PREV_Contract_No	VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, Contract_Type	VARCHAR(20)
	, Contract_Link	VARCHAR(5)
	, Contract_Contact VARCHAR(50)
	, Expire_Date	DATETIME
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, Period_No		INT
	, Period_Name	VARCHAR(20)
	, Prior_WO_No	VARCHAR(20)
	, Prior_WO_Date	DATETIME
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Type	VARCHAR(20)
	, Service_Date	DATETIME
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Tech_Service_Days	INT
	, Unit_Days		DEC(10,1)
	, Revenue		INT
	, WOL_Price_Category VARCHAR(50)
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

--=============================================================================================================================
-- Get the current WO's in the date range selected
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.[Service State]	AS Customer_State
			, RM.name				AS Region_Name
			, C.creation_date		AS Customer_CreateDated
			, WOH.No_				AS WO_No
			, CASE WHEN S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN 'OPEN' ELSE 'BOOKED' END AS WO_Status
			, WOH.service_type		AS Service_Type
			, C.[Salesperson Code]	AS SalesPerson
			, STUFF((SELECT ';' + COM.Comment
					FROM dbo.[Examinetics$Comment Line] COM 
						INNER JOIN
							(
								SELECT	No_ AS Customer_No
										, MAX(Date) AS MAX_DTE
								FROM dbo.[Examinetics$Comment Line]
								GROUP BY No_
							) M ON M.Customer_No = COM.No_
								AND M.MAX_DTE = COM.Date
					WHERE COM.No_ = CTR.Contract_Parent COLLATE Latin1_General_100_CI_AS
						AND COM.Role = 'SALES'
					FOR XML PATH('')),1,1,'') AS SalesNote
			, STUFF((SELECT ';' + COM.Comment
					FROM dbo.[Examinetics$Comment Line] COM 
						INNER JOIN
							(
								SELECT	No_ AS Customer_No
										, MAX(Date) AS MAX_DTE
								FROM dbo.[Examinetics$Comment Line]
								GROUP BY No_
							) M ON M.Customer_No = COM.No_
								AND M.MAX_DTE = COM.Date
					WHERE COM.No_ = CTR.Contract_Parent COLLATE Latin1_General_100_CI_AS
						AND COM.Role = 'FINANCE'
					FOR XML PATH('')),1,1,'') AS FinanceNote
			, STUFF((SELECT ';' + COM.Comment
					FROM dbo.[Examinetics$Work Order Comment] COM 
						INNER JOIN
							(
								SELECT	[Document No_] AS WO_No
										, MAX(Date) AS MAX_DTE
								FROM dbo.[Examinetics$Work Order Comment]
								GROUP BY [Document No_]
							) M ON M.WO_No = COM.[Document No_]
								AND M.MAX_DTE = COM.Date
					WHERE COM.[Document No_] = WOH.No_
						AND COM.Code = 'YOY'
					FOR XML PATH('')),1,1,'') AS YOY_Note
			, WOH.[Account Administrator]	AS CSC
			, WOH.[New Customer]	AS New_Customer
			, COALESCE((SELECT No_ FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type)
					--NULLIF(WOH.[Prior Work Order No_], '')
						, (	SELECT	TOP 1 A.No_ 
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
								--AND A.service_type IN ('AUDIO', 'COTTON DUST')
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			, COALESCE((SELECT CASE WHEN SP.WO_No IS NULL THEN NULL ELSE [Service Start Date] END FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type COLLATE Latin1_General_100_CI_AS)
						, (	SELECT	TOP 1 S1.Service_Date
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
								--AND A.service_type IN ('AUDIO', 'COTTON DUST')
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_Date
			, CASE	WHEN NULLIF(CC1.prior_contract_no, '') IS NULL 
					THEN CASE WHEN S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear - 1 
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END END 
					ELSE NULLIF(CC1.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_PREV_Contract_No
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_Contract_No
			, CC.Contract_No		AS Contract_No
			, CC.contract_type		AS Contract_Type
			, CASE WHEN CC.link <> '' THEN 'X' END	AS Contract_Link
			, CON.Name				AS Contract_Contact
			, COALESCE((SELECT DISTINCT 1 FROM dbo.Examinetics$Pricing WHERE contract_no COLLATE Latin1_General_100_CI_AS = CC.Contract_No AND CHARINDEX('HDAY', product_no) > 0), 0) AS HDAY
			, CC.end_date			AS Expire_Date
			, 1						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, CONVERT(VARCHAR(10), D.AccountingPeriodYear) AS Yr_Label
			, D.AccountingPeriodNumber	AS Period_No
			, D.AccountingPeriodName	AS Period_Name
			, S.Service_Date		AS Service_Date
			, OHS.OHS_Days			AS OHS_Days
			, OHS.OHS_HDays			AS OHS_HDays
			, OHS.Tech_Days			AS Tech_Days
			, OHS.Tech_Service_Days	AS Tech_Service_Days
			, OHS.Unit_Days			AS Unit_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
			, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
					WHEN WOL.No_ IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
					WHEN WOL.No_ IN ('TECH FEE HOME' , 'TECH FEE AWAY' , 'EXTRA TECH') THEN 'TECH FEE'
					WHEN WOL.No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
					WHEN WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
					WHEN WOL.No_ IN ('NURSE FEE', 'PLHCP') THEN 'PHYSICIAN FEE' 
					ELSE WOL.No_ END AS WOL_No
			, CONVERT(INT, CASE WHEN WOL.No_ IN ('TECH FEE', 'TECH FEE HOME' , 'TECH FEE AWAY' , 'EXTRA TECH') THEN P.price ELSE WOL.Price END)	AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
				INNER JOIN dbo.Examinetics$Contract CC ON CC.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
						LEFT OUTER JOIN dbo.Examinetics$Contract CC1 ON CC1.contract_no = CC.prior_contract_no
			ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0
															AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'NURSE FEE', 'SCANNING', 'RESPIRATOR LOAN FEE'	
																				, 'MAILING FEE', 'WEEKEND UPCHARGE', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED', 'OTHER', 'MINIMUM','NOTE', 'OCCUSCAN'
																				, 'OT - MMP UNIT', 'OT - PLHCP', 'OT - PHYSICIAN FEE', 'PHLEBOTOMIST', 'SETUP', 'PLHCP', 'DAY - 4SALUX / UNIT'))
													OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.Contract_No
											AND P.product_no = WOL.No_
		LEFT OUTER JOIN
			(
				SELECT	A.No_ AS WO_No
						, A.service_type
				FROM dbo.[Examinetics$Work Order Header] A
					INNER JOIN dbo.uv_WO_Status B ON B.WO_No = A.No_
				WHERE B.WO_Status NOT IN ('LOST', 'CANCELLED')
			) SP ON SP.WO_No = WOH.[Prior Work Order No_]
				AND SP.service_type	 = WOH.service_type
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_HDays)))	AS OHS_HDays
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_Tech_Days)))	AS Tech_Days
						, CONVERT(VARCHAR(20), SUM(DISTINCT Tech_Service_Days))			AS Tech_Service_Days
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(Unit_Days)))		AS Unit_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR WOL_Item = 'TECH FEE' THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
							, CASE	WHEN CHARINDEX('DAY', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END AS Unit_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
											CASE WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												 ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
															CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
								, CHARGE.days	AS Charge_Unit_day
								, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Tech_Service_Days
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND C.[Company No_] NOT IN ('100000')
		--AND WOH.No_ = '616994'
		--SELECT * FROM #TBL_TEMP WHERE WO_No = '600680'

INSERT INTO #TBL_PREV
	SELECT	T.Customer_No
			, T.WO_No
			, T.Prior_WO_No AS PREV_WO_No
			, COALESCE(WOL.PREV_DAY_WOL_Item, T.WOL_No COLLATE Latin1_General_100_CI_AS) AS PREV_WOL_Item
			, CONVERT(INT, CASE WHEN COALESCE(WOL.PREV_DAY_WOL_Item, T.WOL_No COLLATE Latin1_General_100_CI_AS) = 'TECH FEE' THEN P.Price ELSE COALESCE(NULLIF(WOL.PREV_WOL_Price, 0), NULLIF(P.Price, 0), NULLIF(M.Price, 0), 0) END) AS PREV_Price
	FROM #TBL_TEMP T
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
						, CASE	WHEN No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN No_ IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN No_ IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								WHEN No_ IN ('NURSE FEE', 'PLHCP') THEN 'PHYSICIAN FEE' 
								ELSE No_ END AS PREV_DAY_WOL_Item
						, Price AS PREV_WOL_Price
				FROM dbo.[Examinetics$Work Order Line]
			) WOL ON WOL.WO_No = T.Prior_WO_No COLLATE Latin1_General_100_CI_AS
				AND (WOL.PREV_DAY_WOL_Item = T.WOL_No COLLATE Latin1_General_100_CI_AS
					OR (CHARINDEX('HDAY', WOL.PREV_DAY_WOL_Item) > 0 AND LEFT(T.WOL_No, 3) = 'DAY')
					OR (LEFT(WOL.PREV_DAY_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
		LEFT OUTER JOIN
			(
				SELECT	contract_no AS Contract_No
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								ELSE product_no END AS Product_No
						, MAX(price) AS Price
				FROM dbo.Examinetics$Pricing 
				GROUP BY contract_no
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								ELSE product_no END
			) P ON P.Contract_No = T.PREV_Contract_No COLLATE Latin1_General_100_CI_AS
				AND P.Product_No = T.WOL_No COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN
			(
				SELECT	contract_no AS Contract_No
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								ELSE product_no END AS Product_No
						, MAX(price) AS Price
				FROM dbo.Examinetics$Pricing
				WHERE product_no = 'MINIMUM'
				GROUP BY contract_no
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								ELSE product_no END
			) M ON M.Contract_No = T.PREV_Contract_No COLLATE Latin1_General_100_CI_AS
	
INSERT INTO #TBL_FINAL
	SELECT	Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, Customer_State
			, Region_Name
			, Customer_CreateDate
			, SalesPerson
			, SalesNote
			, FinanceNote
			, YOY_Note
			, CSC
			, New_Customer
			, PREV_PREV_Contract_No
			, PREV_Contract_No
			, Contract_No
			, Contract_Type
			, Contract_Link
			, Contract_Contact
			, Expire_Date
			, Yr_Sort
			, Yr
			, Yr_Label
			, Period_No
			, Period_Name
			, Prior_WO_No
			, Prior_WO_Date
			, WO_No
			, WO_Status
			, Service_Type
			, Service_Date
			, OHS_Days
			, OHS_HDays
			, Tech_Days
			, Tech_Service_Days
			, Unit_Days
			, Revenue
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, WOL_No
			, AVG(Data_Values) AS Data_Values
	FROM #TBL_TEMP
	GROUP BY Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, Customer_State
			, Region_Name
			, Customer_CreateDate
			, SalesPerson
			, SalesNote
			, FinanceNote
			, YOY_Note
			, CSC
			, New_Customer
			, PREV_PREV_Contract_No
			, PREV_Contract_No
			, Contract_No
			, Contract_Type
			, Contract_Link
			, Contract_Contact
			, Expire_Date
			, Yr_Sort
			, Yr
			, Yr_Label
			, Period_No
			, Period_Name
			, Prior_WO_No
			, Prior_WO_Date
			, WO_No
			, WO_Status
			, Service_Type
			, Service_Date
			, OHS_Days
			, OHS_HDays
			, Tech_Days
			, Tech_Service_Days
			, Unit_Days
			, Revenue
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END
			, WOL_No

INSERT INTO #TBL_FINAL
	SELECT	T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CSC
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Contract_Link
			, T.Contract_Contact
			, T.Expire_Date
			, 2 AS Yr_Sort
			, T.Yr - 1 AS Yr
			, CONVERT(VARCHAR(10), T.Yr - 1) AS Yr_Label
			, T.Period_No
			, T.Period_Name
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.WO_No
			, T.WO_Status
			, T.Service_Type
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Unit_Days
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR L.PREV_WOL_Item = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item) AS WOL_No
			, AVG(CASE	WHEN T.WOL_No = 'TECH FEE' AND L.PREV_WOL_Item = 'TECH FEE' AND T.Company_No = '110338' THEN T.Data_Values ELSE	CONVERT(INT, COALESCE(L.PREV_Price, LH.PREV_Price, 0)) END) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_PREV L ON L.Customer_No = T.Customer_No
								AND L.WO_No = T.WO_No
								AND L.PREV_WOL_Item = T.WOL_No
		LEFT OUTER JOIN #TBL_PREV LH ON LH.Customer_No = T.Customer_No
							AND LH.WO_No = T.WO_No
							AND ((LH.PREV_WOL_Item = 'HDAY- 4M / 1 OHS' AND T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.PREV_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY')
								OR (CHARINDEX('HDAY- MMP', LH.PREV_WOL_Item) > 0 AND CHARINDEX('HDAY- MMP', T.WOL_No) > 0)
								OR (LEFT(LH.PREV_WOL_Item, 8) = 'DAY- MMP' AND LEFT(T.WOL_No, 8) = 'DAY- MMP'))
	WHERE (L.PREV_WOL_Item IS NOT NULL OR LH.PREV_WOL_Item IS NOT NULL)
	GROUP BY T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CSC
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Contract_Link
			, T.Contract_Contact
			, T.Expire_Date
			, T.Yr - 1
			, CONVERT(VARCHAR(10), T.Yr - 1)
			, T.Period_No
			, T.Period_Name
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.WO_No
			, T.WO_Status
			, T.Service_Type
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Unit_Days
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR L.PREV_WOL_Item = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item)

INSERT INTO #TBL_FINAL	
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CSC
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Contract_Link
			, T.Contract_Contact
			, T.Expire_Date
			, 2 AS Yr_Sort
			, T.Yr - 1  AS Yr
			, CONVERT(VARCHAR(2), RIGHT(T.Yr, 2)) + '''v' + CONVERT(VARCHAR(2), RIGHT(T.Yr - 1, 2)) + '''' AS Yr_Label
			, T.Period_No
			, T.Period_Name
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.WO_No
			, T.WO_Status
			, T.Service_Type
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Unit_Days
			, T.Revenue
			, 'Daily Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, CASE WHEN T.Company_No = '102457' AND LEFT(T.WOL_No, 3) = 'DAY' THEN 200 ELSE COALESCE(T.Data_Values - COALESCE(L.Data_Values, LH.Data_Values), T.Data_Values, 0) END AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.WO_No = T.WO_No
							AND L.WOL_No = T.WOL_No
							AND L.Yr_Sort = 2
		LEFT OUTER JOIN #TBL_FINAL LH ON LH.WO_No = T.WO_No
							AND ((LH.WOL_No = 'HDAY- 4M / 1 OHS' AND  T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.WOL_No, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY')
								OR (CHARINDEX('HDAY- MMP', LH.WOL_No) > 0 AND CHARINDEX('HDAY- MMP', T.WOL_No) > 0)
								OR (LEFT(LH.WOL_No, 8) = 'DAY- MMP' AND LEFT(T.WOL_No, 8) = 'DAY- MMP'))
							AND LH.Yr_Sort = 2
	WHERE T.Yr_Sort = 1
		AND ((L.WOL_No IS NOT NULL OR LH.WOL_No IS NOT NULL)
			OR T.WOL_No = 'SAFETY SANI FUEL/ENERGY')

	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CSC
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Contract_Link
			, T.Contract_Contact
			, T.Expire_Date
			, 2 AS Yr_Sort
			, T.Yr - 1  AS Yr
			, CONVERT(VARCHAR(2), RIGHT(T.Yr, 2)) + '''v' + CONVERT(VARCHAR(2), RIGHT(T.Yr - 1, 2)) + '''' AS Yr_Label
			, T.Period_No
			, T.Period_Name
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.WO_No
			, T.WO_Status
			, T.Service_Type
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Unit_Days
			, T.Revenue
			, 'Total Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, CASE	WHEN T.Company_No = '102457' AND LEFT(T.WOL_No, 3) = 'DAY' THEN COALESCE(200 * T.OHS_Days, 0)
					WHEN LEFT(T.WOL_No, 3) = 'DAY'  AND CHARINDEX('DAY- MMP', T.WOL_No) = 0 THEN COALESCE(T.Data_Values * T.OHS_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.OHS_Days, 0)
					WHEN LEFT(T.WOL_No, 4) = 'HDAY'	AND CHARINDEX('DAY- MMP', T.WOL_No) = 0 THEN COALESCE(T.Data_Values * (T.OHS_HDays * 2), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_HDays * 2), 0)
					
					WHEN CHARINDEX('DAY- MMP', T.WOL_No) > 0 THEN COALESCE(T.Data_Values * T.Unit_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Unit_Days, 0)
					WHEN CHARINDEX('TECH', T.WOL_No) > 0	THEN COALESCE(T.Data_Values * T.Tech_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Days, 0)
					WHEN CHARINDEX('SAFETY', T.WOL_No) > 0 OR CHARINDEX('PHYSICIAN', T.WOL_No) > 0 OR CHARINDEX('XRAY', T.WOL_No) > 0 THEN 
						CASE WHEN COALESCE(T.Unit_Days, 0) >= COALESCE(T.Tech_Service_Days, 0) AND T.Service_Type IN ('MMP', 'XRAY')
							THEN COALESCE(T.Data_Values * T.Unit_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Unit_Days , 0)
							WHEN COALESCE(T.OHS_Days + (T.OHS_HDays * 2), 0) > 0 AND T.Service_Type IN ('AUDIO')
							THEN COALESCE(T.Data_Values * (T.OHS_Days + (T.OHS_HDays * 2)), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_Days + (T.OHS_HDays * 2)), 0)
							ELSE COALESCE(T.Data_Values * T.Tech_Service_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Service_Days, 0) END
					ELSE COALESCE(T.Data_Values, 0) - COALESCE(L.Data_Values, LH.Data_Values, 0) END AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.WO_No = T.WO_No
							AND L.WOL_No = T.WOL_No
							AND L.Yr_Sort = 2
		LEFT OUTER JOIN #TBL_FINAL LH ON LH.WO_No = T.WO_No
							AND ((LH.WOL_No = 'HDAY- 4M / 1 OHS' AND T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.WOL_No, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY')
								OR (CHARINDEX('HDAY- MMP', LH.WOL_No) > 0 AND CHARINDEX('HDAY- MMP', T.WOL_No) > 0)
								OR (LEFT(LH.WOL_No, 8) = 'DAY- MMP' AND LEFT(T.WOL_No, 8) = 'DAY- MMP'))
							AND LH.Yr_Sort = 2
	WHERE T.Yr_Sort = 1
		AND ((L.WOL_No IS NOT NULL OR LH.WOL_No IS NOT NULL)
			OR T.WOL_No = 'SAFETY SANI FUEL/ENERGY')

--	SELECT * FROM #TBL_FINAL where wo_no = '585530' and wol_no = 'DAY- MMP / 5 OHS'

TRUNCATE TABLE MIS_Reports.dbo.PBI_YOY

INSERT INTO MIS_Reports.dbo.PBI_YOY
	SELECT	T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CSC
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Contract_Link
			, T.Contract_Contact
			, T.Expire_Date
			, T.Yr_Sort
			, T.Yr
			, T.Yr_Label
			, T.Period_No
			, T.Period_Name
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.WO_No
			, T.WO_Status
			, T.Service_Type
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.OHS_Days + T.OHS_HDays + T.Tech_Days AS Total_OHS_Days
			, T.Unit_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE WHEN CHARINDEX('DAY', T.WOL_No) > 0 OR CHARINDEX('TECH FEE', T.WOL_No) > 0 THEN 'Day Rates' ELSE 'Surcharges' END AS SubCategory
			, CASE	WHEN T.WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
					WHEN T.WOL_No LIKE 'DAY- 4%' OR T.WOL_No LIKE 'HDAY- 4%' THEN 2
					WHEN T.WOL_No LIKE 'DAY- 8%' OR T.WOL_No LIKE 'HDAY- 8%' THEN 3
					WHEN T.WOL_No LIKE 'DAY- MMP%' OR T.WOL_No LIKE 'HDAY- MMP%' OR CHARINDEX('XRAY', T.WOL_No) > 0 THEN 4
					WHEN T.WOL_No LIKE 'DAY- NUT%' THEN 5
					WHEN T.WOL_No = 'TECH FEE' THEN 6
					WHEN T.WOL_No IN ('Days', 'Rev') THEN 9
					ELSE 7 END AS WOL_Sort
			, T.WOL_No
			, CASE	WHEN T.WOL_Price_Category IN ('Contract Pricing', 'Pricing')	THEN 1
					WHEN T.WOL_Price_Category = 'Daily Pricing Inc'	THEN 2
					WHEN T.WOL_Price_Category = 'Total Pricing Inc'	THEN 3
					ELSE 4 END AS WOL_Price_Category_Sort
			, T.WOL_Price_Category
			, CASE WHEN T.WOL_No <> 'Contract' THEN '''$''0;(''$''0)' END AS Data_Format
			, T.Data_Values
	FROM #TBL_FINAL T



/*
--========================================================================================================================================================
-- Summary page
--========================================================================================================================================================

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)

SET @PARM_START	= '1/2/2022'
SET @PARM_STOP	= '12/31/2022'
SET @PARM_OPEN	= 'BOOKED'
SET @PARM_SALESCODE = NULL

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(30)
	, Customer_No			VARCHAR(30)
	, New_Customer			VARCHAR(20)
	, Prior_WO_No			VARCHAR(20)
	, Prior_WO_Date			DATETIME
	, PREV_PREV_Contract_No	VARCHAR(20)
	, PREV_Contract_No		VARCHAR(20)
	, Contract_No			VARCHAR(20)
	, Yr_Sort				INT
	, Yr					INT
	, Yr_Label				VARCHAR(10)
	, WO_No					VARCHAR(20)
	, HDAY					INT
	, OHS_Days				DEC(10,1)
	, OHS_HDays				DEC(10,1)
	, Tech_Days				DEC(10,1)
	, Tech_Service_Days	INT
	, Revenue				INT
	, WOL_No				VARCHAR(50)
	, Data_Values			INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PREV'))
DROP TABLE #TBL_PREV;

CREATE TABLE #TBL_PREV
(
	Customer_No		VARCHAR(30)
	, WO_No			VARCHAR(20)
	, PREV_WO_No	VARCHAR(20)
	, PREV_WOL_Item	VARCHAR(50)
	, PREV_Price	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Company_No		VARCHAR(30)
	, Customer_No	VARCHAR(30)
	, New_Customer	VARCHAR(20)
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, WO_No			VARCHAR(20)
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Tech_Service_Days	INT
	, Revenue		INT
	, WOL_Price_Category VARCHAR(50)
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

--=============================================================================================================================
-- Get the current WO's in the date range selected
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]		AS Company_No
			, WOH.[Customer No_] AS Customer_No
			, WOH.[New Customer] AS New_Customer
			--, CASE WHEN SP.WO_No IS NULL THEN NULL ELSE NULLIF(WOH.[Prior Work Order No_], '') END	AS Prior_WO_No
			, COALESCE(NULLIF(WOH.[Prior Work Order No_], '')
						, (	SELECT	TOP 1 A.No_ 
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
								AND A.service_type IN ('AUDIO', 'COTTON DUST')
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			--, (SELECT CASE WHEN SP.WO_No IS NULL THEN NULL ELSE Service_Date END FROM dbo.uv_WO_Status WHERE WO_No = WOH.[Prior Work Order No_] COLLATE Latin1_General_100_CI_AS) AS Prior_WO_Date
			, COALESCE((SELECT CASE WHEN SP.WO_No IS NULL THEN NULL ELSE Service_Date END FROM dbo.uv_WO_Status WHERE WO_No = WOH.[Prior Work Order No_] COLLATE Latin1_General_100_CI_AS)
						, (	SELECT	TOP 1 S1.Service_Date
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
								AND A.service_type IN ('AUDIO', 'COTTON DUST')
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_Date
			, CASE	WHEN NULLIF(CC1.prior_contract_no, '') IS NULL 
					THEN CASE WHEN S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear - 1 
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END END 
					ELSE NULLIF(CC1.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_PREV_Contract_No
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_Contract_No
			, CC.Contract_No		AS Contract_No
			, 1						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, CONVERT(VARCHAR(10), D.AccountingPeriodYear) AS Yr_Label
			, WOH.No_				AS WO_No
			, (SELECT DISTINCT 1 FROM dbo.Examinetics$Pricing WHERE contract_no COLLATE Latin1_General_100_CI_AS = CTR.Contract_No AND CHARINDEX('HDAY', product_no) > 0) AS HDAY
			, OHS.OHS_Days			AS OHS_Days
			, OHS.OHS_HDays			AS OHS_HDays
			, OHS.Tech_Days			AS Tech_Days
			, OHS.Tech_Service_Days	AS Tech_Service_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
			, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
					WHEN WOL.No_ IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
					WHEN WOL.No_ IN ('TECH FEE HOME' , 'TECH FEE AWAY' , 'EXTRA TECH') THEN 'TECH FEE'
					WHEN WOL.No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
					WHEN WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
					WHEN WOL.No_ IN ('NURSE FEE', 'PLHCP') THEN 'PHYSICIAN FEE' 
					ELSE WOL.No_ END AS WOL_No
			, CONVERT(INT, CASE WHEN WOL.No_ IN ('TECH FEE', 'TECH FEE HOME' , 'TECH FEE AWAY' , 'EXTRA TECH') THEN P.price ELSE WOL.Price END)	AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
				INNER JOIN dbo.Examinetics$Contract CC ON CC.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
						LEFT OUTER JOIN dbo.Examinetics$Contract CC1 ON CC1.contract_no = CC.prior_contract_no
			ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0
															AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'NURSE FEE', 'SCANNING', 'RESPIRATOR LOAN FEE'	
																				, 'MAILING FEE', 'WEEKEND UPCHARGE', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED', 'OTHER', 'MINIMUM','NOTE', 'OCCUSCAN'
																				, 'OT - MMP UNIT', 'OT - PLHCP', 'OT - PHYSICIAN FEE', 'PHLEBOTOMIST', 'SETUP', 'PLHCP', 'DAY - 4SALUX / UNIT'))
													OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.Contract_No
						AND P.product_no = WOL.No_
		LEFT OUTER JOIN
			(
				SELECT WO_No
						, WO_Status
				FROM dbo.uv_WO_Status
				WHERE WO_Status NOT IN ('LOST', 'CANCELLED')
			) SP ON SP.WO_No = WOH.[Prior Work Order No_]
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_HDays)))	AS OHS_HDays
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_Tech_Days)))	AS Tech_Days
						, CONVERT(VARCHAR(20), SUM(DISTINCT Tech_Service_Days))		AS Tech_Service_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR WOL_Item = 'TECH FEE' THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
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
								, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Tech_Service_Days
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'COTTON DUST') --, 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
			OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
			OR @PARM_OPEN IS NULL)
		AND C.[Company No_] NOT IN ('100000')
		--AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)
		--AND WOH.No_ = '568127'

		--SELECT sum(Data_Values) FROM #TBL_TEMP where WOL_No = 'DAY- 4M / 1 OHS' 

INSERT INTO #TBL_PREV
	SELECT	T.Customer_No
			, T.WO_No
			, T.Prior_WO_No AS PREV_WO_No
			, COALESCE(WOL.PREV_DAY_WOL_Item, T.WOL_No COLLATE Latin1_General_100_CI_AS) AS PREV_WOL_Item
			, CONVERT(INT, CASE WHEN COALESCE(WOL.PREV_DAY_WOL_Item, T.WOL_No COLLATE Latin1_General_100_CI_AS) = 'TECH FEE' THEN P.Price ELSE COALESCE(WOL.PREV_WOL_Price, P.Price, 0) END) AS PREV_Price
	FROM #TBL_TEMP T
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
						, CASE	WHEN No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN No_ IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN No_ IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								WHEN No_ IN ('NURSE FEE', 'PLHCP') THEN 'PHYSICIAN FEE' 
								ELSE No_ END AS PREV_DAY_WOL_Item
						, Price AS PREV_WOL_Price
				FROM dbo.[Examinetics$Work Order Line]
			) WOL ON WOL.WO_No = T.Prior_WO_No COLLATE Latin1_General_100_CI_AS
				AND (WOL.PREV_DAY_WOL_Item = T.WOL_No COLLATE Latin1_General_100_CI_AS
					OR (CHARINDEX('HDAY', WOL.PREV_DAY_WOL_Item) > 0 AND LEFT(T.WOL_No, 3) = 'DAY')
					OR (LEFT(WOL.PREV_DAY_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
		LEFT OUTER JOIN
			(
				SELECT	contract_no AS Contract_No
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								ELSE product_no END AS Product_No
						, MAX(price) AS Price
				FROM dbo.Examinetics$Pricing 
				GROUP BY contract_no
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								ELSE product_no END
			) P ON P.Contract_No = T.PREV_Contract_No COLLATE Latin1_General_100_CI_AS
				AND P.Product_No = T.WOL_No COLLATE Latin1_General_100_CI_AS

		--SELECT sum(PREV_Price)  FROM #TBL_PREV where PREV_WOL_Item = 'DAY- 4M / 1 OHS'

INSERT INTO #TBL_FINAL
	SELECT	Company_No
			, Customer_No
			, New_Customer
			, Yr_Sort
			, Yr
			, Yr_Label
			, WO_No
			, OHS_Days
			, OHS_HDays
			, Tech_Days
			, Tech_Service_Days
			, Revenue
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, WOL_No
			, AVG(Data_Values) AS Data_Values
	FROM #TBL_TEMP
	GROUP BY Company_No
			, Customer_No				
			, New_Customer
			, Yr_Sort
			, Yr
			, Yr_Label
			, WO_No
			, OHS_Days
			, OHS_HDays
			, Tech_Days
			, Tech_Service_Days
			, Revenue
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END
			, WOL_No

INSERT INTO #TBL_FINAL
	SELECT	T.Company_No
			, T.Customer_No				
			, T.New_Customer
			, 2 AS Yr_Sort
			, T.Yr - 1 AS Yr
			, CONVERT(VARCHAR(10), T.Yr - 1) AS Yr_Label
			, T.WO_No
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR L.PREV_WOL_Item = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item) AS WOL_No
			, AVG(CASE	WHEN T.WOL_No = 'TECH FEE' AND L.PREV_WOL_Item = 'TECH FEE' AND T.Company_No = '110338' THEN T.Data_Values ELSE	CONVERT(INT, COALESCE(L.PREV_Price, LH.PREV_Price, 0)) END) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_PREV L ON L.Customer_No = T.Customer_No
								AND L.PREV_WOL_Item = T.WOL_No
		LEFT OUTER JOIN #TBL_PREV LH ON LH.Customer_No = T.Customer_No
							AND ((LH.PREV_WOL_Item = 'HDAY- 4M / 1 OHS' AND T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.PREV_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
	WHERE (L.PREV_WOL_Item IS NOT NULL OR LH.PREV_WOL_Item IS NOT NULL)
	GROUP BY T.Company_No
			, T.Customer_No				
			, T.New_Customer
			, T.Yr - 1
			, CONVERT(VARCHAR(10), T.Yr - 1)
			, T.WO_No
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR L.PREV_WOL_Item = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item)

	SELECT sum(Data_Values) FROM #TBL_FINAL where WOL_No = 'DAY- 4M / 1 OHS'

INSERT INTO #TBL_FINAL	
	SELECT	DISTINCT T.Company_No
			, T.Customer_No				
			, T.New_Customer
			, 2 AS Yr_Sort
			, T.Yr - 1  AS Yr
			, CONVERT(VARCHAR(2), RIGHT(T.Yr, 2)) + '''v' + CONVERT(VARCHAR(2), RIGHT(T.Yr - 1, 2)) + '''' AS Yr_Label
			, T.WO_No
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, 'Total Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, CASE	WHEN T.Company_No = '102457' AND LEFT(T.WOL_No, 3) = 'DAY' THEN COALESCE(200 * T.OHS_Days, 0)
					WHEN LEFT(T.WOL_No, 3) = 'DAY'			THEN COALESCE(T.Data_Values * T.OHS_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.OHS_Days, 0)
					WHEN CHARINDEX('TECH', T.WOL_No) > 0	THEN COALESCE(T.Data_Values * T.Tech_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Days, 0)
					WHEN LEFT(T.WOL_No, 4) = 'HDAY'			THEN COALESCE(T.Data_Values * (T.OHS_HDays * 2), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_HDays * 2), 0)
					WHEN CHARINDEX('SAFETY', T.WOL_No) > 0	THEN 
						CASE WHEN COALESCE(T.OHS_Days + (T.OHS_HDays * 2), 0) > 0 
							THEN COALESCE(T.Data_Values * (T.OHS_Days + (T.OHS_HDays * 2)), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_Days + (T.OHS_HDays * 2)), 0)
							ELSE COALESCE(T.Data_Values * T.Tech_Service_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Service_Days, 0) END
					--WHEN CHARINDEX('SAFETY', T.WOL_No) > 0	THEN 
					--	CASE WHEN COALESCE(T.OHS_Days + (T.OHS_HDays * 2) + T.Tech_Days, 0) > 0 
					--		THEN COALESCE(T.Data_Values * T.Tech_Service_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Service_Days, 0) END
					ELSE COALESCE(T.Data_Values, 0) - COALESCE(L.Data_Values, LH.Data_Values, 0) END AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.WO_No = T.WO_No
							AND L.WOL_No = T.WOL_No
							AND L.Yr_Sort = 2
		LEFT OUTER JOIN #TBL_FINAL LH ON LH.WO_No = T.WO_No
							AND ((LH.WOL_No = 'HDAY- 4M / 1 OHS' AND  T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.WOL_No, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
							AND LH.Yr_Sort = 2
	WHERE T.Yr_Sort = 1
		AND ((L.WOL_No IS NOT NULL OR LH.WOL_No IS NOT NULL)
			OR T.WOL_No = 'SAFETY SANI FUEL/ENERGY')

	--SELECT distinct WO_No, Revenue FROM #TBL_FINAL order by WO_No

	SELECT	Yr_Sort
			, Yr
			, Yr_Label
			, T2.Total_Revenue
			, T2.Existing_Revenue
			, T2.New_Revenue
			, CASE WHEN CHARINDEX('DAY', T.WOL_No) > 0 OR CHARINDEX('TECH FEE', T.WOL_No) > 0 THEN 'Day Rates' ELSE 'Surcharges' END AS SubCategory
			, CASE	WHEN T.WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
					WHEN T.WOL_No LIKE 'DAY- 4%' OR T.WOL_No LIKE 'HDAY- 4%' THEN 2
					WHEN T.WOL_No LIKE 'DAY- 8%' OR T.WOL_No LIKE 'HDAY- 8%' THEN 3
					WHEN T.WOL_No LIKE 'DAY- NUT%' THEN 4
					WHEN T.WOL_No = 'TECH FEE' THEN 5
					WHEN T.WOL_No IN ('Days', 'Rev') THEN 9
					ELSE 6 END AS WOL_Sort
			, WOL_No
			, SUM(Data_Values) AS Data_Values
	FROM #TBL_FINAL T
		CROSS JOIN
			(
				SELECT SUM(Revenue) AS Total_Revenue
						, SUM(CASE WHEN New_Customer = 'EXISTING' THEN Revenue ELSE 0 END) AS Existing_Revenue
						, SUM(CASE WHEN New_Customer <> 'EXISTING' THEN Revenue ELSE 0 END) AS New_Revenue
				FROM
				(
					SELECT	DISTINCT WO_No
							, New_Customer
							, Revenue
					FROM #TBL_TEMP
				) T1
			) T2
	WHERE WOL_Price_Category = 'Total Pricing Inc'
		AND ((New_Customer = 'NEW' AND Yr_Sort = 1)
				OR New_Customer = 'EXISTING')
	GROUP BY Yr_Sort
			, Yr
			, Yr_Label
			, T2.Total_Revenue
			, T2.Existing_Revenue
			, T2.New_Revenue
			, CASE WHEN CHARINDEX('DAY', WOL_No) > 0 OR CHARINDEX('TECH FEE', WOL_No) > 0 THEN 'Day Rates' ELSE 'Surcharges' END
			, CASE	WHEN WOL_No LIKE 'DAY- 4%' OR WOL_No LIKE 'HDAY- 4%' THEN 1
					WHEN WOL_No LIKE 'DAY- 8%' OR WOL_No LIKE 'HDAY- 8%' THEN 2
					WHEN WOL_No LIKE 'DAY- NUT%' THEN 3
					WHEN WOL_No = 'TECH FEE' THEN 4
					WHEN WOL_No IN ('Days', 'Rev') THEN 9
					ELSE 5 END 
			, WOL_No
ORDER BY WOL_Sort
	, Yr DESC
*/