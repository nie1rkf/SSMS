DECLARE @PARM_CustomerNo	VARCHAR(20)
DECLARE @PARM_ContractNum	VARCHAR(20)
SET @PARM_CustomerNo = '212665'
SET @PARM_ContractNum = '124769'

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

DECLARE @PARM_PRIOR_ContractNum	VARCHAR(20)
DECLARE @PARM_PRIOR_START		DATETIME
DECLARE @PARM_PRIOR_STOP		DATETIME

DECLARE @PARM_PRIOR_PRIOR_ContractNum	VARCHAR(20)
DECLARE @PARM_PRIOR_PRIOR_START	DATETIME
DECLARE @PARM_PRIOR_PRIOR_STOP	DATETIME

SET @PARM_STOP	= (SELECT end_date FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum)
SET @PARM_PRIOR_ContractNum = (SELECT contract_no FROM dbo.Examinetics$Contract WHERE contract_no = (SELECT prior_contract_no FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum))
SET @PARM_PRIOR_PRIOR_ContractNum = (SELECT contract_no FROM dbo.Examinetics$Contract WHERE contract_no = (SELECT prior_contract_no FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_PRIOR_ContractNum))
SET @PARM_PRIOR_PRIOR_START	= (SELECT start_date FROM dbo.Examinetics$Contract WHERE contract_no = (SELECT prior_contract_no FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_PRIOR_ContractNum))


IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ORG9'))
DROP TABLE #TBL_ORG9;

CREATE TABLE #TBL_ORG9
(
	CustomerNo	VARCHAR(12)
	, ORG_ID	VARCHAR(12)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Company_No			VARCHAR(20)
	, Company_Name		VARCHAR(50)
	, Customer_No		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, Contract_No	VARCHAR(20)
	, YR			INT
	, Product_No	VARCHAR(50)
	, Description	VARCHAR(200)
	, Revenue		DEC(10,2)
	, WOL_Days		DEC(10,1)
)

INSERT INTO #TBL_ORG9
	SELECT	@PARM_CustomerNo AS CustomerNo
			, ORG_ID
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3
	WHERE CHARINDEX(@PARM_CustomerNo, HIERARCHY) > 0

--SELECT * FROM #TBL_ORG9

INSERT INTO #TBL_FINAL
	SELECT	R.Company_No
			, O.ORG_NAME AS Company_Name
			, R.CTR_CustomerNo AS Customer_No
			, OC.ORG_NAME AS Customer_Name
			, R.Contract_No
			, R.YR
			, R.Product_No
			, R.Description
			, CONVERT(DEC(10,2), SUM(WOL_BestLineItemTotal * Price)) AS Revenue
			, CONVERT(DEC(10,1), SUM(WOL_BestLineItemTotal)) AS WOL_Days
	FROM
	(
		SELECT	C.[Company No_]		AS Company_No
				, O9.CustomerNo		AS CTR_CustomerNo
				, WOH.[Customer No_] AS Customer_No
				, CTR.contract_no AS Contract_No
				, YEAR(S.Service_Date) AS YR
				, WOH.No_ AS WO_No
				, CASE WHEN WOL.type IN ('PANEL', 'TEST') THEN WOL.type + ' (' + WOL.No_ + ')' ELSE WOL.type END AS Product_No
				, COALESCE(CASE WHEN WOL.type = 'PANEL' THEN P.Description WHEN WOL.type = 'TEST' THEN T.name END,  WOL.No_) AS Description
				, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
					CASE WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
							WHEN WOL.[No_ Invoiced] > 0		THEN WOL.[No_ Invoiced]  ELSE WOL.[No_ Completed] END 
					, CASE	WHEN (WOL.[No_ Completed] > 0)	THEN WOL.[No_ Completed]
							WHEN (WOL.[No_ Invoiced] > 0)	THEN WOL.[No_ Invoiced]
							WHEN (WOL.invoice_ready > 0)	THEN WOL.invoice_ready
							WHEN (WOL.[No_ Serviced] > 0)	THEN WOL.[No_ Serviced]
							WHEN (WOL.[No_ Scheduled] > 0)	THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
				, WOL.Price
		FROM dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN #TBL_ORG9 O9 ON O9.ORG_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			INNER JOIN dbo.Examinetics$Contract CTR ON CTR.customer_no = O9.CustomerNo COLLATE Latin1_General_100_CI_AS
												AND S.Service_Date BETWEEN CTR.start_date AND CTR.end_date
												--AND CTR.contract_status NOT IN ('EXPIRED', 'TERMINATED')
												AND CTR.contract_no IN (@PARM_ContractNum, @PARM_PRIOR_ContractNum,@PARM_PRIOR_PRIOR_ContractNum)
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL
					LEFT JOIN dbo.Examinetics$panel P ON P.panel_no = WOL.No_
					LEFT JOIN dbo.Examinetics$test T ON T.test_no = WOL.No_
				ON WOL.[Work Order No_] = WOH.No_
					AND WOL.Price > 0
					AND WOL.No_ <> 'CANCEL'
		WHERE S.Service_Date BETWEEN @PARM_PRIOR_PRIOR_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	) R
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O ON O.ORG_ID = R.Company_No COLLATE Latin1_General_100_CI_AS
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO OC ON OC.ORG_ID = R.CTR_CustomerNo COLLATE Latin1_General_100_CI_AS
	GROUP BY R.Company_No
			, O.ORG_NAME
			, R.CTR_CustomerNo
			, OC.ORG_NAME
			, R.Contract_No
			, R.YR
			, R.Product_No
			, R.Description

