use exm_navision
 
DECLARE @Today date = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

SELECT	WOH.No_ AS WO_No
		, WOH.Status
		, WOH.[Account Administrator]
		, WOH.[Customer No_]
		, WOH.[Customer Name]
		, CON.[Company No_]
		, CON.[Company Name]
		, WOH.[New Customer]
		, WOH.Source
		, WOH.opportunity_key
		, WOH.service_type
		, WOH.contract_no
		, REV.Total_Revenue
		, REV.Invoiced_Revenue
		, YEAR(WOH.[Service Start Date]) AS [Year]
		, CONVERT(DATE, K.start_date) AS [k start date]
		, CONVERT(DATE, K.end_date) AS [k end date]
		, K.contract_type
		, K.salesperson
		, CASE	WHEN CON.[Company No_] IN ('112660', '100692', '111248', '110752', '102050', '104440', '111016', '104320', '312717', '100888', '102214', '102232', '111426', '100952'
											, '100313', '100656','110803', '312646', '103984', '163894', '104465', '163095', '104038', '100392', '102457', '164705', '110544', '110390'
											, '102293', '111910', '100500', '112984') 
				THEN 'Laura McCauley' 
				WHEN CON.[Company No_] IN ('110697', '112304', '113217', '103145', '110797', '103192', '100912', '102120', '110016', '102140', '312650', '111378', '112151', '102186'
											, '110582', '110543', '164109', '111244', '111159', '161071', '100948', '102347', '110731', '102365', '103202', '164840', '110758', '113056'
											, '112936', '102344', '102489') 
				THEN 'Jennifer Penland'
				WHEN CON.[Company No_] in ('111890', '113020', '163988', '102113', '100845', '113005', '110525', '100968', '112122', '110865', '110546', '102433', '312647', '110338', '100417', '100696')
				THEN 'Jill Winkler'
				WHEN CON.[Company No_] in ('110705', '103219', '100905', '102096', '110169', '312653', '100907', '161735', '165404', '312656', '111875')
				THEN 'Kayla Ceglenski'
				WHEN CON.[Company No_] in ('312785', '312655', '312877', '102354', '312740', '112111', '110630', '111722')
				THEN 'April Parker'
				END AS 'Account Manager'
		--, CRA.[Co Reg Agency]
		, STUFF((SELECT DISTINCT '/' + REG.regulatory_agency
				FROM dbo.Examinetics$Contact REG
				WHERE REG.[Company No_] = CON.[Company No_]
					AND REG.type = 2
					AND REG.inactive = 0
					AND REG.regulatory_agency <> ''
				FOR XML PATH('')),1,1,'') AS [Co Reg Agency]

		--, CTR.[Company Contracts]
		, STUFF((SELECT DISTINCT '/' + CT2.[Contract_No]
				FROM dbo.[Examinetics$Contract] CT2
					INNER JOIN [Examinetics$Contact] C2  ON C2.[No_] = CT2.[Customer_No]
				where C2.[Company No_] = CON.[Company No_]
					and CT2.[Contract_No] <> ''
					and CT2.contract_status = 'active'
					and CT2.[start_date] < DATEADD(DAY, 1, @Today)
					and CT2.[End_Date] >= @Today
					FOR XML PATH('')),1,1,'') AS [Company Contracts]
		, COALESCE(EEs.HTP, 0) AS HTP
		, COALESCE(VL.Vol, 0) AS Vol
		, CASE	WHEN WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY') THEN 'On-Site Compliance'
				WHEN WOH.service_type in ('ON DEMAND', 'DATASVCS', 'PROSVCS', 'MEDREVIEEW') THEN 'On-Demand Compliance'
				WHEN WOH.service_type in ('SAFTEY') THEN 'Safety Consulting'
				ELSE 'OTHER'
				END AS 'Compliance Type'
		, CASE	WHEN WOH.service_type in ('AUDIO', 'AUDIO NT', 'SSO') THEN 'OSC'
				WHEN WOH.service_type in ('MMP', 'XRAY') THEN 'OSMS'
				WHEN WOH.service_type in ('ON DEMAND') AND QD.QOD IS NULL THEN 'Hearing On Demand'
				WHEN WOH.service_type in ('ON DEMAND') AND QD.QOD IS NOT NULL THEN 'QNFT On Demand'
				WHEN WOH.service_type in ('DATASVCS') THEN 'Data Mgmt'
				WHEN WOH.service_type in ('PROSVCS') AND WRE.WRE IS NOT NULL THEN 'WREs'
				WHEN WOH.service_type in ('MEDREVIEEW') OR (WOH.service_type = 'PROSVCS' AND OC.OnClr IS NOT NULL) THEN 'Clearances'
				-- add near site compliance
				-- add injury mgmt
				WHEN WOH.service_type in ('SAFTEY') THEN 'Safety Consulting'
				ELSE 'OTHER'
				END AS 'Compliance Sub-Type'

FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Revenue REV ON REV.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
										AND CON.Inactive = 0
	--INNER JOIN dbo.Examinetics$Contact CON2 ON CON2.No_ = CON.[Company No_]
	--										AND CON2.Inactive = 0
	LEFT OUTER JOIN dbo.Examinetics$Contract K ON K.contract_no = WOH.contract_no
	--LEFT OUTER JOIN
	--	(
	--		SELECT	CON3.[Company No_]
	--				,STUFF((SELECT DISTINCT '/' + con4.regulatory_agency
	--					from Examinetics$Contact con4
	--					where 1=1
	--					and con4.[Company No_] = con3.[Company No_]
	--					and con4.type = 2
	--					and con4.inactive = 0
	--					and con4.regulatory_agency <> ''
	--					for xml path(''), type
	--				).value('.', 'nvarchar(max)'), 1, 2, '') as [Co Reg Agency]
	--		from Examinetics$Contact con3
	--		where 1=1
	--		and con3.Type = 2
	--		and con3.Inactive = 0
	--		and con3.regulatory_agency <> ''
	--		group by con3.[Company No_]
	--	) cra on cra.[Company No_] = CON.[Company No_]
		--left join (
		--	select c.[Company No_],
		--		stuff((
		--			select distinct ' / ' + ct2.[Contract_No]
		--			from [Examinetics$Contract] ct2
		--			inner join [Examinetics$Contact] c2
		--				on ct2.[Customer_No] = c2.[No_]
		--			where c2.[Company No_] = c.[Company No_]
		--			and ct2.[Contract_No] <> ''
		--			and ct2.contract_status = 'active'
		--			and ct2.[start_date] < DATEADD(day, 1, @Today)
		--			and ct2.[End_Date] >= @Today
		--			for xml path(''), type
		--		).value('.', 'nvarchar(max)'), 1, 3, '') as [Company Contracts]
		--	from [Examinetics$Contract] ct
		--	inner join [Examinetics$Contact] c
		--		on ct.[Customer_No] = c.[No_]
		--	where ct.[Contract_No] <> ''
		--	and ct.[start_date] < DATEADD(day, 1, CAST(GETDATE() AS date))
		--	and ct.[End_Date] >= CAST(GETDATE() AS date)
		--	and ct.contract_status = 'active'
		--	group by c.[Company No_]
		--) ctr on ctr.[Company No_] = CON.[Company No_]
	LEFT OUTER JOIN
		(
			SELECT	B.WO_No
					, COUNT(*) AS HTP
			FROM DataPipe_PROD.dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			GROUP BY B.WO_No
		) EEs on EEs.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS 
	LEFT OUTER JOIN
		(
			SELECT DISTINCT [Work Order No_] AS OnClr
			FROM dbo.[Examinetics$Work Order Line]
			WHERE No_ IN ('00024', '00023')
		) OC on OC.OnClr = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT DISTINCT [Work Order No_] AS WRE
			FROM dbo.[Examinetics$Work Order Line]
			WHERE No_ IN ('5068', '5069', '5070')
		) WRE on WRE.WRE = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT DISTINCT [Work Order No_] AS QOD
			FROM [Examinetics$Work Order Line]
			where No_ in ('QNFT 2WK ON DEMAND', 'QNFT 4WK ON DEMAND', 'QNFT TRIAL ON DEMAND', 'QNFT VR On Demand')
		) QD on QD.QOD = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT	WOH2.No_ AS WO_No
					, CONVERT(INT, 
						SUM(CASE WHEN WOH2.service_type IN ('AUDIO', 'AUDIO NT', 'SSO') AND (WOL2.No_ like 'DAY-%' OR WOL2.No_ like 'TECH%' OR WOL2.No_ like 'HDAY-%')	THEN WOL2.[No_ Completed]
								WHEN WOH2.service_type = 'MMP' AND (WOL2.No_ like 'DAY-%' OR WOL2.No_ like 'tech%' OR WOL2.No_ like 'hday-%')							THEN WOL2.[No_ Completed]
								WHEN WOH2.service_type = 'XRAY' AND WOL2.No_ in ('XRAY MOBILE', 'XRAY MOBILE-HALF DAY')													THEN WOL2.[No_ Completed]
								WHEN WOH2.service_type = 'ON DEMAND' AND WOL2.No_ IN ('3RD PARTY LOC KIT', '3RD PARTY SALUX TEST'
																					, 'QNFT 2WK ON DEMAND', 'QNFT 4WK ON DEMAND', 'QNFT TRIAL ON DEMAND'
																					, 'SALUX RENTAL TIER 1', 'SALUX RENTAL TIER 2', 'SALUX RENTAL TIER 3', 'SALUX RENTAL TIER 4'
																					, 'SALUX RENTAL TIER 5', 'SALUX RENTAL TIER 6', 'SALUX RENTAL TIER 7', 'SALUX RENTAL TIER 8') THEN WOL2.[No_ Completed]
								WHEN WOH2.service_type IN ('PROSVCS') and WOL2.No_ IN ('00023', '00024''5068', '5069', '5070')											THEN WOL2.[No_ Completed]
								WHEN WOH2.service_type IN ('DATASVCS') and WOL2.No_ IN ('00200', '00201', '00203', '5030', '5031', '5033')								THEN WOL2.[No_ Completed]
								WHEN WOH2.service_type IN ('SAFTEY') and WOL2.No_ IN ('3RD PARTY NOISE', '5145', '5146')												THEN WOL2.[No_ Completed]
								WHEN WOH2.service_type IN ('OTHER')																										THEN WOL2.[No_ Completed]
								END)) AS VOL
			FROM dbo.[Examinetics$Work Order Header] WOH2
				LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL2 ON WOL2.[Work Order No_] = WOH2.No_
			GROUP BY WOH2.No_
		) VL on VL.WO_No = WOH.No_
WHERE WOH.[Service Start Date] BETWEEN '2022-01-01' AND '2027-01-01'
	AND WOH.lost <> 1
	AND WOH.Cancelled <> 1
	AND CON.[Company No_] NOT IN ('100000', '100001', '100030', '100010')
