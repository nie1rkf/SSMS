DECLARE @PARM_Customer		VARCHAR(12)
DECLARE @PARM_EffectiveDate	DATETIME

SET @PARM_Customer	= 'ALL'
SET @PARM_EffectiveDate = '1/1/2022'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O			
			WHERE O.xtype IN ('U')  	
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;				
				
CREATE TABLE #TBL_TEMP				
(				
	ORGX_ID		VARCHAR(12)	
	, ORGX_NAME	VARCHAR(50)		
	, ORG_ID	VARCHAR(12)		
	, ORG_NAME	VARCHAR(50)		
)				
		
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O			
			WHERE O.xtype IN ('U')  	
				AND O.id = object_id(N'tempdb..#TBL_REVENUE'))
DROP TABLE #TBL_REVENUE;				
				
CREATE TABLE #TBL_REVENUE				
(				
	Company_No	VARCHAR(12)	
	, [2019]	INT		
	, [2020]	INT		
	, [2021]	INT		
	, [2022]	INT		
)				

INSERT INTO #TBL_TEMP				
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('274131') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163424') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111890') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102020') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100692') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110697') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113274') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163262') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110228') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('226455') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('257214') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102457') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163586') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100905') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('104440') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('103033') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110920') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('161168') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110005') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100889') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113669') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('103145') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102113') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110390') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('272060') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110829') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100912') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112038') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113044') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111608') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111016') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('264749') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('273179') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112587') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102140') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('104320') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100983') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111884') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('212665') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100845') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112692') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100921') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('274740') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113083') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100930') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('277699') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113239') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102203') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100684') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('285452') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113228') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('280614') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('280616') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111564') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110544') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111239') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111426') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100929') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112528') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100888') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('260170') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111244') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('260099') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('268293') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100956') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100813') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163206') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('280750') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110584') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102293') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('282148') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('276952') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112690') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112033') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('103471') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100547') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('258065') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111238') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112798') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112122') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110865') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('161071') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100656') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('246462') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('221989') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('221987') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('221988') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112015') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110654') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('277922') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102496') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111958') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113688') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110630') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110731') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112794') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102486') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('280557') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100917') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110371') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('104579') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111225') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111722') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111122') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110578') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('275232') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102394') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('162667') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('280307') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111875') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('286773') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102397') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('104011') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102413') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('103069') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163196') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('111404') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100500') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102427') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('113157') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('112903') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163364') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110144') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110660') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('110585') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100696') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163082') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102344') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('161633') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('163095') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('104038') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('100392') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('103271') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('102489') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('280613') UNION ALL
	SELECT * FROM MIS_Reports.[dbo].[uf_NAV_CustomerHierarchyList]('280615')

--SELECT * FROM #TBL_TEMP WHERE ORGX_ID = '274131'

INSERT INTO #TBL_REVENUE				
	SELECT	Company_No			
			, COALESCE([2019], 0) AS [2019]		
			, COALESCE([2020], 0) AS [2020]		
			, COALESCE([2021], 0) AS [2021]		
			, COALESCE([2022], 0) AS [2022]		
	FROM				
	(				
		SELECT T.ORGX_ID AS Company_No				
				, YEAR(S.Service_Date) AS Yr		
				, CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) AS RPR_Revenue		
		FROM #TBL_TEMP T
			LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] WOH				
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_			
												AND  S.Service_Date > '1/1/2019'				
												AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'VERBAL', 'REQUESTED')			
				ON WOH.[Customer No_] =  T.ORG_ID COLLATE Latin1_General_100_CI_AS
		GROUP BY T.ORGX_ID
				, YEAR(S.Service_Date)
	) X				
	PIVOT (SUM(RPR_Revenue) FOR Yr IN ([2019], [2020], [2021], [2022])) P				

--SELECT * FROM #TBL_REVENUE WHERE Company_No = '110920'

SELECT	X.Customer_No
		, X.Customer_Name
		, X.Contract_No
		, X.start_date
		, X.end_date
		, X.contract_type
		, X.price_increase
		, X.special_invoicing
		, X.salesperson
		, X.SalesNote
		, X.[DAY- 4M / 1 OHS]
		, X.[DAY- 8M / 1 OHS]
		, X.[DAY- MMP / 5 OHS]	
		, X.[HDAY- 4M / 1 OHS]	
		, X.[HDAY- 8M / 1 OHS]	
		, X.[HDAY- MMP / 5 OHS]		
		, X.[PHYSICIAN FEE]
		, X.[PLHCP]	
		, X.[SAFETY SANI FUEL]
		, X.[TECH FEE]	
		, x.[XRAY MOBILE]
		, R.[2019]
		, R.[2020]
		, R.[2021]
		, R.[2022]
