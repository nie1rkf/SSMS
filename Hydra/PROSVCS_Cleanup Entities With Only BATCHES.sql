IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	OnClear_WO	VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT PRO.OnClear_WO
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_STATUS S ON S.WO_No = WOH.No_
		INNER JOIN 
			(	
				SELECT	WO_No AS OnClear_WO, *
				FROM
				(
					SELECT DISTINCT B.WO_No
							, SUM(CASE WHEN E.EntityTypeID = 1 THEN 1 ELSE 0 END) AS BATCH_CT
							, SUM(CASE WHEN E.EntityTypeID <> 1 THEN 1 ELSE 0 END) AS TEST_CATEGORY_CT
					FROM DataPipe_PROD.dbo.EXMFLW_Entities E
						INNER JOIN DataPipe_PROD.dbo.BATCH B 
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
																							AND WOH.service_type = 'PROSVCS'
							ON B.BATCH_ID = E.Batch_ID
								AND B.Source_Type = 'ONLINE'
								AND B.Source_Detail LIKE 'OnClear%'
					WHERE E.CurrentBaseStateID NOT IN (33, 34)
					GROUP BY B.WO_No
				) P
				--WHERE COALESCE(BATCH_CT, 0) > 0
				--	AND COALESCE(TEST_CATEGORY_CT, 0) = 0
			) PRO ON PRO.OnClear_WO = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN DATEADD(YEAR, -1, GETDATE()) AND CONVERT(DATETIME, EOMONTH(GETDATE()))
		AND WOH.service_type = 'PROSVCS'
		--AND (S.WO_Status = 'CLOSED'
		--	OR WOH.Reported <> 0)
		--AND S.WO_No IN ('568052')

--INSERT INTO #TBL_TEMP
--VALUES
-- ('659991')


--SELECT * FROM #TBL_TEMP

INSERT INTO DataPipe_PROD.dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, CreatedDateTime, CreatedName, Notes_Comments ) 
	SELECT	E.ID						AS EntityID
			, NEW.FSID					AS CurrentFlowStateID
			, E.CurrentFlowStateID		AS PreviousFlowStateID
			, GETDATE()					AS CreatedDateTime
			, 'OnLineMaintenance'		AS CreatedName
			--, 'Closed Online Clearance cleanup: COMPLETED'  AS Comment
			, 'Closed DATASVCS cleanup: COMPLETED'  AS Comment
	FROM DataPipe_PROD.dbo.EXMFLW_Entities E 
		INNER JOIN DataPipe_PROD.dbo.BATCH B 
				INNER JOIN #TBL_TEMP T ON T.OnClear_WO = B.WO_No
			ON B.BATCH_ID = E.Batch_ID
		INNER JOIN
			(
				SELECT	BF.ID AS BFID
						, FS.ID AS FSID
				FROM DataPipe_PROD.dbo.EXMFLW_BaseFlows BF
					INNER JOIN DataPipe_PROD.dbo.EXMFLW_FlowStates FS ON FS.BaseWorkflowID = BF.ID
					INNER JOIN  DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID 
				WHERE BS.ID IN (33)
					AND BF.Deleted = 0
			) NEW ON NEW.BFID = E.BaseWorkflowID 
	WHERE NEW.FSID <> E.CurrentFlowStateID
