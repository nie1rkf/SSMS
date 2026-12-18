
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)
DECLARE @PARM_WARNING	INT

SET @PARM_START	= '12/29/2024'
SET @PARM_STOP	= '12/27/2025'
--SET @PARM_OPEN	= 'BOOKED'
SET @PARM_SALESCODE = NULL
SET @PARM_WARNING = 0  -- 0 = No Warning; 1 = Warnings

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
	, Region_Name	VARCHAR(30)	
	, Region_Type	VARCHAR(30)	
	, Customer_CreateDate	DATETIME
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Date_Requested DATETIME
	, Date_Verbal	 DATETIME
	, Date_Booked	 DATETIME
	, Service_Type	VARCHAR(20)
	, SalesPerson	VARCHAR(10)
	, SalesNote		VARCHAR(800)
	, FinanceNote	VARCHAR(800)
	, YOY_Note		VARCHAR(800)
	, CRM_Note		VARCHAR(800)
	, CSC			VARCHAR(65)
	, New_Customer	VARCHAR(20)
	, Prior_WO_No	VARCHAR(20)
	, Prior_WO_Date	DATETIME
	, Warning_Checked DATETIME
	, Warning_Reason VARCHAR(20)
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
	, Service_Date	DATETIME
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Tech_Service_Days	INT
	, Unit_Days		DEC(10,1)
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
	, Region_Name	VARCHAR(30)	
	, Region_Type	VARCHAR(30)	
	, Customer_CreateDate	DATETIME
	, Service_Type	VARCHAR(20)
	, SalesPerson	VARCHAR(10)
	, SalesNote		VARCHAR(800)
	, FinanceNote	VARCHAR(800)
	, YOY_Note		VARCHAR(800)
	, CRM_Note		VARCHAR(800)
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
	, Prior_WO_No	VARCHAR(20)
	, Prior_WO_Date	DATETIME
	, Prior_Period_No	INT
	, Warning_Checked DATETIME
	, Warning_Reason VARCHAR(20)
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Date_Requested DATETIME
	, Date_Verbal	 DATETIME
	, Date_Booked	 DATETIME
	, Service_Date	DATETIME
	, Unit_Days		DEC(10,1)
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
	SELECT	DISTINCT C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.[Service State]	AS Customer_State
			, RM.name				AS Region_Name
			, RM.type				AS Region_Type
			, C.creation_date		AS Customer_CreateDated
			, WOH.No_				AS WO_No
			, S.WO_Status			AS WO_Status
			, NULLIF(WOH.date_requested, '17530101') AS Date_Requested
			, NULLIF(WOH.date_verbal, '17530101')	 AS Date_Verbal
			, NULLIF(WOH.date_booked, '17530101')	 AS Date_Booked
			, WOH.service_type		AS Service_Type
			, C.[Salesperson Code]	AS SalesPerson
			, STUFF((SELECT ';' + COM.Comment
					FROM dbo.[Examinetics$Comment Line] COM 
						INNER JOIN
							(
								SELECT	No_ AS Customer_No
										, MAX(Date) AS MAX_DTE
								FROM dbo.[Examinetics$Comment Line]
								WHERE Role = 'SALES'
								GROUP BY No_
							) M ON M.Customer_No = COM.No_
								AND M.MAX_DTE = COM.Date
					WHERE COM.No_ = CC.customer_no
						AND COM.Role = 'SALES'
					FOR XML PATH('')),1,1,'') AS SalesNote
			, STUFF((SELECT ';' + COM.Comment
					FROM dbo.[Examinetics$Comment Line] COM 
						INNER JOIN
							(
								SELECT	No_ AS Customer_No
										, MAX(Date) AS MAX_DTE
								FROM dbo.[Examinetics$Comment Line]
								WHERE Role = 'FINANCE'
								GROUP BY No_
							) M ON M.Customer_No = COM.No_
								AND M.MAX_DTE = COM.Date
					WHERE COM.No_ = CC.customer_no
						AND COM.Role = 'FINANCE'
					FOR XML PATH('')),1,1,'') AS FinanceNote
			, STUFF((SELECT ';' + COM.Comment
					FROM dbo.[Examinetics$Work Order Comment] COM 
						INNER JOIN
							(
								SELECT	[Document No_] AS WO_No
										, MAX(Date) AS MAX_DTE
								FROM dbo.[Examinetics$Work Order Comment]
								WHERE Code = 'YOY'
								GROUP BY [Document No_]
							) M ON M.WO_No = COM.[Document No_]
								AND M.MAX_DTE = COM.Date
					WHERE COM.[Document No_] = WOH.No_
						AND COM.Code = 'YOY'
					FOR XML PATH('')),1,1,'') AS YOY_Note
			, STUFF((SELECT ';' + COM.Comment
					FROM dbo.[Examinetics$Work Order Comment] COM 
						INNER JOIN
							(
								SELECT	[Document No_] AS WO_No
										, MAX(Date) AS MAX_DTE
								FROM dbo.[Examinetics$Work Order Comment]
								WHERE Code = 'CRM'
								GROUP BY [Document No_]
							) M ON M.WO_No = COM.[Document No_]
								AND M.MAX_DTE = COM.Date
					WHERE COM.[Document No_] = WOH.No_
						AND COM.Code = 'CRM'
					FOR XML PATH('')),1,1,'') AS CRM_Note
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
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_Date
			, NULLIF(WOH.warning_chkd_date, '1/1/1753') AS Warning_Checked
			, NULLIF(WOH.warning_reason, '')	AS Warning_Reason
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL 
					THEN CASE WHEN S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear - 1 
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END END 
					ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_PREV_Contract_No
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') END AS PREV_Contract_No
			, CC.Contract_No		AS Contract_No
			, CC.contract_type		AS Contract_Type
			, CASE WHEN CC.link <> '' THEN 'X' END	AS Contract_Link
			, CON.Name				AS Contract_Contact
			, COALESCE((SELECT DISTINCT 1 FROM dbo.Examinetics$Pricing WHERE contract_no = CC.Contract_No AND CHARINDEX('HDAY', product_no) > 0), 0) AS HDAY
			, CC.end_date			AS Expire_Date
			, 1						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, CONVERT(VARCHAR(10), D.AccountingPeriodYear) AS Yr_Label
			, D.AccountingPeriodNumber	AS Period_No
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
		INNER JOIN dbo.Examinetics$Contract CC ON CC.contract_no = WOH.contract_no
		INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND (WOL.Type = 'CHARGE' 
															AND WOL.Price <> 0
															AND (WOL.No_ NOT IN ('CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'NURSE FEE', 'SCANNING', 'RESPIRATOR LOAN FEE'	
																				, 'MAILING FEE', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED', 'OTHER', 'MINIMUM','NOTE', 'OCCUSCAN'
																				, 'OT - MMP UNIT', 'OT - PLHCP', 'OT - PHYSICIAN FEE', 'PHLEBOTOMIST', 'SETUP', 'PLHCP', 'DAY - 4SALUX / UNIT')
																	OR (WOL.Type = 'TEST' AND WOL.Price <> 0 AND WOL.No_ = '1810')))
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.Contract_No
											AND P.product_no = WOL.No_
		-- Previous WO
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
							, CASE	WHEN CHARINDEX('TECH FEE', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR CHARINDEX('TECH FEE', WOL_Item) > 0 THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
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
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
			OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
			OR @PARM_OPEN IS NULL)
		AND C.[Company No_] NOT IN ('100000')
		AND ((NULLIF(WOH.warning_reason, '') IS NULL AND @PARM_WARNING = 0) OR @PARM_WARNING = 1)
		--AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)
		and woh.No_ = '702802'
		--SELECT Contract_No, WO_No, Data_Values FROM #TBL_TEMP where WOL_No = 'HDAY- 4SALUX / UNIT' ORDER BY WO_No

		--select * from #TBL_TEMP