--	select * from #TBL_CURRENT

SELECT	COALESCE(CTR.Company_No, T.Company_No COLLATE Latin1_General_100_CI_AS) AS Company_No
		, COALESCE(CTR.Company_Name, T.Company_Name COLLATE Latin1_General_100_CI_AS) AS Company_Name
		, COALESCE(CTR.Customer_No, T.Customer_No COLLATE Latin1_General_100_CI_AS) AS Customer_No
		, COALESCE(CTR.Customer_Name, T.Customer_Name COLLATE Latin1_General_100_CI_AS) AS Customer_Name
		, COALESCE(CTR.YR, T.YR) AS YR
		, CTR.Contract_No
		, CTR.Contract_Type
		, CTR.Contract_StartDate
		, CTR.Contract_EndDate
		, CTR.Contract_Renewal
		, CTR.Price_Increase
		, CTR.Cancellation_Clause
		, COALESCE(CTR.Product_No, T.Product_No COLLATE Latin1_General_100_CI_AS) AS Contract_Product_No
		, COALESCE(CTR.Description, T.Description COLLATE Latin1_General_100_CI_AS) AS Contract_Description
		, COALESCE(CTR.Price, 0) AS Contract_Price
		, T.Revenue
		, T.WOL_Days
FROM
(
	SELECT	YEAR(C.start_date)	AS YR
			, CON.[Company No_] AS Company_No
			, CON.[Company Name] AS Company_Name
			, C.customer_no		AS Customer_No
			, CON.Name			AS Customer_Name
			, (SELECT contract_no		FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum) AS Contract_No
			, (SELECT contract_type		FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum) AS Contract_Type
			, (SELECT start_date		FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum) AS Contract_StartDate
			, (SELECT end_date			FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum) AS Contract_EndDate
			, (SELECT renewal			FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum) AS Contract_Renewal
			, (SELECT price_increase	FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum) AS Price_Increase
			, (SELECT cancellation_clause FROM dbo.Examinetics$Contract WHERE contract_no = @PARM_ContractNum) AS Cancellation_Clause
			, CASE WHEN PR.type IN ('PANEL', 'TEST') THEN PR.type + ' (' + PR.product_no + ')' ELSE PR.type END AS Product_No
			, COALESCE(CASE WHEN PR.type = 'PANEL' THEN P.Description WHEN PR.type = 'TEST' THEN T.name END, PR.product_no) AS Description
			, CONVERT(DEC(10,2), PR.price) AS Price
	FROM dbo.Examinetics$Contract C
		INNER JOIN dbo.[Examinetics$Contact] CON ON CON.No_ = C.customer_no
		INNER JOIN dbo.Examinetics$Pricing PR ON PR.contract_no = C.contract_no
		LEFT JOIN dbo.Examinetics$panel P ON P.panel_no = PR.product_no
		LEFT JOIN dbo.Examinetics$test T ON T.test_no = PR.product_no
	WHERE C.contract_no IN (@PARM_ContractNum, @PARM_PRIOR_ContractNum, @PARM_PRIOR_PRIOR_ContractNum)
		AND PR.type <> ''
) CTR
	FULL OUTER JOIN #TBL_FINAL T ON T.YR = CTR.YR
								AND T.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
								AND T.Product_No = CTR.Product_No COLLATE Latin1_General_100_CI_AS
								AND T.Description = CTR.DESCRIPTION COLLATE Latin1_General_100_CI_AS
ORDER BY YR DESC
		, COALESCE(CTR.Product_No, T.Product_No COLLATE Latin1_General_100_CI_AS)
		, COALESCE(CTR.Description, T.Description COLLATE Latin1_General_100_CI_AS)

