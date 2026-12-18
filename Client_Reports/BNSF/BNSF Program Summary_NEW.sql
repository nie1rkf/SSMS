DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_START_2014 DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_STOP_2013 DATETIME
DECLARE @PARM_Division	VARCHAR(12)

SET @PARM_CLIENTID = '102457'
SET @PARM_START = '1/1/2008'
SET @PARM_STOP = '12/31/2013'
SET @PARM_START_2014 = '1/1/2014'
SET @PARM_STOP_2013 = CASE WHEN @PARM_STOP > '12/31/2013' THEN '12/31/2013' ELSE @PARM_STOP END

DECLARE @TBL_TESTS TABLE
(
	TEST			VARCHAR(50)
	, WO_No			VARCHAR(20)
	, EMP_CT		INT
	, TEST_CT		INT
)

DECLARE @TBL_EXAM TABLE											
(																
	WO_No				VARCHAR(20)
	, SERVICE_DATE		DATETIME
	, SERVICE_YEAR		INT
	, ORG2_ID			VARCHAR(20)								
	, ORG2_NAME			VARCHAR(30)								
	, ORG9_ID			VARCHAR(20)								
	, ORG9_NAME			VARCHAR(30)								
	, PARENT_ID			VARCHAR(20)								
	, PARENT_NAME		VARCHAR(30)								
	, TOTAL_UNITDAYS	DEC(5,2)
	, TOTAL_OHSDAYS		DEC(5,2)										
	, BASE_CHARGE		DEC(38,2)
	, TEST_CT			INT
	, EMP_CT			INT
	, HEARING			INT
	, CLEARANCE			INT
	, PFT				INT
	, RESPFIT			INT
	, VISION			INT								
)																

-- Insert actual test information for BNSF > 12/31/2013
IF @PARM_STOP > @PARM_STOP_2013
BEGIN												
	INSERT INTO @TBL_TESTS											
		SELECT	TEST												
				, WO_No												
				, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT								
				, COUNT(EMPLOYEE_ID) AS TEST_CT							
		FROM
		(
			SELECT	'Clearance' AS TEST
					, X.ORG2_ID
					, X.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS WO_No
					, MONTH(X.TEST_DATE) AS MON
					, YEAR(X.TEST_DATE) AS YR
					, X.TEST_DATE AS TEST_DATE
					, X.EMPLOYEE_ID
			FROM dbo.EXM_Clearance X 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'Hearing' AS TEST
					, X.ORG2_ID
					, X.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS WO_No
					, MONTH(X.TEST_DATE) AS MON
					, YEAR(X.TEST_DATE) AS YR
					, X.TEST_DATE AS TEST_DATE
					, X.EMPLOYEE_ID
			FROM dbo.HEARING X 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'RespFit' AS TEST
					, X.ORG2_ID
					, X.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS WO_No
					, MONTH(X.START_DATE) AS MON
					, YEAR(X.START_DATE) AS YR
					, X.START_DATE AS TEST_DATE
					, X.EMPLOYEE_ID
			FROM dbo.RESPFIT X 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'Spirometry' AS TEST
					, X.ORG2_ID
					, X.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS WO_No
					, MONTH(X.TEST_DATE) AS MON
					, YEAR(X.TEST_DATE) AS YR
					, X.TEST_DATE AS TEST_DATE
					, X.EMPLOYEE_ID
			FROM dbo.SPIROMETRY X 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'Vision' AS TEST
					, X.ORG2_ID
					, X.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS WO_No
					, MONTH(X.TEST_DATE) AS MON
					, YEAR(X.TEST_DATE) AS YR
					, X.TEST_DATE AS TEST_DATE
					, X.EMPLOYEE_ID
			FROM dbo.VISION X 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		) T
		WHERE T.ORG2_ID = @PARM_CLIENTID
			AND T.TEST_DATE BETWEEN @PARM_START_2014 AND @PARM_STOP
		GROUP BY TEST
				, WO_No
