IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Yr				INT
	, Company_No	VARCHAR(20)						
	, Company_Name	VARCHAR(50)							
	, Customer_No	VARCHAR(20)								
	, Customer_Name	VARCHAR(50)								
	, WO_No			VARCHAR(20)							
	, Service_Type	VARCHAR(20)
	, Department_Code	VARCHAR(20)
	, Division_Code		VARCHAR(20)
	, GL_Account		VARCHAR(20)
	, WOL_Type		VARCHAR(20)
	, WOL_No		VARCHAR(20)
	--, WOL_Modified_Description	VARCHAR(1000)
	, WOL_Description	VARCHAR(1000)
	--, Source_Type	VARCHAR(20)
	, Test_Count	INT
	, Revenue		DEC(10,2)
	, Invoice_No	VARCHAR(20)
	, INV_PostingDate	DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DP'))
DROP TABLE #TBL_DP;

CREATE TABLE #TBL_DP
(
	TEST_CATEGORY	VARCHAR(20)
	, WO_No			VARCHAR(20)
	, Test_Count	INT
)

INSERT INTO #TBL_TEMP
	SELECT	D.AccountingPeriodYear AS Yr
			, C.[Company No_] AS Company_No								
			, C.[Company Name]		AS Company_Name								
			, WOH.[Customer No_]	AS Customer_No									
			, WOH.[Customer Name]	AS Customer_Name									
			, WOH.No_				AS WO_No
			, WOH.service_type		AS Service_Type
			, WOL.department_code	AS Department_Code
			, WOL.division_code		AS Division_Code
			, WOL.gl_account_no		AS GL_Account
			, WOL.Type AS WOL_Type
			, WOL.No_ AS WOL_No
			--, CASE WHEN WOL.Type = 'CHARGE'		AND WOL.No_ IN ('8000', '8010', '8040', 'EQUIPMENT', 'TRAVEL', 'SHIPPING & HANDLING')
			--			OR WOL.Type = 'NOTE'	AND WOL.No_ = 'CHARGE'
			--			OR WOL.Type = 'TEST'	AND WOL.No_ IN ('2348', '2996', '5140', '5141', '5145', '5071', '5077', '8000') THEN 'Other' 
			--		WHEN WOL.Type = 'CHARGE'	AND WOL.No_ IN ('SCANNING', 'MAILING FEE')
			--			OR WOL.Type = 'PANEL'	AND WOL.No_ in ('00007', '00200')
			--			OR WOL.Type = 'TEST'	AND WOL.No_ IN ('4065', '4100', '5030', '5031', '5033', '5034', '5035', '5072') THEN 'Audio'
			--		WHEN WOL.Type = 'PANEL'		AND WOL.No_ = '00203' THEN 'PFT'
			--		WHEN WOL.Type = 'TEST'		AND WOL.No_ IN ('2400', '2410', '2416') THEN 'XRAY'
			--		WHEN WOL.Type = 'PANEL'		AND WOL.No_ IN ('00010', '00014', '00023') 
			--			OR WOL.Type = 'TEST'	AND WOL.No_ IN ('3135', '8040') THEN 'RespCLR (Paper)'
			--		WHEN WOL.Type = 'PANEL'		AND WOL.No_ IN ('00201', '00024') THEN 'RespCLR (OnClear)'
			--		WHEN WOL.Type = 'TEST'		AND WOL.No_ = '5070' THEN 'WRE'
			--		WHEN WOL.Type = 'TEST'		AND WOL.No_ = '5036' THEN 'CHS'
			--		ELSE WOL.NO_ END AS WOL_Modified_Description
			, COALESCE(P.description, T.name, WOL.No_) AS WOL_Description
			--, CASE	WHEN CHARINDEX('XMPORTAL', B.Source_Detail) > 0 THEN 'Portal'
			--		--WHEN B.Historical = 1 THEN 'Historical'
			--		WHEN B.Source_Type = 'ONLINE' AND CHARINDEX('OnClear', B.Source_Detail) > 0 THEN 'OnClear'
			--		WHEN B.Source_Type = '3RD_PARTY' THEN '3rd Party'
			--		WHEN B.Source_Type IN ('CLINIC', 'CLIENT') OR CHARINDEX('QUESTIONNAIRE', B.Source_Detail) > 0 THEN 'Client'
			--		ELSE B.Source_Type END AS Source_Type
			, CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
					CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
							ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
									CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
										ELSE WOL.[No_ Completed] END END END
					, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
							WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
							WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
							WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
							WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS Test_Count
			, CONVERT(DEC(10,2), WOL.Amount) AS Revenue
			, WOL.[Invoice No_]	AS Invoice_No
			, SIL.[Posting Date] AS INV_PostingDate
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_											
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = WOL.No_
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = WOL.No_
			ON WOL.[Work Order No_] = WOH.No_
				--AND WOL.No_ NOT IN ('NOTE', 'OTHER', 'DISCOUNT', 'CANCEL')
				--AND (WOL.[No_ Scheduled] > 0 OR WOL.[No_ Serviced] > 0)
				AND WOL.[Billing Option] = 'BILLABLE'
				AND WOL.Amount <> 0
		--INNER JOIN
		--	(
		--		SELECT	WOH.No_		AS WO_No
		--				, WOL.Type	AS WOL_Type
		--				, WOL.No_	AS WOL_No
		--				, WOL.Description
		--				, WOL.department_code	AS Department_Code
		--				, WOL.division_code		AS Division_Code
		--				, WOL.gl_account_no		AS GL_Account
		--				, WOL.[Invoice No_]	AS Invoice_No
		--				, CONVERT(INT, SUM(COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
		--						CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
		--								ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
		--										CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
		--											ELSE WOL.[No_ Completed] END END END
		--						, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
		--								WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
		--								WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
		--								WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
		--								WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END))) AS Test_Count
		--				, CONVERT(DEC(10,2), SUM(WOL.Amount)) AS Revenue
		--		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		--			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
		--		GROUP BY WOH.No_
		--				, WOL.Type
		--				, WOL.No_
		--				, WOL.Description
		--				, WOL.department_code
		--				, WOL.division_code	
		--				, WOL.gl_account_no
		--				, WOL.[Invoice No_]
		--	) N ON N.WO_No = WOL.[Work Order No_]
		--		AND N.WOL_Type = WOL.Type
		--		AND N.WOL_No = WOL.No_
		--		AND N.Description = WOL.Description
		--		AND N.Department_Code = WOL.department_code
		--		AND N.Division_Code = WOL.division_code
		--		AND N.GL_Account = WOL.gl_account_no
		--		AND N.Invoice_No = WOL.[Invoice No_]
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = WOL.[Invoice No_]
																			AND SIL.Description = WOL.Description
		--LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		--									AND B.MOD_USR_NAME <> 'FACILITY COPY'
		--									AND B.WO_No NOT IN ('511528', '585878', '575935')
	WHERE (D.AccountingPeriodYear IN (2019) OR  (D.AccountingPeriodYear IN (2021) AND D.AccountingPeriodNumber IN (1, 2, 3, 4, 5, 6, 7)))
		AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		AND WOH.service_type IN ('DATASVCS', 'PROSVCS', 'OTHER')
		AND C.[Company No_] <> '100000'
		--and woh.No_ = '581096'

	UNION ALL
	SELECT	D.AccountingPeriodYear AS Yr
			, C.[Company No_] AS Company_No								
			, C.[Company Name]		AS Company_Name								
			, WOH.[Customer No_]	AS Customer_No									
			, WOH.[Customer Name]	AS Customer_Name									
			, WOH.No_				AS WO_No
			, WOH.service_type		AS Service_Type
			, WOL.department_code	AS Department_Code
			, WOL.division_code		AS Division_Code
			, WOL.gl_account_no		AS GL_Account
			, WOL.Type AS WOL_Type
			, WOL.No_ AS WOL_No
			, WOL1.WOL_Description AS WOL_Description
			--, 'UNIT' AS Source_Detail
			, CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
					CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
							ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
									CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
										ELSE WOL.[No_ Completed] END END END
					, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
							WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
							WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
							WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
							WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS Test_Count
			, CONVERT(DEC(10,2), WOL.Amount) AS Revenue
			, WOL.[Invoice No_]	AS Invoice_No
			, SIL.[Posting Date] AS INV_PostingDate
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_											
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND (WOL.Type = 'PANEL' AND WOL.No_ IN ('00012', '00013', '00014', '00022', '00023', '00010', '00021', '00024')
																OR WOL.Type = 'TEST' AND WOL.No_ IN ('3110', '3135', '1940'))
		INNER JOIN
			(
					SELECT	W.[Work Order No_] AS WO_No
							, W.Type AS WOL_Type
							, W.No_ AS WOL_No
							, P.description AS WOL_Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] = 0)
						AND W.Amount <> 0
						AND W.[Billing Option] = 'BILLABLE'
						AND W.TYPE = 'PANEL'
						AND T.dp_table IN ('EXM_Clearance', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, W.Type AS WOL_Type
							, W.No_ AS WOL_No
							, T.name AS WOL_Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] = 0)
						AND W.Amount <> 0
						AND W.[Billing Option] = 'BILLABLE'
						AND W.TYPE = 'TEST'
						AND T.dp_table IN ('EXM_Clearance', 'RESPFIT')
			) WOL1 ON WOL1.WO_No = WOL.[Work Order No_]
				AND WOL1.WOL_Type = WOL.Type
				AND WOL1.WOL_No = WOL.No_
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = WOL.[Invoice No_]
																			AND SIL.Description = WOL.Description
		--INNER JOIN
		--	(
		--		SELECT	WOH.No_		AS WO_No
		--				, WOL.Type	AS WOL_Type
		--				, WOL.No_	AS WOL_No
		--				, WOL.department_code	AS Department_Code
		--				, WOL.division_code		AS Division_Code
		--				, WOL.gl_account_no		AS GL_Account
		--				, WOL.[Invoice No_]	AS Invoice_No
		--				, CONVERT(INT, SUM(COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
		--						CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
		--								ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
		--										CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
		--											ELSE WOL.[No_ Completed] END END END
		--						, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
		--								WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
		--								WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
		--								WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
		--								WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END))) AS Test_Count
		--				, CONVERT(DEC(10,2), SUM(WOL.Amount)) AS Revenue
		--		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		--			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
		--		GROUP BY WOH.No_
		--				, WOL.Type
		--				, WOL.No_
		--				, WOL.department_code
		--				, WOL.division_code	
		--				, WOL.gl_account_no
		--				, WOL.[Invoice No_]	
		--	) N ON N.WO_No = WOL.[Work Order No_]
		--		AND N.WOL_Type = WOL.Type
		--		AND N.WOL_No = WOL.No_
		--		AND N.Department_Code = WOL.department_code
		--		AND N.Division_Code = WOL.division_code
		--		AND N.GL_Account = WOL.gl_account_no
		--		AND N.Invoice_No = WOL.[Invoice No_]
	WHERE (D.AccountingPeriodYear IN (2019) OR  (D.AccountingPeriodYear IN (2021) AND D.AccountingPeriodNumber IN (1, 2, 3, 4, 5, 6, 7)))
		AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		AND WOH.service_type NOT IN ('DATASVCS', 'PROSVCS', 'OTHER')
		AND C.[Company No_] <> '100000'