FROM
(
	SELECT	CTR.customer_no AS Customer_No
			, CUST.Name AS Customer_Name
			, CTR.contract_no AS Contract_No
			, CTR.start_date AS Start_Date
			, CTR.end_date	AS End_Date
			, CTR.contract_type  AS Contract_Type
			, CTR.price_increase	AS Price_Increase
			, CUST.special_invoicing
			, CTR.salesperson
			, COM.Comment	AS SalesNote
			, MAX(CASE WHEN P.product_no = 'DAY- 4M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS [DAY- 4M / 1 OHS]
			, MAX(CASE WHEN P.product_no = 'DAY- 8M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS [DAY- 8M / 1 OHS]
			, MAX(CASE WHEN P.product_no = 'DAY- MMP / 5 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS [DAY- MMP / 5 OHS]	
			, MAX(CASE WHEN P.product_no = 'HDAY- 4M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS [HDAY- 4M / 1 OHS]	
			, MAX(CASE WHEN P.product_no = 'HDAY- 8M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS [HDAY- 8M / 1 OHS]	
			, MAX(CASE WHEN P.product_no = 'HDAY- MMP / 5 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS [HDAY- MMP / 5 OHS]	
			, MAX(CASE WHEN P.product_no = 'PHYSICIAN FEE'			THEN CONVERT(DEC(10,2), P.price) END)	AS [PHYSICIAN FEE]
			, MAX(CASE WHEN P.product_no = 'PLHCP'					THEN CONVERT(DEC(10,2), P.price) END)	AS [PLHCP]	
			, MAX(CASE WHEN P.product_no = 'SAFETY SANI FUEL'		THEN CONVERT(DEC(10,2), P.price) END)	AS [SAFETY SANI FUEL]
			, MAX(CASE WHEN P.product_no = 'TECH FEE'				THEN CONVERT(DEC(10,2), P.price) END)	AS [TECH FEE]	
			, MAX(CASE WHEN P.product_no = 'XRAY MOBILE'			THEN CONVERT(DEC(10,2), P.price) END)	AS [XRAY MOBILE]
	FROM  dbo.Examinetics$Contract CTR 
		INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
		LEFT OUTER JOIN dbo.Examinetics$Pricing P on P.contract_no = CTR.contract_no
										AND P.type = 'CHARGE'
										AND P.product_no IN ('DAY- 4M / 1 OHS', 'HDAY- 4M / 1 OHS', 'DAY- 8M / 1 OHS', 'DAY- MMP / 5 OHS'
															, 'HDAY- 4M / 1 OHS', 'HDAY- 8M / 1 OHS', 'HDAY- MMP / 5 OHS'
															, 'PHYSICIAN FEE', 'PLHCP', 'SAFETY SANI FUEL', 'TECH FEE', 'XRAY MOBILE')
		LEFT OUTER JOIN dbo.[Examinetics$Comment Line] COM 
				INNER JOIN
					(
						SELECT	No_ AS Customer_No
								, MAX(Date) AS MAX_DTE
						FROM dbo.[Examinetics$Comment Line]
						GROUP BY No_
					) M ON M.Customer_No = COM.No_
						AND M.MAX_DTE = COM.Date
			ON COM.No_ = CTR.customer_no COLLATE Latin1_General_100_CI_AS
				AND COM.Role = 'FINANCE'
	WHERE CTR.start_date <= @PARM_EffectiveDate
		AND CTR.end_date >= @PARM_EffectiveDate
	GROUP BY CTR.customer_no
			, CUST.Name
			, CTR.contract_no
			, CTR.start_date
			, CTR.end_date
			, CTR.contract_type
			, CTR.price_increase
			, CUST.special_invoicing
			, CTR.salesperson
			, COM.Comment
) X
	INNER JOIN #TBL_REVENUE R ON R.Company_No = X.customer_no COLLATE Latin1_General_100_CI_AS

ORDER BY Customer_Name