END

--SELECT * FROM @TBL_TESTS --WHERE WO_No = '206323'

IF @PARM_STOP >= '1/1/2011' AND @PARM_CLIENTID = '102457'
BEGIN
	INSERT INTO @TBL_EXAM
	-- Insert Navision test information for BNSF <= 12/31/2013
		SELECT	WO_No
				, SERVICE_DATE
				, YEAR(SERVICE_DATE) AS SERVICE_YEAR
				, Comp_no AS ORG2_ID
				, Company AS ORG2_NAME
				, Cust_no AS ORG9_ID
				, Customer AS ORG9_NAME
				, parent_contact AS PARENT_ID
				, MIS_Reports.dbo.uf_NAV_ContactInfo(parent_contact, 10) AS PARENT_NAME
				, SUM(unit_days) AS TOTAL_UNITDAYS
				, SUM(OHS_days * unit_days) AS TOTAL_OHSDAYS							
				, SUM(base_charge) AS BASE_CHARGE										
				, COALESCE(SUM(tests_audio), 0)											
					+ COALESCE(SUM(tests_PFT), 0)										
					+ COALESCE(SUM(tests_QNFT), 0)										
					+ COALESCE(SUM(tests_QLFT), 0)										
					+ COALESCE(SUM(tests_vision), 0) AS TEST_CT							
				, COALESCE(SUM(total_people), 0) AS EMP_CT	
				, COALESCE(SUM(tests_audio), 0) AS HEARING
				, COALESCE(SUM(tests_respclear), 0) AS CLEARANCE
				, COALESCE(SUM(tests_PFT), 0) AS PFT
				, COALESCE(SUM(tests_QNFT), 0) + COALESCE(SUM(tests_QLFT), 0) AS RESPFIT
				, COALESCE(SUM(tests_vision), 0) AS VISION
		FROM
		(
			SELECT	WOD.WO_No
					, service_date
					, Comp_no
					, Company
					, Cust_no
					, Customer
					, parent_contact
					, COALESCE(CASE WHEN service_type <> 'DATASVCS' THEN unit_days ELSE thirdparty_days END, 0) AS unit_days
					, COALESCE(OHS_days, 0) AS OHS_days
					, COALESCE(CASE WHEN service_type <> 'DATASVCS' THEN base_charge ELSE thirdparty_days * thirdparty_charge END, 0) AS base_charge
					, CASE WHEN WOL_type = 'CHARGE' AND WOL_no = 'PARTICIPANTS'		THEN WOL_items ELSE NULL END	AS total_people
					, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00001')			THEN WOL_items ELSE NULL END	AS tests_audio
					, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00010', '00011') THEN WOL_items ELSE NULL END	AS tests_respclear
					, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00020')			THEN WOL_items ELSE NULL END 	AS tests_PFT
					, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00021')			THEN WOL_items ELSE NULL END 	AS tests_QNFT
					, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00022')			THEN WOL_items ELSE NULL END 	AS tests_QLFT
					, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('10072')			THEN WOL_items ELSE NULL END 	AS tests_vision
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, COALESCE(WOH.[Service End Date], WOH.[Service Start Date]) AS service_date
						, WOH.service_type
						, CO.[Company No_] AS Comp_no
						, CO.[Company Name] AS Company
						, WOH.[Customer No_] AS Cust_no
						, WOH.[Customer Name] AS Customer
						, CASE WHEN ISNULL(CO.[Facility No_], '') <> '' THEN CO.[Facility No_] ELSE CO.[Company No_] END AS parent_contact
						, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates( WOH.No_) ELSE NULL END AS unit_days
						, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq( WOH.No_) ELSE 0 END AS OHS_days
						, CASE WHEN WOL.[Type] = 'CHARGE' THEN WOL.[Amount] ELSE 0 END AS base_charge
						, WOL.[Type] AS WOL_type
						, WOL.[No_] AS WOL_no
						, CONVERT(INT, CASE WHEN WOL.[No_ Completed] <> 0 THEN WOL.[No_ Completed] ELSE WOL.[No_ Serviced] END) AS WOL_items
						, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE ISNULL(DATEPART(day, WOH.[Service End Date] - WOH.[Service Start Date]), 1) END AS thirdparty_days
						, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE (SELECT TOP (1) price FROM EXAM_PROD.dbo.Examinetics$PRICING WHERE (contract_no = MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], COALESCE(WOH.[Service End Date], WOH.[Service Start Date]))) AND (type = 'CHARGE') AND (LEFT(product_no, 3) IN ('DAY','HDA')) ORDER BY line_no) END AS thirdparty_charge
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
						LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact CO ON Co.No_ = WOH.[Customer No_]
						LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$panel AS WOP ON WOL.[Type] = 'PANEL' AND WOP.panel_no = WOL.No_
						LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] AS CC ON WOL.[Type] = 'CHARGE' AND WOL.No_ = CC.Code
					WHERE CO.[Company No_] = @PARM_CLIENTID
						AND CASE WHEN YEAR(WOH.[Service End Date]) = 1753 THEN WOH.[Service Start Date] ELSE COALESCE(WOH.[Service End Date], WOH.[Service Start Date]) END 
							BETWEEN CASE WHEN @PARM_CLIENTID = '102457' THEN '1/1/2011' ELSE @PARM_START END AND @PARM_STOP_2013
						AND WOH.service_type IN ('AUDIO','MMP','DATASVCS')
						AND MIS_Reports.dbo.uf_NAV_WO_RevenueStatus(WOH.No_) IN ('SERVICED','ACTUAL')
						AND WOL.[Billing Option] = 'BILLABLE'
						AND WOL.[Type] IN ('CHARGE', 'PANEL', 'TEST')
						AND (WOL.[No_ Completed] > 0 OR WOL.[No_ Serviced] > 0)
				) AS WOD
		) AS WOF
		WHERE Comp_no IN 
				(
					SELECT No_ 
					FROM EXAM_PROD.dbo.[Examinetics$Contact] 
					WHERE [Facility No_] IN (@PARM_Division) 
						AND [Type] <> 1
				)
			OR @PARM_Division IS NULL
		GROUP BY WO_no
				, service_date
				, Comp_no
				, Company
				, Cust_no
				, Customer
				, parent_contact
		HAVING COALESCE(SUM(total_people), 0) > 0
