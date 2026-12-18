DECLARE @PARM_YR	INT
SET @PARM_YR = 2026

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PRODUCTS'))
DROP TABLE #TBL_PRODUCTS;

CREATE TABLE #TBL_PRODUCTS
(
	Product_No		VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Description	VARCHAR(100) COLLATE Latin1_General_100_CI_AS
)

INSERT INTO #TBL_PRODUCTS
VALUES
('XRAY MOBILE', 'XRAY MOBILE')
, ('WEEKEND UPCHARGE', 'WEEKEND UPCHARGE')
, ('SHIPPING & HANDLING', 'SHIPPING & HANDLING')
, ('SURCHARGE ROUTED', 'SURCHARGE ROUTED')
, ('SALUX SETUP', 'SALUX SETUP')
, ('SALUX ANNUAL ADMIN', 'SALUX ANNUAL ADMIN')
, ('SALUX ADDL LOC  T1', 'SALUX ADDL LOC  T1')
, ('SALUX ADDL LOC  T2', 'SALUX ADDL LOC  T2')
, ('SALUX ADDL LOC  T3', 'SALUX ADDL LOC  T3')
, ('SALUX ADDL LOC  T4', 'SALUX ADDL LOC  T4')
, ('SALUX ADDL LOC  T5', 'SALUX ADDL LOC  T5')
, ('SALUX RENTAL TIER 1', 'SALUX RENTAL TIER 1')
, ('SALUX RENTAL TIER 2', 'SALUX RENTAL TIER 2')
, ('SALUX RENTAL TIER 3', 'SALUX RENTAL TIER 3')
, ('SALUX RENTAL TIER 4', 'SALUX RENTAL TIER 4')
, ('SALUX RENTAL TIER 5', 'SALUX RENTAL TIER 5')
, ('SALUX RENTAL TIER 6', 'SALUX RENTAL TIER 6')
, ('SALUX RENTAL TIER 7', 'SALUX RENTAL TIER 7')
, ('SALUX RENTAL TIER 8', 'SALUX RENTAL TIER 8')
, ('SAFETY SANI FUEL', 'SAFETY SANI FUEL')
, ('RESPIRATOR LOAN FEE', 'RESPIRATOR LOAN FEE')
, ('QNFT 2WK ON DEMAND', 'QNFT 2WK ON DEMAND')
, ('QNFT 4WK ON DEMAND', 'QNFT 4WK ON DEMAND')
, ('PORTACOUNT', 'PORTACOUNT')
, ('00010', 'RespCLR')
, ('00023', 'RespCLR')
, ('00024', 'RespCLR')
, ('00201', 'RespCLR')
, ('00200', 'Test:CustSubmit')
, ('00203', 'Test:CustSubmit')
, ('5035', 'Test:CustSubmit')
, ('1720', 'Clearance')
, ('1721', 'Clearance')
, ('5068', 'WRE')
, ('5069', 'WRE')
, ('5070', 'WRE')
, ('2402', 'X-Ray')
, ('2403', 'X-Ray')
, ('2404', 'X-Ray')
, ('2405', 'X-Ray')
, ('2410', 'X-Ray')
, ('2416', 'X-Ray')
, ('5030', 'Historical Data Keyed')
, ('2995', 'Clearance')
, ('3010', 'Clearance')
, ('3020', 'Clearance')
, ('3025', 'Clearance')
, ('3030', 'Clearance')
, ('3040', 'Clearance')
, ('3050', 'Clearance')
, ('3060', 'Clearance')
, ('3070', 'Clearance')
, ('3080', 'Clearance')
, ('3090', 'Clearance')
, ('3095', 'Clearance')
, ('3100', 'Clearance')
, ('3110', 'Clearance')
, ('3112', 'Clearance')
, ('3120', 'Clearance')
, ('3123', 'Clearance')
, ('3125', 'Clearance')
, ('3130', 'Clearance')
, ('3135', 'Clearance')
, ('3145', 'Clearance')
, ('HDAY- 4M / 1 OHS', 'DAY- 4SALUX / UNIT')
, ('HDAY- 4SALUX / CONF', 'DAY- 4SALUX / CONF')
, ('HDAY- 4SALUX / UNIT', 'DAY- 4SALUX / UNIT')
, ('DAY- 4M / 1 OHS', 'DAY- 4SALUX / UNIT')
, ('DAY- 4SALUX / UNIT', 'DAY- 4SALUX / UNIT')
, ('DAY- 4SALUX / CONF', 'DAY- 4SALUX / CONF')
, ('DAY- 4SALUX / UNIT', 'DAY- 4SALUX / UNIT')
, ('DAY- 6SALUX / CONF', 'DAY- 6SALUX / CONF')
, ('DAY- 6SALUX / UNIT', 'DAY- 6SALUX / UNIT')
, ('DAY- 8SALUX / CONF', 'DAY- 8SALUX / CONF')
, ('DAY- 8SALUX / UNIT', 'DAY- 8SALUX / UNIT')
, ('HDAY- MMP / 5 OHS', 'DAY- MMP / 5 OHS')
, ('DAY- MMP / 5 OHS', 'DAY- MMP / 5 OHS')
, ('DAY- SINGLE UNIT', 'DAY- SINGLE UNIT')
, ('TECH FEE', 'TECH FEE')
, ('TECH FEE SERVICE', 'TECH FEE')
, ('TELE TECH', 'TELE TECH')
, ('OT RATE', 'OT RATE')
, ('OT - MMP UNIT', 'OT RATE')
, ('PLHCP', 'PLHCP')
, ('OT - PLHCP', 'PLHCP')
, ('PROFESSIONAL STAFF', 'PROFESSIONAL STAFF')
, ('MAILING FEE', 'MAILING FEE')
, ('EQUIPMENT', 'EQUIPMENT')
, ('5146', 'Air Sampling')
, ('5146', 'IH Services')
, ('5147', 'IH Services')
, ('5148', 'IH Services')
, ('5149', 'IH Services')
, ('5151', 'IH Services')
, ('5152', 'IH Services')
, ('5156', 'IH Services')
, ('5157', 'IH Services')
, ('5158', 'IH Services')
, ('5159', 'IH Services')
, ('5161', 'IH Services')
, ('5164', 'Safety')
, ('5165', 'Safety')
, ('5166', 'Safety')
, ('5167', 'Safety')
, ('5145', 'Noise')
, ('5171', 'Noise')
, ('5172', 'Noise')
, ('5173', 'Noise')
, ('5174', 'Noise')
, ('CLINIC STAFF-FT', 'CLINIC STAFF-FT')
, ('1162', 'Blood Test')
, ('1170', 'Blood Test')
, ('1180', 'Blood Test')
, ('1185', 'Blood Test')
, ('1210', 'Blood Test')
, ('1260', 'Blood Test')
, ('1305', 'Blood Test')
, ('1330', 'Blood Test')
, ('1350', 'Blood Test')
, ('1370', 'Blood Test')
, ('1372', 'Blood Test')
, ('1400', 'Blood Test')
, ('1430', 'Blood Test')
, ('5110', 'Blood Test')
, ('6340', 'Blood Test')
, ('10020', 'Blood Test')
, ('2096', 'Urinalysis Test')
, ('2110', 'Urinalysis Test')
, ('2120', 'Urinalysis Test')
, ('2130', 'Urinalysis Test')
, ('2140', 'Urinalysis Test')
, ('2210', 'Urinalysis Test')
, ('2240', 'Urinalysis Test')
, ('1580', 'ECG')
, ('3RD PARTY NOISE', '3RD PARTY NOISE')
, ('3RD PARTY SALUX TEST', '3RD PARTY SALUX TEST')
, ('4065', 'Service:DCP')
, ('4100', 'Service:DCP')
, ('5031', 'Service:DCP')
, ('5033', 'Service:DCP')
, ('5036', 'Service:DCP')
, ('ON SITE DATA PROCESS', 'Service:DCP')
, ('RECORD RETENTION', 'Service:DCP')
, ('SCANNING', 'Service:DCP')
, ('5072', 'Service:Audiology')
, ('5079', 'Service:Audiology')
, ('SALUX GPS FEE', 'SALUX GPS FEE')
, ('DISC-CANCELLATION', 'DISC-CANCELLATION')
, ('DISC-SERVICE ISSUE', 'DISC-SERVICE ISSUE')
, ('CANCEL', 'CANCEL')