INSERT INTO #TBL_PREV
	SELECT	DISTINCT T.Customer_No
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
	WHERE T.WOL_No NOT LIKE '%DISC%'	

	--	SELECT * FROM #TBL_PREV

INSERT INTO #TBL_FINAL
	SELECT	T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Region_Type
			, T.Customer_CreateDate
			, T.Service_Type
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CRM_Note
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
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, D.AccountingPeriodNumber AS Prior_Period_No
			, T.Warning_Checked
			, T.Warning_Reason
			, T.WO_No
			, T.WO_Status
			, T.Date_Requested
			, T.Date_Verbal
			, T.Date_Booked
			, T.Service_Date
			, T.Unit_Days
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE	WHEN (CHARINDEX('DAY', T.WOL_No) > 0 OR T.WOL_No = 'TECH FEE') THEN 'Contract Pricing' 
					WHEN T.WOL_No LIKE '%DISC%' THEN ''
					ELSE 'Pricing' END AS WOL_Price_Category
			, T.WOL_No
			, AVG(T.Data_Values) AS Data_Values
	FROM #TBL_TEMP T
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = T.Prior_WO_Date
	GROUP BY T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Region_Type
			, T.Customer_CreateDate
			, T.Service_Type
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CRM_Note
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
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, D.AccountingPeriodNumber
			, T.Warning_Checked
			, T.Warning_Reason
			, T.WO_No
			, T.WO_Status
			, T.Date_Requested
			, T.Date_Verbal
			, T.Date_Booked
			, T.Service_Date
			, T.Unit_Days
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE	WHEN (CHARINDEX('DAY', T.WOL_No) > 0 OR T.WOL_No = 'TECH FEE') THEN 'Contract Pricing' 
					WHEN T.WOL_No LIKE '%DISC%' THEN ''
					ELSE 'Pricing' END
			, T.WOL_No

	--select * from #TBL_FINAL

