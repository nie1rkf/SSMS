DECLARE @PARM_YR		INT
DECLARE @PARM_QTR		INT
DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_SERVICE	VARCHAR(20)

SET @PARM_YR	= 2021
SET @PARM_QTR	= 1
--SET @PARM_CLIENTID = ''
SET @PARM_SERVICE = 'AUDIO'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT CASE @PARM_QTR
							WHEN 1 THEN CONVERT(DATETIME, '1/1/' + CONVERT(VARCHAR(4), @PARM_YR))
							WHEN 2 THEN CONVERT(DATETIME, '4/1/' + CONVERT(VARCHAR(4), @PARM_YR))
							WHEN 3 THEN CONVERT(DATETIME, '7/1/' + CONVERT(VARCHAR(4), @PARM_YR))
							WHEN 4 THEN CONVERT(DATETIME, '10/1/' + CONVERT(VARCHAR(4), @PARM_YR)) END)
SET @PARM_STOP = (SELECT CASE @PARM_QTR
						WHEN 1 THEN CONVERT(DATETIME, EOMONTH('3/1/' + CONVERT(VARCHAR(4), @PARM_YR)))
						WHEN 2 THEN CONVERT(DATETIME, EOMONTH('6/1/' + CONVERT(VARCHAR(4), @PARM_YR)))
						WHEN 3 THEN CONVERT(DATETIME, EOMONTH('9/1/' + CONVERT(VARCHAR(4), @PARM_YR)))
						WHEN 4 THEN CONVERT(DATETIME, EOMONTH('12/1/' + CONVERT(VARCHAR(4), @PARM_YR))) END)
-- SELECT @PARM_START, @PARM_STOP

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Company_No			VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, WO_No				VARCHAR(20)
	, Contract_No		VARCHAR(20)
	, Service_Date		DATETIME
	, PREV_Service_Date	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_WO_No') IS NOT NULL
    DROP TABLE #TBL_WO_No

CREATE TABLE #TBL_WO_No
(
	Company_No			VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, WO_No				VARCHAR(20)
	, Contract_No		VARCHAR(20)
	, Service_Date		DATETIME
	, PREV_Service_Date	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_RENEWALS') IS NOT NULL
    DROP TABLE #TBL_RENEWALS

CREATE TABLE #TBL_RENEWALS
(
	Contract_No				VARCHAR(20)
	, Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(30)
	, Customer_no			VARCHAR(20)
	, Customer_Name			VARCHAR(30)
	, Source				VARCHAR(20)
	, Contract_type			VARCHAR(20)
	, Service_Type			VARCHAR(20)
	, Contract_Start_Period	INT
	, Contract_Start_Year	INT
	, Contract_Start_Date	DATETIME
	, Contract_End_Period	INT
	, Contract_End_Year		INT
	, Contract_End_Date		DATETIME
	, Price_increase		VARCHAR(20)
	, Cancellation_clause	VARCHAR(200)
	, Renewal				VARCHAR(20)
	, Salesperson			VARCHAR(20)
	, Special_invoicing		INT
	, Pricing_date			DATETIME	
	, Payment_Terms			VARCHAR(10)
	, audio_full_price		DEC(38,2)
	, audio_half_price		DEC(38,2)
	, mmpfull_price			DEC(38,2)
	, mmphalf_price			DEC(38,2)
	, tech_price			DEC(38,2)
	, EightOnePrice			DEC(38,2)
	, EightTwoPrice			DEC(38,2)
)

INSERT INTO #TBL_TEMP
	SELECT	CON.[Company No_]		AS Company_No
			, WOH.[Customer No_]	AS Customer_No
			, WOH.Service_Type		AS Service_Type
			, WOH.No_				AS WO_No
			--, MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], S.Service_Date) AS Contract_No
			, CC.Contract_No		AS Contract_No
			, S.Service_Date		AS Service_Date
			, PREV.PREV_Service_End_Date AS PREV_Service_Date
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_] 
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN 
			(	
				SELECT	WOH.[Customer No_]			AS Customer_No
						, WOH.No_					AS PREV_WO_No
						, WOH.[Service Start Date]	AS PREV_Service_Start_Date
						, WOH.[Service End Date]	AS PREV_Service_End_Date
						, WOH.service_type			AS PREV_Service_Type
						, S.WO_Status				AS PREV_WO_Status
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN
						(
							SELECT	WOH1.[Customer No_] AS Customer_No
									, MAX(S1.Service_Date) AS MAX_Service_Date
							FROM dbo.[Examinetics$Work Order Header] WOH1
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
							WHERE WOH1.service_type NOT IN ('DATASVCS', 'PROSVCS')
								AND S1.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')
							GROUP BY WOH1.[Customer No_] 
						) M ON M.Customer_No = WOH.[Customer No_]
							AND M.MAX_Service_Date = S.Service_Date
			) PREV ON PREV.Customer_No = WOH.[Customer No_]

	WHERE (CON.[Company No_] = @PARM_CLIENTID OR  @PARM_CLIENTID IS NULL)  
		AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status <> 'LOST'
		AND WOH.service_type IN (@PARM_SERVICE)
		AND CON.[Company No_] NOT IN ('100000', '100001')

