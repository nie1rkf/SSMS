DECLARE @PARM_ContractType AS VARCHAR(25)
DECLARE @PARM_ContractStatus AS VARCHAR(25)
SET @PARM_ContractType = 'ALL'
--SET @PARM_ContractStatus = ''

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#temp1'))
DROP TABLE #temp1;

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#temp2'))
DROP TABLE #temp2;

SELECT	CC.contract_no
		, CC.customer_no
		, C.type
		, C.name
		, CON.contract_type
		, CON.start_date
		, CON.end_date
		, CON.contract_status as status
		, MAX(P.price) as full_price
		, MAX(P2.price) as half_price
		, CON.half_day
		, MAX(PMMPFULL.price) as mmpfull_price
		, MAX(PMMPHALF.price) as mmphalf_price
		, MAX(P3.price) as tech_price
		, CON.cancellation_clause
		, MAX(P81.price) as EightOnePrice
		, MAX(P82.price) as EightTwoPrice
		, MIN(WOH2010.[Service Start Date])as nextdate
		, CON.price_increase
		, CON.renewal
--		, SUM(HDAY.[No_ Scheduled]) as hdaycount
--		, SUM(FDAY.[No_ Scheduled]) as fdaycount
--		, max(p.product_no) as fullday
--		, max(p2.product_no) as halfday
--		, max(pmmpfull.product_no) as mmpfullday
--		, max(pmmphalf.product_no) as mmphalfday
--		, max(p3.product_no) as tech
--		, max(CONVERT(varchar,woh."Service Start Date",101)) as last_wo_date
INTO #temp1
FROM dbo.[Examinetics$Contract Customers] CC
	INNER JOIN dbo.[Examinetics$Contact] C ON C.no_ = CC.customer_no
	INNER JOIN dbo.[Examinetics$Contract] CON ON CON.contract_no = CC.contract_no 
	LEFT JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Customer No_] = CC.customer_no
	LEFT JOIN dbo.[Examinetics$pricing] P ON P.contract_no = CON.contract_no 
													AND P.product_no = 'DAY- 4M / 1 OHS'
	LEFT JOIN dbo.[Examinetics$pricing] P2 ON P2.contract_no = CON.contract_no 
													AND P2.product_no = 'HDAY- 4M / 1 OHS'
	LEFT JOIN dbo.[Examinetics$pricing] P3 ON P3.contract_no = CON.contract_no 
													AND P3.product_no = 'TECH FEE'
	LEFT JOIN dbo.[Examinetics$pricing] P81 ON P81.contract_no = CON.contract_no 
													AND P81.product_no = 'DAY- 8M / 1 OHS'
	LEFT JOIN dbo.[Examinetics$pricing] P82 ON P82.contract_no = CON.contract_no 
													AND P82.product_no = 'DAY- 8M / 2 OHS'
	LEFT JOIN dbo.[Examinetics$pricing] PMMPFULL ON PMMPFULL.contract_no = CON.contract_no 
														AND PMMPFULL.product_no = 'DAY- MMP / 5 OHS'
	LEFT JOIN dbo.[Examinetics$pricing] PMMPHALF ON PMMPHALF.contract_no = CON.contract_no 
														AND PMMPHALF.product_no = 'HDAY- MMP / 5 OHS'
--	LEFT JOIN dbo.[Examinetics$Work Order Header] woh ON woc.[Work Order no_] = woh.no_ 
--																AND (woh.[Service Start Date] < GETDATE()) 
--																AND (woh.serviced = 1)
	LEFT JOIN dbo.[Examinetics$Work Order Header] WOH2010 ON WOH2010.no_ = WOC.[Work Order no_]
																	AND WOH2010.[Service Start Date] >= DATEADD(DAY, 0, DATEDIFF(DAY, 0, GETDATE()))
	LEFT JOIN dbo.[Examinetics$Work Order Header] Rev09woh ON woc.[Work Order no_] = Rev09woh.no_ 
																	AND (YEAR(Rev09woh.[Service Start Date]) = YEAR(DATEADD(DAY, 0, DATEDIFF(DAY, 0, GETDATE()))) - 1)
																	AND (Rev09woh.status <> 'CANCELLED' OR Rev09woh.status <> 'LOST') 
	LEFT JOIN dbo.[Examinetics$Work Order Line] HDAY ON HDAY.[Work Order No_] = Rev09woh.no_
																AND HDAY.No_ LIKE 'HDAY%'
	LEFT JOIN dbo.[Examinetics$Work Order Line] FDAY ON FDAY.[Work Order No_] = Rev09woh.no_
																AND FDAY.No_ like 'DAY%'
WHERE (CON.contract_type = @PARM_ContractType OR @PARM_ContractType = 'ALL')
	AND (CON.contract_status = @PARM_ContractStatus OR @PARM_ContractStatus IS NULL)
GROUP BY CC.contract_no
		, CC.customer_no
		, C.name
		, C.Type
		, CON.contract_type
		, CON.start_date
		, CON.end_date
		, CON.contract_status
		, CON.cancellation_clause
		, CON.half_day
		, CON.price_increase
		, CON.renewal
 
SELECT	CC.contract_no
		, CC.customer_no
		, SUM(Rev09wol.amount)as Rev09
INTO #temp2
FROM dbo.[Examinetics$Contract Customers] CC
	LEFT JOIN dbo.[Examinetics$Contract] CON ON CON.contract_no = CC.contract_no 
	LEFT JOIN dbo.[Examinetics$Contact] C ON C.no_ = CC.customer_no
	LEFT JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Customer No_] = CC.customer_no
	LEFT JOIN dbo.[Examinetics$Work Order Header] Rev09woh ON Rev09woh.no_ = WOC.[Work Order no_]
								AND (YEAR(Rev09woh.[Service Start Date]) = 2009)
								AND (Rev09woh.status <> 'CANCELLED' OR Rev09woh.status <> 'LOST') 
	LEFT JOIN dbo.[Examinetics$Work Order Line] Rev09wol ON Rev09wol.[Work Order No_] = Rev09woh.no_
								AND Rev09wol.[billing option] = 'BILLABLE'
WHERE (CON.contract_type = @PARM_ContractType OR @PARM_ContractType = 'ALL')
	AND (CON.contract_status = @PARM_ContractStatus OR @PARM_ContractStatus IS NULL)
GROUP BY CC.contract_no
		, CC.customer_no

SELECT	T1.* 
		, T2. Rev09 
FROM #temp1 T1
	INNER JOIN #temp2 T2 ON T2.contract_no = T1.contract_no 
				and T2.customer_no = T1.customer_no


