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

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	  Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Service_Type			VARCHAR(20)
	, Yr_Sort				INT
	, YR					INT
	, Yr_Label				VARCHAR(10)
	, WO_No					VARCHAR(20)
	, Contract_No			VARCHAR(20)
	, Best_Line_No			INT
	, Product_No			VARCHAR(20)
	, Description			VARCHAR(100)
	, P_Minimum				INT
	, Minimum_No			INT
	, Data_Values			INT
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
	, Yr_Sort			INT	
	, YR				INT	
	, Yr_Label			VARCHAR(10)		
	, Contract_No		VARCHAR(20)		
	, WOL_Price_Category VARCHAR(20)	
	, Product_No		VARCHAR(20)		
	, Description		VARCHAR(100)
	, LY_Best_Line_No		INT
	, TY_Best_Line_No		INT
	, Data_Values		INT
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
, ('SALUX RENTAL TIER 0', 'SALUX RENTAL TIER 0')
, ('SALUX RENTAL TIER 1', 'SALUX RENTAL TIER 1')
, ('SALUX RENTAL TIER 2', 'SALUX RENTAL TIER 2')
, ('SALUX RENTAL TIER 3', 'SALUX RENTAL TIER 3')
, ('SALUX RENTAL TIER 4', 'SALUX RENTAL TIER 4')
, ('SALUX RENTAL TIER 5', 'SALUX RENTAL TIER 5')
, ('SALUX RENTAL TIER 6', 'SALUX RENTAL TIER 6')
, ('SALUX RENTAL TIER 7', 'SALUX RENTAL TIER 7')
, ('SALUX RENTAL TIER 8', 'SALUX RENTAL TIER 8')
, ('SALUX RENTAL TIER 8', 'SALUX RENTAL TIER 8')
, ('SALUX KIT', 'SALUX KIT')
, ('SALUX TABLET', 'SALUX TABLET')
, ('SALUX BRIEFCASE', 'SALUX BRIEFCASE')
, ('SALUX LATE FEES', 'SALUX LATE FEES')
, ('SALUX CHARGING CABLE', 'SALUX CHARGING CABLE')
, ('SALUX AUDIOMETER', 'SALUX AUDIOMETER')
, ('SALUX HEADSET', 'SALUX HEADSET')
, ('SALUX CALIBRATION', 'SALUX CALIBRATION')
, ('SALUX ADDL LOC  T0', 'SALUX ADDL LOC T0')
, ('SALUX ADDL LOC  T200', 'SALUX ADDL LOC T200')
, ('SALUX ADDL LOC T200', 'SALUX ADDL LOC T200')
, ('SALUX ADDL LOC T999', 'SALUX ADDL LOC T999')
, ('SAFETY SANI FUEL', 'SAFETY SANI FUEL')
, ('RESPIRATOR LOAN FEE', 'RESPIRATOR LOAN FEE')
, ('QNFT 2WK ON DEMAND', 'QNFT 2WK ON DEMAND')
, ('QNFT 4WK ON DEMAND', 'QNFT 4WK ON DEMAND')
, ('PORTACOUNT', 'PORTACOUNT')
, ('PHYSICIAN FEE', 'PHYSICIAN FEE')
, ('ABNORMAL AUDIO', 'ABNORMAL AUDIO')
, ('SHIFT', 'SHIFT')
, ('00010', 'RespCLR')
, ('00012', 'PFT,BP,Pulse,CL-RC')
, ('00013', 'PFT,BP,Pulse,CL-RC,PLHCP')
, ('00020', 'PFT,BP,Pulse')
, ('00014', 'RespCLR')
, ('00022', 'RespCLR')
, ('00023', 'RespCLR')
, ('00024', 'RespCLR')
, ('00025', 'RespCLR')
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
, ('2419', 'X-Ray')
, ('5030', 'Historical Data Keyed')
, ('2995', 'Clearance')
, ('2996', 'Clearance')
, ('3000', 'Clearance')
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
, ('DAY- 6SALUX / CONF', 'DAY- 6SALUX / CONF')
, ('DAY- 6SALUX / UNIT', 'DAY- 6SALUX / UNIT')
, ('DAY- 8SALUX / CONF', 'DAY- 8SALUX / CONF')
, ('DAY- 8SALUX / UNIT', 'DAY- 8SALUX / UNIT')
, ('DAY- 8M / 1 OHS', 'DAY- 8M / 1 OHS')
, ('HDAY- MMP / 5 OHS', 'DAY- MMP / 5 OHS')
, ('DAY- MMP / 3 OHS', 'DAY- MMP / 3 OHS')
, ('DAY- MMP / 4 OHS', 'DAY- MMP / 4 OHS')
, ('DAY- MMP / 5 OHS', 'DAY- MMP / 5 OHS')
, ('DAY- SINGLE UNIT', 'DAY- SINGLE UNIT')
, ('TECH FEE', 'TECH FEE')
, ('TECH FEE SERVICE', 'TECH FEE')
, ('TECH FEE FIT', 'TECH FEE')
, ('TELE TECH', 'TELE TECH')
, ('OT RATE', 'OT RATE')
, ('OT - MMP UNIT', 'OT RATE')
, ('OT - PHYSICIAN FEE', 'OT RATE')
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
, ('CLINIC STAFF-FT', 'Clinic Mgmt')
, ('CLINIC STAFF-OT', 'Clinic Mgmt')
, ('CLINIC STAFF-SET UP', 'Clinic Mgmt')
, ('12804', 'Clinic Mgmt')
, ('12861', 'Clinic Mgmt')
, ('1160', 'Blood Test')
, ('1162', 'Blood Test')
, ('1170', 'Blood Test')
, ('1180', 'Blood Test')
, ('1185', 'Blood Test')
, ('1190', 'Blood Test')
, ('1200', 'Blood Test')
, ('1210', 'Blood Test')
, ('1260', 'Blood Test')
, ('1300', 'Blood Test')
, ('1305', 'Blood Test')
, ('1330', 'Blood Test')
, ('1350', 'Blood Test')
, ('1370', 'Blood Test')
, ('1372', 'Blood Test')
, ('1373', 'Blood Test')
, ('1400', 'Blood Test')
, ('1430', 'Blood Test')
, ('1456', 'Blood Test')
, ('1585', 'Blood Test')
, ('5110', 'Blood Test')
, ('6340', 'Blood Test')
, ('10020', 'Blood Test')
, ('1610', 'TB Test')
, ('1620', 'TB Test')
, ('1637', 'Hepatitis B')
, ('1638', 'Hepatitis B')
, ('2096', 'Urinalysis Test')
, ('2110', 'Urinalysis Test')
, ('2120', 'Urinalysis Test')
, ('2130', 'Urinalysis Test')
, ('2140', 'Urinalysis Test')
, ('2210', 'Urinalysis Test')
, ('2240', 'Urinalysis Test')
, ('1580', 'ECG')
, ('2270', 'Vision Test')
, ('3RD PARTY NOISE', '3RD PARTY NOISE')
, ('3RD PARTY SALUX TEST', '3RD PARTY SALUX TEST')
, ('3RD PARTY LOC KIT', '3RD PARTY LOC KIT')
, ('QNFT TRIAL ON DEMAND', 'QNFT TRIAL ON DEMAND')
, ('4065', 'Service:DCP')
, ('4100', 'Service:DCP')
, ('5031', 'Service:DCP')
, ('5033', 'Service:DCP')
, ('5036', 'Service:DCP')
, ('ON SITE DATA PROCESS', 'Service:DCP')
, ('RECORD RETENTION', 'Service:DCP')
, ('SCANNING', 'Service:DCP')
, ('00007', 'Service:Audiology')
, ('5072', 'Service:Audiology')
, ('5075', 'Service:Audiology')
, ('5079', 'Service:Audiology')
, ('SALUX GPS FEE', 'SALUX GPS FEE')
, ('DISC-CANCELLATION', 'DISC-CANCELLATION')
, ('DISC-SERVICE ISSUE', 'DISC-SERVICE ISSUE')
, ('CANCEL', 'CANCEL')
, ('HCP BINDER', 'HCP BINDER')
, ('MANUAL INV CREATION', 'MANUAL INV CREATION')
, ('PHLEBOTOMIST', 'PHLEBOTOMIST')
, ('DOT CARD PORTAL', 'DOT CARD PORTAL')
, ('RESPIRATOR FILTERS', 'RESPIRATOR FILTERS')
, ('CALIBRATIONS', 'CALIBRATIONS')
, ('MEDICIAL DIRECTOR', 'MEDICIAL DIRECTOR')
, ('IT DEV', 'IT DEV')
, ('SHIPPING EXPEDITED', 'SHIPPING EXPEDITED')
, ('1129', 'OnDemand Tier 5 Data Overage')
, ('1133', 'OnDemand Test Count')
, ('1134', 'OnDemand Test Overage')
, ('INFORM DIGITAL', 'INFORM DIGITAL')
, ('NURSE FEE', 'NURSE FEE')
, ('CUSTOM REPORTS', 'CUSTOM REPORTS')
, ('OTHER', 'OTHER')
, ('GENERATOR', 'GENERATOR')
, ('PROGRAM REVIEW', 'PROGRAM REVIEW')
, ('AUDIOMETER INTERFACE', 'AUDIOMETER INTERFACE')
, ('1803', 'Pamphlets')
, ('1805', 'Pamphlets')
, ('1640', 'Physician')
, ('8120', 'Storage')
, ('CLEARANCE TRACKING', 'CLEARANCE TRACKING')
, ('5153', 'Construct Safety')
, ('00028', 'RespCLR')
, ('00490', 'MD Exam')
, ('12805', 'Benzene Periodic Clinic Mgmt')
, ('12858', 'AudioT,PTPH,QNFT')                                                                                                                                                                              
, ('12878', 'AudioT,DTCPH,Vision')                                                                                                                                                                              
, ('12884', 'Clinic Mgmt: Vision')
, ('12887', 'AudioT,DTCPH,QLFT')                                                                                                                            
, ('12919', 'Clinic Mgmt: QNT Respirator Fit Testing')
, ('1650', 'PFT')
, ('3150', 'Clearance')
, ('1310', 'Blood Test')
, ('1420', 'Blood Test')
, ('1590', 'Exam: Guaiac')
, ('1651', 'PFT')
, ('1710', 'Respirator Paper')
, ('1711', 'Respirator Online')
, ('1804', 'Pamphlet')
, ('1930', 'QLFT')
, ('1940', 'QNFT')
, ('2095', 'Urinalysis Test')
, ('2200', 'Urinalysis Test')
, ('2351', 'Vitals')
, ('2400', 'X-Ray')
, ('3065', 'Clearance')
, ('3124', 'Clearance')
, ('4067', 'Custom Report')
, ('5032', 'Service : Data Dump')
, ('5071', 'Service: Professional Services')
, ('5140', 'CAOHC')
, ('5154', 'Construct Safety')
, ('5540', 'Blood Test')
, ('5710', 'Blood Test')
, ('8000', 'Clinic Mgmt')
, ('8016', 'Clinic Mgmt')
, ('8020', 'Clinic Mgmt')
, ('8040', 'Clinic Mgmt')
, ('8050', 'Clinic Mgmt')
, ('8060', 'Clinic Mgmt')
, ('8121', 'Storage')
, ('8122', 'Storage')
, ('8123', 'Storage')
, ('SETUP', 'SETUP')
, ('DOSIMETER CHAR DOCK', 'DOSIMETER CHAR DOCK')
, ('DOSIMETER REPLACE', 'DOSIMETER REPLACE')
, ('DOSIMETER WNDSCREEN', 'DOSIMETER WNDSCREEN')
, ('DOSIMETER CALI REPL', 'DOSIMETER CALI REPL')
, ('DATA ADMIN FEE', 'DATA ADMIN FEE')