-- SELECT * FROM #TBL_TEMP

--UPDATE #TBL_TEMP
--SET Contract_No = MIS_Reports.dbo.uf_NAV_Contract_ForDate(Customer_No, Service_Date)

INSERT INTO #TBL_WO_No
	SELECT	T.Company_No
			, T.Customer_No
			, T.Service_Type
			, T.WO_No
			, T.Contract_No
			, T.Service_Date
			, T.PREV_Service_Date
	FROM #TBL_TEMP T
		INNER JOIN dbo.Examinetics$Contract C ON C.contract_no = T.Contract_No COLLATE Latin1_General_100_CI_AS
	WHERE T.Service_Date > C.end_date

--SELECT * FROM #TBL_WO_No

INSERT INTO #TBL_RENEWALS
	SELECT	CTR.contract_no
			, CON.[Company No_] AS Company_No
			, CON.[Company Name] AS Company_Name
			, CUST.No_ AS Customer_No
			, CUST.Name AS Customer_Name
			, CUST.Source
			, CTR.contract_type
			, @PARM_SERVICE AS Service_Type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CTR.start_date)		AS Contract_Start_Period
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CTR.start_date)	AS Contract_Start_Year
			, CTR.start_date									AS Contract_Start_Date
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CTR.end_date)		AS Contract_End_Period
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CTR.end_date)		AS Contract_End_Year
			, CTR.end_date										AS Contract_End_Date
			, CTR.price_increase
			, CTR.cancellation_clause
			, CTR.renewal
			, CTR.salesperson
			, CUST.special_invoicing 
			, CTR.pricing_date
			, CUST.[Payment Terms Code] AS Payment_Terms
			, P.price as audio_full_price
			, P2.price as audio_half_price
			, PMMPFULL.price as mmpfull_price
			, PMMPHALF.price as mmphalf_price
			, P3.price as tech_price
			, P81.price as EightOnePrice
			, P82.price as EightTwoPrice
	FROM dbo.Examinetics$Contract CTR
		INNER JOIN 
			(
				SELECT DISTINCT Contract_No
				FROM #TBL_WO_No 
			) WO ON WO.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.No_ 
		LEFT JOIN dbo.[Examinetics$pricing] P ON P.contract_no = CTR.contract_no 
														AND P.product_no = 'DAY- 4M / 1 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] P2 ON P2.contract_no = CTR.contract_no 
														AND P2.product_no = 'HDAY- 4M / 1 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] P3 ON P3.contract_no = CTR.contract_no 
														AND P3.product_no = 'TECH FEE'
		LEFT JOIN dbo.[Examinetics$pricing] P81 ON P81.contract_no = CTR.contract_no 
														AND P81.product_no = 'DAY- 8M / 1 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] P82 ON P82.contract_no = CTR.contract_no 
														AND P82.product_no = 'DAY- 8M / 2 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] PMMPFULL ON PMMPFULL.contract_no = CTR.contract_no 
															AND PMMPFULL.product_no = 'DAY- MMP / 5 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] PMMPHALF ON PMMPHALF.contract_no = CTR.contract_no 
															AND PMMPHALF.product_no = 'HDAY- MMP / 5 OHS'
	WHERE CTR.contract_status = 'ACTIVE'
		AND CTR.end_date < @PARM_STOP