--	select * from #TBL_TEMP where wo_no = '510554'

INSERT INTO #TBL_DP
	SELECT	TEST_CATEGORY
			, WO_No
			, Test_Count
	FROM
	(

			SELECT	'BLOODSAMPLE' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.BLOODSAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No

			UNION ALL
			SELECT	'CVISIT' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.CVISIT X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
		
			UNION ALL
			SELECT	'ECG' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.ECG X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
		
			UNION ALL
			SELECT	'HEARING' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.HEARING X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No

			UNION ALL
			SELECT	'ILOX' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.ILOX X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
		
			UNION ALL
			SELECT	'IMMUNIZATION' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.IMMUNIZATION X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No

			UNION ALL
			SELECT	'RESPFIT' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.RESPFIT X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
		
			UNION ALL
			SELECT	'SPIROMETRY' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.SPIROMETRY X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
		
			UNION ALL
			SELECT	'URINESAMPLE' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.URINESAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
		
			UNION ALL
			SELECT	'VISION' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.URINESAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
		
			UNION ALL
			SELECT	'XRAY' AS TEST_CATEGORY, B.WO_No, COUNT(*) AS Test_Count
			FROM dbo.XRAY X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
			GROUP BY B.WO_No
	) X
	--SELECT * FROM #TBL_DP

	SELECT	T.Yr				
			, T.Company_No	
			, T.Company_Name	
			, T.Customer_No	
			, T.Customer_Name	
			, T.WO_No			
			, T.Service_Type
			, T.Department_Code
			, T.Division_Code
			, T.GL_Account
			, T.WOL_Type		
			, T.WOL_No		
			, T.WOL_Description
			, SUM(COALESCE(D.Test_Count, T.Test_Count)) AS Test_Count
			, SUM(T.Revenue) AS Revenue
			, T.Invoice_No
			, T.INV_PostingDate
	FROM #TBL_TEMP T
		LEFT OUTER JOIN 
			(
				SELECT	WO_No
						, SUM(Test_Count) AS Test_Count
				FROM #TBL_DP
				GROUP BY WO_No
			) D ON D.WO_No = T.WO_No
	GROUP BY T.Yr				
			, T.Company_No	
			, T.Company_Name	
			, T.Customer_No	
			, T.Customer_Name	
			, T.WO_No			
			, T.Service_Type	
			, T.Department_Code
			, T.Division_Code
			, T.GL_Account
			, T.WOL_Type		
			, T.WOL_No		
			, T.WOL_Description
			, T.Invoice_No
			, T.INV_PostingDate
	ORDER BY Service_Type, WOL_Description, Source
--select WO_No
--		, Revenue
--		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO_No, 1, 0) as rf

--from
--(
--	select	WO_No
--			, sum(Revenue) as Revenue
--	FROM #TBL_TEMP
--	where Yr = 2019
--		and service_type IN ('DATASVCS', 'PROSVCS', 'OTHER')
--	group by WO_No
--) x
--where Revenue <> MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO_No, 1, 0)
