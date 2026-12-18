
			SELECT B.WO_No
					, B.BATCH_ID
					, B.Date_Received_DCP
					, SUM(CASE WHEN CHARINDEX('EXAM', ID.CreatedByHostName) > 0 THEN 1 ELSE 0 END) AS Imported
					, SUM(CASE WHEN CHARINDEX('EXAM', ID.CreatedByHostName) = 0 AND CHARINDEX('DCP01312', ID.CreatedByHostName) = 0 THEN 1 ELSE 0 END) AS Keyed
					, UA.DisplayName AS DCP_Processor
					, BS.Name AS StateName
					, bs.State_Comparison_Weight
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B 
						INNER JOIN dbo.EXMFLW_Entities E
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
							INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
						ON E.Batch_ID = B.BATCH_ID
							AND E.Table_Ref = 'HEARING'
					ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = H.EMPLOYEE_ID
													AND ID.Record_Date = H.TEST_DATE	
													AND ID.Record_Time = H.TEST_TIME
			where b.WO_No in (select distinct WO_No collate Latin1_General_100_CI_AS
								from [dbo].[uf_EXM_eCapture_Flash_Report]()
								where ImportType = 'eCapture')
								--and b.WO_No = '569601'
			GROUP BY B.WO_No		
					, B.BATCH_ID
					, B.Date_Received_DCP
					, UA.DisplayName
					, BS.Name
					, bs.State_Comparison_Weight
			order by State_Comparison_Weight, WO_No



/*
SELECT distinct WO_No
FROM #TBL_TEMP T
where WO_No in (
 '520643'
, '526708'
, '526709'
, '532114'
, '534464'
, '539189'
, '542246'
, '545621'
, '547371'
, '549154'
, '556220'
, '556598'
, '557005'
, '558322'
, '558323'
, '559338'
, '559365'
, '559379'
, '559380'
, '559381'
, '560161'
, '561983'
, '563261'
, '564841'
, '565366'
, '571023'
, '571025'
, '571029'
, '571030'
, '579497'
, '581498'
, '581499')
*/

--SELECT *
--FROM dbo.BATCH B
--WHERE WO_No = '518046'

--SELECT	DISTINCT I.WorkOrder
--		, CASE WHEN F.WorkOrder IS NOT NULL THEN 0 ELSE H1.Imported END AS Imported
--		, CASE WHEN CHARINDEX('[LJ]', I.Tech) > 0 THEN H1.Imported + H1.DMS_Import ELSE H1.DMS_Import END AS DMS_Import
--		, H1.Keyed
--FROM dbo.EXM_FDI_Import I
--	INNER JOIN #TBL_TEMP T ON T.WO_No = I.WorkOrder
--	LEFT OUTER JOIN
--		(
--			SELECT DISTINCT WorkOrder
--			FROM dbo.EXM_FDI_Import
--			WHERE ImportType = 'eCapture'
--				AND CHARINDEX('[LJ]', Tech) > 0
--		) F ON F.WorkOrder = I.WorkOrder

--	LEFT OUTER JOIN
--		(
--			SELECT B.WO_No
--					, SUM(CASE WHEN CHARINDEX('EXAM', ID.CreatedByHostName) > 0 THEN 1 ELSE 0 END) AS Imported
--					, SUM(CASE WHEN CHARINDEX('DCP01312', ID.CreatedByHostName) > 0 THEN 1 ELSE 0 END) AS DMS_Import
--					, SUM(CASE WHEN CHARINDEX('EXAM', ID.CreatedByHostName) = 0 AND CHARINDEX('DCP01312', ID.CreatedByHostName) = 0 THEN 1 ELSE 0 END) AS Keyed

--			FROM dbo.HEARING H
--				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
--				INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = H.EMPLOYEE_ID
--													AND ID.Record_Date = H.TEST_DATE	
--													AND ID.Record_Time = H.TEST_TIME
--			GROUP BY B.WO_No		
--		) H1 ON H1.WO_No = I.WorkOrder
--WHERE ImportType = 'eCapture'
--	AND Org2_ID <> '100001'
--	AND H1.Keyed > 0
	--AND I.WorkOrder = '518046'

--SELECT H.EMPLOYEE_ID
--		, H.TEST_DATE
--		, H.TEST_TIME
--		, ID.Record_Date
--		, ID.Record_Time
--		, ID.*
--SELECT	B.WO_No
--		, H.BATCH_ID
--		, ID.*
--FROM dbo.HEARING H
--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
--	INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = H.EMPLOYEE_ID
--										AND ID.Record_Date = H.TEST_DATE	
----										AND ID.Record_Time = H.TEST_TIME
----WHERE B.WO_No = '518046'
------GROUP BY H.BATCH_ID
--select *
--FROM dbo.EXM_FDI_Import I
--where ImportType = 'eCapture'
--and workorder in (
-- '576213'
--, '569781'
--, '563659'
--, '547203'
--, '547203'
--, '512599'
--, '578076'
--, '512619'
--, '549277'
--, '566866'
--, '564701'
--, '558923'
--, '512164'
--, '555479'
--, '562097'
--, '569819'
--, '561111'
--, '565366'
--, '576980'
--, '518046'
--, '518046'
--, '559380'
--, '580794'
--, '558144'
--, '520643'
--, '558841')
