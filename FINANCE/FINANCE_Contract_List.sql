DECLARE @PARM_Customer		VARCHAR(12)
DECLARE @PARM_EffectiveDate	DATETIME

SET @PARM_Customer	= 'ALL'
SET @PARM_EffectiveDate = '6/23/2021'

SELECT	CTR.contract_no
		, CTR.customer_no
		, CUST.Name AS Customer_Name
		, CTR.start_date
		, CTR.end_date
		, CTR.contract_type
		, CTR.date_signed
		, CTR.price_increase
		, CTR.cancellation_clause
		, CTR.renewal
		, CTR.prior_contract_no
		, CTR.salesperson
		, CUST.special_invoicing
		, CTR.no_series
		, CTR.current_year
		, CTR.total_years
		, CTR.locked
		, CTR.closed
		, CTR.regular_hrs
		, CTR.half_day
		, CTR.increase_percent
		, CTR.global_po_no
		, CTR.facility_po
		, CTR.pricing_date
		, CTR.link
		, CTR.pricing_change_target_date
		, CTR.contract_scrubbed
		, CUST.[Payment Terms Code] as payment_terms
FROM  dbo.Examinetics$Contract CTR 
	INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
WHERE (@PARM_Customer = 'ALL' OR CTR.customer_no = @PARM_Customer)
	AND CTR.start_date <= @PARM_EffectiveDate
	AND CTR.end_date >= @PARM_EffectiveDate
ORDER BY Customer_Name asc