END

IF @PARM_START < '1/1/2011' AND @PARM_CLIENTID = '102457'
BEGIN
	INSERT INTO @TBL_EXAM
		SELECT	WO_no											AS WO_No			
				, service_date									AS SERVICE_DATE	
				, service_year									AS SERVICE_YEAR	
				, Comp_no										AS ORG2_ID		
				, Company										AS ORG2_NAME		
				, Cust_no			   							AS ORG9_ID		
				, Customer			   							AS ORG9_NAME		
				, parent_contact	   							AS PARENT_ID		
				, parent_name		   							AS PARENT_NAME	
				, total_unitdays	   							AS TOTAL_UNITDAYS
				, COALESCE(total_OHSdays, total_unitdays, 0)	AS TOTAL_OHSDAYS	
				, base_charge		   							AS BASE_CHARGE	
				, tests_total		   							AS TEST_CT		
				, people_total		   							AS EMP_CT		
				, tests_audio		   							AS HEARING		
				, tests_respclear	   							AS CLEARANCE		
				, tests_PFT			   							AS PFT			
				, COALESCE(tests_QNFT, 0) 
					+ COALESCE(tests_QLFT, 0)					AS RESPFIT
				, tests_vision									AS VISION		
		FROM MIS_Reports.dbo.NAV_ProgramDetail
		WHERE (Comp_no = @PARM_CLIENTID)
			AND (service_date BETWEEN @PARM_START AND '12/31/2010')
			AND (Comp_no IN 
					(
						SELECT No_ 
						FROM EXAM_PROD.dbo.[Examinetics$Contact] 
						WHERE [Facility No_] IN (@PARM_Division) 
							AND [Type] <> 1
					)
				OR @PARM_Division IS NULL)