INSERT INTO #TBL_RENEWALS
	SELECT	CTR.contract_no
			, CON.[Company No_] AS Company_No
			, CON.[Company Name] AS Company_Name
			, CUST.No_ AS Customer_No
			, CUST.Name AS Customer_Name
			, CUST.Source
			, CTR.contract_type
			, @PARM_SERVICE AS Service_Type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CTR.start_date)		AS Contract_Start_Period
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CTR.start_date)	AS Contract_Start_Year
			, CTR.start_date									AS Contract_Start_Date
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CTR.end_date)		AS Contract_End_Period
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CTR.end_date)		AS Contract_End_Year
			, CTR.end_date										AS Contract_End_Date
			, CTR.price_increase
			, CTR.cancellation_clause
			, CTR.renewal
			, CTR.salesperson
			, CUST.special_invoicing 
			, CTR.pricing_date
			, CUST.[Payment Terms Code] AS Payment_Terms
			, MAX(COALESCE(P.price, 0)) as audio_full_price
			, MAX(COALESCE(P2.price, 0)) as audio_half_price
			, MAX(COALESCE(PMMPFULL.price, 0)) as mmpfull_price
			, MAX(COALESCE(PMMPHALF.price, 0)) as mmphalf_price
			, MAX(COALESCE(P3.price, 0)) as tech_price
			, MAX(COALESCE(P81.price, 0)) as EightOnePrice
			, MAX(COALESCE(P82.price, 0)) as EightTwoPrice
	FROM dbo.Examinetics$Contract CTR
		INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.No_ 
		LEFT JOIN dbo.[Examinetics$pricing] P ON P.contract_no = CTR.contract_no 
														AND P.product_no = 'DAY- 4M / 1 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] P2 ON P2.contract_no = CTR.contract_no 
														AND P2.product_no = 'HDAY- 4M / 1 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] P3 ON P3.contract_no = CTR.contract_no 
														AND P3.product_no = 'TECH FEE'
		LEFT JOIN dbo.[Examinetics$pricing] P81 ON P81.contract_no = CTR.contract_no 
														AND P81.product_no = 'DAY- 8M / 1 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] P82 ON P82.contract_no = CTR.contract_no 
														AND P82.product_no = 'DAY- 8M / 2 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] PMMPFULL ON PMMPFULL.contract_no = CTR.contract_no 
															AND PMMPFULL.product_no = 'DAY- MMP / 5 OHS'
		LEFT JOIN dbo.[Examinetics$pricing] PMMPHALF ON PMMPHALF.contract_no = CTR.contract_no 
															AND PMMPHALF.product_no = 'HDAY- MMP / 5 OHS'
	WHERE CTR.contract_status = 'ACTIVE'
		AND CTR.end_date < @PARM_STOP
		AND CTR.contract_no NOT IN (SELECT DISTINCT Contract_No	COLLATE Latin1_General_100_CI_AS FROM #TBL_WO_No)
		AND ((COALESCE(P.price, 0) + COALESCE(P2.price, 0) > 0 AND @PARM_SERVICE = 'AUDIO')
			OR (COALESCE(PMMPFULL.price, 0) + COALESCE(PMMPHALF.price, 0) > 0 AND @PARM_SERVICE = 'MMP'))
	GROUP BY CTR.contract_no
			, CON.[Company No_]
			, CON.[Company Name]
			, CUST.No_
			, CUST.Name
			, CUST.Source
			, CTR.contract_type
			, CTR.start_date
			, CTR.end_date
			, CTR.price_increase
			, CTR.cancellation_clause
			, CTR.renewal
			, CTR.salesperson
			, CUST.special_invoicing 
			, CTR.pricing_date
			, CUST.[Payment Terms Code]

--SELECT * FROM #TBL_RENEWALS

SELECT	T.Contract_No				
		, T.Company_No			
		, T.Company_Name			
		, T.Customer_no			
		, T.Customer_Name			
		, T.Contract_type
		, T.Contract_Start_Period	
		, T.Contract_Start_Year	
		, T.Contract_Start_Date	
		, T.Contract_End_Period	
		, T.Contract_End_Year		
		, T.Contract_End_Date
		, W.PREV_Service_Date
		, W.Service_Date AS Next_Test_Date		
		, T.Service_Type
		, T.Source			
		, T.Price_increase		
		, T.Cancellation_clause	
		, T.Renewal				
		, T.Salesperson			
		, T.Special_invoicing		
		, T.Pricing_date			
		, T.Payment_Terms			
		, T.audio_full_price		
		, T.audio_half_price		
		, T.mmpfull_price			
		, T.mmphalf_price			
		, T.tech_price			
		, T.EightOnePrice			
		, T.EightTwoPrice
FROM #TBL_RENEWALS T
	LEFT OUTER JOIN 
		(
			SELECT	Company_No
					, Customer_No
					, Service_Type
					, PREV_Service_Date
					, MIN(Service_Date) AS Service_Date
			FROM #TBL_WO_No 
			GROUP BY Company_No
					, Customer_No
					, Service_Type
					, PREV_Service_Date
		) W ON W.Company_No = T.Company_No
			AND W.Customer_No = T.Customer_no
--WHERE C.prior_contract_no IS NULL
 --where t.Customer_no = '256595'
ORDER BY T.Company_Name