;WITH THIS_YEAR
AS
(
	SELECT	@PARM_YR		AS YR
			, WOH.No_		AS WO_No
			, K.contract_no	AS Contract_No
			, CONVERT(INT,  WOL.[No_ Invoiced])	AS Best_Line_No
			, CASE WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram' ELSE WOL.No_ END	AS WOL_Product_No
			, CASE WHEN TBL.Product_No IS NOT NULL THEN TBL.Description 
					WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram'
					ELSE WOL.Description	END AS WOL_Description
			--, WOL.Description		AS WOL_Description
			, CONVERT(INT,  WOL.Price) AS WOL_Price
			, CONVERT(INT,  P.Price) AS P_Price
			, CONVERT(INT,  P.minimum) AS P_Minimum
			, CASE WHEN P.minimum > 0 THEN  CONVERT(INT, ROUND(P.minimum / P.Price, 0)) ELSE 0 END AS Minimum_No
			, CONVERT(INT, WOL.[No_ Invoiced] * WOL.Price) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL 
				LEFT OUTER JOIN #TBL_PRODUCTS TBL ON TBL.Product_No = WOL.No_ COLLATE Latin1_General_100_CI_AS
			ON WOL.[Work Order No_] = WOH.No_
		INNER JOIN dbo.Examinetics$Contract K ON WOH.contract_no = k.contract_no
										--AND K.contract_status = 'ACTIVE'
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = K.Contract_No
												AND P.product_no = WOL.No_
	WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOL.[No_ Invoiced] > 0
		AND WOL.Amount > 0
		AND P.Price IS NOT NULL

	UNION 
	SELECT	@PARM_YR		AS YR
			, WOH.No_		AS WO_No
			, K.contract_no	AS Contract_No
			, CONVERT(INT,  L.Best_Line_No)	AS Best_Line_No
			, CASE WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram' ELSE WOL.No_ END	AS WOL_Product_No
			, CASE WHEN TBL.Product_No IS NOT NULL THEN TBL.Description 
					WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram'
					ELSE WOL.Description	END AS WOL_Description
			--, WOL.Description		AS WOL_Description
			, CONVERT(INT,  WOL.Price) AS WOL_Price
			, CONVERT(INT,  P.Price) AS P_Price
			, CONVERT(INT,  P.minimum) AS P_Minimum
			, CASE WHEN P.minimum > 0 THEN  CONVERT(INT, ROUND(P.minimum / P.Price, 0)) ELSE 0 END AS Minimum_No
			, CONVERT(INT, L.Best_Line_No * WOL.Price) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL 
				LEFT OUTER JOIN #TBL_PRODUCTS TBL ON TBL.Product_No = WOL.No_ COLLATE Latin1_General_100_CI_AS
			ON WOL.[Work Order No_] = WOH.No_
		INNER JOIN dbo.Examinetics$Contract K ON WOH.contract_no = k.contract_no
										--AND K.contract_status = 'ACTIVE'
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = K.Contract_No
												AND P.product_no = WOL.No_
		INNER JOIN
			(
				SELECT	WOH.No_ AS WO_No
						, WOL.[Line No_] AS Line_No
						, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
											ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
													CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
														ELSE WOL.[No_ Completed] END END END
									, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
											WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
											WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
											WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
											WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS Best_Line_No
				FROM dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				WHERE WOL.[Billing Option] = 'BILLABLE'
			) L ON L.WO_No = WOL.[Work Order No_]
				AND L.Line_No = WOL.[Line No_]
	WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND WOL.[No_ Invoiced] = 0
		AND WOL.Amount > 0
),

