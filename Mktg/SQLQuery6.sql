DECLARE @PARM_Customer		VARCHAR(12)
DECLARE @PARM_EffectiveDate	DATETIME

SET @PARM_Customer	= 'ALL'
SET @PARM_EffectiveDate = '6/23/2021'

SELECT	CTR.customer_no
		, CUST.Name AS Customer_Name
		, CTR.contract_no
		, CTR.start_date
		, CTR.end_date
		, CTR.contract_type
		, CTR.price_increase
		, CUST.special_invoicing
		, CTR.salesperson
		, MAX(CASE WHEN P.product_no = 'DAY- 4M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'DAY- 4M / 1 OHS'	
		, MAX(CASE WHEN P.product_no = 'HDAY- 4M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'HDAY- 4M / 1 OHS'	
		, MAX(CASE WHEN P.product_no = 'DAY- 8M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'DAY- 8M / 1 OHS'	
		, MAX(CASE WHEN P.product_no = 'DAY- MMP / 5 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'DAY- MMP / 5 OHS'	
		, MAX(CASE WHEN P.product_no = 'HDAY- 4M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'HDAY- 4M / 1 OHS'	
		, MAX(CASE WHEN P.product_no = 'HDAY- 8M / 1 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'HDAY- 8M / 1 OHS'	
		, MAX(CASE WHEN P.product_no = 'HDAY- MMP / 5 OHS'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'HDAY- MMP / 5 OHS'	
		, MAX(CASE WHEN P.product_no = 'PHYSICIAN FEE'			THEN CONVERT(DEC(10,2), P.price) END)	AS 'PHYSICIAN FEE'		
		, MAX(CASE WHEN P.product_no = 'PLHCP'					THEN CONVERT(DEC(10,2), P.price) END)	AS 'PLHCP'				
		, MAX(CASE WHEN P.product_no = 'SAFETY SANI FUEL'		THEN CONVERT(DEC(10,2), P.price) END)	AS 'SAFETY SANI FUEL'	
		, MAX(CASE WHEN P.product_no = 'TECH FEE'				THEN CONVERT(DEC(10,2), P.price) END)	AS 'TECH FEE'			
		, MAX(CASE WHEN P.product_no = 'XRAY MOBILE'			THEN CONVERT(DEC(10,2), P.price) END)	AS 'XRAY MOBILE'		
FROM  dbo.Examinetics$Contract CTR 
	INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
	LEFT OUTER JOIN dbo.Examinetics$Pricing P on P.contract_no = CTR.contract_no
									AND P.type = 'CHARGE'
									AND P.product_no IN ('DAY- 4M / 1 OHS', 'HDAY- 4M / 1 OHS', 'DAY- 8M / 1 OHS', 'DAY- MMP / 5 OHS'
														, 'HDAY- 4M / 1 OHS', 'HDAY- 8M / 1 OHS', 'HDAY- MMP / 5 OHS'
														, 'PHYSICIAN FEE', 'PLHCP', 'SAFETY SANI FUEL', 'TECH FEE', 'XRAY MOBILE')
WHERE (@PARM_Customer = 'ALL' OR CTR.customer_no = @PARM_Customer)
	AND CTR.start_date <= @PARM_EffectiveDate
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

ORDER BY Customer_Name asc