;WITH THIS_YEAR
AS
(
	SELECT	@PARM_YR		AS YR
			, 1				AS Yr_Sort
			, CONVERT(VARCHAR(10), @PARM_YR) AS Yr_Label
			, WOH.No_		AS WO_No
			, K.contract_no	AS Contract_No
			, L.Best_Line_No
			, COALESCE(WOL.No_, P.product_no) AS Product_No
			, TBL.Description
			, CONVERT(INT,  P.minimum) AS P_Minimum
			, CASE WHEN P.minimum > 0 THEN  CONVERT(INT, ROUND(P.minimum / P.Price, 0)) ELSE 0 END AS Minimum_No
			, CONVERT(INT, COALESCE(WOL.Price, P.Price)) AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contract K ON WOH.contract_no = k.contract_no
		INNER JOIN dbo.Examinetics$Pricing P 
				LEFT OUTER JOIN #TBL_PRODUCTS TBL ON TBL.Product_No = P.Product_No COLLATE Latin1_General_100_CI_AS
			ON P.contract_no = K.Contract_No
				AND P.product_no <> ''
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.No_ = P.product_no
		INNER JOIN
			(
				SELECT	WOH.No_ AS WO_No
						, WOL.[Line No_] AS Line_No
						, CONVERT(INT,  COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
											ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
													CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
														ELSE WOL.[No_ Completed] END END END
									, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
											WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
											WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
											WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
											WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS Best_Line_No
				FROM dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				WHERE WOL.[Billing Option] = 'BILLABLE'
			) L ON L.WO_No = WOL.[Work Order No_]
				AND L.Line_No = WOL.[Line No_]
	WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOL.[No_ Invoiced] > 0
		AND WOL.Amount > 0

	UNION 
	SELECT	@PARM_YR		AS YR
			, 1				AS Yr_Sort
			, CONVERT(VARCHAR(10), @PARM_YR) AS Yr_Label
			, WOH.No_		AS WO_No
			, K.contract_no	AS Contract_No
			, L.Best_Line_No
			, COALESCE(WOL.No_, P.product_no) AS Product_No
			, TBL.Description
			, CONVERT(INT,  P.minimum) AS P_Minimum
			, CASE WHEN P.minimum > 0 THEN  CONVERT(INT, ROUND(P.minimum / P.Price, 0)) ELSE 0 END AS Minimum_No
			, CONVERT(INT, COALESCE(WOL.Price, P.Price)) AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contract K ON WOH.contract_no = k.contract_no
		INNER JOIN dbo.Examinetics$Pricing P 
				LEFT OUTER JOIN #TBL_PRODUCTS TBL ON TBL.Product_No = P.Product_No COLLATE Latin1_General_100_CI_AS
			ON P.contract_no = K.Contract_No
				AND P.product_no <> ''
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.No_ = P.product_no
		INNER JOIN
			(
				SELECT	WOH.No_ AS WO_No
						, WOL.[Line No_] AS Line_No
						, CONVERT(INT,  COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
											ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
													CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
														ELSE WOL.[No_ Completed] END END END
									, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
											WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
											WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
											WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
											WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS Best_Line_No
				FROM dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				WHERE WOL.[Billing Option] = 'BILLABLE'
			) L ON L.WO_No = WOL.[Work Order No_]
				AND L.Line_No = WOL.[Line No_]
	WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND (WOL.[No_ Invoiced] = 0 OR WOL.[No_ Invoiced] IS NULL)
),

--SELECT * FROM THIS_YEAR 
LAST_YEAR
AS
(
	SELECT	@PARM_YR - 1	AS YR
			, 2				AS Yr_Sort
			, CONVERT(VARCHAR(10), @PARM_YR - 1) AS Yr_Label
			, WOH.No_		AS WO_No
			, K.contract_no	AS Contract_No
			, L.Best_Line_No
			, COALESCE(WOL.No_, P.product_no) AS Product_No
			, TBL.Description
			, CONVERT(INT,  P.minimum) AS P_Minimum
			, CASE WHEN P.minimum > 0 THEN  CONVERT(INT, ROUND(P.minimum / P.Price, 0)) ELSE 0 END AS Minimum_No
			, CONVERT(INT, COALESCE(WOL.Price, P.Price)) AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contract K ON WOH.contract_no = k.contract_no
		INNER JOIN dbo.Examinetics$Pricing P 
				LEFT OUTER JOIN #TBL_PRODUCTS TBL ON TBL.Product_No = P.Product_No COLLATE Latin1_General_100_CI_AS
			ON P.contract_no = K.Contract_No
				AND P.product_no <> ''
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.No_ = P.product_no
		INNER JOIN
			(
				SELECT	WOH.No_ AS WO_No
						, WOL.[Line No_] AS Line_No
						, CONVERT(INT,  COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
											ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
													CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
														ELSE WOL.[No_ Completed] END END END
									, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
											WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
											WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
											WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
											WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS Best_Line_No
				FROM dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				WHERE WOL.[Billing Option] = 'BILLABLE'
			) L ON L.WO_No = WOL.[Work Order No_]
				AND L.Line_No = WOL.[Line No_]
	WHERE YEAR(WOH.[Service Start Date]) = @PARM_YR - 1
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOL.[No_ Invoiced] > 0
		AND WOL.Amount > 0
)


INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]				AS Company_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, WOH.service_type			AS Service_Type
			, A.Yr_Sort
			, A.YR
			, A.Yr_Label
			, A.WO_No
			, A.Contract_No
			, A.Best_Line_No
			, A.Product_No
			, A.Description
			, A.P_Minimum
			, A.Minimum_No
			, A.Data_Values
	FROM
	(
		SELECT *
		FROM THIS_YEAR

		UNION ALL
		SELECT *
		FROM LAST_YEAR

	) A
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
				INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
												AND C.[Company No_] NOT IN ('100000', '100001', '100010', '100030')
			ON WOH.No_ = A.WO_No

INSERT INTO #TBL_FINAL
	SELECT	Company_No			
			, Company_Name			
			, Customer_No			
			, Customer_Name			
			, Yr_Sort				
			, YR					
			, Yr_Label				
			, Contract_No			
			, CASE WHEN Minimum_No > 0 THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, Product_No			
			, Description
			, AVG(CASE WHEN Yr_Sort = 2 THEN Best_Line_No ELSE 0 END) AS LY_Best_Line_No
			, AVG(CASE WHEN Yr_Sort = 1 THEN Best_Line_No ELSE 0 END) AS TY_Best_Line_No
			, AVG(Data_Values) AS Data_Values
	FROM #TBL_TEMP
	GROUP BY Company_No			
			, Company_Name			
			, Customer_No			
			, Customer_Name			
			, Yr_Sort				
			, YR					
			, Yr_Label				
			, Contract_No			
			, CASE WHEN Minimum_No > 0 THEN 'Contract Pricing' ELSE 'Pricing' END
			, Product_No			
			, Description	

INSERT INTO #TBL_FINAL
	SELECT	T.Company_No			
			, T.Company_Name			
			, T.Customer_No			
			, T.Customer_Name			
			, 3 AS Yr_Sort
			, T.Yr - 1  AS Yr
			, CONVERT(VARCHAR(2), RIGHT(T.Yr, 2)) + '''v' + CONVERT(VARCHAR(2), RIGHT(T.Yr - 1, 2)) + '''' AS Yr_Label
			, T.Contract_No			
			, 'Daily Pricing Inc' AS WOL_Price_Category
			, T.Product_No			
			, T.Description
			, COALESCE(L.LY_Best_Line_No, 0) AS LY_Best_Line_No
			, COALESCE(T.TY_Best_Line_No, 0) AS TY_Best_Line_No
			, COALESCE(T.Data_Values - COALESCE(L.Data_Values, 0), 0) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.Customer_No = T.Customer_No
								AND L.Product_No = T.Product_No
								AND L.Yr_Sort = 2
	WHERE T.Yr_Sort = 1
	
	UNION ALL
	SELECT	T.Company_No			
			, T.Company_Name			
			, T.Customer_No			
			, T.Customer_Name			
			, 3 AS Yr_Sort
			, T.Yr - 1  AS Yr
			, CONVERT(VARCHAR(2), RIGHT(T.Yr, 2)) + '''v' + CONVERT(VARCHAR(2), RIGHT(T.Yr - 1, 2)) + '''' AS Yr_Label
			, T.Contract_No			
			, 'Total Pricing Inc' AS WOL_Price_Category
			, T.Product_No			
			, T.Description			
			, COALESCE(L.LY_Best_Line_No, 0) AS LY_Best_Line_No
			, COALESCE(T.TY_Best_Line_No, 0) AS TY_Best_Line_No
			, COALESCE(COALESCE(T.Data_Values * T.TY_Best_Line_No, 0) - COALESCE(L.Data_Values * L.LY_Best_Line_No, 0), 0) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.Customer_No = T.Customer_No
								AND L.Product_No = T.Product_No
								AND L.Yr_Sort = 2
	WHERE T.Yr_Sort = 1

SELECT * 
		, CASE	WHEN Product_No LIKE 'DAY- 4%' OR Product_No LIKE 'HDAY- 4%' THEN 1
				WHEN Product_No LIKE 'DAY- 8%' OR Product_No LIKE 'HDAY- 8%' THEN 2
				WHEN Product_No LIKE 'DAY- MMP%' OR Product_No LIKE 'HDAY- MMP%' OR CHARINDEX('XRAY', Product_No) > 0 THEN 3
				WHEN Product_No LIKE 'DAY- NUT%' THEN 4
				WHEN Product_No = 'TECH FEE' THEN 5
				WHEN Product_No IN ('Days', 'Rev') THEN 9
				ELSE 7 END AS WOL_Sort
		, CASE	WHEN WOL_Price_Category IN ('Contract Pricing', 'Pricing')	THEN 1
				WHEN WOL_Price_Category = 'Daily Pricing Inc'	THEN 2
				WHEN WOL_Price_Category = 'Total Pricing Inc'	THEN 3
				ELSE 4 END AS WOL_Price_Category_Sort
		, CASE WHEN Product_No <> 'Contract' THEN '''$''0;(''$''0)' END AS Data_Format

FROM #TBL_FINAL
where Customer_No = '156744'
and Product_No = 'DAY- 4SALUX / UNIT'
order by CASE	WHEN WOL_Price_Category IN ('Contract Pricing', 'Pricing')	THEN 1
				WHEN WOL_Price_Category = 'Daily Pricing Inc'	THEN 2
				WHEN WOL_Price_Category = 'Total Pricing Inc'	THEN 3
				ELSE 4 END 