--SELECT * FROM THIS_YEAR 

LAST_YEAR
AS
(
	SELECT	@PARM_YR - 1		AS YR
			, WOH.No_		AS WO_No
			, K.contract_no	AS Contract_No
			, CONVERT(INT,  WOL.[No_ Invoiced])	AS Best_Line_No
			, CASE WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram' ELSE WOL.No_ END	AS WOL_Product_No
			, CASE WHEN TBL.Product_No IS NOT NULL THEN TBL.Description 
					WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram'
					ELSE WOL.Description	END AS WOL_Description
			--, WOL.Description		AS WOL_Description
			, CONVERT(INT,  WOL.Price) AS WOL_Price
			, CONVERT(INT,  P.Price) AS P_Price
			, CONVERT(INT,  P.minimum) AS P_Minimum
			, CASE WHEN P.minimum > 0 THEN  CONVERT(INT, ROUND(P.minimum / P.Price, 0)) ELSE 0 END AS Minimum_No
			, CONVERT(INT, WOL.[No_ Invoiced] * WOL.Price) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL 
				LEFT OUTER JOIN #TBL_PRODUCTS TBL ON TBL.Product_No = WOL.No_ COLLATE Latin1_General_100_CI_AS
			ON WOL.[Work Order No_] = WOH.No_
		INNER JOIN dbo.Examinetics$Contract K ON WOH.contract_no = k.contract_no
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = K.Contract_No
												AND P.product_no = WOL.No_
	WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR - 1
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOL.[No_ Invoiced] > 0
		AND WOL.Amount > 0
		AND P.Price IS NOT NULL
),