INSERT INTO #TBL_FINAL
	SELECT	T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Region_Type
			, T.Customer_CreateDate
			, T.Service_Type
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CRM_Note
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
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.Prior_Period_No
			, T.Warning_Checked
			, T.Warning_Reason
			, T.WO_No
			, T.WO_Status
			, T.Date_Requested
			, T.Date_Verbal
			, T.Date_Booked
			, T.Service_Date
			, T.Unit_Days
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR CHARINDEX('TECH FEE', L.PREV_WOL_Item) > 0) THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item) AS WOL_No
			, AVG(CASE	WHEN CHARINDEX('TECH FEE',T.WOL_No) > 0 AND CHARINDEX('TECH FEE', L.PREV_WOL_Item) > 0 AND T.Company_No = '110338' THEN T.Data_Values ELSE	CONVERT(INT, COALESCE(L.PREV_Price, LH.PREV_Price, 0)) END) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_PREV L ON L.Customer_No = T.Customer_No
								AND L.WO_No = T.WO_No
								AND L.PREV_WOL_Item = T.WOL_No
		LEFT OUTER JOIN #TBL_PREV LH ON LH.Customer_No = T.Customer_No
							AND LH.WO_No = T.WO_No
							AND ((LH.PREV_WOL_Item = 'HDAY- 4M / 1 OHS' AND T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.PREV_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
	WHERE (L.PREV_WOL_Item IS NOT NULL OR LH.PREV_WOL_Item IS NOT NULL)
		AND T.WOL_No NOT LIKE '%DISC%'
	GROUP BY T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Region_Type
			, T.Customer_CreateDate
			, T.Service_Type
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CRM_Note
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
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.Prior_Period_No
			, T.Warning_Checked
			, T.Warning_Reason
			, T.WO_No
			, T.WO_Status
			, T.Date_Requested
			, T.Date_Verbal
			, T.Date_Booked
			, T.Service_Date
			, T.Unit_Days
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR CHARINDEX('TECH FEE', L.PREV_WOL_Item) > 0) THEN 'Contract Pricing' ELSE 'Pricing' END
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item)

  --select * from #TBL_FINAL