END

-- SELECT * FROM @TBL_EXAM WHERE ORG9_ID = '160313'

IF @PARM_STOP > @PARM_STOP_2013
BEGIN												
-- Append workorder information only after 12/31/2013
	INSERT INTO @TBL_EXAM
		SELECT *
		FROM
		(
			SELECT	WO_No
					, SERVICE_DATE
					, YEAR(SERVICE_DATE) AS SERVICE_YEAR
					, Comp_no AS ORG2_ID
					, Company AS ORG2_NAME
					, Cust_no AS ORG9_ID
					, Customer AS ORG9_NAME
					, parent_contact AS PARENT_ID
					, MIS_Reports.dbo.uf_NAV_ContactInfo(parent_contact, 10) AS PARENT_NAME
					, SUM(unit_days) AS TOTAL_UNITDAYS
					, SUM(OHS_days * unit_days) AS TOTAL_OHSDAYS							
					, SUM(base_charge) AS BASE_CHARGE										
					, 0 AS TEST_CT
					, 0 AS EMP_CT
					, 0 AS HEARING	
					, 0 AS CLEARANCE
					, 0 AS PFT		
					, 0 AS RESPFIT
					, 0 AS VISION
			FROM			
			(
				SELECT	WO_No
						, service_date
						, Comp_no
						, Company
						, Cust_no
						, Customer
						, parent_contact
						, COALESCE(CASE WHEN service_type <> 'DATASVCS' THEN unit_days ELSE thirdparty_days END, 0) AS unit_days
						, COALESCE(OHS_days, 0) AS OHS_days
						, COALESCE(CASE WHEN service_type <> 'DATASVCS' THEN base_charge ELSE thirdparty_days * thirdparty_charge END, 0) AS base_charge
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, COALESCE(WOH.[Service End Date], WOH.[Service Start Date]) AS service_date
							, WOH.service_type
							, CO.[Company No_] AS Comp_no
							, CO.[Company Name] AS Company
							, WOH.[Customer No_] AS Cust_no
							, WOH.[Customer Name] AS Customer
							, CASE WHEN ISNULL(CO.[Facility No_], '') <> '' THEN CO.[Facility No_] ELSE CO.[Company No_] END AS parent_contact
							, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates( WOH.No_) ELSE NULL END AS unit_days
							, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq( WOH.No_) ELSE 0 END AS OHS_days
							, CASE WHEN WOL.[Type] = 'CHARGE' THEN WOL.[Amount] ELSE 0 END AS base_charge
							, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE ISNULL(DATEPART(day, WOH.[Service End Date] - WOH.[Service Start Date]), 1) END AS thirdparty_days
							, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE (SELECT TOP (1) price FROM EXAM_PROD.dbo.Examinetics$PRICING WHERE (contract_no = MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], COALESCE(WOH.[Service End Date], WOH.[Service Start Date]))) AND (type = 'CHARGE') AND (LEFT(product_no, 3) IN ('DAY','HDA')) ORDER BY line_no) END AS thirdparty_charge
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
							LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact CO ON Co.No_ = WOH.[Customer No_]
							LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] AS CC ON WOL.[Type] = 'CHARGE' AND WOL.No_ = CC.Code
						WHERE CO.[Company No_] = @PARM_CLIENTID
							AND COALESCE(WOH.[Service End Date], WOH.[Service Start Date]) BETWEEN DATEADD(d, 1, @PARM_STOP_2013) AND @PARM_STOP
							AND WOH.service_type IN ('AUDIO','MMP','DATASVCS')
							AND MIS_Reports.dbo.uf_NAV_WO_RevenueStatus(WOH.No_) IN ('SERVICED','ACTUAL')
							AND WOL.[Billing Option] = 'BILLABLE'
							AND WOL.[Type] IN ('CHARGE', 'PANEL', 'TEST')
							AND (WOL.[No_ Completed] > 0 OR WOL.[No_ Serviced] > 0)
					) AS WOD
			) AS WOF
			GROUP BY WO_no
					, service_date
					, Comp_no
					, Company
					, Cust_no
					, Customer
					, parent_contact
			HAVING SUM(unit_days) > 0
		) S
		WHERE ORG9_ID IN 
				(
					SELECT No_ 
					FROM EXAM_PROD.dbo.[Examinetics$Contact] 
					WHERE [Facility No_] IN (@PARM_Division) 
						AND [Type] <> 1
				)
			OR @PARM_Division IS NULL
