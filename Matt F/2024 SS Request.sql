IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O										
			WHERE O.xtype IN ('U')  									
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))								
DROP TABLE #TBL_TEMP;												
												
CREATE TABLE #TBL_TEMP												
(												
	WO_NO			VARCHAR(20)								
	, TEST_CATEGORY	VARCHAR(20)	
	, [2PCT]		VARCHAR(2)	
)												

INSERT INTO #TBL_TEMP												
	SELECT  WOH.No_	AS WO_No					
			, T.TEST_CATEGORY
			, (SELECT DISTINCT 'X' FROM dbo.[Examinetics$Work Order Comment] WHERE [Document No_] = WOH.No_ AND inactive = 0 AND code = 'SSER'
					AND (CHARINDEX('2 PCT', Comment) > 0
						OR CHARINDEX('2  PCT', Comment) > 0	
						OR CHARINDEX('2-PCT', Comment) > 0
						OR CHARINDEX('2 - PCT', Comment) > 0
						OR CHARINDEX('2PCT', Comment) > 0
						OR CHARINDEX('TWO PCT', Comment) > 0
						OR CHARINDEX('PCT 2', Comment) > 0
						OR CHARINDEX('2 QNFT-PCT', Comment) > 0
						OR CHARINDEX('2 PORTACOUNTS', Comment) > 0)) AS [2PCT]
	FROM dbo.[Examinetics$Work Order Header] WOH											
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]										
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_										
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_										
												AND WOL.Type IN ('PANEL', 'TEST')
			LEFT OUTER JOIN									
				(								
					SELECT	DISTINCT A.WO_No						
							, A.TEST_CATEGORY					
					FROM							
					(							
						SELECT	W.[Work Order No_] AS WO_No					
								, CASE	WHEN T.dp_table = 'RESPFIT' AND T.test_no = '1940' THEN 'QNFT' 
										WHEN T.dp_table = 'RESPFIT' AND T.test_no <> '1940' THEN 'QLFT' 
										ELSE T.dp_table END AS TEST_CATEGORY				
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W						
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_					
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no					
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no					
						WHERE --W.[No_ Scheduled] > 0 						
							W.TYPE = 'PANEL'					
							AND T.dp_table NOT IN ('QUESTIONNAIRE', '')					
												
						UNION ALL						
						SELECT	W.[Work Order No_] AS WO_No					
								, CASE WHEN T.dp_table = 'RESPFIT' AND T.test_no = '1940' THEN 'QNFT' ELSE T.dp_table END AS TEST_CATEGORY				
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W						
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_					
						WHERE --W.[No_ Scheduled] > 0 						
							W.TYPE = 'TEST'					
							AND T.dp_table NOT IN ('QUESTIONNAIRE', '')					
					) A							
				) T ON T.WO_No = WOH.No_								
	WHERE WOH.[Service Start Date] BETWEEN '1/1/2024' AND '12/31/2024'											
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')										
		AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED')										

												
SELECT SUM(HEARING_Only) AS HEARING_Only												
		, SUM(SS_With_HEARING) AS SS_With_HEARING										
		, SUM(SS_With_No_HEARING) AS SS_With_No_HEARING										
FROM												
(												
	SELECT	WO_NO										
			, CASE WHEN CHARINDEX('|', TEST_CATEGORY) = 0 AND TEST_CATEGORY = 'HEARING' THEN 1 ELSE 0 END HEARING_Only									
			, CASE WHEN CHARINDEX('|', TEST_CATEGORY) > 0 AND CHARINDEX('HEARING', TEST_CATEGORY) > 0 THEN 1 ELSE 0 END SS_With_HEARING									
			, CASE WHEN CHARINDEX('HEARING', TEST_CATEGORY) = 0 THEN 1 ELSE 0 END SS_With_No_HEARING									
			--, CASE WHEN CHARINDEX('|', TEST_CATEGORY) > 0 THEN 1 ELSE 0 END RF									
			--, CASE WHEN CHARINDEX('HEARING', TEST_CATEGORY) > 0 THEN 1 ELSE 0 END TF
			, [2PCT]
												
	FROM											
	(											
		SELECT DISTINCT WO_NO										
				, STUFF((	SELECT DISTINCT '|' + TEST_CATEGORY							
							FROM #TBL_TEMP 					
							WHERE WO_NO = T.WO_NO 					
							FOR XML PATH('')),1,1,'') AS TEST_CATEGORY	
				, [2PCT]
		FROM #TBL_TEMP T										
	) X											
) R												


SELECT	SUM(QNFT) AS QNFT
		, COUNT([2PCT]) AS [2PCT]
FROM
(
	SELECT	WO_NO										
			, CASE WHEN CHARINDEX('QNFT', TEST_CATEGORY) > 0 THEN 1 ELSE 0 END QNFT									
			, [2PCT]
	FROM											
	(											
		SELECT DISTINCT WO_NO										
				, STUFF((	SELECT DISTINCT '|' + TEST_CATEGORY							
							FROM #TBL_TEMP 					
							WHERE WO_NO = T.WO_NO 					
							FOR XML PATH('')),1,1,'') AS TEST_CATEGORY	
				, [2PCT]
		FROM #TBL_TEMP T										
	) X
	WHERE CASE WHEN CHARINDEX('QNFT', TEST_CATEGORY) > 0 THEN 1 ELSE 0 END = 1
) R