INSERT INTO #TBL_FINAL	
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Region_Type
			, T.Customer_CreateDate
			, T.Service_Type
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CRM_Note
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
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.Prior_Period_No
			, T.Warning_Checked
			, T.Warning_Reason
			, T.WO_No
			, T.WO_Status
			, T.Date_Requested
			, T.Date_Verbal
			, T.Date_Booked
			, T.Service_Date
			, T.Unit_Days
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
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
								OR (LEFT(LH.WOL_No, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
							AND LH.Yr_Sort = 2
	WHERE T.Yr_Sort = 1
		AND ((L.WOL_No IS NOT NULL OR LH.WOL_No IS NOT NULL)
			OR T.WOL_No IN ('SAFETY SANI FUEL/ENERGY', 'SURCHARGE ROUTED'))
		AND T.WOL_No NOT LIKE '%DISC%'

	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_State
			, T.Region_Name
			, T.Region_Type
			, T.Customer_CreateDate
			, T.Service_Type
			, T.SalesPerson
			, T.SalesNote
			, T.FinanceNote
			, T.YOY_Note
			, T.CRM_Note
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
			, T.Prior_WO_No
			, T.Prior_WO_Date
			, T.Prior_Period_No
			, T.Warning_Checked
			, T.Warning_Reason
			, T.WO_No
			, T.WO_Status
			, T.Date_Requested
			, T.Date_Verbal
			, T.Date_Booked
			, T.Service_Date
			, T.Unit_Days
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, 'Total Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, CASE	WHEN LEFT(T.WOL_No, 3) = 'DAY' OR LEFT(T.WOL_No, 4) = 'XRAY' THEN COALESCE(T.Data_Values * T.OHS_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.OHS_Days, 0)
					WHEN LEFT(T.WOL_No, 4) = 'HDAY'	THEN COALESCE(T.Data_Values * (T.OHS_HDays * 2), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_HDays * 2), 0)
					WHEN CHARINDEX('TECH FEE', T.WOL_No) > 0	THEN COALESCE(T.Data_Values * T.Tech_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Days, 0)
					WHEN CHARINDEX('SAFETY', T.WOL_No) > 0 OR CHARINDEX('SURCHARGE', T.WOL_No) > 0 THEN 
						CASE WHEN COALESCE(T.OHS_Days + (T.OHS_HDays * 2), 0) > 0 
							THEN COALESCE(T.Data_Values * (T.OHS_Days + (T.OHS_HDays * 2)), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_Days + (T.OHS_HDays * 2)), 0)
							ELSE COALESCE(T.Data_Values * T.Tech_Service_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Service_Days, 0) END
				--WHEN CHARINDEX('SURCHARGE', T.WOL_No) > 0 THEN 
				--	CASE WHEN COALESCE(T.OHS_Days + (T.OHS_HDays * 2), 0) > 0 
				--		THEN COALESCE(T.Data_Values * (T.Unit_Days + T.OHS_Days + T.Tech_Days + (T.OHS_HDays * 2)), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.Unit_Days + T.OHS_Days + T.Tech_Days + (T.OHS_HDays * 2)), 0)
				--		ELSE COALESCE(T.Data_Values * T.Tech_Service_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Service_Days, 0) END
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
			OR T.WOL_No IN ('SAFETY SANI FUEL/ENERGY', 'SURCHARGE ROUTED'))
		AND T.WOL_No NOT LIKE '%DISC%'

--SELECT * FROM #TBL_FINAL