LAST_LAST_YEAR
AS
(
	SELECT	@PARM_YR - 2		AS YR
			, WOH.No_		AS WO_No
			, K.contract_no	AS Contract_No
			, CONVERT(INT,  WOL.[No_ Invoiced])	AS Best_Line_No
			, CASE WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram' ELSE WOL.No_ END	AS WOL_Product_No
			, CASE WHEN TBL.Product_No IS NOT NULL THEN TBL.Description 
					WHEN WOL.No_ = 'NOTE' AND WOL.Description LIKE 'Clinic Audiogram%' THEN 'Clinic Audiogram'
					ELSE WOL.Description	END AS WOL_Description
			--, WOL.Description		AS WOL_Description
			, CONVERT(INT,  WOL.Price) AS WOL_Price
			, CONVERT(INT,  P.Price) AS P_Price
			, CONVERT(INT,  P.minimum) AS P_Minimum
			, CASE WHEN P.minimum > 0 THEN  CONVERT(INT, ROUND(P.minimum / P.Price, 0)) ELSE 0 END AS Minimum_No
			, CONVERT(INT, WOL.[No_ Invoiced] * WOL.Price) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL 
				LEFT OUTER JOIN #TBL_PRODUCTS TBL ON TBL.Product_No = WOL.No_ COLLATE Latin1_General_100_CI_AS
			ON WOL.[Work Order No_] = WOH.No_
		INNER JOIN dbo.Examinetics$Contract K ON WOH.contract_no = k.contract_no
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = K.Contract_No
												AND P.product_no = WOL.No_
	WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR - 2
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOL.[No_ Invoiced] > 0
		AND WOL.Amount > 0
		AND P.Price IS NOT NULL
)

SELECT	C.[Company No_]				AS Company_No
		, C.[Company Name]			AS Company_Name
		, WOH.[Customer No_]		AS Customer_No
		, WOH.[Customer Name]		AS Customer_Name
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
		, WOH.service_type			AS Service_Type
		, A.*
FROM
(
	SELECT *
	FROM THIS_YEAR

	UNION ALL
	SELECT *
	FROM LAST_YEAR

	UNION ALL
	SELECT *
	FROM LAST_LAST_YEAR
) A
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		ON WOH.No_ = A.WO_No
