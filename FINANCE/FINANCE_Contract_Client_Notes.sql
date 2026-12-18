IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CTE'))
DROP TABLE #TBL_CTE;

CREATE TABLE #TBL_CTE
(
	Yr	INT
)

IF EXISTS (	SELECT * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U') 
				AND O.id = object_id(N'tempdb..#TBL_REVENUE'))
DROP TABLE #TBL_REVENUE;

CREATE TABLE #TBL_REVENUE
(
	Customer_No VARCHAR(12)
	, [4] INT
	, [3] INT
	, [2] INT
	, [1] INT
	, [0] INT
)

--==========================================================================================================
-- Create Revenue for the last five years dynamically
--==========================================================================================================
DECLARE @YrColumns VARCHAR(8000)
DECLARE @SQLquery VARCHAR(MAX)

;WITH CTE
AS
(
	
	SELECT YEAR(GETDATE()) AS Yr

	UNION ALL
	SELECT Yr - 1 AS Yr
	FROM CTE
	WHERE Yr - 1 > YEAR(GETDATE()) - 5
)

INSERT INTO #TBL_CTE
	SELECT Yr FROM CTE

SET @YrColumns = STUFF((SELECT DISTINCT ',' + QUOTENAME(Yr) 
						FROM #TBL_CTE
						FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')

SET @SQLquery = 'SELECT	Customer_No, ' + @YrColumns
				+ ' FROM
					(
						SELECT	WOH.[Customer No_] AS Customer_No
								, YEAR(S.Service_Start_Date) AS Yr
								, CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) AS RPR_Revenue		
						FROM dbo.[Examinetics$Work Order Header] WOH
							INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_ 
						WHERE S.Service_Date > ''1/1/2019''
							AND S.WO_Status NOT IN (''CANCELLED'', ''LOST'', ''OPEN'', ''VERBAL'', ''REQUESTED'')
							AND WOH.[Customer No_]  NOT IN (''256420'', ''272719'')
						GROUP BY WOH.[Customer No_]
								, YEAR(S.Service_Start_Date)
					) X 
					PIVOT (SUM(RPR_Revenue) FOR Yr IN (' + @YrColumns + ')) P'

INSERT INTO #TBL_REVENUE
	EXECUTE (@SQLquery)

--SELECT * FROM #TBL_REVENUE WHERE Customer_No = '100761'


/*
 SELECT X.Customer_No
		, X.Customer_Name
		, X.Contract_No
		, X.Current_Pricing_Start
		, X.Current_Pricing_End
		, X.Pricing_Change_Target
		, X.Contract_Type
		, X.Price_Increase
		, X.Contract_Status
		, X.special_invoicing
		, X.Salesperson
		, X.[DAY- 4M / 1 OHS]
		, X.[DAY- 4M / 2 OHS]
		, X.[DAY- 4M / 3 OHS]
		, X.[DAY- 6M / 1 OHS]
		, X.[DAY- 6M / 2 OHS]
		, X.[DAY- 8M / 1 OHS]
		, X.[DAY- 8M / 2 OHS]
		, X.[DAY- 8M / 3 OHS]
		, X.[HDAY- 4M / 1 OHS]
		, X.[HDAY- 4M / 2 OHS]
		, X.[HDAY- 4M / 3 OHS]
		, X.[HDAY- 6M / 1 OHS]
		, X.[HDAY- 8M / 1 OHS]
		, X.[HDAY- 8M / 2 OHS]
		, X.[HDAY- 8M / 3 OHS]
		, X.[DAY- MMP / 3 OHS]
		, X.[DAY- MMP / 4 OHS]
		, X.[DAY- MMP / 5 OHS]
		, X.[DAY- MMP / 6 OHS]
		, X.[HDAY- MMP / 3 OHS]
		, X.[HDAY- MMP / 4 OHS]
		, X.[HDAY- MMP / 5 OHS]
		, X.[HDAY- MMP / 6 OHS]
		, X.[XRAY MOBILE]
		, X.[XRAY MOBILE-HALF DAY]
		, X.[TECH FEE]
		, NULLIF(X.[MIN TECH FEE], 0) AS [MIN TECH FEE]
		, x.[TECH FEE SERVICE]
		, X.[DAY - 4SALUX / CONF]
		, X.[DAY - 4SALUX / UNIT]
		, X.[DAY - 6SALUX / CONF]
		, X.[DAY - 6SALUX / UNIT]
		, X.[DAY - 8SALUX / CONF]
		, X.[DAY - 8SALUX / UNIT]
		, X.[HDAY - 4SALUX / UNIT]
		, X.[SALUX RENTAL TIER 1]
		, X.[SALUX RENTAL TIER 2]
		, X.[SALUX RENTAL TIER 3]
		, X.[SALUX RENTAL TIER 4]
		, X.[SALUX RENTAL TIER 5]
		, X.[SALUX RENTAL TIER 6]
		, X.[SALUX ADDL LOC T1]
		, X.[SALUX ADDL LOC T2]
		, X.[SALUX ADDL LOC T3]
		, X.[SALUX ADDL LOC T4]
		, X.[SALUX ADDL LOC T5]
		, X.[SALUX ADDL LOC T6]
		, X.[PHYSICIAN FEE]
		, X.[PLHCP]
		, X.[SAFETY SANI FUEL]
		, x.[SURCHARGE ROUTED]
		, X.[ORMC]
		, SUM(COALESCE(R.[2019], 0))	AS [2019]
		, SUM(COALESCE(R.[2020], 0))	AS [2020]
		, SUM(COALESCE(R.[2021], 0))	AS [2021]
		, SUM(COALESCE(R.[2022], 0))	AS [2022]
 		, SUM(COALESCE(R.[2023], 0))	AS [2023]
		, X.FinanceNote
		, X.SalesNote
FROM
(
*/
	SELECT	C.[Company No_]		AS Company_No
			, C.[Company Name]	AS Company_Nmae
			, CTR.customer_no	AS Customer_No
			, C.Name			AS Customer_Name
			, CON.Name			AS Contact_Name
			, CON.[Phone No_]	AS Contact_Phone
			, CON.[E-Mail]		AS Contact_Email
			, CTR.contract_no	AS Contract_No
			, CTR.start_date AS Current_Pricing_Start
			, CTR.end_date AS Current_Pricing_End
			, NULLIF(CTR.pricing_change_target_date, '17530101') AS Pricing_Change_Target
			, CTR.contract_type AS Contract_Type
			, CTR.price_increase AS Price_Increase
			, CTR.contract_status AS Contract_Status
			, CUST.special_invoicing
			, CTR.salesperson
			, COM.Comment AS FinanceNote
			, SALES.Comment AS SalesNote
			, YEAR(GETDATE()) AS Yr
			, MAX(CASE WHEN P.product_no = 'DAY- 4M / 1 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 4M / 1 OHS]
			, MAX(CASE WHEN P.product_no = 'DAY- 4M / 2 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 4M / 2 OHS]
			, MAX(CASE WHEN P.product_no = 'DAY- 4M / 3 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 4M / 3 OHS]

			--, MAX(CASE WHEN P.product_no = 'DAY- 6M / 1 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 6M / 1 OHS]
			--, MAX(CASE WHEN P.product_no = 'DAY- 6M / 2 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 6M / 2 OHS]

			, MAX(CASE WHEN P.product_no = 'DAY- 8M / 1 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 8M / 1 OHS]
			--, MAX(CASE WHEN P.product_no = 'DAY- 8M / 2 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 8M / 2 OHS]
			--, MAX(CASE WHEN P.product_no = 'DAY- 8M / 3 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- 8M / 3 OHS]

			, MAX(CASE WHEN P.product_no = 'HDAY- 4M / 1 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- 4M / 1 OHS]
			--, MAX(CASE WHEN P.product_no = 'HDAY- 4M / 2 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- 4M / 2 OHS]
			, MAX(CASE WHEN P.product_no = 'HDAY- 4M / 3 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- 4M / 3 OHS]

			--, MAX(CASE WHEN P.product_no = 'HDAY- 6M / 1 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- 6M / 1 OHS]

			--, MAX(CASE WHEN P.product_no = 'HDAY- 8M / 1 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- 8M / 1 OHS]
			--, MAX(CASE WHEN P.product_no = 'HDAY- 8M / 2 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- 8M / 2 OHS]
			--, MAX(CASE WHEN P.product_no = 'HDAY- 8M / 3 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- 8M / 3 OHS]

			--, MAX(CASE WHEN P.product_no = 'DAY- MMP / 3 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- MMP / 3 OHS]
			, MAX(CASE WHEN P.product_no = 'DAY- MMP / 4 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- MMP / 4 OHS]
			, MAX(CASE WHEN P.product_no = 'DAY- MMP / 5 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- MMP / 5 OHS]
			--, MAX(CASE WHEN P.product_no = 'DAY- MMP / 6 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY- MMP / 6 OHS]

			--, MAX(CASE WHEN P.product_no = 'HDAY- MMP / 3 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- MMP / 3 OHS]
			--, MAX(CASE WHEN P.product_no = 'HDAY- MMP / 4 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- MMP / 4 OHS]
			--, MAX(CASE WHEN P.product_no = 'HDAY- MMP / 5 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- MMP / 5 OHS]
			--, MAX(CASE WHEN P.product_no = 'HDAY- MMP / 6 OHS'		THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY- MMP / 6 OHS]

			, MAX(CASE WHEN P.product_no = 'XRAY MOBILE' THEN CONVERT(DEC(10, 2), P.price) END)				AS [XRAY MOBILE]
			--, MAX(CASE WHEN P.product_no = 'XRAY MOBILE-HALF DAY' THEN CONVERT(DEC(10, 2), P.price) END)	AS [XRAY MOBILE-HALF DAY]

			, MAX(CASE WHEN P.product_no = 'TECH FEE' THEN CONVERT(DEC(10, 2), P.price) END)				AS [TECH FEE]
			, MAX(CASE WHEN P.product_no IN ('TECH FEE', 'TECH FEE SERVICE') THEN CONVERT(DEC(10, 2), P.minimum) END)	AS [MIN TECH FEE]
			, MAX(CASE WHEN P.product_no = 'TECH FEE SERVICE' THEN CONVERT(DEC(10, 2), P.price) END)		AS [TECH FEE SERVICE]

			, MAX(CASE WHEN P.product_no = 'DAY - 4SALUX / CONF'	THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY - 4SALUX / CONF]
			, MAX(CASE WHEN P.product_no = 'DAY - 4SALUX / UNIT'	THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY - 4SALUX / UNIT]
			, MAX(CASE WHEN P.product_no = 'DAY - 6SALUX / CONF'	THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY - 6SALUX / CONF]
			--, MAX(CASE WHEN P.product_no = 'DAY - 6SALUX / UNIT'	THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY - 6SALUX / UNIT]
			, MAX(CASE WHEN P.product_no = 'DAY - 8SALUX / CONF'	THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY - 8SALUX / CONF]
			, MAX(CASE WHEN P.product_no = 'DAY - 8SALUX / UNIT'	THEN CONVERT(DEC(10, 2), P.price) END)	AS [DAY - 8SALUX / UNIT]
			--, MAX(CASE WHEN P.product_no = 'HDAY - 4SALUX / UNIT'	THEN CONVERT(DEC(10, 2), P.price) END)	AS [HDAY - 4SALUX / UNIT]

			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL TIER 1'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX RENTAL TIER 1]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL TIER 2'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX RENTAL TIER 2]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL TIER 3'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX RENTAL TIER 3]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL TIER 4'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX RENTAL TIER 4]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL TIER 5'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX RENTAL TIER 5]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL TIER 6'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX RENTAL TIER 6]

			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL DVC 1'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL 1]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL DVC 2'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL 2]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL DVC 3'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL 3]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL DVC 4'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL 4]
			, MAX(CASE WHEN P.product_no = 'SALUX RENTAL DVC 5'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL 5]

			, MAX(CASE WHEN P.product_no = 'SALUX ADDL LOC  T1'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL LOC T1]
			, MAX(CASE WHEN P.product_no = 'SALUX ADDL LOC  T2'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL LOC T2]
			, MAX(CASE WHEN P.product_no = 'SALUX ADDL LOC  T3'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL LOC T3]
			, MAX(CASE WHEN P.product_no = 'SALUX ADDL LOC  T4'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL LOC T4]
			, MAX(CASE WHEN P.product_no = 'SALUX ADDL LOC  T5'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL LOC T5]
			--, MAX(CASE WHEN P.product_no = 'SALUX ADDL LOC  T6'	THEN CONVERT(DEC(10, 2), P.price) END) AS [SALUX ADDL LOC T6]

			, MAX(CASE WHEN P.product_no = 'PHYSICIAN FEE' THEN CONVERT(DEC(10, 2), P.price) END) AS [PHYSICIAN FEE]
			, MAX(CASE WHEN P.product_no = 'PLHCP' THEN CONVERT(DEC(10, 2), P.price) END) AS [PLHCP]
			, MAX(CASE WHEN P.product_no = 'SAFETY SANI FUEL' THEN CONVERT(DEC(10, 2), P.price) END) AS [SAFETY SANI FUEL]
			, MAX(CASE WHEN P.product_no = 'SURCHARGE ROUTED' THEN CONVERT(DEC(10, 2), P.price) END) AS [SURCHARGE ROUTED]
			, MAX(CASE WHEN P.product_no = '00024'					THEN CONVERT(DEC(10, 2), P.price) END) AS [ORMC]
	FROM dbo.Examinetics$Contract CTR
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
		INNER JOIN dbo.Examinetics$Customer CUST 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact con on CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = CTR.customer_no
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CTR.contract_no
												--AND P.type = 'CHARGE'
												AND P.product_no IN ('DAY- 4M / 1 OHS', 'DAY- 4M / 2 OHS', 'DAY- 4M / 3 OHS'
																	, 'DAY- 6M / 1 OHS', 'DAY- 6M/ 2 OHS'
																	, 'DAY- 8M / 1 OHS', 'DAY- 8M / 2 OHS', 'DAY- 8M / 3 OHS'
																	, 'HDAY- 4M / 1 OHS', 'HDAY- 4M / 2 OHS', 'HDAY- 4M / 3 OHS'
																	, 'HDAY- 6M / 1 OHS'
																	, 'HDAY- 8M / 1 OHS', 'HDAY- 8M / 2 OHS', 'HDAY- 8M / 3 OHS'
																	, 'DAY- MMP / 3 OHS', 'DAY- MMP / 4 OHS', 'DAY- MMP / 5 OHS', 'DAY- MMP / 6 OHS'
																	, 'HDAY- MMP / 3 OHS', 'HDAY- MMP / 4 OHS', 'HDAY- MMP / 5 OHS', 'HDAY- MMP / 6 OHS'
																	, 'XRAY MOBILE', 'XRAY MOBILE-HALF DAY'
																	, 'PHYSICIAN FEE', 'PLHCP', 'SAFETY SANI FUEL', 'TECH FEE'
																	, 'DAY - 4SALUX / CONF', 'DAY - 4SALUX / UNIT', 'DAY - 6SALUX / CONF', 'DAY - 6SALUX / UNIT', 'DAY - 8SALUX / CONF', 'DAY - 8SALUX / UNIT'
																	, 'HDAY - 4SALUX / UNIT'
																	, 'TECH FEE SERVICE', 'SURCHARGE ROUTED'
																	, 'SALUX RENTAL TIER 1', 'SALUX RENTAL TIER 2', 'SALUX RENTAL TIER 3', 'SALUX RENTAL TIER 4', 'SALUX RENTAL TIER 5', 'SALUX RENTAL TIER 6'
																	, 'SALUX RENTAL DVC T1', 'SALUX RENTAL DVC T2', 'SALUX RENTAL DVC T3', 'SALUX RENTAL DVC T4', 'SALUX RENTAL DVC T5'
																	, 'SALUX ADDL LOC  T1', 'SALUX ADDL LOC  T2', 'SALUX ADDL LOC  T3', 'SALUX ADDL LOC  T4', 'SALUX ADDL LOC  T5', 'SALUX ADDL LOC  T6'
																	, '00024')

		LEFT OUTER JOIN dbo.[Examinetics$Comment Line] COM
				INNER JOIN
				(
					SELECT	No_ AS Customer_No
							, MAX(Date) AS MAX_DTE
					FROM dbo.[Examinetics$Comment Line]
					WHERE Role = 'FINANCE'
					GROUP BY No_
				) M ON M.Customer_No = COM.No_ 
					AND M.MAX_DTE = COM.Date 
			ON COM.No_ = CTR.customer_no COLLATE Latin1_General_100_CI_AS
				AND COM.Role = 'FINANCE'
		LEFT OUTER JOIN dbo.[Examinetics$Comment Line] SALES
				INNER JOIN
				(
					SELECT	No_ AS Customer_No
							, MAX(Date) AS MAX_DTE
					FROM dbo.[Examinetics$Comment Line]
					WHERE Role = 'SALES'
					GROUP BY No_
				) M1 ON M1.Customer_No = SALES.No_ 
					AND M1.MAX_DTE = SALES.Date 
			ON SALES.No_ = CTR.customer_no COLLATE Latin1_General_100_CI_AS
				AND SALES.Role = 'SALES'
	WHERE CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN CTR.start_date AND CTR.end_date
		AND C.[Company No_]	<> '100000'
	--AND CTR.contract_no = '161614'
	GROUP BY C.[Company No_]		
			, C.[Company Name]	
			, CTR.customer_no
			, C.Name
			, CON.Name
			, CON.[Phone No_]
			, CON.[E-Mail]
			, CTR.contract_no
			, CTR.start_date
			, CTR.end_date
			, NULLIF(CTR.pricing_change_target_date, '17530101')
			, CTR.contract_type
			, CTR.price_increase
			, CTR.contract_status
			, CUST.special_invoicing
			, CTR.salesperson
			, COM.Comment
			, SALES.Comment
/*
) X 
	LEFT OUTER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL T
			INNER JOIN #TBL_REVENUE R ON R.Customer_No = T.ORG_ID
		ON CHARINDEX(X.Customer_No COLLATE Latin1_General_100_CI_AS, T.HIERARCHY) > 0
	
GROUP BY  X.Customer_No
		, X.Customer_Name
		, X.Contract_No
		, X.Current_Pricing_Start
		, X.Current_Pricing_End
		, X.Pricing_Change_Target
		, X.Contract_Type
		, X.Price_Increase
		, X.Contract_Status
		, X.special_invoicing
		, X.Salesperson
		, X.[DAY- 4M / 1 OHS]
		, X.[DAY- 4M / 2 OHS]
		, X.[DAY- 4M / 3 OHS]
		, X.[DAY- 6M / 1 OHS]
		, X.[DAY- 6M / 2 OHS]
		, X.[DAY- 8M / 1 OHS]
		, X.[DAY- 8M / 2 OHS]
		, X.[DAY- 8M / 3 OHS]
		, X.[HDAY- 4M / 1 OHS]
		, X.[HDAY- 4M / 2 OHS]
		, X.[HDAY- 4M / 3 OHS]
		, X.[HDAY- 6M / 1 OHS]
		, X.[HDAY- 8M / 1 OHS]
		, X.[HDAY- 8M / 2 OHS]
		, X.[HDAY- 8M / 3 OHS]
		, X.[DAY- MMP / 3 OHS]
		, X.[DAY- MMP / 4 OHS]
		, X.[DAY- MMP / 5 OHS]
		, X.[DAY- MMP / 6 OHS]
		, X.[HDAY- MMP / 3 OHS]
		, X.[HDAY- MMP / 4 OHS]
		, X.[HDAY- MMP / 5 OHS]
		, X.[HDAY- MMP / 6 OHS]
		, X.[XRAY MOBILE]
		, X.[XRAY MOBILE-HALF DAY]
		, X.[TECH FEE]
		, NULLIF(X.[MIN TECH FEE], 0)
		, x.[TECH FEE SERVICE]
		, X.[DAY - 4SALUX / CONF]
		, X.[DAY - 4SALUX / UNIT]
		, X.[DAY - 6SALUX / CONF]
		, X.[DAY - 6SALUX / UNIT]
		, X.[DAY - 8SALUX / CONF]
		, X.[DAY - 8SALUX / UNIT]
		, X.[HDAY - 4SALUX / UNIT]
		, X.[SALUX RENTAL TIER 1]
		, X.[SALUX RENTAL TIER 2]
		, X.[SALUX RENTAL TIER 3]
		, X.[SALUX RENTAL TIER 4]
		, X.[SALUX RENTAL TIER 5]
		, X.[SALUX RENTAL TIER 6]
		, X.[SALUX ADDL LOC T1]
		, X.[SALUX ADDL LOC T2]
		, X.[SALUX ADDL LOC T3]
		, X.[SALUX ADDL LOC T4]
		, X.[SALUX ADDL LOC T5]
		, X.[SALUX ADDL LOC T6]
		, X.[PHYSICIAN FEE]
		, X.[PLHCP]
		, X.[SAFETY SANI FUEL]
		, x.[SURCHARGE ROUTED]
		, X.[ORMC]
		, X.FinanceNote
		, X.SalesNote
	ORDER BY Customer_Name
*/