SELECT	T.Company_No				
		, T.Company_Name				
		, T.Customer_No				
		, T.Customer_Name
		, T.Customer_State
		, T.Region_Name
		, T.Region_Type
		, T.Customer_CreateDate
		, T.Service_Type
		, T.SalesPerson
		, T.SalesNote
		, T.FinanceNote
		, T.YOY_Note
		, T.CRM_Note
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
		, T.Prior_WO_No
		, T.Prior_WO_Date
		, T.Prior_Period_No
		, T.Warning_Checked
		, T.Warning_Reason
		, T.WO_No
		, T.WO_Status
		, T.Date_Requested
		, T.Date_Verbal
		, T.Date_Booked
		, T.Service_Date
		, T.Unit_Days
		, T.OHS_Days
		, T.OHS_HDays
		, T.Tech_Days
		, T.OHS_Days + T.OHS_HDays + T.Tech_Days AS Total_OHS_Days
		, T.Revenue
		, CASE	WHEN CHARINDEX('DAY', T.WOL_No) > 0 OR CHARINDEX('TECH FEE', T.WOL_No) > 0 THEN 'Day Rates' 
				WHEN T.WOL_No LIKE '%DISC%' THEN 'Discount'
				ELSE 'Surcharges' END AS SubCategory
		, CASE	WHEN T.WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
				WHEN T.WOL_No LIKE 'DAY- 4%' OR T.WOL_No LIKE 'HDAY- 4%' THEN 2
				WHEN T.WOL_No LIKE 'DAY- 8%' OR T.WOL_No LIKE 'HDAY- 8%' THEN 3
				WHEN T.WOL_No LIKE 'DAY- NUT%' THEN 4
				WHEN T.WOL_No = 'TECH FEE' THEN 5
				WHEN T.WOL_No LIKE '%DISC%' THEN 7
				WHEN T.WOL_No IN ('Days', 'Rev') THEN 9
				ELSE 6 END AS WOL_Sort
		, T.WOL_No
		, CASE	WHEN T.WOL_Price_Category IN ('Contract Pricing', 'Pricing') THEN 1
				WHEN T.WOL_Price_Category = 'Daily Pricing Inc'	THEN 2
				WHEN T.WOL_Price_Category = 'Total Pricing Inc'	THEN 3
				ELSE 4 END AS WOL_Price_Category_Sort
		, T.WOL_Price_Category
		, CASE WHEN T.WOL_No <> 'Contract' THEN '''$''0;(''$''0)' END AS Data_Format
		, T.Data_Values
FROM #TBL_FINAL T
WHERE ((New_Customer = 'NEW' AND Yr_Sort = 1)
	OR New_Customer = 'EXISTING')
ORDER BY Company_Name
		, Service_Date


/*
--========================================================================================================================================================
-- EXAM Period Summary page
--========================================================================================================================================================
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)
DECLARE @PARM_WARNING	INT

SET @PARM_START	= '1/1/2023'
SET @PARM_STOP	= '12/31/2023'
SET @PARM_OPEN	= 'BOOKED'
SET @PARM_SALESCODE = NULL
SET @PARM_WARNING = 1

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Period				INT
	, Period_Name		VARCHAR(50)
	, WO_No				VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, Service_Date		DATETIME
	, New_Customer		VARCHAR(20)
	, Total_OHS_Days	DEC(10,1)
	, Revenue			INT
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT D.AccountingPeriodNumber	AS Period
			, D.AccountingPeriodName	AS Period_Name
			, WOH.No_					AS WO_No
			, WOH.[Customer No_]		AS Customer_No
			, S.Service_Date			AS Service_Date
			, WOH.[New Customer]		AS New_Customer
			, OHS.OHS_Days + OHS.OHS_HDays + OHS.Tech_Days	AS Total_OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								AND (WOL.Type = 'CHARGE' 
										AND WOL.Price <> 0
										AND (WOL.No_ NOT IN ('CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'NURSE FEE', 'SCANNING', 'RESPIRATOR LOAN FEE'	
															, 'MAILING FEE', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED', 'OTHER', 'MINIMUM','NOTE', 'OCCUSCAN'
															, 'OT - MMP UNIT', 'OT - PLHCP', 'OT - PHYSICIAN FEE', 'PHLEBOTOMIST', 'SETUP', 'PLHCP', 'DAY - 4SALUX / UNIT')
												OR (WOL.Type = 'TEST' AND WOL.Price <> 0 AND WOL.No_ = '1810')))
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS OHS_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
					, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN CHARINDEX('TECH FEE', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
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
			) OHS ON OHS.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
			OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
			OR @PARM_OPEN IS NULL)
		AND C.[Company No_] NOT IN ('100000')
		AND ((NULLIF(WOH.warning_reason, '') IS NULL AND @PARM_WARNING = 0) OR @PARM_WARNING = 1)
		AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)


SELECT	Period
		, Period_Name
		, New_Customer
		, SUM(Total_OHS_Days) AS Total_OHS_Days
		, SUM(Revenue)		AS Revenue
FROM #TBL_TEMP
GROUP BY Period
		, Period_Name
		, New_Customer
ORDER BY Period
		, New_Customer

*/
/*
--========================================================================================================================================================
-- EXAM_All_Price_Inc
--========================================================================================================================================================
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)
DECLARE @PARM_WARNING	INT

SET @PARM_START	= '12/31/2023'
SET @PARM_STOP	= '12/28/2024'
--SET @PARM_OPEN	= 'BOOKED'
SET @PARM_SALESCODE = NULL
SET @PARM_WARNING = 1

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
	--, HDAY					INT
	, OHS_Days				DEC(10,1)
	, OHS_HDays				DEC(10,1)
	, Tech_Days				DEC(10,1)
	, Tech_Service_Days		INT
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
	SELECT	DISTINCT C.[Company No_] AS Company_No
			, WOH.[Customer No_]	AS Customer_No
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
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_Date
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL 
					THEN CASE WHEN S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear - 1 
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END END 
					ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_PREV_Contract_No
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') END AS PREV_Contract_No
			, CC.Contract_No		AS Contract_No
			, 1						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, CONVERT(VARCHAR(10), D.AccountingPeriodYear) AS Yr_Label
			, WOH.No_				AS WO_No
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
		INNER JOIN dbo.Examinetics$Contract CC ON CC.contract_no = WOH.contract_no
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND (WOL.Type = 'CHARGE' 
															AND WOL.Price <> 0
															AND (WOL.No_ NOT IN ('CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'NURSE FEE', 'SCANNING', 'RESPIRATOR LOAN FEE'	
																				, 'MAILING FEE', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED', 'OTHER', 'MINIMUM','NOTE', 'OCCUSCAN'
																				, 'OT - MMP UNIT', 'OT - PLHCP', 'OT - PHYSICIAN FEE', 'PHLEBOTOMIST', 'SETUP', 'PLHCP', 'DAY - 4SALUX / UNIT')
																	OR (WOL.Type = 'TEST' AND WOL.Price <> 0 AND WOL.No_ = '1810')))
																	--OR WOL.No_ NOT LIKE 'DISC%'))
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
							, CASE	WHEN CHARINDEX('TECH FEE', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR CHARINDEX('TECH FEE', WOL_Item) > 0 THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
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
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
			OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
			OR @PARM_OPEN IS NULL)
		AND C.[Company No_] NOT IN ('100000')
		AND ((NULLIF(WOH.warning_reason, '') IS NULL AND @PARM_WARNING = 0) OR @PARM_WARNING = 1)
		--AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)

	--	SELECT * FROM #TBL_TEMP where WO_No = '627714'
		
INSERT INTO #TBL_PREV
	SELECT	DISTINCT T.Customer_No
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
	WHERE T.WOL_No NOT LIKE '%DISC%'	

	--SELECT * FROM #TBL_PREV

INSERT INTO #TBL_FINAL
	SELECT	T.Company_No				
			, T.Customer_No				
			, T.New_Customer
			, T.Yr_Sort
			, T.Yr
			, T.Yr_Label
			, T.WO_No
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE	WHEN (CHARINDEX('DAY', T.WOL_No) > 0 OR T.WOL_No = 'TECH FEE') THEN 'Contract Pricing' 
					WHEN T.WOL_No LIKE '%DISC%' THEN ''
					ELSE 'Pricing' END AS WOL_Price_Category
			, T.WOL_No
			, AVG(T.Data_Values) AS Data_Values
	FROM #TBL_TEMP T
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = T.Prior_WO_Date
	GROUP BY T.Company_No				
			, T.Customer_No				
			, T.New_Customer
			, T.Yr_Sort
			, T.Yr
			, T.Yr_Label
			, T.WO_No
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Tech_Service_Days
			, T.Revenue
			, CASE	WHEN (CHARINDEX('DAY', T.WOL_No) > 0 OR T.WOL_No = 'TECH FEE') THEN 'Contract Pricing' 
					WHEN T.WOL_No LIKE '%DISC%' THEN ''
					ELSE 'Pricing' END
			, T.WOL_No

	--select * from #TBL_FINAL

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
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR CHARINDEX('TECH FEE', L.PREV_WOL_Item) > 0) THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item) AS WOL_No
			, AVG(CASE	WHEN CHARINDEX('TECH FEE',T.WOL_No) > 0 AND CHARINDEX('TECH FEE', L.PREV_WOL_Item) > 0 AND T.Company_No = '110338' THEN T.Data_Values ELSE	CONVERT(INT, COALESCE(L.PREV_Price, LH.PREV_Price, 0)) END) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_PREV L ON L.Customer_No = T.Customer_No
								AND L.WO_No = T.WO_No
								AND L.PREV_WOL_Item = T.WOL_No
		LEFT OUTER JOIN #TBL_PREV LH ON LH.Customer_No = T.Customer_No
							AND LH.WO_No = T.WO_No
							AND ((LH.PREV_WOL_Item = 'HDAY- 4M / 1 OHS' AND T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.PREV_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
	WHERE (L.PREV_WOL_Item IS NOT NULL OR LH.PREV_WOL_Item IS NOT NULL)
		AND T.WOL_No NOT LIKE '%DISC%'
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
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR CHARINDEX('TECH FEE', L.PREV_WOL_Item) > 0) THEN 'Contract Pricing' ELSE 'Pricing' END
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item)


  --select * from #TBL_FINAL

INSERT INTO #TBL_FINAL	
	SELECT DISTINCT	T.Company_No				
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
			, 'Daily Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, CASE WHEN T.Company_No = '102457' AND LEFT(T.WOL_No, 3) = 'DAY' THEN 200 ELSE COALESCE(T.Data_Values - COALESCE(L.Data_Values, LH.Data_Values), T.Data_Values, 0) END AS Data_Values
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
			OR T.WOL_No IN ('SAFETY SANI FUEL/ENERGY', 'SURCHARGE ROUTED'))
		AND T.WOL_No NOT LIKE '%DISC%'

	UNION ALL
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
			, CASE	WHEN LEFT(T.WOL_No, 3) = 'DAY' OR LEFT(T.WOL_No, 4) = 'XRAY' THEN COALESCE(T.Data_Values * T.OHS_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.OHS_Days, 0)
					WHEN LEFT(T.WOL_No, 4) = 'HDAY'	THEN COALESCE(T.Data_Values * (T.OHS_HDays * 2), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_HDays * 2), 0)
					WHEN CHARINDEX('TECH FEE', T.WOL_No) > 0	THEN COALESCE(T.Data_Values * T.Tech_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Days, 0)
					WHEN CHARINDEX('SAFETY', T.WOL_No) > 0 OR CHARINDEX('SURCHARGE', T.WOL_No) > 0 THEN 
						CASE WHEN COALESCE(T.OHS_Days + (T.OHS_HDays * 2), 0) > 0 
							THEN COALESCE(T.Data_Values * (T.OHS_Days + (T.OHS_HDays * 2)), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_Days + (T.OHS_HDays * 2)), 0)
							ELSE COALESCE(T.Data_Values * T.Tech_Service_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Service_Days, 0) END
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
			OR T.WOL_No IN ('SAFETY SANI FUEL/ENERGY', 'SURCHARGE ROUTED'))
		AND T.WOL_No NOT LIKE '%DISC%'

--SELECT * FROM #TBL_FINAL

	SELECT	T.Yr_Sort
			, T.Yr
			, T.Yr_Label
			, T2.Total_Revenue
			, T2.Existing_Revenue
			, T2.New_Revenue
			, CASE	WHEN CHARINDEX('DAY', T.WOL_No) > 0 OR CHARINDEX('TECH FEE', T.WOL_No) > 0 THEN 'Day Rates' 
					WHEN T.WOL_No LIKE '%DISC%' THEN 'Discount'
					ELSE 'Surcharges' END AS SubCategory
			, CASE	WHEN T.WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
					WHEN T.WOL_No LIKE 'DAY- 4%' OR T.WOL_No LIKE 'HDAY- 4%' THEN 2
					WHEN T.WOL_No LIKE 'DAY- 8%' OR T.WOL_No LIKE 'HDAY- 8%' THEN 3
					WHEN T.WOL_No LIKE 'DAY- NUT%' THEN 4
					WHEN T.WOL_No = 'TECH FEE' THEN 5
					WHEN T.WOL_No LIKE '%DISC%' THEN 7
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
	GROUP BY T.Yr_Sort
			, T.Yr
			, T.Yr_Label
			, T2.Total_Revenue
			, T2.Existing_Revenue
			, T2.New_Revenue
			, CASE	WHEN CHARINDEX('DAY', T.WOL_No) > 0 OR CHARINDEX('TECH FEE', T.WOL_No) > 0 THEN 'Day Rates' 
					WHEN T.WOL_No LIKE '%DISC%' THEN 'Discount'
					ELSE 'Surcharges' END
			, CASE	WHEN WOL_No LIKE 'DAY- 4%' OR WOL_No LIKE 'HDAY- 4%' THEN 1
					WHEN WOL_No LIKE 'DAY- 8%' OR WOL_No LIKE 'HDAY- 8%' THEN 2
					WHEN WOL_No LIKE 'DAY- NUT%' THEN 3
					WHEN WOL_No = 'TECH FEE' THEN 4
					WHEN T.WOL_No LIKE '%DISC%' THEN 7
					WHEN WOL_No IN ('Days', 'Rev') THEN 9
					ELSE 5 END 
			, WOL_No
ORDER BY WOL_Sort
	, Yr DESC
	, WOL_No

*/
/*
--========================================================================================================================================================
-- EXAM_NEW_CUSTOMER_AVERAGE
--========================================================================================================================================================

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)
DECLARE @PARM_WARNING	INT

SET @PARM_START	= '1/1/2023'
SET @PARM_STOP	= '12/31/2023'
--SET @PARM_OPEN	= 'BOOKED'
SET @PARM_SALESCODE = NULL
SET @PARM_WARNING = 1

SELECT	 D.AccountingPeriodYear	AS Yr
		, CASE WHEN CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH FEE', WOL.No_) > 0 THEN 'Day Rates' ELSE 'Surcharges' END AS SubCategory
		, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' ELSE WOL.No_ END AS WOL_No
		, CONVERT(INT, AVG(WOL.Price))	AS Data_Values
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				AND WOL.Type = 'CHARGE'
				AND WOL.Price > 0
				AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'SCANNING'
						, 'WEEKEND UPCHARGE', 'SHIPPING & HANDLING', 'OTHER', 'MINIMUM')
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND WOH.service_type IN ('AUDIO', 'COTTON DUST') --, 'MMP', 'XRAY')
	AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
	AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
		OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
		OR @PARM_OPEN IS NULL)
	AND C.[Company No_] NOT IN ('100000')
	AND ((NULLIF(WOH.warning_reason, '') IS NULL AND @PARM_WARNING = 0) OR @PARM_WARNING = 1)
	AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)
GROUP BY D.AccountingPeriodYear
		, CASE WHEN CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH FEE', WOL.No_) > 0 THEN 'Day Rates' ELSE 'Surcharges' END
		, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' ELSE WOL.No_ END
*/
/*
--========================================================================================================================================================
-- EXAM_NEW_CUSTOMER_AVERAGE
--========================================================================================================================================================

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)

SET @PARM_START	= '1/2/2023'
SET @PARM_STOP	= '12/31/2023'
--SET @PARM_OPEN	= 'BOOKED'
--SET @PARM_SALESCODE = NULL

SELECT	Period
		, Period_Name
		, Warning_Reason
		, SUM(Total_OHS_Days) AS Total_OHS_Days
		, SUM(Revenue) AS Revenue
FROM
(
	SELECT	 D.AccountingPeriodNumber	AS Period
			, D.AccountingPeriodName	AS Period_Name
			, NULLIF(WOH.warning_reason, '')	AS Warning_Reason
			, OHS.OHS_Days + OHS.OHS_HDays + OHS.Tech_Days AS Total_OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS OHS_Days
						, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
						, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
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
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type = 'AUDIO'
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
			OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
			OR @PARM_OPEN IS NULL)
		AND C.[Company No_] NOT IN ('100000')
		--AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)
		AND NULLIF(WOH.warning_reason, '') IS NOT NULL
) X
GROUP BY X.Period
		, X.Period_Name
		, X.Warning_Reason
*/