END

--SELECT * FROM @TBL_EXAM ORDER BY ORG9_NAME --WHERE ORG9_ID = '160278'

--  Combine tables
SELECT *
FROM
(
	SELECT	WO_No			
			, MONTH(SERVICE_DATE) AS MON
			, SERVICE_YEAR	
			, ORG2_ID		
			, ORG2_NAME		
			, ORG9_ID		
			, ORG9_NAME		
			, PARENT_ID		
			, PARENT_NAME	
			, TOTAL_UNITDAYS
			, TOTAL_OHSDAYS	
			, BASE_CHARGE	
			, TEST_CT		
			, EMP_CT		
			, HEARING		
			, RESPFIT		
			, PFT			
			, VISION
	FROM @TBL_EXAM
	WHERE SERVICE_YEAR <= YEAR(@PARM_STOP_2013)

	UNION ALL
	SELECT	E.WO_No			
			, MONTH(E.SERVICE_DATE) AS MON
			, E.SERVICE_YEAR	
			, E.ORG2_ID		
			, E.ORG2_NAME		
			, E.ORG9_ID		
			, E.ORG9_NAME		
			, E.PARENT_ID		
			, E.PARENT_NAME	
			, E.TOTAL_UNITDAYS
			, E.TOTAL_OHSDAYS	
			, E.BASE_CHARGE	
			, COALESCE(T.HEARING, 0) + COALESCE(T.RESPFIT, 0) + COALESCE(T.PFT, 0) + COALESCE(T.VISION, 0) AS TEST_CT		
			, T.EMP_CT		
			, T.HEARING		
			, T.RESPFIT		
			, T.PFT			
			, T.VISION
	FROM @TBL_EXAM E
		INNER JOIN
			(
				SELECT	WO_No
						, COALESCE(SUM(CLEARANCE), 0)	AS CLEARANCE
						, COALESCE(SUM(HEARING), 0)		AS HEARING
						, COALESCE(SUM(RESPFIT), 0)		AS RESPFIT
						, COALESCE(SUM(PFT), 0)			AS PFT
						, COALESCE(SUM(VISION), 0)		AS VISION
						, COALESCE(SUM(EMP_CT), 0)		AS EMP_CT
				FROM
				(
					SELECT	WO_No
							, CASE WHEN TEST = 'Clearance'		THEN TEST_CT END AS CLEARANCE
							, CASE WHEN TEST = 'Hearing'		THEN TEST_CT END AS HEARING
							, CASE WHEN TEST = 'RespFit'		THEN TEST_CT END AS RESPFIT
							, CASE WHEN TEST = 'Spirometry'		THEN TEST_CT END AS PFT
							, CASE WHEN TEST = 'Vision'			THEN TEST_CT END AS VISION
							, EMP_CT
					FROM @TBL_TESTS
				) F
				GROUP BY WO_No
			) T ON T.WO_NO = E.WO_NO
--	WHERE SERVICE_YEAR > YEAR(@PARM_STOP_2013)
) T
ORDER BY ORG9_NAME
		, SERVICE_YEAR
		, MON
