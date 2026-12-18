select	E.ID AS EntityID
		, E.EntityTypeID
		, ET.Table_Ref
		, COALESCE(B.WO_No, 'B' + E.Batch_ID) AS EVENT_ID
		, E.Batch_ID
		, EP.Name AS Priority
		--, EOH.OwnerUserAccountID
		--, UA.DisplayName
		, ESH.CreatedDateTime AS ESH_CreatedDateTime
		--, EOH.StartDate
		--, EOH.EndDate
		, CASE	WHEN E.Table_Ref = 'BATCH' THEN 
					COALESCE(B.Blood_Sample_Tests_Expected, 0) + COALESCE(B.Clinic_Visit_Tests_Expected, 0) 
					+ COALESCE(B.ECG_Tests_Expected, 0) + COALESCE(B.Hearing_Tests_Expected, 0) + COALESCE(B.ILOX_Tests_Expected, 0)
					+ COALESCE(B.Questionnaire_Tests_Expected, 0) + COALESCE(B.RespFit_Tests_Expected, 0) + COALESCE(B.Spirometry_Tests_Expected, 0)
					+ COALESCE(B.Urine_Sample_Tests_Expected, 0) + COALESCE(B.Vision_Tests_Expected, 0) + COALESCE(B.XRay_Tests_Expected, 0)
					+ COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0)
				WHEN E.Table_Ref = 'BLOODSAMPLE'	THEN COALESCE(B.Blood_Sample_Tests_Expected, 0)
				WHEN E.Table_Ref = 'CVISIT'			THEN COALESCE(B.Clinic_Visit_Tests_Expected, 0)
				WHEN E.Table_Ref = 'ECG'			THEN COALESCE(B.ECG_Tests_Expected, 0)
				WHEN E.Table_Ref = 'HEARING'		THEN COALESCE(B.Hearing_Tests_Expected, 0)
				WHEN E.Table_Ref = 'ILOX'			THEN COALESCE(B.ILOX_Tests_Expected, 0)
				WHEN E.Table_Ref = 'QUESTIONNAIRE'	THEN COALESCE(B.Questionnaire_Tests_Expected, 0)
				WHEN E.Table_Ref = 'RESPFIT'		THEN COALESCE(B.RespFit_Tests_Expected, 0)
				WHEN E.Table_Ref = 'SPIROMETRY'		THEN COALESCE(B.Spirometry_Tests_Expected, 0)
				WHEN E.Table_Ref = 'URINESAMPLE'	THEN COALESCE(B.Urine_Sample_Tests_Expected, 0)
				WHEN E.Table_Ref = 'VISION'			THEN COALESCE(B.Vision_Tests_Expected, 0)
				WHEN E.Table_Ref = 'XRAY'			THEN COALESCE(B.XRay_Tests_Expected, 0)
				WHEN E.Table_Ref = 'EXM_CLEARANCE'	THEN (COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0))
				ELSE 0 END AS TestCount

		, CASE	WHEN E.Table_Ref = 'BLOODSAMPLE'	THEN COALESCE(B.Blood_Sample_Tests_Imported, 0)
				WHEN E.Table_Ref = 'CVISIT'			THEN COALESCE(B.Clinic_Visit_Tests_Imported, 0)
				WHEN E.Table_Ref = 'ECG'			THEN COALESCE(B.ECG_Tests_Imported, 0)
				WHEN E.Table_Ref = 'HEARING'		THEN COALESCE(B.Hearing_Tests_Imported, 0)
				WHEN E.Table_Ref = 'ILOX'			THEN COALESCE(B.ILOX_Tests_Imported, 0)
				WHEN E.Table_Ref = 'QUESTIONNAIRE'	THEN COALESCE(B.Questionnaire_Tests_Imported, 0)
				WHEN E.Table_Ref = 'RESPFIT'		THEN COALESCE(B.RespFit_Tests_Imported, 0)
				WHEN E.Table_Ref = 'SPIROMETRY'		THEN COALESCE(B.Spirometry_Tests_Imported, 0)
				WHEN E.Table_Ref = 'URINESAMPLE'	THEN COALESCE(B.Urine_Sample_Tests_Imported, 0)
				WHEN E.Table_Ref = 'VISION'			THEN COALESCE(B.Vision_Tests_Imported, 0)
				WHEN E.Table_Ref = 'XRAY'			THEN COALESCE(B.XRay_Tests_Imported, 0)
				WHEN E.Table_Ref = 'EXM_CLEARANCE'	THEN (COALESCE(B.Resp_Clearance_Tests_Imported, 0) + COALESCE(B.Other_Clearance_Tests_Imported, 0))
				ELSE 0 END AS TestsImported

		, CASE	WHEN E.Table_Ref = 'BLOODSAMPLE'	THEN COALESCE(B.Blood_Sample_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'CVISIT'			THEN COALESCE(B.Clinic_Visit_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'ECG'			THEN COALESCE(B.ECG_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'HEARING'		THEN COALESCE(B.Hearing_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'ILOX'			THEN COALESCE(B.ILOX_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'QUESTIONNAIRE'	THEN COALESCE(B.Questionnaire_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'RESPFIT'		THEN COALESCE(B.RespFit_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'SPIROMETRY'		THEN COALESCE(B.Spirometry_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'URINESAMPLE'	THEN COALESCE(B.Urine_Sample_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'VISION'			THEN COALESCE(B.Vision_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'XRAY'			THEN COALESCE(B.XRay_Tests_Keyed, 0)
				WHEN E.Table_Ref = 'EXM_CLEARANCE'	THEN (COALESCE(B.Resp_Clearance_Tests_Keyed, 0) + COALESCE(B.Other_Clearance_Tests_Keyed, 0))
				ELSE 0 END AS TestsKeyed

		--, ESH.CurrentFlowStateID
		--, BS.Name AS BaseStateName
FROM dbo.EXMFLW_Entities E
	INNER JOIN dbo.EXMFLW_EntityTypes ET ON ET.ID = E.EntityTypeID
	INNER JOIN dbo.EXMFLW_EntityPriorities EP ON EP.ID = E.PriorityID
	INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
	INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
	--LEFT OUTER JOIN dbo.EXMFLW_TransitionRules TR ON TR.ID = ESH.TransitionID
	--INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
	--LEFT OUTER JOIN 
	--	(
	--		SELECT	EntityID
	--				, OwnerUserAccountID
	--				, OwnerDateTime AS StartDate
	--				, LEAD(DATEADD(s, -1, OwnerDateTime)) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime) AS EndDate
	--		FROM dbo.EXMFLW_EntityOwnershipHistory
	--	) EOH ON EOH.EntityID = E.ID
	--		AND (ESH.CreatedDateTime BETWEEN StartDate AND EndDate 
	--			OR (ESH.CreatedDateTime >= StartDate AND EndDate IS NULL))
	--LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
WHERE B.WO_No = '317499'
	AND E.Batch_ID = '4293119'

--where bs.id = 33 -- Completed
--where bs.id = 6 -- Data/Records Added
--WHERE E.ID IN (272)
--where e.batch_id = '4291545'
--AND E.ID = 2079
--where  EOH.OwnerUserAccountID = 54
--ORDER BY E.ID, ESH.CreatedDateTime

-- SELECT * FROM [dbo].[EXMFLW_BaseStates] -- 33	Completed
-- select * from EXMFLW_FlowStates  where EntityID = 124 order by CreatedDateTime

--select * from dbo.EXMFLW_EntityOwnershipHistory where EntityID = 124 order by CreatedDateTime