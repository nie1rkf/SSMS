--SELECT	Yr
--		, COUNT(WO_No)			AS LOCATIONS
--		, SUM([CVISIT]			) AS [CVISIT]
--		, SUM([HEARING]			) AS [HEARING]
--		, SUM([ILOX]			) AS [ILOX]
--		, SUM([SPIROMETRY]		) AS [SPIROMETRY]
--		, SUM([EXM_Clearance]	) AS [EXM_Clearance]
--		, SUM([BLOODRESULT]		) AS [BLOODRESULT]
--		, SUM([XRAY]			) AS [XRAY]
--		, SUM([RESPFIT]			) AS [RESPFIT]
--		, SUM([VISION]			) AS [VISION]
--		, SUM([URINERESULT]		) AS [URINERESULT]
--		, SUM([ECG]				) AS [ECG]
--		, SUM([IMMUNIZATION]	) AS [IMMUNIZATION]
--FROM 
--(
	SELECT	Yr
			, ORG9_NAME
			, WO_No
			, CASE WHEN [CVISIT]		> 0 THEN 'X' ELSE ''	END AS [CVISIT]					
			, CASE WHEN [HEARING]		> 0 THEN 'X' ELSE ''	END AS [HEARING]					
			, CASE WHEN [ILOX]			> 0 THEN 'X' ELSE ''	END AS [ILOX]			
			, CASE WHEN [SPIROMETRY]	> 0 THEN 'X' ELSE ''	END AS [SPIROMETRY]				
			, CASE WHEN [EXM_Clearance]	> 0 THEN 'X' ELSE ''	END AS [EXM_Clearance]	
			, CASE WHEN [BLOODRESULT]	> 0 THEN 'X' ELSE ''	END AS [BLOODRESULT]				
			, CASE WHEN [XRAY]			> 0 THEN 'X' ELSE ''	END AS [XRAY]			
			, CASE WHEN [RESPFIT]		> 0 THEN 'X' ELSE ''	END AS [RESPFIT]					
			, CASE WHEN [VISION]		> 0 THEN 'X' ELSE ''	END AS [VISION]					
			, CASE WHEN [URINERESULT]	> 0 THEN 'X' ELSE ''	END AS [URINERESULT]				
			, CASE WHEN [ECG]			> 0 THEN 'X' ELSE ''	END AS [ECG]						
			, CASE WHEN [IMMUNIZATION]	> 0 THEN 'X' ELSE ''	END AS [IMMUNIZATION]	
	--SELECT DISTINCT --Yr
	--		 ORG9_NAME
	--		 , WO_No
	--		, [CVISIT]		
	--		, [HEARING]		
	--		, [ILOX]			
	--		, [SPIROMETRY]	
	--		, [EXM_Clearance]	
	--		, [BLOODRESULT]	
	--		, [XRAY]			
	--		, [RESPFIT]		
	--		, [VISION]		
	--		, [URINERESULT]	
	--		, [ECG]			
	--		, [IMMUNIZATION]	
	FROM 
	(
		SELECT	YEAR(WOH.[Service End Date])AS Yr
				, WOH.[Customer No_]		AS ORG9_ID
				, WOH.[Customer Name]		AS ORG9_NAME
				, WOH.No_					AS WO_No
				, WOL.TEST_CATEGORY			AS WO_Test_Category
				--, WOL.Type
				--, WOL.No_
				--, WOL.Description
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			--INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
			--													AND ((WOL.Type = 'PANEL' AND WOL.No_ = '00490')
			--													or (WOL.Type = 'CHARGE' AND WOL.No_ = 'PHYSICIAN FEE'))

			INNER JOIN
				(
					SELECT	DISTINCT WO_No
							, TEST_CATEGORY
					FROM
					(
						SELECT	W.[Work Order No_] AS WO_No
								, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE W.[No_ Scheduled] > 0
							AND W.TYPE = 'PANEL'
							AND T.dp_table NOT IN ('QUESTIONNAIRE', '')

						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
								, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE W.[No_ Scheduled] > 0
							AND W.TYPE = 'TEST'
							AND T.dp_table NOT IN ('QUESTIONNAIRE', '')
					) A
				) WOL ON WOL.WO_No = WOH.No_
		WHERE WOH.[Service End Date] BETWEEN '1/1/2022' AND '12/31/2022'-- CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED')
			AND WOH.service_type IN ('MMP', 'XRAY')
			--AND WOH.[Customer No_] = '154393'
	) X
	PIVOT(COUNT(ORG9_ID) FOR WO_Test_Category IN ([CVISIT],[HEARING],[ILOX],[SPIROMETRY],[EXM_Clearance],[BLOODRESULT],[XRAY],[RESPFIT],[VISION],[URINERESULT],[ECG],[IMMUNIZATION])) PVT
--where [ILOX] + [XRAY] > 0	
----and [HEARING] > 0
--and [HEARING] + [CVISIT] +  [SPIROMETRY]	+ [EXM_Clearance] + [BLOODRESULT] + [RESPFIT] + [VISION] + [URINERESULT] + [ECG] + [IMMUNIZATION] = 0
--where [EXM_Clearance] > 0
order by ORG9_NAME
--) T
--GROUP BY Yr

